-- Part A hardening: fix forward without editing merged migrations.
-- Adds the missing open-job detail RPC, tightens the state machine,
-- completes the counterpart profile policy, and restores spec numbering.

-- 1. Expose spec column names while keeping the old ones for compatibility.
create or replace view public.material_current_prices
with (security_invoker = true) as
select distinct on (m.id)
  m.id,
  m.slug,
  m.name,
  m.category,
  m.description,
  m.is_active,
  m.sort_order,
  p.price_per_kg_paisa,
  p.effective_from,
  m.id as material_id,
  p.effective_from as price_updated_at
from public.materials m
join public.material_prices p
  on p.material_id = m.id
where p.effective_from <= now()
  and m.is_active
order by m.id, p.effective_from desc;

-- 2. Spec-shaped business numbers.
create sequence if not exists public.slip_no_seq;
create sequence if not exists public.receipt_no_seq;

alter table public.bookings
  alter column slip_no set default
    ('SK-' || to_char(now(), 'YYMMDD') || '-' ||
     lpad(nextval('public.slip_no_seq')::text, 4, '0'));

alter table public.transactions
  alter column receipt_no set default
    ('SKR-' || to_char(now(), 'YYMMDD') || '-' ||
     lpad(nextval('public.receipt_no_seq')::text, 4, '0'));

-- 3. Trigger: validate identity and force collectors to pending.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_role public.user_role := 'customer';
  v_name text := btrim(coalesce(new.raw_user_meta_data->>'full_name', ''));
  v_phone text := btrim(coalesce(new.raw_user_meta_data->>'phone', ''));
  v_city text := btrim(coalesce(new.raw_user_meta_data->>'city', 'Islamabad'));
  v_area text := nullif(btrim(coalesce(new.raw_user_meta_data->>'area', '')), '');
  v_status public.account_status;
begin
  if new.raw_user_meta_data->>'role' = 'collector' then
    v_role := 'collector';
  end if;
  if v_name = '' then
    raise exception 'NAME_REQUIRED' using errcode = 'P0001';
  end if;
  if v_phone !~ '^(\+92|0)3[0-9]{9}$' then
    raise exception 'PHONE_INVALID' using errcode = 'P0001';
  end if;

  v_status := case when v_role = 'collector'
                   then 'pending'::public.account_status
                   else 'active'::public.account_status end;

  insert into public.profiles
    (id, role, full_name, phone, city, area, account_status)
  values
    (new.id, v_role, v_name, v_phone, v_city, v_area, v_status);
  return new;
end;
$$;

-- 4. create_booking: one clear error per validation, exact totals, snapshots.
create or replace function public.create_booking(
  p_address_line text,
  p_area text,
  p_city text,
  p_pickup_date date,
  p_slot text,
  p_notes text,
  p_items jsonb
) returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_id uuid;
  v_item jsonb;
  v_price integer;
  v_grams integer;
  v_total bigint := 0;
  v_count integer;
