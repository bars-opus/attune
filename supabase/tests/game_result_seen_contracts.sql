-- A finished game's result on the recipient's screen cancels their pending
-- "Your game has finished" push.
--
-- These contracts pin 20261201100070_game_result_seen.sql:
-- public.game_result_seen(p_session_id) cancels the CALLER's pending game
-- push for a session that is completed and theirs, through File A's own
-- cancel (20261201100020), and does nothing else. Each RAISE names the
-- block it protects.
--
-- Callers are set through request.jwt.claims (pg_temp.act). Every call of
-- game_result_seen is made under the authenticated role, as the phone makes
-- it. EVERY READ of the queue is made as the table owner:
-- scheduled_notifications has row security and no policy, so a player-side
-- read would see nothing. Each block asserts a row exists before it asserts
-- what happened to it. Fixtures are copied from game_turn_push_contracts.sql
-- (this file stands alone).
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000a5b01'),
  ('00000000-0000-0000-0000-0000000a5b02'),
  ('00000000-0000-0000-0000-0000000a5b03') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name, timezone) VALUES
  ('00000000-0000-0000-0000-0000000a5b01', '+15554550601', 'Wilhelmina', NULL),
  ('00000000-0000-0000-0000-0000000a5b02', '+15554550602', 'Bartholomew', NULL),
  ('00000000-0000-0000-0000-0000000a5b03', '+15554550603', 'Outsider', NULL)
  ON CONFLICT (id) DO NOTHING;
-- No settings row (pushes on), no quiet state, no presence.
DELETE FROM public.notification_settings
 WHERE user_id IN ('00000000-0000-0000-0000-0000000a5b01',
                   '00000000-0000-0000-0000-0000000a5b02');
DELETE FROM public.quiet_states
 WHERE user_id IN ('00000000-0000-0000-0000-0000000a5b01',
                   '00000000-0000-0000-0000-0000000a5b02');
DELETE FROM public.chat_presence
 WHERE user_id IN ('00000000-0000-0000-0000-0000000a5b01',
                   '00000000-0000-0000-0000-0000000a5b02');

-- a and b are the couple (a is user_a); their chat is open.
INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000a5be1',
        '00000000-0000-0000-0000-0000000a5b01',
        '00000000-0000-0000-0000-0000000a5b02', 'active')
ON CONFLICT (id) DO NOTHING;

-- The caller for what follows; NULL clears it (no signed-in caller).
CREATE FUNCTION pg_temp.act(p_user uuid) RETURNS void
LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims',
    CASE WHEN p_user IS NULL THEN ''
         ELSE json_build_object('sub', p_user, 'role', 'authenticated')::text END,
    true);
$$;

-- The pending game_turn rows of one session, read as the table owner.
CREATE FUNCTION pg_temp.pending(p_session uuid)
RETURNS SETOF public.scheduled_notifications LANGUAGE sql AS $$
  SELECT * FROM public.scheduled_notifications
   WHERE status = 'pending'
     AND metadata->>'type' = 'game_turn'
     AND metadata->>'session_id' = p_session::text
   ORDER BY created_at, id;
$$;

-- Every game_turn row of one session, whatever its status.
CREATE FUNCTION pg_temp.turn_rows(p_session uuid)
RETURNS SETOF public.scheduled_notifications LANGUAGE sql AS $$
  SELECT * FROM public.scheduled_notifications
   WHERE metadata->>'type' = 'game_turn'
     AND metadata->>'session_id' = p_session::text
   ORDER BY created_at, id;
$$;

-- An Etc/GMT zone in which the real now() is p_hour:xx local
-- (copied from quiet_hours_contracts.sql).
CREATE FUNCTION pg_temp.zone_at(p_hour int) RETURNS text LANGUAGE sql AS $$
  SELECT CASE WHEN n = 0 THEN 'Etc/GMT'
              WHEN n > 0 THEN 'Etc/GMT-' || n
              ELSE 'Etc/GMT+' || (-n) END
  FROM (SELECT CASE WHEN m > 12 THEN m - 24 ELSE m END AS n
        FROM (SELECT (((p_hour - extract(hour FROM now() AT TIME ZONE 'UTC')::int) % 24) + 24) % 24 AS m) a) b $$;

