-- 36 Questions: the round mark and the chapter completion answer only one of
-- the chapter's couple.
--
-- mark_thirty_six_round_complete and complete_thirty_six_chapter are
-- SECURITY DEFINER functions every signed-in user may execute, and neither
-- read auth.uid(): anyone who knew a round id could reveal a couple's
-- answers early, and anyone who knew a session id could close their chapter.
-- These contracts pin the fix in 20261201100050_thirty_six_caller_checks.sql.
--
-- Calls run as the table owner with request.jwt.claims set, so the functions
-- see the caller through auth.uid(). Rows are read as the table owner, so a
-- read is never hidden by a policy. Which of a and b is user_a is read from
-- the relationship, never assumed: [ua] and [ub] below.
--
-- A refusal must say nothing: an outsider, a member of another couple and a
-- call with no user get exactly what a missing row gets -- the same SQLSTATE,
-- message, detail and hint -- compared field by field against the refusal
-- of an unknown id asked by a member.
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-00000036d001'),
  ('00000000-0000-0000-0000-00000036d002'),
  ('00000000-0000-0000-0000-00000036d003'),
  ('00000000-0000-0000-0000-00000036d004'),
  ('00000000-0000-0000-0000-00000036d005') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-00000036d001', '+15553637001', 'TC1'),
  ('00000000-0000-0000-0000-00000036d002', '+15553637002', 'TC2'),
  ('00000000-0000-0000-0000-00000036d003', '+15553637003', 'TC3'),
  ('00000000-0000-0000-0000-00000036d004', '+15553637004', 'TC4'),
  ('00000000-0000-0000-0000-00000036d005', '+15553637005', 'TC5')
  ON CONFLICT (id) DO NOTHING;
-- No settings row (pushes on) and no quiet state, so the completion's push
-- (block 8) is queued.
DELETE FROM public.notification_settings
 WHERE user_id IN ('00000000-0000-0000-0000-00000036d001',
                   '00000000-0000-0000-0000-00000036d002');
DELETE FROM public.quiet_states
 WHERE user_id IN ('00000000-0000-0000-0000-00000036d001',
                   '00000000-0000-0000-0000-00000036d002');

-- a and b are the couple, their chat open; c is in no relationship; d and e
-- are another couple.
INSERT INTO public.relationships(id, user_a, user_b, status) VALUES
  ('00000000-0000-0000-0000-00000036d0e1',
   '00000000-0000-0000-0000-00000036d001',
   '00000000-0000-0000-0000-00000036d002', 'active'),
  ('00000000-0000-0000-0000-00000036d0e2',
   '00000000-0000-0000-0000-00000036d004',
   '00000000-0000-0000-0000-00000036d005', 'active');

-- Ids shared between blocks.
CREATE TEMP TABLE caller_ctx(key text PRIMARY KEY, val uuid) ON COMMIT DROP;

-- The caller for what follows; NULL clears it (no signed-in caller).
CREATE FUNCTION pg_temp.act(p_user uuid) RETURNS void
LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims',
    CASE WHEN p_user IS NULL THEN ''
         ELSE json_build_object('sub', p_user, 'role', 'authenticated')::text END,
    true);
$$;

CREATE FUNCTION pg_temp.ctx(p_key text) RETURNS uuid
LANGUAGE sql AS $$ SELECT val FROM caller_ctx WHERE key = p_key $$;

-- Calls the mark and hands back how it ended: its answer, or the SQLSTATE,
-- message, detail and hint it raised. A refusal is caught here, so the
-- call's own writes are rolled back with it.
CREATE FUNCTION pg_temp.mark_outcome(
  p_round uuid,
  OUT result boolean, OUT code text, OUT msg text, OUT detail text, OUT hint text
) LANGUAGE plpgsql AS $$
BEGIN
  result := public.mark_thirty_six_round_complete(p_round);
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS code = RETURNED_SQLSTATE, msg = MESSAGE_TEXT,
    detail = PG_EXCEPTION_DETAIL, hint = PG_EXCEPTION_HINT;
END;
$$;

-- Calls the completion: how many rows it answered and the first, or what it
-- raised.
CREATE FUNCTION pg_temp.complete_outcome(
  p_session uuid,
  OUT n int, OUT journey uuid, OUT chapter int, OUT journey_completed boolean,
  OUT code text, OUT msg text, OUT detail text, OUT hint text
) LANGUAGE plpgsql AS $$
DECLARE
  v record;
