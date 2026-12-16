-- Chess, the server referee, part 1: the schema, the session's life (create,
-- accept, end, lapse) and the reads.
--
-- These contracts pin 20270113100800_chess_schema_and_sessions.sql.
--
-- Run on attune_spec3a only. BEGIN; ... ROLLBACK;. Callers are set through
-- request.jwt.claims (pg_temp.act). Writes that are not product paths say
-- FIXTURE and are made with no caller, as the table owner. Each RAISE names
-- its block.
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000c5501'),
  ('00000000-0000-0000-0000-0000000c5502'),
  ('00000000-0000-0000-0000-0000000c5503') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-0000000c5501', '+15554565501', 'ChessA'),
  ('00000000-0000-0000-0000-0000000c5502', '+15554565502', 'ChessB'),
  ('00000000-0000-0000-0000-0000000c5503', '+15554565503', 'ChessC')
  ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000c55e1',
        '00000000-0000-0000-0000-0000000c5501',
        '00000000-0000-0000-0000-0000000c5502', 'active')
ON CONFLICT (id) DO NOTHING;

CREATE FUNCTION pg_temp.a() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000c5501'::uuid $$;
CREATE FUNCTION pg_temp.b() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000c5502'::uuid $$;
CREATE FUNCTION pg_temp.c() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000c5503'::uuid $$;
CREATE FUNCTION pg_temp.rel() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000c55e1'::uuid $$;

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

-- A creates a chess invitation with p_key (after fresh()).
CREATE FUNCTION pg_temp.invite(p_key text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.a());
  v := public.chess_create_session(pg_temp.rel(), p_key);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: create: %', v; END IF;
  RETURN (v->>'session_id')::uuid;
END $$;

-- A invites, B accepts: an active game at ply 0.
CREATE FUNCTION pg_temp.game(p_key text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v jsonb; sid uuid;
BEGIN
  sid := pg_temp.invite(p_key);
  PERFORM pg_temp.act(pg_temp.b());
  v := public.chess_accept_session(sid);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: accept: %', v; END IF;
  RETURN sid;
END $$;

CREATE TEMP TABLE ctx(key text PRIMARY KEY, val uuid) ON COMMIT DROP;
GRANT ALL ON ctx TO authenticated;

-- BLOCK create
DO $$
DECLARE v jsonb; sid uuid; r public.game_sessions%ROWTYPE;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.a());
  v := public.chess_create_session(pg_temp.rel(), 'c55-create-1');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM false OR v->>'session_id' IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: A create answered %', v;
  END IF;
  sid := (v->>'session_id')::uuid;
  INSERT INTO ctx VALUES ('create', sid);
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.game_type <> 'chess' OR r.status <> 'invited'
     OR r.chess_fen IS DISTINCT FROM public.chess_start_fen()
     OR r.chess_ply <> 0
     OR r.chess_white_user_id IS DISTINCT FROM pg_temp.b()
     OR r.initiator_id IS DISTINCT FROM pg_temp.a() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: row is %', to_jsonb(r);
  END IF;
  IF public.chess_start_fen() <> 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1'
     OR public.chess_start_key() <> 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -'
     OR public.chess_inactivity() <> interval '14 days' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: constants changed';
  END IF;

  v := public.chess_create_session(pg_temp.rel(), 'c55-create-1');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true
     OR (v->>'session_id')::uuid IS DISTINCT FROM sid THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: same key answered %', v;
  END IF;
  IF (SELECT count(*) FROM public.game_sessions
       WHERE relationship_id = pg_temp.rel() AND game_type = 'chess'
         AND status IN ('invited', 'active')) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: more than one open chess game';
  END IF;

  PERFORM pg_temp.act(pg_temp.b());
  v := public.chess_create_session(pg_temp.rel(), 'c55-create-b');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true
     OR (v->>'session_id')::uuid IS DISTINCT FROM sid THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: B meanwhile answered %', v;
  END IF;

  PERFORM pg_temp.act(pg_temp.c());
  v := public.chess_create_session(pg_temp.rel(), 'c55-create-c');
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: stranger answered %', v;
  END IF;

  PERFORM pg_temp.act(pg_temp.a());
  v := public.chess_create_session(pg_temp.rel(), '');
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: empty key answered %', v;
  END IF;
  v := public.chess_create_session(pg_temp.rel(), repeat('k', 201));
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: long key answered %', v;
  END IF;
  PERFORM pg_temp.act(NULL);
  v := public.chess_create_session(pg_temp.rel(), 'c55-create-x');
  IF pg_temp.code(v) IS DISTINCT FROM 'UNAUTHORIZED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: signed out answered %', v;
  END IF;
