-- Contacts, Phase 4 (docs/superpowers/specs/2026-12-11-contacts-design.md,
-- Templates): five starter templates gain a Contacts block, placed after the
-- block it belongs with.
--   Events      "Suppliers"           after the "To book" checklist
--   Trips       "Trip contacts"       after the "Places to stay" link
--   Baby        "Midwife & hospital"  after the "Hospital bag" checklist
--   Family      "Who to call"         after the "Next appointment" date
--   Home & bills "Useful numbers"     after the "Monthly budget" budget
-- The same mechanism as earlier template changes (20261214102300,
-- 20261214103100): the starter row's version rises, so a couple's template
-- nobody has edited is rebuilt on the next home read and an edited one keeps
-- what they made; the gallery's Events and Baby ideas get the same block.
-- Existing plans keep their blocks; only new plans start with it.
-- Nothing on the server finds a template block by its position: setup and
-- starter answers find blocks by type (the first of a type) or by title
-- ('Guests', 'Bills'), and 'contacts' is a type none of them looks for.
-- Idempotent: a template that already has a Contacts block is left alone.
BEGIN;

CREATE OR REPLACE FUNCTION pg_temp.with_contacts(p_blocks jsonb, p_type text, p_key text,
                                                p_anchor text, p_title text)
RETURNS jsonb LANGUAGE sql AS $$
  SELECT jsonb_agg(x.b ORDER BY x.o, x.n) FROM (
    SELECT b, o, 0 AS n FROM jsonb_array_elements(p_blocks) WITH ORDINALITY e(b, o)
    UNION ALL
    SELECT jsonb_build_object('type', 'contacts', 'payload', jsonb_build_object('title', p_title)), o, 1
      FROM jsonb_array_elements(p_blocks) WITH ORDINALITY e(b, o)
     WHERE b ->> 'type' = p_type AND b -> 'payload' ->> p_key = p_anchor) x $$;

CREATE TEMP TABLE contacts_seed (seed_key text, block_type text, payload_key text, anchor text, title text)
  ON COMMIT DROP;
INSERT INTO contacts_seed VALUES
  ('events',     'checklist', 'title', 'To book',          'Suppliers'),
  ('trips',      'link',      'label', 'Places to stay',   'Trip contacts'),
  ('baby',       'checklist', 'title', 'Hospital bag',     'Midwife & hospital'),
  ('family',     'date',      'title', 'Next appointment', 'Who to call'),
  ('home_bills', 'budget',    'title', 'Monthly budget',   'Useful numbers');

-- Each template must still hold its anchor block, else the migration stops
-- rather than ship a template without the block.
DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT * FROM contacts_seed LOOP
    IF EXISTS (SELECT 1 FROM public.planning_starter_templates t WHERE t.seed_key = r.seed_key)
       AND NOT EXISTS (
         SELECT 1 FROM public.planning_starter_templates t, jsonb_array_elements(t.blocks) b
          WHERE t.seed_key = r.seed_key
            AND (b ->> 'type' = 'contacts'
                 OR (b ->> 'type' = r.block_type AND b -> 'payload' ->> r.payload_key = r.anchor))) THEN
      RAISE EXCEPTION 'planning_contacts_templates: % has no % "%"', r.seed_key, r.block_type, r.anchor;
    END IF;
  END LOOP;
END $$;

UPDATE public.planning_starter_templates t
   SET version = t.version + 1,
       blocks = pg_temp.with_contacts(t.blocks, s.block_type, s.payload_key, s.anchor, s.title)
  FROM contacts_seed s
 WHERE t.seed_key = s.seed_key
   AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(t.blocks) b WHERE b ->> 'type' = 'contacts');

-- The gallery's ideas of the same templates (today Events and Baby).
UPDATE public.planning_gallery_templates g
   SET version = g.version + 1,
       blocks = pg_temp.with_contacts(g.blocks, s.block_type, s.payload_key, s.anchor, s.title)
  FROM contacts_seed s
 WHERE g.key = s.seed_key
   AND EXISTS (SELECT 1 FROM jsonb_array_elements(g.blocks) b
                WHERE b ->> 'type' = s.block_type AND b -> 'payload' ->> s.payload_key = s.anchor)
   AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(g.blocks) b WHERE b ->> 'type' = 'contacts');

COMMIT;
