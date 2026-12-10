-- Fix a PL/pgSQL name collision: the OUT parameter `id` shadows
-- profiles.id inside list_open_jobs. Qualify the profile row explicitly.
create or replace function public.list_open_jobs()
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
    select 1 from public.profiles p
    where p.id = auth.uid()
      and p.role = 'collector'
      and p.account_status = 'active'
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

revoke all on function public.list_open_jobs() from public, anon;
grant execute on function public.list_open_jobs() to authenticated;
