-- Truth or Dare, the envelope game (20270113100100): the server owns the
-- turn. The acceptor plays round 1; one round per number; the phone may
-- not write Truth or Dare rows except the turn player's round insert and
-- an invited session of its own; the moves go through RPCs; a dare ends
-- only on the partner's Yes.
--
-- Run on attune_spec3a only: BEGIN; ... ROLLBACK;. Fixtures are written as
-- the table owner. Phone calls run as `authenticated` with a jwt sub.
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000e7a01'),
  ('00000000-0000-0000-0000-0000000e7a02') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name, timezone) VALUES
  ('00000000-0000-0000-0000-0000000e7a01', '+15554562301', 'Araminta', NULL),
  ('00000000-0000-0000-0000-0000000e7a02', '+15554562302', 'Bertrand', NULL)
  ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000e7ae1',
        '00000000-0000-0000-0000-0000000e7a01',
        '00000000-0000-0000-0000-0000000e7a02', 'active')
ON CONFLICT (id) DO NOTHING;

-- Acts as a member, as the phone does.
CREATE FUNCTION pg_temp.as_user(p_user uuid) RETURNS void
LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims',
    json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
$$;

-- Runs p_sql and fails unless it raises an error whose text contains
-- p_expect.
CREATE FUNCTION pg_temp.expect_refused(p_label text, p_sql text, p_expect text)
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  BEGIN
    EXECUTE p_sql;
  EXCEPTION WHEN OTHERS THEN
    IF position(p_expect IN SQLERRM) = 0 THEN
      RAISE EXCEPTION '%: refused with "%", expected "%"', p_label, SQLERRM, p_expect;
    END IF;
    RETURN;
  END;
  RAISE EXCEPTION '%: was not refused', p_label;
END;
$$;


-- ---------------------------------------------------------------------
-- Task 1: turn order, the guarded round insert, client writes refused.
-- ---------------------------------------------------------------------

-- A client may insert an invited session of its own, and nothing else.
SET LOCAL ROLE authenticated;
SELECT pg_temp.as_user('00000000-0000-0000-0000-0000000e7a01');
SELECT pg_temp.expect_refused('active session insert',
  $q$INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status, tone, current_round, total_rounds)
     VALUES ('00000000-0000-0000-0000-0000000e7ae1', '00000000-0000-0000-0000-0000000e7a01', 'truth_or_dare', 'active', 'playful', 1, 10)$q$,
  'TRUTH_OR_DARE:SERVER_ONLY');
SELECT pg_temp.expect_refused('session insert for the partner',
  $q$INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status, tone, current_round, total_rounds)
     VALUES ('00000000-0000-0000-0000-0000000e7ae1', '00000000-0000-0000-0000-0000000e7a02', 'truth_or_dare', 'invited', 'playful', 1, 10)$q$,
  'TRUTH_OR_DARE:SERVER_ONLY');
SELECT pg_temp.expect_refused('invite with fifty rounds',
  $q$INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status, tone, current_round, total_rounds)
     VALUES ('00000000-0000-0000-0000-0000000e7ae1', '00000000-0000-0000-0000-0000000e7a01', 'truth_or_dare', 'invited', 'playful', 1, 50)$q$,
  'TRUTH_OR_DARE:SERVER_ONLY');
SELECT pg_temp.expect_refused('invite starting at round 7',
  $q$INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status, tone, current_round, total_rounds)
     VALUES ('00000000-0000-0000-0000-0000000e7ae1', '00000000-0000-0000-0000-0000000e7a01', 'truth_or_dare', 'invited', 'playful', 7, 10)$q$,
  'TRUTH_OR_DARE:SERVER_ONLY');
INSERT INTO public.game_sessions(id, relationship_id, initiator_id, game_type, status, tone, current_round, total_rounds)
VALUES ('00000000-0000-0000-0000-0000000e7a50', '00000000-0000-0000-0000-0000000e7ae1',
        '00000000-0000-0000-0000-0000000e7a01', 'truth_or_dare', 'invited', 'playful', 1, 10);
RESET ROLE;

-- The invite above ends; the game under test is the active one below.
UPDATE public.game_sessions SET status = 'abandoned'
 WHERE id = '00000000-0000-0000-0000-0000000e7a50';
INSERT INTO public.game_sessions(id, relationship_id, initiator_id, game_type,
                                 status, tone, current_round, total_rounds)
VALUES ('00000000-0000-0000-0000-0000000e7a51',
        '00000000-0000-0000-0000-0000000e7ae1',
        '00000000-0000-0000-0000-0000000e7a01', 'truth_or_dare',
        'active', 'playful', 1, 10);

