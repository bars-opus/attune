-- supabase/tests/planning_table_choice_contracts.sql
-- Round 6 Task 3 (docs/superpowers/plans/2026-12-05-planning-workspace-round6.md):
-- a table column can be a choice (1-12 options); the Events starter's
-- (was Wedding v2, 20261214103000) Guests have Name / RSVP / Meal / Plus
-- one; historic Wedding Guests tables move their Invited/Coming ticks into
-- RSVP without loss. Tables hold 500 rows.
-- One BEGIN ... ROLLBACK. attune_spec3a only.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.try(p_user uuid, p_sql text) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_h text; v_m text;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  EXECUTE p_sql;
  PERFORM pg_temp.no_user();
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_h = PG_EXCEPTION_HINT, v_m = MESSAGE_TEXT;
  PERFORM pg_temp.no_user();
  RETURN v_m || ' ' || coalesce(v_h, '');
END $$;
CREATE FUNCTION pg_temp.add_tbl(p_user uuid, p_entry uuid, p_cols text) RETURNS text LANGUAGE sql AS $$
  SELECT pg_temp.try(p_user, format('SELECT public.add_planning_block(%L, %L, %L, %L::jsonb, NULL, NULL, NULL)',
    gen_random_uuid(), p_entry, 'table', '{"title":"T","columns":' || p_cols || '}')) $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('tc1'); v_a uuid; v_e uuid; v_blk uuid := pg_temp.id('tc1 tbl'); v_r text;
        v_row uuid := pg_temp.id('tc1 row'); v_o jsonb; i int;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'tc1 cat'), 'tc1 plan');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(v_blk, v_e, 'table',
    '{"title":"T","columns":[{"key":"c0","label":"Name","type":"text"},{"key":"c1","label":"Ok","type":"choice","options":["Yes","No"]}]}'::jsonb,
    NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  -- Refused shapes.
  FOREACH v_r IN ARRAY ARRAY[
    '[{"key":"c0","label":"A","type":"choice"}]',
    '[{"key":"c0","label":"A","type":"choice","options":[]}]',
    '[{"key":"c0","label":"A","type":"choice","options":["1","2","3","4","5","6","7","8","9","10","11","12","13"]}]',
    '[{"key":"c0","label":"A","type":"choice","options":["' || repeat('x', 31) || '"]}]',
    '[{"key":"c0","label":"A","type":"choice","options":["Yes","yes"]}]',
    '[{"key":"c0","label":"A","type":"choice","options":[" "]}]',
    '[{"key":"c0","label":"A","type":"choice","options":[1]}]',
    '[{"key":"c0","label":"A","type":"choice","options":"Yes"}]',
    '[{"key":"c0","label":"A","type":"text","options":["Yes"]}]'] LOOP
    PERFORM pg_temp.want('refused ' || v_r, (pg_temp.add_tbl(v_a, v_e, v_r) LIKE '%columns%')::text, 'true');
  END LOOP;
  PERFORM pg_temp.want('12 options ok', pg_temp.add_tbl(v_a, v_e,
    '[{"key":"c0","label":"A","type":"choice","options":["1","2","3","4","5","6","7","8","9","10","11","12"]}]'), '');
  -- Cells.
  PERFORM pg_temp.as_user(v_a);
  v_o := public.save_planning_rich_item(v_row, v_blk, NULL, '{"cells":{"c0":"Ama","c1":"Yes"}}', NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('choice saved', v_o -> 'cells' ->> 'c1', 'Yes');
  v_r := pg_temp.try(v_a, format('SELECT public.save_planning_rich_item(%L, %L, 1, %L::jsonb, NULL)',
    v_row, v_blk, '{"cells":{"c1":"Maybe"}}'));
  PERFORM pg_temp.want('not an option', (v_r LIKE '%"column": "c1"%' OR v_r LIKE '%"column":"c1"%')::text, 'true');
  v_r := pg_temp.try(v_a, format('SELECT public.save_planning_rich_item(%L, %L, 1, %L::jsonb, NULL)',
    v_row, v_blk, '{"cells":{"c1":true}}'));
  PERFORM pg_temp.want('not a string', (v_r LIKE '%invalid_input%')::text, 'true');
  PERFORM pg_temp.as_user(v_a);
  v_o := public.save_planning_rich_item(v_row, v_blk, 1, '{"cells":{"c1":null}}', NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('cleared', v_o -> 'cells' ->> 'c1', NULL);
  -- 500 rows, then limit.
  FOR i IN 2..500 LOOP
    INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, cells)
    VALUES (gen_random_uuid(), v_rel, v_blk, 'r' || lpad(i::text, 4, '0'), '{}');
  END LOOP;
  v_r := pg_temp.try(v_a, format('SELECT public.save_planning_rich_item(%L, %L, NULL, %L::jsonb, NULL)',
    gen_random_uuid(), v_blk, '{"cells":{"c0":"x"}}'));
  PERFORM pg_temp.want('501st refused', (v_r LIKE '%limit_reached%' AND v_r LIKE '%table_rows%')::text, 'true');
END $$;

-- move_keeps_every_answer. planning_v2_move_wedding_guests is the one-off
-- historic helper (round 6); it still matches seed_key/gallery_key 'wedding'.
-- Since 20261214103000 seed_key 'wedding' is refused by the CHECK and every
-- such key became 'events', so the fixture is a pre-rename gallery-made
-- Wedding (gallery_key has no allow-list), and an Events table is untouched.
DO $$
DECLARE v_rel uuid := pg_temp.couple('tc2'); v_a uuid; v_e uuid; v_blk uuid; v_cols text; v_n int;
        v_both uuid; v_inv uuid; v_com uuid; v_none uuid; v_empty uuid; v_ren uuid; v_oth uuid; v_v int;
        v_ev uuid; v_cat uuid;
BEGIN
  v_a := pg_temp.a(v_rel);
  BEGIN
    PERFORM pg_temp.cat(v_rel, 'tc2 old seed', 'wedding');
    RAISE EXCEPTION 'CONTRACT VIOLATED: seed_key wedding accepted';
  EXCEPTION WHEN check_violation THEN NULL;
  END;
  v_cat := pg_temp.cat(v_rel, 'tc2 wed');
  UPDATE public.planning_categories SET gallery_key = 'wedding' WHERE id = v_cat;
  v_e := pg_temp.entry(v_rel, v_cat, 'tc2 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'tc2 guests', 'table',
    '{"title":"Guests","columns":[{"key":"c0","label":"Name","type":"text","hint":"Ama Owusu"},{"key":"c1","label":"Invited","type":"check"},{"key":"c2","label":"Coming","type":"check"},{"key":"c3","label":"Plus one","type":"check"},{"key":"c6","label":"Table no.","type":"number"}]}');
  v_both := pg_temp.item(v_rel, v_blk, 'tc2 both');
  UPDATE public.planning_block_items SET cells = '{"c0":"Esi","c1":true,"c2":true,"c3":true,"c6":4}' WHERE id = v_both;
  v_inv := pg_temp.item(v_rel, v_blk, 'tc2 inv');
  UPDATE public.planning_block_items SET cells = '{"c0":"Kojo","c1":true,"c2":false}' WHERE id = v_inv;
  v_com := pg_temp.item(v_rel, v_blk, 'tc2 com');
  UPDATE public.planning_block_items SET cells = '{"c0":"Yaw","c2":true}' WHERE id = v_com;
  v_none := pg_temp.item(v_rel, v_blk, 'tc2 none');
  UPDATE public.planning_block_items SET cells = '{"c0":"Abena","c6":2}' WHERE id = v_none;
  v_empty := pg_temp.item(v_rel, v_blk, 'tc2 empty');
  UPDATE public.planning_block_items SET cells = NULL WHERE id = v_empty;
  -- Untouched: a renamed pair, and a table in another category.
  v_ren := pg_temp.block(v_rel, v_e, 'tc2 renamed', 'table',
    '{"title":"Guests","columns":[{"key":"c0","label":"Name","type":"text"},{"key":"c1","label":"Coming?","type":"check"},{"key":"c2","label":"Invited","type":"check"}]}');
  v_oth := pg_temp.block(v_rel, pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'tc2 other'), 'tc2 other plan'), 'tc2 oth', 'table',
    '{"title":"Guests","columns":[{"key":"c0","label":"Name","type":"text"},{"key":"c1","label":"Invited","type":"check"},{"key":"c2","label":"Coming","type":"check"}]}');
  v_ev := pg_temp.block(v_rel, pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'tc2 events', 'events'), 'tc2 events plan'), 'tc2 ev', 'table',
    '{"title":"Guests","columns":[{"key":"c0","label":"Name","type":"text"},{"key":"c1","label":"Invited","type":"check"},{"key":"c2","label":"Coming","type":"check"}]}');
  v_v := (SELECT version FROM public.planning_blocks WHERE id = v_blk);
  PERFORM public.planning_v2_move_wedding_guests();
  SELECT string_agg(c ->> 'label' || ':' || (c ->> 'type'), ',' ORDER BY o) INTO v_cols
    FROM public.planning_blocks b, jsonb_array_elements(b.payload -> 'columns') WITH ORDINALITY x(c, o) WHERE b.id = v_blk;
  PERFORM pg_temp.want('columns', v_cols, 'Name:text,RSVP:choice,Meal:choice,Plus one:check,Table no.:number');
  PERFORM pg_temp.want('block version', (SELECT version FROM public.planning_blocks WHERE id = v_blk)::text, (v_v + 1)::text);
  PERFORM pg_temp.want('rsvp options', (SELECT c -> 'options' FROM public.planning_blocks b,
    jsonb_array_elements(b.payload -> 'columns') c WHERE b.id = v_blk AND c ->> 'label' = 'RSVP')::text,
    '["Invited", "Coming", "Not coming", "No reply"]');
  PERFORM pg_temp.want('meal options', (SELECT c -> 'options' FROM public.planning_blocks b,
    jsonb_array_elements(b.payload -> 'columns') c WHERE b.id = v_blk AND c ->> 'label' = 'Meal')::text,
    '["Meat", "Fish", "Vegetarian", "Child''s meal"]');
  PERFORM pg_temp.want('rsvp key free', (SELECT c ->> 'key' FROM public.planning_blocks b,
    jsonb_array_elements(b.payload -> 'columns') c WHERE b.id = v_blk AND c ->> 'label' = 'RSVP'), 'c4');
  PERFORM pg_temp.want('both -> Coming', (SELECT cells::text FROM public.planning_block_items WHERE id = v_both),
    '{"c0": "Esi", "c3": true, "c4": "Coming", "c6": 4}');
  PERFORM pg_temp.want('invited', (SELECT cells ->> 'c4' FROM public.planning_block_items WHERE id = v_inv), 'Invited');
  PERFORM pg_temp.want('invited no old', (SELECT (cells ? 'c1' OR cells ? 'c2')::text FROM public.planning_block_items WHERE id = v_inv), 'false');
  PERFORM pg_temp.want('coming only', (SELECT cells ->> 'c4' FROM public.planning_block_items WHERE id = v_com), 'Coming');
  PERFORM pg_temp.want('neither', (SELECT cells::text FROM public.planning_block_items WHERE id = v_none), '{"c0": "Abena", "c6": 2}');
  PERFORM pg_temp.want('empty', (SELECT cells::text FROM public.planning_block_items WHERE id = v_empty), NULL);
  PERFORM pg_temp.want('row count', (SELECT count(*)::text FROM public.planning_block_items WHERE block_id = v_blk AND deleted_at IS NULL), '5');
  PERFORM pg_temp.want('renamed untouched', (SELECT jsonb_array_length(payload -> 'columns')::text FROM public.planning_blocks WHERE id = v_ren), '3');
  PERFORM pg_temp.want('other untouched', (SELECT payload -> 'columns' -> 1 ->> 'label' FROM public.planning_blocks WHERE id = v_oth), 'Invited');
  PERFORM pg_temp.want('events table untouched (the helper is historic)',
    (SELECT payload -> 'columns' -> 1 ->> 'label' FROM public.planning_blocks WHERE id = v_ev), 'Invited');
  PERFORM pg_temp.want('second run', public.planning_v2_move_wedding_guests()::text, '0');
  -- The budget's table source adds only money cells.
  v_oth := pg_temp.block(v_rel, v_e, 'tc2 budget', 'budget', jsonb_build_object('source_block_id', v_blk));
  PERFORM pg_temp.want('choice adds nothing', (SELECT public.planning_v2_block_computed(b) ->> 'spent_minor'
    FROM public.planning_blocks b WHERE b.id = v_oth), '0');
