-- supabase/tests/planning_item_ask_contracts.sql
-- Round 1 Task 2 (20261205100100_planning_item_ask): "Ask {partner}" puts
-- an item on the partner with ask_state 'pending' and one push; the asked
-- person accepts (no push) or hands it back with an optional note (push to
-- the asker); assigning an item to the partner pushes once per version;
-- an answer after the asker reassigned is stale. Push copy is the server's,
-- never item text. One BEGIN ... ROLLBACK. attune_spec3a only, after 100110.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.pushes(p_user uuid, p_item uuid) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(string_agg(metadata ->> 'body', ' | ' ORDER BY created_at, id), '')
  FROM public.scheduled_notifications
  WHERE user_id = p_user AND metadata ->> 'item_id' = p_item::text $$;

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('k1');
  v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_it uuid; v jsonb; v_n jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);       -- a = "Ama Mensah", b = "Kofi"
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'k1 cat'), 'k1 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'k1 list');
  v_it := pg_temp.item(v_rel, v_blk, 'Call the plumber', v_a);

  -- Ama asks Kofi.
  PERFORM pg_temp.as_user(v_a);
  v := public.ask_planning_item(v_it, pg_temp.ver(v_it));
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('ask assigns partner', v ->> 'assigned_to', v_b::text);
  PERFORM pg_temp.want('ask pending', v ->> 'ask_state', 'pending');
  PERFORM pg_temp.want('asked_by', v ->> 'asked_by', v_a::text);
  PERFORM pg_temp.want('ask push', pg_temp.pushes(v_b, v_it), 'Ama asked you to take something on.');
  SELECT metadata INTO v_n FROM public.scheduled_notifications WHERE user_id = v_b AND metadata ->> 'item_id' = v_it::text;
  PERFORM pg_temp.want('push title', v_n ->> 'title', 'To-dos');
  PERFORM pg_temp.want('push type', v_n ->> 'type', 'planning_entry');
  PERFORM pg_temp.want('push entry', v_n ->> 'entry_id', v_e::text);
  PERFORM pg_temp.want('no item text in push', (v_n::text LIKE '%plumber%')::text, 'false');
  PERFORM pg_temp.want('asker gets nothing', pg_temp.pushes(v_a, v_it), '');

  -- The asker cannot answer their own ask.
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('asker answers',
    pg_temp.err(format('SELECT public.answer_planning_item_ask(%L, %s, true, NULL)', v_it, pg_temp.ver(v_it))),
    'planning:invalid_input');
  PERFORM pg_temp.no_user();

  -- Kofi hands it back with a note; Ama is told, without the note's words.
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('note 121',
    pg_temp.err(format('SELECT public.answer_planning_item_ask(%L, %s, false, %L)', v_it, pg_temp.ver(v_it), repeat('n', 121))),
    'planning:invalid_input');
  v := public.answer_planning_item_ask(v_it, pg_temp.ver(v_it), false, 'Busy this week');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('handed back to asker', v ->> 'assigned_to', v_a::text);
  PERFORM pg_temp.want('returned', v ->> 'ask_state', 'returned');
  PERFORM pg_temp.want('note kept', v ->> 'ask_note', 'Busy this week');
  PERFORM pg_temp.want('hand-back push', pg_temp.pushes(v_a, v_it), 'Kofi handed something back.');

  -- Not pending any more: a second answer is refused.
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('answer when not pending',
    pg_temp.err(format('SELECT public.answer_planning_item_ask(%L, %s, true, NULL)', v_it, pg_temp.ver(v_it))),
    'planning:invalid_input');
  PERFORM pg_temp.no_user();

  -- Ask again; Kofi accepts: his, no ask left, no push.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.ask_planning_item(v_it, pg_temp.ver(v_it));
  PERFORM pg_temp.as_user(v_b);
  v := public.answer_planning_item_ask(v_it, pg_temp.ver(v_it), true, NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('accepted: Kofi', v ->> 'assigned_to', v_b::text);
  PERFORM pg_temp.want('accepted: no state', v ->> 'ask_state', NULL);
  PERFORM pg_temp.want('accepted: no note', v ->> 'ask_note', NULL);
  PERFORM pg_temp.want('accept sends nothing', pg_temp.pushes(v_a, v_it), 'Kofi handed something back.');
END $$;

-- answer_after_reassign_is_stale; assignment pushes.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('k2');
  v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_it uuid; v_it2 uuid; v_old int; v jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'k2 cat'), 'k2 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'k2 list');
  v_it := pg_temp.item(v_rel, v_blk, 'Bins', v_a);

  PERFORM pg_temp.as_user(v_a);
  PERFORM public.ask_planning_item(v_it, pg_temp.ver(v_it));
  PERFORM pg_temp.no_user();
  v_old := pg_temp.ver(v_it);
  -- Ama changes her mind and takes it herself.
  v := pg_temp.upd(v_a, v_it, '{}', v_a, false);
  PERFORM pg_temp.want('reassign clears the ask', v ->> 'ask_state', NULL);
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('answer_after_reassign_is_stale',
    pg_temp.err(format('SELECT public.answer_planning_item_ask(%L, %s, true, NULL)', v_it, v_old)),
    'planning:stale_version');
  PERFORM pg_temp.no_user();

  -- Assigning to self or nobody: no push. To the partner: one push per version.
  v_it2 := pg_temp.item(v_rel, v_blk, 'Groceries run', v_a);
  PERFORM pg_temp.upd(v_a, v_it2, '{}', v_a, false);
  PERFORM pg_temp.upd(v_a, v_it2, '{}', NULL, false);
  PERFORM pg_temp.want('self / nobody: no push', pg_temp.pushes(v_b, v_it2), '');
  PERFORM pg_temp.upd(v_a, v_it2, '{}', v_b, false);
  PERFORM pg_temp.want('assigned push', pg_temp.pushes(v_b, v_it2), 'Ama gave you something to do.');
  -- Saved again, still Kofi's: no second push (only a change of assignee tells).
  PERFORM pg_temp.upd(v_a, v_it2, '{"notes":"x"}');
  PERFORM pg_temp.want('unchanged assignee: no push', pg_temp.pushes(v_b, v_it2), 'Ama gave you something to do.');
  -- Kofi assigning it to himself tells nobody.
  PERFORM pg_temp.upd(v_b, v_it2, '{}', v_b, false);
  PERFORM pg_temp.want('own pick: no push to Ama', pg_temp.pushes(v_a, v_it2), '');

  -- Grants.
  PERFORM pg_temp.want('ask grant', has_function_privilege('authenticated', 'public.ask_planning_item(uuid,int)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('ask anon', has_function_privilege('anon', 'public.ask_planning_item(uuid,int)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('answer grant', has_function_privilege('authenticated', 'public.answer_planning_item_ask(uuid,int,boolean,text)', 'EXECUTE')::text, 'true');
END $$;

-- An item with no partner to ask (a non-checklist) and a stranger.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('k3'); v_other uuid := pg_temp.couple('k3-o');
  v_e uuid; v_blk uuid; v_it uuid;
BEGIN
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'k3 cat'), 'k3 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'k3 list');
  v_it := pg_temp.item(v_rel, v_blk, 'x');
  PERFORM pg_temp.as_user(pg_temp.a(v_other));
  PERFORM pg_temp.want('stranger ask',
    (pg_temp.err(format('SELECT public.ask_planning_item(%L, %s)', v_it, pg_temp.ver(v_it)))
       IN ('planning:not_found', 'planning:forbidden'))::text, 'true');
  PERFORM pg_temp.no_user();
END $$;

\echo 'planning_item_ask_contracts: PASS'
ROLLBACK;