DO $$
BEGIN
  IF public.truth_or_dare_turn_player('00000000-0000-0000-0000-0000000e7a51', 1)
     IS DISTINCT FROM '00000000-0000-0000-0000-0000000e7a02' THEN
    RAISE EXCEPTION 'turn player of round 1 is not the acceptor';
  END IF;
  IF public.truth_or_dare_turn_player('00000000-0000-0000-0000-0000000e7a51', 2)
     IS DISTINCT FROM '00000000-0000-0000-0000-0000000e7a01' THEN
    RAISE EXCEPTION 'turn player of round 2 is not the inviter';
  END IF;
END $$;

SET LOCAL ROLE authenticated;

-- Araminta invited, so round 1 is not hers.
SELECT pg_temp.as_user('00000000-0000-0000-0000-0000000e7a01');
SELECT pg_temp.expect_refused('inviter inserts round 1',
  $q$INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type)
     VALUES ('00000000-0000-0000-0000-0000000e7a51', 1, '00000000-0000-0000-0000-0000000e7a01', 'truth')$q$,
  'TRUTH_OR_DARE:NOT_YOUR_TURN');

SELECT pg_temp.as_user('00000000-0000-0000-0000-0000000e7a02');
SELECT pg_temp.expect_refused('round for the partner',
  $q$INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type)
     VALUES ('00000000-0000-0000-0000-0000000e7a51', 1, '00000000-0000-0000-0000-0000000e7a01', 'truth')$q$,
  'TRUTH_OR_DARE:NOT_YOUR_TURN');
SELECT pg_temp.expect_refused('wrong round number',
  $q$INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type)
     VALUES ('00000000-0000-0000-0000-0000000e7a51', 2, '00000000-0000-0000-0000-0000000e7a02', 'truth')$q$,
  'TRUTH_OR_DARE:WRONG_ROUND');
SELECT pg_temp.expect_refused('bad type',
  $q$INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type)
     VALUES ('00000000-0000-0000-0000-0000000e7a51', 1, '00000000-0000-0000-0000-0000000e7a02', 'both')$q$,
  'TRUTH_OR_DARE:BAD_TYPE');

-- Bertrand, who accepted, picks Truth.
INSERT INTO public.game_session_rounds(id, session_id, round_number, active_partner_id, chosen_type, question_id)
VALUES ('00000000-0000-0000-0000-0000000e7b01', '00000000-0000-0000-0000-0000000e7a51',
        1, '00000000-0000-0000-0000-0000000e7a02', 'truth',
        (SELECT gq.id FROM public.game_questions gq JOIN public.game_sessions s ON s.id = '00000000-0000-0000-0000-0000000e7a51' WHERE gq.game_type = 'truth_or_dare' AND gq.question_subtype = 'truth' AND gq.tone = s.tone AND gq.active LIMIT 1));

SELECT pg_temp.expect_refused('second insert for the same round',
  $q$INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type)
     VALUES ('00000000-0000-0000-0000-0000000e7a51', 1, '00000000-0000-0000-0000-0000000e7a02', 'dare')$q$,
  'TRUTH_OR_DARE:ROUND_EXISTS');

SELECT pg_temp.expect_refused('client round update',
  $q$UPDATE public.game_session_rounds SET both_answered = true
     WHERE id = '00000000-0000-0000-0000-0000000e7b01'$q$,
  'TRUTH_OR_DARE:SERVER_ONLY');
SELECT pg_temp.expect_refused('client round delete',
  $q$DELETE FROM public.game_session_rounds
     WHERE id = '00000000-0000-0000-0000-0000000e7b01'$q$,
  'TRUTH_OR_DARE:SERVER_ONLY');
SELECT pg_temp.expect_refused('client session update',
  $q$UPDATE public.game_sessions SET current_round = 5
     WHERE id = '00000000-0000-0000-0000-0000000e7a51'$q$,
  'TRUTH_OR_DARE:SERVER_ONLY');
-- No DELETE policy on game_sessions: a phone's delete matches nothing.
DELETE FROM public.game_sessions WHERE id = '00000000-0000-0000-0000-0000000e7a51';
RESET ROLE;
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.game_sessions
                  WHERE id = '00000000-0000-0000-0000-0000000e7a51') THEN
    RAISE EXCEPTION 'client session delete removed the game';
  END IF;
END $$;

