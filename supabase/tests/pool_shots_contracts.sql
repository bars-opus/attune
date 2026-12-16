-- Pool (8-ball), the server referee, part 2: the shot writer only the server
-- may call (pool_shot_context, pool_apply_shot, pool_lapse_session), the
-- pushes it sends, the chat card that follows the shooter; then resigning.
--
-- These contracts pin 20270113100910_pool_shots_referee.sql.
--
-- Run on attune_spec3a only. BEGIN; ... ROLLBACK;. Shots are written as the
-- pool-shot function sends them: as the role service_role with claims
-- {"role": "service_role"} and no sub (pg_temp.shot). Members are set
-- through request.jwt.claims (pg_temp.act). Writes that are not product
-- paths say FIXTURE and are made with no caller, as the table owner. Each
-- RAISE names its block. The verdicts are hand-made: the writer trusts the
-- referee's rules (rules.ts) and checks only their shape.
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000b8901'),
  ('00000000-0000-0000-0000-0000000b8902'),
  ('00000000-0000-0000-0000-0000000b8903') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-0000000b8901', '+15554568901', 'Wilhelmina'),
  ('00000000-0000-0000-0000-0000000b8902', '+15554568902', 'Bartholomew'),
  ('00000000-0000-0000-0000-0000000b8903', '+15554568903', 'Stranger')
  ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000b89e1',
        '00000000-0000-0000-0000-0000000b8901',
        '00000000-0000-0000-0000-0000000b8902', 'active')
ON CONFLICT (id) DO NOTHING;

CREATE FUNCTION pg_temp.a() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000b8901'::uuid $$;
CREATE FUNCTION pg_temp.b() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000b8902'::uuid $$;
CREATE FUNCTION pg_temp.c() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000b8903'::uuid $$;
CREATE FUNCTION pg_temp.rel() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000b89e1'::uuid $$;

CREATE FUNCTION pg_temp.act(p_user uuid) RETURNS void
LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims',
    CASE WHEN p_user IS NULL THEN ''
         ELSE json_build_object('sub', p_user, 'role', 'authenticated')::text END,
    true);
$$;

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

-- A invites, B accepts: an active game at shot 0, B (the breaker) to shoot.
CREATE FUNCTION pg_temp.game(p_key text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v jsonb; sid uuid;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.a());
  v := public.pool_create_session(pg_temp.rel(), p_key);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: create: %', v; END IF;
  sid := (v->>'session_id')::uuid;
  PERFORM pg_temp.act(pg_temp.b());
  v := public.pool_accept_session(sid);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: accept: %', v; END IF;
  RETURN sid;
END $$;

-- A verdict in Spec §5's shape.
CREATE FUNCTION pg_temp.v(p_turn text, p_result text DEFAULT NULL, p_reason text DEFAULT NULL,
                          p_assigned text DEFAULT NULL, p_fouls jsonb DEFAULT '[]') RETURNS jsonb
LANGUAGE sql AS $$
  SELECT jsonb_build_object('fouls', p_fouls, 'first_contact', 1, 'pocketed', '[]'::jsonb,
    'assigned', p_assigned, 'eight_spotted', false, 'turn', p_turn,
    'result', p_result, 'reason', p_reason);
$$;

-- The rack and a cue ball at the head: the table after an ordinary shot.
CREATE FUNCTION pg_temp.table_after() RETURNS jsonb
LANGUAGE sql AS $$ SELECT '[[0,0,-12000]]'::jsonb || public.pool_rack() $$;

