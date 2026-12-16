-- Chess, the server referee, part 3: resigning and agreeing a draw
-- (chess_resign, chess_offer_draw, chess_answer_draw).
--
-- These contracts pin 20270113100820_chess_resign_and_draws.sql.
--
-- Run on attune_spec3a only. BEGIN; ... ROLLBACK;. Members are set through
-- request.jwt.claims (pg_temp.act). Moves are written as the service role
-- sends them: chess_apply_move with no signed-in caller. Writes that are not
-- product paths say FIXTURE and are made with no caller, as the table
-- owner. Each RAISE names its block.
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000c5901'),
  ('00000000-0000-0000-0000-0000000c5902'),
  ('00000000-0000-0000-0000-0000000c5903') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-0000000c5901', '+15554565901', 'Wilhelmina'),
  ('00000000-0000-0000-0000-0000000c5902', '+15554565902', 'Bartholomew'),
  ('00000000-0000-0000-0000-0000000c5903', '+15554565903', 'Stranger')
  ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000c59e1',
        '00000000-0000-0000-0000-0000000c5901',
        '00000000-0000-0000-0000-0000000c5902', 'active')
ON CONFLICT (id) DO NOTHING;

CREATE FUNCTION pg_temp.a() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000c5901'::uuid $$;
CREATE FUNCTION pg_temp.b() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000c5902'::uuid $$;
CREATE FUNCTION pg_temp.c() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000c5903'::uuid $$;
CREATE FUNCTION pg_temp.rel() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000c59e1'::uuid $$;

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
-- White (Decision 6, 20270113100830), so A is White and moves first. No completed game in this
-- couple's history until BLOCK resign ends one; after it, the colours swap
-- (Decision 6), so pg_temp.mover is used, never "A is White".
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
CREATE FUNCTION pg_temp.other(p_user uuid) RETURNS uuid
LANGUAGE sql AS $$ SELECT CASE WHEN p_user = pg_temp.a() THEN pg_temp.b() ELSE pg_temp.a() END $$;

