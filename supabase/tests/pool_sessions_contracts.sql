-- Pool (8-ball), the server referee, part 1: the schema, the session's life
-- (create, accept, end, lapse), the reads and the recording trim.
--
-- These contracts pin 20270113100900_pool_schema_and_sessions.sql, block for
-- block as chess_sessions_contracts.sql.
--
-- Run on attune_spec3a only. BEGIN; ... ROLLBACK;. Callers are set through
-- request.jwt.claims (pg_temp.act). Writes that are not product paths say
-- FIXTURE and are made with no caller, as the table owner. Each RAISE names
-- its block.
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000b8801'),
  ('00000000-0000-0000-0000-0000000b8802'),
  ('00000000-0000-0000-0000-0000000b8803') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-0000000b8801', '+15554568801', 'PoolA'),
  ('00000000-0000-0000-0000-0000000b8802', '+15554568802', 'PoolB'),
  ('00000000-0000-0000-0000-0000000b8803', '+15554568803', 'PoolC')
  ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000b88e1',
        '00000000-0000-0000-0000-0000000b8801',
        '00000000-0000-0000-0000-0000000b8802', 'active')
ON CONFLICT (id) DO NOTHING;

CREATE FUNCTION pg_temp.a() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000b8801'::uuid $$;
CREATE FUNCTION pg_temp.b() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000b8802'::uuid $$;
CREATE FUNCTION pg_temp.c() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000b8803'::uuid $$;
CREATE FUNCTION pg_temp.rel() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000b88e1'::uuid $$;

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

-- A creates a pool invitation with p_key (after fresh()).
CREATE FUNCTION pg_temp.invite(p_key text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.a());
  v := public.pool_create_session(pg_temp.rel(), p_key);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: create: %', v; END IF;
  RETURN (v->>'session_id')::uuid;
END $$;

-- A invites, B accepts: an active game at shot 0, B to break.
CREATE FUNCTION pg_temp.game(p_key text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v jsonb; sid uuid;
BEGIN
  sid := pg_temp.invite(p_key);
  PERFORM pg_temp.act(pg_temp.b());
  v := public.pool_accept_session(sid);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: accept: %', v; END IF;
  RETURN sid;
END $$;

-- FIXTURE: shot rows 1..n for [sid], made [p_age] ago, the head at shot n.
CREATE FUNCTION pg_temp.shots(sid uuid, n int, p_age interval) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO public.pool_shots(session_id, shot_no, user_id, input, rec, rec_sha256,
                                balls_before, balls_after, verdict, created_at)
  SELECT sid, i, CASE WHEN i % 2 = 1 THEN pg_temp.b() ELSE pg_temp.a() END,
         '{"place": null, "aim": [0, 1], "power": 500, "spin": [0, 0], "call": null}'::jsonb,
         'UDgBAQAAAAAA', md5(i::text), public.pool_rack(), public.pool_rack(),
         '{"fouls": [], "first_contact": 1, "pocketed": [], "assigned": null,
           "eight_spotted": false, "turn": "other", "result": null, "reason": null}'::jsonb,
         now() - p_age - (n - i) * interval '1 minute'
    FROM generate_series(1, n) AS i;
  UPDATE public.game_sessions SET pool_shot_no = n, pool_phase = 'open', pool_ball_in_hand = false
   WHERE id = sid;
END $$;

CREATE TEMP TABLE ctx(key text PRIMARY KEY, val uuid) ON COMMIT DROP;
GRANT ALL ON ctx TO authenticated;

