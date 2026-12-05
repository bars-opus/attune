-- supabase/tests/planning_item_cheers_contracts.sql
-- Round 1 Task 3 (20261205100200_planning_item_cheers): a quiet "cheer" on
-- the partner's ticked item. Allowed only when the item is ticked and
-- checked_by is the caller's partner; on is idempotent, off removes;
-- unticking deletes the cheers (trigger); the item object carries
-- cheered_by as an array of user ids, never a count. No push.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 100210.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('c1');
  v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_it uuid; v_open uuid; v jsonb;
  v_push int;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'c1 cat'), 'c1 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'c1 list');
  v_it := pg_temp.item(v_rel, v_blk, 'Book the table', v_a);
  v_open := pg_temp.item(v_rel, v_blk, 'Still open', v_a);
  SELECT count(*) INTO v_push FROM public.scheduled_notifications;

  -- Kofi ticks; Ama cheers.
  UPDATE public.planning_block_items SET checked_at = now(), checked_by = v_b WHERE id = v_it;
  PERFORM pg_temp.as_user(v_a);
  v := public.set_planning_item_cheer(v_it, true);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('cheered_by has Ama', v -> 'cheered_by' ->> 0, v_a::text);
  PERFORM pg_temp.want('cheered_by is an array', jsonb_typeof(v -> 'cheered_by'), 'array');
  PERFORM pg_temp.want('one cheer', jsonb_array_length(v -> 'cheered_by')::text, '1');
  PERFORM pg_temp.want('no count field', (v ? 'cheer_count' OR v ? 'cheers')::text, 'false');

  -- On again: idempotent.
  PERFORM pg_temp.as_user(v_a);
  v := public.set_planning_item_cheer(v_it, true);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('on twice still one', jsonb_array_length(v -> 'cheered_by')::text, '1');
  PERFORM pg_temp.want('one row', (SELECT count(*) FROM public.planning_item_cheers WHERE item_id = v_it)::text, '1');

  -- The item object read carries it too.
  PERFORM pg_temp.want('read carries cheered_by', public.planning_v2_item_object(v_it) -> 'cheered_by' ->> 0, v_a::text);
  PERFORM pg_temp.want('open item: empty array', public.planning_v2_item_object(v_open) ->> 'cheered_by', '[]');

  -- Kofi cannot cheer his own tick.
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('own tick refused', pg_temp.err(format('SELECT public.set_planning_item_cheer(%L, true)', v_it)),
    'planning:invalid_input');
  PERFORM pg_temp.no_user();

  -- An open item cannot be cheered.
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('open item refused', pg_temp.err(format('SELECT public.set_planning_item_cheer(%L, true)', v_open)),
    'planning:invalid_input');
  -- Ama's own tick cannot be cheered by Ama.
  PERFORM pg_temp.no_user();
  UPDATE public.planning_block_items SET checked_at = now(), checked_by = v_a WHERE id = v_open;
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('caller tick refused', pg_temp.err(format('SELECT public.set_planning_item_cheer(%L, true)', v_open)),
    'planning:invalid_input');
  PERFORM pg_temp.no_user();

  -- Off removes it (and is harmless when repeated).
  PERFORM pg_temp.as_user(v_a);
  v := public.set_planning_item_cheer(v_it, false);
  PERFORM pg_temp.want('off removes', v ->> 'cheered_by', '[]');
  v := public.set_planning_item_cheer(v_it, false);
  PERFORM pg_temp.want('off twice ok', v ->> 'cheered_by', '[]');
  v := public.set_planning_item_cheer(v_it, true);
  PERFORM pg_temp.no_user();

  -- Unticking deletes the cheers.
  UPDATE public.planning_block_items SET checked_at = NULL, checked_by = NULL WHERE id = v_it;
  PERFORM pg_temp.want('untick deletes cheers', (SELECT count(*) FROM public.planning_item_cheers WHERE item_id = v_it)::text, '0');
  -- Re-ticking by the partner does not bring it back.
  UPDATE public.planning_block_items SET checked_at = now(), checked_by = v_b WHERE id = v_it;
  PERFORM pg_temp.want('retick starts clean', public.planning_v2_item_object(v_it) ->> 'cheered_by', '[]');

  -- A deleted item is not found.
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = v_it;
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('deleted item', pg_temp.err(format('SELECT public.set_planning_item_cheer(%L, true)', v_it)),
    'planning:not_found');
  PERFORM pg_temp.no_user();

  -- No push of any kind.
  PERFORM pg_temp.want('no push', (SELECT count(*) FROM public.scheduled_notifications)::text, v_push::text);
END $$;

-- A stranger, a null flag, grants and RLS.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('c2'); v_other uuid := pg_temp.couple('c2-o');
  v_e uuid; v_blk uuid; v_it uuid;
BEGIN
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'c2 cat'), 'c2 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'c2 list');
  v_it := pg_temp.item(v_rel, v_blk, 'Thing');
  UPDATE public.planning_block_items SET checked_at = now(), checked_by = pg_temp.b(v_rel) WHERE id = v_it;
  PERFORM pg_temp.as_user(pg_temp.a(v_other));
  PERFORM pg_temp.want('stranger cheer',
    (pg_temp.err(format('SELECT public.set_planning_item_cheer(%L, true)', v_it))
       IN ('planning:not_found', 'planning:forbidden'))::text, 'true');
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM pg_temp.want('null flag', pg_temp.err(format('SELECT public.set_planning_item_cheer(%L, NULL)', v_it)),
    'planning:invalid_input');
  PERFORM pg_temp.no_user();

  PERFORM pg_temp.want('cheer grant', has_function_privilege('authenticated', 'public.set_planning_item_cheer(uuid,boolean)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('cheer anon', has_function_privilege('anon', 'public.set_planning_item_cheer(uuid,boolean)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('table rls', (SELECT relrowsecurity FROM pg_class WHERE oid = 'public.planning_item_cheers'::regclass)::text, 'true');
  PERFORM pg_temp.want('table no authenticated', has_table_privilege('authenticated', 'public.planning_item_cheers', 'SELECT')::text, 'false');
  PERFORM pg_temp.want('table no anon', has_table_privilege('anon', 'public.planning_item_cheers', 'SELECT')::text, 'false');
END $$;

\echo 'planning_item_cheers_contracts: PASS'
ROLLBACK;