-- One shot through the writer, as the service role sends it. Answers the
-- writer's reply (errors are not raised: the blocks look at them).
CREATE FUNCTION pg_temp.shot(p_sid uuid, p_actor uuid, p_no int, p_verdict jsonb, p_balls jsonb,
                             p_phase text DEFAULT 'open', p_bih boolean DEFAULT false,
                             p_rec text DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v jsonb; rec text := COALESCE(p_rec, 'UDgBAQ' || p_no::text);
BEGIN
  PERFORM set_config('request.jwt.claims', '{"role": "service_role"}', true);
  EXECUTE 'SET LOCAL ROLE service_role';
  v := public.pool_apply_shot(p_sid, p_actor, p_no,
         '{"place": null, "aim": [0, 1000], "power": 500, "spin": [0, 0], "call": null}'::jsonb,
         rec, encode(sha256(convert_to(rec, 'UTF8')), 'hex'),
         p_verdict, p_phase, p_bih, p_balls);
  RESET ROLE;
  PERFORM pg_temp.act(NULL);
  RETURN v;
END $$;

CREATE FUNCTION pg_temp.ctx(p_sid uuid, p_actor uuid, p_no int, p_rec text) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM set_config('request.jwt.claims', '{"role": "service_role"}', true);
  EXECUTE 'SET LOCAL ROLE service_role';
  v := public.pool_shot_context(p_sid, p_actor, p_no, encode(sha256(convert_to(p_rec, 'UTF8')), 'hex'));
  RESET ROLE;
  PERFORM pg_temp.act(NULL);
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

CREATE FUNCTION pg_temp.nshots(p_sid uuid) RETURNS int
LANGUAGE sql AS $$ SELECT count(*)::int FROM public.pool_shots WHERE session_id = p_sid $$;

CREATE TEMP TABLE ctx(key text PRIMARY KEY, val uuid) ON COMMIT DROP;
GRANT ALL ON ctx TO authenticated, service_role;

-- BLOCK grants
DO $$
DECLARE fn text; who text; refused boolean; sid uuid;
BEGIN
  FOREACH fn IN ARRAY ARRAY[
    'public.pool_shot_context(uuid, uuid, integer, text)',
    'public.pool_apply_shot(uuid, uuid, integer, jsonb, text, text, jsonb, text, boolean, jsonb)',
    'public.pool_lapse_session(uuid)'] LOOP
    FOREACH who IN ARRAY ARRAY['anon', 'authenticated'] LOOP
      IF has_function_privilege(who, fn, 'EXECUTE') THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: % may execute %', who, fn;
      END IF;
    END LOOP;
    IF NOT has_function_privilege('service_role', fn, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: service_role may not execute %', fn;
    END IF;
    IF (SELECT prosecdef FROM pg_proc WHERE oid = fn::regprocedure) IS NOT TRUE THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: % is not SECURITY DEFINER', fn;
    END IF;
  END LOOP;
  FOREACH fn IN ARRAY ARRAY[
    'public.pool_apply_shot(uuid, uuid, integer, jsonb, text, text, jsonb, text, boolean, jsonb)',
    'public.pool_lapse_session(uuid)'] LOOP
    IF NOT ('lock_timeout=3s' = ANY (COALESCE(
         (SELECT proconfig FROM pg_proc WHERE oid = fn::regprocedure), '{}'))) THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: % has no lock_timeout of 3s', fn;
    END IF;
  END LOOP;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'move_game_card_for_pool'
                  AND tgrelid = 'public.pool_shots'::regclass) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: trigger move_game_card_for_pool is missing';
  END IF;

  -- A member's own call is refused by the privilege, whatever it says.
  sid := pg_temp.game('b89-grants');
  PERFORM pg_temp.act(pg_temp.b());
  EXECUTE 'SET LOCAL ROLE authenticated';
  refused := false;
  BEGIN
    PERFORM public.pool_apply_shot(sid, pg_temp.b(), 0, '{}'::jsonb, 'x', repeat('0', 64),
      pg_temp.v('other'), 'open', false, pg_temp.table_after());
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  IF NOT refused THEN
    RESET ROLE;
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: a member called pool_apply_shot';
  END IF;
  refused := false;
  BEGIN
    PERFORM public.pool_shot_context(sid, pg_temp.b(), 0, repeat('0', 64));
  EXCEPTION WHEN insufficient_privilege THEN refused := true;
  END;
  RESET ROLE;
  PERFORM pg_temp.act(NULL);
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: a member called pool_shot_context';
  END IF;
  IF pg_temp.nshots(sid) <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [grants]: a member wrote a shot';
  END IF;
END $$;

-- BLOCK first_shot
DO $$
DECLARE v jsonb; sid uuid; r public.game_sessions%ROWTYPE; s public.pool_shots%ROWTYPE; k text;
BEGIN
  sid := pg_temp.game('b89-first');
  INSERT INTO ctx VALUES ('first', sid);
  v := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other'), pg_temp.table_after());
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM false OR (v->>'shot_no')::int <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [first_shot]: answered %', v;
  END IF;
  FOREACH k IN ARRAY ARRAY['ok', 'existing', 'shot_no', 'verdict', 'phase', 'ball_in_hand', 'balls',
      'solids_user_id', 'current_turn_user_id', 'status', 'result_reason', 'winner_user_id'] LOOP
    IF NOT v ? k THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [first_shot]: key % missing from %', k, v;
    END IF;
  END LOOP;
  IF (SELECT count(*) FROM jsonb_object_keys(v)) <> 12 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [first_shot]: extra keys in %', v;
  END IF;
  SELECT * INTO s FROM public.pool_shots WHERE session_id = sid AND shot_no = 1;
  IF NOT FOUND OR s.user_id IS DISTINCT FROM pg_temp.b()
     OR s.balls_before IS DISTINCT FROM public.pool_rack()
     OR s.balls_after IS DISTINCT FROM pg_temp.table_after()
     OR s.verdict IS DISTINCT FROM pg_temp.v('other')
     OR s.rec IS DISTINCT FROM 'UDgBAQ0'
     OR s.rec_sha256 IS DISTINCT FROM encode(sha256(convert_to('UDgBAQ0', 'UTF8')), 'hex') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [first_shot]: shot row %', to_jsonb(s);
  END IF;
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF r.pool_shot_no <> 1 OR r.total_rounds_completed <> 1
     OR r.pool_phase IS DISTINCT FROM 'open'
     OR r.pool_ball_in_hand IS DISTINCT FROM false
     OR r.pool_balls IS DISTINCT FROM pg_temp.table_after()
     OR r.current_turn_user_id IS DISTINCT FROM pg_temp.a()
     OR r.status <> 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [first_shot]: head %', to_jsonb(r);
  END IF;
  IF v->'balls' IS DISTINCT FROM pg_temp.table_after() OR v->'verdict' IS DISTINCT FROM pg_temp.v('other')
     OR (v->>'current_turn_user_id')::uuid IS DISTINCT FROM pg_temp.a() OR v->>'phase' <> 'open' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [first_shot]: reply %', v;
  END IF;
END $$;

-- BLOCK turn_other_passes_and_queues_one_neutral_push
-- (the first shot above passed the turn to A)
DO $$
DECLARE sid uuid := (SELECT val FROM ctx WHERE key = 'first'); t public.scheduled_notifications%ROWTYPE;
BEGIN
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE status = 'pending') <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_other]: % pending rows',
      (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE status = 'pending');
  END IF;
  SELECT * INTO t FROM pg_temp.turn_rows(sid) WHERE status = 'pending';
  IF t.user_id IS DISTINCT FROM pg_temp.a() OR t.metadata->>'kind' <> 'turn'
     OR t.metadata->>'title' <> 'Your move' OR t.metadata->>'body' <> 'A game is waiting for you.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_other]: row %', to_jsonb(t);
  END IF;
  IF (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys(t.metadata) k)
       IS DISTINCT FROM ARRAY['body', 'game_type', 'kind', 'relationship_id', 'session_id', 'title', 'type']
     OR t.metadata::text ~* '(Wilhelmina|Bartholomew|ball|solid|stripe|win|lose|eight|pocket|foul)' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_other]: the push says too much: %', t.metadata;
  END IF;