begin
  if v_uid is null then
    raise exception 'FORBIDDEN' using errcode = 'P0001';
  end if;
  if not exists (
    select 1 from public.profiles
    where id = v_uid and role = 'customer' and account_status = 'active'
  ) then
    raise exception 'FORBIDDEN' using errcode = 'P0001';
  end if;

  if p_pickup_date is null
     or p_pickup_date not between current_date and current_date + 14 then
    raise exception 'INVALID_DATE' using errcode = 'P0001';
  end if;
  if p_slot is null or p_slot not in ('morning', 'afternoon', 'evening') then
    raise exception 'INVALID_SLOT' using errcode = 'P0001';
  end if;
  if char_length(btrim(coalesce(p_address_line, ''))) not between 10 and 160
     or char_length(btrim(coalesce(p_area, ''))) not between 2 and 40
     or char_length(btrim(coalesce(p_city, ''))) not between 2 and 40
     or (p_notes is not null and char_length(p_notes) > 300) then
    raise exception 'INVALID_QUANTITY' using errcode = 'P0001';
  end if;

  if p_items is null or jsonb_typeof(p_items) <> 'array' then
    raise exception 'INVALID_QUANTITY' using errcode = 'P0001';
  end if;

  select count(*) into v_count from jsonb_array_elements(p_items);
  if v_count not between 1 and 8 then
    raise exception 'INVALID_QUANTITY' using errcode = 'P0001';
  end if;
  if (
    select count(distinct item->>'material_id')
    from jsonb_array_elements(p_items) item
  ) <> v_count then
    raise exception 'INVALID_QUANTITY' using errcode = 'P0001';
  end if;

  insert into public.bookings
    (customer_id, address_line, area, city, pickup_date, slot, notes)
  values
    (v_uid, btrim(p_address_line), btrim(p_area), btrim(p_city),
     p_pickup_date, p_slot, nullif(btrim(coalesce(p_notes, '')), ''))
  returning id into v_id;

  for v_item in select * from jsonb_array_elements(p_items) loop
    if (v_item->>'material_id') is null
       or (v_item->>'material_id') !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
       or (v_item->>'grams') is null
       or (v_item->>'grams') !~ '^[0-9]+$' then
      raise exception 'INVALID_QUANTITY' using errcode = 'P0001';
    end if;
    v_grams := (v_item->>'grams')::integer;
    if v_grams not between 100 and 500000 then
      raise exception 'INVALID_QUANTITY' using errcode = 'P0001';
    end if;

    select price_per_kg_paisa into v_price
    from public.material_current_prices
    where material_id = (v_item->>'material_id')::uuid
      and is_active;
    if v_price is null then
      raise exception 'PRICE_MISSING' using errcode = 'P0001';
    end if;

    insert into public.booking_items
      (booking_id, material_id, estimated_grams, price_per_kg_paisa)
    values
      (v_id, (v_item->>'material_id')::uuid, v_grams, v_price);
    v_total := v_total + ((v_grams::bigint * v_price + 500) / 1000);
  end loop;

  update public.bookings
  set estimated_total_paisa = v_total, updated_at = now()
  where id = v_id;

  return v_id;
end;
$$;