-- BLOCK create
DO $$
DECLARE v jsonb; sid uuid; r public.game_sessions%ROWTYPE;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.a());
  v := public.pool_create_session(pg_temp.rel(), 'b88-create-1');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM false OR v->>'session_id' IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: A create answered %', v;
  END IF;
  sid := (v->>'session_id')::uuid;
  INSERT INTO ctx VALUES ('create', sid);
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.game_type <> 'pool' OR r.status <> 'invited'
     OR r.pool_phase IS DISTINCT FROM 'break'
     OR r.pool_ball_in_hand IS DISTINCT FROM true
     OR r.pool_balls IS DISTINCT FROM public.pool_rack()
     OR jsonb_array_length(r.pool_balls) <> 15
     OR r.pool_shot_no <> 0
     OR r.pool_breaker_user_id IS DISTINCT FROM pg_temp.b()
     OR r.pool_solids_user_id IS NOT NULL
     OR r.initiator_id IS DISTINCT FROM pg_temp.a() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: row is %', to_jsonb(r);
  END IF;
  -- Spec §3.1: apex on the foot spot, rows 1 / 10 2 / 3 8 11 / 12 4 13 5 /
  -- 6 14 7 15 9, row pitch 990 u, ball pitch 1144 u, no cue ball; in id
  -- order, as PoolTable.rack() (lib/features/games/pool/engine/pool_table.dart).
  IF public.pool_rack() IS DISTINCT FROM
       '[[1,0,9906],[2,572,10896],[3,-1144,11886],[4,-572,12876],[5,1716,12876],[6,-2288,13866],[7,0,13866],[8,0,11886],[9,2288,13866],[10,-572,10896],[11,1144,11886],[12,-1716,12876],[13,572,12876],[14,-1144,13866],[15,1144,13866]]'::jsonb
     OR public.pool_inactivity() <> interval '14 days'
     OR public.pool_shot_limit() <> 200 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: constants changed: %', public.pool_rack();
  END IF;

  v := public.pool_create_session(pg_temp.rel(), 'b88-create-1');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true
     OR (v->>'session_id')::uuid IS DISTINCT FROM sid THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: same key answered %', v;
  END IF;
  IF (SELECT count(*) FROM public.game_sessions
       WHERE relationship_id = pg_temp.rel() AND game_type = 'pool'
         AND status IN ('invited', 'active')) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: more than one open pool game';
  END IF;

  PERFORM pg_temp.act(pg_temp.b());
  v := public.pool_create_session(pg_temp.rel(), 'b88-create-b');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true
     OR (v->>'session_id')::uuid IS DISTINCT FROM sid THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: B meanwhile answered %', v;
  END IF;

  PERFORM pg_temp.act(pg_temp.c());
  v := public.pool_create_session(pg_temp.rel(), 'b88-create-c');
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: stranger answered %', v;
  END IF;

  PERFORM pg_temp.act(pg_temp.a());
  v := public.pool_create_session(pg_temp.rel(), '');
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: empty key answered %', v;
  END IF;
  v := public.pool_create_session(pg_temp.rel(), repeat('k', 201));
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [create]: long key answered %', v;
  END IF;
  PERFORM pg_temp.act(NULL);
  v := public.pool_create_session(pg_temp.rel(), 'b88-create-x');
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
  v := public.pool_accept_session(sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: inviter accepting answered %', v;
  END IF;
  PERFORM pg_temp.act(pg_temp.c());
  v := public.pool_accept_session(sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: stranger accepting answered %', v;
  END IF;
  PERFORM pg_temp.act(pg_temp.b());
  v := public.pool_accept_session(sid);
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM false THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: B accepting answered %', v;
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'active' OR r.current_turn_user_id IS DISTINCT FROM pg_temp.b()
     OR r.current_turn_user_id IS DISTINCT FROM r.pool_breaker_user_id
     OR r.started_at IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: row is status %, turn %, started %',
      r.status, r.current_turn_user_id, r.started_at;
  END IF;
  v := public.pool_accept_session(sid);
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: B again answered %', v;
  END IF;
  v := public.pool_accept_session(gen_random_uuid());
  IF pg_temp.code(v) IS DISTINCT FROM 'NOT_FOUND' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: random id answered %', v;
  END IF;
  PERFORM pg_temp.act(NULL);
  v := public.pool_accept_session(sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'UNAUTHORIZED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [accept]: signed out answered %', v;
  END IF;
END $$;

-- BLOCK generic_accept
DO $$
DECLARE v jsonb; sid uuid; r public.game_sessions%ROWTYPE;
BEGIN
  sid := pg_temp.invite('b88-generic-1');
  PERFORM pg_temp.act(pg_temp.b());
  v := public.game_invite_accept(sid);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [generic_accept]: answered %', v;
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'active' OR r.pool_breaker_user_id IS NULL
     OR r.current_turn_user_id IS DISTINCT FROM r.pool_breaker_user_id
     OR r.started_at IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [generic_accept]: status %, breaker %, turn %',
      r.status, r.pool_breaker_user_id, r.current_turn_user_id;
  END IF;

  -- A lapsed invitation through the generic accept: SESSION_EXPIRED,
  -- abandoned 'invite_expired', never started.
  sid := pg_temp.invite('b88-generic-2');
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

  -- An archived chat: SESSION_EXPIRED, not started (the relationship
  -- trigger held off inside a savepoint, so the accept's own check is tested).
  sid := pg_temp.invite('b88-generic-3');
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

-- BLOCK breaker_is_invitee
DO $$
DECLARE v jsonb; sid uuid;
BEGIN
  -- A invites: B breaks (A's own invitation, made by pg_temp.invite).
  sid := pg_temp.invite('b88-breaker-a');
  IF (SELECT pool_breaker_user_id FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM pg_temp.b() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [breaker_is_invitee]: A invited, breaker is %',
      (SELECT pool_breaker_user_id FROM public.game_sessions WHERE id = sid);
  END IF;
  -- B invites: A breaks.
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.b());
  v := public.pool_create_session(pg_temp.rel(), 'b88-breaker-b');
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN RAISE EXCEPTION 'CONTRACT VIOLATED [breaker_is_invitee]: B create %', v; END IF;
  sid := (v->>'session_id')::uuid;
  IF (SELECT pool_breaker_user_id FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM pg_temp.a() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [breaker_is_invitee]: B invited, breaker is %',
      (SELECT pool_breaker_user_id FROM public.game_sessions WHERE id = sid);
  END IF;
  PERFORM pg_temp.act(pg_temp.a());
  v := public.pool_accept_session(sid);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' OR (SELECT current_turn_user_id FROM public.game_sessions WHERE id = sid)
       IS DISTINCT FROM pg_temp.a() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [breaker_is_invitee]: A accepted, turn is %',
      (SELECT current_turn_user_id FROM public.game_sessions WHERE id = sid);
  END IF;
END $$;

-- BLOCK end
DO $$
DECLARE v jsonb; sid uuid; r public.game_sessions%ROWTYPE; r2 public.game_sessions%ROWTYPE;
BEGIN
  -- An invitation, cancelled by the inviter.
  sid := pg_temp.invite('b88-end-1');
  PERFORM pg_temp.act(pg_temp.a());
  v := public.pool_end_session(sid, 'invited');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM false THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: cancel answered %', v;
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'abandoned' OR r.abandon_reason IS DISTINCT FROM 'user_initiated'
     OR r.abandoned_at IS NULL OR r.current_turn_user_id IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: cancelled row is %, %', r.status, r.abandon_reason;
  END IF;
  v := public.pool_end_session(sid, 'invited');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: cancel again answered %', v;
  END IF;
  PERFORM pg_temp.act(pg_temp.c());
  v := public.pool_end_session(sid, 'invited');
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: stranger answered %', v;
  END IF;

  -- An active game at shot 0 can be ended.
  sid := pg_temp.game('b88-end-2');
  PERFORM pg_temp.act(pg_temp.b());
  v := public.pool_end_session(sid, 'active');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM false
     OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'abandoned' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: shot 0 end answered %', v;
  END IF;

  -- And at shot 1.
  sid := pg_temp.game('b88-end-3');
  UPDATE public.game_sessions SET pool_shot_no = 1 WHERE id = sid;  -- FIXTURE
  PERFORM pg_temp.act(pg_temp.a());
  v := public.pool_end_session(sid, 'active');
  IF v ? 'error' OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'abandoned' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: shot 1 end answered %', v;
  END IF;

  -- Two shots in: resign instead.
  sid := pg_temp.game('b88-end-4');
  UPDATE public.game_sessions SET pool_shot_no = 2 WHERE id = sid;  -- FIXTURE
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  PERFORM pg_temp.act(pg_temp.a());
  v := public.pool_end_session(sid, 'active');
  IF pg_temp.code(v) IS DISTINCT FROM 'RESIGN_INSTEAD' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: shot 2 end answered %', v;
  END IF;
  SELECT * INTO r2 FROM public.game_sessions WHERE id = sid;
  IF to_jsonb(r2) IS DISTINCT FROM to_jsonb(r) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: RESIGN_INSTEAD wrote %', to_jsonb(r2);
  END IF;

  v := public.pool_end_session(sid, 'invited');
  IF pg_temp.code(v) IS DISTINCT FROM 'STATE_CHANGED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: invited on active answered %', v;
  END IF;
  v := public.pool_end_session(sid, 'bogus');
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [end]: bogus answered %', v;
  END IF;
  v := public.pool_end_session(gen_random_uuid(), 'active');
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
    'initiator_id', 'user_a', 'user_b', 'breaker_user_id', 'phase', 'solids_user_id',
    'stripes_user_id', 'ball_in_hand', 'balls', 'shot_no', 'current_turn_user_id',
    'result_reason', 'winner_user_id', 'created_at', 'started_at', 'completed_at',
    'last_shot_at', 'shots'];
BEGIN
  sid := pg_temp.game('b88-state-1');
  INSERT INTO ctx VALUES ('state', sid);
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM pg_temp.act(pg_temp.a());
  va := public.get_pool_state(sid);
  PERFORM pg_temp.act(pg_temp.b());
  vb := public.get_pool_state(sid, 0);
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
  IF va->'shots' <> '[]'::jsonb
     OR (va->>'breaker_user_id')::uuid IS DISTINCT FROM pg_temp.b()
     OR (va->>'current_turn_user_id')::uuid IS DISTINCT FROM pg_temp.b()
     OR va->>'phase' IS DISTINCT FROM 'break'
     OR (va->>'ball_in_hand')::boolean IS DISTINCT FROM true
     OR jsonb_array_length(va->'balls') <> 15
     OR va->'solids_user_id' <> 'null'::jsonb
     OR va->'stripes_user_id' <> 'null'::jsonb
     OR (va->>'shot_no')::int <> 0
     OR va->>'status' <> 'active'
     OR va->'last_shot_at' <> 'null'::jsonb THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: payload %', va;
  END IF;

  -- The active game, through the lobby read: the same payload.
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_active_pool_session(pg_temp.rel());
  IF v IS DISTINCT FROM va THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: active read % differs from %', v, va;
  END IF;

  PERFORM pg_temp.act(pg_temp.c());
  v := public.get_pool_state(sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: stranger answered %', v;
  END IF;
  v := public.get_active_pool_session(pg_temp.rel());
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: stranger active read answered %', v;
  END IF;
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_pool_state(gen_random_uuid());
  IF pg_temp.code(v) IS DISTINCT FROM 'NOT_FOUND' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: random id answered %', v;
  END IF;
  PERFORM pg_temp.act(NULL);
  v := public.get_pool_state(sid);
  IF pg_temp.code(v) IS DISTINCT FROM 'UNAUTHORIZED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: signed out answered %', v;
  END IF;
  RESET ROLE;

  -- Solids set: stripes is the other member.
  UPDATE public.game_sessions SET pool_solids_user_id = pg_temp.b(), pool_phase = 'groups' WHERE id = sid;  -- FIXTURE
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_pool_state(sid);
  PERFORM pg_temp.act(NULL);
  IF (v->>'solids_user_id')::uuid IS DISTINCT FROM pg_temp.b()
     OR (v->>'stripes_user_id')::uuid IS DISTINCT FROM pg_temp.a() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: groups %', v;
  END IF;

  -- No open game: {session_id: null}.
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_active_pool_session(pg_temp.rel());
  PERFORM pg_temp.act(NULL);
  IF v IS DISTINCT FROM '{"session_id": null}'::jsonb THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state]: no open game answered %', v;
  END IF;
END $$;

-- BLOCK state_after
DO $$
DECLARE sid uuid; v jsonb; s jsonb; k text;
BEGIN
  sid := pg_temp.game('b88-state-after');
  PERFORM pg_temp.shots(sid, 14, interval '0');  -- FIXTURE
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_pool_state(sid, 0);
  IF jsonb_array_length(v->'shots') <> 12
     OR (v->'shots'->0->>'shot_no')::int <> 3
     OR (v->'shots'->11->>'shot_no')::int <> 14
     OR (v->>'shot_no')::int <> 14
     OR v->'last_shot_at' = 'null'::jsonb THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state_after]: after 0 answered % shots from %, head %',
      jsonb_array_length(v->'shots'), v->'shots'->0->'shot_no', v->'shot_no';
  END IF;
  s := v->'shots'->0;
  FOREACH k IN ARRAY ARRAY['shot_no', 'user_id', 'input', 'rec', 'balls_before', 'balls_after', 'verdict'] LOOP
    IF NOT s ? k THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [state_after]: shot key % missing from %', k, s;
    END IF;
  END LOOP;
  IF (SELECT count(*) FROM jsonb_object_keys(s)) <> 7 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state_after]: extra shot keys in %', s;
  END IF;
  v := public.get_pool_state(sid, 13);
  IF jsonb_array_length(v->'shots') <> 1 OR (v->'shots'->0->>'shot_no')::int <> 14 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state_after]: after 13 answered %', v->'shots';
  END IF;
  v := public.get_pool_state(sid, 14);
  IF v->'shots' <> '[]'::jsonb THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state_after]: after 14 answered %', v->'shots';
  END IF;
  v := public.get_pool_state(sid, -1);
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state_after]: after -1 answered %', v;
  END IF;
  v := public.get_pool_state(sid, NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [state_after]: after NULL answered %', v;
  END IF;
  PERFORM pg_temp.act(NULL);
END $$;

-- BLOCK member_cannot_write
DO $$
DECLARE sid uuid; n int; r public.game_sessions%ROWTYPE; r2 public.game_sessions%ROWTYPE; refused boolean;
BEGIN
  sid := pg_temp.game('b88-write-1');
  UPDATE public.game_sessions SET pool_shot_no = 2 WHERE id = sid;  -- FIXTURE: two shots in
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  PERFORM pg_temp.act(pg_temp.a());
  EXECUTE 'SET LOCAL ROLE authenticated';

  -- The generic member-callable game functions do not end or alter a pool game.
  PERFORM public.abandon_session_game(sid);
  refused := false;
  BEGIN
    PERFORM public.increment_skip_count(sid, pg_temp.a(), 'skips_used_a');
  EXCEPTION WHEN invalid_parameter_value THEN refused := true;
  END;
  IF NOT refused THEN
    RESET ROLE;
    RAISE EXCEPTION 'CONTRACT VIOLATED [member_cannot_write]: increment_skip_count wrote a pool game';
  END IF;
  PERFORM public.game_invite_accept(sid);
  PERFORM pg_temp.act(pg_temp.b());
  PERFORM public.abandon_session_game(sid);
  PERFORM public.game_invite_accept(sid);
  PERFORM pg_temp.act(pg_temp.a());

  BEGIN
    UPDATE public.game_sessions
       SET pool_balls = '[]'::jsonb, status = 'completed', winner_user_id = pg_temp.a()
     WHERE id = sid;
    GET DIAGNOSTICS n = ROW_COUNT;
    IF n <> 0 THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [member_cannot_write]: a member UPDATE changed % rows', n;
    END IF;
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;

  refused := false;
  BEGIN
    INSERT INTO public.pool_shots(session_id, shot_no, user_id, input, rec_sha256,
                                  balls_before, balls_after, verdict)
    VALUES (sid, 3, pg_temp.a(), '{}', 'x', '[]', '[]', '{}');
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [member_cannot_write]: a member inserted a shot';
  END IF;

  refused := false;
  BEGIN
    PERFORM 1 FROM public.pool_shots;
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [member_cannot_write]: a member read pool_shots';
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

  -- With no open game, a member's own pool row is still refused.
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.a());
  EXECUTE 'SET LOCAL ROLE authenticated';
  refused := false;
  BEGIN
    INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type)
    VALUES (pg_temp.rel(), pg_temp.a(), 'pool');
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  RESET ROLE;
  PERFORM pg_temp.act(NULL);
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [member_cannot_write]: a member inserted a pool session';
  END IF;