-- The prompt is the server's to check: a catalogue prompt of the round's
-- kind and the game's tone, or the partner's own shared prompt of both,
-- whose text and use count the server writes.
UPDATE public.game_sessions SET status = 'abandoned'
 WHERE id = '00000000-0000-0000-0000-0000000e7a51';
INSERT INTO public.game_sessions(id, relationship_id, initiator_id, game_type, status, tone, current_round, total_rounds)
VALUES ('00000000-0000-0000-0000-0000000e7a5e', '00000000-0000-0000-0000-0000000e7ae1',
        '00000000-0000-0000-0000-0000000e7a01', 'truth_or_dare', 'active', 'playful', 1, 10);
INSERT INTO public.custom_truth_or_dare_questions(id, user_id, question_type, content, tone, is_private) VALUES
  ('00000000-0000-0000-0000-0000000e7c01', '00000000-0000-0000-0000-0000000e7a01', 'truth', 'Araminta asks: your best day?', 'playful', false),
  ('00000000-0000-0000-0000-0000000e7c02', '00000000-0000-0000-0000-0000000e7a01', 'truth', 'Araminta keeps this one.', 'playful', true),
  ('00000000-0000-0000-0000-0000000e7c03', '00000000-0000-0000-0000-0000000e7a02', 'truth', 'Bertrand wrote this himself.', 'playful', false);
SET LOCAL ROLE authenticated;
SELECT pg_temp.as_user('00000000-0000-0000-0000-0000000e7a02');
SELECT pg_temp.expect_refused('a round with no prompt',
  $q$INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type)
     VALUES ('00000000-0000-0000-0000-0000000e7a5e', 1, '00000000-0000-0000-0000-0000000e7a02', 'truth')$q$,
  'TRUTH_OR_DARE:BAD_PROMPT');
SELECT pg_temp.expect_refused('a dare prompt on a truth',
  $q$INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type, question_id)
     VALUES ('00000000-0000-0000-0000-0000000e7a5e', 1, '00000000-0000-0000-0000-0000000e7a02', 'truth',
             (SELECT id FROM public.game_questions WHERE game_type = 'truth_or_dare' AND question_subtype = 'dare' AND tone = 'playful' AND active LIMIT 1))$q$,
  'TRUTH_OR_DARE:BAD_PROMPT');
SELECT pg_temp.expect_refused('an intimate prompt in a playful game',
  $q$INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type, question_id)
     VALUES ('00000000-0000-0000-0000-0000000e7a5e', 1, '00000000-0000-0000-0000-0000000e7a02', 'truth',
             (SELECT id FROM public.game_questions WHERE game_type = 'truth_or_dare' AND question_subtype = 'truth' AND tone = 'intimate' AND active LIMIT 1))$q$,
  'TRUTH_OR_DARE:BAD_PROMPT');
SELECT pg_temp.expect_refused('the partner''s private prompt',
  $q$INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type, is_custom, custom_question_data)
     VALUES ('00000000-0000-0000-0000-0000000e7a5e', 1, '00000000-0000-0000-0000-0000000e7a02', 'truth', true,
             '{"id": "00000000-0000-0000-0000-0000000e7c02"}')$q$,
  'TRUTH_OR_DARE:BAD_PROMPT');
SELECT pg_temp.expect_refused('the player''s own prompt',
  $q$INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type, is_custom, custom_question_data)
     VALUES ('00000000-0000-0000-0000-0000000e7a5e', 1, '00000000-0000-0000-0000-0000000e7a02', 'truth', true,
             '{"id": "00000000-0000-0000-0000-0000000e7c03"}')$q$,
  'TRUTH_OR_DARE:BAD_PROMPT');
SELECT pg_temp.expect_refused('a prompt id that is not one',
  $q$INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type, is_custom, custom_question_data)
     VALUES ('00000000-0000-0000-0000-0000000e7a5e', 1, '00000000-0000-0000-0000-0000000e7a02', 'truth', true,
             '{"id": "not-a-uuid"}')$q$,
  'TRUTH_OR_DARE:BAD_PROMPT');
-- The partner's shared prompt, sent as the app sends it (a JSON string)
-- with other words in it: the server's words are kept.
INSERT INTO public.game_session_rounds(id, session_id, round_number, active_partner_id, chosen_type, is_custom, question_id, custom_question_data)
VALUES ('00000000-0000-0000-0000-0000000e7b5e', '00000000-0000-0000-0000-0000000e7a5e', 1,
        '00000000-0000-0000-0000-0000000e7a02', 'truth', true,
        (SELECT id FROM public.game_questions WHERE game_type = 'truth_or_dare' AND question_subtype = 'truth' AND tone = 'playful' AND active LIMIT 1),
        to_jsonb('{"id": "00000000-0000-0000-0000-0000000e7c01", "content": "Something else entirely"}'::text));
