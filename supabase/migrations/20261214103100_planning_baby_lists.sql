-- Baby (owner 2026-12-08): the Hospital bag and Nursery lists start with
-- the usual things instead of empty. The hospital bag is in three parts.
-- Version 3: a Baby template nobody has edited picks them up on the next
-- home read (an edited one keeps what they made).
BEGIN;

CREATE OR REPLACE FUNCTION pg_temp.baby_lists(p_blocks jsonb) RETURNS jsonb LANGUAGE sql AS $$
  SELECT jsonb_agg(
    CASE
      WHEN b ->> 'type' = 'checklist' AND b -> 'payload' ->> 'title' = 'Hospital bag' THEN
        b || jsonb_build_object('items', '[
          {"text": "Maternity notes and ID", "section": "For mum"},
          {"text": "Comfy clothes and nightwear", "section": "For mum"},
          {"text": "Toiletries", "section": "For mum"},
          {"text": "Maternity pads", "section": "For mum"},
          {"text": "Nursing bras and breast pads", "section": "For mum"},
          {"text": "Snacks and water", "section": "For mum"},
          {"text": "Vests and sleepsuits", "section": "For baby"},
          {"text": "Hat and socks", "section": "For baby"},
          {"text": "Nappies and wipes", "section": "For baby"},
          {"text": "A blanket", "section": "For baby"},
          {"text": "Going-home outfit", "section": "For baby"},
          {"text": "Car seat", "section": "For baby"},
          {"text": "Change of clothes", "section": "For the birth partner"},
          {"text": "Phone chargers", "section": "For the birth partner"},
          {"text": "Cash for parking", "section": "For the birth partner"}
        ]'::jsonb)
      WHEN b ->> 'type' = 'checklist' AND b -> 'payload' ->> 'title' = 'Nursery' THEN
        b || jsonb_build_object('items', '[
          {"text": "Cot and mattress"},
          {"text": "Fitted sheets"},
          {"text": "Changing mat"},
          {"text": "Baby monitor"},
          {"text": "Blackout blind"},
          {"text": "Night light"},
          {"text": "Nappy bin"},
          {"text": "Storage for clothes"},
          {"text": "Pram or stroller"},
          {"text": "Bottles and steriliser"}
        ]'::jsonb)
      ELSE b
    END ORDER BY o)
  FROM jsonb_array_elements(p_blocks) WITH ORDINALITY x(b, o) $$;

UPDATE public.planning_starter_templates
   SET blocks = pg_temp.baby_lists(blocks), version = 3
 WHERE seed_key = 'baby';
UPDATE public.planning_gallery_templates
   SET blocks = pg_temp.baby_lists(blocks), version = 3
 WHERE key = 'baby';

COMMIT;
