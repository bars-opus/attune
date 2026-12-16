-- supabase/tests/planning_baby_names_contracts.sql
-- Round 6 Task 5 (docs/superpowers/plans/2026-12-05-planning-workspace-round6.md):
-- Baby names move to the private pick list. Starter v2 uses a pick_list;
-- existing "Names we like" tables convert in place, every typed name kept,
-- and a "We both love it" tick becomes a heart from each of you (a match).
-- One BEGIN ... ROLLBACK. attune_spec3a only.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.view(p_user uuid, p_id uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.planning_v2_item_object(p_id);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('bn1'); v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_oth uuid;
        v_esi uuid; v_kw uuid; v_empty uuid; v_long uuid; v_only uuid; v_bv int;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'bn1 baby', 'baby'), 'bn1 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'bn1 names', 'table',
    '{"title":"Names we like","columns":[{"key":"c0","label":"Name","type":"text","hint":"Esi"},{"key":"c1","label":"We both love it","type":"check"},{"key":"c2","label":"Meaning","type":"text"}]}');
  v_esi := pg_temp.item(v_rel, v_blk, 'bn1 esi');
  UPDATE public.planning_block_items SET text = NULL, cells = '{"c0":"Esi","c1":true,"c2":"Born on Sunday"}' WHERE id = v_esi;
  v_kw := pg_temp.item(v_rel, v_blk, 'bn1 kw');
  UPDATE public.planning_block_items SET text = NULL, cells = '{"c0":"Kwame","c1":false}' WHERE id = v_kw;
  v_empty := pg_temp.item(v_rel, v_blk, 'bn1 empty');
  UPDATE public.planning_block_items SET text = NULL, cells = '{"c0":"  ","c1":false}' WHERE id = v_empty;
  v_long := pg_temp.item(v_rel, v_blk, 'bn1 long');
  UPDATE public.planning_block_items SET text = NULL, cells = jsonb_build_object('c0', repeat('y', 150)) WHERE id = v_long;
  v_only := pg_temp.item(v_rel, v_blk, 'bn1 only');
  UPDATE public.planning_block_items SET text = NULL, cells = '{"c2":"Strong"}' WHERE id = v_only;
  v_oth := pg_temp.block(v_rel, pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'bn1 other'), 'bn1 other plan'), 'bn1 oth', 'table',
    '{"title":"Names we like","columns":[{"key":"c0","label":"Name","type":"text"}]}');
  v_bv := (SELECT version FROM public.planning_blocks WHERE id = v_blk);
  PERFORM pg_temp.want('moved', (public.planning_v2_move_baby_names() >= 1)::text, 'true');
  PERFORM pg_temp.want('type', (SELECT block_type || ':' || (payload::text) FROM public.planning_blocks WHERE id = v_blk),
    'pick_list:{"kind": "names", "title": "Names we like"}');
  PERFORM pg_temp.want('version', (SELECT version FROM public.planning_blocks WHERE id = v_blk)::text, (v_bv + 1)::text);
  PERFORM pg_temp.want('esi', (SELECT text || '|' || notes || '|' || coalesce(cells::text, '-') FROM public.planning_block_items WHERE id = v_esi),
    'Esi|Meaning: Born on Sunday|-');
  PERFORM pg_temp.want('esi matched for A', pg_temp.view(v_a, v_esi) ->> 'matched', 'true');
  PERFORM pg_temp.want('esi matched for B', pg_temp.view(v_b, v_esi) ->> 'matched', 'true');
  PERFORM pg_temp.want('kwame no hearts', (SELECT count(*)::text FROM public.planning_item_likes WHERE item_id = v_kw), '0');
  PERFORM pg_temp.want('kwame text', (SELECT text FROM public.planning_block_items WHERE id = v_kw), 'Kwame');
  PERFORM pg_temp.want('empty deleted', (SELECT (deleted_at IS NOT NULL)::text FROM public.planning_block_items WHERE id = v_empty), 'true');
  PERFORM pg_temp.want('long cut', (SELECT char_length(text)::text FROM public.planning_block_items WHERE id = v_long), '120');
  PERFORM pg_temp.want('long kept in notes', (SELECT notes FROM public.planning_block_items WHERE id = v_long), repeat('y', 150));
  PERFORM pg_temp.want('first text cell is the name', (SELECT text || '|' || coalesce(notes, '-') FROM public.planning_block_items WHERE id = v_only), 'Strong|-');
  PERFORM pg_temp.want('names hide the adder', pg_temp.view(v_b, v_kw) ->> 'created_by', NULL);
  PERFORM pg_temp.want('other untouched', (SELECT block_type FROM public.planning_blocks WHERE id = v_oth), 'table');
  PERFORM pg_temp.want('second run', public.planning_v2_move_baby_names()::text, '0');
END $$;

DO $$
BEGIN
  -- v3 (20261214103100): the Hospital bag and Nursery start filled.
  -- v4 (20270110101100): a Contacts block after the Hospital bag.
  PERFORM pg_temp.want('baby v4', (SELECT version::text FROM public.planning_starter_templates WHERE seed_key = 'baby'), '4');
  PERFORM pg_temp.want('baby hospital bag, in three parts', (SELECT string_agg(DISTINCT i ->> 'section', '|')
    FROM public.planning_starter_templates t, jsonb_array_elements(t.blocks) b, jsonb_array_elements(b -> 'items') i
    WHERE t.seed_key = 'baby' AND b -> 'payload' ->> 'title' = 'Hospital bag'),
    'For baby|For mum|For the birth partner');
  PERFORM pg_temp.want('baby list sizes', (SELECT string_agg((b -> 'payload' ->> 'title') || ':' || jsonb_array_length(b -> 'items'), ',' ORDER BY o)
    FROM public.planning_starter_templates t, jsonb_array_elements(t.blocks) WITH ORDINALITY x(b, o)
    WHERE t.seed_key = 'baby' AND b ->> 'type' = 'checklist'),
    'Hospital bag:15,Nursery:10');
  PERFORM pg_temp.want('baby blocks', (SELECT string_agg(b ->> 'type', ',' ORDER BY o)
    FROM public.planning_starter_templates t, jsonb_array_elements(t.blocks) WITH ORDINALITY x(b, o) WHERE t.seed_key = 'baby'),
    'date,countdown,checklist,contacts,checklist,pick_list,budget,text');
  PERFORM pg_temp.want('baby pick', (SELECT (b -> 'payload')::text FROM public.planning_starter_templates t,
    jsonb_array_elements(t.blocks) b WHERE t.seed_key = 'baby' AND b ->> 'type' = 'pick_list'),
    '{"kind": "names", "title": "Names we like"}');
  PERFORM pg_temp.want('gallery baby = starter',
    ((SELECT blocks FROM public.planning_starter_templates WHERE seed_key = 'baby')
      = (SELECT blocks FROM public.planning_gallery_templates WHERE key = 'baby'))::text, 'true');
  PERFORM pg_temp.want('auth move', has_function_privilege('authenticated', 'public.planning_v2_move_baby_names()', 'EXECUTE')::text, 'false');
END $$;

ROLLBACK;