-- FIXTURE, not a product path: age this couple's recent games out of the
-- five-an-hour limiter, which no block here is testing.
CREATE FUNCTION pg_temp.unthrottle() RETURNS void LANGUAGE sql AS $$
  UPDATE public.game_sessions
     SET created_at = created_at - interval '2 hours'
   WHERE relationship_id = '00000000-0000-0000-0000-0000000a5be1'
     AND created_at > now() - interval '1 hour';
$$;

-- game_result_seen as the phone calls it: as p_user (NULL: nobody signed
-- in), under the authenticated role.
CREATE FUNCTION pg_temp.seen(p_session uuid, p_user uuid) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.act(p_user);
  SET LOCAL ROLE authenticated;
  PERFORM public.game_result_seen(p_session);
  RESET ROLE;
END $$;

-- A Snakes and Ladders game a made and b joined (b holds the opening roll).
CREATE FUNCTION pg_temp.snakes_game(p_key text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v jsonb; sid uuid;
BEGIN
  PERFORM pg_temp.unthrottle();
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000a5b01');
  v := public.snakes_create_session('00000000-0000-0000-0000-0000000a5be1', p_key);
  IF v ? 'error' THEN
    RAISE EXCEPTION 'fixture: could not create a Snakes game (%): %', p_key, v;
  END IF;
  sid := (v->>'session_id')::uuid;
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000a5b02');
  v := public.snakes_accept_session(sid);
  IF v ? 'error' THEN
    RAISE EXCEPTION 'fixture: b could not join the Snakes game: %', v;
  END IF;
  RETURN sid;
END $$;

-- A Snakes and Ladders game a won with the winning roll (block 5's fixture
-- in game_turn_push_contracts.sql): one 'ended' row is pending for b.
CREATE FUNCTION pg_temp.snakes_won(p_key text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5b01';
  b uuid := '00000000-0000-0000-0000-0000000a5b02';
  sid uuid;
  v jsonb;
  r public.scheduled_notifications%ROWTYPE;
  v_tries int := 0;
BEGIN
  sid := pg_temp.snakes_game(p_key);
  -- a to move from 99: only a 1 wins. Roll until it lands, handing the turn
  -- back as the owner between tries.
  LOOP
    v_tries := v_tries + 1;
    IF v_tries > 80 THEN
      RAISE EXCEPTION 'fixture: never rolled a 1 in 80 attempts';
    END IF;
    UPDATE public.game_session_rounds
       SET created_at = created_at - interval '5 seconds'
     WHERE session_id = sid;
    UPDATE public.game_sessions
       SET current_turn_user_id = a, board_position_a = 99, board_position_b = 0
     WHERE id = sid;
    PERFORM pg_temp.act(a);
    v := public.snakes_roll_die(sid, (SELECT current_round FROM public.game_sessions WHERE id = sid));
    IF v ? 'error' THEN
      RAISE EXCEPTION 'fixture: a''s roll from 99 failed: %', v;
    END IF;
    EXIT WHEN coalesce((v->>'won')::boolean, false);
  END LOOP;
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'completed' THEN
    RAISE EXCEPTION 'fixture: the winning roll did not complete the game';
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.id IS NULL OR r.user_id IS DISTINCT FROM b OR r.metadata->>'kind' IS DISTINCT FROM 'ended'
     OR (SELECT count(*) FROM pg_temp.pending(sid)) <> 1 THEN
    RAISE EXCEPTION 'fixture: the win did not leave exactly one ended row pending for b';
  END IF;
  RETURN sid;
END $$;

-- ---------------------------------------------------------------------
-- 1  SEEN CANCELS. b, the partner who did not roll, has the result on
--    screen: b's pending 'ended' row is cancelled, and nothing is added.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  b uuid := '00000000-0000-0000-0000-0000000a5b02';
  sid uuid;
  r public.scheduled_notifications%ROWTYPE;
  n_rows int;
BEGIN
  sid := pg_temp.snakes_won('seen-1');
  SELECT * INTO r FROM pg_temp.pending(sid);
  SELECT count(*) INTO n_rows FROM pg_temp.turn_rows(sid);

  PERFORM pg_temp.seen(sid, b);

  IF EXISTS (SELECT 1 FROM pg_temp.pending(sid)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): b saw the result and % push(es) are still pending',
      (SELECT count(*) FROM pg_temp.pending(sid));
  END IF;
  SELECT * INTO r FROM public.scheduled_notifications WHERE id = r.id;
  IF r.status IS DISTINCT FROM 'cancelled' OR r.last_error IS DISTINCT FROM 'game_moved' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): the ended row reads % / %, not cancelled / game_moved',
      r.status, r.last_error;
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_rows THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): seeing the result added a row';
  END IF;
  -- Said again (a second report): nothing, and no error.
  PERFORM pg_temp.seen(sid, b);
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_rows THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): a second report added a row';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 2  ONLY THE CALLER'S OWN. The actor, an outsider and nobody signed in
--    leave b's row pending, and raise nothing. The outsider's own row
--    (FIXTURE: a stale row put in by the owner; no path queues one) is not
--    touched either: an outsider is answered with nothing.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5b01';
  b uuid := '00000000-0000-0000-0000-0000000a5b02';
  c uuid := '00000000-0000-0000-0000-0000000a5b03';
  sid uuid;
  v_b_row uuid;
  v_c_row uuid;