END $$;

-- The starter: Events (was Wedding v2) keeps the RSVP / Meal guests table.
DO $$
DECLARE v_rel uuid := pg_temp.couple('tc3'); v_cols text;
BEGIN
  -- v4 (20270110101100): Suppliers added.
  PERFORM pg_temp.want('events v4', (SELECT version::text FROM public.planning_starter_templates WHERE seed_key = 'events'), '4');
  PERFORM pg_temp.want('no wedding starter', (SELECT count(*)::text FROM public.planning_starter_templates WHERE seed_key = 'wedding'), '0');
  SELECT string_agg(c ->> 'key' || ':' || (c ->> 'label'), ',' ORDER BY o) INTO v_cols
    FROM public.planning_starter_templates t, jsonb_array_elements(t.blocks) b,
         jsonb_array_elements(b -> 'payload' -> 'columns') WITH ORDINALITY x(c, o)
   WHERE t.seed_key = 'events' AND b ->> 'type' = 'table';
  PERFORM pg_temp.want('starter guests', v_cols, 'c0:Name,c4:RSVP,c5:Meal,c3:Plus one');
  PERFORM pg_temp.want('starter other blocks', (SELECT string_agg(b ->> 'type', ',' ORDER BY o)
    FROM public.planning_starter_templates t, jsonb_array_elements(t.blocks) WITH ORDINALITY x(b, o) WHERE t.seed_key = 'events'),
    'date,countdown,budget,expenses,checklist,contacts,table,link');
END $$;

ROLLBACK;