END $$;

-- BLOCK card_moves_to_the_shooter
DO $$
DECLARE sid uuid := (SELECT val FROM ctx WHERE key = 'first'); v jsonb;
BEGIN
  IF (SELECT sender_id FROM public.messages WHERE game_session_id = sid) IS DISTINCT FROM pg_temp.b() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [card]: after B''s shot the card is %',
      (SELECT sender_id FROM public.messages WHERE game_session_id = sid);
  END IF;
  v := pg_temp.shot(sid, pg_temp.a(), 1, pg_temp.v('other'), pg_temp.table_after());
  IF v ? 'error' THEN RAISE EXCEPTION 'CONTRACT VIOLATED [card]: A''s shot %', v; END IF;
  IF (SELECT sender_id FROM public.messages WHERE game_session_id = sid) IS DISTINCT FROM pg_temp.a() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [card]: after A''s shot the card is %',
      (SELECT sender_id FROM public.messages WHERE game_session_id = sid);
  END IF;
  -- A's shot cancelled A's own pending push and told B.
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE user_id = pg_temp.a() AND status = 'pending') <> 0
     OR (SELECT count(*) FROM pg_temp.turn_rows(sid)
          WHERE user_id = pg_temp.b() AND status = 'pending' AND metadata->>'kind' = 'turn') <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [card]: after A''s shot the rows are %',
      (SELECT jsonb_agg(jsonb_build_object('user', t.user_id, 'kind', t.metadata->>'kind', 'status', t.status))
         FROM pg_temp.turn_rows(sid) t);
  END IF;
END $$;

-- BLOCK turn_same_keeps_the_turn_and_sends_no_push
DO $$
DECLARE sid uuid; v jsonb;
BEGIN
  sid := pg_temp.game('b89-same');
  v := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('same'), pg_temp.table_after());
  IF v ? 'error' OR (SELECT current_turn_user_id FROM public.game_sessions WHERE id = sid)
       IS DISTINCT FROM pg_temp.b() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_same]: answered %, turn %', v,
      (SELECT current_turn_user_id FROM public.game_sessions WHERE id = sid);
  END IF;
  v := pg_temp.shot(sid, pg_temp.b(), 1, pg_temp.v('same'), pg_temp.table_after());
  IF v ? 'error' OR (v->>'shot_no')::int <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_same]: second shot answered %', v;
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE status = 'pending') <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [turn_same]: a run queued % pushes',
      (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE status = 'pending');
  END IF;
END $$;