BEGIN
  n := 0;
  FOR v IN SELECT * FROM public.complete_thirty_six_chapter(p_session) LOOP
    n := n + 1;
    IF n = 1 THEN
      journey := v.journey_id;
      chapter := v.chapter;
      journey_completed := v.journey_completed;
    END IF;
  END LOOP;
EXCEPTION WHEN OTHERS THEN
  n := NULL;
  GET STACKED DIAGNOSTICS code = RETURNED_SQLSTATE, msg = MESSAGE_TEXT,
    detail = PG_EXCEPTION_DETAIL, hint = PG_EXCEPTION_HINT;
END;
$$;

-- A chapter session of this couple's journey, twelve rounds on the chapter's
-- real questions (canonical id and English text), made with no caller so
-- nothing is queued.
CREATE FUNCTION pg_temp.make_chapter(p_chapter int) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE
  v_session uuid;
  v_count int;
BEGIN
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, status, journey_id, chapter,
    total_rounds, current_round
  )
  VALUES (pg_temp.ctx('rel'), pg_temp.ctx('ua'), '36_questions', 'active',
          pg_temp.ctx('journey'), p_chapter, 12, 1)
  RETURNING id INTO v_session;

  INSERT INTO public.game_session_rounds(
    session_id, round_number, canonical_question_id, question_text_snapshot)
  SELECT v_session, q.n, q.id, q.question_text
  FROM (
    SELECT c.id, t.question_text,
           row_number() OVER (ORDER BY c.intensity_order)::int AS n
    FROM public.thirty_six_questions_canonical c
    JOIN public.thirty_six_questions_translations t
      ON t.canonical_id = c.id AND t.locale = 'en'
    WHERE c.chapter = p_chapter AND c.active
  ) q
  WHERE q.n <= 12;
  GET DIAGNOSTICS v_count = ROW_COUNT;
  IF v_count <> 12 THEN
    RAISE EXCEPTION 'fixture: expected 12 Chapter % rounds, got %', p_chapter, v_count;
  END IF;
  RETURN v_session;
END;
$$;

CREATE FUNCTION pg_temp.round_of(p_session uuid, p_number int) RETURNS uuid
LANGUAGE sql AS $$
  SELECT id FROM public.game_session_rounds
   WHERE session_id = p_session AND round_number = p_number $$;

-- [p_user] answers the round, as the table owner with no caller.
CREATE FUNCTION pg_temp.answer(p_round uuid, p_user uuid) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.thirty_six_question_answers(round_id, user_id, answer_text)
  VALUES (p_round, p_user, 'An answer from ' || p_user::text);
END;
$$;

-- Every round of the session from [p_from] to [p_to] answered by each and
-- marked by a member (ua and ub in turn); each mark must answer true.
CREATE FUNCTION pg_temp.answer_and_mark(p_session uuid, p_from int, p_to int)
RETURNS void LANGUAGE plpgsql AS $$
DECLARE
  i int;
  v_round uuid;
  v_out record;
BEGIN
  FOR i IN p_from..p_to LOOP
    v_round := pg_temp.round_of(p_session, i);
    PERFORM pg_temp.answer(v_round, pg_temp.ctx('ua'));
    PERFORM pg_temp.answer(v_round, pg_temp.ctx('ub'));
    PERFORM pg_temp.act(CASE WHEN i % 2 = 0 THEN pg_temp.ctx('ua') ELSE pg_temp.ctx('ub') END);
    SELECT * INTO v_out FROM pg_temp.mark_outcome(v_round);
    IF v_out.result IS DISTINCT FROM true THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (fixture): a member''s mark of round % answered %/%/%',
        i, v_out.result, v_out.code, v_out.msg;
    END IF;
  END LOOP;
END;
$$;

CREATE FUNCTION pg_temp.pending(p_session uuid)
RETURNS SETOF public.scheduled_notifications LANGUAGE sql AS $$
  SELECT * FROM public.scheduled_notifications
   WHERE status = 'pending'
     AND metadata->>'type' = 'game_turn'
     AND metadata->>'session_id' = p_session::text
   ORDER BY created_at, id;
$$;

