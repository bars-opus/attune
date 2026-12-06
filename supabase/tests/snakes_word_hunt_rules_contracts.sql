-- Snakes and Ladders and Word Hunt end only the game they were asked about;
-- a Word Hunt nobody has started can be ended; the old declines are as they
-- were; a generic invitation has its board or its puzzle.
--
-- These contracts pin 20261201100040_snakes_word_hunt_rules.sql. Blocks 1-6:
-- snakes_end_session; 7-10: word_hunt_end_session and the old Word Hunt
-- decline; 11-16: game_invite_create. Each RAISE names its block.
--
-- Callers are set through request.jwt.claims (pg_temp.act), so each RPC sees
-- the player through auth.uid(). Fixture writes that are not product paths
-- (a game made completed or abandoned by hand, the limiter aged out) are made
-- with no caller and say FIXTURE. Every read is made as the table owner.
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000c3a01'),
  ('00000000-0000-0000-0000-0000000c3a02'),
  ('00000000-0000-0000-0000-0000000c3a03') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-0000000c3a01', '+15554553001', 'RulesA'),
  ('00000000-0000-0000-0000-0000000c3a02', '+15554553002', 'RulesB'),
  ('00000000-0000-0000-0000-0000000c3a03', '+15554553003', 'RulesOutsider')
  ON CONFLICT (id) DO NOTHING;

-- a and b are the couple (a is user_a); the outsider is in no couple here.
INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000c3ae1',
        '00000000-0000-0000-0000-0000000c3a01',
        '00000000-0000-0000-0000-0000000c3a02', 'active')
ON CONFLICT (id) DO NOTHING;

-- The caller for what follows; NULL clears it (no signed-in caller).
CREATE FUNCTION pg_temp.act(p_user uuid) RETURNS void
LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims',
    CASE WHEN p_user IS NULL THEN ''
         ELSE json_build_object('sub', p_user, 'role', 'authenticated')::text END,
    true);
$$;

-- FIXTURE, not a product path: every game of the couple still in play is
-- retired and their recent games aged out of the five-an-hour limiter, so
-- each block gets a fresh game of its own (each create hands back a live
-- game of its type instead of making one).
CREATE FUNCTION pg_temp.fresh() RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.act(NULL);
  UPDATE public.word_hunt_attempts
     SET status = 'timed_out', finished_at = GREATEST(clock_timestamp(), started_at)
   WHERE status = 'in_progress'
     AND session_id IN (SELECT id FROM public.game_sessions
                         WHERE relationship_id = '00000000-0000-0000-0000-0000000c3ae1');
  UPDATE public.game_sessions
     SET status = 'abandoned', abandoned_at = now()
   WHERE relationship_id = '00000000-0000-0000-0000-0000000c3ae1'
     AND status IN ('invited', 'active');
  UPDATE public.game_sessions
     SET created_at = created_at - interval '2 hours'
   WHERE relationship_id = '00000000-0000-0000-0000-0000000c3ae1'
     AND created_at > now() - interval '1 hour';
END $$;