-- BLOCK assigned_sets_solids_user
DO $$
DECLARE sid uuid; v jsonb;
BEGIN
  sid := pg_temp.game('b89-solids');
  v := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('same', NULL, NULL, 'solids'), pg_temp.table_after(), 'groups');
  IF v ? 'error' OR (SELECT pool_solids_user_id FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM pg_temp.b()
     OR (v->>'solids_user_id')::uuid IS DISTINCT FROM pg_temp.b() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [assigned]: solids by B answered %', v;
  END IF;
  -- Later shots with no assignment keep it.
  v := pg_temp.shot(sid, pg_temp.b(), 1, pg_temp.v('other'), pg_temp.table_after(), 'groups');
  IF (SELECT pool_solids_user_id FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM pg_temp.b() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [assigned]: a later shot changed solids';
  END IF;

  sid := pg_temp.game('b89-stripes');
  v := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('same', NULL, NULL, 'stripes'), pg_temp.table_after(), 'groups');
  IF v ? 'error' OR (SELECT pool_solids_user_id FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM pg_temp.a() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [assigned]: stripes by B answered %', v;
  END IF;
END $$;

-- BLOCK resend_is_existing / different_bytes_is_stale / wrong_number_is_stale / not_your_turn / stranger_forbidden
DO $$
DECLARE sid uuid; v jsonb; v1 jsonb;
BEGIN
  sid := pg_temp.game('b89-resend');
  v1 := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other'), pg_temp.table_after());
  v := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other'), pg_temp.table_after());
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true OR (v->>'shot_no')::int <> 1
     OR v->'verdict' IS DISTINCT FROM v1->'verdict' OR pg_temp.nshots(sid) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resend_is_existing]: answered %, rows %', v, pg_temp.nshots(sid);
  END IF;
  v := pg_temp.ctx(sid, pg_temp.b(), 0, 'UDgBAQ0');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resend_is_existing]: the context answered %', v;
  END IF;

  -- Different bytes at a taken number.
  v := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other'), pg_temp.table_after(), 'open', false, 'other-bytes');
  IF pg_temp.code(v) IS DISTINCT FROM 'STALE_SHOT' OR pg_temp.nshots(sid) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [different_bytes_is_stale]: answered %', v;
  END IF;
  -- The same bytes from the other player.
  v := pg_temp.shot(sid, pg_temp.a(), 0, pg_temp.v('other'), pg_temp.table_after());
  IF pg_temp.code(v) IS DISTINCT FROM 'STALE_SHOT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [different_bytes_is_stale]: the partner''s copy answered %', v;
  END IF;
  -- A number ahead of the head.
  v := pg_temp.shot(sid, pg_temp.a(), 5, pg_temp.v('other'), pg_temp.table_after());
  IF pg_temp.code(v) IS DISTINCT FROM 'STALE_SHOT' OR pg_temp.nshots(sid) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [wrong_number_is_stale]: answered %', v;
  END IF;
  -- B at A's turn.
  v := pg_temp.shot(sid, pg_temp.b(), 1, pg_temp.v('other'), pg_temp.table_after());
  IF pg_temp.code(v) IS DISTINCT FROM 'NOT_YOUR_TURN' OR pg_temp.nshots(sid) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [not_your_turn]: answered %', v;
  END IF;
  v := pg_temp.ctx(sid, pg_temp.b(), 1, 'x');
  IF pg_temp.code(v) IS DISTINCT FROM 'NOT_YOUR_TURN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [not_your_turn]: the context answered %', v;
  END IF;
  -- A stranger.
  v := pg_temp.shot(sid, pg_temp.c(), 1, pg_temp.v('other'), pg_temp.table_after());
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [stranger_forbidden]: answered %', v;
  END IF;
  v := pg_temp.ctx(sid, pg_temp.c(), 1, 'x');
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [stranger_forbidden]: the context answered %', v;
  END IF;
  v := pg_temp.shot(gen_random_uuid(), pg_temp.a(), 0, pg_temp.v('other'), pg_temp.table_after());
  IF pg_temp.code(v) IS DISTINCT FROM 'NOT_FOUND' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [stranger_forbidden]: a random session answered %', v;
  END IF;
  v := pg_temp.shot(sid, pg_temp.a(), -1, pg_temp.v('other'), pg_temp.table_after());
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [stranger_forbidden]: shot -1 answered %', v;
  END IF;
END $$;

-- BLOCK win_completes_with_the_actor / after_the_end_is_game_over / resend after the end
DO $$
DECLARE sid uuid; v jsonb; r public.game_sessions%ROWTYPE;
BEGIN
  sid := pg_temp.game('b89-win');
  v := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other', 'win', 'eight_ball'), public.pool_rack(), 'groups');
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF v ? 'error' OR r.status <> 'completed' OR r.winner_user_id IS DISTINCT FROM pg_temp.b()
     OR r.pool_result_reason IS DISTINCT FROM 'eight_ball' OR r.completed_at IS NULL
     OR r.current_turn_user_id IS NOT NULL
     OR v->>'status' <> 'completed' OR (v->>'winner_user_id')::uuid IS DISTINCT FROM pg_temp.b()
     OR v->>'result_reason' <> 'eight_ball' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [win]: answered %, row %', v, to_jsonb(r);
  END IF;
  -- One neutral 'ended' push for A.
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)
       WHERE user_id = pg_temp.a() AND status = 'pending' AND metadata->>'kind' = 'ended'
         AND metadata->>'title' = 'Game finished') <> 1
     OR (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE status = 'pending') <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [win]: pushes %',
      (SELECT jsonb_agg(jsonb_build_object('user', t.user_id, 'kind', t.metadata->>'kind', 'status', t.status))
         FROM pg_temp.turn_rows(sid) t);
  END IF;
  -- The same bytes again, after the end: existing.
  v := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other', 'win', 'eight_ball'), public.pool_rack(), 'groups');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM true OR pg_temp.nshots(sid) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resend_is_existing]: after the end answered %', v;
  END IF;
  -- Anything else: GAME_OVER, nothing written.
  v := pg_temp.shot(sid, pg_temp.a(), 1, pg_temp.v('other'), pg_temp.table_after());
  IF pg_temp.code(v) IS DISTINCT FROM 'GAME_OVER' OR pg_temp.nshots(sid) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [after_the_end_is_game_over]: answered %', v;
  END IF;
  v := pg_temp.ctx(sid, pg_temp.a(), 1, 'x');
  IF pg_temp.code(v) IS DISTINCT FROM 'GAME_OVER' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [after_the_end_is_game_over]: the context answered %', v;
  END IF;
END $$;

-- BLOCK loss_completes_with_the_partner
DO $$
DECLARE sid uuid; v jsonb; r public.game_sessions%ROWTYPE;
BEGIN
  sid := pg_temp.game('b89-loss');
  v := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other', 'loss', 'eight_early'), public.pool_rack(), 'open');
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF v ? 'error' OR r.status <> 'completed' OR r.winner_user_id IS DISTINCT FROM pg_temp.a()
     OR r.pool_result_reason IS DISTINCT FROM 'eight_early' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [loss]: answered %, row %', v, to_jsonb(r);
  END IF;