SELECT pg_temp.expect_refused('the same prompt again on the same round',
  $q$INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type, is_custom, custom_question_data)
     VALUES ('00000000-0000-0000-0000-0000000e7a5e', 1, '00000000-0000-0000-0000-0000000e7a02', 'truth', true,
             '{"id": "00000000-0000-0000-0000-0000000e7c01"}')$q$,
  'TRUTH_OR_DARE:ROUND_EXISTS');
RESET ROLE;
DO $$
DECLARE
  r public.game_session_rounds%ROWTYPE;
  used int;
BEGIN
  SELECT * INTO r FROM public.game_session_rounds WHERE id = '00000000-0000-0000-0000-0000000e7b5e';
  IF r.custom_question_data->>'content' IS DISTINCT FROM 'Araminta asks: your best day?'
     OR r.custom_question_data->>'id' IS DISTINCT FROM '00000000-0000-0000-0000-0000000e7c01'
     OR r.question_id IS NOT NULL THEN
    RAISE EXCEPTION 'custom prompt not rewritten by the server: % / %', r.custom_question_data, r.question_id;
  END IF;
  -- Counted once: for the round that landed, not for the refused one.
  SELECT times_used INTO used FROM public.custom_truth_or_dare_questions
   WHERE id = '00000000-0000-0000-0000-0000000e7c01';
  IF used IS DISTINCT FROM 1 THEN
    RAISE EXCEPTION 'custom prompt use counted % times, expected 1', used;
  END IF;
END $$;
UPDATE public.game_sessions SET status = 'abandoned'
 WHERE id = '00000000-0000-0000-0000-0000000e7a5e';

-- The general invite accept does not start Truth or Dare: its own accept
-- asks for Intimate consent.
INSERT INTO public.game_sessions(id, relationship_id, initiator_id, game_type, status, tone, current_round, total_rounds, intimate_consent_a)
VALUES ('00000000-0000-0000-0000-0000000e7a5c', '00000000-0000-0000-0000-0000000e7ae1',
        '00000000-0000-0000-0000-0000000e7a01', 'truth_or_dare', 'invited', 'intimate', 1, 10, true);
SET LOCAL ROLE authenticated;
SELECT pg_temp.as_user('00000000-0000-0000-0000-0000000e7a02');
DO $$
DECLARE
  v jsonb := public.game_invite_accept('00000000-0000-0000-0000-0000000e7a5c');
BEGIN
  IF NOT (v ? 'error') THEN
    RAISE EXCEPTION 'game_invite_accept started a Truth or Dare game: %', v;
  END IF;
END $$;
RESET ROLE;
DO $$
BEGIN
  IF (SELECT status FROM public.game_sessions WHERE id = '00000000-0000-0000-0000-0000000e7a5c') <> 'invited' THEN
    RAISE EXCEPTION 'the invite moved';
  END IF;
END $$;
UPDATE public.game_sessions SET status = 'abandoned'
 WHERE id = '00000000-0000-0000-0000-0000000e7a5c';
UPDATE public.game_sessions SET status = 'active'
 WHERE id = '00000000-0000-0000-0000-0000000e7a51';

-- A round cannot open in a game that is not active.
UPDATE public.game_sessions SET status = 'invited', current_round = 2
 WHERE id = '00000000-0000-0000-0000-0000000e7a51';
SET LOCAL ROLE authenticated;
SELECT pg_temp.as_user('00000000-0000-0000-0000-0000000e7a01');
SELECT pg_temp.expect_refused('round in an invited game',
  $q$INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type)
     VALUES ('00000000-0000-0000-0000-0000000e7a51', 2, '00000000-0000-0000-0000-0000000e7a01', 'dare')$q$,
  'TRUTH_OR_DARE:NOT_ACTIVE');
RESET ROLE;
UPDATE public.game_sessions SET status = 'active', current_round = 1
 WHERE id = '00000000-0000-0000-0000-0000000e7a51';

-- ---------------------------------------------------------------------
-- Task 2: accept, leave and the truth's Next round are RPCs.
-- ---------------------------------------------------------------------

-- Fails unless an RPC result refused with p_code.
CREATE FUNCTION pg_temp.expect_code(p_label text, p_result jsonb, p_code text)
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF p_result->>'error' IS DISTINCT FROM 'true' OR p_result->>'code' IS DISTINCT FROM p_code THEN
    RAISE EXCEPTION '%: expected %, got %', p_label, p_code, p_result;
  END IF;