-- A Snakes and Ladders game a made, in the state named: 'invited';
-- 'active' (b joined and holds the opening roll); 'completed' (FIXTURE: as a
-- winning roll leaves it, b the winner); 'abandoned' (FIXTURE: as a lapse
-- leaves it, no reason written).
CREATE FUNCTION pg_temp.snakes(p_key text, p_state text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v jsonb; sid uuid;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
  v := public.snakes_create_session('00000000-0000-0000-0000-0000000c3ae1', p_key);
  IF v ? 'error' THEN
    RAISE EXCEPTION 'fixture: could not create a Snakes game (%): %', p_key, v;
  END IF;
  sid := (v->>'session_id')::uuid;
  IF p_state <> 'invited' THEN
    PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a02');
    v := public.snakes_accept_session(sid);
    IF v ? 'error' THEN
      RAISE EXCEPTION 'fixture: b could not join the Snakes game: %', v;
    END IF;
  END IF;
  PERFORM pg_temp.act(NULL);
  IF p_state = 'completed' THEN
    UPDATE public.game_sessions
       SET status = 'completed', completed_at = now(),
           winner_user_id = '00000000-0000-0000-0000-0000000c3a02',
           current_turn_user_id = NULL
     WHERE id = sid;
  ELSIF p_state = 'abandoned' THEN
    UPDATE public.game_sessions
       SET status = 'abandoned', abandoned_at = now(), current_turn_user_id = NULL
     WHERE id = sid;
  END IF;
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM p_state THEN
    RAISE EXCEPTION 'fixture: the Snakes game is not %', p_state;
  END IF;
  RETURN sid;
END $$;

-- A roll by p_user (copied from game_turn_push_contracts.sql). FIXTURE: the
-- session's earlier rolls are aged past the one-second limiter and both
-- tokens put back at the start, so no roll here can reach 100.
CREATE FUNCTION pg_temp.roll(p_session uuid, p_user uuid) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.act(NULL);
  UPDATE public.game_session_rounds
     SET created_at = created_at - interval '5 seconds'
   WHERE session_id = p_session;
  UPDATE public.game_sessions
     SET board_position_a = 0, board_position_b = 0
   WHERE id = p_session;
  PERFORM pg_temp.act(p_user);
  v := public.snakes_roll_die(p_session,
    (SELECT current_round FROM public.game_sessions WHERE id = p_session));
  IF v ? 'error' OR NOT coalesce((v->>'ok')::boolean, false) THEN
    RAISE EXCEPTION 'fixture: % could not roll: %', p_user, v;
  END IF;
  RETURN v;
END $$;

-- A Word Hunt a made, and b accepted when p_accept.
CREATE FUNCTION pg_temp.hunt(p_key text, p_accept boolean) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v jsonb; sid uuid;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
  v := public.word_hunt_create_session('00000000-0000-0000-0000-0000000c3ae1', p_key);
  IF v ? 'error' THEN
    RAISE EXCEPTION 'fixture: could not create a Word Hunt (%): %', p_key, v;
  END IF;
  sid := (v->>'session_id')::uuid;
  IF p_accept THEN
    PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a02');
    v := public.word_hunt_accept_session(sid);
    IF v ? 'error' THEN
      RAISE EXCEPTION 'fixture: b could not accept the Word Hunt: %', v;
    END IF;
    IF (SELECT status FROM public.game_sessions WHERE id = sid) <> 'active' THEN
      RAISE EXCEPTION 'fixture: the accepted Word Hunt is not active';
    END IF;
  END IF;
  RETURN sid;
END $$;

CREATE TEMP TABLE rules_cases(
  real_status text, expected text, want text
) ON COMMIT DROP;
INSERT INTO rules_cases VALUES
  ('invited',   'invited', 'ended'),
  ('active',    'invited', 'STATE_CHANGED'),
  ('completed', 'invited', 'STATE_CHANGED'),
  ('abandoned', 'invited', 'already'),
  ('invited',   'active',  'STATE_CHANGED'),
  ('active',    'active',  'ended'),
  ('completed', 'active',  'STATE_CHANGED'),
  ('abandoned', 'active',  'already');

-- ---------------------------------------------------------------------
-- SNAKES AND LADDERS: snakes_end_session
-- ---------------------------------------------------------------------

-- 1  The matrix: each expected status against each real one.
DO $$
DECLARE
  c record;
  sid uuid;
  v jsonb;
  n int := 0;
  before public.game_sessions%ROWTYPE;
  after public.game_sessions%ROWTYPE;
BEGIN
  IF (SELECT count(*) FROM rules_cases) <> 8 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): the matrix has % cases, expected 8',
      (SELECT count(*) FROM rules_cases);
  END IF;
  FOR c IN SELECT * FROM rules_cases LOOP
    sid := pg_temp.snakes('c3-matrix-' || c.real_status || '-' || c.expected, c.real_status);
    SELECT * INTO before FROM public.game_sessions WHERE id = sid;
    PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
    v := public.snakes_end_session(sid, c.expected);
    PERFORM pg_temp.act(NULL);
    SELECT * INTO after FROM public.game_sessions WHERE id = sid;
    IF c.want = 'ended' THEN
      IF v IS DISTINCT FROM jsonb_build_object('ok', true, 'existing', false) THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (1): real %, expected %: answered %',
          c.real_status, c.expected, v;
      END IF;
      IF after.status <> 'abandoned' OR after.abandon_reason IS DISTINCT FROM 'user_initiated'
         OR after.abandoned_at IS NULL OR after.current_turn_user_id IS NOT NULL THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (1): real %, expected %: left status %, reason %, turn %',
          c.real_status, c.expected, after.status, after.abandon_reason, after.current_turn_user_id;
      END IF;
    ELSIF c.want = 'already' THEN
      IF v IS DISTINCT FROM jsonb_build_object('ok', true, 'existing', true) THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (1): real %, expected %: answered %',
          c.real_status, c.expected, v;
      END IF;
      IF after.status <> 'abandoned' OR after.abandon_reason IS DISTINCT FROM before.abandon_reason
         OR after.abandoned_at IS DISTINCT FROM before.abandoned_at THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (1): an abandoned game was written again';
      END IF;
    ELSE
      IF v->>'code' IS DISTINCT FROM c.want OR NOT (v ? 'error') THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (1): real %, expected %: answered %, expected %',
          c.real_status, c.expected, v, c.want;
      END IF;
      IF after.status IS DISTINCT FROM before.status
         OR after.current_turn_user_id IS DISTINCT FROM before.current_turn_user_id
         OR after.winner_user_id IS DISTINCT FROM before.winner_user_id
         OR after.abandon_reason IS DISTINCT FROM before.abandon_reason THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (1): real %, expected %: the refused end changed the game (status % -> %, turn % -> %, winner % -> %)',
          c.real_status, c.expected, before.status, after.status,
          before.current_turn_user_id, after.current_turn_user_id,
          before.winner_user_id, after.winner_user_id;
      END IF;
      -- The positive controls of "unchanged": what the fixture made is there.
      IF c.real_status = 'active' AND after.current_turn_user_id IS NULL THEN
        RAISE EXCEPTION 'fixture (1): the active game has no turn to keep';
      END IF;
      IF c.real_status = 'completed' AND after.winner_user_id IS NULL THEN
        RAISE EXCEPTION 'fixture (1): the completed game has no winner to keep';
      END IF;
    END IF;
    n := n + 1;
  END LOOP;
  IF n <> 8 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): % cases ran, expected 8', n;
  END IF;