END $$;

-- BLOCK draw_has_no_winner
DO $$
DECLARE sid uuid; v jsonb; r public.game_sessions%ROWTYPE;
BEGIN
  sid := pg_temp.game('b89-draw');
  -- A draw before the limit is refused.
  v := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other', 'draw', 'shot_limit'), pg_temp.table_after());
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' OR pg_temp.nshots(sid) <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [draw]: a draw at shot 1 answered %', v;
  END IF;
  UPDATE public.game_sessions SET pool_shot_no = public.pool_shot_limit() - 1, pool_phase = 'groups',
         pool_ball_in_hand = false
   WHERE id = sid;  -- FIXTURE: the last shot before the limit
  -- No result at the limit is refused.
  v := pg_temp.shot(sid, pg_temp.b(), 199, pg_temp.v('other'), pg_temp.table_after(), 'groups');
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [draw]: no result at the limit answered %', v;
  END IF;
  v := pg_temp.shot(sid, pg_temp.b(), 199, pg_temp.v('other', 'draw', 'shot_limit'), pg_temp.table_after(), 'groups');
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF v ? 'error' OR r.status <> 'completed' OR r.winner_user_id IS NOT NULL
     OR r.pool_result_reason IS DISTINCT FROM 'shot_limit' OR r.pool_shot_no <> 200 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [draw]: answered %, row %', v, to_jsonb(r);
  END IF;
END $$;

-- BLOCK the_last_shot_keeps_its_result: on shot 200 a win or a loss stands
-- (Spec §6.7: the limit draws only a shot without a result), and a shot with
-- no result there is the draw.
DO $$
DECLARE sid uuid; v jsonb; r public.game_sessions%ROWTYPE; k text; reason text; winner uuid;
BEGIN
  FOREACH k IN ARRAY ARRAY['win', 'loss', 'draw'] LOOP
    reason := CASE k WHEN 'win' THEN 'eight_ball' WHEN 'loss' THEN 'eight_early' ELSE 'shot_limit' END;
    winner := CASE k WHEN 'win' THEN pg_temp.b() WHEN 'loss' THEN pg_temp.a() END;
    sid := pg_temp.game('b89-last-' || k);
    UPDATE public.game_sessions SET pool_shot_no = public.pool_shot_limit() - 1, pool_phase = 'groups',
           pool_ball_in_hand = false
     WHERE id = sid;  -- FIXTURE: the last shot before the limit
    v := pg_temp.shot(sid, pg_temp.b(), 199, pg_temp.v('other', k, reason), pg_temp.table_after(), 'groups');
    SELECT * INTO r FROM public.game_sessions WHERE id = sid;
    IF v ? 'error' OR r.status <> 'completed' OR r.pool_shot_no <> 200 OR pg_temp.nshots(sid) <> 1
       OR r.winner_user_id IS DISTINCT FROM winner OR r.pool_result_reason IS DISTINCT FROM reason THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [the_last_shot_keeps_its_result]: a % on shot 200 answered %, row %',
        k, v, to_jsonb(r);
    END IF;
  END LOOP;
END $$;

-- BLOCK lapsed_is_abandoned_then_expired
DO $$
DECLARE sid uuid; v jsonb; r public.game_sessions%ROWTYPE; before jsonb;
BEGIN
  sid := pg_temp.game('b89-lapsed');
  UPDATE public.game_sessions SET started_at = now() - interval '15 days' WHERE id = sid;  -- FIXTURE
  before := (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid);
  -- The context only reads: SESSION_EXPIRED, nothing changed.
  v := pg_temp.ctx(sid, pg_temp.b(), 0, 'x');
  IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED'
     OR (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid) IS DISTINCT FROM before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapsed]: the context answered %', v;
  END IF;
  v := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other'), pg_temp.table_after());
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED' OR r.status <> 'abandoned'
     OR r.abandon_reason IS DISTINCT FROM 'inactivity' OR r.current_turn_user_id IS NOT NULL
     OR pg_temp.nshots(sid) <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapsed]: the writer answered %, row %', v, to_jsonb(r);
  END IF;
  v := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other'), pg_temp.table_after());
  IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapsed]: again answered %', v;
  END IF;
END $$;

-- BLOCK lapse_writer: pool_lapse_session ends only a lapsed active game.
DO $$
DECLARE sid uuid; v jsonb; r public.game_sessions%ROWTYPE; before jsonb;
BEGIN
  sid := pg_temp.game('b89-lapse-writer');
  before := (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid);
  v := public.pool_lapse_session(sid);
  IF (v->>'lapsed')::boolean IS DISTINCT FROM false
     OR (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid) IS DISTINCT FROM before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_writer]: a live game was touched (%)', v;
  END IF;
  UPDATE public.game_sessions SET started_at = now() - interval '15 days' WHERE id = sid;  -- FIXTURE
  v := public.pool_lapse_session(sid);
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF (v->>'lapsed')::boolean IS DISTINCT FROM true OR r.status <> 'abandoned'
     OR r.abandon_reason IS DISTINCT FROM 'inactivity' OR r.winner_user_id IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_writer]: answered %, row %', v, to_jsonb(r);
  END IF;
  before := to_jsonb(r);
  v := public.pool_lapse_session(sid);
  IF (v->>'lapsed')::boolean IS DISTINCT FROM false
     OR (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid) IS DISTINCT FROM before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_writer]: a second call answered %', v;
  END IF;
  v := public.pool_lapse_session(NULL);
  IF (v->>'lapsed')::boolean IS DISTINCT FROM false THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_writer]: NULL answered %', v;
  END IF;