END;
$$;

CREATE FUNCTION pg_temp.expect_ok(p_label text, p_result jsonb)
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF p_result->>'ok' IS DISTINCT FROM 'true' THEN
    RAISE EXCEPTION '%: expected ok, got %', p_label, p_result;
  END IF;
END;
$$;

-- The game above steps aside while invites are tried (one open game a
-- couple).
UPDATE public.game_sessions SET status = 'abandoned'
 WHERE id = '00000000-0000-0000-0000-0000000e7a51';
INSERT INTO public.game_sessions(id, relationship_id, initiator_id, game_type, status, tone, current_round, total_rounds)
VALUES ('00000000-0000-0000-0000-0000000e7a52', '00000000-0000-0000-0000-0000000e7ae1',
        '00000000-0000-0000-0000-0000000e7a01', 'truth_or_dare', 'invited', 'playful', 1, 10);

SET LOCAL ROLE authenticated;
DO $$
DECLARE
  s uuid := '00000000-0000-0000-0000-0000000e7a52';
  v jsonb;
BEGIN
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000e7a01');
  PERFORM pg_temp.expect_code('inviter accepts own invite',
    public.accept_truth_or_dare_session(s, false), 'NOT_INVITEE');

  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000e7a02');
  v := public.accept_truth_or_dare_session(s, false);
  PERFORM pg_temp.expect_ok('acceptor accepts', v);
  IF v->'session'->>'status' IS DISTINCT FROM 'active'
     OR (v->'session'->>'current_round')::int IS DISTINCT FROM 1
     OR v->'session'->>'started_at' IS NULL THEN
    RAISE EXCEPTION 'accept did not start the game: %', v;
  END IF;
  v := public.accept_truth_or_dare_session(s, false);
  IF v->>'existing' IS DISTINCT FROM 'true' THEN
    RAISE EXCEPTION 'accept twice is not ok/existing: %', v;
  END IF;

  PERFORM pg_temp.expect_ok('leave', public.leave_truth_or_dare_session(s));
  PERFORM pg_temp.expect_ok('leave twice', public.leave_truth_or_dare_session(s));
END $$;
RESET ROLE;
DO $$
BEGIN
  IF (SELECT status FROM public.game_sessions WHERE id = '00000000-0000-0000-0000-0000000e7a52')
     IS DISTINCT FROM 'abandoned' THEN
    RAISE EXCEPTION 'leave did not end the game';
  END IF;
END $$;

-- An intimate invite needs the acceptor's consent.
INSERT INTO public.game_sessions(id, relationship_id, initiator_id, game_type, status, tone, current_round, total_rounds, intimate_consent_a)
VALUES ('00000000-0000-0000-0000-0000000e7a53', '00000000-0000-0000-0000-0000000e7ae1',
        '00000000-0000-0000-0000-0000000e7a01', 'truth_or_dare', 'invited', 'intimate', 1, 10, true);
SET LOCAL ROLE authenticated;
DO $$
DECLARE
  s uuid := '00000000-0000-0000-0000-0000000e7a53';
  v jsonb;
BEGIN
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000e7a02');
  PERFORM pg_temp.expect_code('intimate accept without consent',
    public.accept_truth_or_dare_session(s, false), 'CONSENT_REQUIRED');
  v := public.accept_truth_or_dare_session(s, true);
  PERFORM pg_temp.expect_ok('intimate accept with consent', v);
  IF v->'session'->>'intimate_consent_b' IS DISTINCT FROM 'true' THEN
    RAISE EXCEPTION 'consent not stored: %', v;
  END IF;
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000e7a01');
  PERFORM public.leave_truth_or_dare_session(s);
END $$;
RESET ROLE;

-- Declining Intimate still starts the game, in the tone the acceptor chose.
INSERT INTO public.game_sessions(id, relationship_id, initiator_id, game_type, status, tone, current_round, total_rounds, intimate_consent_a)
VALUES ('00000000-0000-0000-0000-0000000e7a5d', '00000000-0000-0000-0000-0000000e7ae1',
        '00000000-0000-0000-0000-0000000e7a01', 'truth_or_dare', 'invited', 'intimate', 1, 10, true);
SET LOCAL ROLE authenticated;
DO $$
DECLARE
  s uuid := '00000000-0000-0000-0000-0000000e7a5d';
  v jsonb;
