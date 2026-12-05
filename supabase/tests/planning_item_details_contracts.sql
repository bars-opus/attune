-- supabase/tests/planning_item_details_contracts.sql
-- Round 1 Task 1 (20261205100000_planning_item_details): checklist items
-- carry notes, quantity + unit, important and sub-steps through the one
-- update RPC (p_details: missing key = unchanged, JSON null = cleared);
-- the item read returns them with created_at / created_by; tables hold 500
-- rows; the flags are seeded. One BEGIN ... ROLLBACK. attune_spec3a only,
-- after 20261205100010.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('d1');
  v_other uuid := pg_temp.couple('d1-other');
  v_a uuid; v_b uuid; v_cat uuid; v_e uuid; v_blk uuid; v_tbl uuid; v_it uuid; v_row uuid;
  v jsonb; i int;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_cat := pg_temp.cat(v_rel, 'd1 cat');
  v_e := pg_temp.entry(v_rel, v_cat, 'd1 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'd1 list');
  v_it := pg_temp.item(v_rel, v_blk, 'Milk', v_a);

  -- Round trip.
  v := pg_temp.upd(v_b, v_it, jsonb_build_object(
         'notes', 'Semi-skimmed', 'quantity', 2.5, 'unit', 'kg', 'important', true,
         'subitems', jsonb_build_array(
           jsonb_build_object('id', pg_temp.id('s1'), 'text', 'Check fridge', 'done', true),
           jsonb_build_object('id', pg_temp.id('s2'), 'text', 'Buy', 'done', false))));
  PERFORM pg_temp.want('notes', v ->> 'notes', 'Semi-skimmed');
  PERFORM pg_temp.want('quantity', v ->> 'quantity', '2.50');
  PERFORM pg_temp.want('unit', v ->> 'unit', 'kg');
  PERFORM pg_temp.want('important', v ->> 'important', 'true');
  PERFORM pg_temp.want('subitems', (jsonb_array_length(v -> 'subitems'))::text, '2');
  PERFORM pg_temp.want('subitem text', v -> 'subitems' -> 0 ->> 'text', 'Check fridge');
  PERFORM pg_temp.want('created_by', v ->> 'created_by', v_a::text);
  PERFORM pg_temp.want('created_at present', (v ? 'created_at')::text, 'true');

  -- Missing keys keep, null clears.
  v := pg_temp.upd(v_a, v_it, '{"notes": null}');
  PERFORM pg_temp.want('notes cleared', v ->> 'notes', NULL);
  PERFORM pg_temp.want('quantity kept', v ->> 'quantity', '2.50');
  PERFORM pg_temp.want('important kept', v ->> 'important', 'true');
  v := pg_temp.upd(v_a, v_it, '{"important": null, "quantity": null, "unit": null}');
  PERFORM pg_temp.want('important null = false', v ->> 'important', 'false');
  PERFORM pg_temp.want('quantity cleared', v ->> 'quantity', NULL);
  v := pg_temp.upd(v_a, v_it, '{}');
  PERFORM pg_temp.want('empty details: subitems kept', (jsonb_array_length(v -> 'subitems'))::text, '2');

  -- Refusals.
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('notes 2001',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''Milk'', NULL, NULL, NULL, %L)',
      v_it, pg_temp.ver(v_it), jsonb_build_object('notes', repeat('é', 2001)))), 'planning:invalid_input');
  PERFORM pg_temp.want('notes 2000 ok',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''Milk'', NULL, NULL, NULL, %L)',
      v_it, pg_temp.ver(v_it), jsonb_build_object('notes', repeat('é', 2000)))), '');
  PERFORM pg_temp.want('21 subitems',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''Milk'', NULL, NULL, NULL, %L)',
      v_it, pg_temp.ver(v_it), jsonb_build_object('subitems',
        (SELECT jsonb_agg(jsonb_build_object('id', gen_random_uuid(), 'text', 's' || g, 'done', false))
           FROM generate_series(1, 21) g)))), 'planning:invalid_input');
  PERFORM pg_temp.want('subitem text 201',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''Milk'', NULL, NULL, NULL, %L)',
      v_it, pg_temp.ver(v_it), jsonb_build_object('subitems', jsonb_build_array(
        jsonb_build_object('id', gen_random_uuid(), 'text', repeat('x', 201), 'done', false))))), 'planning:invalid_input');
  PERFORM pg_temp.want('quantity 0',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''Milk'', NULL, NULL, NULL, %L)',
      v_it, pg_temp.ver(v_it), '{"quantity": 0}')), 'planning:invalid_input');
  PERFORM pg_temp.want('unit 13',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''Milk'', NULL, NULL, NULL, %L)',
      v_it, pg_temp.ver(v_it), jsonb_build_object('unit', repeat('u', 13)))), 'planning:invalid_input');
  PERFORM pg_temp.want('unknown key',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''Milk'', NULL, NULL, NULL, %L)',
      v_it, pg_temp.ver(v_it), '{"colour": "red"}')), 'planning:invalid_input');
  PERFORM pg_temp.want('stale',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''Milk'', NULL, NULL, NULL, ''{}'')',
      v_it, pg_temp.ver(v_it) - 1)), 'planning:stale_version');
  PERFORM pg_temp.no_user();

  -- Not a checklist: refused.
  v_tbl := pg_temp.block(v_rel, v_e, 'd1 table', 'table',
    '{"columns":[{"key":"c0","label":"Name","type":"text"}]}');
  v_row := pg_temp.item(v_rel, v_tbl, 'd1 row');
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('details on a table row',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''x'', NULL, NULL, NULL, %L)',
      v_row, pg_temp.ver(v_row), '{"notes":"n"}')), 'planning:invalid_input');
  PERFORM pg_temp.no_user();

  -- An outsider: refused like the other item RPCs.
  PERFORM pg_temp.as_user(pg_temp.a(v_other));
  PERFORM pg_temp.want('outsider',
    (pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''Milk'', NULL, NULL, NULL, ''{}'')',
      v_it, pg_temp.ver(v_it))) IN ('planning:not_found', 'planning:forbidden'))::text, 'true');
  PERFORM pg_temp.no_user();

  -- Tables hold 500 rows, not 501.
  PERFORM pg_temp.want('limit json', (public.planning_limits() ->> 'table_rows'), '500');
  PERFORM pg_temp.want('item limit', (SELECT max_items::text FROM public.planning_v2_item_limit('table')), '500');

  -- The old signature is gone; grants; flags.
  PERFORM pg_temp.want('old signature dropped',
    (to_regprocedure('public.update_planning_block_item(uuid,int,text,text,uuid,date)') IS NULL)::text, 'true');
  PERFORM pg_temp.want('authenticated executes',
    has_function_privilege('authenticated', 'public.update_planning_block_item(uuid,int,text,text,uuid,date,jsonb)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('anon cannot',
    has_function_privilege('anon', 'public.update_planning_block_item(uuid,int,text,text,uuid,date,jsonb)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('flag r1', (SELECT enabled::text FROM public.feature_flags WHERE key = 'planning_workspace_r1'), 'true');
  PERFORM pg_temp.want('flag activity', (SELECT enabled::text FROM public.feature_flags WHERE key = 'planning_activity_push'), 'true');
END $$;

-- The 500th table row is accepted, the 501st refused (through the RPC that adds rows).
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('d2');
  v_e uuid; v_tbl uuid; v_err text;
BEGIN
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'd2 cat'), 'd2 plan');
  v_tbl := pg_temp.block(v_rel, v_e, 'd2 table', 'table', '{"columns":[{"key":"c0","label":"Name","type":"text"}]}');
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, cells)
  SELECT gen_random_uuid(), v_rel, v_tbl, 'm' || lpad(g::text, 4, '0'), '{"c0":"x"}'
  FROM generate_series(1, 499) g;
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  v_err := pg_temp.err(format('SELECT public.save_planning_rich_item(%L, %L, NULL, ''{"cells":{"c0":"row 500"}}'', NULL)',
    gen_random_uuid(), v_tbl));
  PERFORM pg_temp.want('500th row', v_err, '');
  v_err := pg_temp.err(format('SELECT public.save_planning_rich_item(%L, %L, NULL, ''{"cells":{"c0":"row 501"}}'', NULL)',
    gen_random_uuid(), v_tbl));
  PERFORM pg_temp.want('501st row', v_err, 'planning:limit_reached');
  PERFORM pg_temp.no_user();
END $$;

\echo 'planning_item_details_contracts: PASS'
ROLLBACK;