-- ---------------------------------------------------------------------
-- Fixture: who is user_a, the journey, Chapter 1 (s1).
-- ---------------------------------------------------------------------
DO $$
DECLARE
  v_rel uuid := '00000000-0000-0000-0000-00000036d0e1';
  v_ua uuid;
  v_ub uuid;
  v_journey uuid;
BEGIN
  SELECT user_a, user_b INTO v_ua, v_ub FROM public.relationships WHERE id = v_rel;
  IF v_ua IS NULL OR v_ub IS NULL OR v_ua = v_ub
     OR NOT (v_ua IN ('00000000-0000-0000-0000-00000036d001', '00000000-0000-0000-0000-00000036d002'))
     OR NOT (v_ub IN ('00000000-0000-0000-0000-00000036d001', '00000000-0000-0000-0000-00000036d002')) THEN
    RAISE EXCEPTION 'fixture: the couple is not a and b (%, %)', v_ua, v_ub;
  END IF;
  INSERT INTO caller_ctx VALUES
    ('rel', v_rel), ('ua', v_ua), ('ub', v_ub),
    ('c', '00000000-0000-0000-0000-00000036d003'),
    ('d', '00000000-0000-0000-0000-00000036d004');

  PERFORM pg_temp.act(NULL);
  INSERT INTO public.thirty_six_question_journeys(relationship_id)
  VALUES (v_rel) RETURNING id INTO v_journey;
  INSERT INTO caller_ctx VALUES ('journey', v_journey);
  INSERT INTO caller_ctx VALUES ('s1', pg_temp.make_chapter(1));

  -- Round 1 has an answer from each partner.
  PERFORM pg_temp.answer(pg_temp.round_of(pg_temp.ctx('s1'), 1), v_ua);
  PERFORM pg_temp.answer(pg_temp.round_of(pg_temp.ctx('s1'), 1), v_ub);

  -- The control every mark refusal is compared with (block 6 pins it): an
  -- unknown round id, asked by a member.
  PERFORM pg_temp.act(v_ua);
  INSERT INTO caller_ctx VALUES ('unknown_round', gen_random_uuid());
END $$;

CREATE TEMP TABLE mark_control ON COMMIT DROP AS
  SELECT * FROM pg_temp.mark_outcome(pg_temp.ctx('unknown_round'));

-- Checks one mark refusal against the control and against the round's row.
CREATE FUNCTION pg_temp.assert_mark_refused(p_block text, p_who text, p_round uuid)
RETURNS void LANGUAGE plpgsql AS $$
DECLARE
  v_out record;
  v_ctl record;
  v_both boolean;
  v_reveal timestamptz;
BEGIN
  SELECT * INTO v_ctl FROM mark_control;
  SELECT * INTO v_out FROM pg_temp.mark_outcome(p_round);
  SELECT both_answered, reveal_triggered_at INTO v_both, v_reveal
  FROM public.game_session_rounds WHERE id = p_round;
  IF v_out.code IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (%): % marked the round (it answered %; both_answered is now %)',
      p_block, p_who, v_out.result, v_both;
  END IF;
  IF v_out.code IS DISTINCT FROM 'P0001' OR v_out.msg IS DISTINCT FROM 'Round not found' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (%): % must get P0001 Round not found, got %/%',
      p_block, p_who, v_out.code, v_out.msg;
  END IF;
  IF v_out.code IS DISTINCT FROM v_ctl.code OR v_out.msg IS DISTINCT FROM v_ctl.msg
     OR v_out.detail IS DISTINCT FROM v_ctl.detail OR v_out.hint IS DISTINCT FROM v_ctl.hint THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (%): % got a refusal unlike a missing round''s (%/%/%/% against %/%/%/%)',
      p_block, p_who, v_out.code, v_out.msg, v_out.detail, v_out.hint,
      v_ctl.code, v_ctl.msg, v_ctl.detail, v_ctl.hint;
  END IF;
  IF v_both IS TRUE OR v_reveal IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (%): after % was refused the round reads both_answered %, reveal %',
      p_block, p_who, v_both, v_reveal;
  END IF;
END;
$$;

-- ---------------------------------------------------------------------
-- 1 THE ONE THAT MATTERS. Round 1 has an answer from each partner; the
--   outsider c marks it.
-- ---------------------------------------------------------------------
DO $$
BEGIN
  PERFORM pg_temp.act(pg_temp.ctx('c'));
  PERFORM pg_temp.assert_mark_refused('1', 'the outsider c',
    pg_temp.round_of(pg_temp.ctx('s1'), 1));
