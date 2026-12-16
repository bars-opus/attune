-- Chess, the server referee, part 3: resigning and agreeing a draw.
-- Plan: docs/superpowers/plans/2026-12-14-chess.md, Task 8. Builds on
-- 20270113100800 (schema, sessions, chess_error, chess_inactivity) and
-- 20270113100810 (the move writer, which keeps chess_draw_offer_ply and
-- clears an open offer when the partner moves or the move ends the game).
--
-- Every statement is re-runnable (CREATE OR REPLACE), so while this file is
-- under review it is edited in place and re-applied.
--
-- WHAT IT ADDS (all SECURITY DEFINER; authenticated may execute; PUBLIC and
-- anon may not). Each one, for the signed-in caller (auth.uid()):
--   UNAUTHORIZED when signed out; INVALID_INPUT for a null argument (or a
--   ply < 0); then takes the session's row FOR UPDATE first (20261213100020,
--   LOCK ORDER) and makes Task 7's checks 2, 3, 5, 6:
--     2 NOT_FOUND: no such chess session.
--     3 FORBIDDEN: the caller is not the couple's user_a or user_b.
--     5 SESSION_EXPIRED: the couple is not active or its chat is archived.
--     6 GAME_OVER when completed; SESSION_EXPIRED when not active.
--   and Task 7's check 7 (ruling, see below): SESSION_EXPIRED when the
--   newest move (else started_at, else created_at) is older than
--   chess_inactivity(); the game is abandoned first ('inactivity').
--
--   chess_resign(session) -> {ok: true}
--     chess_ply < 2 -> STATE_CHANGED (Decision 7: the app offers "End game"
--     there). Else completed, completed_at, winner the partner, chess_result
--     the partner's colour, reason 'resignation', no turn, the open offer
--     cleared.
--   chess_offer_draw(session, ply) -> {ok: true, existing}
--     ply <> chess_ply -> STALE_MOVE (Review Focus 9: an offer made on the
--     position the partner just moved from is not attached to the new one);
--     an open offer by the caller -> existing: true; by the partner ->
--     DRAW_OFFER_OPEN; chess_draw_offer_ply set and chess_ply <
--     chess_draw_offer_ply + 2 -> DRAW_OFFER_TOO_SOON (Decision 9). Else
--     chess_draw_offered_by = caller, chess_draw_offer_ply = chess_ply, and
--     game_queue_turn_push(session, partner, 'turn'): the neutral "Your
--     move" (there is something for them to answer).
--   chess_answer_draw(session, accept) -> {ok: true}
--     no open offer, or the caller made it -> NO_DRAW_OFFER. Accept ->
--     completed, completed_at, chess_result 'draw', reason 'agreement',
--     no winner, no turn, offer cleared. Decline -> chess_draw_offered_by =
--     NULL (chess_draw_offer_ply stays, so the next offer waits two plies).
--
-- PUSHES. A resign or an accepted draw is a member's write that completes
--   the game, so game_push_on_session_change (case b) cancels the caller's
--   own turn push and queues ONE neutral 'ended' push ("Game finished") for
--   the partner; game_queue_turn_push now includes chess (20270113100810).
--   These functions queue no 'ended' push of their own. An offer changes
--   none of the trigger's columns (status, current_turn_user_id,
--   current_round), so the trigger does not fire and the offer queues its
--   'turn' push itself, wrapped as the move writer's is (a push failure
--   never fails the offer, review M2). A decline queues nothing, and when
--   it is not the decliner's move it cancels their pending 'turn' push
--   (the offer's "Your move", review M3) with game_cancel_turn_push, wrapped
--   the same way. Pinned by
--   chess_draws_contracts.sql (exactly one 'ended' row per resign and per
--   agreed draw).
--
-- RULING (check 7). The brief names checks 2, 3, 5, 6; the lapse check is
--   added so that a game with no move for 14 days ends as Decision 8 says
--   (abandoned, 'inactivity', no winner) even before the sweep has run,
--   rather than being resigned or drawn into a result.
--
-- NOT TOUCHED. chess_apply_move (clears the offer on a partner's move and
--   at the end; keeps chess_draw_offer_ply), game_push_on_session_change,
--   game_queue_turn_push, chess_end_session (Decision 7's "End game" before
--   two plies).
--
-- TIME BOUND (review M7). Each function SETs lock_timeout = '3s': a write
--   behind a stuck holder of the session row fails (55P03) instead of
--   waiting. statement_timeout is not set: a function's SET of it does not
--   bound the statement that called it (checked on attune_spec3a).
--
-- LOCK ORDER. The session's game_sessions row FOR UPDATE first; the
--   relationship and moves are plain reads; then the one session UPDATE
--   (its trigger takes the push queue; the push functions take the session
--   row, already held). A refused call writes nothing, except a lapsed
--   game's abandonment.
--
-- Pinned by supabase/tests/chess_draws_contracts.sql and Case C of
-- supabase/tests/chess_move_concurrent_test.sh.

-- ---------------------------------------------------------------------
-- 1. Resign.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.chess_resign(p_session_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
SET lock_timeout = '3s'
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
  v_partner uuid;
BEGIN
  IF v_user IS NULL THEN
    RETURN public.chess_error('UNAUTHORIZED');
  END IF;
  IF p_session_id IS NULL THEN
    RETURN public.chess_error('INVALID_INPUT');
  END IF;

  -- 2 (the session's row first: 20261213100020, LOCK ORDER)
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'chess'
   FOR UPDATE;
  IF NOT FOUND THEN
    RETURN public.chess_error('NOT_FOUND');
  END IF;

  -- 3
  SELECT * INTO v_rel FROM public.relationships
   WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a IS DISTINCT FROM v_user
                   AND v_rel.user_b IS DISTINCT FROM v_user) THEN
    RETURN public.chess_error('FORBIDDEN');
  END IF;

  -- 5
  IF v_rel.status IS DISTINCT FROM 'active' OR v_rel.chat_archived_at IS NOT NULL THEN
    RETURN public.chess_error('SESSION_EXPIRED');
  END IF;

  -- 6
  IF v_session.status = 'completed' THEN
    RETURN public.chess_error('GAME_OVER');
  END IF;
  IF v_session.status IS DISTINCT FROM 'active' THEN
    RETURN public.chess_error('SESSION_EXPIRED');
  END IF;

  -- 7 (ruling: lapsed -> abandoned, as the move writer does)
  IF COALESCE(
       (SELECT max(m.created_at) FROM public.chess_moves m
         WHERE m.session_id = p_session_id),
       v_session.started_at, v_session.created_at
     ) < now() - public.chess_inactivity() THEN
    UPDATE public.game_sessions
       SET status = 'abandoned', abandoned_at = now(),
           abandon_reason = 'inactivity', current_turn_user_id = NULL
     WHERE id = p_session_id;
    RETURN public.chess_error('SESSION_EXPIRED');
  END IF;

  -- Decision 7: before two half-moves the way out is "End game".
  IF v_session.chess_ply < 2 THEN
    RETURN public.chess_error('STATE_CHANGED');
  END IF;

  v_partner := CASE WHEN v_rel.user_a = v_user THEN v_rel.user_b ELSE v_rel.user_a END;

  -- The partner's colour: the caller is White exactly when
  -- chess_white_user_id is the caller.
  UPDATE public.game_sessions
     SET status = 'completed',
         completed_at = now(),
         winner_user_id = v_partner,
         chess_result = CASE WHEN v_session.chess_white_user_id = v_user
                             THEN 'black' ELSE 'white' END,
         chess_result_reason = 'resignation',
         current_turn_user_id = NULL,
         chess_draw_offered_by = NULL
   WHERE id = p_session_id;

  RETURN jsonb_build_object('ok', true);
END;
$$;

-- ---------------------------------------------------------------------
-- 2. Offer a draw.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.chess_offer_draw(p_session_id uuid, p_ply integer)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
SET lock_timeout = '3s'
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
  v_partner uuid;
BEGIN
  IF v_user IS NULL THEN
    RETURN public.chess_error('UNAUTHORIZED');
  END IF;
  IF p_session_id IS NULL OR p_ply IS NULL OR p_ply < 0 THEN
    RETURN public.chess_error('INVALID_INPUT');
  END IF;

  -- 2
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'chess'
   FOR UPDATE;
  IF NOT FOUND THEN
    RETURN public.chess_error('NOT_FOUND');
  END IF;

  -- 3
  SELECT * INTO v_rel FROM public.relationships
   WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a IS DISTINCT FROM v_user
                   AND v_rel.user_b IS DISTINCT FROM v_user) THEN
    RETURN public.chess_error('FORBIDDEN');
  END IF;

  -- 5
  IF v_rel.status IS DISTINCT FROM 'active' OR v_rel.chat_archived_at IS NOT NULL THEN
    RETURN public.chess_error('SESSION_EXPIRED');
  END IF;

  -- 6
  IF v_session.status = 'completed' THEN
    RETURN public.chess_error('GAME_OVER');
  END IF;
  IF v_session.status IS DISTINCT FROM 'active' THEN
    RETURN public.chess_error('SESSION_EXPIRED');
  END IF;

  -- 7 (ruling)
  IF COALESCE(
       (SELECT max(m.created_at) FROM public.chess_moves m
         WHERE m.session_id = p_session_id),
       v_session.started_at, v_session.created_at
     ) < now() - public.chess_inactivity() THEN
    UPDATE public.game_sessions
       SET status = 'abandoned', abandoned_at = now(),
           abandon_reason = 'inactivity', current_turn_user_id = NULL
     WHERE id = p_session_id;
    RETURN public.chess_error('SESSION_EXPIRED');
  END IF;

  -- Review Focus 9: the offer belongs to the position the caller saw.
  IF p_ply <> v_session.chess_ply THEN
    RETURN public.chess_error('STALE_MOVE');
  END IF;

  IF v_session.chess_draw_offered_by = v_user THEN
    RETURN jsonb_build_object('ok', true, 'existing', true);
  END IF;
  IF v_session.chess_draw_offered_by IS NOT NULL THEN
    RETURN public.chess_error('DRAW_OFFER_OPEN');
  END IF;

  -- Decision 9: two half-moves after an offer before the next.
  IF v_session.chess_draw_offer_ply IS NOT NULL
     AND v_session.chess_ply < v_session.chess_draw_offer_ply + 2 THEN
    RETURN public.chess_error('DRAW_OFFER_TOO_SOON');
  END IF;

  v_partner := CASE WHEN v_rel.user_a = v_user THEN v_rel.user_b ELSE v_rel.user_a END;

  UPDATE public.game_sessions
     SET chess_draw_offered_by = v_user,
         chess_draw_offer_ply = v_session.chess_ply
   WHERE id = p_session_id;

  -- The trigger does not fire for these columns: tell the partner here.
  -- A push that cannot be queued never fails the offer (review M2; the move
  -- writer's wrapping, 20270113100810).
  BEGIN
    PERFORM public.game_queue_turn_push(p_session_id, v_partner, 'turn');
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'chess_offer_draw: push not queued (%)', SQLSTATE;
  END;

  RETURN jsonb_build_object('ok', true, 'existing', false);
END;
$$;

-- ---------------------------------------------------------------------
-- 3. Answer a draw offer.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.chess_answer_draw(p_session_id uuid, p_accept boolean)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
SET lock_timeout = '3s'
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
BEGIN
  IF v_user IS NULL THEN
    RETURN public.chess_error('UNAUTHORIZED');
  END IF;
  IF p_session_id IS NULL OR p_accept IS NULL THEN
    RETURN public.chess_error('INVALID_INPUT');
  END IF;

  -- 2
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'chess'
   FOR UPDATE;
  IF NOT FOUND THEN
    RETURN public.chess_error('NOT_FOUND');
  END IF;

  -- 3
  SELECT * INTO v_rel FROM public.relationships
   WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a IS DISTINCT FROM v_user
                   AND v_rel.user_b IS DISTINCT FROM v_user) THEN
    RETURN public.chess_error('FORBIDDEN');
  END IF;

  -- 5
  IF v_rel.status IS DISTINCT FROM 'active' OR v_rel.chat_archived_at IS NOT NULL THEN
    RETURN public.chess_error('SESSION_EXPIRED');
  END IF;

  -- 6
  IF v_session.status = 'completed' THEN
    RETURN public.chess_error('GAME_OVER');
  END IF;
  IF v_session.status IS DISTINCT FROM 'active' THEN
    RETURN public.chess_error('SESSION_EXPIRED');
  END IF;

  -- 7 (ruling)
  IF COALESCE(
       (SELECT max(m.created_at) FROM public.chess_moves m
         WHERE m.session_id = p_session_id),
       v_session.started_at, v_session.created_at
     ) < now() - public.chess_inactivity() THEN
    UPDATE public.game_sessions
       SET status = 'abandoned', abandoned_at = now(),
           abandon_reason = 'inactivity', current_turn_user_id = NULL
     WHERE id = p_session_id;
    RETURN public.chess_error('SESSION_EXPIRED');
  END IF;

  IF v_session.chess_draw_offered_by IS NULL
     OR v_session.chess_draw_offered_by = v_user THEN
    RETURN public.chess_error('NO_DRAW_OFFER');
  END IF;

  IF p_accept THEN
    UPDATE public.game_sessions
       SET status = 'completed',
           completed_at = now(),
           winner_user_id = NULL,
           chess_result = 'draw',
           chess_result_reason = 'agreement',
           current_turn_user_id = NULL,
           chess_draw_offered_by = NULL
     WHERE id = p_session_id;
  ELSE
    UPDATE public.game_sessions
       SET chess_draw_offered_by = NULL
     WHERE id = p_session_id;
    -- Review M3: the offer queued a 'turn' push to the decliner. When it is
    -- not their move, that "Your move" would be wrong: cancel it. (On their
    -- own move it stands. An accept is covered by the session trigger.)
    IF v_session.current_turn_user_id IS DISTINCT FROM v_user THEN
      BEGIN
        PERFORM public.game_cancel_turn_push(p_session_id, v_user);
      EXCEPTION WHEN OTHERS THEN
        RAISE WARNING 'chess_answer_draw: push not cancelled (%)', SQLSTATE;
      END;
    END IF;
  END IF;

  RETURN jsonb_build_object('ok', true);
END;
$$;

-- ---------------------------------------------------------------------
-- 4. Grants.
-- ---------------------------------------------------------------------
REVOKE ALL ON FUNCTION public.chess_resign(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.chess_offer_draw(uuid, integer) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.chess_answer_draw(uuid, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.chess_resign(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.chess_offer_draw(uuid, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.chess_answer_draw(uuid, boolean) TO authenticated;
