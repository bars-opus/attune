-- A push when an answer passes the move in This or That, Truth or Dare and
-- 36 Questions; This or That's reminder is queued by the server; a player's
-- own Word Hunt Start and Truth or Dare draw cancel their pending push.
--
-- WHAT WAS MISSING. 20261201100020 queues a push when game_sessions moves
-- (a Join, a roll, the next This or That card, an end). Three of the five
-- launch games write the move that passes the turn to another table: This
-- or That's pick (this_or_that_round_answers), 36 Questions' answer
-- (thirty_six_question_answers) and Truth or Dare's answered card
-- (game_session_rounds.both_answered). Nothing told the partner. This or
-- That's "Send a reminder" read a device id nothing writes and sent nothing.
--
-- THE QUEUE IS TOUCHED ONLY THROUGH 20261201100020's TWO FUNCTIONS,
-- public.game_cancel_turn_push and public.game_queue_turn_push. Nothing here
-- inserts into or updates public.scheduled_notifications itself. This file
-- relies on that: both functions lock the session's game_sessions row
-- (FOR UPDATE) before they touch the queue, so every path keeps one lock
-- order -- the session row, then the queue -- and at most one push is
-- pending per recipient and session whoever calls them.
--
-- THE TRIGGERS. Each function is SECURITY DEFINER with search_path = '',
-- revoked from PUBLIC, anon and authenticated. Each acts only for a real
-- caller (auth.uid() not null: a sweep or a cron tells nobody and cancels
-- nothing here), first cancels the caller's own pending push for the
-- session -- a player who has just written a move is evidently in the game,
-- also when the move queues nothing -- and then calls the helper at most
-- once. Each wraps its whole body and turns any error into a WARNING that
-- names it: a push never fails a move.
--
--   game_push_on_this_or_that_pick   AFTER INSERT on this_or_that_round_answers
--     (a changed pick is the ON CONFLICT update of the same row: no INSERT
--     trigger fires). The other member has no pick for the round yet ->
--     'turn' to them.
--   game_push_on_round_complete      AFTER UPDATE OF both_answered on
--     game_session_rounds, when it becomes true. Only for a Truth or Dare or
--     This or That session (see LOCK ORDER for why not 36 Questions or the
--     others: nothing would be queued for them, and the session lock taken
--     there would invert the 36 Questions skip's order).
--       a. Truth or Dare with an active_partner_id -> 'turn' to the member
--          who is not it (the reader).
--       b. This or That and round_number < total_rounds -> 'turn' to the
--          chooser of the next card: user_a when (round_number + 1) % 2 = 0,
--          else user_b (20260934100000:481-486), read from the relationship.
--       c. anything else: nothing.
--   game_push_on_thirty_six_answer   AFTER INSERT on thirty_six_question_answers
--     (an edit is an UPDATE, the app's upsert of an existing row too: no INSERT
--     trigger fires) -> 'turn' to the member who did not answer. Before Join
--     the helper's 'active' rule holds it back (decision 18).
--   game_push_lock_on_thirty_six_answer  BEFORE INSERT on
--     thirty_six_question_answers. Locks the session row and nothing else,
--     and only for a fresh answer (no row yet for that round and player).
--     See LOCK ORDER.
--   game_push_cancel_on_word_hunt_start  AFTER INSERT on word_hunt_attempts:
--     the attempt is inserted only by word_hunt_start; a guess
--     (word_hunt_submit) and a give-up UPDATE that row, so this fires for
--     Start alone. The row's own player -> their pending push is cancelled.
--     Queues nothing.
--   game_push_cancel_on_round_drawn  BEFORE INSERT on game_session_rounds,
--     for a Truth or Dare session whose new round's active_partner_id is the
--     caller (the phone draws the card by inserting the round) -> the
--     caller's pending push is cancelled. Queues nothing.
--
-- LOCK ORDER. The session row before the queue, on every path; and, where a
-- path also locks a round, the session row before the round where any other
-- path does so:
--   This or That pick: submit_this_or_that_answer locks the round and the
--     session (FOR UPDATE OF r, s) before it inserts the pick; the pick's
--     trigger, bump_this_or_that_answer_version, the round's both_answered
--     update, bump_this_or_that_session_version and the round trigger above
--     all find the session row already held. Two picks of one round
--     serialise on the round at the function's first statement.
--   36 Questions answer: replace_thirty_six_question (the skip) locks the
--     session, then the round FOR UPDATE. A fresh answer's foreign key check
--     takes KEY SHARE on the round, an AFTER trigger: had the session lock
--     been taken only in the AFTER trigger, an answer and a skip could each
--     hold what the other waits for. game_push_lock_on_thirty_six_answer
--     takes the session row in BEFORE INSERT, ahead of the key check, so the
--     answer goes session -> round -> queue -> the chat card, as the skip goes
--     session -> round. It is not taken for an upsert onto an existing row:
--     that is an update, takes no lock on the round, fires no push, and the
--     skip's second check relies on it committing at once.
--     mark_thirty_six_round_complete updates the round first and never takes
--     the session row: the round trigger above does nothing for 36 Questions.
--   Truth or Dare: submit_truth_or_dare_answer locks the round, then the
--     round trigger takes the session (no path takes them the other way). A
--     draw takes the session in BEFORE INSERT, before its foreign key's KEY
--     SHARE on that same row: an AFTER trigger would upgrade a KEY SHARE to
--     FOR UPDATE and could deadlock with the partner's own session update
--     (a Leave), whose trigger makes the same upgrade.
--   Word Hunt Start: word_hunt_start locks the session before it inserts the
--     attempt; the trigger finds it held.
--
-- THE REMINDER. public.request_this_or_that_reminder(uuid) is restated from
-- its one definition, 20260934100000_this_or_that_game_hardening.sql lines
-- 1060-1168, with its REVOKE / GRANT of lines 1170-1173 repeated. It is not
-- one of the wrapped read functions (no __ungated twin) and no second
-- overload is made. The diff against those lines is exactly one added line:
--   94a95
--   >   PERFORM public.game_queue_turn_push(p_session_id, v_recipient_id, 'reminder');
-- (diff <(sed -n '1060,1168p' 20260934100000_...) <(sed -n '372,481p' this
-- file)), right after its UPDATE ... SET remind_last_sent_at. Everything else is identical:
-- its checks, its three refusals, the stamp, the read of
-- profiles.onesignal_player_id and its reply (recipient_id, player_id,
-- sender_name). The helper queues the reminder due at once, in the words of
-- a turn ('Your move' / 'This or That is waiting for you.', decision 22),
-- replacing the recipient's pending turn push; for a recipient in a quiet
-- state or with pushes off it queues nothing and the reply is the same, so
-- the sender cannot tell.

-- ---------------------------------------------------------------------
-- This or That: a pick.
-- ---------------------------------------------------------------------
CREATE FUNCTION public.game_push_on_this_or_that_pick()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid;
  v_session_id uuid;
  v_other uuid;
BEGIN
  BEGIN
    v_actor := auth.uid();
    IF v_actor IS NOT NULL THEN
      SELECT r.session_id INTO v_session_id
        FROM public.game_session_rounds r
       WHERE r.id = NEW.round_id;
      IF v_session_id IS NOT NULL THEN
        PERFORM public.game_cancel_turn_push(v_session_id, v_actor);

        SELECT CASE WHEN rel.user_a = NEW.user_id THEN rel.user_b
                    WHEN rel.user_b = NEW.user_id THEN rel.user_a END
          INTO v_other
          FROM public.game_sessions s
          JOIN public.relationships rel ON rel.id = s.relationship_id
         WHERE s.id = v_session_id;

        IF v_other IS NOT NULL AND NOT EXISTS (
          SELECT 1 FROM public.this_or_that_round_answers a
           WHERE a.round_id = NEW.round_id AND a.user_id = v_other
        ) THEN
          PERFORM public.game_queue_turn_push(v_session_id, v_other, 'turn');
        END IF;
      END IF;
    END IF;
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'game_push_on_this_or_that_pick: %', SQLERRM;
  END;
  RETURN NEW;
END;
$$;

-- ---------------------------------------------------------------------
-- Truth or Dare and This or That: a round answered by both.
-- ---------------------------------------------------------------------
CREATE FUNCTION public.game_push_on_round_complete()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid;
  v_game_type text;
  v_total_rounds integer;
  v_user_a uuid;
  v_user_b uuid;
  v_recipient uuid;
BEGIN
  BEGIN
    v_actor := auth.uid();
    IF v_actor IS NOT NULL AND NEW.session_id IS NOT NULL THEN
      SELECT s.game_type, s.total_rounds, rel.user_a, rel.user_b
        INTO v_game_type, v_total_rounds, v_user_a, v_user_b
        FROM public.game_sessions s
        JOIN public.relationships rel ON rel.id = s.relationship_id
       WHERE s.id = NEW.session_id;

      IF v_game_type IN ('truth_or_dare', 'this_or_that') THEN
        PERFORM public.game_cancel_turn_push(NEW.session_id, v_actor);

        IF v_game_type = 'truth_or_dare' AND NEW.active_partner_id IS NOT NULL THEN
          -- a: the reader is the member who did not answer the card.
          v_recipient := CASE WHEN NEW.active_partner_id = v_user_a THEN v_user_b
                              WHEN NEW.active_partner_id = v_user_b THEN v_user_a END;
        ELSIF v_game_type = 'this_or_that'
              AND NEW.round_number < v_total_rounds THEN
          -- b: the next card's chooser (20260934100000:481-486).
          v_recipient := CASE WHEN (NEW.round_number + 1) % 2 = 0 THEN v_user_a
                              ELSE v_user_b END;
        END IF;
        -- c: anything else leaves v_recipient NULL: nothing is queued.

        IF v_recipient IS NOT NULL THEN
          PERFORM public.game_queue_turn_push(NEW.session_id, v_recipient, 'turn');
        END IF;
      END IF;
    END IF;
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'game_push_on_round_complete: %', SQLERRM;
  END;
  RETURN NEW;
END;
$$;

-- ---------------------------------------------------------------------
-- 36 Questions: an answer.
-- ---------------------------------------------------------------------
-- Takes the session row ahead of the answer's foreign key check (LOCK
-- ORDER above). Locks nothing else and touches no queue row.
CREATE FUNCTION public.game_push_lock_on_thirty_six_answer()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  BEGIN
    IF auth.uid() IS NOT NULL AND NOT EXISTS (
      SELECT 1 FROM public.thirty_six_question_answers a
       WHERE a.round_id = NEW.round_id AND a.user_id = NEW.user_id
    ) THEN
      PERFORM 1
        FROM public.game_sessions s
       WHERE s.id = (SELECT r.session_id FROM public.game_session_rounds r
                      WHERE r.id = NEW.round_id)
         FOR UPDATE;
    END IF;
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'game_push_lock_on_thirty_six_answer: %', SQLERRM;
  END;
  RETURN NEW;
