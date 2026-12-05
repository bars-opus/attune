-- supabase/tests/planning_groceries_contracts.sql
-- Round 3 Task 1 (20261207100000_planning_groceries): shopping-list mode,
-- price per unit, the per-plan aisle memory, duplicate, starter v3, flag.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 100010.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('g1');
  v_a uuid; v_b uuid; v_e uuid; v_list uuid; v_plain uuid; v_exp uuid; v_milk uuid; v_tom uuid; v_x uuid;
  v jsonb; v_n int; v_ver int; v_new uuid := pg_temp.id('g1 copy');
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'g1 cat', 'groceries'), 'g1 shop');
  UPDATE public.planning_entries SET currency = 'GHS' WHERE id = v_e;

  -- Mode through the RPC; any other mode is refused.
  PERFORM pg_temp.as_user(v_a);
  v := public.add_planning_block(pg_temp.id('g1 list'), v_e, 'checklist',
         '{"title":"Shopping list","mode":"groceries"}', NULL, NULL, NULL);
  PERFORM pg_temp.want('mode stored', v -> 'payload' ->> 'mode', 'groceries');
  PERFORM pg_temp.want('aisle_memory present', v ->> 'aisle_memory', '{}');
  PERFORM pg_temp.want('other mode refused',
    pg_temp.err(format('SELECT public.add_planning_block(%L, %L, ''checklist'', ''{"mode":"other"}'', NULL, NULL, NULL)',
      pg_temp.id('g1 bad'), v_e)), 'planning:invalid_input');
  v_list := pg_temp.id('g1 list');
  -- A rename keeps the mode (it is the server's).
  SELECT version INTO v_ver FROM public.planning_blocks WHERE id = v_list;
  v := public.update_planning_block(v_list, v_ver, '{"title":"Weekly"}', NULL, NULL);
  PERFORM pg_temp.want('rename keeps mode', v -> 'payload' ->> 'mode', 'groceries');
  PERFORM pg_temp.want('rename title', v -> 'payload' ->> 'title', 'Weekly');
  SELECT version INTO v_ver FROM public.planning_blocks WHERE id = v_list;
  v := public.update_planning_block(v_list, v_ver, '{"title":"Weekly","mode":"groceries"}', NULL, NULL);
  PERFORM pg_temp.want('sent mode harmless', v -> 'payload' ->> 'mode', 'groceries');
  PERFORM pg_temp.no_user();
  v_plain := pg_temp.block(v_rel, v_e, 'g1 plain');
  v_exp := pg_temp.block(v_rel, v_e, 'g1 exp', 'expenses');
  PERFORM pg_temp.as_user(v_a);
  v := public.planning_v2_block_object(v_plain);
  PERFORM pg_temp.want('plain list has no aisle_memory', (v ? 'aisle_memory')::text, 'false');
  PERFORM pg_temp.no_user();

  -- Price per unit round-trips; null clears both.
  v_milk := pg_temp.item(v_rel, v_list, 'Milk', v_a);
  v := pg_temp.upd(v_a, v_milk, '{"price_minor":250,"quantity":2}');
  PERFORM pg_temp.want('price stored', v ->> 'amount_minor', '250');
  PERFORM pg_temp.want('price currency = entry', v ->> 'currency', 'GHS');
  PERFORM pg_temp.want('quantity kept', v ->> 'quantity', '2.00');
  v := pg_temp.upd(v_a, v_milk, '{"quantity":3}');
  PERFORM pg_temp.want('absent price kept', v ->> 'amount_minor', '250');
  v := pg_temp.upd(v_a, v_milk, '{"price_minor":null}');
  PERFORM pg_temp.want('price cleared', coalesce(v ->> 'amount_minor', 'null'), 'null');
  PERFORM pg_temp.want('currency cleared', coalesce(v ->> 'currency', 'null'), 'null');
  PERFORM pg_temp.want('negative price refused',
    pg_temp.err(format('SELECT pg_temp.upd(%L, %L, ''{"price_minor":-1}'')', v_a, v_milk)), 'planning:invalid_input');
  PERFORM pg_temp.want('fractional price refused',
    pg_temp.err(format('SELECT pg_temp.upd(%L, %L, ''{"price_minor":1.5}'')', v_a, v_milk)), 'planning:invalid_input');
  PERFORM pg_temp.want('text price refused',
    pg_temp.err(format('SELECT pg_temp.upd(%L, %L, ''{"price_minor":"1"}'')', v_a, v_milk)), 'planning:invalid_input');
  PERFORM pg_temp.no_user();
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text, amount_minor, currency)
  VALUES (pg_temp.id('g1 line'), v_rel, v_exp, 'm', 'Rent', 100, 'GHS');
  PERFORM pg_temp.want('price on an expense line refused',
    pg_temp.err(format('SELECT pg_temp.upd(%L, %L, ''{"price_minor":5}'')', v_a, pg_temp.id('g1 line'))), 'planning:invalid_input');

  -- aisle_key_normalises
  PERFORM pg_temp.want('key normalised', public.planning_v2_aisle_key('  Fresh   MILK '), 'fresh milk');
  PERFORM pg_temp.want('key same', (public.planning_v2_aisle_key('Milk') = public.planning_v2_aisle_key(' milk'))::text, 'true');

  -- A section change in a shopping list is remembered; in a plain list it isn't.
  PERFORM pg_temp.as_user(v_a);
  v := public.update_planning_block_item(v_milk, pg_temp.ver(v_milk), 'Milk', 'Drinks', NULL, NULL, '{}');
  PERFORM pg_temp.want('remembered', public.planning_v2_block_object(v_list) -> 'aisle_memory' ->> 'milk', 'Drinks');
  v := public.update_planning_block_item(v_milk, pg_temp.ver(v_milk), 'Milk', 'Dairy', NULL, NULL, '{}');
  PERFORM pg_temp.want('move again', public.planning_v2_block_object(v_list) -> 'aisle_memory' ->> 'milk', 'Dairy');
  v := public.get_planning_entry(v_e);
  PERFORM pg_temp.want('entry read carries memory',
    (SELECT b -> 'aisle_memory' ->> 'milk' FROM jsonb_array_elements(v -> 'blocks') b WHERE b ->> 'id' = v_list::text), 'Dairy');
  PERFORM pg_temp.no_user();
  v_tom := pg_temp.item(v_rel, v_plain, 'Tomato', v_a);
  PERFORM pg_temp.as_user(v_a);
  v := public.update_planning_block_item(v_tom, pg_temp.ver(v_tom), 'Tomato', 'Produce', NULL, NULL, '{}');
  PERFORM pg_temp.no_user();
  SELECT count(*) INTO v_n FROM public.planning_grocery_aisles WHERE entry_id = v_e;
  PERFORM pg_temp.want('plain list not remembered', v_n::text, '1');

  -- At most 500 per plan (the newest).
  FOR i IN 1..501 LOOP
    v_x := gen_random_uuid();
    INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text)
    VALUES (v_x, v_rel, v_list, 'z' || i, 'thing ' || i);
    UPDATE public.planning_block_items SET section = 'Other' WHERE id = v_x;
  END LOOP;
  SELECT count(*) INTO v_n FROM public.planning_grocery_aisles WHERE entry_id = v_e;
  PERFORM pg_temp.want('capped at 500', v_n::text, '500');
  PERFORM pg_temp.want('newest kept',
    (SELECT aisle FROM public.planning_grocery_aisles WHERE entry_id = v_e AND item_key = 'thing 501'), 'Other');

  -- Duplicate copies quantity, unit, price and the memory.
  UPDATE public.planning_block_items SET quantity = 2, unit = 'L', amount_minor = 300, currency = 'GHS' WHERE id = v_milk;
  PERFORM pg_temp.as_user(v_a);
  v := public.duplicate_planning_entry(v_e, v_new, 'g1 copy');
  PERFORM pg_temp.no_user();
  SELECT count(*) INTO v_n FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
   WHERE b.entry_id = v_new AND i.text = 'Milk' AND i.quantity = 2 AND i.unit = 'L' AND i.amount_minor = 300
     AND b.payload ->> 'mode' = 'groceries';
  PERFORM pg_temp.want('duplicate keeps qty/unit/price/mode', v_n::text, '1');
  SELECT count(*) INTO v_n FROM public.planning_grocery_aisles WHERE entry_id = v_new;
  PERFORM pg_temp.want('duplicate copies memory', v_n::text, '500');
  SELECT count(*) INTO v_n FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
   WHERE b.entry_id = v_new AND i.text = 'Tomato' AND i.quantity IS NOT NULL;
  PERFORM pg_temp.want('plain list copy unchanged', v_n::text, '0');