END $$;

-- ---------------------------------------------------------------------
-- 2 d, a member of another couple, marks it.
-- ---------------------------------------------------------------------
DO $$
BEGIN
  PERFORM pg_temp.act(pg_temp.ctx('d'));
  PERFORM pg_temp.assert_mark_refused('2', 'd, of another couple',
    pg_temp.round_of(pg_temp.ctx('s1'), 1));
END $$;

-- ---------------------------------------------------------------------
-- 3 No user at all (the claim cleared).
-- ---------------------------------------------------------------------
DO $$
BEGIN
  PERFORM pg_temp.act(NULL);
  PERFORM pg_temp.assert_mark_refused('3', 'a call with no user',
    pg_temp.round_of(pg_temp.ctx('s1'), 1));
END $$;

-- ---------------------------------------------------------------------
-- 4 A MEMBER STILL SUCCEEDS, either partner first, and again (the
--   repository's mark after an answer; the wait's heal of a stuck round).
-- ---------------------------------------------------------------------
DO $$
DECLARE
  s1 uuid := pg_temp.ctx('s1');
  r1 uuid := pg_temp.round_of(pg_temp.ctx('s1'), 1);
  r2 uuid := pg_temp.round_of(pg_temp.ctx('s1'), 2);
  v_out record;
  v_both boolean;
  v_reveal timestamptz;
  v_reveal2 timestamptz;
BEGIN
  -- user_a marks round 1.
  PERFORM pg_temp.act(pg_temp.ctx('ua'));
  SELECT * INTO v_out FROM pg_temp.mark_outcome(r1);
  IF v_out.result IS DISTINCT FROM true OR v_out.code IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): user_a''s mark answered %/%/%', v_out.result, v_out.code, v_out.msg;
  END IF;
  SELECT both_answered, reveal_triggered_at INTO v_both, v_reveal
  FROM public.game_session_rounds WHERE id = r1;
  IF v_both IS DISTINCT FROM true OR v_reveal IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): after user_a''s mark the round reads both_answered %, reveal %', v_both, v_reveal;
  END IF;

  -- user_b marks it again: true, nothing else changed.
  PERFORM pg_temp.act(pg_temp.ctx('ub'));
  SELECT * INTO v_out FROM pg_temp.mark_outcome(r1);
  IF v_out.result IS DISTINCT FROM true OR v_out.code IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): user_b''s repeat mark answered %/%/%', v_out.result, v_out.code, v_out.msg;
  END IF;
  SELECT both_answered, reveal_triggered_at INTO v_both, v_reveal2
  FROM public.game_session_rounds WHERE id = r1;
  IF v_both IS DISTINCT FROM true OR v_reveal2 IS DISTINCT FROM v_reveal THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): user_b''s repeat mark changed the round (both %, reveal % was %)', v_both, v_reveal2, v_reveal;
  END IF;

  -- Round 2, the other way round: user_b marks first, user_a again.
  PERFORM pg_temp.answer(r2, pg_temp.ctx('ua'));
  PERFORM pg_temp.answer(r2, pg_temp.ctx('ub'));
  PERFORM pg_temp.act(pg_temp.ctx('ub'));
  SELECT * INTO v_out FROM pg_temp.mark_outcome(r2);
  IF v_out.result IS DISTINCT FROM true OR v_out.code IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): user_b''s mark answered %/%/%', v_out.result, v_out.code, v_out.msg;
  END IF;
  SELECT both_answered, reveal_triggered_at INTO v_both, v_reveal
  FROM public.game_session_rounds WHERE id = r2;
  IF v_both IS DISTINCT FROM true OR v_reveal IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): after user_b''s mark round 2 reads both_answered %, reveal %', v_both, v_reveal;
  END IF;
  PERFORM pg_temp.act(pg_temp.ctx('ua'));
  SELECT * INTO v_out FROM pg_temp.mark_outcome(r2);
  IF v_out.result IS DISTINCT FROM true OR v_out.code IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): user_a''s repeat mark answered %/%/%', v_out.result, v_out.code, v_out.msg;
  END IF;

  -- What a mark did on the side is what it did before: nothing is queued
  -- (game_push_on_round_complete acts on Truth or Dare and This or That only).
  IF EXISTS (SELECT 1 FROM pg_temp.pending(s1)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): a 36 Questions mark queued a push';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 5 A round only one partner has answered: either member's mark answers
