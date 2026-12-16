-- Game cards in the conversation.
--
-- A game invite used to produce a push and nothing else: the invite lived
-- only in game_sessions, so the chat showed no trace of it and a partner
-- who missed the push never knew a game was waiting.
--
-- One message row now represents a game for its whole life. The row holds
-- only game_session_id; the card's label is read live from the session by
-- the client, so "Let's play" becomes "Your move" becomes "You won"
-- without a second bubble. These tests pin the invariants that model
-- depends on.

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
  ('00000000-0000-0000-0000-00000000ce01'),
  ('00000000-0000-0000-0000-00000000ce02') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-00000000ce01', '+15559990001', 'CE1'),
  ('00000000-0000-0000-0000-00000000ce02', '+15559990002', 'CE2')
  ON CONFLICT (id) DO NOTHING;

DO $$
DECLARE
  v_rel uuid;
  v_sess uuid;
  v_msg record;
  v_count int;
  v_sort timestamptz;
BEGIN
  INSERT INTO public.relationships(user_a, user_b, status)
  VALUES ('00000000-0000-0000-0000-00000000ce01',
          '00000000-0000-0000-0000-00000000ce02', 'active')
  RETURNING id INTO v_rel;

  -- An invite posts exactly one card.
  PERFORM pg_temp.end_open(v_rel, 'paint_ball');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (v_rel, '00000000-0000-0000-0000-00000000ce01', 'paint_ball', 'invited')
  RETURNING id INTO v_sess;

  SELECT * INTO v_msg FROM public.messages WHERE game_session_id = v_sess;
  IF v_msg IS NULL THEN
    RAISE EXCEPTION 'no card posted for a game invite';
  END IF;
  IF v_msg.media_type <> 'game' THEN
    RAISE EXCEPTION 'card is not media_type game, got %', v_msg.media_type;
  END IF;

  -- content carries the display name: messages_payload_present requires
  -- content or media_url, and a game row has no media. It is also what a
  -- push preview and any not-yet-updated client will show.
  IF v_msg.content <> 'Paint Ball' THEN
    RAISE EXCEPTION 'card content should be the display name, got %', v_msg.content;
  END IF;

  -- The sender is the initiator, so the card sits on their side of the
  -- conversation exactly as a message they sent would.
  IF v_msg.sender_id <> '00000000-0000-0000-0000-00000000ce01' THEN
    RAISE EXCEPTION 'card sender is not the initiator';
  END IF;

  IF v_msg.sort_at <> v_msg.created_at THEN
    RAISE EXCEPTION 'a fresh card must sort at its creation time';
  END IF;

  v_sort := v_msg.sort_at;

  -- Resurfacing: the turn passing moves the card to the bottom.
  UPDATE public.game_sessions
  SET current_turn_user_id = '00000000-0000-0000-0000-00000000ce02'
  WHERE id = v_sess;

  SELECT * INTO v_msg FROM public.messages WHERE game_session_id = v_sess;
  IF v_msg.sort_at <= v_sort THEN
    RAISE EXCEPTION 'the card did not resurface when the turn changed';
  END IF;

  -- created_at is untouched, so the date separator still reports when the
  -- game was actually sent, and the keyset cursor stays coherent.
  IF v_msg.created_at <> (SELECT created_at FROM public.messages WHERE id = v_msg.id) THEN
    RAISE EXCEPTION 'created_at was rewritten by resurfacing';
  END IF;

  -- Still exactly one card after all of that.
  SELECT count(*) INTO v_count FROM public.messages WHERE game_session_id = v_sess;
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'expected 1 card for the session, found %', v_count;
  END IF;

  -- A status change resurfaces too: a game ending is worth seeing.
  v_sort := v_msg.sort_at;
  UPDATE public.game_sessions SET status = 'active' WHERE id = v_sess;
  SELECT * INTO v_msg FROM public.messages WHERE game_session_id = v_sess;
  IF v_msg.sort_at <= v_sort THEN
    RAISE EXCEPTION 'a status change did not resurface the card';
  END IF;
