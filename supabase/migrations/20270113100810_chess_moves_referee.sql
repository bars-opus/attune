-- Chess, the server referee, part 2: the move writer only the server may
-- call. Plan: docs/superpowers/plans/2026-12-14-chess.md, Task 7. Builds on
-- 20270113100800 (schema, sessions, chess_error, chess_start_key,
-- chess_inactivity). Resign and draws follow in 20270113100820.
--
-- Every statement is re-runnable (CREATE OR REPLACE, DROP ... IF EXISTS
-- then CREATE), so while this file is under review it is edited in place
-- and re-applied.
--
-- WHAT IT ADDS.
--   chess_move_rule_halfmoves() -- 150 (Decision 3: FIDE's automatic 75
--     moves each). Owner may change it here.
--   chess_move_reply(session, ply, existing) -- internal: the move reply
--     {ok, existing, ply, uci, san, fen, current_turn_user_id, status,
--     result, result_reason, winner_user_id} for a stored move and the
--     session as it is now. Callable by nobody but its owner.
--   chess_move_context(session, actor, expected_ply, uci) -- may the actor
--     move from that ply? Reads only, no FOR UPDATE: {ok, existing: false,
--     fen}, the stored move's reply (existing: true), or an error. It never
--     writes, so a lapsed game is answered SESSION_EXPIRED and left for the
--     writer or the sweep to abandon.
--   chess_apply_move(session, actor, expected_ply, uci, san, fen_after,
--     position_key, outcome) -- the writer. Takes the session's row FOR
--     UPDATE first (20261213100020, LOCK ORDER), repeats the context's nine
--     checks under it (the context's answer is old by then), refuses
--     nonsense arguments, inserts the chess_moves row, decides the end, and
--     updates the session in ONE statement. Then it pushes (below).
--   chess_lapse_session(session) -- review Phase 3 I1: abandons that one
--     game ('inactivity') when it is active and lapsed, else does nothing;
--     answers whether it did. The edge function calls it when the context
--     answers SESSION_EXPIRED, so a lapsed game ends on the first move sent
--     to it rather than at the next hourly sweep. lock_timeout 3 s.
--   All three: SECURITY DEFINER; PUBLIC, anon and authenticated may not
--     execute; service_role may. The chess-move edge function is the only
--     caller.
--
-- THE CHECKS, IN ORDER, IN BOTH FUNCTIONS.
--   1 INVALID_INPUT: no actor or session, expected ply < 0, uci not UCI.
--   2 NOT_FOUND: no such chess session (the writer: FOR UPDATE).
--   3 FORBIDDEN: the actor is not the couple's user_a or user_b.
--   4 the same move already stored at expected_ply + 1 by the actor ->
--     existing: true (before the end checks, so a stored move stays
--     answerable after the game ended, as a stored roll does).
--   5 SESSION_EXPIRED: the couple is not active or its chat is archived.
--   6 GAME_OVER when completed; SESSION_EXPIRED when not active.
--   7 SESSION_EXPIRED when the newest move (else started_at, else
--     created_at) is older than chess_inactivity(); the writer abandons the
--     game first ('inactivity'), as expire_chess_for_relationship would.
--   8 STALE_MOVE: chess_ply <> expected ply.
--   9 NOT_YOUR_TURN: current_turn_user_id is not the actor.
-- Then the writer alone refuses (INVALID_INPUT): a fen_after that is not a
-- six-field FEN, or whose side to move is not the other of chess_fen's; an
-- outcome other than NULL, checkmate, stalemate, insufficient_material; a
-- SAN outside 2-10 characters; a position_key that is not fen_after's first
-- three fields plus '-' or fen_after's en passant field (Decision 5).
--
-- THE END, FIRST MATCH (Decision 3: mate on the same move wins over a draw).
--   outcome checkmate -> the actor wins, result the actor's colour (the side
--   to move in chess_fen before the move); stalemate / insufficient_material
--   -> draw; fen_after's halfmove field >= chess_move_rule_halfmoves() ->
--   draw, seventy_five_moves; this session's moves with this position_key
--   (this one included), plus one when it is chess_start_key(), >= 3 ->
--   draw, repetition.
--
-- THE SESSION UPDATE (one statement): chess_fen, chess_ply,
--   total_rounds_completed = chess_ply, current_round = chess_ply / 2 + 1;
--   chess_draw_offered_by cleared when it is the partner's (a move by the
--   partner declines the offer, Decision 9) or when the game ended;
--   chess_draw_offer_ply is kept (Task 8's "two half-moves before the next
--   offer" counts from it); ended: status 'completed', completed_at,
--   winner_user_id, chess_result, chess_result_reason, no turn; else the
--   turn passes to the partner.
--
-- PUSHES. Under the service role auth.uid() is NULL, so
--   game_push_on_session_change tells nobody; the writer does it:
--   game_cancel_turn_push(session, actor), then game_queue_turn_push(
--   session, partner, 'ended' | 'turn'), inside BEGIN ... EXCEPTION WHEN
--   OTHERS THEN RAISE WARNING (SQLSTATE only, no content): a push that
--   cannot be queued never loses a move. Both take the session's row, which
--   the writer already holds, so they never wait.
--
-- CARD. Trigger move_game_card_for_chess, AFTER INSERT ON chess_moves:
--   move_game_card(NEW.session_id, NEW.user_id) -- the card goes to whoever
--   moved. The shape of move_game_card_for_word_hunt (20270113100700).
--
-- RESTATED FROM LIVE (pg_get_functiondef on attune_spec3a), 'chess' added
-- and nothing else changed.
--   game_queue_turn_push(uuid, uuid, text) -- last file 20261214100500:14-116
--     (live text identical). Diff (live vs this file):
--       35c35
--       <      ('this_or_that', 'truth_or_dare', '36_questions', 'word_hunt', 'snakes_and_ladders') THEN
--       ---
--       >      ('this_or_that', 'truth_or_dare', '36_questions', 'word_hunt', 'snakes_and_ladders', 'chess') THEN
--     Its revoke (20261214100510:4) is repeated. Its copy is the neutral
--     one: "Your move" / "A game is waiting for you.", "Game finished".
--     With it, the generic session trigger (game_push_on_session_change)
--     now also acts for chess writes made by a signed-in member: the
--     partner's accept tells an inviter who is White ('joined'), and a
--     member's write that completes the game (Task 8's resign and agreed
--     draw) tells the partner ('ended').
--
-- NOT TOUCHED, AND WHY.
--   chess_moves' privileges -- service_role keeps SELECT and INSERT only:
--     the writer is SECURITY DEFINER and runs as the owner; nothing updates
--     or deletes a move.
--   game_push_on_session_change, game_cancel_turn_push, move_game_card --
--     called as they are.
--
-- LOCK ORDER. chess_apply_move: the session's game_sessions row FOR UPDATE
--   first; the relationship and moves are plain reads; then the chess_moves
--   insert (its trigger takes the chat card's messages row), the one session
--   UPDATE, then the push queue (the push functions take the session row,
--   already held). A refused move writes nothing, except a lapsed game's
--   abandonment (check 7). chess_move_context: reads only.
--
-- TIME BOUND (review M7). chess_apply_move SETs lock_timeout = '3s' (the
--   session row held by a stuck transaction fails the call, 55P03, which
--   the edge function answers INTERNAL_ERROR and the app retries
--   idempotently); the edge function aborts each RPC after 5 s. The
--   context only reads (no lock wait). statement_timeout is not set: a
--   function's SET of it does not bound the calling statement. No rate
--   limit: a call cannot change anything out of turn, so the cost is two
--   RPCs, and no game helper exists to reuse (RATE_LIMITED stays unused).
--
-- Pinned by supabase/tests/chess_moves_contracts.sql and
-- supabase/tests/chess_move_concurrent_test.sh.

-- ---------------------------------------------------------------------
-- 1. The move rule and the move reply.
-- ---------------------------------------------------------------------
-- Decision 3: a game with this many half-moves since the last capture or
-- pawn move is drawn on the spot. Owner may change it here (100 for 50).
CREATE OR REPLACE FUNCTION public.chess_move_rule_halfmoves()
RETURNS integer
LANGUAGE sql
IMMUTABLE
AS $$ SELECT 150 $$;

CREATE OR REPLACE FUNCTION public.chess_move_reply(
  p_session_id uuid,
  p_ply integer,
  p_existing boolean
)
RETURNS jsonb
LANGUAGE sql
STABLE
SET search_path = public
AS $$
  SELECT jsonb_build_object(
    'ok', true,
    'existing', p_existing,
    'ply', m.ply,
    'uci', m.uci,
    'san', m.san,
    'fen', m.fen_after,
    'current_turn_user_id', s.current_turn_user_id,
    'status', s.status,
    'result', s.chess_result,
    'result_reason', s.chess_result_reason,
    'winner_user_id', s.winner_user_id
  )
    FROM public.chess_moves m
    JOIN public.game_sessions s ON s.id = m.session_id
   WHERE m.session_id = p_session_id
     AND m.ply = p_ply;
$$;

-- ---------------------------------------------------------------------
-- 2. May the actor move? (Reads only.)
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.chess_move_context(
  p_session_id uuid,
  p_actor uuid,
  p_expected_ply integer,
  p_uci text
)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
BEGIN
  -- 1
  IF p_session_id IS NULL OR p_actor IS NULL
     OR p_expected_ply IS NULL OR p_expected_ply < 0
     OR p_uci IS NULL OR p_uci !~ '^[a-h][1-8][a-h][1-8][qrbn]?$' THEN
    RETURN public.chess_error('INVALID_INPUT');
  END IF;

  -- 2
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'chess';
  IF NOT FOUND THEN
    RETURN public.chess_error('NOT_FOUND');
  END IF;

  -- 3
  SELECT * INTO v_rel FROM public.relationships
   WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a IS DISTINCT FROM p_actor
                   AND v_rel.user_b IS DISTINCT FROM p_actor) THEN
    RETURN public.chess_error('FORBIDDEN');
  END IF;

  -- 4
  IF v_session.chess_ply = p_expected_ply + 1 AND EXISTS (
    SELECT 1 FROM public.chess_moves m
     WHERE m.session_id = p_session_id AND m.ply = p_expected_ply + 1
       AND m.user_id = p_actor AND m.uci = p_uci
  ) THEN
    RETURN public.chess_move_reply(p_session_id, p_expected_ply + 1, true);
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

  -- 7 (lapsed; the writer or the sweep abandons it)
  IF COALESCE(
       (SELECT max(m.created_at) FROM public.chess_moves m
         WHERE m.session_id = p_session_id),
       v_session.started_at, v_session.created_at
     ) < now() - public.chess_inactivity() THEN
    RETURN public.chess_error('SESSION_EXPIRED');
  END IF;

  -- 8
  IF v_session.chess_ply <> p_expected_ply THEN
    RETURN public.chess_error('STALE_MOVE');
  END IF;

  -- 9
  IF v_session.current_turn_user_id IS DISTINCT FROM p_actor THEN
    RETURN public.chess_error('NOT_YOUR_TURN');
  END IF;

  RETURN jsonb_build_object('ok', true, 'existing', false, 'fen', v_session.chess_fen);