END $$;

-- BLOCK card
DO $$
DECLARE sid uuid := (SELECT val FROM ctx WHERE key = 'create');
BEGIN
  IF (SELECT count(*) FROM public.messages WHERE game_session_id = sid) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [card]: % chat cards for the session',
      (SELECT count(*) FROM public.messages WHERE game_session_id = sid);
  END IF;
END $$;

-- BLOCK accept
DO $$
DECLARE v jsonb; sid uuid := (SELECT val FROM ctx WHERE key = 'create'); r public.game_sessions%ROWTYPE;
BEGIN
  PERFORM pg_temp.act(pg_temp.a());
  v := public.chess_accept_session(sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: inviter accepting answered %', v;
  END IF;
  PERFORM pg_temp.act(pg_temp.c());
  v := public.chess_accept_session(sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: stranger accepting answered %', v;
  END IF;
  PERFORM pg_temp.act(pg_temp.b());
  v := public.chess_accept_session(sid);
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM false THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: B accepting answered %', v;
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'active' OR r.current_turn_user_id IS DISTINCT FROM pg_temp.b()
     OR r.started_at IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: row is status %, turn %, started %',
      r.status, r.current_turn_user_id, r.started_at;
  END IF;
  v := public.chess_accept_session(sid);
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: B again answered %', v;
  END IF;
  v := public.chess_accept_session(gen_random_uuid());
  IF pg_temp.code(v) IS DISTINCT FROM 'NOT_FOUND' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: random id answered %', v;
  END IF;
  PERFORM pg_temp.act(NULL);
END $$;

-- BLOCK generic_accept
DO $$
DECLARE v jsonb; sid uuid; r public.game_sessions%ROWTYPE;
BEGIN
  sid := pg_temp.invite('c55-generic-1');
  PERFORM pg_temp.act(pg_temp.b());
  v := public.game_invite_accept(sid);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [generic_accept]: answered %', v;
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'active' OR r.chess_white_user_id IS NULL
     OR r.current_turn_user_id IS DISTINCT FROM r.chess_white_user_id
     OR r.started_at IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [generic_accept]: status %, white %, turn %',
      r.status, r.chess_white_user_id, r.current_turn_user_id;
  END IF;

  -- Review M1: the generic accept keeps chess's rules. An invitation 49
  -- hours old has lapsed (Decision 8): SESSION_EXPIRED, abandoned as
  -- 'invite_expired', never started.
  sid := pg_temp.invite('c55-generic-2');
  UPDATE public.game_sessions SET created_at = now() - interval '49 hours' WHERE id = sid;  -- FIXTURE
  PERFORM pg_temp.act(pg_temp.b());
  v := public.game_invite_accept(sid);
  PERFORM pg_temp.act(NULL);
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED'
     OR r.status <> 'abandoned' OR r.abandon_reason IS DISTINCT FROM 'invite_expired'
     OR r.current_turn_user_id IS NOT NULL OR r.started_at IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [generic_accept]: a lapsed invitation answered %, row %, %',
      v, r.status, r.abandon_reason;
  END IF;

  -- An archived chat: SESSION_EXPIRED, not started. The relationship
  -- trigger (which would end the game itself) is held off inside a
  -- savepoint, so the accept's own check is what is tested.
  sid := pg_temp.invite('c55-generic-3');
  BEGIN
    ALTER TABLE public.relationships DISABLE TRIGGER abandon_session_games_on_relationship_change;  -- FIXTURE
    UPDATE public.relationships SET chat_archived_at = now() WHERE id = pg_temp.rel();  -- FIXTURE
    PERFORM pg_temp.act(pg_temp.b());
    v := public.game_invite_accept(sid);
    PERFORM pg_temp.act(NULL);
    SELECT * INTO r FROM public.game_sessions WHERE id = sid;
    IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED' OR r.status = 'active' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [generic_accept]: an archived chat answered %, row %',
        v, r.status;
    END IF;
    RAISE EXCEPTION USING ERRCODE = 'P0099', MESSAGE = 'savepoint rollback';
  EXCEPTION WHEN SQLSTATE 'P0099' THEN NULL;
  END;
  PERFORM pg_temp.act(NULL);
END $$;

-- BLOCK end
DO $$
DECLARE v jsonb; sid uuid; r public.game_sessions%ROWTYPE; r2 public.game_sessions%ROWTYPE;
BEGIN
  -- An invitation, cancelled by the inviter.
  sid := pg_temp.invite('c55-end-1');
  PERFORM pg_temp.act(pg_temp.a());
  v := public.chess_end_session(sid, 'invited');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM false THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: cancel answered %', v;
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'abandoned' OR r.abandon_reason IS DISTINCT FROM 'user_initiated'
     OR r.abandoned_at IS NULL OR r.current_turn_user_id IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: cancelled row is %, %', r.status, r.abandon_reason;
  END IF;
  v := public.chess_end_session(sid, 'invited');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: cancel again answered %', v;
  END IF;
  PERFORM pg_temp.act(pg_temp.c());
  v := public.chess_end_session(sid, 'invited');
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: stranger answered %', v;
  END IF;

  -- An active game at ply 0 can be ended.
  sid := pg_temp.game('c55-end-2');
  PERFORM pg_temp.act(pg_temp.b());
  v := public.chess_end_session(sid, 'active');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM false
     OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'abandoned' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: ply 0 end answered %', v;
  END IF;

  -- Two half-moves in: resign instead.
  sid := pg_temp.game('c55-end-3');
  UPDATE public.game_sessions SET chess_ply = 2 WHERE id = sid;  -- FIXTURE
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  PERFORM pg_temp.act(pg_temp.a());
  v := public.chess_end_session(sid, 'active');
  IF pg_temp.code(v) IS DISTINCT FROM 'RESIGN_INSTEAD' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: ply 2 end answered %', v;
  END IF;
  SELECT * INTO r2 FROM public.game_sessions WHERE id = sid;
  IF to_jsonb(r2) IS DISTINCT FROM to_jsonb(r) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: RESIGN_INSTEAD wrote %', to_jsonb(r2);
  END IF;

  v := public.chess_end_session(sid, 'invited');
  IF pg_temp.code(v) IS DISTINCT FROM 'STATE_CHANGED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: invited on active answered %', v;
  END IF;
  v := public.chess_end_session(sid, 'bogus');
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: bogus answered %', v;
  END IF;
  v := public.chess_end_session(gen_random_uuid(), 'active');
  IF pg_temp.code(v) IS DISTINCT FROM 'NOT_FOUND' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: random id answered %', v;
  END IF;
  SELECT * INTO r2 FROM public.game_sessions WHERE id = sid;
  IF to_jsonb(r2) IS DISTINCT FROM to_jsonb(r) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: a refused end wrote %', to_jsonb(r2);
  END IF;
  PERFORM pg_temp.act(NULL);
END $$;

-- BLOCK state
-- Read through the PUBLIC names as the role authenticated (the grant is
-- part of the contract).
DO $$
DECLARE
  sid uuid; va jsonb; vb jsonb; v jsonb; k text;
  keys text[] := ARRAY['session_id', 'relationship_id', 'status', 'abandon_reason',
    'initiator_id', 'user_a', 'user_b', 'white_user_id', 'black_user_id', 'fen', 'ply',
    'current_turn_user_id', 'result', 'result_reason', 'winner_user_id',
    'draw_offered_by', 'draw_offer_ply', 'created_at', 'started_at', 'completed_at',
    'last_move_at', 'moves'];
BEGIN
  sid := pg_temp.game('c55-state-1');
  INSERT INTO ctx VALUES ('state', sid);
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM pg_temp.act(pg_temp.a());
  va := public.get_chess_state(sid);
  PERFORM pg_temp.act(pg_temp.b());
  vb := public.get_chess_state(sid);
  IF va ? 'error' OR va IS DISTINCT FROM vb THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: A % / B %', va, vb;
  END IF;
  FOREACH k IN ARRAY keys LOOP
    IF NOT va ? k THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [state]: key % missing from %', k, va;
    END IF;
  END LOOP;
  IF (SELECT count(*) FROM jsonb_object_keys(va)) <> array_length(keys, 1) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: extra keys in %', va;
  END IF;
  IF va->'moves' <> '[]'::jsonb
     OR (va->>'white_user_id')::uuid IS DISTINCT FROM pg_temp.b()
     OR (va->>'black_user_id')::uuid IS DISTINCT FROM pg_temp.a()
     OR (va->>'current_turn_user_id')::uuid IS DISTINCT FROM pg_temp.b()
     OR va->>'fen' IS DISTINCT FROM 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1'
     OR (va->>'ply')::int <> 0
     OR va->>'status' <> 'active'
     OR va->'last_move_at' <> 'null'::jsonb THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: payload %', va;
  END IF;

  -- The active game, through the lobby read: the same payload.
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_active_chess_session(pg_temp.rel());
  IF v IS DISTINCT FROM va THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: active read % differs from %', v, va;
  END IF;

  PERFORM pg_temp.act(pg_temp.c());
  v := public.get_chess_state(sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: stranger answered %', v;
  END IF;
  v := public.get_active_chess_session(pg_temp.rel());
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: stranger active read answered %', v;
  END IF;
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_chess_state(gen_random_uuid());
  IF pg_temp.code(v) IS DISTINCT FROM 'NOT_FOUND' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: random id answered %', v;
  END IF;
  PERFORM pg_temp.act(NULL);
  v := public.get_chess_state(sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'UNAUTHORIZED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: signed out answered %', v;
  END IF;
  RESET ROLE;

  -- No open game: {session_id: null}.
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_active_chess_session(pg_temp.rel());
  PERFORM pg_temp.act(NULL);
  IF v IS DISTINCT FROM '{"session_id": null}'::jsonb THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: no open game answered %', v;
  END IF;
END $$;

-- BLOCK member_cannot_write
DO $$
DECLARE sid uuid; n int; r public.game_sessions%ROWTYPE; r2 public.game_sessions%ROWTYPE; refused boolean;
BEGIN
  sid := pg_temp.game('c55-write-1');
  -- FIXTURE: two half-moves in (Decision 7: only Resign or a draw ends it now).
  UPDATE public.game_sessions SET chess_ply = 2 WHERE id = sid;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  PERFORM pg_temp.act(pg_temp.a());
  EXECUTE 'SET LOCAL ROLE authenticated';

  -- Review I1 / Review Focus 8: the generic member-callable game functions
  -- do not end or alter a chess game. (game_invite_decline is a known,
  -- accepted limit and is not called here.)
  PERFORM public.abandon_session_game(sid);
  refused := false;
  BEGIN
    PERFORM public.increment_skip_count(sid, pg_temp.a(), 'skips_used_a');
  EXCEPTION WHEN invalid_parameter_value THEN refused := true;
  END;
  IF NOT refused THEN
    RESET ROLE;
    RAISE EXCEPTION 'CONTRACT VIOLATED [member_cannot_write]: increment_skip_count wrote a chess game';
  END IF;
  PERFORM public.game_invite_accept(sid);
  PERFORM pg_temp.act(pg_temp.b());
  PERFORM public.abandon_session_game(sid);
  PERFORM public.game_invite_accept(sid);
  PERFORM pg_temp.act(pg_temp.a());

  refused := false;
  BEGIN
    UPDATE public.game_sessions
       SET chess_fen = 'x', status = 'completed', winner_user_id = pg_temp.a()
     WHERE id = sid;
    GET DIAGNOSTICS n = ROW_COUNT;
    IF n <> 0 THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [member_cannot_write]: a member UPDATE changed % rows', n;
    END IF;
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;

  refused := false;
  BEGIN
    INSERT INTO public.chess_moves(session_id, ply, user_id, uci, san, fen_after, position_key)
    VALUES (sid, 1, pg_temp.a(), 'e2e4', 'e4', 'x', 'x');
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [member_cannot_write]: a member inserted a move';
  END IF;

  refused := false;
  BEGIN
    PERFORM 1 FROM public.chess_moves;
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [member_cannot_write]: a member read chess_moves';
  END IF;

  refused := false;
  BEGIN
    INSERT INTO public.game_session_rounds(session_id, round_number)
    VALUES (sid, 1);
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [member_cannot_write]: a member inserted a round';
  END IF;
  RESET ROLE;

  SELECT * INTO r2 FROM public.game_sessions WHERE id = sid;
  IF to_jsonb(r2) IS DISTINCT FROM to_jsonb(r) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [member_cannot_write]: the row changed to %', to_jsonb(r2);
  END IF;

  -- With no open game, a member's own chess row is still refused.
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.a());
  EXECUTE 'SET LOCAL ROLE authenticated';
  refused := false;
  BEGIN
    INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type)
    VALUES (pg_temp.rel(), pg_temp.a(), 'chess');
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  RESET ROLE;
  PERFORM pg_temp.act(NULL);
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [member_cannot_write]: a member inserted a chess session';
  END IF;
END $$;

-- BLOCK invite_path
DO $$
DECLARE v jsonb; r public.game_sessions%ROWTYPE;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.a());
  v := public.game_invite_create(pg_temp.rel(), 'chess', 'c55-invite-1', 'connecting');
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' OR NOT v ? 'session_id' OR NOT v ? 'existing'
     OR (v->>'existing')::boolean IS DISTINCT FROM false THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [invite_path]: answered %', v;
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = (v->>'session_id')::uuid;
  IF r.game_type <> 'chess' OR r.status <> 'invited'
     OR r.chess_fen IS DISTINCT FROM public.chess_start_fen()
     OR r.chess_white_user_id IS DISTINCT FROM pg_temp.b() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [invite_path]: row is %', to_jsonb(r);
  END IF;
END $$;

-- BLOCK grants
DO $$
DECLARE f text;
BEGIN
  FOREACH f IN ARRAY ARRAY[
    'public.chess_start_fen()', 'public.chess_start_key()', 'public.chess_inactivity()',
    'public.chess_error(text)', 'public.chess_create_session(uuid,text)',
    'public.chess_accept_session(uuid)', 'public.chess_end_session(uuid,text)',
    'public.get_chess_state(uuid)', 'public.get_active_chess_session(uuid)',
    'public.expire_chess_for_relationship(uuid)', 'public.expire_chess_sessions()',
    'public.chess_session_starts()'] LOOP
    IF has_function_privilege('anon', f, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: anon may execute %', f;
    END IF;
  END LOOP;
  FOREACH f IN ARRAY ARRAY[
    'public.chess_error(text)', 'public.chess_create_session(uuid,text)',
    'public.chess_accept_session(uuid)', 'public.chess_end_session(uuid,text)',
    'public.get_chess_state(uuid)', 'public.get_active_chess_session(uuid)'] LOOP
    IF NOT has_function_privilege('authenticated', f, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: authenticated may not execute %', f;
    END IF;
  END LOOP;
  FOREACH f IN ARRAY ARRAY[
    'public.expire_chess_sessions()', 'public.expire_chess_for_relationship(uuid)',
    'public.chess_session_starts()'] LOOP
    IF has_function_privilege('authenticated', f, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: authenticated may execute %', f;
    END IF;
  END LOOP;
  IF NOT has_function_privilege('service_role', 'public.expire_chess_sessions()', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: service_role may not run the sweep';
  END IF;
  IF has_table_privilege('authenticated', 'public.chess_moves', 'SELECT')
     OR has_table_privilege('anon', 'public.chess_moves', 'SELECT')
     OR has_table_privilege('service_role', 'public.chess_moves', 'UPDATE')
     OR has_table_privilege('service_role', 'public.chess_moves', 'DELETE')
     OR NOT has_table_privilege('service_role', 'public.chess_moves', 'INSERT') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: chess_moves privileges are wrong';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM cron.job
                  WHERE jobname = 'expire-chess-sessions' AND schedule = '31 * * * *') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: the sweep is not scheduled';
  END IF;
END $$;

-- BLOCK others_untouched
DO $$
BEGIN
  IF NOT public.game_invite_type_allowed('snakes_and_ladders')
     OR NOT public.game_invite_type_allowed('word_hunt')
     OR NOT public.game_invite_type_allowed('chess')
     OR public.game_invite_type_allowed('nonsense') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [others_untouched]: game_invite_type_allowed changed';
  END IF;
  IF public.game_type_display_name('chess') <> 'Chess' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [others_untouched]: display name is %',
      public.game_type_display_name('chess');
  END IF;
END $$;

-- BLOCK lapse
DO $$
DECLARE sid uuid; v jsonb; r public.game_sessions%ROWTYPE;
BEGIN
  -- An invitation 49 hours old, swept by the job.
  sid := pg_temp.invite('c55-lapse-1');
  UPDATE public.game_sessions SET created_at = now() - interval '49 hours' WHERE id = sid;  -- FIXTURE
  PERFORM public.expire_chess_sessions();
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'abandoned' OR r.abandon_reason IS DISTINCT FROM 'invite_expired'
     OR r.abandoned_at IS NULL OR r.current_turn_user_id IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse]: old invitation is %, %', r.status, r.abandon_reason;
  END IF;

  -- The same, swept on the way past by the lobby read.
  sid := pg_temp.invite('c55-lapse-2');
  UPDATE public.game_sessions SET created_at = now() - interval '49 hours' WHERE id = sid;  -- FIXTURE
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_active_chess_session(pg_temp.rel());
  PERFORM pg_temp.act(NULL);
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF v IS DISTINCT FROM '{"session_id": null}'::jsonb
     OR r.status <> 'abandoned' OR r.abandon_reason IS DISTINCT FROM 'invite_expired' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse]: lazy sweep answered %, row %', v, r.status;
  END IF;

  -- The inviter's partner accepting a lapsed invitation: SESSION_EXPIRED.
  sid := pg_temp.invite('c55-lapse-3');
  UPDATE public.game_sessions SET created_at = now() - interval '49 hours' WHERE id = sid;  -- FIXTURE
  PERFORM pg_temp.act(pg_temp.b());
  v := public.chess_accept_session(sid);
  PERFORM pg_temp.act(NULL);
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED'
     OR r.status <> 'abandoned' OR r.abandon_reason IS DISTINCT FROM 'invite_expired' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse]: lapsed accept answered %, row %, %',
      v, r.status, r.abandon_reason;
  END IF;

  -- An active game with no move for 15 days.
  sid := pg_temp.game('c55-lapse-4');
  UPDATE public.game_sessions  -- FIXTURE
     SET started_at = now() - interval '15 days', created_at = now() - interval '15 days'
   WHERE id = sid;
  PERFORM public.expire_chess_sessions();
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'abandoned' OR r.abandon_reason IS DISTINCT FROM 'inactivity'
     OR r.current_turn_user_id IS NOT NULL OR r.chess_result IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse]: 15-day game is %, %', r.status, r.abandon_reason;
  END IF;

  -- 13 days: still in play.
  sid := pg_temp.game('c55-lapse-5');
  UPDATE public.game_sessions  -- FIXTURE
     SET started_at = now() - interval '13 days', created_at = now() - interval '13 days'
   WHERE id = sid;
  PERFORM public.expire_chess_sessions();
  IF (SELECT status FROM public.game_sessions WHERE id = sid) <> 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse]: 13-day game ended';
  END IF;

  -- Started 15 days ago, last move 13 days ago: the move counts.
  UPDATE public.game_sessions  -- FIXTURE
     SET started_at = now() - interval '15 days', chess_ply = 1
   WHERE id = sid;
  INSERT INTO public.chess_moves(session_id, ply, user_id, uci, san, fen_after, position_key, created_at)
  VALUES (sid, 1, pg_temp.a(), 'e2e4', 'e4',
          'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1',
          'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -',
          now() - interval '13 days');  -- FIXTURE
  PERFORM public.expire_chess_sessions();
  IF (SELECT status FROM public.game_sessions WHERE id = sid) <> 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse]: a move 13 days ago did not keep the game';
  END IF;