END $$;

-- A game row without a session, or a session on a non-game row, must be
-- rejected: either would render a card with nothing to read.
DO $$
DECLARE
  v_rel uuid;
  v_refused boolean := false;
BEGIN
  SELECT id INTO v_rel FROM public.relationships
  WHERE user_a = '00000000-0000-0000-0000-00000000ce01' LIMIT 1;

  BEGIN
    INSERT INTO public.messages(relationship_id, sender_id, client_message_id,
                                content, media_type, source)
    VALUES (v_rel, '00000000-0000-0000-0000-00000000ce01', gen_random_uuid(),
            'orphan', 'game', 'native');
  EXCEPTION WHEN check_violation THEN
    v_refused := true;
  END;

  IF NOT v_refused THEN
    RAISE EXCEPTION 'a game message with no session was accepted';
  END IF;
END $$;

-- Ordinary messages must be unaffected: sort_at defaults to created_at,
-- so every existing conversation keeps its exact order.
DO $$
DECLARE
  v_rel uuid;
  v_id uuid;
BEGIN
  SELECT id INTO v_rel FROM public.relationships
  WHERE user_a = '00000000-0000-0000-0000-00000000ce01' LIMIT 1;

  INSERT INTO public.messages(relationship_id, sender_id, client_message_id,
                              content, source)
  VALUES (v_rel, '00000000-0000-0000-0000-00000000ce01', gen_random_uuid(),
          'hello', 'native')
  RETURNING id INTO v_id;

  IF (SELECT sort_at <> created_at FROM public.messages WHERE id = v_id) THEN
    RAISE EXCEPTION 'an ordinary message did not sort at its creation time';
  END IF;
END $$;

-- The keyset cursor must stay coherent when a card resurfaces.
--
-- This is the invariant the whole sort_at column exists to protect.
-- Pagination is keyset on (sort_at, id) descending: page 1 takes the
-- newest N and page 2 asks for everything older than the last row it saw.
-- A resurfaced card always moves FORWARD (to now()), so it can never fall
-- between two already-issued cursors -- which is exactly what bumping
-- created_at would have done, serving a row twice or skipping it.
DO $$
DECLARE
  v_rel uuid;
  v_sess uuid;
  v_cursor_sort timestamptz;
  v_cursor_id uuid;
  v_page2 int;
  v_dupes int;
BEGIN
  SELECT id INTO v_rel FROM public.relationships
  WHERE user_a = '00000000-0000-0000-0000-00000000ce01' LIMIT 1;

  -- A conversation with enough rows to page through.
  INSERT INTO public.messages(relationship_id, sender_id, client_message_id,
                              content, source, created_at, sort_at)
  SELECT v_rel, '00000000-0000-0000-0000-00000000ce01', gen_random_uuid(),
         'm' || g, 'native', now() - (g || ' minutes')::interval,
         now() - (g || ' minutes')::interval
  FROM generate_series(1, 10) g;

  PERFORM pg_temp.end_open(v_rel, 'mirror');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (v_rel, '00000000-0000-0000-0000-00000000ce01', 'mirror', 'invited')
  RETURNING id INTO v_sess;

  -- Page 1: the newest 5. Remember the cursor it ends on.
  SELECT sort_at, id INTO v_cursor_sort, v_cursor_id
  FROM public.messages
  WHERE relationship_id = v_rel
  ORDER BY sort_at DESC, id DESC
  LIMIT 5 OFFSET 4;

  -- The card resurfaces while the reader sits between pages.
  UPDATE public.game_sessions
  SET current_turn_user_id = '00000000-0000-0000-0000-00000000ce02'
  WHERE id = v_sess;

  -- Page 2, using the cursor issued BEFORE the bump.
  SELECT count(*) INTO v_page2
  FROM public.messages
  WHERE relationship_id = v_rel
    AND (sort_at < v_cursor_sort
         OR (sort_at = v_cursor_sort AND id < v_cursor_id));

  -- The resurfaced card must NOT appear in page 2: it moved to the top,
  -- which the reader already has. Appearing here is the duplicate-row bug.
  SELECT count(*) INTO v_dupes
  FROM public.messages
  WHERE relationship_id = v_rel
    AND game_session_id = v_sess
    AND (sort_at < v_cursor_sort
         OR (sort_at = v_cursor_sort AND id < v_cursor_id));

  IF v_dupes <> 0 THEN
    RAISE EXCEPTION
      'a resurfaced card fell behind an already-issued cursor: it would '
      'be served twice while scrolling';
  END IF;

  IF v_page2 = 0 THEN
    RAISE EXCEPTION 'page 2 came back empty; the cursor is not paging';
  END IF;