END;
$$;

CREATE FUNCTION public.game_push_on_thirty_six_answer()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid;
  v_session_id uuid;
  v_other uuid;
BEGIN
  BEGIN
    v_actor := auth.uid();
    IF v_actor IS NOT NULL THEN
      SELECT r.session_id INTO v_session_id
        FROM public.game_session_rounds r
       WHERE r.id = NEW.round_id;
      IF v_session_id IS NOT NULL THEN
        PERFORM public.game_cancel_turn_push(v_session_id, v_actor);

        SELECT CASE WHEN rel.user_a = NEW.user_id THEN rel.user_b
                    WHEN rel.user_b = NEW.user_id THEN rel.user_a END
          INTO v_other
          FROM public.game_sessions s
          JOIN public.relationships rel ON rel.id = s.relationship_id
         WHERE s.id = v_session_id;

        IF v_other IS NOT NULL THEN
          PERFORM public.game_queue_turn_push(v_session_id, v_other, 'turn');
        END IF;
      END IF;
    END IF;
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'game_push_on_thirty_six_answer: %', SQLERRM;
  END;
  RETURN NEW;
END;
$$;

-- ---------------------------------------------------------------------
-- Word Hunt: Start. Cancels only; queues nothing.
-- ---------------------------------------------------------------------
CREATE FUNCTION public.game_push_cancel_on_word_hunt_start()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid;
BEGIN
  BEGIN
    v_actor := auth.uid();
    IF v_actor IS NOT NULL AND NEW.user_id = v_actor THEN
      PERFORM public.game_cancel_turn_push(NEW.session_id, v_actor);
    END IF;
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'game_push_cancel_on_word_hunt_start: %', SQLERRM;
  END;
  RETURN NEW;