BEGIN
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000e7a02');
  PERFORM pg_temp.expect_code('fallback to intimate without consent',
    public.accept_truth_or_dare_session(s, false, 'intimate'), 'CONSENT_REQUIRED');
  PERFORM pg_temp.expect_code('fallback to an unknown tone',
    public.accept_truth_or_dare_session(s, false, 'bogus'), 'BAD_TONE');
  v := public.accept_truth_or_dare_session(s, false, 'spicy');
  PERFORM pg_temp.expect_ok('intimate declined, played at spicy', v);
  IF v->'session'->>'tone' IS DISTINCT FROM 'spicy'
     OR v->'session'->>'status' IS DISTINCT FROM 'active'
     OR v->'session'->>'intimate_consent_b' IS DISTINCT FROM 'false' THEN
    RAISE EXCEPTION 'decline did not start at spicy: %', v;
  END IF;
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000e7a01');
  PERFORM public.leave_truth_or_dare_session(s);
END $$;
RESET ROLE;

-- Back to the game with Bertrand's truth on round 1.
UPDATE public.game_sessions SET status = 'active'
 WHERE id = '00000000-0000-0000-0000-0000000e7a51';

SET LOCAL ROLE authenticated;
DO $$
DECLARE
  r1 uuid := '00000000-0000-0000-0000-0000000e7b01';
  v jsonb;
BEGIN
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000e7a01');
  PERFORM pg_temp.expect_code('advance before the answer',
    public.advance_truth_or_dare_round(r1), 'NOT_DONE');

  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000e7a02');
  PERFORM pg_temp.expect_ok('truth answer',
    public.submit_truth_or_dare_answer(r1, 'The night we missed the train.'));
  PERFORM pg_temp.expect_code('advance by the answerer',
    public.advance_truth_or_dare_round(r1), 'NOT_READER');

  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000e7a01');
  PERFORM pg_temp.expect_ok('reader advances', public.advance_truth_or_dare_round(r1));
  v := public.advance_truth_or_dare_round(r1);
  IF v->>'existing' IS DISTINCT FROM 'true' THEN
    RAISE EXCEPTION 'advance twice is not ok/existing: %', v;
  END IF;
END $$;
RESET ROLE;
DO $$
BEGIN
  IF (SELECT current_round FROM public.game_sessions WHERE id = '00000000-0000-0000-0000-0000000e7a51')
     IS DISTINCT FROM 2 THEN
    RAISE EXCEPTION 'advance did not move to round 2 exactly once';
  END IF;
END $$;

-- A dare does not advance through Next; round 10 completes the game.
INSERT INTO public.game_session_rounds(id, session_id, round_number, active_partner_id, chosen_type, both_answered)
VALUES ('00000000-0000-0000-0000-0000000e7b92', '00000000-0000-0000-0000-0000000e7a51',
        2, '00000000-0000-0000-0000-0000000e7a01', 'dare', true);
SET LOCAL ROLE authenticated;
SELECT pg_temp.as_user('00000000-0000-0000-0000-0000000e7a02');
SELECT pg_temp.expect_code('advance on a dare',
  public.advance_truth_or_dare_round('00000000-0000-0000-0000-0000000e7b92'), 'DARE_NEEDS_CONFIRM');
RESET ROLE;
DELETE FROM public.game_session_rounds WHERE id = '00000000-0000-0000-0000-0000000e7b92';

UPDATE public.game_sessions SET current_round = 10
 WHERE id = '00000000-0000-0000-0000-0000000e7a51';
INSERT INTO public.game_session_rounds(id, session_id, round_number, active_partner_id, chosen_type, both_answered, answer_a)
VALUES ('00000000-0000-0000-0000-0000000e7b10', '00000000-0000-0000-0000-0000000e7a51',
        10, '00000000-0000-0000-0000-0000000e7a01', 'truth', true, 'Yes.');
SET LOCAL ROLE authenticated;
SELECT pg_temp.as_user('00000000-0000-0000-0000-0000000e7a02');
SELECT pg_temp.expect_ok('advance round 10',
  public.advance_truth_or_dare_round('00000000-0000-0000-0000-0000000e7b10'));
RESET ROLE;
DO $$
BEGIN
  IF (SELECT status FROM public.game_sessions WHERE id = '00000000-0000-0000-0000-0000000e7a51')
     IS DISTINCT FROM 'completed' THEN
    RAISE EXCEPTION 'advance of round 10 did not complete the game';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- Task 3: a dare ends only on the partner's Yes.
-- ---------------------------------------------------------------------

-- True when p_viewer is the one the game waits on.
CREATE FUNCTION pg_temp.waits_on(p_session uuid, p_viewer uuid) RETURNS boolean
LANGUAGE plpgsql AS $$
DECLARE v boolean;
BEGIN
  PERFORM pg_temp.as_user(p_viewer);
  SELECT partner_answered INTO v FROM public.session_game_round_state__ungated(p_session);
  RETURN v;