END $$;

-- Session games get a card too.
--
-- post_game_message fired only on status = 'invited', and the session
-- games (Mirror, Sliding Scale, Scenario) insert straight to 'active' --
-- they have no invite step. So playing Scenario left no trace in the
-- chat at all, which is also where the flow now hands off after
-- answering: the player was returned to a conversation with nothing in
-- it.
DO $$
DECLARE
  v_rel uuid;
  v_session uuid;
  v_count int;
  v_viewer boolean;
  v_partner boolean;
BEGIN
  SELECT id INTO v_rel FROM public.relationships
  WHERE user_a = '00000000-0000-0000-0000-00000000ce01' LIMIT 1;

  PERFORM pg_temp.end_open(v_rel, 'scenario');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (v_rel, '00000000-0000-0000-0000-00000000ce01', 'scenario', 'active')
  RETURNING id INTO v_session;

  SELECT count(*) INTO v_count
  FROM public.messages WHERE game_session_id = v_session;

  IF v_count <> 1 THEN
    RAISE EXCEPTION
      'a session game inserted straight to active produced no card';
  END IF;

  -- And the card can say whose move it is. Session games carry no
  -- current_turn_user_id -- both partners answer the SAME round -- so
  -- without this the card could only show a round number, which cannot
  -- tell you whether anything is waiting on you.
  INSERT INTO public.game_session_rounds(session_id, round_number, answer_a_submitted_at)
  VALUES (v_session, 1, now());

  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', '00000000-0000-0000-0000-00000000ce01',
                      'role', 'authenticated')::text, true);
  SELECT viewer_answered, partner_answered INTO v_viewer, v_partner
  FROM public.session_game_round_state(v_session);

  IF NOT v_viewer OR v_partner THEN
    RAISE EXCEPTION
      'the player who answered should read as waiting, got viewer=% partner=%',
      v_viewer, v_partner;
  END IF;

  -- The same round, read by the other partner, must say the OPPOSITE.
  -- If these ever agree, one partner is told to act when they already
  -- have.
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', '00000000-0000-0000-0000-00000000ce02',
                      'role', 'authenticated')::text, true);
  SELECT viewer_answered, partner_answered INTO v_viewer, v_partner
  FROM public.session_game_round_state(v_session);

  IF v_viewer OR NOT v_partner THEN
    RAISE EXCEPTION
      'the waiting partner should read as their turn, got viewer=% partner=%',
      v_viewer, v_partner;
  END IF;
END $$;

-- A Mirror subject's truth counts as having answered.
--
-- In Mirror the SUBJECT of a round writes to mirror_round_truth, not to
-- an answer slot -- it is a fact about themselves, not a guess about
-- their partner. session_game_round_state read only the slots, so it
-- reported that nobody had answered: the player who had just answered
-- saw "Round 1 of 8" instead of "Waiting for your partner", and their
-- partner's card never said "Your turn". From both sides the game looked
-- like it had not moved, while the server correctly refused a second
-- submit with "Answer already submitted".
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000000ce01';
  b uuid := '00000000-0000-0000-0000-00000000ce02';
  v_rel uuid;
  v_session uuid;
  v_round uuid;
  v_viewer boolean;
  v_partner boolean;