BEGIN
  sid := pg_temp.snakes_won('seen-2');
  SELECT id INTO v_b_row FROM pg_temp.pending(sid);
  RESET ROLE;
  INSERT INTO public.scheduled_notifications (user_id, notification_type, scheduled_for, status, metadata)
  VALUES (c, 'immediate', now() + interval '60 seconds', 'pending',
          jsonb_build_object('type', 'game_turn', 'kind', 'ended', 'session_id', sid))
  RETURNING id INTO v_c_row;

  PERFORM pg_temp.seen(sid, a);
  PERFORM pg_temp.seen(sid, c);
  PERFORM pg_temp.seen(sid, NULL);

  IF (SELECT status FROM public.scheduled_notifications WHERE id = v_b_row) IS DISTINCT FROM 'pending' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): the actor, an outsider or nobody cancelled b''s push';
  END IF;
  IF (SELECT status FROM public.scheduled_notifications WHERE id = v_c_row) IS DISTINCT FROM 'pending' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): an outsider''s call wrote to the queue';
  END IF;
  -- Control: b's own call cancels b's row, and still not the outsider's.
  PERFORM pg_temp.seen(sid, b);
  IF (SELECT status FROM public.scheduled_notifications WHERE id = v_b_row) IS DISTINCT FROM 'cancelled' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2 control): b''s own call did not cancel b''s push';
  END IF;
  IF (SELECT status FROM public.scheduled_notifications WHERE id = v_c_row) IS DISTINCT FROM 'pending' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): b''s call cancelled someone else''s row';
  END IF;
  DELETE FROM public.scheduled_notifications WHERE id = v_c_row;
END $$;

-- ---------------------------------------------------------------------
-- 3  ONLY A FINISHED GAME. Looking at a game in play never silences
--    "Your move". An abandoned game and an unknown id: nothing, no error.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5b01';
  b uuid := '00000000-0000-0000-0000-0000000a5b02';
  sid uuid;
  sid_gone uuid;
  v jsonb;
  r public.scheduled_notifications%ROWTYPE;
  v_rows text;