END;
$$;

-- ---------------------------------------------------------------------
-- Truth or Dare: a card drawn. Cancels only; queues nothing.
-- ---------------------------------------------------------------------
CREATE FUNCTION public.game_push_cancel_on_round_drawn()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid;
BEGIN
  BEGIN
    v_actor := auth.uid();
    IF v_actor IS NOT NULL
       AND NEW.session_id IS NOT NULL
       AND NEW.active_partner_id = v_actor
       AND EXISTS (
         SELECT 1 FROM public.game_sessions s
          WHERE s.id = NEW.session_id AND s.game_type = 'truth_or_dare'
       ) THEN
      PERFORM public.game_cancel_turn_push(NEW.session_id, v_actor);
    END IF;
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'game_push_cancel_on_round_drawn: %', SQLERRM;
  END;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.game_push_on_this_or_that_pick() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.game_push_on_round_complete() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.game_push_lock_on_thirty_six_answer() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.game_push_on_thirty_six_answer() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.game_push_cancel_on_word_hunt_start() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.game_push_cancel_on_round_drawn() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS game_push_on_round_complete ON public.game_session_rounds;
CREATE TRIGGER game_push_on_round_complete
  AFTER UPDATE OF both_answered ON public.game_session_rounds
  FOR EACH ROW WHEN (NEW.both_answered IS TRUE AND OLD.both_answered IS DISTINCT FROM TRUE)
  EXECUTE FUNCTION public.game_push_on_round_complete();