END $$;

-- 2  An expected status the function does not take.
DO $$
DECLARE sid uuid; v jsonb; e text;
BEGIN
  sid := pg_temp.snakes('c3-invalid', 'active');
  FOREACH e IN ARRAY ARRAY[NULL, 'completed', 'x'] LOOP
    PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
    v := public.snakes_end_session(sid, e);
    IF v->>'code' IS DISTINCT FROM 'INVALID_INPUT' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (2): expected status % answered %', e, v;
    END IF;
  END LOOP;
  IF (SELECT status FROM public.game_sessions WHERE id = sid) <> 'active'
     OR (SELECT current_turn_user_id FROM public.game_sessions WHERE id = sid) IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): a refused end changed the game';
  END IF;
END $$;

-- 3  No caller, the outsider, an unknown id, another game's id.
DO $$
DECLARE sid uuid; wid uuid; v jsonb;
BEGIN
  wid := pg_temp.hunt('c3-not-snakes', false);
  -- pg_temp.snakes retires the hunt above; make it live again (FIXTURE).
  sid := pg_temp.snakes('c3-callers', 'active');
  UPDATE public.game_sessions SET status = 'invited', abandoned_at = NULL WHERE id = wid;

  PERFORM pg_temp.act(NULL);
  v := public.snakes_end_session(sid, 'active');
  IF v->>'code' IS DISTINCT FROM 'UNAUTHORIZED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (3): no caller answered %', v;
  END IF;
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a03');
  v := public.snakes_end_session(sid, 'active');
  IF v->>'code' IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (3): the outsider answered %', v;
  END IF;
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
  v := public.snakes_end_session(gen_random_uuid(), 'active');
  IF v->>'code' IS DISTINCT FROM 'NOT_FOUND' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (3): an unknown id answered %', v;
  END IF;
  v := public.snakes_end_session(wid, 'invited');
  IF v->>'code' IS DISTINCT FROM 'NOT_FOUND' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (3): a Word Hunt id answered %', v;
  END IF;
  PERFORM pg_temp.act(NULL);
  IF (SELECT status FROM public.game_sessions WHERE id = sid) <> 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (3): a refused caller changed the Snakes game';
  END IF;
  IF (SELECT status FROM public.game_sessions WHERE id = wid) <> 'invited' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (3): the Word Hunt was changed through the Snakes end';
  END IF;
END $$;

-- 4  Who may call the two ends; one function per name; the old declines and
--    the restated invite keep their grants.
DO $$
DECLARE f text;
BEGIN
  FOREACH f IN ARRAY ARRAY[
    'public.snakes_end_session(uuid, text)',
    'public.snakes_decline_session(uuid)',
    'public.word_hunt_end_session(uuid, text)',
    'public.word_hunt_decline_session(uuid)',
    'public.game_invite_create(uuid, text, text, text)'] LOOP
    IF has_function_privilege('anon', f, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (4): anon may execute %', f;
    END IF;
    IF NOT has_function_privilege('authenticated', f, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (4): authenticated may not execute %', f;
    END IF;
    IF EXISTS (SELECT 1 FROM aclexplode((SELECT proacl FROM pg_proc WHERE oid = f::regprocedure)) a
                WHERE a.grantee = 0) THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (4): PUBLIC may execute %', f;
    END IF;
    IF NOT (SELECT prosecdef FROM pg_proc WHERE oid = f::regprocedure) THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (4): % is not SECURITY DEFINER', f;
    END IF;
  END LOOP;
  IF (SELECT count(*) FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
       WHERE n.nspname = 'public'
         AND p.proname IN ('snakes_end_session', 'snakes_decline_session',
                           'word_hunt_end_session', 'word_hunt_decline_session',
                           'game_invite_create')) <> 5 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): a second overload of a game function exists';
  END IF;
END $$;

-- 5  The old function is as it was: it abandons an active game, writing no reason.
DO $$
DECLARE sid uuid; v jsonb;
BEGIN
  sid := pg_temp.snakes('c3-old-decline', 'active');
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
  v := public.snakes_decline_session(sid);
  PERFORM pg_temp.act(NULL);
  IF v IS DISTINCT FROM jsonb_build_object('ok', true, 'existing', false) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): the old decline answered %', v;
  END IF;
  IF (SELECT status FROM public.game_sessions WHERE id = sid) <> 'abandoned'
     OR (SELECT abandon_reason FROM public.game_sessions WHERE id = sid) IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): the old decline changed what it writes';
  END IF;