BEGIN
  sid := pg_temp.snakes_game('seen-3');
  -- b rolls: the turn passes to a, whose 'turn' row is pending.
  UPDATE public.game_sessions SET board_position_a = 0, board_position_b = 0 WHERE id = sid;
  PERFORM pg_temp.act(b);
  v := public.snakes_roll_die(sid, (SELECT current_round FROM public.game_sessions WHERE id = sid));
  IF v ? 'error' OR (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'fixture (3): b''s roll failed or ended the game: %', v;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.id IS NULL OR r.user_id IS DISTINCT FROM a OR r.metadata->>'kind' IS DISTINCT FROM 'turn' THEN
    RAISE EXCEPTION 'fixture (3): no turn row is pending for a';
  END IF;

  PERFORM pg_temp.seen(sid, a);
  IF (SELECT status FROM public.scheduled_notifications WHERE id = r.id) IS DISTINCT FROM 'pending' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (3): a looked at a game in play and its "Your move" push was cancelled';
  END IF;

  -- An abandoned game: a declines; every pending row was cancelled by it.
  PERFORM pg_temp.act(a);
  PERFORM public.snakes_decline_session(sid);
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'abandoned' THEN
    RAISE EXCEPTION 'fixture (3): the game was not abandoned';
  END IF;
  SELECT string_agg(id::text || status, ',' ORDER BY id) INTO v_rows FROM pg_temp.turn_rows(sid);
  PERFORM pg_temp.seen(sid, a);
  PERFORM pg_temp.seen(sid, b);
  IF (SELECT string_agg(id::text || status, ',' ORDER BY id) FROM pg_temp.turn_rows(sid)) IS DISTINCT FROM v_rows THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (3): a report on an abandoned game changed the queue';
  END IF;

  -- An unknown id, and no id.
  PERFORM pg_temp.seen(gen_random_uuid(), b);
  PERFORM pg_temp.seen(NULL, b);
END $$;

-- ---------------------------------------------------------------------
-- 4  A ROW DEFERRED BY THE REAL QUIET GUARD IS CANCELLED TOO. A Word Hunt
--    a finishes last at 23:00 b's time: not live (no rounds, no presence),
--    so b's 'ended' row waits for 08:00, still pending; b's report cancels it.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5b01';
  b uuid := '00000000-0000-0000-0000-0000000a5b02';
  rel uuid := '00000000-0000-0000-0000-0000000a5be1';
  v_tz text := pg_temp.zone_at(23);
  sid uuid;
  v jsonb;
  r public.scheduled_notifications%ROWTYPE;
BEGIN
  UPDATE public.users SET timezone = v_tz WHERE id = b;
  PERFORM pg_temp.unthrottle();
  PERFORM pg_temp.act(a);
  v := public.word_hunt_create_session(rel, 'seen-wh-quiet');
  sid := (v->>'session_id')::uuid;
  IF sid IS NULL THEN
    RAISE EXCEPTION 'fixture (4): could not create the hunt: %', v;
  END IF;
  PERFORM pg_temp.act(b);
  PERFORM public.word_hunt_accept_session(sid);
  PERFORM public.word_hunt_start(sid);
  PERFORM public.word_hunt_give_up(sid);
  PERFORM pg_temp.act(a);
  PERFORM public.word_hunt_start(sid);
  PERFORM public.word_hunt_give_up(sid);
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'completed' THEN
    RAISE EXCEPTION 'fixture (4): a''s give-up did not complete the hunt';
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.id IS NULL OR r.user_id IS DISTINCT FROM b OR r.metadata->>'kind' IS DISTINCT FROM 'ended' THEN
    RAISE EXCEPTION 'fixture (4): the hunt''s end queued no ended row for b';
  END IF;
  IF (r.metadata->>'quiet_deferred') IS DISTINCT FROM 'true'
     OR (r.scheduled_for AT TIME ZONE v_tz)
        IS DISTINCT FROM ((now() AT TIME ZONE v_tz)::date + 1) + time '08:00' THEN
    RAISE EXCEPTION 'fixture (4): the ended row was not deferred to 08:00 (due % local, %)',
      r.scheduled_for AT TIME ZONE v_tz, r.metadata;
  END IF;

  PERFORM pg_temp.seen(sid, b);
  IF (SELECT status FROM public.scheduled_notifications WHERE id = r.id) IS DISTINCT FROM 'cancelled' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): a deferred ended row was not cancelled by its recipient''s report';
  END IF;
  UPDATE public.users SET timezone = NULL WHERE id = b;
END $$;

-- ---------------------------------------------------------------------
-- 5  WHO MAY CALL. authenticated, and nobody else; SECURITY DEFINER with
--    search_path '' and lock_timeout 250ms, which does not leak into the
--    caller's session; File A's two functions still are not granted.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  b uuid := '00000000-0000-0000-0000-0000000a5b02';
  v_fn regprocedure := 'public.game_result_seen(uuid)'::regprocedure;
  v_proc pg_proc%ROWTYPE;
  v_role text;
  v_fn_a text;