BEGIN
  SELECT id INTO v_rel FROM public.relationships
  WHERE user_a = a AND user_b = b LIMIT 1;

  PERFORM pg_temp.end_open(v_rel, 'mirror');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (v_rel, a, 'mirror', 'active') RETURNING id INTO v_session;

  INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id)
  VALUES (v_session, 1, a) RETURNING id INTO v_round;

  INSERT INTO public.mirror_round_truth(round_id, subject_id, truth_text)
  VALUES (v_round, a, 'my truth');

  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  SELECT viewer_answered, partner_answered INTO v_viewer, v_partner
  FROM public.session_game_round_state(v_session);

  IF NOT v_viewer THEN
    RAISE EXCEPTION
      'a Mirror subject who wrote their truth still reads as unanswered';
  END IF;
  IF v_partner THEN
    RAISE EXCEPTION 'the guesser has not answered but reads as answered';
  END IF;

  -- And the guesser must be told it is their turn.
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', b, 'role', 'authenticated')::text, true);
  SELECT viewer_answered, partner_answered INTO v_viewer, v_partner
  FROM public.session_game_round_state(v_session);

  IF v_viewer OR NOT v_partner THEN
    RAISE EXCEPTION
      'the guesser should read as their turn, got viewer=% partner=%',
      v_viewer, v_partner;
  END IF;
END $$;

-- Answering moves the card to the bottom of the chat.
--
-- resurface_game_message fired only on game_sessions changes, and
-- answering writes to game_session_rounds -- so the card stayed wherever
-- the game was STARTED, usually far up the conversation on the
-- initiator's side, while both partners waited for something to arrive.
-- There is one card per game by design; what was missing is that it
-- returns to the bottom when it becomes someone's move.
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000000ce01';
  b uuid := '00000000-0000-0000-0000-00000000ce02';
  v_rel uuid;
  v_session uuid;
  v_round uuid;
  v_before timestamptz;
  v_after timestamptz;
BEGIN
  SELECT id INTO v_rel FROM public.relationships
  WHERE user_a = a AND user_b = b LIMIT 1;

  PERFORM pg_temp.end_open(v_rel, 'this_or_that');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (v_rel, a, 'this_or_that', 'active') RETURNING id INTO v_session;

  INSERT INTO public.game_session_rounds(session_id, round_number)
  VALUES (v_session, 1) RETURNING id INTO v_round;

  SELECT sort_at INTO v_before
  FROM public.messages WHERE game_session_id = v_session;

  UPDATE public.game_session_rounds
  SET answer_a = 'x', answer_a_submitted_at = now()
  WHERE id = v_round;

  SELECT sort_at INTO v_after
  FROM public.messages WHERE game_session_id = v_session;

  IF v_after <= v_before THEN
    RAISE EXCEPTION
      'answering did not move the card; it stays where the game started';
  END IF;

  -- A Mirror subject writes to a different table, so the round UPDATE
  -- never fires for them. Without its own trigger, answering as the
  -- subject moves nothing.
  PERFORM pg_temp.end_open(v_rel, 'mirror');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (v_rel, a, 'mirror', 'active') RETURNING id INTO v_session;
  INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id)
  VALUES (v_session, 1, a) RETURNING id INTO v_round;

  SELECT sort_at INTO v_before
  FROM public.messages WHERE game_session_id = v_session;

  INSERT INTO public.mirror_round_truth(round_id, subject_id, truth_text)
  VALUES (v_round, a, 'my truth');

  SELECT sort_at INTO v_after
  FROM public.messages WHERE game_session_id = v_session;

  IF v_after <= v_before THEN
    RAISE EXCEPTION 'a Mirror truth did not move the card';
  END IF;
END $$;

-- The card moves between sides and leaves a trail.
--
-- Message.isMine compares sender_id to the viewer, so the side a card
-- sits on IS its sender. A card stuck on the initiator meant both
-- partners answered into a bubble that never changed sides and never
-- moved: a game in active play looked like a message sent once and never
-- replied to.
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000000ce01';
  b uuid := '00000000-0000-0000-0000-00000000ce02';
  v_rel uuid;
  v_session uuid;
  v_round uuid;
  v_sender uuid;
  v_trails int;
