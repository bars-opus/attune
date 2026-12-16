-- Truth or Dare turns alternate from the saved rounds (20270113100200):
-- a round is the other partner's from the round before it, so a game
-- begun under the old order (the initiator on odd rounds) is not handed
-- to the same player twice when it meets the new order. Round 1, or a
-- round with none saved before it, keeps the order: the acceptor on odd
-- rounds.
--
-- Run on attune_spec3a only: BEGIN; ... ROLLBACK;. Fixtures are written as
-- the table owner. Phone calls run as `authenticated` with a jwt sub.
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000e8a01'),
  ('00000000-0000-0000-0000-0000000e8a02') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name, timezone) VALUES
  ('00000000-0000-0000-0000-0000000e8a01', '+15554562401', 'Araminta', NULL),
  ('00000000-0000-0000-0000-0000000e8a02', '+15554562402', 'Bertrand', NULL)
  ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000e8ae1',
        '00000000-0000-0000-0000-0000000e8a01',
        '00000000-0000-0000-0000-0000000e8a02', 'active')
ON CONFLICT (id) DO NOTHING;

CREATE FUNCTION pg_temp.as_user(p_user uuid) RETURNS void
LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims',
    json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
$$;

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

-- Araminta (e8a01) invited; Bertrand (e8a02) accepted.

-- A game from before the envelopes: Araminta played round 1, Bertrand
-- round 2 (the old order), and the game stands at round 3.
INSERT INTO public.game_sessions(id, relationship_id, initiator_id, game_type,
                                 status, tone, current_round, total_rounds)
VALUES ('00000000-0000-0000-0000-0000000e8a51',
        '00000000-0000-0000-0000-0000000e8ae1',
        '00000000-0000-0000-0000-0000000e8a01', 'truth_or_dare',
        'active', 'playful', 3, 10);
INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type)
VALUES ('00000000-0000-0000-0000-0000000e8a51', 1, '00000000-0000-0000-0000-0000000e8a01', 'truth'),
       ('00000000-0000-0000-0000-0000000e8a51', 2, '00000000-0000-0000-0000-0000000e8a02', 'truth');

-- A game begun under the envelopes: Bertrand round 1, Araminta round 2.
INSERT INTO public.game_sessions(id, relationship_id, initiator_id, game_type,
                                 status, tone, current_round, total_rounds)
VALUES ('00000000-0000-0000-0000-0000000e8a52',
        '00000000-0000-0000-0000-0000000e8ae1',
        '00000000-0000-0000-0000-0000000e8a01', 'truth_or_dare',
        'abandoned', 'playful', 3, 10);
INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type)
VALUES ('00000000-0000-0000-0000-0000000e8a52', 1, '00000000-0000-0000-0000-0000000e8a02', 'truth'),
       ('00000000-0000-0000-0000-0000000e8a52', 2, '00000000-0000-0000-0000-0000000e8a01', 'truth');

DO $$
BEGIN
  -- The old game: Bertrand played round 2, so round 3 is Araminta's
  -- (the order alone would give it to Bertrand again).
  IF public.truth_or_dare_turn_player('00000000-0000-0000-0000-0000000e8a51', 3)
     IS DISTINCT FROM '00000000-0000-0000-0000-0000000e8a01' THEN
    RAISE EXCEPTION 'old game: round 3 is not the other partner''s from round 2';
  END IF;
  -- The new game plays exactly as the order says.
  IF public.truth_or_dare_turn_player('00000000-0000-0000-0000-0000000e8a52', 3)
     IS DISTINCT FROM '00000000-0000-0000-0000-0000000e8a02' THEN
    RAISE EXCEPTION 'new game: round 3 is not the acceptor''s';
  END IF;
  -- Round 1: the acceptor, as before.
  IF public.truth_or_dare_turn_player('00000000-0000-0000-0000-0000000e8a51', 1)
     IS DISTINCT FROM '00000000-0000-0000-0000-0000000e8a02' THEN
    RAISE EXCEPTION 'round 1 is not the acceptor''s';
  END IF;
  -- No round saved before (round 5 of a game at round 3): the order.
  IF public.truth_or_dare_turn_player('00000000-0000-0000-0000-0000000e8a51', 5)
     IS DISTINCT FROM '00000000-0000-0000-0000-0000000e8a02' THEN
    RAISE EXCEPTION 'round with none before it does not follow the order';
  END IF;
END $$;

-- The phones agree: in the old game Bertrand may not take round 3, and
-- the round state waits on Araminta.
SET LOCAL ROLE authenticated;
SELECT pg_temp.as_user('00000000-0000-0000-0000-0000000e8a02');
SELECT pg_temp.expect_refused('old game: round 3 by the round 2 player',
  $q$INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type)
     VALUES ('00000000-0000-0000-0000-0000000e8a51', 3, '00000000-0000-0000-0000-0000000e8a02', 'truth')$q$,
  'TRUTH_OR_DARE:NOT_YOUR_TURN');
RESET ROLE;

DO $$
DECLARE
  v_viewer boolean;
  v_partner boolean;
BEGIN
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', '00000000-0000-0000-0000-0000000e8a01', 'role', 'authenticated')::text, true);
  SELECT viewer_answered, partner_answered INTO v_viewer, v_partner
    FROM public.session_game_round_state__ungated('00000000-0000-0000-0000-0000000e8a51');
  -- Waited on: viewer_answered false, partner_answered true.
  IF v_viewer IS DISTINCT FROM false OR v_partner IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'old game: round state does not wait on Araminta (% / %)', v_viewer, v_partner;
  END IF;
END $$;

ROLLBACK;
