-- supabase/tests/planning_itinerary_days_contracts.sql
-- Round 7 Task 1 (docs/superpowers/plans/2026-12-05-planning-workspace-round7.md):
-- a table can be grouped by one of its date columns (payload.group_by);
-- the Trips starter's Itinerary has a date "Day" and is grouped by it.
-- Existing itinerary tables are left as they are. Flag planning_workspace_r7.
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

DO $$
DECLARE v_rel uuid := pg_temp.couple('it1'); v_a uuid; v_e uuid; v_blk uuid := pg_temp.id('it1 tbl');
        v_cols text := '[{"key":"c4","label":"Day","type":"date"},{"key":"c1","label":"Plan","type":"text"},{"key":"c3","label":"Cost","type":"money"}]';
        v_o jsonb; v_r text; v_new uuid := gen_random_uuid(); v_ver int;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'it1 cat'), 'it1 plan');
  -- Grouped by a date column: saved.
  PERFORM pg_temp.want('add grouped', pg_temp.try(v_a, format(
    'SELECT public.add_planning_block(%L, %L, ''table'', %L::jsonb, NULL, NULL, NULL)',
    v_blk, v_e, '{"title":"Itinerary","group_by":"c4","columns":' || v_cols || '}')), '');
  PERFORM pg_temp.want('stored', (SELECT payload ->> 'group_by' FROM public.planning_blocks WHERE id = v_blk), 'c4');
  -- null is fine; refused shapes.
  v_ver := (SELECT version FROM public.planning_blocks WHERE id = v_blk);
  PERFORM pg_temp.want('update null', pg_temp.try(v_a, format(
    'SELECT public.update_planning_block(%L, %s, %L::jsonb, NULL, NULL)',
    v_blk, v_ver, '{"title":"Itinerary","group_by":null,"columns":' || v_cols || '}')), '');
  FOREACH v_r IN ARRAY ARRAY['"c1"', '"c9"', '4', '"C4"'] LOOP
    PERFORM pg_temp.want('refused group_by ' || v_r, (pg_temp.try(v_a, format(
      'SELECT public.add_planning_block(%L, %L, ''table'', %L::jsonb, NULL, NULL, NULL)',
      gen_random_uuid(), v_e, '{"title":"T","group_by":' || v_r || ',"columns":' || v_cols || '}')) LIKE '%group_by%')::text, 'true');
  END LOOP;
  -- Removing the date column while still grouped by it: refused.
  v_ver := (SELECT version FROM public.planning_blocks WHERE id = v_blk);
  PERFORM pg_temp.want('update to group_by c4', pg_temp.try(v_a, format(
    'SELECT public.update_planning_block(%L, %s, %L::jsonb, NULL, NULL)',
    v_blk, v_ver, '{"title":"Itinerary","group_by":"c4","columns":' || v_cols || '}')), '');
  v_ver := (SELECT version FROM public.planning_blocks WHERE id = v_blk);
  PERFORM pg_temp.want('drop grouped column refused', (pg_temp.try(v_a, format(
    'SELECT public.update_planning_block(%L, %s, %L::jsonb, NULL, NULL)',
    v_blk, v_ver, '{"title":"Itinerary","group_by":"c4","columns":[{"key":"c1","label":"Plan","type":"text"}]}')) LIKE '%group_by%')::text, 'true');
  -- Date cells (R1 rule, re-pinned).
  PERFORM pg_temp.as_user(v_a);
  v_o := public.save_planning_rich_item(gen_random_uuid(), v_blk, NULL, '{"cells":{"c4":"2026-03-14","c1":"Beach","c3":5000}}', NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('date cell', v_o -> 'cells' ->> 'c4', '2026-03-14');
  PERFORM pg_temp.want('bad date cell', (pg_temp.try(v_a, format(
    'SELECT public.save_planning_rich_item(%L, %L, NULL, %L::jsonb, NULL)',
    gen_random_uuid(), v_blk, '{"cells":{"c4":"14/03"}}')) LIKE '%invalid_input%')::text, 'true');
  -- Duplicating the plan keeps group_by.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.duplicate_planning_entry(v_e, v_new, 'it1 copy');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('copy keeps group_by', (SELECT payload ->> 'group_by' FROM public.planning_blocks
    WHERE entry_id = v_new AND block_type = 'table' AND deleted_at IS NULL), 'c4');
END $$;

-- The Trips starter v4: the Itinerary has a date Day and is grouped by it; other blocks unchanged.
DO $$
DECLARE s public.planning_starter_templates; v_it jsonb; v_rel uuid := pg_temp.couple('it2'); v_cat uuid; v_tpl uuid := pg_temp.id('it2 tpl');
BEGIN
  SELECT * INTO s FROM public.planning_starter_templates WHERE seed_key = 'trips';
  -- v5 (20270110101100) only adds Trip contacts.
  PERFORM pg_temp.want('trips version', s.version::text, '5');
  SELECT b INTO v_it FROM jsonb_array_elements(s.blocks) b WHERE b ->> 'type' = 'table';
  PERFORM pg_temp.want('group_by', v_it -> 'payload' ->> 'group_by', 'c4');
  PERFORM pg_temp.want('columns', (v_it -> 'payload' -> 'columns')::text,
    '[{"key": "c4", "type": "date", "label": "Day"}, {"key": "c1", "hint": "Beach, then dinner", "type": "text", "label": "Plan"}, {"key": "c2", "hint": "Old town", "type": "text", "label": "Where"}, {"key": "c3", "type": "money", "label": "Cost"}]');
  PERFORM pg_temp.want('other blocks', (SELECT jsonb_agg(b ORDER BY o) FROM jsonb_array_elements(s.blocks) WITH ORDINALITY x(b, o)
                                        WHERE b ->> 'type' <> 'table')::text,
    (SELECT jsonb_agg(b ORDER BY o) FROM jsonb_array_elements('[{"type":"photo","payload":{"title":"Cover"}},{"type":"date_poll","payload":{"title":"Pick dates"}},{"type":"countdown","payload":{}},{"type":"place","payload":{"title":"Destination"}},{"type":"budget","payload":{}},{"type":"expenses","items":[{"text":"Flights"},{"text":"Stay"}],"payload":{}},{"type":"link","payload":{"label":"Places to stay"}},{"type":"contacts","payload":{"title":"Trip contacts"}},{"type":"checklist","items":[{"text":"Passports"},{"text":"Chargers"},{"text":"Toiletries"}],"payload":{"title":"Packing"}},{"type":"text","payload":{"delta":[{"insert":"Notes"},{"insert":"\n","attributes":{"header":2}},{"insert":"\n"}]}}]'::jsonb) WITH ORDINALITY x(b, o))::text);
  PERFORM pg_temp.want('position kept', (SELECT o::text FROM jsonb_array_elements(s.blocks) WITH ORDINALITY x(b, o) WHERE b ->> 'type' = 'table'), '9');
  -- An unedited v3 template re-seeds to v4.
  v_cat := pg_temp.cat(v_rel, 'it2 cat', 'trips');
  INSERT INTO public.planning_entries (id, relationship_id, category_id, is_template, seed_version, title)
  VALUES (v_tpl, v_rel, v_cat, true, 3, 'Trip');
  PERFORM public.planning_v2_ensure_starters(v_rel);
  PERFORM pg_temp.want('reseeded', (SELECT seed_version::text FROM public.planning_entries WHERE id = v_tpl), '5');
  PERFORM pg_temp.want('reseeded grouped', (SELECT payload ->> 'group_by' FROM public.planning_blocks
    WHERE entry_id = v_tpl AND block_type = 'table' AND deleted_at IS NULL), 'c4');
  -- The flag.
  PERFORM pg_temp.want('flag', (SELECT enabled::text FROM public.feature_flags WHERE key = 'planning_workspace_r7'), 'true');
END $$;

-- A grouped table's money still counts in the budget; the date column adds nothing.
DO $$
DECLARE v_rel uuid := pg_temp.couple('it3'); v_a uuid; v_e uuid; v_t uuid := pg_temp.id('it3 t'); v_b uuid := pg_temp.id('it3 b');
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'it3 cat'), 'it3 plan');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(v_t, v_e, 'table',
    '{"title":"Itinerary","group_by":"c4","columns":[{"key":"c4","label":"Day","type":"date"},{"key":"c3","label":"Cost","type":"money"}]}', NULL, NULL, NULL);
  PERFORM public.save_planning_rich_item(gen_random_uuid(), v_t, NULL, '{"cells":{"c4":"2026-03-14","c3":2500}}', NULL);
  PERFORM public.add_planning_block(v_b, v_e, 'budget', jsonb_build_object('source_block_id', v_t), NULL, NULL, NULL);
  PERFORM pg_temp.want('budget sums money only',
    (SELECT public.planning_v2_block_object(v_b) -> 'computed' ->> 'spent_minor'), '2500');
  PERFORM pg_temp.no_user();
END $$;

\echo 'planning itinerary days contracts: PASS'
ROLLBACK;
