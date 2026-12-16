-- supabase/tests/planning_contacts_templates_contracts.sql
-- Contacts phase 4 (docs/superpowers/specs/2026-12-11-contacts-design.md;
-- migration 20270110101100): Events, Trips, Baby, Family and Home & bills
-- start with a Contacts block after the block it belongs with. A new plan
-- from each template gets it; the starter answers still reach their blocks
-- (they find blocks by type or title, never by position); a template nobody
-- edited is rebuilt with it, an edited one is not, and an existing plan
-- keeps its blocks.
-- One BEGIN ... ROLLBACK. attune_spec3a only.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

-- The block types of an entry, in order.
CREATE FUNCTION pg_temp.types(p_entry uuid) RETURNS text LANGUAGE sql AS $$
  SELECT string_agg(block_type, ',' ORDER BY sort_key, id) FROM public.planning_blocks
   WHERE entry_id = p_entry AND deleted_at IS NULL $$;
-- The Contacts block's title in an entry (NULL when there is none).
CREATE FUNCTION pg_temp.contacts_title(p_entry uuid) RETURNS text LANGUAGE sql AS $$
  SELECT string_agg(payload ->> 'title', '|') FROM public.planning_blocks
   WHERE entry_id = p_entry AND block_type = 'contacts' AND deleted_at IS NULL $$;
-- The type and title (or label) of the block just before the Contacts block.
CREATE FUNCTION pg_temp.before_contacts(p_entry uuid) RETURNS text LANGUAGE sql AS $$
  SELECT prev FROM (
    SELECT block_type, lag(block_type || ':' || coalesce(payload ->> 'title', payload ->> 'label', ''))
             OVER (ORDER BY sort_key, id) AS prev
      FROM public.planning_blocks WHERE entry_id = p_entry AND deleted_at IS NULL) x
   WHERE block_type = 'contacts' $$;
-- A starter category with its template entry built from today's starter row.
CREATE FUNCTION pg_temp.starter(p_rel uuid, p_key text) RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE v_cat uuid := gen_random_uuid(); v_tpl uuid := gen_random_uuid(); s public.planning_starter_templates;
BEGIN
  SELECT * INTO s FROM public.planning_starter_templates WHERE seed_key = p_key;
  INSERT INTO public.planning_categories (id, relationship_id, seed_key, name, icon, color, sort_key)
  VALUES (v_cat, p_rel, p_key, s.name, s.icon, s.color, 'm' || p_key);
  INSERT INTO public.planning_entries (id, relationship_id, category_id, is_template, seed_version, title)
  VALUES (v_tpl, p_rel, v_cat, true, s.version, s.template_title);
  PERFORM public.planning_v2_instantiate_blocks(p_rel, v_tpl, NULL,
            public.planning_v2_personalise_blocks(s.blocks, public.planning_v2_couple_profile(p_rel)));
  RETURN v_cat;
END $$;
-- A new plan in a category, from its template, as p_user.
CREATE FUNCTION pg_temp.plan(p_user uuid, p_cat uuid, p_answers jsonb DEFAULT NULL) RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE v_id uuid := gen_random_uuid();
BEGIN
  PERFORM pg_temp.as_user(p_user);
  PERFORM public.planning_create_entry_core(v_id, p_cat, 'A plan', true, 'GHS', p_answers, false);
  PERFORM pg_temp.no_user();
  RETURN v_id;