BEGIN
  IF NOT has_function_privilege('authenticated', v_fn, 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): authenticated cannot execute game_result_seen';
  END IF;
  IF has_function_privilege('anon', v_fn, 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): anon can execute game_result_seen';
  END IF;
  SELECT * INTO v_proc FROM pg_proc WHERE oid = v_fn;
  -- A NULL acl is the default, which grants PUBLIC.
  IF v_proc.proacl IS NULL OR EXISTS (
    SELECT 1 FROM aclexplode(v_proc.proacl) x
     WHERE x.grantee = 0 AND x.privilege_type = 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): PUBLIC can execute game_result_seen (acl %)', v_proc.proacl;
  END IF;
  IF NOT v_proc.prosecdef THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): game_result_seen is not SECURITY DEFINER';
  END IF;
  IF v_proc.proconfig IS NULL
     OR NOT ('search_path=""' = ANY (v_proc.proconfig))
     OR NOT ('lock_timeout=250ms' = ANY (v_proc.proconfig)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): game_result_seen runs with %, not search_path '''' and lock_timeout 250ms',
      v_proc.proconfig;
  END IF;
  FOREACH v_fn_a IN ARRAY ARRAY[
    'public.game_cancel_turn_push(uuid,uuid)',
    'public.game_queue_turn_push(uuid,uuid,text)'] LOOP
    FOREACH v_role IN ARRAY ARRAY['anon', 'authenticated'] LOOP
      IF has_function_privilege(v_role, v_fn_a, 'EXECUTE') THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (5): % can execute %', v_role, v_fn_a;
      END IF;
    END LOOP;
  END LOOP;

  -- The caller's own lock_timeout is what it was afterwards.
  SET LOCAL lock_timeout = '5s';
  PERFORM pg_temp.seen(pg_temp.snakes_won('seen-5'), b);
  IF current_setting('lock_timeout') IS DISTINCT FROM '5s' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): the caller''s lock_timeout is % after the call, not 5s',
      current_setting('lock_timeout');
  END IF;
  SET LOCAL lock_timeout = 0;
END $$;

-- ---------------------------------------------------------------------
-- 6  THE SECOND CLOSER. b closes a 36 Questions chapter; a's own close
--    follows and changes nothing (a's row is still pending: the hole as it
--    is); a's report cancels it.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5b01';
  b uuid := '00000000-0000-0000-0000-0000000a5b02';
  rel uuid := '00000000-0000-0000-0000-0000000a5be1';
  v_journey uuid;
  sid uuid;
  r public.scheduled_notifications%ROWTYPE;
BEGIN
  PERFORM pg_temp.act(a);
  INSERT INTO public.thirty_six_question_journeys(relationship_id)
  VALUES (rel) RETURNING id INTO v_journey;
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, status, journey_id, chapter,
    total_rounds, current_round)
  VALUES (rel, a, '36_questions', 'invited', v_journey, 1, 12, 1)
  RETURNING id INTO sid;

  PERFORM pg_temp.act(b);
  SET LOCAL ROLE authenticated;
  UPDATE public.game_sessions
     SET status = 'active', started_at = now()
   WHERE id = sid AND status = 'invited';
  RESET ROLE;
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'fixture (6): b''s Join did not reach the row';
  END IF;

  -- Twelve rounds both answered (as the owner), then b closes it.
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.game_session_rounds(session_id, round_number, both_answered)
  SELECT sid, g, true FROM generate_series(1, 12) g;
  PERFORM pg_temp.act(b);
  PERFORM * FROM public.complete_thirty_six_chapter(sid);
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'completed' THEN
    RAISE EXCEPTION 'fixture (6): the chapter did not complete';
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.id IS NULL OR r.user_id IS DISTINCT FROM a OR r.metadata->>'kind' IS DISTINCT FROM 'ended'
     OR (SELECT count(*) FROM pg_temp.pending(sid)) <> 1 THEN
    RAISE EXCEPTION 'fixture (6): b''s close did not leave exactly one ended row pending for a';
  END IF;

  -- a's phone reaches the completion screen and closes it too.
  PERFORM pg_temp.act(a);
  PERFORM * FROM public.complete_thirty_six_chapter(sid);
  IF (SELECT status FROM public.scheduled_notifications WHERE id = r.id) IS DISTINCT FROM 'pending' THEN
    RAISE EXCEPTION 'fixture (6): a''s own close now cancels a''s row; this block no longer pins the hole';
  END IF;

  PERFORM pg_temp.seen(sid, a);
  IF (SELECT status FROM public.scheduled_notifications WHERE id = r.id) IS DISTINCT FROM 'cancelled'
     OR EXISTS (SELECT 1 FROM pg_temp.pending(sid)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): the second closer saw the result and is still to be pushed';
  END IF;
END $$;

ROLLBACK;
