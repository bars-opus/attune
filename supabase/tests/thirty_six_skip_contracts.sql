-- 36 Questions: a skip never deletes a partner's answer.
--
-- replace_thirty_six_question used to delete every answer on the round --
-- the partner's included -- refuse unless the chapter's session was
-- 'active', and never check who was calling. These contracts pin the fix in
-- 20261201100010_thirty_six_skip_keeps_partner_answer.sql.
--
-- Calls run as the table owner with request.jwt.claims set, so the function
-- sees the caller through auth.uid(). Every read of an answer row is made as
-- the table owner on purpose: as a player, answers_partner_read
-- (20261018110200) hides a partner's answer until the round is
-- both_answered, so a player-side read could not tell "still there" from
-- "deleted".
BEGIN;

-- One open session per couple and game (20261214100200): a fixture that
-- starts a new game of a type the couple already has open ends the earlier
-- one first, as no caller (nobody is told), the way the app's create would
-- find the couple.
CREATE FUNCTION pg_temp.end_open(p_rel uuid, p_type text) RETURNS void
LANGUAGE plpgsql AS $end_open$
DECLARE v_claims text := current_setting('request.jwt.claims', true);
BEGIN
  PERFORM set_config('request.jwt.claims', '', true);
  UPDATE public.game_sessions SET status = 'abandoned', abandoned_at = now()
   WHERE relationship_id = p_rel AND game_type = p_type
     AND status IN ('invited', 'active');
  PERFORM set_config('request.jwt.claims', coalesce(v_claims, ''), true);
END $end_open$;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-00000036a001'),
  ('00000000-0000-0000-0000-00000036a002'),
  ('00000000-0000-0000-0000-00000036a003'),
  ('00000000-0000-0000-0000-00000036a004'),
  ('00000000-0000-0000-0000-00000036a005') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-00000036a001', '+15553636001', 'TS1'),
  ('00000000-0000-0000-0000-00000036a002', '+15553636002', 'TS2'),
  ('00000000-0000-0000-0000-00000036a003', '+15553636003', 'TS3'),
  ('00000000-0000-0000-0000-00000036a004', '+15553636004', 'TS4'),
  ('00000000-0000-0000-0000-00000036a005', '+15553636005', 'TS5')
  ON CONFLICT (id) DO NOTHING;

-- Calls the skip and hands back how it ended: (NULL, NULL) when it went
-- through, else the SQLSTATE and the message it refused with. A refusal is
-- caught here, so the call's own writes are rolled back with it.
CREATE FUNCTION pg_temp.skip_outcome(
  p_session uuid, p_round uuid, OUT code text, OUT msg text
) LANGUAGE plpgsql AS $$
BEGIN
  PERFORM * FROM public.replace_thirty_six_question(p_session, p_round, 'en');
  code := NULL;
  msg := NULL;
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS code = RETURNED_SQLSTATE, msg = MESSAGE_TEXT;
END;
$$;

CREATE FUNCTION pg_temp.as_user(p_user uuid) RETURNS void
LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims',
    json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
$$;

DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000036a001';
  b uuid := '00000000-0000-0000-0000-00000036a002';
  c uuid := '00000000-0000-0000-0000-00000036a003';  -- in no relationship
  d uuid := '00000000-0000-0000-0000-00000036a004';  -- d and e: a different couple
  e uuid := '00000000-0000-0000-0000-00000036a005';
  q uuid[];          -- Chapter 1 canonical ids, q[n] = intensity_order n
  qt text[];         -- their English text
  v_rel uuid;
  v_journey uuid;
  s_active uuid;
  s_invited uuid;
  s_done uuid;
  s_gone uuid;
  r1 uuid; r2 uuid; r3 uuid; r4 uuid;
  r_inv uuid; r_done uuid; r_gone uuid;
  v_out record;
  v_new record;
  v_text text;
  v_removed boolean;
  v_question uuid;
  v_snapshot text;
  v_both boolean;
  v_skips int;
  v_count int;
