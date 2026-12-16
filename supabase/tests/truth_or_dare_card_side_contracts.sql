-- Truth or Dare's game card sits with whoever acted last, as every other
-- game's does (20260932180000): on the player's own turn it is on the
-- partner's side, so "Your turn" reads as their move waiting on you
-- (owner 2026-12-13). 20260932190000 moved it to the player whose turn
-- it is, the wrong side; 20270113100000 fixes it.
--
-- Run on attune_spec3a only. BEGIN; ... ROLLBACK;. Fixtures are written as
-- the table owner; the triggers under test run as they do for the phone.
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000d7a01'),
  ('00000000-0000-0000-0000-0000000d7a02') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name, timezone) VALUES
  ('00000000-0000-0000-0000-0000000d7a01', '+15554561301', 'Araminta', NULL),
  ('00000000-0000-0000-0000-0000000d7a02', '+15554561302', 'Bertrand', NULL)
  ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000d7ae1',
        '00000000-0000-0000-0000-0000000d7a01',
        '00000000-0000-0000-0000-0000000d7a02', 'active')
ON CONFLICT (id) DO NOTHING;

-- Araminta invites; Bertrand has joined.
INSERT INTO public.game_sessions(id, relationship_id, initiator_id, game_type,
                                 status, tone)
VALUES ('00000000-0000-0000-0000-0000000d7a51',
        '00000000-0000-0000-0000-0000000d7ae1',
        '00000000-0000-0000-0000-0000000d7a01', 'truth_or_dare',
        'active', 'playful');

CREATE FUNCTION pg_temp.card_sender() RETURNS uuid
LANGUAGE sql AS $$
  SELECT sender_id FROM public.messages
   WHERE game_session_id = '00000000-0000-0000-0000-0000000d7a51'
     AND media_type = 'game';
$$;

CREATE FUNCTION pg_temp.trails() RETURNS bigint
LANGUAGE sql AS $$
  SELECT count(*) FROM public.messages
   WHERE relationship_id = '00000000-0000-0000-0000-0000000d7ae1'
     AND media_type = 'game_trail';
$$;

-- The card exists, on the inviter's side.
DO $$
BEGIN
  IF pg_temp.card_sender() IS DISTINCT FROM
     '00000000-0000-0000-0000-0000000d7a01' THEN
    RAISE EXCEPTION 'setup: the card is not on the inviter''s side (%)',
      pg_temp.card_sender();
  END IF;
END $$;

-- Round 1 is Bertrand's turn: Araminta acted last, so the card stays
-- with her, and no trail is left.
INSERT INTO public.game_session_rounds(session_id, round_number,
                                       active_partner_id, game_type)
VALUES ('00000000-0000-0000-0000-0000000d7a51', 1,
        '00000000-0000-0000-0000-0000000d7a02', 'truth_or_dare');
DO $$
BEGIN
  IF pg_temp.card_sender() IS DISTINCT FROM
     '00000000-0000-0000-0000-0000000d7a01' THEN
    RAISE EXCEPTION 'turn 1: Bertrand''s turn put the card on his own side';
  END IF;
  IF pg_temp.trails() <> 0 THEN
    RAISE EXCEPTION 'turn 1: a card that did not move left a trail';
  END IF;
END $$;

-- Round 2 is Araminta's turn: Bertrand just played, so the card moves to
-- him, leaving one trail on her side.
INSERT INTO public.game_session_rounds(session_id, round_number,
                                       active_partner_id, game_type)
VALUES ('00000000-0000-0000-0000-0000000d7a51', 2,
        '00000000-0000-0000-0000-0000000d7a01', 'truth_or_dare');
DO $$
BEGIN
  IF pg_temp.card_sender() IS DISTINCT FROM
     '00000000-0000-0000-0000-0000000d7a02' THEN
    RAISE EXCEPTION 'turn 2: Araminta''s turn left the card on her side';
  END IF;
  IF pg_temp.trails() <> 1 THEN
    RAISE EXCEPTION 'turn 2: expected one trail, found %', pg_temp.trails();
  END IF;
END $$;

-- A round with no turn named (older games) moves nothing.
INSERT INTO public.game_session_rounds(session_id, round_number, game_type)
VALUES ('00000000-0000-0000-0000-0000000d7a51', 3, 'truth_or_dare');
DO $$
BEGIN
  IF pg_temp.card_sender() IS DISTINCT FROM
     '00000000-0000-0000-0000-0000000d7a02' THEN
    RAISE EXCEPTION 'turn 3: a round with no turn moved the card';
  END IF;
END $$;

-- Every other game keeps its rule: a round naming a player moves the card
-- to that player (Mirror's subject is the one acting).
INSERT INTO public.game_sessions(id, relationship_id, initiator_id, game_type,
                                 status)
VALUES ('00000000-0000-0000-0000-0000000d7a52',
        '00000000-0000-0000-0000-0000000d7ae1',
        '00000000-0000-0000-0000-0000000d7a01', 'mirror', 'active');
INSERT INTO public.game_session_rounds(session_id, round_number,
                                       active_partner_id)
VALUES ('00000000-0000-0000-0000-0000000d7a52', 1,
        '00000000-0000-0000-0000-0000000d7a02');
DO $$
BEGIN
  IF (SELECT sender_id FROM public.messages
       WHERE game_session_id = '00000000-0000-0000-0000-0000000d7a52'
         AND media_type = 'game')
     IS DISTINCT FROM '00000000-0000-0000-0000-0000000d7a02' THEN
    RAISE EXCEPTION 'mirror: the card no longer moves to the player named';
  END IF;
END $$;

ROLLBACK;