END;
$$;

-- ---------------------------------------------------------------------
-- 2b. End one lapsed game (review Phase 3 I1). The context only reads, so
-- when it answers SESSION_EXPIRED the edge function calls this writer: an
-- active game whose newest move (else started_at, else created_at) is older
-- than chess_inactivity() is abandoned ('inactivity'), exactly as
-- expire_chess_for_relationship and the writer's check 7 do, so the app's
-- re-read shows the game ended instead of an hour of refused moves. Anything
-- else is left alone. Answers whether it ended the game. No push, as the
-- sweep sends none.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.chess_lapse_session(p_session_id uuid)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
SET lock_timeout = '3s'
AS $$
DECLARE
  v_session public.game_sessions%ROWTYPE;
BEGIN
  IF p_session_id IS NULL THEN
    RETURN false;
  END IF;
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'chess'
   FOR UPDATE;
  IF NOT FOUND OR v_session.status IS DISTINCT FROM 'active' THEN
    RETURN false;
  END IF;
  IF COALESCE(
       (SELECT max(m.created_at) FROM public.chess_moves m
         WHERE m.session_id = p_session_id),
       v_session.started_at, v_session.created_at
     ) >= now() - public.chess_inactivity() THEN
    RETURN false;
  END IF;
  UPDATE public.game_sessions
     SET status = 'abandoned', abandoned_at = now(),
         abandon_reason = 'inactivity', current_turn_user_id = NULL
   WHERE id = p_session_id;
  RETURN true;