--   false, as before; the round is not revealed.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  r3 uuid := pg_temp.round_of(pg_temp.ctx('s1'), 3);
  v_out record;
  v_both boolean;
BEGIN
  PERFORM pg_temp.answer(r3, pg_temp.ctx('ua'));
  PERFORM pg_temp.act(pg_temp.ctx('ua'));
  SELECT * INTO v_out FROM pg_temp.mark_outcome(r3);
  IF v_out.result IS DISTINCT FROM false OR v_out.code IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): user_a''s mark of a half-answered round answered %/%/%', v_out.result, v_out.code, v_out.msg;
  END IF;
  PERFORM pg_temp.act(pg_temp.ctx('ub'));
  SELECT * INTO v_out FROM pg_temp.mark_outcome(r3);
  IF v_out.result IS DISTINCT FROM false OR v_out.code IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): user_b''s mark of a half-answered round answered %/%/%', v_out.result, v_out.code, v_out.msg;
  END IF;
  SELECT both_answered INTO v_both FROM public.game_session_rounds WHERE id = r3;
  IF v_both IS TRUE THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): a half-answered round reads both_answered';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 6 An unknown round id, as either member: 'Round not found', as before
--   (the control blocks 1-3 were compared with).
-- ---------------------------------------------------------------------
DO $$
DECLARE
  v_out record;
BEGIN
  SELECT * INTO v_out FROM mark_control;
  IF v_out.code IS DISTINCT FROM 'P0001' OR v_out.msg IS DISTINCT FROM 'Round not found'
     OR v_out.result IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): an unknown round, as user_a, got %/%/%', v_out.result, v_out.code, v_out.msg;
  END IF;
  PERFORM pg_temp.act(pg_temp.ctx('ub'));
  SELECT * INTO v_out FROM pg_temp.mark_outcome(gen_random_uuid());
  IF v_out.code IS DISTINCT FROM 'P0001' OR v_out.msg IS DISTINCT FROM 'Round not found' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): an unknown round, as user_b, got %/%', v_out.code, v_out.msg;
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- Every round of Chapter 1 answered and marked by a member; the control the
-- completion's refusals are compared with: an unknown session id, asked by
-- a member.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  r3 uuid := pg_temp.round_of(pg_temp.ctx('s1'), 3);
  v_out record;
BEGIN
  PERFORM pg_temp.answer(r3, pg_temp.ctx('ub'));
  PERFORM pg_temp.act(pg_temp.ctx('ub'));
  SELECT * INTO v_out FROM pg_temp.mark_outcome(r3);
  IF v_out.result IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (fixture): user_b''s mark of round 3 answered %/%/%', v_out.result, v_out.code, v_out.msg;
  END IF;
  PERFORM pg_temp.answer_and_mark(pg_temp.ctx('s1'), 4, 12);
  IF (SELECT count(*) FROM public.game_session_rounds
       WHERE session_id = pg_temp.ctx('s1') AND both_answered) <> 12 THEN
    RAISE EXCEPTION 'fixture: Chapter 1 does not have twelve rounds marked';
  END IF;
  PERFORM pg_temp.act(pg_temp.ctx('ua'));
END $$;

CREATE TEMP TABLE complete_control ON COMMIT DROP AS
  SELECT * FROM pg_temp.complete_outcome(gen_random_uuid());

-- What a refused completion must leave as it was: the session, the journey,
-- the couple's seen questions and the session's pending pushes.
CREATE FUNCTION pg_temp.chapter_snapshot(p_session uuid) RETURNS jsonb
LANGUAGE sql AS $$
  SELECT jsonb_build_object(
    'session', (SELECT to_jsonb(s) FROM public.game_sessions s WHERE s.id = p_session),
    'journey', (SELECT to_jsonb(j) FROM public.thirty_six_question_journeys j
                 WHERE j.id = pg_temp.ctx('journey')),
    'seen', (SELECT count(*) FROM public.thirty_six_questions_seen
              WHERE relationship_id = pg_temp.ctx('rel')),
    'pending', (SELECT count(*) FROM pg_temp.pending(p_session)))