DROP TRIGGER IF EXISTS game_push_on_this_or_that_pick ON public.this_or_that_round_answers;
CREATE TRIGGER game_push_on_this_or_that_pick
  AFTER INSERT ON public.this_or_that_round_answers
  FOR EACH ROW EXECUTE FUNCTION public.game_push_on_this_or_that_pick();

DROP TRIGGER IF EXISTS game_push_lock_on_thirty_six_answer ON public.thirty_six_question_answers;
CREATE TRIGGER game_push_lock_on_thirty_six_answer
  BEFORE INSERT ON public.thirty_six_question_answers
  FOR EACH ROW EXECUTE FUNCTION public.game_push_lock_on_thirty_six_answer();

DROP TRIGGER IF EXISTS game_push_on_thirty_six_answer ON public.thirty_six_question_answers;
CREATE TRIGGER game_push_on_thirty_six_answer
  AFTER INSERT ON public.thirty_six_question_answers
  FOR EACH ROW EXECUTE FUNCTION public.game_push_on_thirty_six_answer();

DROP TRIGGER IF EXISTS game_push_cancel_on_word_hunt_start ON public.word_hunt_attempts;
CREATE TRIGGER game_push_cancel_on_word_hunt_start
  AFTER INSERT ON public.word_hunt_attempts
  FOR EACH ROW EXECUTE FUNCTION public.game_push_cancel_on_word_hunt_start();

DROP TRIGGER IF EXISTS game_push_cancel_on_round_drawn ON public.game_session_rounds;
CREATE TRIGGER game_push_cancel_on_round_drawn
  BEFORE INSERT ON public.game_session_rounds
  FOR EACH ROW EXECUTE FUNCTION public.game_push_cancel_on_round_drawn();