-- 5. accept_booking: active collector only, no self-accept, single conditional update.
create or replace function public.accept_booking(p_booking_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_customer uuid;
  v_id uuid;
begin
  if not exists (
    select 1 from public.profiles
    where id = v_uid and role = 'collector' and account_status = 'active'
  ) then
    raise exception 'COLLECTOR_NOT_ACTIVE' using errcode = 'P0001';
  end if;

  select customer_id into v_customer
  from public.bookings where id = p_booking_id;
  if v_customer is not null and v_customer = v_uid then
    raise exception 'NOT_PARTICIPANT' using errcode = 'P0001';
  end if;

  update public.bookings
  set collector_id = v_uid,
      status = 'accepted',
      accepted_at = now(),
      updated_at = now()
  where id = p_booking_id
    and status = 'requested'
    and collector_id is null
  returning id into v_id;

  if v_id is null then
    raise exception 'BOOKING_ALREADY_TAKEN' using errcode = 'P0001';
  end if;
end;
$$;

-- 6. start_booking: assigned, active collector, accepted only.
create or replace function public.start_booking(p_booking_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_collector uuid;
  v_status public.booking_status;
begin
  if not exists (
    select 1 from public.profiles
    where id = v_uid and role = 'collector' and account_status = 'active'
  ) then
    raise exception 'COLLECTOR_NOT_ACTIVE' using errcode = 'P0001';
  end if;

  select collector_id, status into v_collector, v_status
  from public.bookings where id = p_booking_id
  for update;
  if v_collector is null or v_collector <> v_uid then
    raise exception 'NOT_PARTICIPANT' using errcode = 'P0001';
  end if;
  if v_status <> 'accepted' then
    raise exception 'INVALID_STATE' using errcode = 'P0001';
  end if;

  update public.bookings
  set status = 'in_progress', started_at = now(), updated_at = now()
  where id = p_booking_id;
end;
$$;

-- 7. submit_weights: lock, exact material set, server-only money.
create or replace function public.submit_weights(
  p_booking_id uuid,
  p_items jsonb
) returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_booking public.bookings;
  v_expected uuid[];
  v_given uuid[];
  v_total bigint;
begin
  if not exists (
    select 1 from public.profiles
    where id = v_uid and role = 'collector' and account_status = 'active'
  ) then
    raise exception 'COLLECTOR_NOT_ACTIVE' using errcode = 'P0001';
  end if;

  select * into v_booking
  from public.bookings where id = p_booking_id
  for update;
  if not found then
    raise exception 'NOT_PARTICIPANT' using errcode = 'P0001';
  end if;
  if v_booking.collector_id is distinct from v_uid then
    raise exception 'NOT_PARTICIPANT' using errcode = 'P0001';
  end if;
  if v_booking.status <> 'in_progress' then
    raise exception 'INVALID_STATE' using errcode = 'P0001';
  end if;

  if p_items is null or jsonb_typeof(p_items) <> 'array' then
    raise exception 'INVALID_QUANTITY' using errcode = 'P0001';
  end if;

  if exists (
    select 1 from jsonb_array_elements(p_items) item
    where item->>'material_id' is null
       or item->>'material_id' !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
       or item->>'grams' is null
       or item->>'grams' !~ '^[0-9]+$'
  ) then
    raise exception 'INVALID_QUANTITY' using errcode = 'P0001';
  end if;

  select array_agg(material_id order by material_id) into v_expected
  from public.booking_items where booking_id = p_booking_id;
  select array_agg((item->>'material_id')::uuid order by (item->>'material_id')::uuid)
  into v_given
  from jsonb_array_elements(p_items) item;

  if v_expected is distinct from v_given then
    raise exception 'INVALID_QUANTITY' using errcode = 'P0001';
  end if;

  if exists (
    select 1 from jsonb_array_elements(p_items) item
    where (item->>'grams') is null
       or (item->>'grams') !~ '^[0-9]+$'
       or (item->>'grams')::integer > 500000
  ) then
    raise exception 'INVALID_QUANTITY' using errcode = 'P0001';
  end if;

  update public.booking_items i
  set actual_grams = (item->>'grams')::integer,
      line_total_paisa =
        ((item->>'grams')::bigint * i.price_per_kg_paisa + 500) / 1000
  from jsonb_array_elements(p_items) item
  where i.booking_id = p_booking_id
    and i.material_id = (item->>'material_id')::uuid;

  select coalesce(sum(line_total_paisa), 0) into v_total
  from public.booking_items where booking_id = p_booking_id;

  update public.bookings
  set status = 'weighed',
      final_total_paisa = v_total,
      weighed_at = now(),
      updated_at = now()
  where id = p_booking_id;

  return v_total;
end;
$$;

-- 8. confirm_booking: lock, state guard, one transaction.
create or replace function public.confirm_booking(p_booking_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_booking public.bookings;
begin
  select * into v_booking
  from public.bookings
  where id = p_booking_id and customer_id = auth.uid()
  for update;

  if not found then
    raise exception 'NOT_PARTICIPANT' using errcode = 'P0001';
  end if;
  if v_booking.status <> 'weighed' or v_booking.final_total_paisa is null then
    raise exception 'INVALID_STATE' using errcode = 'P0001';
  end if;

  update public.bookings
  set status = 'completed', completed_at = now(), updated_at = now()
  where id = p_booking_id;

  insert into public.transactions
    (booking_id, customer_id, collector_id, amount_paisa, method)
  values
    (v_booking.id, v_booking.customer_id, v_booking.collector_id,
     v_booking.final_total_paisa, 'cash');
end;
$$;

-- 9. cancel_booking: owner, requested/accepted only.
create or replace function public.cancel_booking(p_booking_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_booking public.bookings;
begin
  select * into v_booking
  from public.bookings where id = p_booking_id
  for update;
  if not found or v_booking.customer_id <> auth.uid() then
    raise exception 'NOT_PARTICIPANT' using errcode = 'P0001';
  end if;
  if v_booking.status not in ('requested', 'accepted') then
    raise exception 'INVALID_STATE' using errcode = 'P0001';
  end if;

  update public.bookings
  set status = 'cancelled', cancelled_at = now(), updated_at = now()
  where id = p_booking_id;
end;
$$;

-- 10. update_my_profile: only the four mutable columns, validated.
create or replace function public.update_my_profile(
  p_full_name text,
  p_phone text,
  p_city text,
  p_area text
) returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if char_length(btrim(coalesce(p_full_name, ''))) not between 2 and 80
     or char_length(btrim(coalesce(p_city, ''))) not between 2 and 40
     or (p_area is not null and char_length(p_area) > 40) then
    raise exception 'INVALID_QUANTITY' using errcode = 'P0001';
  end if;
  if btrim(coalesce(p_phone, '')) !~ '^(\+92|0)3[0-9]{9}$' then
    raise exception 'PHONE_INVALID' using errcode = 'P0001';
  end if;

  update public.profiles
  set full_name = btrim(p_full_name),
      phone = btrim(p_phone),
      city = btrim(p_city),
      area = nullif(btrim(coalesce(p_area, '')), ''),
      updated_at = now()
  where id = auth.uid();
end;
$$;

-- 11. Open jobs: reduced projection, active collector, same city.
drop function if exists public.list_open_jobs();

create function public.list_open_jobs()
returns table (
  id uuid,
  slip_no text,
  area text,
  city text,
  pickup_date date,
  slot text,
  item_count bigint,
  total_grams bigint,
  estimated_total_paisa bigint,
  created_at timestamptz
)
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'collector' and account_status = 'active'
  ) then
    raise exception 'COLLECTOR_NOT_ACTIVE' using errcode = 'P0001';
  end if;

  return query
  select b.id, b.slip_no, b.area, b.city, b.pickup_date, b.slot,
         count(i.id), sum(i.estimated_grams), b.estimated_total_paisa,
         b.created_at
  from public.bookings b
  join public.booking_items i on i.booking_id = b.id
  where b.status = 'requested'
    and b.collector_id is null
    and b.customer_id <> auth.uid()
    and b.city = (select p.city from public.profiles p where p.id = auth.uid())
  group by b.id
  order by b.created_at desc;
end;
$$;

-- 12. One open job, same reduced projection, no PII.
create or replace function public.get_open_job(p_booking_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_result jsonb;
begin
  if not exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'collector' and account_status = 'active'
  ) then
    raise exception 'COLLECTOR_NOT_ACTIVE' using errcode = 'P0001';
  end if;

  select to_jsonb(job) into v_result
  from (
    select b.id, b.slip_no, b.area, b.city, b.pickup_date, b.slot,
           count(i.id)::integer as item_count,
           sum(i.estimated_grams)::integer as total_grams,
           b.estimated_total_paisa, b.created_at
    from public.bookings b
    join public.booking_items i on i.booking_id = b.id
    where b.id = p_booking_id
      and b.status = 'requested'
      and b.collector_id is null
      and b.customer_id <> auth.uid()
      and b.city = (select p.city from public.profiles p where p.id = auth.uid())
    group by b.id
  ) job;

  return v_result;
end;
$$;

-- 13. Profiles: self, plus counterpart only once a booking exists.
drop policy if exists "own profile" on public.profiles;
create policy "profile self or counterpart"
on public.profiles
for select
to authenticated
using (
  id = (select auth.uid())
  or exists (
    select 1
    from public.bookings b
    where b.status in ('accepted', 'in_progress', 'weighed', 'completed')
      and (
        (b.customer_id = (select auth.uid()) and b.collector_id = profiles.id)
        or (b.collector_id = (select auth.uid()) and b.customer_id = profiles.id)
      )
  )
);

-- 14. Re-grant the recreated function.
revoke all on function public.list_open_jobs() from public, anon;
revoke all on function public.get_open_job(uuid) from public, anon;
grant execute on function public.list_open_jobs() to authenticated;
grant execute on function public.get_open_job(uuid) to authenticated;