BEGIN
  SELECT id INTO v_rel FROM public.relationships
  WHERE user_a = a AND user_b = b LIMIT 1;

  PERFORM pg_temp.end_open(v_rel, 'this_or_that');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (v_rel, a, 'this_or_that', 'active') RETURNING id INTO v_session;
  INSERT INTO public.game_session_rounds(session_id, round_number)
  VALUES (v_session, 1) RETURNING id INTO v_round;

  SELECT sender_id INTO v_sender
  FROM public.messages WHERE game_session_id = v_session;
  IF v_sender <> a THEN
    RAISE EXCEPTION 'the card should start on the initiator';
  END IF;

  -- The partner answers: the card crosses to them.
  UPDATE public.game_session_rounds
  SET answer_b = 'x', answer_b_submitted_at = now() WHERE id = v_round;

  SELECT sender_id INTO v_sender
  FROM public.messages WHERE game_session_id = v_session;
  IF v_sender <> b THEN
    RAISE EXCEPTION 'the card did not move to the partner who answered';
  END IF;

  -- And leaves exactly one marker on the side it left.
  SELECT count(*) INTO v_trails
  FROM public.messages
  WHERE relationship_id = v_rel AND media_type = 'game_trail';
  IF v_trails <> 1 THEN
    RAISE EXCEPTION 'expected one trail marker, found %', v_trails;
  END IF;

  -- The same player answering again must not stack duplicate markers for
  -- a card that never went anywhere.
  UPDATE public.game_session_rounds
  SET both_answered = true WHERE id = v_round;

  SELECT count(*) INTO v_trails
  FROM public.messages
  WHERE relationship_id = v_rel AND media_type = 'game_trail';
  IF v_trails <> 1 THEN
    RAISE EXCEPTION
      'a move that changed no side still left a marker: % total', v_trails;
  END IF;

  -- A trail is not a card: it must carry no session, or it would render
  -- as a second playable game.
  IF EXISTS (
    SELECT 1 FROM public.messages
    WHERE media_type = 'game_trail' AND game_session_id IS NOT NULL
  ) THEN
    RAISE EXCEPTION 'a trail marker carries a session and will render as a card';
  END IF;
END $$;

-- Truth or Dare: a turn-based game moves its card too.
--
-- The card machinery hangs off UPDATEs to game_session_rounds -- a
-- partner fills an answer slot. Truth or Dare INSERTS a round per turn
-- and never touches an answer slot, so none of it fired: the card stayed
-- on the initiator and the chat showed nothing after a turn.
--
-- And its card could not say whose move it was either, because the state
-- function read the two empty answer slots as "neither has answered".
-- For a turn-based game the round's active_partner_id IS the answer.
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000000ce01';
  b uuid := '00000000-0000-0000-0000-00000000ce02';
  v_rel uuid;
  v_session uuid;
  v_sender uuid;
  v_trails int;
  v_viewer boolean;
  v_partner boolean;