END;
$$;

CREATE FUNCTION pg_temp.card_of(p_session uuid) RETURNS uuid
LANGUAGE sql AS $$
  SELECT sender_id FROM public.messages
   WHERE game_session_id = p_session AND media_type = 'game';
$$;

CREATE FUNCTION pg_temp.turn_pushes(p_session uuid, p_user uuid) RETURNS bigint
LANGUAGE sql AS $$
  SELECT count(*) FROM public.scheduled_notifications
   WHERE user_id = p_user AND status = 'pending'
     AND metadata->>'session_id' = p_session::text
     AND metadata->>'kind' = 'turn';
$$;

INSERT INTO public.game_sessions(id, relationship_id, initiator_id, game_type,
                                 status, tone, current_round, total_rounds)
VALUES ('00000000-0000-0000-0000-0000000e7a54',
        '00000000-0000-0000-0000-0000000e7ae1',
        '00000000-0000-0000-0000-0000000e7a01', 'truth_or_dare',
        'active', 'playful', 1, 10);

DO $$
DECLARE
  s uuid := '00000000-0000-0000-0000-0000000e7a54';
  a uuid := '00000000-0000-0000-0000-0000000e7a01';
  b uuid := '00000000-0000-0000-0000-0000000e7a02';
BEGIN
  IF NOT pg_temp.waits_on(s, b) OR pg_temp.waits_on(s, a) THEN
    RAISE EXCEPTION 'state: before the pick the acceptor is not the one waited on';
  END IF;
END $$;

-- Bertrand picks the Dare.
SET LOCAL ROLE authenticated;
SELECT pg_temp.as_user('00000000-0000-0000-0000-0000000e7a02');
INSERT INTO public.game_session_rounds(id, session_id, round_number, active_partner_id, chosen_type, question_id)
VALUES ('00000000-0000-0000-0000-0000000e7bd1', '00000000-0000-0000-0000-0000000e7a54',
        1, '00000000-0000-0000-0000-0000000e7a02', 'dare',
        (SELECT gq.id FROM public.game_questions gq JOIN public.game_sessions s ON s.id = '00000000-0000-0000-0000-0000000e7a54' WHERE gq.game_type = 'truth_or_dare' AND gq.question_subtype = 'dare' AND gq.tone = s.tone AND gq.active LIMIT 1));
RESET ROLE;

DO $$
DECLARE
  s uuid := '00000000-0000-0000-0000-0000000e7a54';
  rd uuid := '00000000-0000-0000-0000-0000000e7bd1';
  a uuid := '00000000-0000-0000-0000-0000000e7a01';
  b uuid := '00000000-0000-0000-0000-0000000e7a02';
  v jsonb;
  r public.game_session_rounds%ROWTYPE;