-- ---------------------------------------------------------------------
-- This or That's reminder (restated; see THE REMINDER above).
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.request_this_or_that_reminder(
  p_session_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_user_a uuid;
  v_user_b uuid;
  v_current_round integer;
  v_remind_last_sent_at timestamptz;
  v_answer_a text;
  v_answer_b text;
  v_answer_a_submitted_at timestamptz;
  v_answer_b_submitted_at timestamptz;
  v_recipient_id uuid;
  v_sender_name text;
  v_player_id text;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT
    rel.user_a,
    rel.user_b,
    session_row.current_round,
    session_row.remind_last_sent_at
    INTO v_user_a, v_user_b, v_current_round, v_remind_last_sent_at
  FROM public.game_sessions session_row
  JOIN public.relationships rel ON rel.id = session_row.relationship_id
  WHERE session_row.id = p_session_id
    AND session_row.game_type = 'this_or_that'
    AND session_row.status = 'active'
    AND (rel.user_a = v_user_id OR rel.user_b = v_user_id)
  FOR UPDATE OF session_row;

  IF v_user_a IS NULL THEN
    RAISE EXCEPTION 'Active session unavailable';
  END IF;

  SELECT
    max(private_answer.choice) FILTER (
      WHERE private_answer.user_id = v_user_a
    ),
    max(private_answer.choice) FILTER (
      WHERE private_answer.user_id = v_user_b
    ),
    max(private_answer.submitted_at) FILTER (
      WHERE private_answer.user_id = v_user_a
    ),
    max(private_answer.submitted_at) FILTER (
      WHERE private_answer.user_id = v_user_b
    )
    INTO
      v_answer_a,
      v_answer_b,
      v_answer_a_submitted_at,
      v_answer_b_submitted_at
  FROM public.game_session_rounds round_row
  LEFT JOIN public.this_or_that_round_answers private_answer
    ON private_answer.round_id = round_row.id
  WHERE round_row.session_id = p_session_id
    AND round_row.round_number = v_current_round;

  IF v_user_id = v_user_a THEN
    IF v_answer_a IS NULL OR v_answer_b IS NOT NULL THEN
      RAISE EXCEPTION 'A reminder is not available for this round';
    END IF;
    IF v_answer_a_submitted_at > now() - interval '2 hours' THEN
      RAISE EXCEPTION 'The reminder is not ready yet';
    END IF;
    v_recipient_id := v_user_b;
  ELSE
    IF v_answer_b IS NULL OR v_answer_a IS NOT NULL THEN
      RAISE EXCEPTION 'A reminder is not available for this round';
    END IF;
    IF v_answer_b_submitted_at > now() - interval '2 hours' THEN
      RAISE EXCEPTION 'The reminder is not ready yet';
    END IF;
    v_recipient_id := v_user_a;
  END IF;

  IF v_remind_last_sent_at IS NOT NULL
     AND v_remind_last_sent_at > now() - interval '4 hours' THEN
    RAISE EXCEPTION 'A reminder was sent recently';
  END IF;

  UPDATE public.game_sessions
     SET remind_last_sent_at = now()
   WHERE id = p_session_id;
  PERFORM public.game_queue_turn_push(p_session_id, v_recipient_id, 'reminder');

  SELECT profile.display_name INTO v_sender_name
  FROM public.profiles profile
  WHERE profile.id = v_user_id;
  SELECT profile.onesignal_player_id INTO v_player_id
  FROM public.profiles profile
  WHERE profile.id = v_recipient_id;

  RETURN jsonb_build_object(
    'recipient_id', v_recipient_id,
    'player_id', v_player_id,
    'sender_name', COALESCE(v_sender_name, 'Your partner')
  );
END;
$$;

REVOKE ALL ON FUNCTION public.request_this_or_that_reminder(uuid)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.request_this_or_that_reminder(uuid)
  TO authenticated;