-- The scripted opening, one entry per ply: e4 e5 Nf3 Nc6 Bc4 Nf6 (chess.js'
-- FENs; no en passant capture is ever legal, so every key ends in '-').
CREATE FUNCTION pg_temp.script(p_ply int) RETURNS text[]
LANGUAGE sql IMMUTABLE AS $$
  SELECT (ARRAY[
    ARRAY['e2e4', 'e4',  'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1'],
    ARRAY['e7e5', 'e5',  'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2'],
    ARRAY['g1f3', 'Nf3', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 2'],
    ARRAY['b8c6', 'Nc6', 'r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3'],
    ARRAY['f1c4', 'Bc4', 'r1bqkbnr/pppp1ppp/2n5/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R b KQkq - 3 3'],
    ARRAY['g8f6', 'Nf6', 'r1bqkb1r/pppp1ppp/2n2n2/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 4 4']
  ])[p_ply + 1:p_ply + 1][1:3];
$$;

-- The next scripted move, by whoever is to move, with no caller (the
-- service role's path). Returns the reply, error or not.
CREATE FUNCTION pg_temp.try_next(p_sid uuid) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE p int := (SELECT chess_ply FROM public.game_sessions WHERE id = p_sid);
        m text[];
BEGIN
  m := pg_temp.script(p);
  PERFORM pg_temp.act(NULL);
  RETURN public.chess_apply_move(p_sid, pg_temp.mover(p_sid), p, m[1][1], m[1][2], m[1][3],
           substring(m[1][3] FROM '^(\S+ \S+ \S+) ') || ' -', NULL);
END $$;
CREATE FUNCTION pg_temp.next(p_sid uuid) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v jsonb := pg_temp.try_next(p_sid);
BEGIN
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: move answered %', v; END IF;
  RETURN v;
END $$;

CREATE FUNCTION pg_temp.resign(p_user uuid, p_sid uuid) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.act(p_user);
  v := public.chess_resign(p_sid);
  PERFORM pg_temp.act(NULL);
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.offer(p_user uuid, p_sid uuid, p_ply int) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.act(p_user);
  v := public.chess_offer_draw(p_sid, p_ply);
  PERFORM pg_temp.act(NULL);
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.answer(p_user uuid, p_sid uuid, p_accept boolean) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.act(p_user);
  v := public.chess_answer_draw(p_sid, p_accept);
  PERFORM pg_temp.act(NULL);
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.ply(p_sid uuid) RETURNS int
LANGUAGE sql AS $$ SELECT chess_ply FROM public.game_sessions WHERE id = p_sid $$;

CREATE FUNCTION pg_temp.turn_rows(p_sid uuid)
RETURNS SETOF public.scheduled_notifications
LANGUAGE sql AS $$
  SELECT * FROM public.scheduled_notifications
   WHERE metadata->>'type' = 'game_turn'
     AND metadata->>'session_id' = p_sid::text
   ORDER BY created_at, id;
$$;

CREATE TEMP TABLE ctx(key text PRIMARY KEY, val uuid) ON COMMIT DROP;

-- BLOCK resign
DO $$
DECLARE v jsonb; sid uuid; r public.game_sessions%ROWTYPE; before_row jsonb;
BEGIN
  sid := pg_temp.game('c59-resign');
  INSERT INTO ctx VALUES ('resigned', sid);
  IF (SELECT chess_white_user_id FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM pg_temp.a() THEN
    RAISE EXCEPTION 'fixture [resign]: A is not White in the couple''s first game';
  END IF;
  -- Decision 7: before two half-moves the app offers "End game" instead.
  before_row := (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid);
  v := pg_temp.resign(pg_temp.b(), sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'STATE_CHANGED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: at ply 0 resign answered %', v;
  END IF;
  PERFORM pg_temp.next(sid);
  v := pg_temp.resign(pg_temp.a(), sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'STATE_CHANGED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: at ply 1 resign answered %', v;
  END IF;
  -- Extra: signed out, a bad id, no such game.
  v := public.chess_resign(sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'UNAUTHORIZED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: signed out answered %', v;
  END IF;
  v := pg_temp.resign(pg_temp.b(), NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: a null id answered %', v;
  END IF;
  v := pg_temp.resign(pg_temp.b(), gen_random_uuid());
  IF pg_temp.code(v) IS DISTINCT FROM 'NOT_FOUND' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: no such game answered %', v;
  END IF;

  -- FIXTURE: two plies played; A (White) offers a draw first, so resigning
  -- must clear an open offer.
  PERFORM pg_temp.next(sid);
  v := pg_temp.offer(pg_temp.a(), sid, 2);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture [resign]: offer answered %', v; END IF;

  v := pg_temp.resign(pg_temp.c(), sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: a stranger answered %', v;
  END IF;

  v := pg_temp.resign(pg_temp.b(), sid);
  IF v ? 'error' OR (v->>'ok')::boolean IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: B resigning answered %', v;
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'completed' OR r.completed_at IS NULL
     OR r.winner_user_id IS DISTINCT FROM pg_temp.a()
     OR r.chess_result IS DISTINCT FROM 'white'
     OR r.chess_result_reason IS DISTINCT FROM 'resignation'
     OR r.current_turn_user_id IS NOT NULL
     OR r.chess_draw_offered_by IS NOT NULL
     OR r.chess_ply <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: row %', to_jsonb(r);
  END IF;

  -- Exactly one 'ended' push, pending, for A (the session trigger's case b);
  -- nothing pending for B (B's offer push was cancelled by B's own write).
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid) t WHERE t.metadata->>'kind' = 'ended') <> 1
     OR (SELECT count(*) FROM pg_temp.turn_rows(sid) t WHERE t.status = 'pending') <> 1
     OR NOT EXISTS (SELECT 1 FROM pg_temp.turn_rows(sid) t
                     WHERE t.status = 'pending' AND t.user_id = pg_temp.a()
                       AND t.metadata->>'kind' = 'ended'
                       AND t.metadata->>'title' = 'Game finished'
                       AND t.metadata->>'game_type' = 'chess')
     OR EXISTS (SELECT 1 FROM pg_temp.turn_rows(sid) t
                 WHERE t.status = 'pending' AND t.user_id = pg_temp.b()) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: push rows %',
      (SELECT jsonb_agg(to_jsonb(t)) FROM pg_temp.turn_rows(sid) t);
  END IF;

  -- A move after it (Review Focus 3).
  v := pg_temp.try_next(sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'GAME_OVER'
     OR (SELECT count(*) FROM public.chess_moves WHERE session_id = sid) <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: a move after the resignation answered %', v;
  END IF;
  v := pg_temp.resign(pg_temp.b(), sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'GAME_OVER' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: resigning again answered %', v;
  END IF;
  v := pg_temp.resign(pg_temp.c(), sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: a stranger on the ended game answered %', v;
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid) t WHERE t.metadata->>'kind' = 'ended') <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: a refused resign queued a push';
  END IF;
END $$;

-- BLOCK offer
DO $$
DECLARE v jsonb; sid uuid; w uuid; bl uuid; r public.game_sessions%ROWTYPE; n_before int;
BEGIN
  sid := pg_temp.game('c59-offer');
  INSERT INTO ctx VALUES ('offer', sid);
  PERFORM pg_temp.next(sid);
  PERFORM pg_temp.next(sid);
  -- Ply 2: White is to move. "A" in the brief is the offerer, White here.
  w := pg_temp.mover(sid);
  bl := pg_temp.other(w);
  INSERT INTO ctx VALUES ('white', w);
  n_before := (SELECT count(*) FROM pg_temp.turn_rows(sid));
  v := pg_temp.offer(w, sid, 2);
  IF v ? 'error' OR (v->>'ok')::boolean IS DISTINCT FROM true
     OR (v->>'existing')::boolean IS DISTINCT FROM false THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [offer]: the offer answered %', v;
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.chess_draw_offered_by IS DISTINCT FROM w OR r.chess_draw_offer_ply IS DISTINCT FROM 2
     OR r.status <> 'active' OR r.current_turn_user_id IS DISTINCT FROM w OR r.chess_ply <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [offer]: row %', to_jsonb(r);
  END IF;
  v := pg_temp.offer(w, sid, 2);
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [offer]: offering again answered %', v;
  END IF;
  v := pg_temp.offer(bl, sid, 2);
  IF pg_temp.code(v) IS DISTINCT FROM 'DRAW_OFFER_OPEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [offer]: the partner offering answered %', v;
  END IF;
  -- Review Focus 9: an offer made on the position before the last move.
  v := pg_temp.offer(w, sid, 1);
  IF pg_temp.code(v) IS DISTINCT FROM 'STALE_MOVE' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [offer]: an offer with last ply''s number answered %', v;
  END IF;
  -- Extra: bad input and strangers.
  IF pg_temp.code(pg_temp.offer(w, sid, NULL)) IS DISTINCT FROM 'INVALID_INPUT'
     OR pg_temp.code(pg_temp.offer(w, sid, -1)) IS DISTINCT FROM 'INVALID_INPUT'
     OR pg_temp.code(pg_temp.offer(pg_temp.c(), sid, 2)) IS DISTINCT FROM 'FORBIDDEN'
     OR pg_temp.code(public.chess_offer_draw(sid, 2)) IS DISTINCT FROM 'UNAUTHORIZED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [offer]: bad input or a stranger was not refused';
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.chess_draw_offered_by IS DISTINCT FROM w OR r.chess_draw_offer_ply IS DISTINCT FROM 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [offer]: a refused offer wrote %', to_jsonb(r);
  END IF;
  -- One neutral 'turn' push for the partner (something to answer), however
  -- many times the offer was repeated.
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_before + 1
     OR (SELECT count(*) FROM pg_temp.turn_rows(sid) t WHERE t.user_id = bl AND t.status = 'pending') <> 1
     OR NOT EXISTS (SELECT 1 FROM pg_temp.turn_rows(sid) t
                     WHERE t.status = 'pending' AND t.user_id = bl
                       AND t.metadata->>'kind' = 'turn'
                       AND t.metadata->>'title' = 'Your move'
                       AND t.metadata->>'body' = 'A game is waiting for you.') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [offer]: partner push rows %',
      (SELECT jsonb_agg(to_jsonb(t)) FROM pg_temp.turn_rows(sid) t WHERE t.user_id = bl);
  END IF;
END $$;

-- BLOCK decline_then_too_soon (the game of BLOCK offer, open offer at ply 2)
DO $$
DECLARE v jsonb; sid uuid := (SELECT val FROM ctx WHERE key = 'offer');
        w uuid := (SELECT val FROM ctx WHERE key = 'white'); bl uuid;
        r public.game_sessions%ROWTYPE; n_turn int;
BEGIN
  bl := pg_temp.other(w);
  IF pg_temp.code(pg_temp.answer(w, sid, false)) IS DISTINCT FROM 'NO_DRAW_OFFER' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [decline_then_too_soon]: the offerer declined their own offer';
  END IF;
  n_turn := (SELECT count(*) FROM pg_temp.turn_rows(sid));
  v := pg_temp.answer(bl, sid, false);
  IF v ? 'error' OR (v->>'ok')::boolean IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [decline_then_too_soon]: declining answered %', v;
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.chess_draw_offered_by IS NOT NULL OR r.chess_draw_offer_ply IS DISTINCT FROM 2
     OR r.status <> 'active' OR r.current_turn_user_id IS DISTINCT FROM w THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [decline_then_too_soon]: after declining, row %', to_jsonb(r);
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_turn THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [decline_then_too_soon]: declining queued a push';
  END IF;
  -- Review M3: the offer's 'turn' push to the decliner is cancelled, since
  -- it is not their move (it is the offerer's).
  IF EXISTS (SELECT 1 FROM pg_temp.turn_rows(sid) t
              WHERE t.status = 'pending' AND t.user_id = bl) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [decline_then_too_soon]: the decliner still has a pending push %',
      (SELECT jsonb_agg(to_jsonb(t)) FROM pg_temp.turn_rows(sid) t WHERE t.user_id = bl);
  END IF;
  IF pg_temp.code(pg_temp.answer(bl, sid, false)) IS DISTINCT FROM 'NO_DRAW_OFFER' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [decline_then_too_soon]: declining twice was not NO_DRAW_OFFER';
  END IF;
  v := pg_temp.offer(w, sid, 2);
  IF pg_temp.code(v) IS DISTINCT FROM 'DRAW_OFFER_TOO_SOON' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [decline_then_too_soon]: offering again at once answered %', v;
  END IF;
  v := pg_temp.offer(bl, sid, 2);
  IF pg_temp.code(v) IS DISTINCT FROM 'DRAW_OFFER_TOO_SOON' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [decline_then_too_soon]: the partner offering at once answered %', v;
  END IF;
  PERFORM pg_temp.next(sid);
  v := pg_temp.offer(w, sid, 3);
  IF pg_temp.code(v) IS DISTINCT FROM 'DRAW_OFFER_TOO_SOON' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [decline_then_too_soon]: one ply later answered %', v;
  END IF;
  PERFORM pg_temp.next(sid);
  v := pg_temp.offer(w, sid, 4);
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM false THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [decline_then_too_soon]: two plies later answered %', v;
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.chess_draw_offered_by IS DISTINCT FROM w OR r.chess_draw_offer_ply IS DISTINCT FROM 4 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [decline_then_too_soon]: row %', to_jsonb(r);
  END IF;
END $$;

-- BLOCK accept (the same game, White's offer open at ply 4)
DO $$
DECLARE v jsonb; sid uuid := (SELECT val FROM ctx WHERE key = 'offer');
        w uuid := (SELECT val FROM ctx WHERE key = 'white'); bl uuid;
        r public.game_sessions%ROWTYPE; other_sid uuid;
BEGIN
  bl := pg_temp.other(w);
  -- The offerer accepting their own offer (refused, nothing written), in a
  -- subtransaction that is rolled back whatever it did (a savepoint).
  BEGIN
    v := pg_temp.answer(w, sid, true);
    IF pg_temp.code(v) IS DISTINCT FROM 'NO_DRAW_OFFER'
       OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'active'
       OR (SELECT chess_draw_offered_by FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM w THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: the offerer accepting answered %', v;
    END IF;
    RAISE EXCEPTION USING ERRCODE = 'P0099', MESSAGE = 'savepoint rollback';
  EXCEPTION WHEN SQLSTATE 'P0099' THEN NULL;
  END;

  v := pg_temp.answer(bl, sid, true);
  IF v ? 'error' OR (v->>'ok')::boolean IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: accepting answered %', v;
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'completed' OR r.completed_at IS NULL
     OR r.chess_result IS DISTINCT FROM 'draw'
     OR r.chess_result_reason IS DISTINCT FROM 'agreement'
     OR r.winner_user_id IS NOT NULL
     OR r.current_turn_user_id IS NOT NULL
     OR r.chess_draw_offered_by IS NOT NULL
     OR r.chess_ply <> 4 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: row %', to_jsonb(r);
  END IF;
  -- Exactly one 'ended' push: pending, for the offerer; nothing pending for
  -- the one who accepted.
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid) t WHERE t.metadata->>'kind' = 'ended') <> 1
     OR (SELECT count(*) FROM pg_temp.turn_rows(sid) t WHERE t.status = 'pending') <> 1
     OR NOT EXISTS (SELECT 1 FROM pg_temp.turn_rows(sid) t
                     WHERE t.status = 'pending' AND t.user_id = w
                       AND t.metadata->>'kind' = 'ended'
                       AND t.metadata->>'title' = 'Game finished') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: push rows %',
      (SELECT jsonb_agg(to_jsonb(t)) FROM pg_temp.turn_rows(sid) t);
  END IF;

  -- Answering with no offer open, in an active game.
  other_sid := pg_temp.game('c59-none-open');
  IF pg_temp.code(pg_temp.answer(pg_temp.a(), other_sid, true)) IS DISTINCT FROM 'NO_DRAW_OFFER'
     OR pg_temp.code(pg_temp.answer(pg_temp.b(), other_sid, false)) IS DISTINCT FROM 'NO_DRAW_OFFER'
     OR pg_temp.code(pg_temp.answer(pg_temp.a(), other_sid, NULL)) IS DISTINCT FROM 'INVALID_INPUT'
     OR pg_temp.code(pg_temp.answer(pg_temp.c(), other_sid, true)) IS DISTINCT FROM 'FORBIDDEN'
     OR (SELECT status FROM public.game_sessions WHERE id = other_sid) <> 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: answering with none open was not refused';
  END IF;
END $$;

-- BLOCK offer_push_fails (review M2)
-- The push queue raises (as a lock_timeout on a row the push worker holds
-- would, 55P03): the offer still stands and answers ok, with no raw
-- Postgres text. game_queue_turn_push is replaced inside a savepoint that
-- is rolled back whatever happens.
DO $$
DECLARE v jsonb; sid uuid; w uuid; r public.game_sessions%ROWTYPE;
BEGIN
  sid := pg_temp.game('c59-offer-push-fails');
  PERFORM pg_temp.next(sid);
  PERFORM pg_temp.next(sid);
  w := pg_temp.mover(sid);
  BEGIN
    EXECUTE $f$
      CREATE OR REPLACE FUNCTION public.game_queue_turn_push(p_session_id uuid, p_recipient uuid, p_kind text)
      RETURNS void LANGUAGE plpgsql AS $b$
      BEGIN
        RAISE EXCEPTION 'canceling statement due to lock timeout' USING ERRCODE = '55P03';
      END $b$ $f$;  -- FIXTURE
    v := pg_temp.offer(w, sid, 2);
    SELECT * INTO r FROM public.game_sessions WHERE id = sid;
    IF v ? 'error' OR (v->>'ok')::boolean IS DISTINCT FROM true
       OR r.chess_draw_offered_by IS DISTINCT FROM w OR r.chess_draw_offer_ply IS DISTINCT FROM 2 THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [offer_push_fails]: answered %, row %', v, to_jsonb(r);
    END IF;
    RAISE EXCEPTION USING ERRCODE = 'P0099', MESSAGE = 'savepoint rollback';
  EXCEPTION WHEN SQLSTATE 'P0099' THEN NULL;
  END;
END $$;

-- BLOCK a_move_declines
DO $$
DECLARE v jsonb; sid uuid; w uuid; bl uuid; r public.game_sessions%ROWTYPE;
BEGIN
  sid := pg_temp.game('c59-move-declines');
  w := pg_temp.mover(sid);
  bl := pg_temp.other(w);
  -- A draw may be offered at ply 0 (Decision 9: at any time).
  PERFORM pg_temp.next(sid);                       -- ply 1, Black to move
  v := pg_temp.offer(w, sid, 1);
  IF v ? 'error' THEN RAISE EXCEPTION 'CONTRACT VIOLATED [a_move_declines]: offer answered %', v; END IF;
  PERFORM pg_temp.next(sid);                       -- Black moves: declines it
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.chess_draw_offered_by IS NOT NULL OR r.chess_draw_offer_ply IS DISTINCT FROM 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [a_move_declines]: after the partner moved, row %', to_jsonb(r);
  END IF;
  PERFORM pg_temp.next(sid);                       -- ply 3
  PERFORM pg_temp.next(sid);                       -- ply 4, White to move
  v := pg_temp.offer(w, sid, 4);
  IF v ? 'error' THEN RAISE EXCEPTION 'CONTRACT VIOLATED [a_move_declines]: second offer answered %', v; END IF;
  PERFORM pg_temp.next(sid);                       -- the offerer moves: it stays
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.chess_draw_offered_by IS DISTINCT FROM w OR r.chess_draw_offer_ply IS DISTINCT FROM 4
     OR r.chess_ply <> 5 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [a_move_declines]: after the offerer moved, row %', to_jsonb(r);
  END IF;
  -- Still answerable after the offerer's move.
  v := pg_temp.answer(bl, sid, false);
  IF v ? 'error' THEN RAISE EXCEPTION 'CONTRACT VIOLATED [a_move_declines]: declining answered %', v; END IF;
END $$;

-- BLOCK after_the_end
DO $$
DECLARE v jsonb; done_sid uuid := (SELECT val FROM ctx WHERE key = 'resigned');
        sid uuid; r public.game_sessions%ROWTYPE; n int;
BEGIN
  -- Completed (resigned, and agreed).
  FOREACH sid IN ARRAY ARRAY[done_sid, (SELECT val FROM ctx WHERE key = 'offer')] LOOP
    n := (SELECT count(*) FROM pg_temp.turn_rows(sid));
    IF pg_temp.code(pg_temp.offer(pg_temp.a(), sid, pg_temp.ply(sid))) IS DISTINCT FROM 'GAME_OVER'
       OR pg_temp.code(pg_temp.offer(pg_temp.b(), sid, pg_temp.ply(sid))) IS DISTINCT FROM 'GAME_OVER'
       OR pg_temp.code(pg_temp.answer(pg_temp.a(), sid, true)) IS DISTINCT FROM 'GAME_OVER'
       OR pg_temp.code(pg_temp.answer(pg_temp.b(), sid, false)) IS DISTINCT FROM 'GAME_OVER'
       OR pg_temp.code(pg_temp.resign(pg_temp.a(), sid)) IS DISTINCT FROM 'GAME_OVER'
       OR pg_temp.code(pg_temp.resign(pg_temp.b(), sid)) IS DISTINCT FROM 'GAME_OVER' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [after_the_end]: a completed game was not GAME_OVER';
    END IF;
    -- Review M8 / Review Focus 3: a move sent after the end (resigned, or
    -- the draw agreed) answers GAME_OVER and writes nothing.
    r := NULL;
    SELECT * INTO r FROM public.game_sessions WHERE id = sid;
    v := pg_temp.try_next(sid);
    IF pg_temp.code(v) IS DISTINCT FROM 'GAME_OVER'
       OR (SELECT count(*) FROM public.chess_moves WHERE session_id = sid) <> r.chess_ply
       OR (SELECT to_jsonb(g) FROM public.game_sessions g WHERE g.id = sid) IS DISTINCT FROM to_jsonb(r) THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [after_the_end]: a move after the end answered %', v;
    END IF;
    IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [after_the_end]: a refused write queued a push';
    END IF;
  END LOOP;
  SELECT * INTO r FROM public.game_sessions WHERE id = done_sid;
  IF r.chess_result_reason IS DISTINCT FROM 'resignation' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [after_the_end]: the resigned game changed: %', to_jsonb(r);
  END IF;

  -- Abandoned (ended with no result at ply 0, Decision 7).
  sid := pg_temp.game('c59-abandoned');
  PERFORM pg_temp.act(pg_temp.a());
  v := public.chess_end_session(sid, 'active');
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture [after_the_end]: end answered %', v; END IF;
  IF pg_temp.code(pg_temp.offer(pg_temp.a(), sid, 0)) IS DISTINCT FROM 'SESSION_EXPIRED'
     OR pg_temp.code(pg_temp.answer(pg_temp.b(), sid, true)) IS DISTINCT FROM 'SESSION_EXPIRED'
     OR pg_temp.code(pg_temp.resign(pg_temp.b(), sid)) IS DISTINCT FROM 'SESSION_EXPIRED'
     OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'abandoned' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [after_the_end]: an abandoned game was not SESSION_EXPIRED';
  END IF;

  -- Extra (ruling): a lapsed game (no move for 14 days) cannot be resigned
  -- or drawn; it is abandoned as 'inactivity', as a move would leave it.
  sid := pg_temp.game('c59-lapsed');
  PERFORM pg_temp.next(sid);
  PERFORM pg_temp.next(sid);
  UPDATE public.game_sessions SET started_at = now() - interval '20 days' WHERE id = sid;  -- FIXTURE
  UPDATE public.chess_moves SET created_at = now() - interval '15 days' WHERE session_id = sid;  -- FIXTURE
  v := pg_temp.resign(pg_temp.b(), sid);
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED' OR r.status <> 'abandoned'
     OR r.abandon_reason IS DISTINCT FROM 'inactivity' OR r.winner_user_id IS NOT NULL
     OR r.chess_result IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [after_the_end]: resigning a lapsed game answered %, row %', v, to_jsonb(r);
  END IF;
  sid := pg_temp.game('c59-lapsed-offer');
  UPDATE public.game_sessions SET started_at = now() - interval '15 days' WHERE id = sid;  -- FIXTURE
  v := pg_temp.offer(pg_temp.a(), sid, 0);
  IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED'
     OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'abandoned'
     OR (SELECT chess_draw_offered_by FROM public.game_sessions WHERE id = sid) IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [after_the_end]: offering on a lapsed game answered %', v;
  END IF;
END $$;

-- BLOCK grants
DO $$
DECLARE fn text;
BEGIN
  FOREACH fn IN ARRAY ARRAY[
    'public.chess_resign(uuid)',
    'public.chess_offer_draw(uuid, integer)',
    'public.chess_answer_draw(uuid, boolean)'] LOOP
    IF has_function_privilege('anon', fn, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: anon may execute %', fn;
    END IF;
    IF NOT has_function_privilege('authenticated', fn, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: authenticated may not execute %', fn;
    END IF;
    IF (SELECT prosecdef FROM pg_proc WHERE oid = fn::regprocedure) IS NOT TRUE THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: % is not SECURITY DEFINER', fn;
    END IF;
  END LOOP;
END $$;

-- A member through the authenticated role, as PostgREST runs it.
DO $$
DECLARE v jsonb; sid uuid; w uuid;
BEGIN
  sid := pg_temp.game('c59-role');
  w := pg_temp.mover(sid);
  PERFORM pg_temp.act(w);
  EXECUTE 'SET LOCAL ROLE authenticated';
  v := public.chess_offer_draw(sid, 0);
  RESET ROLE;
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' OR (SELECT chess_draw_offered_by FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM w THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: a member as authenticated could not offer: %', v;
  END IF;
END $$;

-- BLOCK after_the_couple_left (extra; last: the couple stays paused)
DO $$
DECLARE v jsonb; sid uuid; w uuid; before_row jsonb;
BEGIN
  sid := pg_temp.game('c59-left');
  PERFORM pg_temp.next(sid);
  PERFORM pg_temp.next(sid);
  w := pg_temp.mover(sid);
  v := pg_temp.offer(w, sid, 2);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture [after_the_couple_left]: offer %', v; END IF;
  UPDATE public.relationships SET status = 'paused' WHERE id = pg_temp.rel();  -- FIXTURE
  before_row := (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid);
  IF pg_temp.code(pg_temp.resign(w, sid)) IS DISTINCT FROM 'SESSION_EXPIRED'
     OR pg_temp.code(pg_temp.answer(pg_temp.other(w), sid, true)) IS DISTINCT FROM 'SESSION_EXPIRED'
     OR pg_temp.code(pg_temp.offer(pg_temp.other(w), sid, 2)) IS DISTINCT FROM 'SESSION_EXPIRED'
     OR (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid) IS DISTINCT FROM before_row THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [after_the_couple_left]: a paused couple''s game was written or not refused';
  END IF;
END $$;

DO $$ BEGIN RAISE NOTICE 'chess_draws_contracts: all held'; END $$;
ROLLBACK;