END $$;

-- 6  A pending push (Task 1) is cancelled by the end.
DO $$
DECLARE sid uuid; v jsonb; n int;
BEGIN
  sid := pg_temp.snakes('c3-end-push', 'active');
  PERFORM pg_temp.roll(sid, '00000000-0000-0000-0000-0000000c3a02');
  SELECT count(*) INTO n FROM public.scheduled_notifications
   WHERE status = 'pending' AND metadata->>'type' = 'game_turn'
     AND metadata->>'session_id' = sid::text;
  IF n <> 1 THEN
    RAISE EXCEPTION 'fixture (6): the roll left % pending game_turn rows, expected 1', n;
  END IF;
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a02');
  v := public.snakes_end_session(sid, 'active');
  PERFORM pg_temp.act(NULL);
  IF v IS DISTINCT FROM jsonb_build_object('ok', true, 'existing', false) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): the end answered %', v;
  END IF;
  SELECT count(*) INTO n FROM public.scheduled_notifications
   WHERE status = 'pending' AND metadata->>'type' = 'game_turn'
     AND metadata->>'session_id' = sid::text;
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): % game_turn row(s) still pending after the end', n;
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- WORD HUNT: word_hunt_end_session; word_hunt_decline_session as it was
-- ---------------------------------------------------------------------