END $$;

-- Starter v3, re-seed, flag, grants.
DO $$
DECLARE v_rel uuid := pg_temp.couple('g2'); v_n int;
BEGIN
  PERFORM pg_temp.want('starter v3',
    (SELECT version::text FROM public.planning_starter_templates WHERE seed_key = 'groceries'), '3');
  PERFORM pg_temp.want('starter checklist mode',
    (SELECT b -> 'payload' ->> 'mode' FROM public.planning_starter_templates t, jsonb_array_elements(t.blocks) b
      WHERE t.seed_key = 'groceries' AND b ->> 'type' = 'checklist'), 'groceries');
  PERFORM public.planning_v2_ensure_starters(v_rel);
  SELECT count(*) INTO v_n FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
    JOIN public.planning_categories c ON c.id = e.category_id
   WHERE c.relationship_id = v_rel AND c.seed_key = 'groceries' AND e.is_template
     AND b.block_type = 'checklist' AND b.deleted_at IS NULL AND b.payload ->> 'mode' = 'groceries';
  PERFORM pg_temp.want('seeded template list has mode', v_n::text, '1');
  -- An older template (seed_version 2) is re-seeded with the mode.
  UPDATE public.planning_blocks b SET payload = b.payload - 'mode'
    FROM public.planning_entries e JOIN public.planning_categories c ON c.id = e.category_id
   WHERE b.entry_id = e.id AND c.relationship_id = v_rel AND c.seed_key = 'groceries';
  UPDATE public.planning_entries e SET seed_version = 2 FROM public.planning_categories c
   WHERE c.id = e.category_id AND c.relationship_id = v_rel AND c.seed_key = 'groceries' AND e.is_template;
  PERFORM public.planning_v2_ensure_starters(v_rel);
  SELECT count(*) INTO v_n FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
    JOIN public.planning_categories c ON c.id = e.category_id
   WHERE c.relationship_id = v_rel AND c.seed_key = 'groceries' AND e.is_template
     AND b.block_type = 'checklist' AND b.deleted_at IS NULL AND b.payload ->> 'mode' = 'groceries';
  PERFORM pg_temp.want('re-seeded template list has mode', v_n::text, '1');
  PERFORM pg_temp.want('flag on',
    (SELECT enabled::text FROM public.feature_flags WHERE key = 'planning_workspace_r3'), 'true');
  PERFORM pg_temp.want('rls on',
    (SELECT relrowsecurity::text FROM pg_class WHERE oid = 'public.planning_grocery_aisles'::regclass), 'true');
  PERFORM pg_temp.want('authenticated no select',
    has_table_privilege('authenticated', 'public.planning_grocery_aisles', 'SELECT')::text, 'false');
  PERFORM pg_temp.want('anon no select',
    has_table_privilege('anon', 'public.planning_grocery_aisles', 'SELECT')::text, 'false');
  PERFORM pg_temp.want('helper not callable',
    has_function_privilege('authenticated', 'public.planning_v2_remember_aisle()', 'EXECUTE')::text, 'false');
END $$;

ROLLBACK;
\echo 'planning_groceries_contracts: PASS'