END $$;

-- BLOCK bad_verdict_shapes
DO $$
DECLARE sid uuid; v jsonb; bad jsonb; ok jsonb := pg_temp.v('other'); before jsonb;
  ball17 jsonb := '[[0,0,-12000]]'::jsonb || public.pool_rack() || '[[16,0,0]]'::jsonb;
BEGIN
  sid := pg_temp.game('b89-shapes');
  before := (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid);
  FOREACH bad IN ARRAY ARRAY[
    ok - 'reason',                                     -- a missing key
    ok || '{"extra": 1}',                              -- an extra key
    ok || '{"turn": "maybe"}',                         -- an unknown turn
    ok || '{"assigned": "spots"}',
    ok || '{"result": "won"}',
    ok || '{"result": "win"}',                         -- a result without a reason
    ok || '{"result": "win", "reason": "resignation"}', -- a reason outside the shot's list
    ok || '{"reason": "eight_ball"}',                  -- a reason without a result
    ok || '{"result": "loss", "reason": "shot_limit"}',
    ok || '{"fouls": "scratch"}',
    ok || '{"fouls": [1]}',
    ok || '{"eight_spotted": "no"}',
    ok || '{"first_contact": 16}',
    ok || '{"pocketed": [[3, 6]]}',
    ok || '{"pocketed": [[3]]}',
    '[]'::jsonb] LOOP
    v := pg_temp.shot(sid, pg_temp.b(), 0, bad, pg_temp.table_after());
    IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [bad_verdict_shapes]: verdict % answered %', bad, v;
    END IF;
  END LOOP;
  FOREACH bad IN ARRAY ARRAY[
    ball17,
    '[[0,0,-12000],[0,0,12000]]'::jsonb,               -- a duplicate id
    '[[0,20000,0]]'::jsonb,                            -- outside the table
    '[[0,0,-19900]]'::jsonb,
    '[[0,0.5,0]]'::jsonb,                              -- not an integer
    '[[0,0]]'::jsonb,
    '[[16,0,0]]'::jsonb,
    '{"0": [0, 0]}'::jsonb] LOOP
    v := pg_temp.shot(sid, pg_temp.b(), 0, ok, bad);
    IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [bad_verdict_shapes]: balls % answered %', bad, v;
    END IF;
  END LOOP;
  v := pg_temp.shot(sid, pg_temp.b(), 0, ok, pg_temp.table_after(), 'nonsense');
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [bad_verdict_shapes]: phase nonsense answered %', v;
  END IF;
  v := pg_temp.shot(sid, pg_temp.b(), 0, ok, pg_temp.table_after(), 'open', false, repeat('A', 22001));
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [bad_verdict_shapes]: a long recording answered %', v;
  END IF;
  IF pg_temp.nshots(sid) <> 0
     OR (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid) IS DISTINCT FROM before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [bad_verdict_shapes]: a refused shot wrote';
  END IF;
  -- An unknown foul code is stored as text (the app has a sentence for the
  -- five it knows and a plain one otherwise); 16 balls are fine.
  v := pg_temp.shot(sid, pg_temp.b(), 0, ok || '{"fouls": ["bogus_foul"]}', pg_temp.table_after(), 'open', true);
  IF v ? 'error' OR pg_temp.nshots(sid) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [bad_verdict_shapes]: an unknown foul code answered %', v;
  END IF;
END $$;

-- BLOCK context_reads_only
DO $$
DECLARE sid uuid; v jsonb; before jsonb; shots_before int;
BEGIN
  sid := pg_temp.game('b89-context');
  before := (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid);
  shots_before := pg_temp.nshots(sid);
  v := pg_temp.ctx(sid, pg_temp.b(), 0, 'x');
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM false
     OR v->>'phase' <> 'break' OR v->'balls' IS DISTINCT FROM public.pool_rack()
     OR (v->>'ball_in_hand')::boolean IS DISTINCT FROM true
     OR v->'shooter_group' <> 'null'::jsonb
     OR (v->>'shot_no')::int <> 0 OR (v->>'shot_limit')::int <> 200
     OR (SELECT count(*) FROM jsonb_object_keys(v)) <> 8 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [context_reads_only]: answered %', v;
  END IF;
  IF (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid) IS DISTINCT FROM before
     OR pg_temp.nshots(sid) <> shots_before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [context_reads_only]: the context wrote';
  END IF;
  -- With groups: the actor's own group.
  UPDATE public.game_sessions SET pool_phase = 'groups', pool_solids_user_id = pg_temp.a() WHERE id = sid;  -- FIXTURE
  v := pg_temp.ctx(sid, pg_temp.b(), 0, 'x');
  IF v->>'shooter_group' IS DISTINCT FROM 'stripes' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [context_reads_only]: B''s group answered %', v;
  END IF;
  IF (SELECT provolatile FROM pg_proc WHERE oid = 'public.pool_shot_context(uuid, uuid, integer, text)'::regprocedure) <> 's' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [context_reads_only]: the context is not STABLE';
  END IF;
  v := pg_temp.ctx(sid, NULL, 0, 'x');
  IF pg_temp.code(v) IS DISTINCT FROM 'INVALID_INPUT' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [context_reads_only]: no actor answered %', v;
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- Task 17: resigning, and the lapse writer proven beside it.
-- ---------------------------------------------------------------------
CREATE FUNCTION pg_temp.resign(p_sid uuid, p_user uuid) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.act(p_user);
  EXECUTE 'SET LOCAL ROLE authenticated';
  v := public.pool_resign(p_sid);
  RESET ROLE;
  PERFORM pg_temp.act(NULL);
  RETURN v;