-- A Word Hunt a made, in the state named: 'invited'; 'active_none' (b
-- accepted, nobody started); 'active_started' (b started: an attempt in
-- progress, b's); 'active_over' (a started and gave up: an attempt over,
-- a's); 'completed' (FIXTURE: as the end of both attempts leaves it);
-- 'abandoned' (FIXTURE: as a lapse leaves it, no reason written).
CREATE FUNCTION pg_temp.hunt_in(p_key text, p_state text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v jsonb; sid uuid;
BEGIN
  sid := pg_temp.hunt(p_key, p_state <> 'invited');
  IF p_state = 'active_started' THEN
    PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a02');
    v := public.word_hunt_start(sid);
    IF v ? 'error' THEN RAISE EXCEPTION 'fixture: b could not start: %', v; END IF;
  ELSIF p_state = 'active_over' THEN
    PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
    v := public.word_hunt_start(sid);
    IF v ? 'error' THEN RAISE EXCEPTION 'fixture: a could not start: %', v; END IF;
    v := public.word_hunt_give_up(sid);
    IF v ? 'error' THEN RAISE EXCEPTION 'fixture: a could not give up: %', v; END IF;
  END IF;
  PERFORM pg_temp.act(NULL);
  IF p_state = 'completed' THEN
    UPDATE public.game_sessions SET status = 'completed', completed_at = now() WHERE id = sid;
  ELSIF p_state = 'abandoned' THEN
    UPDATE public.game_sessions SET status = 'abandoned', abandoned_at = now() WHERE id = sid;
  END IF;
  IF (SELECT status FROM public.game_sessions WHERE id = sid)
     IS DISTINCT FROM split_part(p_state, '_', 1) THEN
    RAISE EXCEPTION 'fixture: the Word Hunt is not %', p_state;
  END IF;
  IF (p_state IN ('active_started', 'active_over'))
     <> EXISTS (SELECT 1 FROM public.word_hunt_attempts WHERE session_id = sid) THEN
    RAISE EXCEPTION 'fixture: the Word Hunt in % has the wrong attempts', p_state;
  END IF;
  RETURN sid;
END $$;

-- A hunt's row and its attempts, as one comparable value.
CREATE FUNCTION pg_temp.hunt_row(p_sid uuid) RETURNS jsonb LANGUAGE sql AS $$
  SELECT jsonb_build_object(
    'status', s.status, 'abandon_reason', s.abandon_reason,
    'abandoned_at', s.abandoned_at, 'turn', s.current_turn_user_id,
    'attempts', (SELECT coalesce(jsonb_agg(jsonb_build_object(
                   'user', a.user_id, 'status', a.status) ORDER BY a.user_id), '[]'::jsonb)
                   FROM public.word_hunt_attempts a WHERE a.session_id = s.id))
  FROM public.game_sessions s WHERE s.id = p_sid;
$$;

CREATE TEMP TABLE hunt_cases(
  real_state text, expected text, want text
) ON COMMIT DROP;
INSERT INTO hunt_cases VALUES
  ('invited',        'invited', 'ended'),
  ('invited',        'active',  'STATE_CHANGED'),
  ('active_none',    'invited', 'STATE_CHANGED'),
  ('active_none',    'active',  'ended'),
  ('active_started', 'invited', 'STATE_CHANGED'),
  ('active_started', 'active',  'GAME_IN_PROGRESS'),
  ('active_over',    'invited', 'STATE_CHANGED'),
  ('active_over',    'active',  'GAME_IN_PROGRESS'),
  ('completed',      'invited', 'already'),
  ('completed',      'active',  'already'),
  ('abandoned',      'invited', 'already'),
  ('abandoned',      'active',  'already');

-- 7  The matrix: each expected status against each real state; the reply and
--    the row left.
DO $$
DECLARE
  c record;
  sid uuid;
  v jsonb;
  n int := 0;
  before jsonb;
  after jsonb;
BEGIN
  IF (SELECT count(*) FROM hunt_cases) <> 12 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (7): the matrix has % cases, expected 12',
      (SELECT count(*) FROM hunt_cases);
  END IF;
  FOR c IN SELECT * FROM hunt_cases LOOP
    sid := pg_temp.hunt_in('c3-hunt-' || c.real_state || '-' || c.expected, c.real_state);
    before := pg_temp.hunt_row(sid);
    PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
    v := public.word_hunt_end_session(sid, c.expected);
    PERFORM pg_temp.act(NULL);
    after := pg_temp.hunt_row(sid);
    IF c.want = 'ended' THEN
      IF v IS DISTINCT FROM jsonb_build_object('ok', true, 'existing', false) THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (7): real %, expected %: answered %',
          c.real_state, c.expected, v;
      END IF;
      IF after->>'status' <> 'abandoned' OR after->>'abandon_reason' IS DISTINCT FROM 'user_initiated'
         OR after->'abandoned_at' = 'null'::jsonb OR after->'turn' <> 'null'::jsonb THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (7): real %, expected %: left %', c.real_state, c.expected, after;
      END IF;
    ELSIF c.want = 'already' THEN
      IF v IS DISTINCT FROM jsonb_build_object('ok', true, 'existing', true) THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (7): real %, expected %: answered %',
          c.real_state, c.expected, v;
      END IF;
      IF after IS DISTINCT FROM before THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (7): real %, expected %: a hunt that is over was written: % -> %',
          c.real_state, c.expected, before, after;
      END IF;
    ELSE
      IF v->>'code' IS DISTINCT FROM c.want OR NOT (v ? 'error') THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (7): real %, expected %: answered %, expected %',
          c.real_state, c.expected, v, c.want;
      END IF;
      IF after IS DISTINCT FROM before THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (7): real %, expected %: the refused end changed the hunt: % -> %',
          c.real_state, c.expected, before, after;
      END IF;
    END IF;
    n := n + 1;
  END LOOP;
  IF n <> 12 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (7): % cases ran, expected 12', n;
  END IF;
END $$;

-- 8  An expected status it does not take; no caller, the outsider, an unknown
--    id, another game's id. Nothing changed in any.
DO $$
DECLARE wid uuid; sid uuid; v jsonb; e text; before jsonb;
BEGIN
  sid := pg_temp.snakes('c3-hunt-not-hunt', 'invited');
  wid := pg_temp.hunt_in('c3-hunt-refusals', 'active_none');
  -- pg_temp.hunt retired the Snakes game above; make it live again (FIXTURE).
  UPDATE public.game_sessions SET status = 'invited', abandoned_at = NULL WHERE id = sid;
  before := pg_temp.hunt_row(wid);
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
  FOREACH e IN ARRAY ARRAY[NULL, 'completed', 'x'] LOOP
    v := public.word_hunt_end_session(wid, e);
    IF v->>'code' IS DISTINCT FROM 'INVALID_INPUT' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (8): expected status % answered %', e, v;
    END IF;
  END LOOP;
  v := public.word_hunt_end_session(gen_random_uuid(), 'active');
  IF v->>'code' IS DISTINCT FROM 'NOT_FOUND' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): an unknown id answered %', v;
  END IF;
  v := public.word_hunt_end_session(sid, 'invited');
  IF v->>'code' IS DISTINCT FROM 'NOT_FOUND' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): a Snakes id answered %', v;
  END IF;
  PERFORM pg_temp.act(NULL);
  v := public.word_hunt_end_session(wid, 'active');
  IF v->>'code' IS DISTINCT FROM 'UNAUTHORIZED' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): no caller answered %', v;
  END IF;
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a03');
  v := public.word_hunt_end_session(wid, 'active');
  IF v->>'code' IS DISTINCT FROM 'FORBIDDEN' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): the outsider answered %', v;
  END IF;
  PERFORM pg_temp.act(NULL);
  IF pg_temp.hunt_row(wid) IS DISTINCT FROM before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): a refused end changed the hunt';
  END IF;
  IF (SELECT status FROM public.game_sessions WHERE id = sid) <> 'invited' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): the Snakes game was changed through the Word Hunt end';
  END IF;