END $$;

-- BLOCK invite_path
DO $$
DECLARE v jsonb; r public.game_sessions%ROWTYPE;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.a());
  v := public.game_invite_create(pg_temp.rel(), 'pool', 'b88-invite-1', 'connecting');
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' OR NOT v ? 'session_id' OR NOT v ? 'existing'
     OR (v->>'existing')::boolean IS DISTINCT FROM false THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [invite_path]: answered %', v;
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = (v->>'session_id')::uuid;
  IF r.game_type <> 'pool' OR r.status <> 'invited'
     OR r.pool_balls IS DISTINCT FROM public.pool_rack()
     OR r.pool_phase IS DISTINCT FROM 'break'
     OR r.pool_breaker_user_id IS DISTINCT FROM pg_temp.b() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [invite_path]: row is %', to_jsonb(r);
  END IF;
END $$;

-- BLOCK grants
DO $$
DECLARE f text;
BEGIN
  FOREACH f IN ARRAY ARRAY[
    'public.pool_rack()', 'public.pool_inactivity()', 'public.pool_shot_limit()',
    'public.pool_error(text)', 'public.pool_create_session(uuid,text)',
    'public.pool_accept_session(uuid)', 'public.pool_end_session(uuid,text)',
    'public.get_pool_state(uuid,integer)', 'public.get_active_pool_session(uuid)',
    'public.expire_pool_for_relationship(uuid)', 'public.expire_pool_sessions()',
    'public.pool_session_starts()'] LOOP
    IF has_function_privilege('anon', f, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: anon may execute %', f;
    END IF;
  END LOOP;
  FOREACH f IN ARRAY ARRAY[
    'public.pool_error(text)', 'public.pool_create_session(uuid,text)',
    'public.pool_accept_session(uuid)', 'public.pool_end_session(uuid,text)',
    'public.get_pool_state(uuid,integer)', 'public.get_active_pool_session(uuid)'] LOOP
    IF NOT has_function_privilege('authenticated', f, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: authenticated may not execute %', f;
    END IF;
  END LOOP;
  FOREACH f IN ARRAY ARRAY[
    'public.pool_rack()', 'public.pool_inactivity()', 'public.pool_shot_limit()',
    'public.expire_pool_sessions()', 'public.expire_pool_for_relationship(uuid)',
    'public.pool_session_starts()'] LOOP
    IF has_function_privilege('authenticated', f, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: authenticated may execute %', f;
    END IF;
  END LOOP;
  IF NOT has_function_privilege('service_role', 'public.expire_pool_sessions()', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: service_role may not run the sweep';
  END IF;
  IF has_table_privilege('authenticated', 'public.pool_shots', 'SELECT')
     OR has_table_privilege('authenticated', 'public.pool_shots', 'INSERT')
     OR has_table_privilege('anon', 'public.pool_shots', 'SELECT')
     OR has_table_privilege('service_role', 'public.pool_shots', 'UPDATE')
     OR has_table_privilege('service_role', 'public.pool_shots', 'DELETE')
     OR NOT has_table_privilege('service_role', 'public.pool_shots', 'SELECT')
     OR NOT has_table_privilege('service_role', 'public.pool_shots', 'INSERT') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: pool_shots privileges are wrong';
  END IF;
  IF NOT (SELECT relrowsecurity FROM pg_class WHERE oid = 'public.pool_shots'::regclass)
     OR EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'pool_shots') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: pool_shots must have RLS on and no policy';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM cron.job
                  WHERE jobname = 'expire-pool-sessions' AND schedule = '37 * * * *') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: the sweep is not scheduled';
  END IF;
END $$;

-- BLOCK others_untouched
DO $$
BEGIN
  IF NOT public.game_invite_type_allowed('snakes_and_ladders')
     OR NOT public.game_invite_type_allowed('word_hunt')
     OR NOT public.game_invite_type_allowed('chess')
     OR NOT public.game_invite_type_allowed('pool')
     OR public.game_invite_type_allowed('nonsense') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [others_untouched]: game_invite_type_allowed changed';
  END IF;
  IF public.game_type_display_name('pool') <> 'Pool' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [others_untouched]: display name is %',
      public.game_type_display_name('pool');
  END IF;
END $$;

-- BLOCK result_shape
DO $$
DECLARE sid uuid; refused boolean;
BEGIN
  sid := pg_temp.game('b88-shape-1');
  refused := false;
  BEGIN
    UPDATE public.game_sessions SET status = 'completed', completed_at = now(),
           current_turn_user_id = NULL
     WHERE id = sid;  -- FIXTURE
  EXCEPTION WHEN check_violation THEN refused := true;
  END;
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [result_shape]: completed with no reason was allowed';
  END IF;
  refused := false;
  BEGIN
    UPDATE public.game_sessions SET status = 'completed', completed_at = now(),
           pool_result_reason = 'eight_ball', current_turn_user_id = NULL
     WHERE id = sid;  -- FIXTURE
  EXCEPTION WHEN check_violation THEN refused := true;
  END;
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [result_shape]: a win with no winner was allowed';
  END IF;
  refused := false;
  BEGIN
    UPDATE public.game_sessions SET pool_phase = 'nonsense' WHERE id = sid;  -- FIXTURE
  EXCEPTION WHEN check_violation THEN refused := true;
  END;
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [result_shape]: an unknown phase was allowed';
  END IF;
END $$;

-- BLOCK lapse
DO $$
DECLARE sid uuid; v jsonb; r public.game_sessions%ROWTYPE;
BEGIN
  -- An invitation 49 hours old, swept by the job.
  sid := pg_temp.invite('b88-lapse-1');
  UPDATE public.game_sessions SET created_at = now() - interval '49 hours' WHERE id = sid;  -- FIXTURE
  PERFORM public.expire_pool_sessions();
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'abandoned' OR r.abandon_reason IS DISTINCT FROM 'invite_expired'
     OR r.abandoned_at IS NULL OR r.current_turn_user_id IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse]: old invitation is %, %', r.status, r.abandon_reason;
  END IF;

  -- The same, swept on the way past by the lobby read.
  sid := pg_temp.invite('b88-lapse-2');
  UPDATE public.game_sessions SET created_at = now() - interval '49 hours' WHERE id = sid;  -- FIXTURE
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_active_pool_session(pg_temp.rel());
  PERFORM pg_temp.act(NULL);
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF v IS DISTINCT FROM '{"session_id": null}'::jsonb
     OR r.status <> 'abandoned' OR r.abandon_reason IS DISTINCT FROM 'invite_expired' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse]: lazy sweep answered %, row %', v, r.status;
  END IF;

  -- Accepting a lapsed invitation: SESSION_EXPIRED.
  sid := pg_temp.invite('b88-lapse-3');
  UPDATE public.game_sessions SET created_at = now() - interval '49 hours' WHERE id = sid;  -- FIXTURE
  PERFORM pg_temp.act(pg_temp.b());
  v := public.pool_accept_session(sid);
  PERFORM pg_temp.act(NULL);
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED'
     OR r.status <> 'abandoned' OR r.abandon_reason IS DISTINCT FROM 'invite_expired' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse]: lapsed accept answered %, row %, %',
      v, r.status, r.abandon_reason;
  END IF;

  -- An active game with no shot for 15 days.
  sid := pg_temp.game('b88-lapse-4');
  UPDATE public.game_sessions  -- FIXTURE
     SET started_at = now() - interval '15 days', created_at = now() - interval '15 days'
   WHERE id = sid;
  PERFORM public.expire_pool_sessions();
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'abandoned' OR r.abandon_reason IS DISTINCT FROM 'inactivity'
     OR r.current_turn_user_id IS NOT NULL OR r.winner_user_id IS NOT NULL
     OR r.pool_result_reason IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse]: 15-day game is %, %', r.status, r.abandon_reason;
  END IF;

  -- 13 days: still in play.
  sid := pg_temp.game('b88-lapse-5');
  UPDATE public.game_sessions  -- FIXTURE
     SET started_at = now() - interval '13 days', created_at = now() - interval '13 days'
   WHERE id = sid;
  PERFORM public.expire_pool_sessions();
  IF (SELECT status FROM public.game_sessions WHERE id = sid) <> 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse]: 13-day game ended';
  END IF;

  -- Started 15 days ago, last shot 13 days ago: the shot counts.
  UPDATE public.game_sessions SET started_at = now() - interval '15 days' WHERE id = sid;  -- FIXTURE
  PERFORM pg_temp.shots(sid, 1, interval '13 days');  -- FIXTURE
  PERFORM public.expire_pool_sessions();
  IF (SELECT status FROM public.game_sessions WHERE id = sid) <> 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse]: a shot 13 days ago did not keep the game';
  END IF;
