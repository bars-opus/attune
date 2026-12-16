-- Chess, the server referee, part 2: the move writer only the server may
-- call (chess_move_context, chess_apply_move), the pushes it sends, the
-- chat card that follows the mover, and game_queue_turn_push restated with
-- chess.
--
-- These contracts pin 20270113100810_chess_moves_referee.sql.
--
-- Run on attune_spec3a only. BEGIN; ... ROLLBACK;. Moves are written as the
-- service role sends them: chess_apply_move with no signed-in caller
-- (request.jwt.claims empty, so auth.uid() is NULL). Members are set
-- through request.jwt.claims (pg_temp.act). Writes that are not product
-- paths say FIXTURE and are made with no caller, as the table owner. Each
-- RAISE names its block. FENs and keys are written out, as chess.js gives
-- them (an en passant square only when a capture is legal, so '-' here).
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000c5701'),
  ('00000000-0000-0000-0000-0000000c5702'),
  ('00000000-0000-0000-0000-0000000c5703') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-0000000c5701', '+15554565701', 'Wilhelmina'),
  ('00000000-0000-0000-0000-0000000c5702', '+15554565702', 'Bartholomew'),
  ('00000000-0000-0000-0000-0000000c5703', '+15554565703', 'Stranger')
  ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000c57e1',
        '00000000-0000-0000-0000-0000000c5701',
        '00000000-0000-0000-0000-0000000c5702', 'active')
ON CONFLICT (id) DO NOTHING;

CREATE FUNCTION pg_temp.a() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000c5701'::uuid $$;
CREATE FUNCTION pg_temp.b() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000c5702'::uuid $$;
CREATE FUNCTION pg_temp.c() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000c5703'::uuid $$;
CREATE FUNCTION pg_temp.rel() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000c57e1'::uuid $$;

CREATE FUNCTION pg_temp.act(p_user uuid) RETURNS void
LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims',
    CASE WHEN p_user IS NULL THEN ''
         ELSE json_build_object('sub', p_user, 'role', 'authenticated')::text END,
    true);
$$;

-- FIXTURE: retire the couple's open games and age their recent ones out of
-- the five-an-hour limiter, so each block makes a fresh game.
CREATE FUNCTION pg_temp.fresh() RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.act(NULL);
  UPDATE public.game_sessions
     SET status = 'abandoned', abandoned_at = now(), current_turn_user_id = NULL
   WHERE relationship_id = pg_temp.rel()
     AND status IN ('invited', 'active');
  UPDATE public.game_sessions
     SET created_at = created_at - interval '2 hours'
   WHERE relationship_id = pg_temp.rel()
     AND created_at > now() - interval '1 hour';
END $$;

CREATE FUNCTION pg_temp.code(v jsonb) RETURNS text
LANGUAGE sql AS $$ SELECT CASE WHEN v ? 'error' THEN v->>'code' ELSE NULL END $$;

-- B invites, A accepts: an active game at ply 0. Whoever accepts is
-- White (Decision 6, 20270113100830), so A is White and moves first.
CREATE FUNCTION pg_temp.game(p_key text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v jsonb; sid uuid;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.b());
  v := public.chess_create_session(pg_temp.rel(), p_key);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: create: %', v; END IF;
  sid := (v->>'session_id')::uuid;
  PERFORM pg_temp.act(pg_temp.a());
  v := public.chess_accept_session(sid);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: accept: %', v; END IF;
  RETURN sid;
END $$;

-- The member whose move it is by the ply (White moves at even plies).
CREATE FUNCTION pg_temp.mover(p_sid uuid) RETURNS uuid
LANGUAGE sql AS $$
  SELECT CASE WHEN s.chess_ply % 2 = 0 THEN s.chess_white_user_id
              WHEN s.chess_white_user_id = r.user_a THEN r.user_b
              ELSE r.user_a END
    FROM public.game_sessions s JOIN public.relationships r ON r.id = s.relationship_id
   WHERE s.id = p_sid;
$$;