END $$;

-- 9  THE OLD FUNCTION IS AS IT WAS: word_hunt_decline_session refuses an
--    accepted hunt nobody has started (the old app's Cancel invitation
--    crossing a Join), declines an invitation, and is one decline for a hunt
--    that is over.
DO $$
DECLARE sid uuid; v jsonb; before jsonb;
BEGIN
  sid := pg_temp.hunt_in('c3-old-decline-active', 'active_none');
  before := pg_temp.hunt_row(sid);
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
  v := public.word_hunt_decline_session(sid);
  PERFORM pg_temp.act(NULL);
  IF v->>'code' IS DISTINCT FROM 'GAME_IN_PROGRESS' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (9): the old decline ended an accepted hunt: %', v;
  END IF;
  IF pg_temp.hunt_row(sid) IS DISTINCT FROM before OR before->>'status' <> 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (9): the old decline changed an accepted hunt';
  END IF;

  sid := pg_temp.hunt_in('c3-old-decline-invite', 'invited');
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a02');
  v := public.word_hunt_decline_session(sid);
  PERFORM pg_temp.act(NULL);
  IF v IS DISTINCT FROM jsonb_build_object('ok', true, 'existing', false)
     OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'abandoned'
     OR (SELECT abandon_reason FROM public.game_sessions WHERE id = sid)
        IS DISTINCT FROM 'user_initiated' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (9): the old decline of an invitation answered %', v;
  END IF;

  sid := pg_temp.hunt_in('c3-old-decline-done', 'completed');
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
  v := public.word_hunt_decline_session(sid);
  PERFORM pg_temp.act(NULL);
  IF v IS DISTINCT FROM jsonb_build_object('ok', true, 'existing', true)
     OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'completed' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (9): the old decline of a completed hunt answered %', v;
  END IF;
END $$;

-- 10 The Join's pending push (Task 1) is cancelled when the hunt is ended.
DO $$
DECLARE sid uuid; v jsonb; n int;
BEGIN
  sid := pg_temp.hunt_in('c3-hunt-end-push', 'active_none');
  SELECT count(*) INTO n FROM public.scheduled_notifications
   WHERE status = 'pending' AND metadata->>'type' = 'game_turn'
     AND metadata->>'session_id' = sid::text
     AND user_id = '00000000-0000-0000-0000-0000000c3a01';
  IF n <> 1 THEN
    RAISE EXCEPTION 'fixture (10): the Join left % pending game_turn rows for the inviter, expected 1', n;
  END IF;
  -- The joiner ends it: the inviter's push goes with the game, not with
  -- the actor's own cancel.
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a02');
  v := public.word_hunt_end_session(sid, 'active');
  PERFORM pg_temp.act(NULL);
  IF v IS DISTINCT FROM jsonb_build_object('ok', true, 'existing', false) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (10): the end answered %', v;
  END IF;
  SELECT count(*) INTO n FROM public.scheduled_notifications
   WHERE status = 'pending' AND metadata->>'type' = 'game_turn'
     AND metadata->>'session_id' = sid::text;
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (10): % game_turn row(s) still pending after the end', n;
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- THE GENERIC INVITE: game_invite_create
-- ---------------------------------------------------------------------