END $$;

-- BLOCK recording_trim
-- The hourly sweep drops the recordings of games that ended more than 7
-- days ago; the rest of each shot (verdict, tables) stays.
DO $$
DECLARE old_sid uuid; new_sid uuid; live_sid uuid;
BEGIN
  old_sid := pg_temp.game('b88-trim-old');
  PERFORM pg_temp.shots(old_sid, 3, interval '9 days');  -- FIXTURE
  UPDATE public.game_sessions  -- FIXTURE: completed 8 days ago
     SET status = 'completed', completed_at = now() - interval '8 days',
         pool_result_reason = 'eight_ball', winner_user_id = pg_temp.a(), current_turn_user_id = NULL
   WHERE id = old_sid;
  new_sid := pg_temp.game('b88-trim-new');
  PERFORM pg_temp.shots(new_sid, 3, interval '7 days');  -- FIXTURE
  UPDATE public.game_sessions  -- FIXTURE: completed 6 days ago
     SET status = 'completed', completed_at = now() - interval '6 days',
         pool_result_reason = 'shot_limit', current_turn_user_id = NULL
   WHERE id = new_sid;
  live_sid := pg_temp.game('b88-trim-live');
  PERFORM pg_temp.shots(live_sid, 2, interval '0');  -- FIXTURE

  PERFORM public.expire_pool_sessions();

  IF EXISTS (SELECT 1 FROM public.pool_shots WHERE session_id = old_sid AND rec IS NOT NULL)
     OR (SELECT count(*) FROM public.pool_shots WHERE session_id = old_sid AND verdict IS NOT NULL) <> 3 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [recording_trim]: an 8-day-old game kept its recordings';
  END IF;
  IF EXISTS (SELECT 1 FROM public.pool_shots WHERE session_id = new_sid AND rec IS NULL)
     OR EXISTS (SELECT 1 FROM public.pool_shots WHERE session_id = live_sid AND rec IS NULL) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [recording_trim]: a recent or live game lost its recordings';
  END IF;
