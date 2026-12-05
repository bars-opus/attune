-- supabase/tests/planning_countdown_poll_contracts.sql
-- Round 7 Task 2 (docs/superpowers/plans/2026-12-05-planning-workspace-round7.md):
-- locking a date poll pins every countdown in the plan that has no live
-- linked date to the locked dates, so another Date block can't take the
-- count. A countdown pinned to a live Date block keeps its pin.
-- One BEGIN ... ROLLBACK. attune_spec3a only.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.try(p_sql text) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_h text; v_m text;
BEGIN
  EXECUTE p_sql;
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_h = PG_EXCEPTION_HINT, v_m = MESSAGE_TEXT;
  RETURN v_m || ' ' || coalesce(v_h, '');
END $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('cp1'); v_a uuid; v_b uuid; v_e uuid;
        v_cd uuid := pg_temp.id('cp1 cd'); v_cd2 uuid := pg_temp.id('cp1 cd2'); v_poll uuid := pg_temp.id('cp1 poll');
        v_leave uuid := pg_temp.id('cp1 leave'); v_dead uuid := pg_temp.id('cp1 dead'); v_later uuid := pg_temp.id('cp1 later');
        v_o1 uuid := pg_temp.id('cp1 o1'); v_o2 uuid := pg_temp.id('cp1 o2');
        v_cd_ver int; v_ev int; v_cd_ev int; v_r text; v_obj jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'cp1 cat', 'next_visit'), 'cp1 visit');
  PERFORM pg_temp.as_user(v_a);
  -- A Next visit-shaped plan: countdown, poll, dual clock; no Date block.
  PERFORM public.add_planning_block(v_cd, v_e, 'countdown', '{"title":"Until we''re together"}', NULL, NULL, NULL);
  PERFORM public.add_planning_block(v_poll, v_e, 'date_poll', '{"title":"When works?"}', NULL, NULL, v_cd);
  PERFORM public.add_planning_block(gen_random_uuid(), v_e, 'dual_clock', '{"title":"Our time"}', NULL, NULL, v_poll);
  v_obj := public.planning_v2_block_object(v_cd);
  PERFORM pg_temp.want('before: no target', v_obj -> 'computed' ->> 'target_date', NULL);
  PERFORM pg_temp.want('before: no pin', v_obj -> 'payload' ->> 'date_block_id', NULL);
  PERFORM public.save_planning_rich_item(v_o1, v_poll, NULL, '{"date_start":"2027-03-14","date_end":"2027-03-18"}', NULL);
  PERFORM public.save_planning_rich_item(v_o2, v_poll, NULL, '{"date_start":"2027-04-01","date_end":"2027-04-03"}', v_o1);
  PERFORM public.vote_planning_poll(v_o1, true);
  PERFORM public.vote_planning_poll(v_o2, true);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.vote_planning_poll(v_o1, true);
  -- A one-vote option still can't lock (unchanged).
  v_r := pg_temp.try(format('SELECT public.lock_planning_poll(%L, %L)', v_poll, v_o2));
  PERFORM pg_temp.want('one vote refused', (v_r LIKE '%votes%')::text, 'true');
  -- A second countdown pinned to a live Date block ("Booked leave").
  PERFORM public.add_planning_block(v_leave, v_e, 'date', '{"title":"Booked leave"}', '2027-06-01', NULL, NULL);
  PERFORM public.add_planning_block(v_cd2, v_e, 'countdown', jsonb_build_object('title', 'Leave', 'date_block_id', v_leave), NULL, NULL, v_poll);
  -- Booked leave was the only Date block, so the first countdown got linked to
  -- it on insert (planning_v2_link_to_first_date). Unlink it, and give it a
  -- dead pin instead: a Date block that was deleted.
  PERFORM public.add_planning_block(v_dead, v_e, 'date', '{"title":"Old"}', '2027-01-01', NULL, NULL);
  PERFORM public.delete_planning_block(v_dead);
  PERFORM pg_temp.no_user();
  UPDATE public.planning_blocks SET payload = payload || jsonb_build_object('date_block_id', v_dead) WHERE id = v_cd;
  -- Without the pin, the fallback is Booked leave (1 Jun) - the first dated Date block.
  PERFORM pg_temp.want('fallback would be leave', public.planning_v2_block_object(v_cd) -> 'computed' ->> 'target_date', '2027-06-01');
  v_cd_ver := (SELECT version FROM public.planning_blocks WHERE id = v_cd);
  v_ev := (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel);
  v_cd_ev := (SELECT count(*) FROM public.planning_activity_events WHERE subject_id = v_cd);
  -- Lock 14-18 Mar.
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.lock_planning_poll(v_poll, v_o1);
  PERFORM pg_temp.no_user();
  -- lock_pins_unlinked_countdown
  v_obj := public.planning_v2_block_object(v_cd);
  PERFORM pg_temp.want('pinned to the locked block', v_obj -> 'payload' ->> 'date_block_id', v_poll::text);
  PERFORM pg_temp.want('counts to 14 Mar', v_obj -> 'computed' ->> 'target_date', '2027-03-14');
  PERFORM pg_temp.want('countdown version + 1', (SELECT version FROM public.planning_blocks WHERE id = v_cd)::text, (v_cd_ver + 1)::text);
  PERFORM pg_temp.want('title kept', v_obj -> 'payload' ->> 'title', 'Until we''re together');
  -- The pin itself records no activity: only the lock's own block change.
  -- (The lock's own block and option rows record what they recorded before.)
  PERFORM pg_temp.want('lock recorded something', ((SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel) > v_ev)::text, 'true');
  PERFORM pg_temp.want('no pin activity', (SELECT count(*) FROM public.planning_activity_events
    WHERE subject_id = v_cd)::text, v_cd_ev::text);
  -- lock_keeps_pinned
  PERFORM pg_temp.want('second keeps leave', public.planning_v2_block_object(v_cd2) -> 'payload' ->> 'date_block_id', v_leave::text);
  PERFORM pg_temp.want('second counts to leave', public.planning_v2_block_object(v_cd2) -> 'computed' ->> 'target_date', '2027-06-01');
  -- The poll became the Date block, with its history.
  PERFORM pg_temp.want('poll is a date', (SELECT block_type || ' ' || date_start || ' ' || date_end FROM public.planning_blocks WHERE id = v_poll),
    'date 2027-03-14 2027-03-18');
  PERFORM pg_temp.want('history kept', (SELECT jsonb_array_length(payload -> 'poll_history') FROM public.planning_blocks WHERE id = v_poll)::text, '2');
  -- A later Date block sorted first can't take the count now.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(v_later, v_e, 'date', '{"title":"Flight"}', '2027-02-01', NULL, NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('still 14 Mar', public.planning_v2_block_object(v_cd) -> 'computed' ->> 'target_date', '2027-03-14');
  -- "Today's the day" follows the pin.
  PERFORM public.planning_enqueue_countdown_pushes('2027-03-14 12:00+00');
  PERFORM pg_temp.want('push on 14 Mar', (SELECT count(*) FROM public.scheduled_notifications
    WHERE source_key LIKE 'planning_countdown:' || v_cd || ':%')::text, '2');
  PERFORM public.planning_enqueue_countdown_pushes('2027-06-01 12:00+00');
  PERFORM pg_temp.want('no push on 1 Jun for the pinned one', (SELECT count(*) FROM public.scheduled_notifications
    WHERE source_key LIKE 'planning_countdown:' || v_cd || ':%')::text, '2');
  PERFORM pg_temp.want('leave countdown pushes 1 Jun', (SELECT count(*) FROM public.scheduled_notifications
    WHERE source_key LIKE 'planning_countdown:' || v_cd2 || ':%')::text, '2');
END $$;

-- A plan whose countdown was never linked (no Date block at all) gets pinned too.
DO $$
DECLARE v_rel uuid := pg_temp.couple('cp2'); v_a uuid; v_b uuid; v_e uuid;
        v_cd uuid := pg_temp.id('cp2 cd'); v_poll uuid := pg_temp.id('cp2 poll'); v_o uuid := pg_temp.id('cp2 o');
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'cp2 cat', 'trips'), 'cp2 trip');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(v_poll, v_e, 'date_poll', '{"title":"Pick dates"}', NULL, NULL, NULL);
  PERFORM public.add_planning_block(v_cd, v_e, 'countdown', '{}', NULL, NULL, v_poll);
  PERFORM public.save_planning_rich_item(v_o, v_poll, NULL, '{"date_start":"2027-05-02"}', NULL);
  PERFORM public.vote_planning_poll(v_o, true);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.vote_planning_poll(v_o, true);
  PERFORM public.lock_planning_poll(v_poll, v_o);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('pinned', (SELECT payload ->> 'date_block_id' FROM public.planning_blocks WHERE id = v_cd), v_poll::text);
  PERFORM pg_temp.want('payload is title + pin only', (SELECT payload::text FROM public.planning_blocks WHERE id = v_cd),
    jsonb_build_object('date_block_id', v_poll)::text);
END $$;

\echo 'planning countdown poll contracts: PASS'
ROLLBACK;