-- 11 Snakes and Ladders through the generic invite has its board, and plays.
DO $$
DECLARE sid uuid; v jsonb;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
  v := public.game_invite_create('00000000-0000-0000-0000-0000000c3ae1',
                                 'snakes_and_ladders', 'c3-inv-snakes');
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM false OR NOT (v ? 'session_id') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11): the generic Snakes invite answered %', v;
  END IF;
  sid := (v->>'session_id')::uuid;
  IF NOT EXISTS (SELECT 1 FROM public.game_sessions s
                   JOIN public.snakes_boards b ON b.version = s.board_version
                  WHERE s.id = sid AND s.game_type = 'snakes_and_ladders'
                    AND s.status = 'invited') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11): the generic Snakes invite has no board (board_version %)',
      (SELECT board_version FROM public.game_sessions WHERE id = sid);
  END IF;
  -- What the insert did on the side, as on the old path: the chat card and
  -- the invitation's push.
  IF NOT EXISTS (SELECT 1 FROM public.messages WHERE game_session_id = sid) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11): the generic Snakes invite has no chat card';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.scheduled_notifications
                  WHERE metadata->>'type' = 'game_invite' AND metadata->>'session_id' = sid::text
                    AND user_id = '00000000-0000-0000-0000-0000000c3a02') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11): the generic Snakes invite queued no invitation push';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.session_idempotency_keys
                  WHERE key = 'c3-inv-snakes' AND session_id = sid) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11): the generic Snakes invite kept no idempotency key';
  END IF;
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a02');
  v := public.snakes_accept_session(sid);
  IF v ? 'error' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11): the generic Snakes invite could not be joined: %', v;
  END IF;
  -- pg_temp.roll raises unless the roll answers ok (never NOT_FOUND).
  PERFORM pg_temp.roll(sid, '00000000-0000-0000-0000-0000000c3a02');
END $$;

-- 12 Word Hunt through the generic invite has its puzzle.
DO $$
DECLARE sid uuid; v jsonb;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
  v := public.game_invite_create('00000000-0000-0000-0000-0000000c3ae1',
                                 'word_hunt', 'c3-inv-hunt');
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' OR (v->>'existing')::boolean IS DISTINCT FROM false OR NOT (v ? 'session_id') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (12): the generic Word Hunt invite answered %', v;
  END IF;
  sid := (v->>'session_id')::uuid;
  IF NOT EXISTS (SELECT 1 FROM public.word_hunt_puzzles WHERE session_id = sid) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (12): the generic Word Hunt invite has no puzzle';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.messages WHERE game_session_id = sid)
     OR NOT EXISTS (SELECT 1 FROM public.scheduled_notifications
                     WHERE metadata->>'type' = 'game_invite' AND metadata->>'session_id' = sid::text) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (12): the generic Word Hunt invite lost its chat card or its push';
  END IF;
END $$;

-- 13 The same key again is the same game; the same key for another game is refused.
DO $$
DECLARE sid uuid; v jsonb; t text;
BEGIN
  sid := (SELECT session_id FROM public.session_idempotency_keys WHERE key = 'c3-inv-hunt');
  IF sid IS NULL THEN RAISE EXCEPTION 'fixture (13): block 12 kept no key'; END IF;
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
  v := public.game_invite_create('00000000-0000-0000-0000-0000000c3ae1',
                                 'word_hunt', 'c3-inv-hunt');
  IF v IS DISTINCT FROM jsonb_build_object('session_id', sid, 'existing', true) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (13): the same key again answered %', v;
  END IF;
  sid := (SELECT session_id FROM public.session_idempotency_keys WHERE key = 'c3-inv-snakes');
  IF sid IS NULL THEN RAISE EXCEPTION 'fixture (13): block 11 kept no key'; END IF;
  v := public.game_invite_create('00000000-0000-0000-0000-0000000c3ae1',
                                 'snakes_and_ladders', 'c3-inv-snakes');
  IF v IS DISTINCT FROM jsonb_build_object('session_id', sid, 'existing', true) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (13): the same Snakes key again answered %', v;
  END IF;
  FOREACH t IN ARRAY ARRAY['snakes_and_ladders', 'mirror'] LOOP
    v := public.game_invite_create('00000000-0000-0000-0000-0000000c3ae1', t, 'c3-inv-hunt');
    IF NOT (v ? 'error') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (13): the Word Hunt key made a % game: %', t, v;
    END IF;
  END LOOP;
  v := public.game_invite_create('00000000-0000-0000-0000-0000000c3ae1', 'word_hunt', 'c3-inv-snakes');
  PERFORM pg_temp.act(NULL);
  IF NOT (v ? 'error') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (13): the Snakes key made a Word Hunt: %', v;
  END IF;
END $$;

-- 14 Both games are still allowed through the generic invite.
DO $$
BEGIN
  IF NOT public.game_invite_type_allowed('snakes_and_ladders')
     OR NOT public.game_invite_type_allowed('word_hunt') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (14): the allowlist changed';
  END IF;
END $$;


