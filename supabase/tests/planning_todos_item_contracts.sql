-- supabase/tests/planning_todos_item_contracts.sql
-- Round 1 Task 9 (20261205100600_planning_todos_item_details): each To-dos
-- row carries the item object's fields (notes, sub-steps, repeat, ask,
-- cheers, created_at/by) so the To-dos row shows the same meta line as the
-- checklist; the To-dos fields themselves are unchanged. One BEGIN ...
-- ROLLBACK. attune_spec3a only, after 20261205100610.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('t9');
  v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_it uuid; v jsonb; r jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 't9 cat'), 't9 plan');
  v_blk := pg_temp.block(v_rel, v_e, 't9 list');
  v_it := pg_temp.item(v_rel, v_blk, 'Call the plumber', v_a, DATE '2026-12-10', v_a);
  PERFORM pg_temp.upd(v_a, v_it, '{"notes":"after 5","important":true,"repeat":{"freq":"weekly"},
    "subitems":[{"id":"00000000-0000-4000-8000-000000000001","text":"find the number","done":true}]}');
  PERFORM pg_temp.as_user(v_a);
  v := public.list_planning_todos(v_rel);
  PERFORM pg_temp.no_user();
  SELECT t INTO r FROM jsonb_array_elements(v -> 'todos') t WHERE t ->> 'id' = v_it::text;
  PERFORM pg_temp.want('todo kept', r ->> 'kind', 'todo');
  PERFORM pg_temp.want('entry kept', r ->> 'entry_id', v_e::text);
  PERFORM pg_temp.want('category kept', r -> 'category' ->> 'id', (SELECT category_id::text FROM public.planning_entries WHERE id = v_e));
  PERFORM pg_temp.want('notes', r ->> 'notes', 'after 5');
  PERFORM pg_temp.want('important', r ->> 'important', 'true');
  PERFORM pg_temp.want('repeat', r -> 'repeat_rule' ->> 'freq', 'weekly');
  PERFORM pg_temp.want('steps', jsonb_array_length(r -> 'subitems')::text, '1');
  PERFORM pg_temp.want('created_by', r ->> 'created_by', v_a::text);
  PERFORM pg_temp.want('sort_key', (r ? 'sort_key')::text, 'true');
  PERFORM pg_temp.want('cheered_by', jsonb_typeof(r -> 'cheered_by'), 'array');
END $$;

\echo 'planning_todos_item_contracts: PASS'
ROLLBACK;