$$;

-- Checks one completion refusal against the control and against a snapshot
-- of the chapter's rows taken before the call.
CREATE FUNCTION pg_temp.assert_complete_refused(
  p_block text, p_who text, p_session uuid, p_expect_msg text
) RETURNS void LANGUAGE plpgsql AS $$
DECLARE
  v_out record;
  v_ctl record;
  v_before jsonb := pg_temp.chapter_snapshot(p_session);
  v_after jsonb;
  v_status text;
BEGIN
  IF v_before->'session' IS NULL OR v_before->'session' = 'null'::jsonb THEN
    RAISE EXCEPTION 'fixture (%): no session %', p_block, p_session;
  END IF;
  SELECT * INTO v_ctl FROM complete_control;
  SELECT * INTO v_out FROM pg_temp.complete_outcome(p_session);
  v_after := pg_temp.chapter_snapshot(p_session);
  v_status := v_after->'session'->>'status';
  IF v_out.code IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (%): % completed the chapter (% rows; the session is now %)',
      p_block, p_who, v_out.n, v_status;
  END IF;
  IF v_out.code IS DISTINCT FROM 'P0001' OR v_out.msg IS DISTINCT FROM p_expect_msg THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (%): % must get P0001 %, got %/%',
      p_block, p_who, p_expect_msg, v_out.code, v_out.msg;
  END IF;
  IF p_expect_msg = '36 Questions chapter not found' AND (
       v_out.code IS DISTINCT FROM v_ctl.code OR v_out.msg IS DISTINCT FROM v_ctl.msg
       OR v_out.detail IS DISTINCT FROM v_ctl.detail OR v_out.hint IS DISTINCT FROM v_ctl.hint) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (%): % got a refusal unlike a missing chapter''s (%/%/%/% against %/%/%/%)',
      p_block, p_who, v_out.code, v_out.msg, v_out.detail, v_out.hint,
      v_ctl.code, v_ctl.msg, v_ctl.detail, v_ctl.hint;
  END IF;
  IF v_status IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (%): after % was refused the session reads %',
      p_block, p_who, v_status;
  END IF;
  IF v_after IS DISTINCT FROM v_before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (%): after % was refused the chapter moved (% was %)',
      p_block, p_who, v_after, v_before;
  END IF;
END;
$$;

-- ---------------------------------------------------------------------
-- 7 COMPLETION. All twelve rounds marked. The outsider c, d of another
--   couple, and a call with no user complete the chapter: each refused as a
--   missing chapter; nothing moved. The control: an unknown session id, as
--   either member.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  s1 uuid := pg_temp.ctx('s1');
  v_out record;
BEGIN
  SELECT * INTO v_out FROM complete_control;
  IF v_out.code IS DISTINCT FROM 'P0001' OR v_out.msg IS DISTINCT FROM '36 Questions chapter not found'
     OR v_out.n IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (7): an unknown session, as user_a, got %/%/%', v_out.n, v_out.code, v_out.msg;
  END IF;
  PERFORM pg_temp.act(pg_temp.ctx('ub'));
  SELECT * INTO v_out FROM pg_temp.complete_outcome(gen_random_uuid());
  IF v_out.code IS DISTINCT FROM 'P0001' OR v_out.msg IS DISTINCT FROM '36 Questions chapter not found' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (7): an unknown session, as user_b, got %/%', v_out.code, v_out.msg;
  END IF;

  PERFORM pg_temp.act(pg_temp.ctx('c'));
  PERFORM pg_temp.assert_complete_refused('7', 'the outsider c', s1, '36 Questions chapter not found');
  PERFORM pg_temp.act(pg_temp.ctx('d'));
  PERFORM pg_temp.assert_complete_refused('7', 'd, of another couple', s1, '36 Questions chapter not found');
  PERFORM pg_temp.act(NULL);
  PERFORM pg_temp.assert_complete_refused('7', 'a call with no user', s1, '36 Questions chapter not found');

  -- Nothing moved, in words: the chapter is open and the journey unstamped.
  IF (SELECT status FROM public.game_sessions WHERE id = s1) IS DISTINCT FROM 'active'
     OR (SELECT chapter_1_completed_at FROM public.thirty_six_question_journeys
          WHERE id = pg_temp.ctx('journey')) IS NOT NULL
     OR (SELECT count(*) FROM public.thirty_six_questions_seen
          WHERE relationship_id = pg_temp.ctx('rel')) <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (7): a refused completion moved Chapter 1';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 8 A MEMBER STILL COMPLETES, with everything the completion did on the