BEGIN
  SELECT array_agg(c.id ORDER BY c.intensity_order),
         array_agg(t.question_text ORDER BY c.intensity_order)
  INTO q, qt
  FROM public.thirty_six_questions_canonical c
  JOIN public.thirty_six_questions_translations t
    ON t.canonical_id = c.id AND t.locale = 'en'
  WHERE c.chapter = 1 AND c.active AND c.intensity_order <= 8;
  IF coalesce(array_length(q, 1), 0) <> 8 THEN
    RAISE EXCEPTION 'fixture: expected 8 Chapter 1 questions, got %',
      coalesce(array_length(q, 1), 0);
  END IF;

  INSERT INTO public.relationships(user_a, user_b, status)
  VALUES (a, b, 'active') RETURNING id INTO v_rel;
  INSERT INTO public.relationships(user_a, user_b, status)
  VALUES (d, e, 'active');
  INSERT INTO public.thirty_six_question_journeys(relationship_id)
  VALUES (v_rel) RETURNING id INTO v_journey;

  PERFORM pg_temp.end_open(v_rel, '36_questions');
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, status, journey_id, chapter,
    total_rounds, current_round
  )
  VALUES (v_rel, a, '36_questions', 'active', v_journey, 1, 12, 1)
  RETURNING id INTO s_active;

  INSERT INTO public.game_session_rounds(
    session_id, round_number, canonical_question_id, question_text_snapshot
  ) VALUES (s_active, 1, q[1], qt[1]) RETURNING id INTO r1;
  INSERT INTO public.game_session_rounds(
    session_id, round_number, canonical_question_id, question_text_snapshot
  ) VALUES (s_active, 2, q[2], qt[2]) RETURNING id INTO r2;
  INSERT INTO public.game_session_rounds(
    session_id, round_number, canonical_question_id, question_text_snapshot
  ) VALUES (s_active, 3, q[3], qt[3]) RETURNING id INTO r3;
  INSERT INTO public.game_session_rounds(
    session_id, round_number, canonical_question_id, question_text_snapshot
  ) VALUES (s_active, 4, q[4], qt[4]) RETURNING id INTO r4;

  -- THE ONE THAT MATTERS. b has answered round 1; a skips it.
  INSERT INTO public.thirty_six_question_answers(round_id, user_id, answer_text)
  VALUES (r1, b, 'Dinner with my grandmother, once more.');

  PERFORM pg_temp.as_user(a);
  SELECT * INTO v_out FROM pg_temp.skip_outcome(s_active, r1);

  SELECT answer_text INTO v_text
  FROM public.thirty_six_question_answers
  WHERE round_id = r1 AND user_id = b;
  IF v_text IS DISTINCT FROM 'Dinner with my grandmother, once more.' THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: a skip deleted the partner''s answer (b''s answer is now %, the skip ended %/%)',
      coalesce(v_text, '<gone>'), v_out.code, v_out.msg;
  END IF;
  IF v_out.code IS DISTINCT FROM '22023' OR v_out.msg IS DISTINCT FROM 'partner_answered' THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: a skip over a partner''s answer must refuse with 22023 partner_answered, got %/%',
      v_out.code, v_out.msg;
  END IF;
  SELECT canonical_question_id, question_text_snapshot INTO v_question, v_snapshot
  FROM public.game_session_rounds WHERE id = r1;
  IF v_question IS DISTINCT FROM q[1] OR v_snapshot IS DISTINCT FROM qt[1] THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: a refused skip changed the round''s question (now %)', v_snapshot;
  END IF;
  SELECT skips_used INTO v_skips FROM public.game_sessions WHERE id = s_active;
  IF v_skips IS DISTINCT FROM 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a refused skip used a skip (skips_used %)', v_skips;
  END IF;

  -- Nobody else has answered. a has answered round 2; a skips it.
  INSERT INTO public.thirty_six_question_answers(round_id, user_id, answer_text)
  VALUES (r2, a, 'A slow breakfast and a long walk.');

  SELECT * INTO v_new FROM public.replace_thirty_six_question(s_active, r2, 'en');
  -- The replacement is chosen as before: the lowest unused, unseen question
  -- of the chapter (q1..q4 are on this session's rounds).
  IF v_new.canonical_question_id IS DISTINCT FROM q[5]
     OR v_new.question_text IS DISTINCT FROM qt[5]
     OR v_new.skips_used IS DISTINCT FROM 1 THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: a skip with no partner answer did not return the next question and one skip used, got %',
      row_to_json(v_new);
  END IF;
  SELECT canonical_question_id, question_text_snapshot, both_answered
  INTO v_question, v_snapshot, v_both
  FROM public.game_session_rounds WHERE id = r2;
  IF v_question IS DISTINCT FROM q[5] OR v_question = q[2]
     OR v_snapshot IS DISTINCT FROM qt[5] OR v_both THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: the skipped round does not carry the new question (canonical %, snapshot %)',
      v_question, v_snapshot;
  END IF;
  SELECT count(*) INTO v_count
  FROM public.thirty_six_question_answers WHERE round_id = r2 AND user_id = a;
  IF v_count <> 0 THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: the skipper''s own answer survived the skip of its question';
  END IF;
  SELECT skips_used INTO v_skips FROM public.game_sessions WHERE id = s_active;
  IF v_skips IS DISTINCT FROM 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a skip did not count (skips_used %)', v_skips;
  END IF;

  -- A partner's answer that was removed (is_removed) does not block, and,
  -- as only the caller's own answer goes, it is left where it was.
  INSERT INTO public.thirty_six_question_answers(
    round_id, user_id, answer_text, is_removed, removed_at
  ) VALUES (r3, b, 'Taken back.', true, now());

  SELECT * INTO v_out FROM pg_temp.skip_outcome(s_active, r3);
  IF v_out.code IS NOT NULL THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: a removed partner answer blocked the skip (%/%)', v_out.code, v_out.msg;
  END IF;
  -- q2 left round 2 with its skip, so it is again the lowest unused one.
  SELECT canonical_question_id INTO v_question
  FROM public.game_session_rounds WHERE id = r3;
  IF v_question IS DISTINCT FROM q[2] THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: the skip past a removed answer did not replace the question (canonical %)', v_question;
  END IF;
  SELECT is_removed INTO v_removed
  FROM public.thirty_six_question_answers WHERE round_id = r3 AND user_id = b;
  IF v_removed IS DISTINCT FROM true THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: a skip deleted or changed the partner''s removed answer (is_removed %)', v_removed;
  END IF;

  -- The limit holds: two skips used, a third is refused.
  SELECT skips_used INTO v_skips FROM public.game_sessions WHERE id = s_active;
  IF v_skips IS DISTINCT FROM 2 THEN
    RAISE EXCEPTION 'fixture: expected two skips used, got %', v_skips;
  END IF;
  SELECT * INTO v_out FROM pg_temp.skip_outcome(s_active, r4);
  IF v_out.msg IS DISTINCT FROM 'No skips remaining' THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: a third skip in a chapter was not refused with No skips remaining, got %/%',
      v_out.code, v_out.msg;
  END IF;
  SELECT canonical_question_id INTO v_question
  FROM public.game_session_rounds WHERE id = r4;
  IF v_question IS DISTINCT FROM q[4] THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a refused third skip changed the question';
  END IF;

  -- Allowed while the session is 'invited' (the partner has not joined).
  -- Before that, an outsider (in no relationship, or a member of a different
  -- couple) and a call with no user get the refusal a missing session gets,
  -- and change nothing.
  PERFORM pg_temp.end_open(v_rel, '36_questions');
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, status, journey_id, chapter,
    total_rounds, current_round
  )
  VALUES (v_rel, a, '36_questions', 'invited', v_journey, 1, 12, 1)
  RETURNING id INTO s_invited;
  INSERT INTO public.game_session_rounds(
    session_id, round_number, canonical_question_id, question_text_snapshot
  ) VALUES (s_invited, 1, q[1], qt[1]) RETURNING id INTO r_inv;
  INSERT INTO public.thirty_six_question_answers(round_id, user_id, answer_text)
  VALUES (r_inv, a, 'Mine, before you joined.');

  PERFORM pg_temp.as_user(c);
  SELECT * INTO v_out FROM pg_temp.skip_outcome(s_invited, r_inv);
  IF v_out.msg IS DISTINCT FROM 'Active 36 Questions chapter not found' THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: an outsider''s skip was not refused as a missing chapter, got %/%',
      v_out.code, v_out.msg;
  END IF;

  PERFORM pg_temp.as_user(d);
  SELECT * INTO v_out FROM pg_temp.skip_outcome(s_invited, r_inv);
  IF v_out.msg IS DISTINCT FROM 'Active 36 Questions chapter not found' THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: a member of a different couple''s skip was not refused as a missing chapter, got %/%',
      v_out.code, v_out.msg;
  END IF;

  PERFORM set_config('request.jwt.claims', '', true);
  SELECT * INTO v_out FROM pg_temp.skip_outcome(s_invited, r_inv);
  IF v_out.msg IS DISTINCT FROM 'Active 36 Questions chapter not found' THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: a skip with no user was not refused as a missing chapter, got %/%',
      v_out.code, v_out.msg;
  END IF;

  SELECT canonical_question_id INTO v_question
  FROM public.game_session_rounds WHERE id = r_inv;
  SELECT skips_used INTO v_skips FROM public.game_sessions WHERE id = s_invited;
  SELECT count(*) INTO v_count
  FROM public.thirty_six_question_answers WHERE round_id = r_inv AND user_id = a;
  IF v_question IS DISTINCT FROM q[1] OR v_skips IS DISTINCT FROM 0 OR v_count <> 1 THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: a refused outsider, other-couple or no-user skip changed the chapter (question %, skips %, a''s answers %)',
      v_question, v_skips, v_count;
  END IF;

  PERFORM pg_temp.as_user(a);
  SELECT * INTO v_out FROM pg_temp.skip_outcome(s_invited, r_inv);
  IF v_out.code IS NOT NULL THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: a skip before the partner joined (status invited) was refused: %/%',
      v_out.code, v_out.msg;
  END IF;
  SELECT canonical_question_id INTO v_question
  FROM public.game_session_rounds WHERE id = r_inv;
  SELECT skips_used INTO v_skips FROM public.game_sessions WHERE id = s_invited;
  SELECT count(*) INTO v_count
  FROM public.thirty_six_question_answers WHERE round_id = r_inv;
  IF v_question IS DISTINCT FROM q[2] OR v_skips IS DISTINCT FROM 1 OR v_count <> 0 THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: the invited-session skip did not replace the question, count, and clear a''s answer (question %, skips %, answers %)',
      v_question, v_skips, v_count;
  END IF;

  -- A completed and an abandoned session: the same refusal, for a member,
  -- with skips to spare and nobody's answer in the way.
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, status, journey_id, chapter,
    total_rounds, current_round, completed_at
  )
  VALUES (v_rel, a, '36_questions', 'completed', v_journey, 1, 12, 12, now())
  RETURNING id INTO s_done;
  INSERT INTO public.game_session_rounds(
    session_id, round_number, canonical_question_id, question_text_snapshot
  ) VALUES (s_done, 1, q[7], qt[7]) RETURNING id INTO r_done;

  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, status, journey_id, chapter,
    total_rounds, current_round, abandoned_at, abandon_reason
  )
  VALUES (v_rel, a, '36_questions', 'abandoned', v_journey, 1, 12, 1, now(), 'user_initiated')
  RETURNING id INTO s_gone;
  INSERT INTO public.game_session_rounds(
    session_id, round_number, canonical_question_id, question_text_snapshot
  ) VALUES (s_gone, 1, q[8], qt[8]) RETURNING id INTO r_gone;

  SELECT * INTO v_out FROM pg_temp.skip_outcome(s_done, r_done);
  IF v_out.msg IS DISTINCT FROM 'Active 36 Questions chapter not found' THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: a skip in a completed chapter was not refused, got %/%', v_out.code, v_out.msg;
  END IF;
  SELECT * INTO v_out FROM pg_temp.skip_outcome(s_gone, r_gone);
  IF v_out.msg IS DISTINCT FROM 'Active 36 Questions chapter not found' THEN
    RAISE EXCEPTION
      'CONTRACT VIOLATED: a skip in an abandoned chapter was not refused, got %/%', v_out.code, v_out.msg;
  END IF;
  IF (SELECT canonical_question_id FROM public.game_session_rounds WHERE id = r_done) IS DISTINCT FROM q[7]
     OR (SELECT canonical_question_id FROM public.game_session_rounds WHERE id = r_gone) IS DISTINCT FROM q[8] THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a refused skip in a closed chapter changed its question';
  END IF;

  -- anon may not execute it; a signed-in player may.
  IF has_function_privilege('anon', 'public.replace_thirty_six_question(uuid,uuid,text)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: anon can execute replace_thirty_six_question';
  END IF;
  IF NOT has_function_privilege('authenticated', 'public.replace_thirty_six_question(uuid,uuid,text)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: authenticated lost EXECUTE on replace_thirty_six_question';
  END IF;
END $$;

ROLLBACK;