END $$;

-- BLOCK colours_swap
DO $$
DECLARE v jsonb; sid uuid; first_sid uuid; white_when_a uuid; refused boolean;
BEGIN
  -- FIXTURE: the first game (A invited, B accepted, so B White) completed;
  -- White won by resignation.
  first_sid := pg_temp.game('c55-colours-1');
  IF (SELECT chess_white_user_id FROM public.game_sessions WHERE id = first_sid)
       IS DISTINCT FROM pg_temp.b() THEN
    RAISE EXCEPTION 'fixture [colours_swap]: the first game''s White is not B';
  END IF;

  -- The result shape is enforced (a completed chess game has a result).
  refused := false;
  BEGIN
    UPDATE public.game_sessions SET status = 'completed', completed_at = now(),
           current_turn_user_id = NULL
     WHERE id = first_sid;
  EXCEPTION WHEN check_violation THEN refused := true;
  END;
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [colours_swap]: completed with no result was allowed';
  END IF;
  refused := false;
  BEGIN
    UPDATE public.game_sessions SET status = 'completed', completed_at = now(),
           chess_result = 'draw', chess_result_reason = 'agreement',
           winner_user_id = pg_temp.a(), current_turn_user_id = NULL
     WHERE id = first_sid;
  EXCEPTION WHEN check_violation THEN refused := true;
  END;
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [colours_swap]: a draw with a winner was allowed';
  END IF;

  UPDATE public.game_sessions
     SET status = 'completed', completed_at = now(), current_turn_user_id = NULL,
         chess_result = 'white', chess_result_reason = 'resignation',
         winner_user_id = pg_temp.b()
   WHERE id = first_sid;
  UPDATE public.game_sessions SET created_at = created_at - interval '2 hours'
   WHERE relationship_id = pg_temp.rel() AND created_at > now() - interval '1 hour';

  -- Whoever accepts is White, every game, whatever the last game was
  -- (Decision 6, 20270113100830). A invites (undone afterwards): B
  -- accepts, so B is White.
  BEGIN
    PERFORM pg_temp.act(pg_temp.a());
    v := public.chess_create_session(pg_temp.rel(), 'c55-colours-a');
    PERFORM pg_temp.act(NULL);
    IF v ? 'error' THEN RAISE EXCEPTION 'CONTRACT VIOLATED [colours_swap]: A create %', v; END IF;
    white_when_a := (SELECT chess_white_user_id FROM public.game_sessions
                      WHERE id = (v->>'session_id')::uuid);
    RAISE EXCEPTION USING ERRCODE = 'CH001';
  EXCEPTION WHEN SQLSTATE 'CH001' THEN NULL;
  END;
  IF white_when_a IS DISTINCT FROM pg_temp.b() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [colours_swap]: A invited, White is %', white_when_a;
  END IF;

  -- B invites instead: A accepts, so A is White, though A was White last
  -- time too. The colours follow who accepts, not the history.
  PERFORM pg_temp.act(pg_temp.b());
  v := public.chess_create_session(pg_temp.rel(), 'c55-colours-b');
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN RAISE EXCEPTION 'CONTRACT VIOLATED [colours_swap]: B create %', v; END IF;
  sid := (v->>'session_id')::uuid;
  IF (SELECT chess_white_user_id FROM public.game_sessions WHERE id = sid)
       IS DISTINCT FROM pg_temp.a() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [colours_swap]: B invited, White is %',
      (SELECT chess_white_user_id FROM public.game_sessions WHERE id = sid);
  END IF;

  -- FIXTURE: that game abandoned. A invites the next: B accepts, B White.
  sid := pg_temp.invite('c55-colours-c');
  IF (SELECT chess_white_user_id FROM public.game_sessions WHERE id = sid)
       IS DISTINCT FROM pg_temp.b() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [colours_swap]: after an abandoned game, White is %',
      (SELECT chess_white_user_id FROM public.game_sessions WHERE id = sid);
  END IF;

  -- The state names Black as the other member.
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_chess_state(sid);
  PERFORM pg_temp.act(NULL);
  IF (v->>'white_user_id')::uuid IS DISTINCT FROM pg_temp.b()
     OR (v->>'black_user_id')::uuid IS DISTINCT FROM pg_temp.a() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [colours_swap]: state colours %', v;
  END IF;
  INSERT INTO ctx VALUES ('swap', sid);