--   side: user_b completes Chapter 1, user_a Chapter 2; and a repeat call.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  s1 uuid := pg_temp.ctx('s1');
  s2 uuid;
  v_journey uuid := pg_temp.ctx('journey');
  v_out record;
  v_status text;
  v_completed_at timestamptz;
  v_completed_at2 timestamptz;
  v_ch1 timestamptz;
  v_ch2 timestamptz;
  v_seen int;
  v_seen_s1 int;
  n int;
  r public.scheduled_notifications%ROWTYPE;
BEGIN
  PERFORM pg_temp.act(pg_temp.ctx('ub'));
  SELECT * INTO v_out FROM pg_temp.complete_outcome(s1);
  IF v_out.code IS NOT NULL OR v_out.n IS DISTINCT FROM 1
     OR v_out.journey IS DISTINCT FROM v_journey OR v_out.chapter IS DISTINCT FROM 1
     OR v_out.journey_completed IS DISTINCT FROM false THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): user_b''s completion answered % rows (%, %, %) / %/%',
      v_out.n, v_out.journey, v_out.chapter, v_out.journey_completed, v_out.code, v_out.msg;
  END IF;
  SELECT status, completed_at INTO v_status, v_completed_at
  FROM public.game_sessions WHERE id = s1;
  IF v_status IS DISTINCT FROM 'completed' OR v_completed_at IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): after user_b''s completion the session reads %, %', v_status, v_completed_at;
  END IF;
  SELECT chapter_1_completed_at INTO v_ch1
  FROM public.thirty_six_question_journeys WHERE id = v_journey;
  IF v_ch1 IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): the journey''s chapter_1_completed_at was not set';
  END IF;
  SELECT count(*) INTO v_seen FROM public.thirty_six_questions_seen
   WHERE relationship_id = pg_temp.ctx('rel');
  SELECT count(*) INTO v_seen_s1 FROM public.thirty_six_questions_seen seen
   WHERE seen.relationship_id = pg_temp.ctx('rel')
     AND seen.canonical_question_id IN (
       SELECT canonical_question_id FROM public.game_session_rounds WHERE session_id = s1);
  IF v_seen <> 12 OR v_seen_s1 <> 12 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): thirty_six_questions_seen holds % rows (% of the chapter''s twelve)', v_seen, v_seen_s1;
  END IF;
  -- Task 1's push: one pending 'ended' row, for the partner who did not complete.
  SELECT count(*) INTO n FROM pg_temp.pending(s1);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): the completion left % pending game pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(s1);
  IF r.user_id IS DISTINCT FROM pg_temp.ctx('ua') OR r.metadata->>'kind' IS DISTINCT FROM 'ended'
     OR r.metadata->>'title' IS DISTINCT FROM 'Game finished'
     OR r.metadata->>'body' IS DISTINCT FROM 'Your game has finished. Open Attune to see it.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): the end push is wrong (for %): %', r.user_id, r.metadata;
  END IF;

  -- A repeat call by the other member answers as before: the same row,
  -- nothing moved.
  PERFORM pg_temp.act(pg_temp.ctx('ua'));
  SELECT * INTO v_out FROM pg_temp.complete_outcome(s1);
  IF v_out.code IS NOT NULL OR v_out.n IS DISTINCT FROM 1
     OR v_out.journey IS DISTINCT FROM v_journey OR v_out.chapter IS DISTINCT FROM 1
     OR v_out.journey_completed IS DISTINCT FROM false THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): user_a''s repeat completion answered % rows (%, %, %) / %/%',
      v_out.n, v_out.journey, v_out.chapter, v_out.journey_completed, v_out.code, v_out.msg;
  END IF;
  SELECT status, completed_at INTO v_status, v_completed_at2
  FROM public.game_sessions WHERE id = s1;
  IF v_status IS DISTINCT FROM 'completed' OR v_completed_at2 IS DISTINCT FROM v_completed_at THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): the repeat completion moved the session (%, % was %)', v_status, v_completed_at2, v_completed_at;
  END IF;

  -- Chapter 2, completed by user_a: the push goes to user_b.
  s2 := pg_temp.make_chapter(2);
  INSERT INTO caller_ctx VALUES ('s2', s2);
  PERFORM pg_temp.answer_and_mark(s2, 1, 12);
  PERFORM pg_temp.act(pg_temp.ctx('ua'));
  SELECT * INTO v_out FROM pg_temp.complete_outcome(s2);
  IF v_out.code IS NOT NULL OR v_out.n IS DISTINCT FROM 1
     OR v_out.journey IS DISTINCT FROM v_journey OR v_out.chapter IS DISTINCT FROM 2
     OR v_out.journey_completed IS DISTINCT FROM false THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): user_a''s completion answered % rows (%, %, %) / %/%',
      v_out.n, v_out.journey, v_out.chapter, v_out.journey_completed, v_out.code, v_out.msg;
  END IF;
  SELECT status INTO v_status FROM public.game_sessions WHERE id = s2;
  SELECT chapter_2_completed_at INTO v_ch2
  FROM public.thirty_six_question_journeys WHERE id = v_journey;
  IF v_status IS DISTINCT FROM 'completed' OR v_ch2 IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): after user_a''s completion: session %, chapter_2_completed_at %', v_status, v_ch2;
  END IF;
  SELECT count(*) INTO v_seen FROM public.thirty_six_questions_seen
   WHERE relationship_id = pg_temp.ctx('rel');
  IF v_seen <> 24 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): after Chapter 2 thirty_six_questions_seen holds % rows, expected 24', v_seen;
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(s2);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): Chapter 2''s completion left % pending game pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(s2);
  IF r.user_id IS DISTINCT FROM pg_temp.ctx('ub') OR r.metadata->>'kind' IS DISTINCT FROM 'ended' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): Chapter 2''s end push is wrong (for %): %', r.user_id, r.metadata;
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 9 A chapter with eleven rounds marked: either member is told
--   'Chapter is not complete', as before; an outsider is told nothing more
--   than a missing chapter.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  s3 uuid := pg_temp.make_chapter(3);
BEGIN
  PERFORM pg_temp.answer_and_mark(s3, 1, 11);
  PERFORM pg_temp.act(pg_temp.ctx('ua'));
  PERFORM pg_temp.assert_complete_refused('9', 'user_a', s3, 'Chapter is not complete');
  PERFORM pg_temp.act(pg_temp.ctx('ub'));
  PERFORM pg_temp.assert_complete_refused('9', 'user_b', s3, 'Chapter is not complete');
  PERFORM pg_temp.act(pg_temp.ctx('c'));
  PERFORM pg_temp.assert_complete_refused('9', 'the outsider c', s3, '36 Questions chapter not found');
