-- supabase/tests/planning_take_turns_tick_contracts.sql
-- Round 4 Task 2 (docs/superpowers/plans/2026-12-05-planning-workspace-round4.md):
-- ticking a take-turns occurrence hands the item to the partner of its
-- assignee (strictly, whoever ticked) and clears its ask; no push, no
-- activity. Undo (the ticker's own, within 10 minutes) puts back the date,
-- the assignee and the ask while it's still with the person it turned to.
-- A tick within 2 minutes of the other member's occurrence of the same item
-- does nothing (one occurrence, one turn). Nothing counts turns.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 20261208100110.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.setup(p text) RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE v_rel uuid := pg_temp.couple(p); v_e uuid;
BEGIN
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (pg_temp.a(v_rel), pg_temp.b(v_rel));
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, p || ' cat'), p || ' plan');
  RETURN pg_temp.block(v_rel, v_e, p || ' list');
END $$;
CREATE FUNCTION pg_temp.rel(p_blk uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT relationship_id FROM public.planning_blocks WHERE id = p_blk $$;
CREATE FUNCTION pg_temp.tick(p_user uuid, p_item uuid, p_on boolean) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.set_planning_block_item_checked(p_item, p_on, gen_random_uuid());
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
-- A tick that says which occurrence it saw (Round 4 final I1: p_due_date).
CREATE FUNCTION pg_temp.tickd(p_user uuid, p_item uuid, p_on boolean, p_due date) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.set_planning_block_item_checked(p_item, p_on, gen_random_uuid(), p_due);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
-- A take-turns item written directly (the save rules are Task 1's).
CREATE FUNCTION pg_temp.turns_item(p_rel uuid, p_blk uuid, p_label text, p_due date, p_who uuid,
                                   p_rule jsonb DEFAULT '{"freq":"weekly","turns":true}') RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v uuid := pg_temp.item(p_rel, p_blk, p_label, p_who, p_due, p_who);
BEGIN
  UPDATE public.planning_block_items SET repeat_rule = p_rule WHERE id = v;
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.who(p_item uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT assigned_to FROM public.planning_block_items WHERE id = p_item $$;
CREATE FUNCTION pg_temp.due(p_item uuid) RETURNS date LANGUAGE sql AS $$
  SELECT due_date FROM public.planning_block_items WHERE id = p_item $$;
CREATE FUNCTION pg_temp.occs(p_item uuid) RETURNS text LANGUAGE sql AS $$
  SELECT count(*)::text FROM public.planning_item_occurrences WHERE item_id = p_item $$;
-- Every occurrence of the item, older than 3 minutes (the next tick is a new one).
CREATE FUNCTION pg_temp.age(p_item uuid) RETURNS void LANGUAGE sql AS $$
  UPDATE public.planning_item_occurrences SET done_at = done_at - interval '3 minutes' WHERE item_id = p_item $$;
CREATE FUNCTION pg_temp.today() RETURNS date LANGUAGE sql AS $$
  SELECT (now() AT TIME ZONE 'Africa/Accra')::date $$;

-- Rotation, strict alternation, no push, no activity.
DO $$
DECLARE v_blk uuid := pg_temp.setup('tk1'); v_rel uuid; v_a uuid; v_b uuid; v_it uuid; v_e uuid;
        v_events int; v_o public.planning_item_occurrences;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := (SELECT entry_id FROM public.planning_blocks WHERE id = v_blk);
  v_it := pg_temp.turns_item(v_rel, v_blk, 'tk1 bins', pg_temp.today(), v_a);
  v_events := (SELECT count(*) FROM public.planning_activity_events WHERE entry_id = v_e);

  PERFORM pg_temp.tick(v_a, v_it, true);
  PERFORM pg_temp.want('rotation: next date', pg_temp.due(v_it)::text, (pg_temp.today() + 7)::text);
  PERFORM pg_temp.want('rotation: now Ama''s', pg_temp.who(v_it)::text, v_b::text);
  PERFORM pg_temp.want('rotation: still open',
    (SELECT (checked_at IS NULL)::text FROM public.planning_block_items WHERE id = v_it), 'true');
  SELECT * INTO v_o FROM public.planning_item_occurrences WHERE item_id = v_it;
  PERFORM pg_temp.want('occurrence was for Kofi', v_o.assigned_to::text, v_a::text);
  PERFORM pg_temp.want('occurrence turned to Ama', v_o.turned_to::text, v_b::text);
  PERFORM pg_temp.want('a turn sends no push',
    (SELECT count(*)::text FROM public.scheduled_notifications WHERE source_key LIKE 'planning_assign:' || v_it || '%'), '0');
  PERFORM pg_temp.want('a turn records no activity',
    (SELECT count(*)::int FROM public.planning_activity_events WHERE entry_id = v_e)::text, v_events::text);

  PERFORM pg_temp.age(v_it);
  PERFORM pg_temp.tick(v_b, v_it, true);
  PERFORM pg_temp.want('back to Kofi', pg_temp.who(v_it)::text, v_a::text);
  PERFORM pg_temp.want('two weeks on', pg_temp.due(v_it)::text, (pg_temp.today() + 14)::text);

  -- Not your turn still counts once: Ama ticks on Kofi's turn, it goes to her.
  PERFORM pg_temp.age(v_it);
  PERFORM pg_temp.tick(v_b, v_it, true);
  PERFORM pg_temp.want('strict alternation from the assignee', pg_temp.who(v_it)::text, v_b::text);
END $$;

-- A plain repeat: the owner stays.
DO $$
DECLARE v_blk uuid := pg_temp.setup('tk2'); v_rel uuid; v_a uuid; v_it uuid;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel);
  v_it := pg_temp.turns_item(v_rel, v_blk, 'tk2 pills', pg_temp.today(), v_a, '{"freq":"daily"}');
  PERFORM pg_temp.tick(v_a, v_it, true);
  PERFORM pg_temp.want('plain repeat keeps the owner', pg_temp.who(v_it)::text, v_a::text);
  PERFORM pg_temp.want('plain repeat: no turn',
    (SELECT (turned_to IS NULL)::text FROM public.planning_item_occurrences WHERE item_id = v_it), 'true');
END $$;

-- Ask cleared by the turn, restored by Undo.
DO $$
DECLARE v_blk uuid := pg_temp.setup('tk3'); v_rel uuid; v_a uuid; v_b uuid; v_it uuid; r public.planning_block_items;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_it := pg_temp.turns_item(v_rel, v_blk, 'tk3 laundry', pg_temp.today(), v_a);
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.ask_planning_item(v_it, pg_temp.ver(v_it));
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('asked: Ama''s now', pg_temp.who(v_it)::text, v_b::text);

  PERFORM pg_temp.tick(v_b, v_it, true);
  SELECT * INTO r FROM public.planning_block_items WHERE id = v_it;
  PERFORM pg_temp.want('the turn takes it to Kofi', r.assigned_to::text, v_a::text);
  PERFORM pg_temp.want('the turn clears the ask', concat(r.asked_by, r.ask_state, r.ask_note), '');
  PERFORM pg_temp.want('prev_ask kept for Undo',
    (SELECT prev_ask ->> 'ask_state' FROM public.planning_item_occurrences WHERE item_id = v_it), 'pending');

  PERFORM pg_temp.tick(v_b, v_it, false);
  SELECT * INTO r FROM public.planning_block_items WHERE id = v_it;
  PERFORM pg_temp.want('undo: Ama''s again', r.assigned_to::text, v_b::text);
  PERFORM pg_temp.want('undo: ask pending again', r.ask_state, 'pending');
  PERFORM pg_temp.want('undo: asked by Kofi', r.asked_by::text, v_a::text);
  PERFORM pg_temp.want('undo: date back', r.due_date::text, pg_temp.today()::text);
END $$;

-- undo_restores_assignee / undo_keeps_a_later_reassign
DO $$
DECLARE v_blk uuid := pg_temp.setup('tk4'); v_rel uuid; v_a uuid; v_b uuid; v_it uuid; v_it2 uuid; r public.planning_block_items;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_it := pg_temp.turns_item(v_rel, v_blk, 'tk4 bins', pg_temp.today(), v_a);
  PERFORM pg_temp.tick(v_a, v_it, true);
  PERFORM pg_temp.tick(v_a, v_it, false);
  PERFORM pg_temp.want('undo_restores_assignee: date', pg_temp.due(v_it)::text, pg_temp.today()::text);
  PERFORM pg_temp.want('undo_restores_assignee: Kofi', pg_temp.who(v_it)::text, v_a::text);
  PERFORM pg_temp.want('undo_restores_assignee: occurrence gone', pg_temp.occs(v_it), '0');

  v_it2 := pg_temp.turns_item(v_rel, v_blk, 'tk4 mop', pg_temp.today(), v_a);
  PERFORM pg_temp.tick(v_a, v_it2, true);                       -- now Ama's
  SELECT * INTO r FROM public.planning_block_items WHERE id = v_it2;
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.update_planning_block_item(v_it2, r.version, r.text, r.section, v_a, r.due_date, '{}');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.tick(v_a, v_it2, false);
  PERFORM pg_temp.want('undo_keeps_a_later_reassign: date back', pg_temp.due(v_it2)::text, pg_temp.today()::text);
  PERFORM pg_temp.want('undo_keeps_a_later_reassign: Kofi''s choice stays', pg_temp.who(v_it2)::text, v_a::text);
  PERFORM pg_temp.want('undo_keeps_a_later_reassign: occurrence gone', pg_temp.occs(v_it2), '0');
END $$;

-- both_tick_same_occurrence_one_turn / offline_replay_after_window_one_turn:
-- a tick names the occurrence it saw (p_due_date); a stale one does nothing,
-- however late it lands, and says so (noop).
DO $$
DECLARE v_blk uuid := pg_temp.setup('tk5'); v_rel uuid; v_a uuid; v_b uuid; v_it uuid; v jsonb;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_it := pg_temp.turns_item(v_rel, v_blk, 'tk5 bins', pg_temp.today(), v_a);
  v := pg_temp.tickd(v_a, v_it, true, pg_temp.today());
  PERFORM pg_temp.want('a counted tick is not a noop', (v ? 'noop')::text, 'false');
  v := pg_temp.tickd(v_b, v_it, true, pg_temp.today());
  PERFORM pg_temp.want('both tick: the stale one says noop', v ->> 'noop', 'true');
  PERFORM pg_temp.want('both tick: one occurrence', pg_temp.occs(v_it), '1');
  PERFORM pg_temp.want('both tick: one step', pg_temp.due(v_it)::text, (pg_temp.today() + 7)::text);
  PERFORM pg_temp.want('both tick: one turn', pg_temp.who(v_it)::text, v_b::text);

  -- An offline replay of the same occurrence, long after: still nothing.
  UPDATE public.planning_item_occurrences SET done_at = done_at - interval '2 hours' WHERE item_id = v_it;
  v := pg_temp.tickd(v_b, v_it, true, pg_temp.today());
  PERFORM pg_temp.want('offline_replay_after_window_one_turn: noop', v ->> 'noop', 'true');
  PERFORM pg_temp.want('offline_replay_after_window_one_turn: one occurrence', pg_temp.occs(v_it), '1');
  PERFORM pg_temp.want('offline_replay_after_window_one_turn: date', pg_temp.due(v_it)::text, (pg_temp.today() + 7)::text);
  PERFORM pg_temp.want('offline_replay_after_window_one_turn: Ama''s', pg_temp.who(v_it)::text, v_b::text);

  -- The occurrence now showing ticks as usual.
  v := pg_temp.tickd(v_b, v_it, true, pg_temp.today() + 7);
  PERFORM pg_temp.want('the current occurrence ticks', pg_temp.occs(v_it), '2');
  PERFORM pg_temp.want('and turns', pg_temp.who(v_it)::text, v_a::text);
  -- No date sent (not repeating when it was shown): advances, as before.
  PERFORM pg_temp.tick(v_a, v_it, true);
  PERFORM pg_temp.want('no date sent advances', pg_temp.occs(v_it), '3');
END $$;

-- undo_after_partner_ticked_next_is_noop: my Undo never rolls back the
-- partner's later tick.
DO $$
DECLARE v_blk uuid := pg_temp.setup('tk5b'); v_rel uuid; v_a uuid; v_b uuid; v_it uuid; v jsonb;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_it := pg_temp.turns_item(v_rel, v_blk, 'tk5b walk', pg_temp.today(), v_b, '{"freq":"daily","turns":true}');
  PERFORM pg_temp.tickd(v_b, v_it, true, pg_temp.today());           -- Ama: now Kofi's, tomorrow
  PERFORM pg_temp.tickd(v_a, v_it, true, pg_temp.today() + 1);       -- Kofi: Ama's, the day after
  v := pg_temp.tickd(v_b, v_it, false, NULL);                         -- Ama's late Undo
  PERFORM pg_temp.want('undo_after_partner_ticked_next_is_noop: date stays', pg_temp.due(v_it)::text, (pg_temp.today() + 2)::text);
  PERFORM pg_temp.want('undo_after_partner_ticked_next_is_noop: owner stays', pg_temp.who(v_it)::text, v_b::text);
  PERFORM pg_temp.want('undo_after_partner_ticked_next_is_noop: both occurrences', pg_temp.occs(v_it), '2');
  PERFORM pg_temp.want('undo_after_partner_ticked_next_is_noop: says noop', v ->> 'noop', 'true');
END $$;

-- no_partner_no_turn
DO $$
DECLARE v_blk uuid := pg_temp.setup('tk6'); v_rel uuid; v_a uuid; v_it uuid;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel);
  v_it := pg_temp.turns_item(v_rel, v_blk, 'tk6 plants', pg_temp.today(), v_a);
  UPDATE public.relationships SET user_b = NULL WHERE id = v_rel;
  PERFORM pg_temp.tick(v_a, v_it, true);
  PERFORM pg_temp.want('no partner: date moves', pg_temp.due(v_it)::text, (pg_temp.today() + 7)::text);
  PERFORM pg_temp.want('no partner: owner stays', pg_temp.who(v_it)::text, v_a::text);
END $$;

-- Missed occurrences don't flip twice.
DO $$
DECLARE v_blk uuid := pg_temp.setup('tk7'); v_rel uuid; v_a uuid; v_b uuid; v_it uuid;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_it := pg_temp.turns_item(v_rel, v_blk, 'tk7 walk', pg_temp.today() - 3, v_a, '{"freq":"daily","turns":true}');
  PERFORM pg_temp.tick(v_b, v_it, true);
  PERFORM pg_temp.want('missed: caught up to today', pg_temp.due(v_it)::text, pg_temp.today()::text);
  PERFORM pg_temp.want('missed: one flip', pg_temp.who(v_it)::text, v_b::text);
  PERFORM pg_temp.want('missed: one occurrence', pg_temp.occs(v_it), '1');
END $$;

-- The reminder follows the turn (the job is unchanged).
DO $$
DECLARE v_blk uuid := pg_temp.setup('tk8'); v_rel uuid; v_a uuid; v_b uuid; v_it uuid;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_it := pg_temp.turns_item(v_rel, v_blk, 'tk8 bins', pg_temp.today(), v_a);
  PERFORM pg_temp.tick(v_a, v_it, true);
  UPDATE public.planning_block_items SET due_date = DATE '2026-12-10' WHERE id = v_it;
  DELETE FROM public.planning_reminder_log WHERE subject_id = v_it;
  PERFORM public.planning_enqueue_reminders(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.want('Ama gets the next reminder',
    (SELECT count(*)::text FROM public.planning_reminder_log WHERE subject_id = v_it AND user_id = v_b), '1');
  PERFORM pg_temp.want('Kofi gets none for it',
    (SELECT count(*)::text FROM public.planning_reminder_log WHERE subject_id = v_it AND user_id = v_a), '0');
END $$;

-- item_object_has_no_turn_tally
DO $$
DECLARE v_blk uuid := pg_temp.setup('tk9'); v_rel uuid; v_a uuid; v_it uuid; v jsonb;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel);
  v_it := pg_temp.turns_item(v_rel, v_blk, 'tk9 bins', pg_temp.today(), v_a);
  v := pg_temp.tick(v_a, v_it, true);
  PERFORM pg_temp.want('item object keys unchanged',
    (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v) k),
    'amount_minor,ask_note,ask_state,asked_by,assigned_to,cells,checked_at,checked_by,cheered_by,claimed_by_me,contact,counts_for,created_at,created_by,currency,date_end,date_start,due_date,id,important,last_done,liked_by_me,link_preview,matched,matched_at,notes,paid_by,quantity,reminder,reminder_time,repeat_rule,section,sort_key,split_pct,split_share_minor,subitems,text,topup,unit,url,version,wish_given_at,wish_got_self,wish_owner');
  PERFORM pg_temp.want('last_done is {amount_minor, at, by, due_date, paid_by}',
    (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v -> 'last_done') k), 'amount_minor,at,by,due_date,paid_by');
  PERFORM pg_temp.want('anon cannot tick',
    has_function_privilege('anon', 'public.set_planning_block_item_checked(uuid,boolean,uuid,date,bigint)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('authenticated can tick',
    has_function_privilege('authenticated', 'public.set_planning_block_item_checked(uuid,boolean,uuid,date,bigint)', 'EXECUTE')::text, 'true');
END $$;

ROLLBACK;