END $$;

-- BLOCK resign_before_two_shots_is_state_changed
DO $$
DECLARE sid uuid; v jsonb; before jsonb;
BEGIN
  sid := pg_temp.game('b89-resign-early');
  before := (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid);
  v := pg_temp.resign(sid, pg_temp.a());
  IF pg_temp.code(v) IS DISTINCT FROM 'STATE_CHANGED'
     OR (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid) IS DISTINCT FROM before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign_early]: shot 0 answered %', v;
  END IF;
  v := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other'), pg_temp.table_after());
  v := pg_temp.resign(sid, pg_temp.b());
  IF pg_temp.code(v) IS DISTINCT FROM 'STATE_CHANGED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign_early]: shot 1 answered %', v;
  END IF;
END $$;

-- BLOCK resign_gives_the_partner_the_win_and_one_push / resign_twice_is_game_over
DO $$
DECLARE sid uuid; v jsonb; r public.game_sessions%ROWTYPE;
BEGIN
  sid := pg_temp.game('b89-resign');
  PERFORM pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other'), pg_temp.table_after());
  PERFORM pg_temp.shot(sid, pg_temp.a(), 1, pg_temp.v('other'), pg_temp.table_after());
  -- B, to shoot, resigns: A wins.
  v := pg_temp.resign(sid, pg_temp.b());
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF v IS DISTINCT FROM '{"ok": true}'::jsonb OR r.status <> 'completed'
     OR r.winner_user_id IS DISTINCT FROM pg_temp.a()
     OR r.pool_result_reason IS DISTINCT FROM 'resignation'
     OR r.completed_at IS NULL OR r.current_turn_user_id IS NOT NULL OR r.pool_shot_no <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: answered %, row %', v, to_jsonb(r);
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE metadata->>'kind' = 'ended') <> 1
     OR (SELECT count(*) FROM pg_temp.turn_rows(sid)
          WHERE metadata->>'kind' = 'ended' AND user_id = pg_temp.a() AND status = 'pending'
            AND metadata->>'title' = 'Game finished') <> 1
     OR (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE status = 'pending') <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: pushes %',
      (SELECT jsonb_agg(jsonb_build_object('user', t.user_id, 'kind', t.metadata->>'kind', 'status', t.status))
         FROM pg_temp.turn_rows(sid) t);
  END IF;
  v := pg_temp.resign(sid, pg_temp.b());
  IF pg_temp.code(v) IS DISTINCT FROM 'GAME_OVER' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign_twice]: answered %', v;
  END IF;
  v := pg_temp.resign(sid, pg_temp.a());
  IF pg_temp.code(v) IS DISTINCT FROM 'GAME_OVER'
     OR (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE metadata->>'kind' = 'ended') <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign_twice]: the winner resigning answered %', v;
  END IF;

  -- The partner (not to shoot) may resign too.
  sid := pg_temp.game('b89-resign-other');
  PERFORM pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other'), pg_temp.table_after());
  PERFORM pg_temp.shot(sid, pg_temp.a(), 1, pg_temp.v('other'), pg_temp.table_after());
  v := pg_temp.resign(sid, pg_temp.a());
  IF v ? 'error' OR (SELECT winner_user_id FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM pg_temp.b() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign]: A resigning answered %', v;
  END IF;
END $$;

-- BLOCK resign_on_a_lapsed_game_is_session_expired / a_stranger_cannot_resign
DO $$
DECLARE sid uuid; v jsonb; r public.game_sessions%ROWTYPE;
BEGIN
  sid := pg_temp.game('b89-resign-lapsed');
  PERFORM pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other'), pg_temp.table_after());
  PERFORM pg_temp.shot(sid, pg_temp.a(), 1, pg_temp.v('other'), pg_temp.table_after());
  v := pg_temp.resign(sid, pg_temp.c());
  IF pg_temp.code(v) IS DISTINCT FROM 'FORBIDDEN'
     OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [stranger_resign]: answered %', v;
  END IF;
  v := pg_temp.resign(gen_random_uuid(), pg_temp.a());
  IF pg_temp.code(v) IS DISTINCT FROM 'NOT_FOUND' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [stranger_resign]: a random id answered %', v;
  END IF;
  v := pg_temp.resign(sid, NULL);
  IF pg_temp.code(v) IS DISTINCT FROM 'UNAUTHORIZED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [stranger_resign]: signed out answered %', v;
  END IF;
  UPDATE public.pool_shots SET created_at = now() - interval '15 days' WHERE session_id = sid;  -- FIXTURE
  v := pg_temp.resign(sid, pg_temp.b());
  SELECT * INTO r FROM public.game_sessions WHERE id = sid;
  IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED' OR r.status <> 'abandoned'
     OR r.abandon_reason IS DISTINCT FROM 'inactivity' OR r.winner_user_id IS NOT NULL
     OR r.pool_result_reason IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [resign_lapsed]: answered %, row %', v, to_jsonb(r);
  END IF;