END $$;

-- ---------------------------------------------------------------------
-- 10 The grants 20261017195000_security_lockdown.sql left: anon and PUBLIC
--    may not execute, authenticated may; one function of each name,
--    SECURITY DEFINER, search_path public.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  v_fn text;
  v_oid oid;
BEGIN
  FOREACH v_fn IN ARRAY ARRAY['public.mark_thirty_six_round_complete(uuid)',
                              'public.complete_thirty_six_chapter(uuid)'] LOOP
    v_oid := v_fn::regprocedure;
    IF has_function_privilege('anon', v_oid, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (10): anon may execute %', v_fn;
    END IF;
    IF has_function_privilege('public', v_oid, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (10): PUBLIC may execute %', v_fn;
    END IF;
    IF NOT has_function_privilege('authenticated', v_oid, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (10): authenticated may not execute %', v_fn;
    END IF;
    IF NOT (SELECT prosecdef FROM pg_proc WHERE oid = v_oid)
       OR (SELECT proconfig FROM pg_proc WHERE oid = v_oid) IS DISTINCT FROM ARRAY['search_path=public'] THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (10): % is no longer SECURITY DEFINER with search_path public', v_fn;
    END IF;
  END LOOP;
  IF (SELECT count(*) FROM pg_proc
       WHERE pronamespace = 'public'::regnamespace
         AND proname IN ('mark_thirty_six_round_complete', 'complete_thirty_six_chapter')) <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (10): a second overload of a 36 Questions function exists';
  END IF;
END $$;

ROLLBACK;