END $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('cpt'); v_a uuid; v_cat uuid; v_e uuid; v_tpl uuid; v_old uuid; v_n int;
BEGIN
  v_a := pg_temp.a(v_rel);

  -- The starter rows: one Contacts block each, after its anchor.
  PERFORM pg_temp.want('five starters carry one Contacts block', (
    SELECT count(*)::text FROM public.planning_starter_templates t, jsonb_array_elements(t.blocks) b
     WHERE b ->> 'type' = 'contacts'), '5');
  PERFORM pg_temp.want('contacts payload is a title only', (
    SELECT bool_and((SELECT array_agg(k) FROM jsonb_object_keys(b -> 'payload') k) = ARRAY['title'])::text
      FROM public.planning_starter_templates t, jsonb_array_elements(t.blocks) b
     WHERE b ->> 'type' = 'contacts'), 'true');
  PERFORM pg_temp.want('not in other starters', (
    SELECT count(*)::text FROM public.planning_starter_templates t, jsonb_array_elements(t.blocks) b
     WHERE b ->> 'type' = 'contacts'
       AND t.seed_key NOT IN ('events', 'trips', 'baby', 'family', 'home_bills')), '0');
  PERFORM pg_temp.want('gallery Events and Baby carry it', (
    SELECT string_agg(g.key || ':' || (b -> 'payload' ->> 'title'), ',' ORDER BY g.key)
      FROM public.planning_gallery_templates g, jsonb_array_elements(g.blocks) b
     WHERE b ->> 'type' = 'contacts'), 'baby:Midwife & hospital,events:Suppliers');

  -- Events: a birthday (answers reach the expenses and To book by type).
  v_cat := pg_temp.starter(v_rel, 'events');
  v_e := pg_temp.plan(v_a, v_cat, '{"event_type":"birthday"}');
  PERFORM pg_temp.want('events contacts', pg_temp.contacts_title(v_e), 'Suppliers');
  PERFORM pg_temp.want('events after To book', pg_temp.before_contacts(v_e), 'checklist:To book');
  PERFORM pg_temp.want('events order', pg_temp.types(v_e),
    'countdown,date,budget,expenses,checklist,contacts,table,link');
  PERFORM pg_temp.want('birthday costs still land in Expenses', (
    SELECT string_agg(i.text, ',' ORDER BY i.sort_key) FROM public.planning_block_items i
      JOIN public.planning_blocks b ON b.id = i.block_id
     WHERE b.entry_id = v_e AND b.block_type = 'expenses' AND i.deleted_at IS NULL),
    'Venue,Cake,Food and drinks,Decorations,Gift');
  -- An anniversary drops the Guests table by its title, and keeps Suppliers.
  v_e := pg_temp.plan(v_a, v_cat, '{"event_type":"anniversary"}');
  PERFORM pg_temp.want('anniversary order', pg_temp.types(v_e),
    'countdown,date,budget,expenses,checklist,contacts,link');

  -- Trips: the Destination is still found (by type) for the place answer.
  v_cat := pg_temp.starter(v_rel, 'trips');
  v_e := pg_temp.plan(v_a, v_cat, '{"place":{"name":"Cape Coast"}}');
  PERFORM pg_temp.want('trips contacts', pg_temp.contacts_title(v_e), 'Trip contacts');
  PERFORM pg_temp.want('trips after Places to stay', pg_temp.before_contacts(v_e), 'link:Places to stay');
  PERFORM pg_temp.want('trip place answer lands', (
    SELECT payload ->> 'name' FROM public.planning_blocks
     WHERE entry_id = v_e AND block_type = 'place' AND deleted_at IS NULL), 'Cape Coast');

  -- Baby: the due date still lands in the Date block.
  v_cat := pg_temp.starter(v_rel, 'baby');
  v_e := pg_temp.plan(v_a, v_cat, '{"date":"2027-03-01"}');
  PERFORM pg_temp.want('baby contacts', pg_temp.contacts_title(v_e), 'Midwife & hospital');
  PERFORM pg_temp.want('baby after Hospital bag', pg_temp.before_contacts(v_e), 'checklist:Hospital bag');
  PERFORM pg_temp.want('baby due date lands', (
    SELECT date_start::text FROM public.planning_blocks
     WHERE entry_id = v_e AND block_type = 'date' AND deleted_at IS NULL), '2027-03-01');

  -- Family: no starter answers.
  v_cat := pg_temp.starter(v_rel, 'family');
  v_e := pg_temp.plan(v_a, v_cat);
  PERFORM pg_temp.want('family contacts', pg_temp.contacts_title(v_e), 'Who to call');
  PERFORM pg_temp.want('family after Next appointment', pg_temp.before_contacts(v_e), 'date:Next appointment');

  -- Home & bills: the budget answer still reaches the Budget block.
  v_cat := pg_temp.starter(v_rel, 'home_bills');
  v_e := pg_temp.plan(v_a, v_cat, '{"budget":250000}');
  PERFORM pg_temp.want('home_bills contacts', pg_temp.contacts_title(v_e), 'Useful numbers');
  PERFORM pg_temp.want('home_bills after Monthly budget', pg_temp.before_contacts(v_e), 'budget:Monthly budget');
  PERFORM pg_temp.want('budget answer lands', (
    SELECT target_minor::text FROM public.planning_blocks
     WHERE entry_id = v_e AND block_type = 'budget' AND deleted_at IS NULL), '250000');

  -- A plan made before (from a template without the block) keeps its blocks
  -- when the template is rebuilt; an unedited template gains the block on
  -- the next home read; an edited one (seed_version NULL) is never touched.
  v_rel := pg_temp.couple('cpt2');
  PERFORM public.planning_v2_ensure_starters(v_rel);
  SELECT c.id, e.id INTO v_cat, v_tpl FROM public.planning_categories c
    JOIN public.planning_entries e ON e.category_id = c.id AND e.is_template AND e.deleted_at IS NULL
   WHERE c.relationship_id = v_rel AND c.seed_key = 'home_bills';
  PERFORM pg_temp.want('a fresh starter has it', pg_temp.contacts_title(v_tpl), 'Useful numbers');
  -- Roll the template back to the version before this migration.
  UPDATE public.planning_blocks SET deleted_at = now() WHERE entry_id = v_tpl AND block_type = 'contacts';
  UPDATE public.planning_entries SET seed_version = seed_version - 1 WHERE id = v_tpl;
  v_old := pg_temp.plan(pg_temp.a(v_rel), v_cat);
  PERFORM pg_temp.want('older plan has no contacts', pg_temp.contacts_title(v_old), NULL);
  PERFORM public.planning_v2_ensure_starters(v_rel);
  PERFORM pg_temp.want('unedited template rebuilt with it', pg_temp.contacts_title(v_tpl), 'Useful numbers');
  PERFORM pg_temp.want('older plan unchanged', pg_temp.contacts_title(v_old), NULL);
  -- An edited template: no block added.
  UPDATE public.planning_blocks SET deleted_at = now() WHERE entry_id = v_tpl AND block_type = 'contacts';
  UPDATE public.planning_entries SET seed_version = NULL WHERE id = v_tpl;
  PERFORM public.planning_v2_ensure_starters(v_rel);
  PERFORM pg_temp.want('edited template untouched', pg_temp.contacts_title(v_tpl), NULL);

  -- Reset template brings it back.
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM public.reset_planning_template(v_cat);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('reset template has it', pg_temp.contacts_title(v_tpl), 'Useful numbers');

  -- The gallery: an Events category made from the gallery has it.
  v_rel := pg_temp.couple('cpt3');
  v_cat := gen_random_uuid();
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM public.planning_create_category_from_gallery_core(v_cat, v_rel, 'events', false);
  PERFORM pg_temp.no_user();
  SELECT count(*) INTO v_n FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
   WHERE e.category_id = v_cat AND e.is_template AND b.block_type = 'contacts' AND b.deleted_at IS NULL;
  PERFORM pg_temp.want('gallery Events template has it', v_n::text, '1');

  RAISE NOTICE 'planning_contacts_templates_contracts: all held';
END $$;

ROLLBACK;
