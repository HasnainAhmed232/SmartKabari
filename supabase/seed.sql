-- Part A Step 7: catalogue seed only. No auth users and no bookings.
-- Idempotent: safe to run more than once on the same project.
insert into public.materials (slug, name, category, description, sort_order)
values
  ('newspaper', 'Newspaper', 'paper',
   'Dry newspapers and magazines, tied in bundles.', 1),
  ('cardboard', 'Cardboard', 'paper',
   'Flattened cartons and packing boxes.', 2),
  ('plastic-bottles', 'Plastic bottles (PET)', 'plastic',
   'Clean PET drink and water bottles.', 3),
  ('hard-plastic', 'Hard plastic', 'plastic',
   'Rigid buckets, crates and household containers.', 4),
  ('aluminium', 'Aluminium', 'metal',
   'Cans, foil and light aluminium offcuts.', 5),
  ('iron-steel', 'Iron / steel', 'metal',
   'Scrap iron, steel utensils and hardware.', 6),
  ('glass-bottles', 'Glass bottles', 'glass',
   'Rinsed glass bottles and jars.', 7),
  ('e-waste', 'E-waste', 'e_waste',
   'Old chargers, cables and small electronics.', 8)
on conflict (slug) do nothing;

-- One current reference price per material. Existing prices are never
-- overwritten so re-running the seed cannot rewrite history.
insert into public.material_prices (material_id, price_per_kg_paisa)
select m.id,
       case m.slug
         when 'newspaper' then 3000
         when 'cardboard' then 2200
         when 'plastic-bottles' then 6000
         when 'hard-plastic' then 3500
         when 'aluminium' then 32000
         when 'iron-steel' then 9000
         when 'glass-bottles' then 200
         when 'e-waste' then 15000
       end
from public.materials m
where not exists (
  select 1 from public.material_prices p where p.material_id = m.id
);