END $$;

-- BLOCK couple_leaves
-- The couple pauses with a game in play: abandon_session_games_on_relationship_
-- change (not touched) ends it, with no result.
DO $$
DECLARE sid uuid := (SELECT val FROM ctx WHERE key = 'swap'); v jsonb; r public.game_sessions%ROWTYPE;
BEGIN
  -- A invited (pg_temp.invite); B accepts, and B is White this time.
  PERFORM pg_temp.act(pg_temp.b());
  v := public.chess_accept_session(sid);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'active' THEN
    RAISE EXCEPTION 'fixture [couple_leaves]: accept %', v;
  END IF;
  IF (SELECT current_turn_user_id FROM public.game_sessions WHERE id = sid)
       IS DISTINCT FROM pg_temp.b() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [couple_leaves]: White (B) does not move first';
  END IF;
  UPDATE public.relationships SET status = 'paused' WHERE id = pg_temp.rel();  -- FIXTURE
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'abandoned' OR r.current_turn_user_id IS NOT NULL
     OR r.chess_result IS NOT NULL OR r.winner_user_id IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [couple_leaves]: row is %, turn %, result %',
      r.status, r.current_turn_user_id, r.chess_result;
  END IF;
END $$;

-- BLOCK closed_chapter
-- Control: a paused couple's chat is open, so the game is still read. Then
-- the chapter ends and its 30-day read window passes (relationship_chat_
-- open_for): the member is answered as a stranger.
DO $$
DECLARE sid uuid := (SELECT val FROM ctx WHERE key = 'swap'); v jsonb;
BEGIN
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_chess_state(sid);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' OR v->>'status' <> 'abandoned' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [closed_chapter]: control read answered %', v;
  END IF;
  UPDATE public.relationships  -- FIXTURE
     SET status = 'ended', ended_at = now() - interval '31 days'
   WHERE id = pg_temp.rel();
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_chess_state(sid);
  PERFORM pg_temp.act(NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [closed_chapter]: A answered %', v;
  END IF;
END $$;

DO $$ BEGIN RAISE NOTICE 'chess_sessions_contracts: all held'; END $$;
ROLLBACK;