END;
$$;

-- ---------------------------------------------------------------------
-- 3. The writer.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.chess_apply_move(
  p_session_id uuid,
  p_actor uuid,
  p_expected_ply integer,
  p_uci text,
  p_san text,
  p_fen_after text,
  p_position_key text,
  p_outcome text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
SET lock_timeout = '3s'
AS $$
DECLARE
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
  v_side text;
  v_head text;
  v_ply integer;
  v_partner uuid;
  v_seen integer;
  v_result text;
  v_reason text;
  v_winner uuid;
BEGIN
  -- 1
  IF p_session_id IS NULL OR p_actor IS NULL
     OR p_expected_ply IS NULL OR p_expected_ply < 0
     OR p_uci IS NULL OR p_uci !~ '^[a-h][1-8][a-h][1-8][qrbn]?$' THEN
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
  IF NOT FOUND OR (v_rel.user_a IS DISTINCT FROM p_actor
                   AND v_rel.user_b IS DISTINCT FROM p_actor) THEN
    RETURN public.chess_error('FORBIDDEN');
  END IF;

  -- 4 (a resend of a stored move, answerable even after the game ended)
  IF v_session.chess_ply = p_expected_ply + 1 AND EXISTS (
    SELECT 1 FROM public.chess_moves m
     WHERE m.session_id = p_session_id AND m.ply = p_expected_ply + 1
       AND m.user_id = p_actor AND m.uci = p_uci
  ) THEN
    RETURN public.chess_move_reply(p_session_id, p_expected_ply + 1, true);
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

  -- 7 (lapsed: abandon it here, as expire_chess_for_relationship would)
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

  -- 8
  IF v_session.chess_ply <> p_expected_ply THEN
    RETURN public.chess_error('STALE_MOVE');
  END IF;

  -- 9
  IF v_session.current_turn_user_id IS DISTINCT FROM p_actor THEN
    RETURN public.chess_error('NOT_YOUR_TURN');
  END IF;

  -- Only the service role sends these, after chess.js judged the move; the
  -- writer still refuses what cannot be a position or an outcome.
  v_side := split_part(v_session.chess_fen, ' ', 2);
  v_head := substring(p_fen_after FROM '^(\S+ \S+ \S+) ');
  IF p_fen_after IS NULL OR char_length(p_fen_after) > 100
     OR p_fen_after !~ '^[1-8pnbrqkPNBRQK]+(/[1-8pnbrqkPNBRQK]+){7} [wb] (-|[KQkq]{1,4}) (-|[a-h][36]) [0-9]{1,3} [0-9]{1,4}$'
     OR v_side NOT IN ('w', 'b')
     OR split_part(p_fen_after, ' ', 2) = v_side  -- both are 'w' or 'b' here
     OR p_position_key IS NULL
     OR (p_position_key <> v_head || ' -'
         AND p_position_key <> v_head || ' ' || split_part(p_fen_after, ' ', 4))
     OR p_san IS NULL OR char_length(p_san) NOT BETWEEN 2 AND 10
     OR (p_outcome IS NOT NULL
         AND p_outcome NOT IN ('checkmate', 'stalemate', 'insufficient_material')) THEN
    RETURN public.chess_error('INVALID_INPUT');
  END IF;

  v_ply := p_expected_ply + 1;
  v_partner := CASE WHEN v_rel.user_a = p_actor THEN v_rel.user_b ELSE v_rel.user_a END;

  INSERT INTO public.chess_moves (
    session_id, ply, user_id, uci, san, fen_after, position_key
  ) VALUES (
    p_session_id, v_ply, p_actor, p_uci, p_san, p_fen_after, p_position_key
  );

  -- The end, first match (Decision 3: mate on the same move wins).
  IF p_outcome = 'checkmate' THEN
    v_result := CASE v_side WHEN 'w' THEN 'white' ELSE 'black' END;
    v_reason := 'checkmate';
    v_winner := p_actor;
  ELSIF p_outcome = 'stalemate' THEN
    v_result := 'draw';
    v_reason := 'stalemate';
  ELSIF p_outcome = 'insufficient_material' THEN
    v_result := 'draw';
    v_reason := 'insufficient_material';
  ELSIF split_part(p_fen_after, ' ', 5)::integer >= public.chess_move_rule_halfmoves() THEN
    v_result := 'draw';
    v_reason := 'seventy_five_moves';
  ELSE
    SELECT count(*) INTO v_seen
      FROM public.chess_moves m
     WHERE m.session_id = p_session_id
       AND m.position_key = p_position_key;
    IF p_position_key = public.chess_start_key() THEN
      v_seen := v_seen + 1;
    END IF;
    IF v_seen >= 3 THEN
      v_result := 'draw';
      v_reason := 'repetition';
    END IF;
  END IF;

  UPDATE public.game_sessions
     SET chess_fen = p_fen_after,
         chess_ply = v_ply,
         total_rounds_completed = v_ply,
         current_round = v_ply / 2 + 1,
         chess_draw_offered_by = CASE
           WHEN v_reason IS NOT NULL OR chess_draw_offered_by <> p_actor THEN NULL
           ELSE chess_draw_offered_by END,
         status = CASE WHEN v_reason IS NULL THEN status ELSE 'completed' END,
         completed_at = CASE WHEN v_reason IS NULL THEN completed_at ELSE now() END,
         winner_user_id = CASE WHEN v_reason IS NULL THEN winner_user_id ELSE v_winner END,
         chess_result = v_result,
         chess_result_reason = v_reason,
         current_turn_user_id = CASE WHEN v_reason IS NULL THEN v_partner ELSE NULL END
   WHERE id = p_session_id;

  -- The session trigger sees no signed-in caller and tells nobody, so the
  -- writer does. A push that cannot be queued never loses a move.
  BEGIN
    PERFORM public.game_cancel_turn_push(p_session_id, p_actor);
    PERFORM public.game_queue_turn_push(p_session_id, v_partner,
      CASE WHEN v_reason IS NULL THEN 'turn' ELSE 'ended' END);
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'chess_apply_move: push not queued (%)', SQLSTATE;
  END;

  RETURN public.chess_move_reply(p_session_id, v_ply, false);
END;
$$;

-- ---------------------------------------------------------------------
-- 4. The chat card follows whoever moved.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.move_game_card_for_chess()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM public.move_game_card(NEW.session_id, NEW.user_id);
  RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS move_game_card_for_chess ON public.chess_moves;
CREATE TRIGGER move_game_card_for_chess
AFTER INSERT ON public.chess_moves
FOR EACH ROW
EXECUTE FUNCTION public.move_game_card_for_chess();

-- ---------------------------------------------------------------------
-- 5. Grants.
-- ---------------------------------------------------------------------
REVOKE ALL ON FUNCTION public.chess_move_rule_halfmoves() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.chess_move_reply(uuid, integer, boolean)
  FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.chess_move_context(uuid, uuid, integer, text)
  FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.chess_apply_move(uuid, uuid, integer, text, text, text, text, text)
  FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.move_game_card_for_chess() FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.chess_lapse_session(uuid) FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.chess_move_rule_halfmoves() TO service_role;
GRANT EXECUTE ON FUNCTION public.chess_lapse_session(uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.chess_move_context(uuid, uuid, integer, text) TO service_role;
GRANT EXECUTE ON FUNCTION public.chess_apply_move(uuid, uuid, integer, text, text, text, text, text)
  TO service_role;

-- ---------------------------------------------------------------------
-- 6. Restated from live with 'chess' added (diff in the header).
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.game_queue_turn_push(p_session_id uuid, p_recipient uuid, p_kind text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
 SET lock_timeout TO '250ms'
AS $function$
DECLARE
  v_actor uuid := auth.uid();
  v_game_type text;
  v_status text;
  v_relationship_id uuid;
  v_user_a uuid;
  v_user_b uuid;
  v_rel_status text;
  v_archived_at timestamptz;
  v_title text;
  v_body text;
BEGIN
  -- 1
  IF p_kind IS NULL OR p_kind NOT IN ('turn', 'joined', 'ended', 'reminder') THEN
    RAISE EXCEPTION 'game_push: unknown kind %', p_kind;
  END IF;

  -- 2 (this read takes the session's row lock, before the queue is touched)
  SELECT s.game_type, s.status, s.relationship_id
    INTO v_game_type, v_status, v_relationship_id
    FROM public.game_sessions s
   WHERE s.id = p_session_id
     FOR NO KEY UPDATE;
  IF NOT FOUND THEN
    RETURN;
  END IF;
  IF v_game_type IS NULL OR v_game_type NOT IN
     ('this_or_that', 'truth_or_dare', '36_questions', 'word_hunt', 'snakes_and_ladders', 'chess') THEN
    RETURN;
  END IF;
  SELECT r.user_a, r.user_b, r.status, r.chat_archived_at
    INTO v_user_a, v_user_b, v_rel_status, v_archived_at
    FROM public.relationships r
   WHERE r.id = v_relationship_id;
  IF NOT FOUND OR v_rel_status IS DISTINCT FROM 'active' OR v_archived_at IS NOT NULL THEN
    RETURN;
  END IF;
  IF p_recipient IS NULL
     OR (p_recipient IS DISTINCT FROM v_user_a AND p_recipient IS DISTINCT FROM v_user_b) THEN
    RETURN;
  END IF;
  IF (p_kind = 'ended' AND v_status IS DISTINCT FROM 'completed')
     OR (p_kind <> 'ended' AND v_status IS DISTINCT FROM 'active') THEN
    RETURN;
  END IF;

  -- 3
  IF p_recipient = v_actor THEN
    RETURN;
  END IF;

  -- 4
  PERFORM public.game_cancel_turn_push(p_session_id, p_recipient);

  -- 5
  IF public.user_is_quiet(p_recipient) THEN
    RETURN;
  END IF;
  IF EXISTS (
    SELECT 1 FROM public.notification_settings ns
     WHERE ns.user_id = p_recipient AND ns.push_enabled = false
  ) THEN
    RETURN;
  END IF;

  -- 6
  IF p_kind IN ('turn', 'reminder') THEN
    v_title := 'Your move';
    v_body := 'A game is waiting for you.';
  ELSIF p_kind = 'joined' THEN
    v_title := 'Game started';
    v_body := 'Your partner has joined. Open Attune to play.';
  ELSE
    v_title := 'Game finished';
    v_body := 'Your game has finished. Open Attune to see it.';
  END IF;

  INSERT INTO public.scheduled_notifications (
    user_id, notification_type, scheduled_for, status, metadata
  ) VALUES (
    p_recipient,
    'immediate',
    CASE WHEN p_kind = 'reminder' THEN now() ELSE now() + interval '60 seconds' END,
    'pending',
    jsonb_build_object(
      'type', 'game_turn',
      'kind', p_kind,
      'title', v_title,
      'body', v_body,
      'relationship_id', v_relationship_id,
      'session_id', p_session_id,
      'game_type', v_game_type
    )
  );
END;
$function$;

REVOKE ALL ON FUNCTION public.game_queue_turn_push(uuid, uuid, text) FROM PUBLIC, anon, authenticated;