-- 15 The generic invite's own checks still come first for both games: a tone
--    it does not take is INVALID_INPUT and makes nothing (the block that
--    hands the two games to their own create sits after them).
DO $$
DECLARE v jsonb; t text; n_before int;
BEGIN
  PERFORM pg_temp.fresh();
  n_before := (SELECT count(*) FROM public.game_sessions
                WHERE relationship_id = '00000000-0000-0000-0000-0000000c3ae1');
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000c3a01');
  FOREACH t IN ARRAY ARRAY['snakes_and_ladders', 'word_hunt'] LOOP
    v := public.game_invite_create('00000000-0000-0000-0000-0000000c3ae1', t,
                                   'c3-inv-bad-tone-' || t, 'x');
    IF v->>'code' IS DISTINCT FROM 'INVALID_INPUT' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (15): % with a tone it does not take answered %', t, v;
    END IF;
  END LOOP;
  PERFORM pg_temp.act(NULL);
  IF (SELECT count(*) FROM public.game_sessions
       WHERE relationship_id = '00000000-0000-0000-0000-0000000c3ae1') <> n_before
     OR EXISTS (SELECT 1 FROM public.session_idempotency_keys WHERE key LIKE 'c3-inv-bad-tone-%') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (15): a refused invite made a game';
  END IF;
END $$;

-- 16 Through the generic invite, neither game can be made by an outsider, in
--    a paused couple or in an archived chat; nothing is created.
INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000c3a04'),
  ('00000000-0000-0000-0000-0000000c3a05'),
  ('00000000-0000-0000-0000-0000000c3a06'),
  ('00000000-0000-0000-0000-0000000c3a07') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-0000000c3a04', '+15554553004', 'RulesPausedA'),
  ('00000000-0000-0000-0000-0000000c3a05', '+15554553005', 'RulesPausedB'),
  ('00000000-0000-0000-0000-0000000c3a06', '+15554553006', 'RulesArchivedA'),
  ('00000000-0000-0000-0000-0000000c3a07', '+15554553007', 'RulesArchivedB')
  ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships(id, user_a, user_b, status) VALUES
  ('00000000-0000-0000-0000-0000000c3ae2',
   '00000000-0000-0000-0000-0000000c3a04', '00000000-0000-0000-0000-0000000c3a05', 'paused')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships(id, user_a, user_b, status, chat_archived_at) VALUES
  ('00000000-0000-0000-0000-0000000c3ae3',
   '00000000-0000-0000-0000-0000000c3a06', '00000000-0000-0000-0000-0000000c3a07', 'active', now())
ON CONFLICT (id) DO NOTHING;

DO $$
DECLARE v jsonb; t text; c record; n_before int;
BEGIN
  IF (SELECT status FROM public.relationships WHERE id = '00000000-0000-0000-0000-0000000c3ae2') <> 'paused'
     OR (SELECT chat_archived_at FROM public.relationships WHERE id = '00000000-0000-0000-0000-0000000c3ae3') IS NULL THEN
    RAISE EXCEPTION 'fixture (16): the paused couple or the archived chat is not there';
  END IF;
  PERFORM pg_temp.fresh();
  n_before := (SELECT count(*) FROM public.game_sessions
                WHERE relationship_id IN ('00000000-0000-0000-0000-0000000c3ae1',
                                          '00000000-0000-0000-0000-0000000c3ae2',
                                          '00000000-0000-0000-0000-0000000c3ae3'));
  FOR c IN SELECT * FROM (VALUES
      ('outsider', '00000000-0000-0000-0000-0000000c3a03'::uuid, '00000000-0000-0000-0000-0000000c3ae1'::uuid),
      ('paused',   '00000000-0000-0000-0000-0000000c3a04'::uuid, '00000000-0000-0000-0000-0000000c3ae2'::uuid),
      ('archived', '00000000-0000-0000-0000-0000000c3a06'::uuid, '00000000-0000-0000-0000-0000000c3ae3'::uuid)
    ) x(who, caller, rel) LOOP
    FOREACH t IN ARRAY ARRAY['snakes_and_ladders', 'word_hunt'] LOOP
      PERFORM pg_temp.act(c.caller);
      v := public.game_invite_create(c.rel, t, 'c3-inv-' || c.who || '-' || t);
      PERFORM pg_temp.act(NULL);
      IF v->>'code' IS DISTINCT FROM 'FORBIDDEN' THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (16): % made a % game: %', c.who, t, v;
      END IF;
    END LOOP;
  END LOOP;
  IF (SELECT count(*) FROM public.game_sessions
       WHERE relationship_id IN ('00000000-0000-0000-0000-0000000c3ae1',
                                 '00000000-0000-0000-0000-0000000c3ae2',
                                 '00000000-0000-0000-0000-0000000c3ae3')) <> n_before
     OR EXISTS (SELECT 1 FROM public.session_idempotency_keys
                 WHERE key IN ('c3-inv-outsider-snakes_and_ladders', 'c3-inv-outsider-word_hunt',
                               'c3-inv-paused-snakes_and_ladders', 'c3-inv-paused-word_hunt',
                               'c3-inv-archived-snakes_and_ladders', 'c3-inv-archived-word_hunt')) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (16): a refused invite made a game';
  END IF;
END $$;

ROLLBACK;