END $$;

-- BLOCK lapse_session_abandons_only_a_lapsed_active_game
DO $$
DECLARE sid uuid; v jsonb; before jsonb;
BEGIN
  -- A completed game, however old, is left as it is.
  sid := pg_temp.game('b89-lapse-done');
  PERFORM pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other', 'win', 'eight_ball'), public.pool_rack(), 'groups');
  UPDATE public.game_sessions SET started_at = now() - interval '30 days' WHERE id = sid;  -- FIXTURE
  UPDATE public.pool_shots SET created_at = now() - interval '30 days' WHERE session_id = sid;  -- FIXTURE
  before := (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid);
  v := public.pool_lapse_session(sid);
  IF (v->>'lapsed')::boolean IS DISTINCT FROM false
     OR (SELECT to_jsonb(s) FROM public.game_sessions s WHERE id = sid) IS DISTINCT FROM before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_session]: a completed game answered %', v;
  END IF;
  -- An invitation is the sweep's, not this writer's.
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act(pg_temp.a());
  sid := (public.pool_create_session(pg_temp.rel(), 'b89-lapse-invite')->>'session_id')::uuid;
  PERFORM pg_temp.act(NULL);
  UPDATE public.game_sessions SET created_at = now() - interval '30 days' WHERE id = sid;  -- FIXTURE
  v := public.pool_lapse_session(sid);
  IF (v->>'lapsed')::boolean IS DISTINCT FROM false
     OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'invited' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_session]: an invitation answered %', v;
  END IF;
  -- A recent shot keeps an old game alive.
  sid := pg_temp.game('b89-lapse-recent');
  PERFORM pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other'), pg_temp.table_after());
  UPDATE public.game_sessions SET started_at = now() - interval '30 days' WHERE id = sid;  -- FIXTURE
  v := public.pool_lapse_session(sid);
  IF (v->>'lapsed')::boolean IS DISTINCT FROM false
     OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_session]: a game with a recent shot answered %', v;
  END IF;
  -- And it sends nothing.
  UPDATE public.pool_shots SET created_at = now() - interval '15 days' WHERE session_id = sid;  -- FIXTURE
  v := public.pool_lapse_session(sid);
  IF (v->>'lapsed')::boolean IS DISTINCT FROM true
     OR (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE status = 'pending') <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [lapse_session]: a lapsed game answered %, pushes %', v,
      (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE status = 'pending');
  END IF;
END $$;

-- BLOCK the_result_shape_check_refuses_a_winner_on_a_draw
DO $$
DECLARE sid uuid; refused boolean;
BEGIN
  sid := pg_temp.game('b89-shape');
  refused := false;
  BEGIN
    UPDATE public.game_sessions SET status = 'completed', completed_at = now(),
           pool_result_reason = 'shot_limit', winner_user_id = pg_temp.a(), current_turn_user_id = NULL
     WHERE id = sid;  -- FIXTURE
  EXCEPTION WHEN check_violation THEN refused := true;
  END;
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [result_shape]: a draw with a winner was allowed';
  END IF;
  refused := false;
  BEGIN
    UPDATE public.game_sessions SET status = 'completed', completed_at = now(),
           pool_result_reason = 'resignation', current_turn_user_id = NULL
     WHERE id = sid;  -- FIXTURE
  EXCEPTION WHEN check_violation THEN refused := true;
  END;
  IF NOT refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [result_shape]: a resignation with no winner was allowed';
  END IF;
  IF NOT ('lock_timeout=3s' = ANY (COALESCE(
       (SELECT proconfig FROM pg_proc WHERE oid = 'public.pool_resign(uuid)'::regprocedure), '{}')))
     OR NOT has_function_privilege('authenticated', 'public.pool_resign(uuid)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.pool_resign(uuid)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [result_shape]: pool_resign''s grants or bound are wrong';
  END IF;
END $$;

-- BLOCK after_the_couple_left (last: the couple stays paused)
DO $$
DECLARE sid uuid; v jsonb;
BEGIN
  sid := pg_temp.game('b89-left');
  BEGIN
    ALTER TABLE public.relationships DISABLE TRIGGER abandon_session_games_on_relationship_change;  -- FIXTURE
    UPDATE public.relationships SET status = 'paused' WHERE id = pg_temp.rel();  -- FIXTURE
    v := pg_temp.shot(sid, pg_temp.b(), 0, pg_temp.v('other'), pg_temp.table_after());
    IF pg_temp.code(v) IS DISTINCT FROM 'SESSION_EXPIRED' OR pg_temp.nshots(sid) <> 0 THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [after_the_couple_left]: answered %', v;
    END IF;
    RAISE EXCEPTION USING ERRCODE = 'P0099', MESSAGE = 'savepoint rollback';
  EXCEPTION WHEN SQLSTATE 'P0099' THEN NULL;
  END;
END $$;

DO $$ BEGIN RAISE NOTICE 'pool_shots_contracts: all held'; END $$;
ROLLBACK;
