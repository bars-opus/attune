-- Pool (8-ball), the server referee, part 2: the shot writer only the server
-- may call, and resigning. Plan: docs/superpowers/plans/2026-12-16-eight-
-- ball.md, Tasks 16 and 17; spec §5, §6, §7. Builds on 20270113100900
-- (schema, sessions, pool_error, pool_inactivity, pool_shot_limit,
-- game_queue_turn_push with 'pool').
--
-- Every statement is re-runnable (CREATE OR REPLACE, DROP ... IF EXISTS
-- then CREATE), so while this file is under review it is edited in place and
-- re-applied.
--
-- WHAT IT ADDS.
--   pool_verdict_ok(jsonb), pool_balls_ok(jsonb) -- internal shape checks
--     (no grant to anyone).
--   pool_shot_reply(session, shot_no, existing) -- internal: {ok, existing,
--     shot_no, verdict, phase, ball_in_hand, balls, solids_user_id,
--     current_turn_user_id, status, result_reason, winner_user_id}: the
--     stored shot's verdict and the session's head as it is now.
--   pool_shot_context(session, actor, expected_shot_no, rec_sha256) -- may
--     the actor shoot from that number? STABLE, reads only, no FOR UPDATE:
--     {ok, existing: false, phase, balls, ball_in_hand, shooter_group,
--     shot_no, shot_limit}, the stored shot's reply (existing: true), or an
--     error. A lapsed game is answered SESSION_EXPIRED and left for
--     pool_lapse_session, the writer or the sweep.
--   pool_apply_shot(session, actor, expected_shot_no, input, rec,
--     rec_sha256, verdict, phase, ball_in_hand, balls_after) -- the writer.
--   pool_lapse_session(session) -- abandons that one game ('inactivity')
--     when it is active and lapsed, else does nothing; answers {ok, lapsed}.
--   The three: SECURITY DEFINER; PUBLIC, anon, authenticated may not
--     execute; service_role may. The pool-shot edge function is the only
--     caller.
--   pool_resign(session) -- authenticated (Task 17, section 6; below).
--   Trigger move_game_card_for_pool, AFTER INSERT ON pool_shots:
--     move_game_card(NEW.session_id, NEW.user_id) (as move_game_card_for_chess).
--
-- THE CHECKS, IN ORDER, IN THE CONTEXT AND THE WRITER (chess_move_context /
-- chess_apply_move's order, 20270113100810).
--   1 INVALID_INPUT: no actor or session, expected shot < 0, rec_sha256 not
--     64 hex characters.
--   2 NOT_FOUND: no such pool session (the writer: FOR UPDATE).
--   3 FORBIDDEN: the actor is not the couple's user_a or user_b.
--   4 a shot with the same rec_sha256 already stored at expected + 1 by the
--     actor -> existing: true (before the end checks, so a stored shot stays
--     answerable after the game ended). Ruling: unlike Chess, the head need
--     not still be at expected + 1 (Spec §7: "the same bytes resent for the
--     same shot_no by the same player answer existing: true"); the reply
--     carries the head as it is now.
--   5 SESSION_EXPIRED: the couple is not active or its chat is archived.
--   6 GAME_OVER when completed; SESSION_EXPIRED when not active.
--   7 SESSION_EXPIRED when the newest shot (else started_at, else
--     created_at) is older than pool_inactivity(); the writer abandons the
--     game first ('inactivity').
--   8 STALE_SHOT: pool_shot_no <> expected (so different bytes at a taken
--     number, or the partner's copy, answer STALE_SHOT).
--   9 NOT_YOUR_TURN: current_turn_user_id is not the actor.
-- Then the writer alone refuses (INVALID_INPUT): a verdict that is not an
-- object with exactly Spec §5's eight keys and their enums (fouls: an array
-- of at most 10 strings, unknown codes kept as text; first_contact null or
-- 1-15; pocketed: at most 16 [ball 0-15, pocket 0-5]; assigned null, solids,
-- stripes; eight_spotted boolean; turn same, other; result null, win, loss,
-- draw; reason null or one of eight_ball, eight_early, eight_wrong_pocket,
-- eight_foul, shot_limit; a result exactly when a reason; win exactly with
-- eight_ball; draw exactly with shot_limit); a p_phase outside break, open,
-- groups; p_balls_after that is not an array of at most 16 [id, x, y]
-- integer triples with distinct ids 0-15 and |x| <= 9906, |y| <= 19812 (the
-- cushion noses; sanity.ts checks the ball's own edge); p_rec missing or
-- over 22,000 characters; p_input not an object, or over 2,000 bytes;
-- p_ball_in_hand NULL. And (ruling) the shot limit is the writer's too: a
-- draw before shot pool_shot_limit(), or no result at it, is refused.
--
-- THE WRITE. The shot row (balls_before = the head's pool_balls), then ONE
--   session UPDATE: pool_balls, pool_phase, pool_ball_in_hand, pool_shot_no
--   + 1, total_rounds_completed = the new number, pool_solids_user_id from
--   verdict.assigned (solids -> the actor, stripes -> the partner, else
--   kept), the turn (same -> the actor, other -> the partner); on a result
--   status 'completed', completed_at, winner_user_id (win -> the actor, loss
--   -> the partner, draw -> NULL), pool_result_reason, the turn cleared.
--
-- PUSHES (as chess_apply_move). Under the service role auth.uid() is NULL,
--   so game_push_on_session_change tells nobody; the writer does:
--   game_cancel_turn_push(session, actor), then game_queue_turn_push(
--   session, partner, 'ended') at a result, or 'turn' only when the turn
--   passes (a run of shots by one player queues nothing), inside BEGIN ...
--   EXCEPTION WHEN OTHERS THEN RAISE WARNING with the SQLSTATE only: a push
--   that cannot be queued never loses a shot. The copy is the neutral one.
--
-- TIME BOUND. pool_apply_shot, pool_lapse_session and pool_resign SET
--   lock_timeout = '3s' (a stuck holder of the session row fails the call,
--   55P03, which the function answers INTERNAL_ERROR and the app resends the
--   same recording, answered idempotently); the edge function aborts each
--   RPC after 5 s. The context only reads.
--
-- LOCK ORDER. The session's game_sessions row FOR UPDATE first; the
--   relationship and shots are plain reads; then the pool_shots insert (its
--   trigger takes the chat card's messages row), the one session UPDATE,
--   then the push queue (the push functions take the session row, already
--   held). A refused shot writes nothing, except a lapsed game's
--   abandonment (check 7).
--
-- RESIGNING (Task 17, section 6). pool_resign(session) -> {ok: true}, as
--   chess_resign (20270113100820): UNAUTHORIZED when signed out;
--   INVALID_INPUT for a null session; the session's row FOR UPDATE first;
--   checks 2, 3, 5, 6 and 7 above (a lapsed game is abandoned, 'inactivity',
--   and answers SESSION_EXPIRED); pool_shot_no < 2 -> STATE_CHANGED (the app
--   offers End game there). Else completed, completed_at, winner the
--   partner, pool_result_reason 'resignation', no turn. It is a member's
--   write that completes the game, so game_push_on_session_change (case b)
--   cancels the caller's own turn push and queues ONE neutral 'ended' push
--   for the partner; pool_resign queues none of its own.
--
-- NOT TOUCHED. game_push_on_session_change, game_cancel_turn_push,
--   move_game_card, game_queue_turn_push (restated with 'pool' by
--   20270113100900).
--
-- Pinned by supabase/tests/pool_shots_contracts.sql and
-- supabase/tests/pool_shot_concurrent_test.sh.

-- ---------------------------------------------------------------------
-- 1. Shape checks and the reply.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.pool_int_between(p jsonb, p_lo numeric, p_hi numeric)
RETURNS boolean
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT p IS NOT NULL AND jsonb_typeof(p) = 'number'
     AND p::text::numeric = trunc(p::text::numeric)
     AND p::text::numeric BETWEEN p_lo AND p_hi
$$;

CREATE OR REPLACE FUNCTION public.pool_verdict_ok(p jsonb)
RETURNS boolean
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
  v_keys text[];
  v_result text;
  v_reason text;
BEGIN
  IF p IS NULL OR jsonb_typeof(p) <> 'object' THEN
    RETURN false;
  END IF;
  SELECT array_agg(k ORDER BY k) INTO v_keys FROM jsonb_object_keys(p) k;
  IF v_keys IS DISTINCT FROM ARRAY['assigned', 'eight_spotted', 'first_contact', 'fouls',
                                   'pocketed', 'reason', 'result', 'turn'] THEN
    RETURN false;
  END IF;
  IF jsonb_typeof(p->'fouls') <> 'array' OR jsonb_array_length(p->'fouls') > 10
     OR EXISTS (SELECT 1 FROM jsonb_array_elements(p->'fouls') f
                 WHERE jsonb_typeof(f) <> 'string' OR char_length(f #>> '{}') NOT BETWEEN 1 AND 40) THEN
    RETURN false;
  END IF;
  IF jsonb_typeof(p->'first_contact') <> 'null'
     AND NOT public.pool_int_between(p->'first_contact', 1, 15) THEN
    RETURN false;
  END IF;
  IF jsonb_typeof(p->'pocketed') <> 'array' OR jsonb_array_length(p->'pocketed') > 16
     OR EXISTS (SELECT 1 FROM jsonb_array_elements(p->'pocketed') e
                 WHERE jsonb_typeof(e) <> 'array' OR jsonb_array_length(e) <> 2
                    OR NOT public.pool_int_between(e->0, 0, 15)
                    OR NOT public.pool_int_between(e->1, 0, 5)) THEN
    RETURN false;
  END IF;
  IF jsonb_typeof(p->'assigned') <> 'null'
     AND (p->>'assigned') NOT IN ('solids', 'stripes') THEN
    RETURN false;
  END IF;
  IF jsonb_typeof(p->'eight_spotted') <> 'boolean' THEN
    RETURN false;
  END IF;
  IF jsonb_typeof(p->'turn') <> 'string' OR (p->>'turn') NOT IN ('same', 'other') THEN
    RETURN false;
  END IF;
  IF jsonb_typeof(p->'result') NOT IN ('null', 'string')
     OR jsonb_typeof(p->'reason') NOT IN ('null', 'string') THEN
    RETURN false;
  END IF;
  v_result := p->>'result';
  v_reason := p->>'reason';
  IF (v_result IS NULL) <> (v_reason IS NULL) THEN
    RETURN false;
  END IF;
  IF v_result IS NOT NULL AND (
       v_result NOT IN ('win', 'loss', 'draw')
       OR v_reason NOT IN ('eight_ball', 'eight_early', 'eight_wrong_pocket', 'eight_foul', 'shot_limit')
       OR (v_result = 'win') <> (v_reason = 'eight_ball')
       OR (v_result = 'draw') <> (v_reason = 'shot_limit')) THEN
    RETURN false;
  END IF;
  RETURN true;
END;
$$;

CREATE OR REPLACE FUNCTION public.pool_balls_ok(p jsonb)
RETURNS boolean
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT p IS NOT NULL AND jsonb_typeof(p) = 'array'
     AND jsonb_array_length(p) <= 16
     AND NOT EXISTS (
       SELECT 1 FROM jsonb_array_elements(p) b
        WHERE jsonb_typeof(b) <> 'array' OR jsonb_array_length(b) <> 3
           OR NOT public.pool_int_between(b->0, 0, 15)
           OR NOT public.pool_int_between(b->1, -9906, 9906)
           OR NOT public.pool_int_between(b->2, -19812, 19812))
     AND (SELECT count(DISTINCT b->0) FROM jsonb_array_elements(p) b) = jsonb_array_length(p)
$$;

CREATE OR REPLACE FUNCTION public.pool_shot_reply(
  p_session_id uuid,
  p_shot_no integer,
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
    'shot_no', p.shot_no,
    'verdict', p.verdict,
    'phase', s.pool_phase,
    'ball_in_hand', s.pool_ball_in_hand,
    'balls', s.pool_balls,
    'solids_user_id', s.pool_solids_user_id,
    'current_turn_user_id', s.current_turn_user_id,
    'status', s.status,
    'result_reason', s.pool_result_reason,
    'winner_user_id', s.winner_user_id
  )
    FROM public.pool_shots p
    JOIN public.game_sessions s ON s.id = p.session_id
   WHERE p.session_id = p_session_id
     AND p.shot_no = p_shot_no;
$$;

-- ---------------------------------------------------------------------
-- 2. May the actor shoot? (Reads only.)
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.pool_shot_context(
  p_session_id uuid,
  p_actor uuid,
  p_expected_shot_no integer,
  p_rec_sha256 text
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
     OR p_expected_shot_no IS NULL OR p_expected_shot_no < 0
     OR p_rec_sha256 IS NULL OR p_rec_sha256 !~ '^[0-9a-f]{64}$' THEN
    RETURN public.pool_error('INVALID_INPUT');
  END IF;

  -- 2
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'pool';
  IF NOT FOUND THEN
    RETURN public.pool_error('NOT_FOUND');
  END IF;

  -- 3
  SELECT * INTO v_rel FROM public.relationships
   WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a IS DISTINCT FROM p_actor
                   AND v_rel.user_b IS DISTINCT FROM p_actor) THEN
    RETURN public.pool_error('FORBIDDEN');
  END IF;

  -- 4
  IF EXISTS (
    SELECT 1 FROM public.pool_shots p
     WHERE p.session_id = p_session_id AND p.shot_no = p_expected_shot_no + 1
       AND p.user_id = p_actor AND p.rec_sha256 = p_rec_sha256
  ) THEN
    RETURN public.pool_shot_reply(p_session_id, p_expected_shot_no + 1, true);
  END IF;

  -- 5
  IF v_rel.status IS DISTINCT FROM 'active' OR v_rel.chat_archived_at IS NOT NULL THEN
    RETURN public.pool_error('SESSION_EXPIRED');
  END IF;

  -- 6
  IF v_session.status = 'completed' THEN
    RETURN public.pool_error('GAME_OVER');
  END IF;
  IF v_session.status IS DISTINCT FROM 'active' THEN
    RETURN public.pool_error('SESSION_EXPIRED');
  END IF;

  -- 7 (lapsed; pool_lapse_session, the writer or the sweep abandons it)
  IF COALESCE(
       (SELECT max(p.created_at) FROM public.pool_shots p
         WHERE p.session_id = p_session_id),
       v_session.started_at, v_session.created_at
     ) < now() - public.pool_inactivity() THEN
    RETURN public.pool_error('SESSION_EXPIRED');
  END IF;

  -- 8
  IF v_session.pool_shot_no <> p_expected_shot_no THEN
    RETURN public.pool_error('STALE_SHOT');
  END IF;

  -- 9
  IF v_session.current_turn_user_id IS DISTINCT FROM p_actor THEN
    RETURN public.pool_error('NOT_YOUR_TURN');
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'existing', false,
    'phase', v_session.pool_phase,
    'balls', v_session.pool_balls,
    'ball_in_hand', v_session.pool_ball_in_hand,
    'shooter_group', CASE
      WHEN v_session.pool_solids_user_id IS NULL THEN NULL
      WHEN v_session.pool_solids_user_id = p_actor THEN 'solids'
      ELSE 'stripes' END,
    'shot_no', v_session.pool_shot_no,
    'shot_limit', public.pool_shot_limit()
  );
END;
$$;

-- ---------------------------------------------------------------------
-- 3. End one lapsed game. The context only reads, so when it answers
-- SESSION_EXPIRED the edge function calls this writer: an active game whose
-- newest shot (else started_at, else created_at) is older than
-- pool_inactivity() is abandoned ('inactivity'), as the sweep does. Anything
-- else is left alone. No push, as the sweep sends none.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.pool_lapse_session(p_session_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
SET lock_timeout = '3s'
AS $$
DECLARE
  v_session public.game_sessions%ROWTYPE;
BEGIN
  IF p_session_id IS NULL THEN
    RETURN jsonb_build_object('ok', true, 'lapsed', false);
  END IF;
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'pool'
   FOR UPDATE;
  IF NOT FOUND OR v_session.status IS DISTINCT FROM 'active' THEN
    RETURN jsonb_build_object('ok', true, 'lapsed', false);
  END IF;
  IF COALESCE(
       (SELECT max(p.created_at) FROM public.pool_shots p
         WHERE p.session_id = p_session_id),
       v_session.started_at, v_session.created_at
     ) >= now() - public.pool_inactivity() THEN
    RETURN jsonb_build_object('ok', true, 'lapsed', false);
  END IF;
  UPDATE public.game_sessions
     SET status = 'abandoned', abandoned_at = now(),
         abandon_reason = 'inactivity', current_turn_user_id = NULL
   WHERE id = p_session_id;
  RETURN jsonb_build_object('ok', true, 'lapsed', true);
END;
$$;

-- ---------------------------------------------------------------------
-- 4. The writer.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.pool_apply_shot(
  p_session_id uuid,
  p_actor uuid,
  p_expected_shot_no integer,
  p_input jsonb,
  p_rec text,
  p_rec_sha256 text,
  p_verdict jsonb,
  p_phase text,
  p_ball_in_hand boolean,
  p_balls_after jsonb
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
  v_no integer;
  v_partner uuid;
  v_result text;
  v_winner uuid;
BEGIN
  -- 1
  IF p_session_id IS NULL OR p_actor IS NULL
     OR p_expected_shot_no IS NULL OR p_expected_shot_no < 0
     OR p_rec_sha256 IS NULL OR p_rec_sha256 !~ '^[0-9a-f]{64}$' THEN
    RETURN public.pool_error('INVALID_INPUT');
  END IF;

  -- 2 (the session's row first: 20261213100020, LOCK ORDER)
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'pool'
   FOR UPDATE;
  IF NOT FOUND THEN
    RETURN public.pool_error('NOT_FOUND');
  END IF;

  -- 3
  SELECT * INTO v_rel FROM public.relationships
   WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a IS DISTINCT FROM p_actor
                   AND v_rel.user_b IS DISTINCT FROM p_actor) THEN
    RETURN public.pool_error('FORBIDDEN');
  END IF;

  -- 4 (a resend of a stored shot, answerable even after the game ended)
  IF EXISTS (
    SELECT 1 FROM public.pool_shots p
     WHERE p.session_id = p_session_id AND p.shot_no = p_expected_shot_no + 1
       AND p.user_id = p_actor AND p.rec_sha256 = p_rec_sha256
  ) THEN
    RETURN public.pool_shot_reply(p_session_id, p_expected_shot_no + 1, true);
  END IF;

  -- 5
  IF v_rel.status IS DISTINCT FROM 'active' OR v_rel.chat_archived_at IS NOT NULL THEN
    RETURN public.pool_error('SESSION_EXPIRED');
  END IF;

  -- 6
  IF v_session.status = 'completed' THEN
    RETURN public.pool_error('GAME_OVER');
  END IF;
  IF v_session.status IS DISTINCT FROM 'active' THEN
    RETURN public.pool_error('SESSION_EXPIRED');
  END IF;

  -- 7 (lapsed: abandon it here, as the sweep would)
  IF COALESCE(
       (SELECT max(p.created_at) FROM public.pool_shots p
         WHERE p.session_id = p_session_id),
       v_session.started_at, v_session.created_at
     ) < now() - public.pool_inactivity() THEN
    UPDATE public.game_sessions
       SET status = 'abandoned', abandoned_at = now(),
           abandon_reason = 'inactivity', current_turn_user_id = NULL
     WHERE id = p_session_id;
    RETURN public.pool_error('SESSION_EXPIRED');
  END IF;

  -- 8
  IF v_session.pool_shot_no <> p_expected_shot_no THEN
    RETURN public.pool_error('STALE_SHOT');
  END IF;

  -- 9
  IF v_session.current_turn_user_id IS DISTINCT FROM p_actor THEN
    RETURN public.pool_error('NOT_YOUR_TURN');
  END IF;

  -- Only the service role sends these, after rules.ts judged the shot; the
  -- writer still refuses what cannot be a verdict or a table.
  v_no := p_expected_shot_no + 1;
  v_result := p_verdict->>'result';
  IF NOT public.pool_verdict_ok(p_verdict)
     OR p_phase IS NULL OR p_phase NOT IN ('break', 'open', 'groups')
     OR p_ball_in_hand IS NULL
     OR NOT public.pool_balls_ok(p_balls_after)
     OR p_rec IS NULL OR char_length(p_rec) > 22000
     OR p_input IS NULL OR jsonb_typeof(p_input) <> 'object' OR octet_length(p_input::text) > 2000
     OR (v_result = 'draw' AND v_no < public.pool_shot_limit())
     OR (v_result IS NULL AND v_no >= public.pool_shot_limit()) THEN
    RETURN public.pool_error('INVALID_INPUT');
  END IF;

  v_partner := CASE WHEN v_rel.user_a = p_actor THEN v_rel.user_b ELSE v_rel.user_a END;
  v_winner := CASE v_result WHEN 'win' THEN p_actor WHEN 'loss' THEN v_partner ELSE NULL END;

  INSERT INTO public.pool_shots (
    session_id, shot_no, user_id, input, rec, rec_sha256,
    balls_before, balls_after, verdict
  ) VALUES (
    p_session_id, v_no, p_actor, p_input, p_rec, p_rec_sha256,
    COALESCE(v_session.pool_balls, '[]'::jsonb), p_balls_after, p_verdict
  );

  UPDATE public.game_sessions
     SET pool_balls = p_balls_after,
         pool_phase = p_phase,
         pool_ball_in_hand = p_ball_in_hand,
         pool_shot_no = v_no,
         total_rounds_completed = v_no,
         pool_solids_user_id = CASE p_verdict->>'assigned'
           WHEN 'solids' THEN p_actor
           WHEN 'stripes' THEN v_partner
           ELSE pool_solids_user_id END,
         status = CASE WHEN v_result IS NULL THEN status ELSE 'completed' END,
         completed_at = CASE WHEN v_result IS NULL THEN completed_at ELSE now() END,
         winner_user_id = CASE WHEN v_result IS NULL THEN winner_user_id ELSE v_winner END,
         pool_result_reason = p_verdict->>'reason',
         current_turn_user_id = CASE
           WHEN v_result IS NOT NULL THEN NULL
           WHEN p_verdict->>'turn' = 'same' THEN p_actor
           ELSE v_partner END
   WHERE id = p_session_id;

  -- The session trigger sees no signed-in caller and tells nobody, so the
  -- writer does: the partner hears of a result, or of their turn; a run of
  -- shots by one player queues nothing. A push that cannot be queued never
  -- loses a shot.
  BEGIN
    PERFORM public.game_cancel_turn_push(p_session_id, p_actor);
    IF v_result IS NOT NULL THEN
      PERFORM public.game_queue_turn_push(p_session_id, v_partner, 'ended');
    ELSIF p_verdict->>'turn' = 'other' THEN
      PERFORM public.game_queue_turn_push(p_session_id, v_partner, 'turn');
    END IF;
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'pool_apply_shot: push not queued (%)', SQLSTATE;
  END;

  RETURN public.pool_shot_reply(p_session_id, v_no, false);
END;
$$;

-- ---------------------------------------------------------------------
-- 5. The chat card follows whoever shot.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.move_game_card_for_pool()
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

DROP TRIGGER IF EXISTS move_game_card_for_pool ON public.pool_shots;
CREATE TRIGGER move_game_card_for_pool
AFTER INSERT ON public.pool_shots
FOR EACH ROW
EXECUTE FUNCTION public.move_game_card_for_pool();

-- ---------------------------------------------------------------------
-- 6. Resign.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.pool_resign(p_session_id uuid)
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
    RETURN public.pool_error('UNAUTHORIZED');
  END IF;
  IF p_session_id IS NULL THEN
    RETURN public.pool_error('INVALID_INPUT');
  END IF;

  -- 2 (the session's row first: 20261213100020, LOCK ORDER)
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'pool'
   FOR UPDATE;
  IF NOT FOUND THEN
    RETURN public.pool_error('NOT_FOUND');
  END IF;

  -- 3
  SELECT * INTO v_rel FROM public.relationships
   WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a IS DISTINCT FROM v_user
                   AND v_rel.user_b IS DISTINCT FROM v_user) THEN
    RETURN public.pool_error('FORBIDDEN');
  END IF;

  -- 5
  IF v_rel.status IS DISTINCT FROM 'active' OR v_rel.chat_archived_at IS NOT NULL THEN
    RETURN public.pool_error('SESSION_EXPIRED');
  END IF;

  -- 6
  IF v_session.status = 'completed' THEN
    RETURN public.pool_error('GAME_OVER');
  END IF;
  IF v_session.status IS DISTINCT FROM 'active' THEN
    RETURN public.pool_error('SESSION_EXPIRED');
  END IF;

  -- 7 (lapsed -> abandoned, as the shot writer does)
  IF COALESCE(
       (SELECT max(p.created_at) FROM public.pool_shots p
         WHERE p.session_id = p_session_id),
       v_session.started_at, v_session.created_at
     ) < now() - public.pool_inactivity() THEN
    UPDATE public.game_sessions
       SET status = 'abandoned', abandoned_at = now(),
           abandon_reason = 'inactivity', current_turn_user_id = NULL
     WHERE id = p_session_id;
    RETURN public.pool_error('SESSION_EXPIRED');
  END IF;

  -- Spec §6 Leaving: before the second shot the way out is End game.
  IF v_session.pool_shot_no < 2 THEN
    RETURN public.pool_error('STATE_CHANGED');
  END IF;

  v_partner := CASE WHEN v_rel.user_a = v_user THEN v_rel.user_b ELSE v_rel.user_a END;

  UPDATE public.game_sessions
     SET status = 'completed',
         completed_at = now(),
         winner_user_id = v_partner,
         pool_result_reason = 'resignation',
         current_turn_user_id = NULL
   WHERE id = p_session_id;

  RETURN jsonb_build_object('ok', true);
END;
$$;

-- ---------------------------------------------------------------------
-- 7. Grants.
-- ---------------------------------------------------------------------
REVOKE ALL ON FUNCTION public.pool_int_between(jsonb, numeric, numeric)
  FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.pool_verdict_ok(jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.pool_balls_ok(jsonb) FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.pool_shot_reply(uuid, integer, boolean)
  FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.pool_shot_context(uuid, uuid, integer, text)
  FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.pool_apply_shot(uuid, uuid, integer, jsonb, text, text, jsonb, text, boolean, jsonb)
  FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.pool_lapse_session(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.move_game_card_for_pool() FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.pool_shot_context(uuid, uuid, integer, text) TO service_role;
GRANT EXECUTE ON FUNCTION public.pool_apply_shot(uuid, uuid, integer, jsonb, text, text, jsonb, text, boolean, jsonb)
  TO service_role;
GRANT EXECUTE ON FUNCTION public.pool_lapse_session(uuid) TO service_role;

REVOKE ALL ON FUNCTION public.pool_resign(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.pool_resign(uuid) TO authenticated;