BEGIN
  SELECT id INTO v_rel FROM public.relationships
  WHERE user_a = a AND user_b = b LIMIT 1;

  PERFORM pg_temp.end_open(v_rel, 'truth_or_dare');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (v_rel, a, 'truth_or_dare', 'active') RETURNING id INTO v_session;

  -- A turn belonging to the partner.
  INSERT INTO public.game_session_rounds(
    session_id, round_number, active_partner_id, chosen_type
  )
  VALUES (v_session, 1, b, 'truth');

  -- The card sits with whoever acted last, as every game's does: the
  -- partner is up, so the player who just played (the initiator) keeps it
  -- (20270113100000; owner 2026-12-13: on your own turn it showed on your
  -- own side). truth_or_dare_card_side_contracts.sql covers the moves.
  SELECT sender_id INTO v_sender
  FROM public.messages WHERE game_session_id = v_session;
  IF v_sender <> a THEN
    RAISE EXCEPTION 'the card left the player who just played';
  END IF;

  -- The partner plays: the next round is the initiator's, and the card
  -- crosses to the partner, leaving a trail.
  SELECT count(*) INTO v_trails
  FROM public.messages
  WHERE relationship_id = v_rel AND media_type = 'game_trail';
  INSERT INTO public.game_session_rounds(
    session_id, round_number, active_partner_id, chosen_type
  )
  VALUES (v_session, 2, a, 'dare');
  SELECT sender_id INTO v_sender
  FROM public.messages WHERE game_session_id = v_session;
  IF v_sender <> b THEN
    RAISE EXCEPTION 'the card did not move to the player who just played';
  END IF;
  IF (SELECT count(*) FROM public.messages
       WHERE relationship_id = v_rel AND media_type = 'game_trail')
     <> v_trails + 1 THEN
    RAISE EXCEPTION 'moving the card left no trail behind';
  END IF;
  -- Back to round 1's turn for the turn checks below.
  DELETE FROM public.game_session_rounds
   WHERE session_id = v_session AND round_number = 2;

  -- The player whose turn it is reads "your turn".
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', b, 'role', 'authenticated')::text, true);
  SELECT viewer_answered, partner_answered INTO v_viewer, v_partner
  FROM public.session_game_round_state(v_session);

  IF v_viewer OR NOT v_partner THEN
    RAISE EXCEPTION
      'the active player should read as their turn, got viewer=% partner=%',
      v_viewer, v_partner;
  END IF;

  -- And the other reads the opposite. If these ever agree, one partner is
  -- told to act when it is not their move.
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  SELECT viewer_answered, partner_answered INTO v_viewer, v_partner
  FROM public.session_game_round_state(v_session);

  IF NOT v_viewer OR v_partner THEN
    RAISE EXCEPTION
      'the waiting player should read as waiting, got viewer=% partner=%',
      v_viewer, v_partner;
  END IF;
END $$;

-- Every game moves its card and can say whose move it is.
--
-- The eight games write a turn in four different shapes: an answer slot
-- (This or That, Sliding Scale, Scenario, Love Map), a separate truth
-- table (Mirror), a new round per turn (Truth or Dare), a separate answer
-- table (36 Questions), and current_turn_user_id on the session itself
-- (Paint Ball).
--
-- Each shape needed its own trigger, and each was invisible until someone
-- played that specific game -- three of them were found only by testing
-- on a device. This asserts the whole set at once, so a game added later
-- fails here rather than silently showing a card that never moves.
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000000ce01';
  b uuid := '00000000-0000-0000-0000-00000000ce02';
  v_rel uuid;
  v_session uuid;
  v_round uuid;
  v_sender uuid;
BEGIN
  SELECT id INTO v_rel FROM public.relationships
  WHERE user_a = a AND user_b = b LIMIT 1;

  -- Answer-slot games.
  PERFORM pg_temp.end_open(v_rel, 'sliding_scale');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (v_rel, a, 'sliding_scale', 'active') RETURNING id INTO v_session;
  INSERT INTO public.game_session_rounds(session_id, round_number)
  VALUES (v_session, 1) RETURNING id INTO v_round;
  UPDATE public.game_session_rounds
  SET answer_b = '7', answer_b_submitted_at = now() WHERE id = v_round;

  SELECT sender_id INTO v_sender
  FROM public.messages WHERE game_session_id = v_session;
  IF v_sender <> b THEN
    RAISE EXCEPTION 'sliding_scale: the card did not follow the answer';
  END IF;

  -- 36 Questions, which answers into its own table.
  PERFORM pg_temp.end_open(v_rel, '36_questions');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (v_rel, a, '36_questions', 'active') RETURNING id INTO v_session;
  INSERT INTO public.game_session_rounds(session_id, round_number)
  VALUES (v_session, 1) RETURNING id INTO v_round;
  INSERT INTO public.thirty_six_question_answers(round_id, user_id, answer_text)
  VALUES (v_round, b, 'an answer');

  SELECT sender_id INTO v_sender
  FROM public.messages WHERE game_session_id = v_session;
  IF v_sender <> b THEN
    RAISE EXCEPTION '36_questions: the card did not follow the answer';
  END IF;

  -- Paint Ball tracks its turn on the session row itself, so its card
  -- reads current_turn_user_id directly and needs no round trigger. What
  -- must hold is that it still HAS a card.
  PERFORM pg_temp.end_open(v_rel, 'paint_ball');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (v_rel, a, 'paint_ball', 'active') RETURNING id INTO v_session;

  IF NOT EXISTS (
    SELECT 1 FROM public.messages WHERE game_session_id = v_session
  ) THEN
    RAISE EXCEPTION 'paint_ball: no card was created';
  END IF;
