-- Next visit (owner 2026-12-08): "Things to do together" and "Packing"
-- start with the usual things instead of empty. Version 2: a Next visit
-- template nobody has edited picks them up on the next home read (an
-- edited one keeps what they made).
BEGIN;

CREATE OR REPLACE FUNCTION pg_temp.visit_lists(p_blocks jsonb) RETURNS jsonb LANGUAGE sql AS $$
  SELECT jsonb_agg(
    CASE
      WHEN b ->> 'type' = 'checklist' AND b -> 'payload' ->> 'title' = 'Things to do together' THEN
        b || jsonb_build_object('items', '[
          {"text": "A date night out"},
          {"text": "Cook a meal together"},
          {"text": "A movie night in"},
          {"text": "Explore somewhere new"},
          {"text": "Meet friends or family"},
          {"text": "A slow morning together"},
          {"text": "Take photos together"}
        ]'::jsonb)
      WHEN b ->> 'type' = 'checklist' AND b -> 'payload' ->> 'title' = 'Packing' THEN
        b || jsonb_build_object('items', '[
          {"text": "Passport or ID"},
          {"text": "Tickets and booking details"},
          {"text": "Phone charger and adapter"},
          {"text": "Toiletries"},
          {"text": "Medication"},
          {"text": "Clothes for the stay"},
          {"text": "Something warm"},
          {"text": "Headphones"},
          {"text": "A little gift for them"}
        ]'::jsonb)
      ELSE b
    END ORDER BY o)
  FROM jsonb_array_elements(p_blocks) WITH ORDINALITY x(b, o) $$;

UPDATE public.planning_starter_templates
   SET blocks = pg_temp.visit_lists(blocks), version = 2
 WHERE seed_key = 'next_visit';
UPDATE public.planning_gallery_templates
   SET blocks = pg_temp.visit_lists(blocks), version = 2
 WHERE key = 'next_visit';

COMMIT;