-- One move by whoever is to move, at the session's own ply, with no caller
-- (the service role's path). Raises on an error answer.
CREATE FUNCTION pg_temp.mv(p_sid uuid, p_uci text, p_san text, p_fen text,
                           p_key text, p_outcome text DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.act(NULL);
  v := public.chess_apply_move(p_sid, pg_temp.mover(p_sid),
         (SELECT chess_ply FROM public.game_sessions WHERE id = p_sid),
         p_uci, p_san, p_fen, p_key, p_outcome);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: move % answered %', p_uci, v; END IF;
  RETURN v;
END $$;

CREATE FUNCTION pg_temp.turn_rows(p_sid uuid)
RETURNS SETOF public.scheduled_notifications
LANGUAGE sql AS $$
  SELECT * FROM public.scheduled_notifications
   WHERE metadata->>'type' = 'game_turn'
     AND metadata->>'session_id' = p_sid::text
   ORDER BY created_at, id;
$$;

CREATE TEMP TABLE ctx(key text PRIMARY KEY, val uuid) ON COMMIT DROP;

-- BLOCK first_move
DO $$
DECLARE v jsonb; sid uuid; r public.game_sessions%ROWTYPE;
BEGIN
  sid := pg_temp.game('c57-first');
  INSERT INTO ctx VALUES ('first', sid);
  IF (SELECT chess_white_user_id FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM pg_temp.a() THEN
    RAISE EXCEPTION 'fixture [first_move]: A is not White in the couple''s first game';
  END IF;
  PERFORM pg_temp.act(NULL);
  v := public.chess_apply_move(sid, pg_temp.a(), 0, 'e2e4', 'e4',
         'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1',
         'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -', NULL);
  IF v ? 'error' OR (v->>'ok')::boolean IS DISTINCT FROM true
     OR (v->>'existing')::boolean IS DISTINCT FROM false
     OR (v->>'ply')::int IS DISTINCT FROM 1
     OR v->>'uci' IS DISTINCT FROM 'e2e4' OR v->>'san' IS DISTINCT FROM 'e4'
     OR v->>'fen' IS DISTINCT FROM 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1'
     OR (v->>'current_turn_user_id')::uuid IS DISTINCT FROM pg_temp.b()
     OR v->>'status' IS DISTINCT FROM 'active'
     OR v->'result' IS DISTINCT FROM 'null'::jsonb
     OR v->'result_reason' IS DISTINCT FROM 'null'::jsonb
     OR v->'winner_user_id' IS DISTINCT FROM 'null'::jsonb THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [first_move]: reply %', v;
  END IF;
  IF (SELECT count(*) FROM public.chess_moves WHERE session_id = sid) <> 1
     OR NOT EXISTS (SELECT 1 FROM public.chess_moves WHERE session_id = sid AND ply = 1
                      AND user_id = pg_temp.a() AND uci = 'e2e4' AND san = 'e4') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [first_move]: moves are %',
      (SELECT jsonb_agg(to_jsonb(m)) FROM public.chess_moves m WHERE session_id = sid);
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.chess_ply <> 1 OR r.current_round <> 1 OR r.total_rounds_completed <> 1
     OR r.chess_fen <> 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1'
     OR r.current_turn_user_id IS DISTINCT FROM pg_temp.b() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [first_move]: row ply %, round %, done %, turn %',
      r.chess_ply, r.current_round, r.total_rounds_completed, r.current_turn_user_id;
  END IF;
  -- BLOCK pushes, step 1: one pending neutral 'turn' row, for the partner.
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE status = 'pending') <> 1
     OR NOT EXISTS (SELECT 1 FROM pg_temp.turn_rows(sid) t
                     WHERE t.status = 'pending' AND t.user_id = pg_temp.b()
                       AND t.metadata->>'kind' = 'turn'
                       AND t.metadata->>'title' = 'Your move'
                       AND t.metadata->>'body' = 'A game is waiting for you.'
                       AND t.metadata->>'game_type' = 'chess') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [pushes]: after the first move the rows are %',
      (SELECT jsonb_agg(to_jsonb(t)) FROM pg_temp.turn_rows(sid) t);
  END IF;
  IF public.chess_move_rule_halfmoves() <> 150 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [first_move]: the move rule is % half-moves', public.chess_move_rule_halfmoves();
  END IF;
END $$;

-- BLOCK existing
DO $$
DECLARE v jsonb; sid uuid := (SELECT val FROM ctx WHERE key = 'first');
BEGIN
  PERFORM pg_temp.act(NULL);
  v := public.chess_apply_move(sid, pg_temp.a(), 0, 'e2e4', 'e4',
         'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1',
         'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -', NULL);
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true
     OR (v->>'ply')::int IS DISTINCT FROM 1 OR v->>'uci' IS DISTINCT FROM 'e2e4'
     OR v->>'san' IS DISTINCT FROM 'e4'
     OR (v->>'current_turn_user_id')::uuid IS DISTINCT FROM pg_temp.b()
     OR v->>'status' IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [existing]: the resend answered %', v;
  END IF;
  IF (SELECT count(*) FROM public.chess_moves WHERE session_id = sid) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [existing]: the resend wrote a row';
  END IF;
  v := public.chess_apply_move(sid, pg_temp.a(), 0, 'd2d4', 'd4',
         'rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQKBNR b KQkq - 0 1',
         'rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQKBNR b KQkq -', NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'STALE_MOVE' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [existing]: another move at that ply answered %', v;
  END IF;
  IF (SELECT count(*) FROM public.chess_moves WHERE session_id = sid) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [existing]: the stale move wrote a row';
  END IF;
END $$;

-- BLOCK turn_and_ply
DO $$
DECLARE v jsonb; sid uuid := (SELECT val FROM ctx WHERE key = 'first');
  f_e5 text := 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2';
  k_e5 text := 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq -';
  before jsonb := (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid);
BEGIN
  PERFORM pg_temp.act(NULL);
  v := public.chess_apply_move(sid, pg_temp.a(), 1, 'd2d4', 'd4',
         'rnbqkbnr/pppppppp/8/8/3PP3/8/PPP2PPP/RNBQKBNR w KQkq - 0 2',
         'rnbqkbnr/pppppppp/8/8/3PP3/8/PPP2PPP/RNBQKBNR w KQkq -', NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'NOT_YOUR_TURN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: A again answered %', v;
  END IF;
  v := public.chess_apply_move(sid, pg_temp.b(), 0, 'e7e5', 'e5', f_e5, k_e5, NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'STALE_MOVE' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: B at ply 0 answered %', v;
  END IF;
  v := public.chess_apply_move(sid, pg_temp.b(), 5, 'e7e5', 'e5', f_e5, k_e5, NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'STALE_MOVE' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: B at ply 5 answered %', v;
  END IF;
  v := public.chess_apply_move(sid, pg_temp.c(), 1, 'e7e5', 'e5', f_e5, k_e5, NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: a stranger answered %', v;
  END IF;
  v := public.chess_apply_move(gen_random_uuid(), pg_temp.b(), 1, 'e7e5', 'e5', f_e5, k_e5, NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'NOT_FOUND' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: a random session answered %', v;
  END IF;
  v := public.chess_apply_move(sid, pg_temp.b(), 1, 'e2e9', 'e5', f_e5, k_e5, NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: uci e2e9 answered %', v;
  END IF;
  v := public.chess_apply_move(NULL, pg_temp.b(), 1, 'e7e5', 'e5', f_e5, k_e5, NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: no session answered %', v;
  END IF;
  v := public.chess_apply_move(sid, NULL, 1, 'e7e5', 'e5', f_e5, k_e5, NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: no actor answered %', v;
  END IF;
  v := public.chess_apply_move(sid, pg_temp.b(), -1, 'e7e5', 'e5', f_e5, k_e5, NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: ply -1 answered %', v;
  END IF;
  -- The side to move did not change (b, as before the move).
  v := public.chess_apply_move(sid, pg_temp.b(), 1, 'e7e5', 'e5',
         'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 2',
         'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -', NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: a FEN with the same side to move answered %', v;
  END IF;
  -- Other nonsense the writer refuses: five fields, an unknown outcome, a key
  -- that is not the FEN's, no SAN.
  v := public.chess_apply_move(sid, pg_temp.b(), 1, 'e7e5', 'e5',
         'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0', k_e5, NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: a five-field FEN answered %', v;
  END IF;
  v := public.chess_apply_move(sid, pg_temp.b(), 1, 'e7e5', 'e5', f_e5, k_e5, 'resignation');
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: outcome resignation answered %', v;
  END IF;
  v := public.chess_apply_move(sid, pg_temp.b(), 1, 'e7e5', 'e5', f_e5,
         'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -', NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: a key of another position answered %', v;
  END IF;
  v := public.chess_apply_move(sid, pg_temp.b(), 1, 'e7e5', NULL, f_e5, k_e5, NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: no SAN answered %', v;
  END IF;
  IF (SELECT count(*) FROM public.chess_moves WHERE session_id = sid) <> 1
     OR (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid) IS DISTINCT FROM before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_and_ply]: a refused move wrote something';
  END IF;
END $$;

-- BLOCK context
DO $$
DECLARE v jsonb; sid uuid := (SELECT val FROM ctx WHERE key = 'first');
BEGIN
  PERFORM pg_temp.act(NULL);
  v := public.chess_move_context(sid, pg_temp.b(), 1, 'e7e5');
  IF v ? 'error' OR (v->>'ok')::boolean IS DISTINCT FROM true
     OR (v->>'existing')::boolean IS DISTINCT FROM false
     OR v->>'fen' IS DISTINCT FROM 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [context]: B''s move answered %', v;
  END IF;
  v := public.chess_move_context(sid, pg_temp.a(), 0, 'e2e4');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true
     OR (v->>'ply')::int IS DISTINCT FROM 1 OR v->>'uci' IS DISTINCT FROM 'e2e4'
     OR v->>'san' IS DISTINCT FROM 'e4'
     OR v->>'fen' IS DISTINCT FROM 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1'
     OR (v->>'current_turn_user_id')::uuid IS DISTINCT FROM pg_temp.b()
     OR v->>'status' IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [context]: the stored move answered %', v;
  END IF;
  v := public.chess_move_context(sid, pg_temp.a(), 1, 'd2d4');
  IF pg_temp.code(v) IS DISTINCT FROM 'NOT_YOUR_TURN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [context]: A out of turn answered %', v;
  END IF;
  v := public.chess_move_context(sid, pg_temp.b(), 0, 'e7e5');
  IF pg_temp.code(v) IS DISTINCT FROM 'STALE_MOVE' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [context]: B at ply 0 answered %', v;
  END IF;
  v := public.chess_move_context(sid, pg_temp.c(), 1, 'e7e5');
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [context]: a stranger answered %', v;
  END IF;
  v := public.chess_move_context(gen_random_uuid(), pg_temp.b(), 1, 'e7e5');
  IF pg_temp.code(v) IS DISTINCT FROM 'NOT_FOUND' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [context]: a random session answered %', v;
  END IF;
  v := public.chess_move_context(sid, pg_temp.b(), 1, 'e7');
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [context]: uci e7 answered %', v;
  END IF;
END $$;

-- BLOCK card_follows
-- (B invited and A accepted, so A is White and moved first.)
DO $$
DECLARE sid uuid := (SELECT val FROM ctx WHERE key = 'first');
BEGIN
  IF (SELECT sender_id FROM public.messages WHERE game_session_id = sid) IS DISTINCT FROM pg_temp.a() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [card_follows]: after A''s move the card is %',
      (SELECT sender_id FROM public.messages WHERE game_session_id = sid);
  END IF;
  -- B sent the invite, so the card left B's side on A's first move: one
  -- "Chess" trail on B's side marks where the invitation was.
  IF (SELECT count(*) FROM public.messages
       WHERE relationship_id = pg_temp.rel() AND media_type = 'game_trail'
         AND sender_id = pg_temp.b() AND content = 'Chess') <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [card_follows]: no trail on the inviter''s side after the first move';
  END IF;
  PERFORM pg_temp.mv(sid, 'e7e5', 'e5',
    'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2',
    'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq -');
  IF (SELECT sender_id FROM public.messages WHERE game_session_id = sid) IS DISTINCT FROM pg_temp.b() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [card_follows]: after B''s move the card is %',
      (SELECT sender_id FROM public.messages WHERE game_session_id = sid);
  END IF;
  -- BLOCK pushes, step 2: B's reply cancelled B's row and told A.
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE user_id = pg_temp.b() AND status = 'pending') <> 0
     OR (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE user_id = pg_temp.b() AND status = 'cancelled') <> 1
     OR (SELECT count(*) FROM pg_temp.turn_rows(sid)
          WHERE user_id = pg_temp.a() AND status = 'pending' AND metadata->>'kind' = 'turn') <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [pushes]: after the reply the rows are %',
      (SELECT jsonb_agg(jsonb_build_object('user', t.user_id, 'kind', t.metadata->>'kind', 'status', t.status))
         FROM pg_temp.turn_rows(sid) t);
  END IF;
  IF (SELECT current_round FROM public.game_sessions WHERE id = sid) <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [card_follows]: current_round after ply 2 is %',
      (SELECT current_round FROM public.game_sessions WHERE id = sid);
  END IF;
END $$;

-- BLOCK checkmate (fool's mate; A is White, B mates)
DO $$
DECLARE v jsonb; sid uuid; r public.game_sessions%ROWTYPE; n int;
BEGIN
  sid := pg_temp.game('c57-mate');
  INSERT INTO ctx VALUES ('mate', sid);
  IF (SELECT chess_white_user_id FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM pg_temp.a() THEN
    RAISE EXCEPTION 'fixture [checkmate]: A is not White';
  END IF;
  PERFORM pg_temp.mv(sid, 'f2f3', 'f3',
    'rnbqkbnr/pppppppp/8/8/8/5P2/PPPPP1PP/RNBQKBNR b KQkq - 0 1',
    'rnbqkbnr/pppppppp/8/8/8/5P2/PPPPP1PP/RNBQKBNR b KQkq -');
  PERFORM pg_temp.mv(sid, 'e7e5', 'e5',
    'rnbqkbnr/pppp1ppp/8/4p3/8/5P2/PPPPP1PP/RNBQKBNR w KQkq - 0 2',
    'rnbqkbnr/pppp1ppp/8/4p3/8/5P2/PPPPP1PP/RNBQKBNR w KQkq -');
  PERFORM pg_temp.mv(sid, 'g2g4', 'g4',
    'rnbqkbnr/pppp1ppp/8/4p3/6P1/5P2/PPPPP2P/RNBQKBNR b KQkq - 0 2',
    'rnbqkbnr/pppp1ppp/8/4p3/6P1/5P2/PPPPP2P/RNBQKBNR b KQkq -');
  v := pg_temp.mv(sid, 'd8h4', 'Qh4#',
    'rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq - 1 3',
    'rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq -', 'checkmate');
  IF v->>'status' IS DISTINCT FROM 'completed' OR v->>'result' IS DISTINCT FROM 'black'
     OR v->>'result_reason' IS DISTINCT FROM 'checkmate'
     OR (v->>'winner_user_id')::uuid IS DISTINCT FROM pg_temp.b()
     OR v->'current_turn_user_id' IS DISTINCT FROM 'null'::jsonb
     OR (v->>'ply')::int IS DISTINCT FROM 4 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [checkmate]: the mate answered %', v;
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'completed' OR r.completed_at IS NULL
     OR r.winner_user_id IS DISTINCT FROM pg_temp.b()
     OR r.chess_result IS DISTINCT FROM 'black' OR r.chess_result_reason IS DISTINCT FROM 'checkmate'
     OR r.current_turn_user_id IS NOT NULL OR r.chess_ply <> 4 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [checkmate]: row %', to_jsonb(r);
  END IF;
  -- A fifth move.
  PERFORM pg_temp.act(NULL);
  v := public.chess_apply_move(sid, pg_temp.a(), 4, 'a2a3', 'a3',
         'rnb1kbnr/pppp1ppp/8/4p3/6Pq/P4P2/1PPPP2P/RNBQKBNR b KQkq - 0 3',
         'rnb1kbnr/pppp1ppp/8/4p3/6Pq/P4P2/1PPPP2P/RNBQKBNR b KQkq -', NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'GAME_OVER' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [checkmate]: a fifth move answered %', v;
  END IF;
  v := public.chess_move_context(sid, pg_temp.a(), 4, 'a2a3');
  IF pg_temp.code(v) IS DISTINCT FROM 'GAME_OVER' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [checkmate]: the context of a fifth move answered %', v;
  END IF;
  -- The mating move stays answerable after the game ended.
  v := public.chess_apply_move(sid, pg_temp.b(), 3, 'd8h4', 'Qh4#',
         'rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq - 1 3',
         'rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq -', 'checkmate');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true
     OR v->>'result_reason' IS DISTINCT FROM 'checkmate' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [checkmate]: the mate resent answered %', v;
  END IF;
  SELECT count(*) INTO n FROM public.chess_moves WHERE session_id = sid;
  IF n <> 4 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [checkmate]: % moves stored, expected 4', n;
  END IF;
END $$;

-- BLOCK pushes (the fool's mate game above)
DO $$
DECLARE sid uuid := (SELECT val FROM ctx WHERE key = 'mate'); r public.scheduled_notifications%ROWTYPE; n int;
BEGIN
  -- Ply 1 (A) told B; B's own reply (ply 2) cancelled it and told A; and so
  -- on. The mate (B) cancelled B's own pending one and told A it ended.
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid) WHERE status = 'pending';
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [pushes]: % pending rows after the mate, expected 1', n;
  END IF;
  SELECT * INTO r FROM pg_temp.turn_rows(sid) WHERE status = 'pending';
  IF r.user_id IS DISTINCT FROM pg_temp.a() OR r.metadata->>'kind' IS DISTINCT FROM 'ended'
     OR r.metadata->>'title' IS DISTINCT FROM 'Game finished' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [pushes]: the pending row after the mate is % for %', r.metadata, r.user_id;
  END IF;
  -- B was told twice (plies 1 and 3) and each was cancelled by B's own
  -- next move; A was told once (ply 2), cancelled by A's ply 3.
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)
       WHERE user_id = pg_temp.b() AND metadata->>'kind' = 'turn' AND status = 'cancelled') <> 2
     OR (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE user_id = pg_temp.b()) <> 2
     OR (SELECT count(*) FROM pg_temp.turn_rows(sid)
          WHERE user_id = pg_temp.a() AND metadata->>'kind' = 'turn' AND status = 'cancelled') <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [pushes]: rows are %',
      (SELECT jsonb_agg(jsonb_build_object('user', t.user_id, 'kind', t.metadata->>'kind', 'status', t.status))
         FROM pg_temp.turn_rows(sid) t);
  END IF;
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid) WHERE metadata->>'kind' = 'turn';
  IF n <> 3 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [pushes]: % turn rows for three passed turns', n;
  END IF;
  -- No row names a person, a square, a move or the game.
  IF EXISTS (
    SELECT 1 FROM pg_temp.turn_rows(sid) t
     WHERE (t.metadata - 'relationship_id' - 'session_id')::text ~ '[a-h][1-8]'
        OR t.metadata::text ~ '(Chess|Wilhelmina|Bartholomew|Qh4|checkmate|black|white)'
  ) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [pushes]: a row says too much: %',
      (SELECT jsonb_agg(t.metadata) FROM pg_temp.turn_rows(sid) t);
  END IF;
  IF EXISTS (
    SELECT 1 FROM pg_temp.turn_rows(sid) t
     WHERE (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys(t.metadata) k)
           IS DISTINCT FROM ARRAY['body', 'game_type', 'kind', 'relationship_id', 'session_id', 'title', 'type']
  ) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [pushes]: a row carries other keys';
  END IF;
END $$;

-- BLOCK stalemate_and_material
-- (From here on the couple has a completed game, so White swaps: read it.)
DO $$
DECLARE v jsonb; sid uuid; r public.game_sessions%ROWTYPE;
BEGIN
  sid := pg_temp.game('c57-stalemate');
  v := pg_temp.mv(sid, 'e2e4', 'e4',
    'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1',
    'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -', 'stalemate');
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF v->>'status' IS DISTINCT FROM 'completed' OR v->>'result' IS DISTINCT FROM 'draw'
     OR v->>'result_reason' IS DISTINCT FROM 'stalemate' OR v->'winner_user_id' IS DISTINCT FROM 'null'::jsonb
     OR r.status <> 'completed' OR r.chess_result IS DISTINCT FROM 'draw'
     OR r.winner_user_id IS NOT NULL OR r.chess_result_reason IS DISTINCT FROM 'stalemate'
     OR r.current_turn_user_id IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [stalemate_and_material]: stalemate answered %, row %', v, to_jsonb(r);
  END IF;

  sid := pg_temp.game('c57-material');
  v := pg_temp.mv(sid, 'e2e4', 'e4',
    'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1',
    'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -', 'insufficient_material');
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF v->>'result' IS DISTINCT FROM 'draw' OR v->>'result_reason' IS DISTINCT FROM 'insufficient_material'
     OR r.status <> 'completed' OR r.chess_result IS DISTINCT FROM 'draw'
     OR r.winner_user_id IS NOT NULL OR r.chess_result_reason IS DISTINCT FROM 'insufficient_material' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [stalemate_and_material]: insufficient material answered %, row %', v, to_jsonb(r);
  END IF;
END $$;

-- BLOCK repetition
DO $$
DECLARE v jsonb; sid uuid; i int;
  line text[][] := ARRAY[
    ARRAY['g1f3', 'Nf3', 'rnbqkbnr/pppppppp/8/8/8/5N2/PPPPPPPP/RNBQKB1R b KQkq - 1 1', 'rnbqkbnr/pppppppp/8/8/8/5N2/PPPPPPPP/RNBQKB1R b KQkq -'],
    ARRAY['g8f6', 'Nf6', 'rnbqkb1r/pppppppp/5n2/8/8/5N2/PPPPPPPP/RNBQKB1R w KQkq - 2 2', 'rnbqkb1r/pppppppp/5n2/8/8/5N2/PPPPPPPP/RNBQKB1R w KQkq -'],
    ARRAY['f3g1', 'Ng1', 'rnbqkb1r/pppppppp/5n2/8/8/8/PPPPPPPP/RNBQKBNR b KQkq - 3 2', 'rnbqkb1r/pppppppp/5n2/8/8/8/PPPPPPPP/RNBQKBNR b KQkq -'],
    ARRAY['f6g8', 'Ng8', 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 4 3', 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -'],
    ARRAY['g1f3', 'Nf3', 'rnbqkbnr/pppppppp/8/8/8/5N2/PPPPPPPP/RNBQKB1R b KQkq - 5 3', 'rnbqkbnr/pppppppp/8/8/8/5N2/PPPPPPPP/RNBQKB1R b KQkq -'],
    ARRAY['g8f6', 'Nf6', 'rnbqkb1r/pppppppp/5n2/8/8/5N2/PPPPPPPP/RNBQKB1R w KQkq - 6 4', 'rnbqkb1r/pppppppp/5n2/8/8/5N2/PPPPPPPP/RNBQKB1R w KQkq -'],
    ARRAY['f3g1', 'Ng1', 'rnbqkb1r/pppppppp/5n2/8/8/8/PPPPPPPP/RNBQKBNR b KQkq - 7 4', 'rnbqkb1r/pppppppp/5n2/8/8/8/PPPPPPPP/RNBQKBNR b KQkq -'],
    ARRAY['f6g8', 'Ng8', 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 8 5', 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -']
  ];
BEGIN
  sid := pg_temp.game('c57-repetition');
  FOR i IN 1..8 LOOP
    v := pg_temp.mv(sid, line[i][1], line[i][2], line[i][3], line[i][4]);
    IF i < 8 AND v->>'status' IS DISTINCT FROM 'active' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [repetition]: ended at ply %: %', i, v;
    END IF;
  END LOOP;
  IF v->>'status' IS DISTINCT FROM 'completed' OR v->>'result' IS DISTINCT FROM 'draw'
     OR v->>'result_reason' IS DISTINCT FROM 'repetition' OR v->'winner_user_id' IS DISTINCT FROM 'null'::jsonb
     OR (SELECT chess_result_reason FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'repetition' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [repetition]: the third start position answered %', v;
  END IF;
END $$;

-- BLOCK repetition_needs_the_same_rights
DO $$
DECLARE v jsonb; sid uuid; i int;
  line text[][] := ARRAY[
    ARRAY['e2e4', 'e4',  'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1',  'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -'],
    ARRAY['e7e5', 'e5',  'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq -'],
    ARRAY['e1e2', 'Ke2', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPPKPPP/RNBQ1BNR b kq - 1 2',   'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPPKPPP/RNBQ1BNR b kq -'],
    ARRAY['e8e7', 'Ke7', 'rnbq1bnr/ppppkppp/8/4p3/4P3/8/PPPPKPPP/RNBQ1BNR w - - 2 3',    'rnbq1bnr/ppppkppp/8/4p3/4P3/8/PPPPKPPP/RNBQ1BNR w - -'],
    ARRAY['e2e1', 'Ke1', 'rnbq1bnr/ppppkppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR b - - 3 3',    'rnbq1bnr/ppppkppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR b - -'],
    ARRAY['e7e8', 'Ke8', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w - - 4 4',    'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w - -'],
    ARRAY['e1e2', 'Ke2', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPPKPPP/RNBQ1BNR b - - 5 4',    'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPPKPPP/RNBQ1BNR b - -'],
    ARRAY['e8e7', 'Ke7', 'rnbq1bnr/ppppkppp/8/4p3/4P3/8/PPPPKPPP/RNBQ1BNR w - - 6 5',    'rnbq1bnr/ppppkppp/8/4p3/4P3/8/PPPPKPPP/RNBQ1BNR w - -'],
    ARRAY['e2e1', 'Ke1', 'rnbq1bnr/ppppkppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR b - - 7 5',    'rnbq1bnr/ppppkppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR b - -'],
    ARRAY['e7e8', 'Ke8', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w - - 8 6',    'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w - -'],
    ARRAY['e1e2', 'Ke2', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPPKPPP/RNBQ1BNR b - - 9 6',    'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPPKPPP/RNBQ1BNR b - -'],
    ARRAY['e8e7', 'Ke7', 'rnbq1bnr/ppppkppp/8/4p3/4P3/8/PPPPKPPP/RNBQ1BNR w - - 10 7',   'rnbq1bnr/ppppkppp/8/4p3/4P3/8/PPPPKPPP/RNBQ1BNR w - -']
  ];
BEGIN
  sid := pg_temp.game('c57-rights');
  FOR i IN 1..12 LOOP
    v := pg_temp.mv(sid, line[i][1], line[i][2], line[i][3], line[i][4]);
    IF i < 12 AND v->>'status' IS DISTINCT FROM 'active' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [repetition_needs_the_same_rights]: ended at ply %: %', i, v;
    END IF;
  END LOOP;
  IF v->>'status' IS DISTINCT FROM 'completed' OR v->>'result' IS DISTINCT FROM 'draw'
     OR v->>'result_reason' IS DISTINCT FROM 'repetition' OR (v->>'ply')::int IS DISTINCT FROM 12 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [repetition_needs_the_same_rights]: ply 12 answered %', v;
  END IF;
END $$;

-- BLOCK seventy_five
DO $$
DECLARE v jsonb; sid uuid; r public.game_sessions%ROWTYPE; first_mover uuid;
BEGIN
  sid := pg_temp.game('c57-seventy-five-a');
  v := pg_temp.mv(sid, 'g1f3', 'Nf3',
    'rnbqkbnr/pppppppp/8/8/8/5N2/PPPPPPPP/RNBQKB1R b KQkq - 149 80',
    'rnbqkbnr/pppppppp/8/8/8/5N2/PPPPPPPP/RNBQKB1R b KQkq -');
  IF v->>'status' IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [seventy_five]: halfmove 149 answered %', v;
  END IF;
  v := pg_temp.mv(sid, 'g8f6', 'Nf6',
    'rnbqkb1r/pppppppp/5n2/8/8/5N2/PPPPPPPP/RNBQKB1R w KQkq - 150 81',
    'rnbqkb1r/pppppppp/5n2/8/8/5N2/PPPPPPPP/RNBQKB1R w KQkq -');
  IF v->>'status' IS DISTINCT FROM 'completed' OR v->>'result' IS DISTINCT FROM 'draw'
     OR v->>'result_reason' IS DISTINCT FROM 'seventy_five_moves'
     OR v->'winner_user_id' IS DISTINCT FROM 'null'::jsonb THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [seventy_five]: halfmove 150 answered %', v;
  END IF;

  -- Checkmate on the same move wins over the move rule.
  sid := pg_temp.game('c57-seventy-five-b');
  first_mover := pg_temp.mover(sid);
  v := pg_temp.mv(sid, 'g1f3', 'Nf3',
    'rnbqkbnr/pppppppp/8/8/8/5N2/PPPPPPPP/RNBQKB1R b KQkq - 150 80',
    'rnbqkbnr/pppppppp/8/8/8/5N2/PPPPPPPP/RNBQKB1R b KQkq -', 'checkmate');
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF v->>'result_reason' IS DISTINCT FROM 'checkmate' OR v->>'result' IS DISTINCT FROM 'white'
     OR (v->>'winner_user_id')::uuid IS DISTINCT FROM first_mover
     OR r.chess_result_reason IS DISTINCT FROM 'checkmate'
     OR r.winner_user_id IS DISTINCT FROM first_mover THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [seventy_five]: mate at 150 answered %', v;
  END IF;
END $$;

-- BLOCK lapsed
DO $$
DECLARE v jsonb; sid uuid; r public.game_sessions%ROWTYPE; w uuid;
BEGIN
  sid := pg_temp.game('c57-lapsed');
  w := pg_temp.mover(sid);
  UPDATE public.game_sessions SET started_at = now() - interval '15 days' WHERE id = sid;  -- FIXTURE
  PERFORM pg_temp.act(NULL);
  v := public.chess_move_context(sid, w, 0, 'e2e4');
  IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED'
     OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapsed]: the context answered % (and must not write)', v;
  END IF;
  v := public.chess_apply_move(sid, w, 0, 'e2e4', 'e4',
         'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1',
         'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -', NULL);
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED' OR r.status <> 'abandoned'
     OR r.abandon_reason IS DISTINCT FROM 'inactivity' OR r.current_turn_user_id IS NOT NULL
     OR (SELECT count(*) FROM public.chess_moves WHERE session_id = sid) <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapsed]: the move answered %, row %', v, to_jsonb(r);
  END IF;
END $$;

-- BLOCK lapse_writer (review Phase 3 I1): the edge function, told
-- SESSION_EXPIRED by the read-only context, ends a lapsed game itself with
-- chess_lapse_session, so the app's re-read shows it ended. A game that has
-- not lapsed, or is not active, is left exactly as it is.
DO $$
DECLARE v jsonb; sid uuid; r public.game_sessions%ROWTYPE; before jsonb; done boolean;
BEGIN
  sid := pg_temp.game('c57-lapse-fresh');
  PERFORM pg_temp.act(NULL);
  before := (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid);
  done := public.chess_lapse_session(sid);
  IF done IS DISTINCT FROM false
     OR (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid) IS DISTINCT FROM before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_writer]: a live game was touched (%)', done;
  END IF;

  UPDATE public.game_sessions SET started_at = now() - interval '15 days' WHERE id = sid;  -- FIXTURE
  v := public.chess_move_context(sid, pg_temp.mover(sid), 0, 'e2e4');
  IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_writer]: the context answered %', v;
  END IF;
  done := public.chess_lapse_session(sid);
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF done IS DISTINCT FROM true OR r.status <> 'abandoned'
     OR r.abandon_reason IS DISTINCT FROM 'inactivity' OR r.abandoned_at IS NULL
     OR r.current_turn_user_id IS NOT NULL OR r.winner_user_id IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_writer]: answered %, row %', done, to_jsonb(r);
  END IF;
  -- Idempotent: a second call changes nothing.
  before := to_jsonb(r);
  done := public.chess_lapse_session(sid);
  IF done IS DISTINCT FROM false
     OR (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid) IS DISTINCT FROM before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_writer]: the second call wrote (%)', done;
  END IF;
  -- Unknown or null ids are a quiet false.
  IF public.chess_lapse_session(gen_random_uuid()) IS DISTINCT FROM false
     OR public.chess_lapse_session(NULL) IS DISTINCT FROM false THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_writer]: an unknown id answered true';
  END IF;
  -- Not for members.
  FOREACH v IN ARRAY ARRAY['"anon"'::jsonb, '"authenticated"'::jsonb] LOOP
    IF has_function_privilege(v#>>'{}', 'public.chess_lapse_session(uuid)', 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_writer]: % may execute chess_lapse_session', v;
    END IF;
  END LOOP;
  IF NOT has_function_privilege('service_role', 'public.chess_lapse_session(uuid)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_writer]: service_role may not execute chess_lapse_session';
  END IF;
END $$;

-- BLOCK grants
DO $$
DECLARE fn text; who text;
BEGIN
  FOREACH fn IN ARRAY ARRAY[
    'public.chess_apply_move(uuid, uuid, integer, text, text, text, text, text)',
    'public.chess_move_context(uuid, uuid, integer, text)',
    'public.chess_move_rule_halfmoves()'] LOOP
    FOREACH who IN ARRAY ARRAY['anon', 'authenticated'] LOOP
      IF has_function_privilege(who, fn, 'EXECUTE') THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: % may execute %', who, fn;
      END IF;
    END LOOP;
    IF NOT has_function_privilege('service_role', fn, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: service_role may not execute %', fn;
    END IF;
  END LOOP;
  IF (SELECT prosecdef FROM pg_proc WHERE oid = 'public.chess_apply_move(uuid, uuid, integer, text, text, text, text, text)'::regprocedure) IS NOT TRUE
     OR (SELECT prosecdef FROM pg_proc WHERE oid = 'public.chess_move_context(uuid, uuid, integer, text)'::regprocedure) IS NOT TRUE THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: the writer or the context is not SECURITY DEFINER';
  END IF;
  FOREACH who IN ARRAY ARRAY['anon', 'authenticated'] LOOP
    IF has_function_privilege(who, 'public.game_queue_turn_push(uuid, uuid, text)', 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: % may execute game_queue_turn_push', who;
    END IF;
  END LOOP;
  IF has_table_privilege('service_role', 'public.chess_moves', 'UPDATE')
     OR has_table_privilege('service_role', 'public.chess_moves', 'DELETE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: service_role may rewrite moves';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'move_game_card_for_chess'
                  AND tgrelid = 'public.chess_moves'::regclass) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: trigger move_game_card_for_chess is missing';
  END IF;
END $$;

-- A member cannot call the writer, the context or the move rule.
DO $$
DECLARE sid uuid := (SELECT val FROM ctx WHERE key = 'first'); failed boolean;
BEGIN
  PERFORM pg_temp.act(pg_temp.b());
  EXECUTE 'SET LOCAL ROLE authenticated';
  failed := false;
  BEGIN
    PERFORM public.chess_apply_move(sid, pg_temp.a(), 2, 'g1f3', 'Nf3',
      'rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 2',
      'rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq -', NULL);
  EXCEPTION WHEN insufficient_privilege THEN failed := true;
  END;
  IF NOT failed THEN RESET ROLE; RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: a member ran chess_apply_move'; END IF;
  failed := false;
  BEGIN
    PERFORM public.chess_move_context(sid, pg_temp.a(), 2, 'g1f3');
  EXCEPTION WHEN insufficient_privilege THEN failed := true;
  END;
  IF NOT failed THEN RESET ROLE; RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: a member ran chess_move_context'; END IF;
  failed := false;
  BEGIN
    INSERT INTO public.chess_moves(session_id, ply, user_id, uci, san, fen_after, position_key)
    VALUES (sid, 3, pg_temp.b(), 'g1f3', 'Nf3', 'x', 'x');
  EXCEPTION WHEN insufficient_privilege THEN failed := true;
  END;
  IF NOT failed THEN RESET ROLE; RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: a member inserted a move'; END IF;
  RESET ROLE;
  PERFORM pg_temp.act(NULL);
  IF (SELECT chess_ply FROM public.game_sessions WHERE id = sid) <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: a member moved the game';
  END IF;
END $$;

-- BLOCK bounded (review M7): every chess write function waits at most 3 s
-- for a lock.
DO $$
DECLARE fn text;
BEGIN
  FOREACH fn IN ARRAY ARRAY[
    'public.chess_create_session(uuid, text)',
    'public.chess_accept_session(uuid)',
    'public.chess_end_session(uuid, text)',
    'public.chess_apply_move(uuid, uuid, integer, text, text, text, text, text)',
    'public.chess_resign(uuid)',
    'public.chess_offer_draw(uuid, integer)',
    'public.chess_answer_draw(uuid, boolean)',
    'public.chess_lapse_session(uuid)'] LOOP
    IF NOT ('lock_timeout=3s' = ANY (COALESCE(
         (SELECT proconfig FROM pg_proc WHERE oid = fn::regprocedure), '{}'))) THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [bounded]: % has no lock_timeout of 3s', fn;
    END IF;
  END LOOP;
END $$;

-- BLOCK other_games_pushes (a Snakes and Ladders roll still queues its push)
DO $$
DECLARE v jsonb; sid uuid; n int;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.a());
  v := public.snakes_create_session(pg_temp.rel(), 'c57-snakes');
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture [other_games_pushes]: create %', v; END IF;
  sid := (v->>'session_id')::uuid;
  PERFORM pg_temp.act(pg_temp.b());
  v := public.snakes_accept_session(sid);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture [other_games_pushes]: accept %', v; END IF;
  v := public.snakes_roll_die(sid, (SELECT current_round FROM public.game_sessions WHERE id = sid));
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture [other_games_pushes]: roll %', v; END IF;
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid)
   WHERE status = 'pending' AND user_id = pg_temp.a() AND metadata->>'kind' = 'turn'
     AND metadata->>'game_type' = 'snakes_and_ladders';
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [other_games_pushes]: a Snakes roll queued % turn pushes for the partner', n;
  END IF;
END $$;

-- BLOCK after_the_couple_left (last: the couple stays paused)
DO $$
DECLARE v jsonb; sid uuid; w uuid; n_before int;
BEGIN
  sid := pg_temp.game('c57-left');
  w := pg_temp.mover(sid);
  UPDATE public.relationships SET status = 'paused' WHERE id = pg_temp.rel();  -- FIXTURE
  n_before := (SELECT count(*) FROM public.scheduled_notifications);
  PERFORM pg_temp.act(NULL);
  v := public.chess_move_context(sid, w, 0, 'e2e4');
  IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [after_the_couple_left]: the context answered %', v;
  END IF;
  v := public.chess_apply_move(sid, w, 0, 'e2e4', 'e4',
         'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1',
         'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -', NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED'
     OR (SELECT count(*) FROM public.chess_moves WHERE session_id = sid) <> 0
     OR (SELECT chess_ply FROM public.game_sessions WHERE id = sid) <> 0
     OR (SELECT count(*) FROM public.scheduled_notifications) <> n_before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [after_the_couple_left]: the move answered % or wrote', v;
  END IF;
END $$;

DO $$ BEGIN RAISE NOTICE 'chess_moves_contracts: all held'; END $$;
ROLLBACK;