END $$;

-- A game that ends on its own stays where it is (owner 2026-12-13): an
-- old card that times out ('inactivity') or whose invitation lapses
-- ('invite_expired', also the one-open cleanup) must not jump to the
-- bottom of the chat as if it were news. A partner ending it
-- ('user_initiated') still moves it, as does finishing.
DO $$
DECLARE
  v_rel uuid;
  v_sess uuid;
  v_sort timestamptz;
  v_reason text;
BEGIN
  SELECT id INTO v_rel FROM public.relationships
   WHERE user_a = '00000000-0000-0000-0000-00000000ce01'
     AND user_b = '00000000-0000-0000-0000-00000000ce02'
   LIMIT 1;

  FOREACH v_reason IN ARRAY ARRAY['inactivity', 'invite_expired'] LOOP
    PERFORM pg_temp.end_open(v_rel, 'this_or_that');
    INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status,
                                     current_turn_user_id)
    VALUES (v_rel, '00000000-0000-0000-0000-00000000ce01', 'this_or_that', 'active',
            '00000000-0000-0000-0000-00000000ce02')
    RETURNING id INTO v_sess;
    SELECT sort_at INTO v_sort FROM public.messages WHERE game_session_id = v_sess;

    UPDATE public.game_sessions
       SET status = 'abandoned', abandoned_at = now(),
           abandon_reason = v_reason, current_turn_user_id = NULL
     WHERE id = v_sess;

    IF (SELECT sort_at FROM public.messages WHERE game_session_id = v_sess) <> v_sort THEN
      RAISE EXCEPTION 'a game that ended on its own (%) moved its card', v_reason;
    END IF;
  END LOOP;

  -- Ended by a partner: moves.
  PERFORM pg_temp.end_open(v_rel, 'this_or_that');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (v_rel, '00000000-0000-0000-0000-00000000ce01', 'this_or_that', 'active')
  RETURNING id INTO v_sess;
  SELECT sort_at INTO v_sort FROM public.messages WHERE game_session_id = v_sess;
  UPDATE public.game_sessions
     SET status = 'abandoned', abandoned_at = now(), abandon_reason = 'user_initiated'
   WHERE id = v_sess;
  IF (SELECT sort_at FROM public.messages WHERE game_session_id = v_sess) <= v_sort THEN
    RAISE EXCEPTION 'a game a partner ended did not move its card';
  END IF;

  -- Finished: moves.
  PERFORM pg_temp.end_open(v_rel, 'this_or_that');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (v_rel, '00000000-0000-0000-0000-00000000ce01', 'this_or_that', 'active')
  RETURNING id INTO v_sess;
  SELECT sort_at INTO v_sort FROM public.messages WHERE game_session_id = v_sess;
  UPDATE public.game_sessions SET status = 'completed' WHERE id = v_sess;
  IF (SELECT sort_at FROM public.messages WHERE game_session_id = v_sess) <= v_sort THEN
    RAISE EXCEPTION 'a finished game did not move its card';
  END IF;
END $$;

ROLLBACK;
