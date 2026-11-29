-- Whose move between moves: the server names who is waited on (Games
-- platform phase 5, task 5; owner decision 40).
-- THIS FILE REPLACES session_game_round_state__ungated AND MUST NEVER NAME
-- public.session_game_round_state(uuid) IN A CREATE OR A GRANT.
--
-- public.session_game_round_state(uuid) is a WRAPPER since
-- 20261018110200_chapter_reads.sql:326-412: it answers a closed chapter's
-- former members nothing, then forwards to the real body, which that file
-- renamed to session_game_round_state__ungated and revoked from PUBLIC, anon
-- and authenticated. A CREATE OR REPLACE under the wrapper's name would
-- overwrite the gate and reopen a closed chapter's games. Only the real body
-- is replaced here, under its own name, with the same argument name
-- (p_session_id: the wrapper passes it by position, and CREATE OR REPLACE
-- cannot rename it), the same result and the same attributes; the revoke is
-- repeated and nothing is granted. The wrapper is not touched
-- (supabase/tests/whose_move_contracts.sql, BLOCK wrapper_intact and
-- closed_chapter_silent).
--
-- What was wrong, in four places (each answered by the session's own row
-- and the couple; every other answer is what it was):
--   1. Truth or Dare between moves: once a card was answered, and before
--      the next card was turned (just joined; just after Next), no card was
--      open, so the function answered no row and the card and the hub could
--      not say whose move it was. Now the round of current_round names who
--      is waited on: an answered card's reader (the member who is not its
--      active_partner_id); a card not yet turned, its turn player (the
--      inviter on odd rounds, the other on even, as the app decides it in
--      truth_or_dare_session_router_screen.dart). Only up to the last
--      round: a game past total_rounds but still 'active' names nobody, as
--      before (no such state is written today: the app completes the game
--      in the same update that moves it past the last round).
--   2. Word Hunt has no rounds, so the function answered no row. Now it
--      answers (the viewer's attempt is over, false): the partner's side is
--      always false, because the game does not tell a player whether the
--      partner has finished (get_word_hunt_state withholds it; decision 44).
--   3. This or That after a reveal that is not the last: the function
--      answered the next, unchosen round's (false, false) to both. Now the
--      member who chooses the next card is waited on (user_a when the next
--      round's number is even, else user_b; 20260934100000:481-486).
--   4. This or That's picks moved to this_or_that_round_answers in
--      20260934100000, which the function never read: a player who had
--      picked read "Your turn" until the reveal. "Has done their part" gains
--      that fourth storage shape, beside the answer slot, the Mirror truth
--      and the 36 Questions answer, for the viewer and for the partner. Only
--      whether a pick row exists is read, never which side was picked
--      (This or That's own read already tells the partner that a pick
--      exists: has_answer_a / has_answer_b). Kept by decision 43: the
--      contract block this_or_that_one_picked failed before this file
--      ((false, false) to both, the picker included). The pick is read only
--      when the session is a This or That game that is 'active': a session
--      not in play answers what it answered before, and no other game's
--      round is ever probed.
--
-- The source is the body's LAST definition, written under the name clients
-- then called: 20260932210000_thirty_six_card_moves.sql:41-130 (the database
-- holds that body byte for byte under the renamed name). Trap 2, the diff:
--   diff <(sed -n '41,130p' supabase/migrations/20260932210000_thirty_six_card_moves.sql) \
--        <(sed -n '81,256p' supabase/migrations/20261201100060_whose_move_between_moves.sql)
--     1c1           the name line: session_game_round_state( becomes
--                   session_game_round_state__ungated(
--     14a15,25      ten declarations added (and one comment line)
--     21a33,35      the first SELECT gains seven columns, on lines of their own
--     22a37         its INTO gains the seven variables, on a line of its own
--     52a68,126     blocks 1 to 3 added after the open-turn block
--     69a144,149    the viewer's fourth shape (OR, for This or That in play, EXISTS)
--     82a163,168    the partner's fourth shape (the same)
-- Nothing is removed, changed or reordered: every other line is identical.
-- The open-turn block (a turned Truth or Dare card), the last query's three
-- existing shapes, the member check and the no-user return are as they were.
--
-- It stays a pure read: STABLE, no FOR UPDATE / FOR SHARE, no write, no call
-- to anything that writes or locks. Its cost per call over the old body: the
-- first SELECT reads the same two rows it read; a Truth or Dare session with
-- no open card does one more read of game_session_rounds by (session_id,
-- round_number); a Word Hunt session one EXISTS on word_hunt_attempts by its
-- primary key (session_id, user_id); a This or That session one EXISTS on
-- game_session_rounds by (session_id, round_number) and, when it falls
-- through to the last query, two EXISTS on this_or_that_round_answers by its
-- primary key (round_id, user_id). Every other game type, and a This or
-- That session not in play, pays nothing more.
CREATE OR REPLACE FUNCTION public.session_game_round_state__ungated(
  p_session_id uuid
)
RETURNS TABLE (viewer_answered boolean, partner_answered boolean)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_is_user_a boolean;
  v_partner uuid;
  v_active uuid;
  -- File E: the session and the couple, read by the first SELECT.
  v_type text;
  v_status text;
  v_round int;
  v_total int;
  v_initiator uuid;
  v_user_a uuid;
  v_user_b uuid;
  v_waited uuid;
  v_round_active uuid;
  v_round_done boolean;
BEGIN
  IF v_user_id IS NULL THEN
    RETURN;
  END IF;

  SELECT (r.user_a = v_user_id),
         CASE WHEN r.user_a = v_user_id THEN r.user_b ELSE r.user_a END
         -- File E: the session and the couple.
         , gs.game_type, gs.status, GREATEST(COALESCE(gs.current_round, 1), 1),
         gs.total_rounds, gs.initiator_id, r.user_a, r.user_b
  INTO v_is_user_a, v_partner
       , v_type, v_status, v_round, v_total, v_initiator, v_user_a, v_user_b
  FROM public.game_sessions gs
  JOIN public.relationships r ON r.id = gs.relationship_id
  WHERE gs.id = p_session_id
    AND (r.user_a = v_user_id OR r.user_b = v_user_id);

  IF v_is_user_a IS NULL THEN
    RETURN;
  END IF;

  -- Turn-based: the newest round names whose move it is.
  --
  -- Restricted BY GAME TYPE. Mirror also fills active_partner_id -- it
  -- names the round's SUBJECT -- but there the active partner is the one
  -- who ANSWERS, not the one being waited on, so keying on the column
  -- alone inverts Mirror entirely.
  SELECT gsr.active_partner_id INTO v_active
  FROM public.game_session_rounds gsr
  JOIN public.game_sessions gs ON gs.id = gsr.session_id
  WHERE gsr.session_id = p_session_id
    AND gs.game_type = 'truth_or_dare'
    AND gsr.active_partner_id IS NOT NULL
    AND gsr.both_answered IS NOT TRUE
  ORDER BY gsr.round_number DESC
  LIMIT 1;

  IF v_active IS NOT NULL THEN
    RETURN QUERY SELECT (v_active <> v_user_id), (v_active = v_user_id);
    RETURN;
  END IF;

  -- File E, 1. Truth or Dare between moves. No card is open, so the round
  -- of current_round names who is waited on: a card not yet turned is its
  -- turn player's (the inviter's on odd rounds, the other's on even, as the
  -- app decides it); a card answered is read by the other partner, who taps
  -- Next. Only up to the last round: a game past it names nobody (a NULL
  -- total_rounds counts as 0 and names nobody; the column is NOT NULL and a
  -- real game always has one).
  IF v_type = 'truth_or_dare' AND v_status = 'active'
     AND v_round <= COALESCE(v_total, 0) THEN
    SELECT gsr.active_partner_id, gsr.both_answered
    INTO v_round_active, v_round_done
    FROM public.game_session_rounds gsr
    WHERE gsr.session_id = p_session_id
      AND gsr.round_number = v_round;

    IF NOT FOUND THEN
      v_waited := CASE WHEN v_round % 2 = 1 THEN v_initiator
                       WHEN v_initiator = v_user_a THEN v_user_b
                       ELSE v_user_a END;
    ELSIF v_round_done IS TRUE AND v_round_active IS NOT NULL THEN
      v_waited := CASE WHEN v_round_active = v_user_a THEN v_user_b
                       ELSE v_user_a END;
    END IF;

    IF v_waited IS NOT NULL THEN
      RETURN QUERY SELECT (v_waited <> v_user_id), (v_waited = v_user_id);
      RETURN;
    END IF;
  END IF;

  -- File E, 2. Word Hunt has no rounds. It says only whether the VIEWER's
  -- attempt is over; the partner's side is always false, because the game
  -- does not tell a player whether the partner has finished.
  IF v_type = 'word_hunt' AND v_status = 'active' THEN
    RETURN QUERY SELECT EXISTS (
      SELECT 1 FROM public.word_hunt_attempts wa
      WHERE wa.session_id = p_session_id
        AND wa.user_id = v_user_id
        AND wa.status <> 'in_progress'
    ), false;
    RETURN;
  END IF;

  -- File E, 3. This or That after a reveal that is not the last: whoever
  -- chooses the next card is waited on (user_a when the next round's number
  -- is even, else user_b, as choose_this_or_that_next_question decides).
  IF v_type = 'this_or_that' AND v_status = 'active'
     AND v_round < COALESCE(v_total, 0)
     AND EXISTS (
       SELECT 1 FROM public.game_session_rounds gsr
       WHERE gsr.session_id = p_session_id
         AND gsr.round_number = v_round
         AND gsr.both_answered IS TRUE
     ) THEN
    v_waited := CASE WHEN (v_round + 1) % 2 = 0 THEN v_user_a ELSE v_user_b END;
    RETURN QUERY SELECT (v_waited <> v_user_id), (v_waited = v_user_id);
    RETURN;
  END IF;

  -- Everything else answers the same round. "Has done their part" spans
  -- three storage shapes: an answer slot, a Mirror truth, and a 36
  -- Questions answer row.
  RETURN QUERY
  SELECT
    CASE WHEN v_is_user_a
      THEN gsr.answer_a_submitted_at IS NOT NULL
      ELSE gsr.answer_b_submitted_at IS NOT NULL
    END
    OR EXISTS (
      SELECT 1 FROM public.mirror_round_truth t
      WHERE t.round_id = gsr.id AND t.subject_id = v_user_id
    )
    OR EXISTS (
      SELECT 1 FROM public.thirty_six_question_answers ta
      WHERE ta.round_id = gsr.id AND ta.user_id = v_user_id
        AND ta.is_removed IS NOT TRUE
    -- File E, 4: a This or That pick (whether one exists, never which side),
    -- read only for a This or That game in play.
    ) OR (v_type = 'this_or_that' AND v_status = 'active' AND EXISTS (
      SELECT 1 FROM public.this_or_that_round_answers pa
      WHERE pa.round_id = gsr.id AND pa.user_id = v_user_id
      )
    ),
    CASE WHEN v_is_user_a
      THEN gsr.answer_b_submitted_at IS NOT NULL
      ELSE gsr.answer_a_submitted_at IS NOT NULL
    END
    OR EXISTS (
      SELECT 1 FROM public.mirror_round_truth t
      WHERE t.round_id = gsr.id AND t.subject_id = v_partner
    )
    OR EXISTS (
      SELECT 1 FROM public.thirty_six_question_answers ta
      WHERE ta.round_id = gsr.id AND ta.user_id = v_partner
        AND ta.is_removed IS NOT TRUE
    -- File E, 4: a This or That pick (whether one exists, never which side),
    -- read only for a This or That game in play.
    ) OR (v_type = 'this_or_that' AND v_status = 'active' AND EXISTS (
      SELECT 1 FROM public.this_or_that_round_answers pa
      WHERE pa.round_id = gsr.id AND pa.user_id = v_partner
      )
    )
  FROM public.game_session_rounds gsr
  WHERE gsr.session_id = p_session_id
    AND gsr.both_answered IS NOT TRUE
  ORDER BY gsr.round_number
  LIMIT 1;
END;
$$;

REVOKE ALL ON FUNCTION public.session_game_round_state__ungated(uuid)
  FROM PUBLIC, anon, authenticated;
-- No GRANT. The grant at 20260932210000:134-135 belonged to the name clients
-- call, which is the wrapper's now.
