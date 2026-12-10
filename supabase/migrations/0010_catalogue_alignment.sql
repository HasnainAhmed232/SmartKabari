-- Align a database that was seeded from an earlier catalogue draft with the
-- Part A Step 7 seed. Fresh databases get this state from supabase/seed.sql;
-- existing projects need this fix-forward migration.
--
-- * Exactly the eight Part A materials stay active.
-- * Copper (from the earlier master-spec draft) is retired without deleting
--   its price history.
-- * Changed reference prices are appended as new price rows, so history is
--   preserved and the current-price view selects them.

insert into public.materials (slug, name, category, description, sort_order, is_active)
values
  ('newspaper', 'Newspaper', 'paper',
   'Dry newspapers and magazines, tied in bundles.', 1, true),
  ('cardboard', 'Cardboard', 'paper',
   'Flattened cartons and packing boxes.', 2, true),
  ('plastic-bottles', 'Plastic bottles (PET)', 'plastic',
   'Clean PET drink and water bottles.', 3, true),
  ('hard-plastic', 'Hard plastic', 'plastic',
   'Rigid buckets, crates and household containers.', 4, true),
  ('aluminium', 'Aluminium', 'metal',
   'Cans, foil and light aluminium offcuts.', 5, true),
  ('iron-steel', 'Iron / steel', 'metal',
   'Scrap iron, steel utensils and hardware.', 6, true),
  ('glass-bottles', 'Glass bottles', 'glass',
   'Rinsed glass bottles and jars.', 7, true),
  ('e-waste', 'E-waste', 'e_waste',
   'Old chargers, cables and small electronics.', 8, true)
on conflict (slug) do update
set name = excluded.name,
    category = excluded.category,
    description = excluded.description,
    sort_order = excluded.sort_order,
    is_active = excluded.is_active;

update public.materials
set is_active = false
where slug not in (
  'newspaper', 'cardboard', 'plastic-bottles', 'hard-plastic',
  'aluminium', 'iron-steel', 'glass-bottles', 'e-waste'
)
  and is_active;

insert into public.material_prices (material_id, price_per_kg_paisa)
select m.id, desired.price_per_kg_paisa
from (
  values
    ('newspaper', 3000),
    ('cardboard', 2200),
    ('plastic-bottles', 6000),
    ('hard-plastic', 3500),
    ('aluminium', 32000),
    ('iron-steel', 9000),
    ('glass-bottles', 200),
    ('e-waste', 15000)
) as desired(slug, price_per_kg_paisa)
join public.materials m on m.slug = desired.slug
where not exists (
  select 1
  from public.material_current_prices p
  where p.id = m.id
    and p.price_per_kg_paisa = desired.price_per_kg_paisa
);
