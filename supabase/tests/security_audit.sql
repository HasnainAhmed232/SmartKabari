-- SmartKabari security audit (master §6.13). Run after every migration.
-- Every query below has a stated expectation; save the output with the PR.

-- 1. Row level security must be enabled on every public table.
-- Expectation: all rows show rowsecurity = true.
select tablename, rowsecurity
from pg_tables
where schemaname = 'public'
order by tablename;

-- 2. Clients may only read. Expectation: only SELECT grants for
-- anon/authenticated; this query must return no rows.
select grantee, table_name, privilege_type
from information_schema.role_table_grants
where table_schema = 'public'
  and grantee in ('anon', 'authenticated')
  and privilege_type <> 'SELECT'
order by grantee, table_name, privilege_type;

-- 3. No anon function execution. Expectation: no rows.
select routine_name, grantee, privilege_type
from information_schema.role_routine_grants
where routine_schema = 'public'
  and grantee = 'anon';

-- 4. Every public table has at least one policy. Expectation: no rows.
select t.tablename
from pg_tables t
left join pg_policies p
  on p.schemaname = 'public' and p.tablename = t.tablename
where t.schemaname = 'public'
  and t.rowsecurity
group by t.tablename
having count(p.policyname) = 0
order by t.tablename;

-- 5. Price view must keep the caller's RLS (security_invoker = true).
-- Expectation: reloptions contains security_invoker=true.
select c.relname, c.reloptions
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relname = 'material_current_prices';

-- 6. Seed sanity. Expectation: 8 active materials, each with a current price.
select count(*) filter (where m.is_active) as active_materials,
       count(distinct p.material_id) as priced_materials
from public.materials m
left join public.material_current_prices p on p.material_id = m.id;

-- 7. Price range guard. Expectation: no rows outside the allowed range.
select material_id, price_per_kg_paisa
from public.material_current_prices
where price_per_kg_paisa not between 100 and 100000000;

-- Manual cross-user matrix (master §11.4) still has to run outside SQL:
--   * customer A select own bookings -> 1 row
--   * customer B select A's booking -> []
--   * collector C select A's street address through `bookings` -> []
--   * direct PATCH of a booking -> permission denied
--   * second `accept_booking` -> BOOKING_ALREADY_TAKEN