BEGIN
  IF NOT pg_temp.waits_on(s, b) THEN
    RAISE EXCEPTION 'state: an open dare does not wait on the doer';
  END IF;

  PERFORM pg_temp.as_user(a);
  PERFORM pg_temp.expect_code('Done by the partner', public.mark_truth_or_dare_dare_done(rd), 'NOT_YOUR_DARE');
  PERFORM pg_temp.expect_code('confirm before Done', public.confirm_truth_or_dare_dare(rd, true), 'NOT_DONE');
  PERFORM pg_temp.as_user(b);
  PERFORM pg_temp.expect_code('Done on a truth',
    public.mark_truth_or_dare_dare_done('00000000-0000-0000-0000-0000000e7b01'), 'NOT_A_DARE');
  PERFORM pg_temp.expect_code('answer on a dare',
    public.submit_truth_or_dare_answer(rd, 'completed'), 'DARE_NEEDS_CONFIRM');

  -- Done.
  PERFORM pg_temp.expect_ok('Done', public.mark_truth_or_dare_dare_done(rd));
  SELECT * INTO r FROM public.game_session_rounds WHERE id = rd;
  IF r.dare_done_at IS NULL OR r.both_answered THEN
    RAISE EXCEPTION 'Done did not mark the dare, or ended it: %', to_jsonb(r);
  END IF;
  v := public.mark_truth_or_dare_dare_done(rd);
  IF v->>'existing' IS DISTINCT FROM 'true' THEN
    RAISE EXCEPTION 'Done twice is not ok/existing: %', v;
  END IF;
  IF pg_temp.card_of(s) IS DISTINCT FROM b THEN
    RAISE EXCEPTION 'card: Done did not move the card to the doer';
  END IF;
  IF pg_temp.turn_pushes(s, a) < 1 THEN
    RAISE EXCEPTION 'push: Done did not tell the confirmer';
  END IF;
  IF NOT pg_temp.waits_on(s, a) THEN
    RAISE EXCEPTION 'state: a done dare does not wait on the confirmer';
  END IF;

  PERFORM pg_temp.as_user(b);
  PERFORM pg_temp.expect_code('doer confirms own dare', public.confirm_truth_or_dare_dare(rd, true), 'NOT_CONFIRMER');

  -- Not yet.
  PERFORM pg_temp.as_user(a);
  PERFORM pg_temp.expect_ok('Not yet', public.confirm_truth_or_dare_dare(rd, false));
  SELECT * INTO r FROM public.game_session_rounds WHERE id = rd;
  IF r.dare_done_at IS NOT NULL OR r.dare_not_yet_at IS NULL OR r.both_answered THEN
    RAISE EXCEPTION 'Not yet did not reopen the dare: %', to_jsonb(r);
  END IF;
  IF pg_temp.card_of(s) IS DISTINCT FROM a THEN
    RAISE EXCEPTION 'card: Not yet did not move the card to the confirmer';
  END IF;
  IF pg_temp.turn_pushes(s, b) < 1 THEN
    RAISE EXCEPTION 'push: Not yet did not tell the doer';
  END IF;
  PERFORM pg_temp.as_user(a);
  PERFORM pg_temp.expect_code('confirm after Not yet without a new Done',
    public.confirm_truth_or_dare_dare(rd, true), 'NOT_DONE');

  -- Done again, then Yes.
  PERFORM pg_temp.as_user(b);
  PERFORM pg_temp.expect_ok('Done again', public.mark_truth_or_dare_dare_done(rd));
  SELECT * INTO r FROM public.game_session_rounds WHERE id = rd;
  IF r.dare_not_yet_at IS NOT NULL THEN
    RAISE EXCEPTION 'Done again did not clear Not yet';
  END IF;
  PERFORM pg_temp.as_user(a);
  PERFORM pg_temp.expect_ok('Yes', public.confirm_truth_or_dare_dare(rd, true));
  v := public.confirm_truth_or_dare_dare(rd, true);
  IF v->>'existing' IS DISTINCT FROM 'true' THEN
    RAISE EXCEPTION 'confirm twice is not ok/existing: %', v;
  END IF;
  SELECT * INTO r FROM public.game_session_rounds WHERE id = rd;
  IF r.dare_confirmed_at IS NULL OR NOT r.both_answered OR r.revealed_at IS NULL THEN
    RAISE EXCEPTION 'Yes did not complete the round: %', to_jsonb(r);
  END IF;
  IF (SELECT current_round FROM public.game_sessions WHERE id = s) IS DISTINCT FROM 2 THEN
    RAISE EXCEPTION 'Yes did not move the game to round 2 exactly once';
  END IF;
  IF NOT pg_temp.waits_on(s, a) THEN
    RAISE EXCEPTION 'state: after Yes round 2 does not wait on the inviter';
  END IF;
END $$;

-- Yes on round 10 ends the game.
UPDATE public.game_sessions SET current_round = 10
 WHERE id = '00000000-0000-0000-0000-0000000e7a54';
INSERT INTO public.game_session_rounds(id, session_id, round_number, active_partner_id, chosen_type, dare_done_at)
VALUES ('00000000-0000-0000-0000-0000000e7bda', '00000000-0000-0000-0000-0000000e7a54',
        10, '00000000-0000-0000-0000-0000000e7a01', 'dare', now());
SET LOCAL ROLE authenticated;
SELECT pg_temp.as_user('00000000-0000-0000-0000-0000000e7a02');
SELECT pg_temp.expect_ok('Yes on round 10',
  public.confirm_truth_or_dare_dare('00000000-0000-0000-0000-0000000e7bda', true));
RESET ROLE;
DO $$
BEGIN
  IF (SELECT status FROM public.game_sessions WHERE id = '00000000-0000-0000-0000-0000000e7a54')
     IS DISTINCT FROM 'completed' THEN
    RAISE EXCEPTION 'yes on round 10 did not complete the session';
  END IF;
  IF EXISTS (SELECT 1 FROM public.game_session_rounds
              WHERE session_id = '00000000-0000-0000-0000-0000000e7a54' AND round_number = 11) THEN
    RAISE EXCEPTION 'a round 11 exists';
  END IF;
END $$;

ROLLBACK;