END $$;

-- BLOCK couple_leaves
-- The couple pauses with a game in play: abandon_session_games_on_relationship_
-- change (not touched) ends it, with no result.
DO $$
DECLARE sid uuid; r public.game_sessions%ROWTYPE;
BEGIN
  sid := pg_temp.game('b88-leaves');
  INSERT INTO ctx VALUES ('leaves', sid);
  UPDATE public.relationships SET status = 'paused' WHERE id = pg_temp.rel();  -- FIXTURE
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.status <> 'abandoned' OR r.current_turn_user_id IS NOT NULL
     OR r.pool_result_reason IS NOT NULL OR r.winner_user_id IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [couple_leaves]: row is %, turn %, reason %',
      r.status, r.current_turn_user_id, r.pool_result_reason;
  END IF;
END $$;

-- BLOCK closed_chapter
-- Control: a paused couple's chat is open, so the game is still read. Then
-- the chapter ends and its 30-day read window passes: the member is
-- answered as a stranger.
DO $$
DECLARE sid uuid := (SELECT val FROM ctx WHERE key = 'leaves'); v jsonb;
BEGIN
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_pool_state(sid);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' OR v->>'status' <> 'abandoned' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [closed_chapter]: control read answered %', v;
  END IF;
  UPDATE public.relationships  -- FIXTURE
     SET status = 'ended', ended_at = now() - interval '31 days'
   WHERE id = pg_temp.rel();
  PERFORM pg_temp.act(pg_temp.a());
  v := public.get_pool_state(sid);
  PERFORM pg_temp.act(NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [closed_chapter]: A answered %', v;
  END IF;
END $$;

DO $$ BEGIN RAISE NOTICE 'pool_sessions_contracts: all held'; END $$;
ROLLBACK;
