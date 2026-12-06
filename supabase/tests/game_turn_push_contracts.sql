-- The game push: one helper, one cancel, a trigger on game_sessions.
--
-- These contracts pin 20261201100020_game_turn_push.sql: a push when a move
-- passes to a player, when their partner joins and when a game ends, queued
-- a minute ahead in public.scheduled_notifications and cancelled by the
-- recipient's own move. The blocks are numbered as the plan's Global
-- Constraints cite them; each RAISE names the contract it protects.
--
-- Callers are set through request.jwt.claims (pg_temp.act), so each game's
-- own RPCs see the player through auth.uid(). Truth or Dare's and 36
-- Questions' Join and Next are table UPDATEs made as the player under the
-- authenticated role, as the phone makes them. EVERY READ of the queue is
-- made as the table owner: scheduled_notifications has row security and no
-- policy, so a player-side read would see nothing and any "every row is..."
-- would pass on an empty set. Each block asserts a row exists before it
-- asserts what the row holds.
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000a5a01'),
  ('00000000-0000-0000-0000-0000000a5a02'),
  ('00000000-0000-0000-0000-0000000a5a03') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name, timezone) VALUES
  ('00000000-0000-0000-0000-0000000a5a01', '+15554550501', 'Wilhelmina', NULL),
  ('00000000-0000-0000-0000-0000000a5a02', '+15554550502', 'Bartholomew', NULL),
  ('00000000-0000-0000-0000-0000000a5a03', '+15554550503', 'Outsider', NULL)
  ON CONFLICT (id) DO NOTHING;
-- No settings row (pushes on), no quiet state, no presence: every block
-- that needs one of these makes it and takes it away again.
DELETE FROM public.notification_settings
 WHERE user_id IN ('00000000-0000-0000-0000-0000000a5a01',
                   '00000000-0000-0000-0000-0000000a5a02');
DELETE FROM public.quiet_states
 WHERE user_id IN ('00000000-0000-0000-0000-0000000a5a01',
                   '00000000-0000-0000-0000-0000000a5a02');

-- a and b are the couple (a is user_a); their chat is open.
INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000a5ae1',
        '00000000-0000-0000-0000-0000000a5a01',
        '00000000-0000-0000-0000-0000000a5a02', 'active')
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
   WHERE relationship_id = '00000000-0000-0000-0000-0000000a5ae1'
     AND created_at > now() - interval '1 hour';
$$;

-- A Snakes and Ladders game a made and b joined (b holds the opening roll).
CREATE FUNCTION pg_temp.snakes_game(p_key text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v jsonb; sid uuid;
BEGIN
  PERFORM pg_temp.unthrottle();
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000a5a01');
  v := public.snakes_create_session('00000000-0000-0000-0000-0000000a5ae1', p_key);
  IF v ? 'error' THEN
    RAISE EXCEPTION 'fixture: could not create a Snakes game (%): %', p_key, v;
  END IF;
  sid := (v->>'session_id')::uuid;
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000a5a02');
  v := public.snakes_accept_session(sid);
  IF v ? 'error' THEN
    RAISE EXCEPTION 'fixture: b could not join the Snakes game: %', v;
  END IF;
  RETURN sid;
END $$;

-- A roll by p_user. FIXTURE: the session's earlier rolls are aged past the
-- one-second limiter and both tokens put back at the start, so no roll in
-- these blocks can reach 100 by chance (block 5 wins on purpose).
CREATE FUNCTION pg_temp.roll(p_session uuid, p_user uuid) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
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

-- The metadata keys a game_turn row carries, and nothing else.
CREATE FUNCTION pg_temp.keys_ok(p_meta jsonb) RETURNS boolean
LANGUAGE sql AS $$
  SELECT (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys(p_meta) k)
         = ARRAY['body', 'game_type', 'kind', 'relationship_id', 'session_id',
                 'title', 'type'];
$$;

CREATE TEMP TABLE push_ctx(key text PRIMARY KEY, val uuid) ON COMMIT DROP;

-- ---------------------------------------------------------------------
-- 1  A ROLL TELLS THE PARTNER. a creates, b joins, b rolls.
-- 2  Snakes and Ladders' Join queues nothing.
-- 3  THE ACTOR'S OWN PUSH GOES.
-- 4  NEVER TWO.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  sid uuid;
  v jsonb;
  r public.scheduled_notifications%ROWTYPE;
  n int;
  i int;
BEGIN
  sid := pg_temp.snakes_game('push-snakes-1');
  INSERT INTO push_ctx VALUES ('snakes1', sid);

  -- 2: the Join handed the opening roll to the joiner; nothing to tell.
  IF (SELECT current_turn_user_id FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM b THEN
    RAISE EXCEPTION 'fixture: the Snakes joiner does not hold the opening roll';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid);
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): a Snakes and Ladders Join that hands the roll to the joiner queued % game_turn row(s)', n;
  END IF;

  -- 1: b rolls; the turn passes to a.
  v := pg_temp.roll(sid, b);
  IF v->>'current_turn_user_id' IS DISTINCT FROM a::text THEN
    RAISE EXCEPTION 'fixture: the turn did not pass to a after b rolled: %', v;
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): a roll that passed the turn left % pending game_turn rows, expected exactly one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM a THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): the roll''s push is for % and not for the partner whose move it is', r.user_id;
  END IF;
  IF r.notification_type IS DISTINCT FROM 'immediate'
     OR r.delivery_channel IS DISTINCT FROM 'push'
     OR r.source_key IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): the row''s shape is wrong (type %, channel %, source_key %)',
      r.notification_type, r.delivery_channel, r.source_key;
  END IF;
  IF r.scheduled_for IS DISTINCT FROM now() + interval '60 seconds' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): a turn push is due at %, not a minute ahead (%)',
      r.scheduled_for, now() + interval '60 seconds';
  END IF;
  IF r.metadata->>'type' IS DISTINCT FROM 'game_turn'
     OR r.metadata->>'kind' IS DISTINCT FROM 'turn'
     OR r.metadata->>'title' IS DISTINCT FROM 'Your move'
     OR r.metadata->>'body' IS DISTINCT FROM 'A game is waiting for you.'
     OR r.metadata->>'relationship_id' IS DISTINCT FROM rel::text
     OR r.metadata->>'session_id' IS DISTINCT FROM sid::text
     OR r.metadata->>'game_type' IS DISTINCT FROM 'snakes_and_ladders' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): the turn push''s metadata is wrong: %', r.metadata;
  END IF;
  IF NOT pg_temp.keys_ok(r.metadata) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): the turn push carries keys beyond the fixed seven: %', r.metadata;
  END IF;
  IF position('Wilhelmina' IN (r.metadata->>'title') || ' ' || (r.metadata->>'body')) > 0
     OR position('Bartholomew' IN (r.metadata->>'title') || ' ' || (r.metadata->>'body')) > 0
     OR ((r.metadata->>'title') || ' ' || (r.metadata->>'body')) ~ '[0-9]' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): a lock screen would show a name or a number: % / %',
      r.metadata->>'title', r.metadata->>'body';
  END IF;
  INSERT INTO push_ctx VALUES ('snakes1_row_a', r.id);

  -- 3: a rolls; a's own pending push goes, and b is told.
  PERFORM pg_temp.roll(sid, a);
  SELECT * INTO r FROM public.scheduled_notifications
   WHERE id = (SELECT val FROM push_ctx WHERE key = 'snakes1_row_a');
  IF r.status IS DISTINCT FROM 'cancelled' OR r.last_error IS DISTINCT FROM 'game_moved' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (3): the mover''s own pending push was not cancelled by their move (status %, last_error %)',
      r.status, r.last_error;
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (3): after a''s roll there are % pending rows, expected one', n;
  END IF;
  IF (SELECT user_id FROM pg_temp.pending(sid)) IS DISTINCT FROM b THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (3): after a''s roll the pending push is not for b';
  END IF;

  -- 4: b, a, b: never two pending for one session, always for the one to move.
  FOR i IN 1..3 LOOP
    v := pg_temp.roll(sid, CASE WHEN i % 2 = 1 THEN b ELSE a END);
    SELECT count(*) INTO n FROM pg_temp.pending(sid);
    IF n <> 1 THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (4): after roll % there are % pending pushes for one session', i, n;
    END IF;
    IF (SELECT user_id FROM pg_temp.pending(sid))::text IS DISTINCT FROM v->>'current_turn_user_id' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (4): after roll % the pending push is not for the player to move', i;
    END IF;
  END LOOP;
  -- Positive control for the counts above: the rows were really written.
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid);
  IF n <> 5 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): five rolls wrote % game_turn rows, expected five', n;
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 5  THE END. The winning roll tells the partner, in the fixed sentence.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  sid uuid := (SELECT val FROM push_ctx WHERE key = 'snakes1');
  v jsonb;
  r public.scheduled_notifications%ROWTYPE;
  n int;
  v_turns_before int;
  v_tries int := 0;
BEGIN
  -- a to move from 99: only a 1 wins. As the existing Snakes test does,
  -- roll until it lands, handing the turn back as the owner between tries.
  PERFORM pg_temp.act(a);
  UPDATE public.game_sessions
     SET current_turn_user_id = a, board_position_a = 99, board_position_b = 0
   WHERE id = sid;
  LOOP
    v_tries := v_tries + 1;
    IF v_tries > 80 THEN
      RAISE EXCEPTION 'fixture: never rolled a 1 in 80 attempts';
    END IF;
    UPDATE public.game_session_rounds
       SET created_at = created_at - interval '5 seconds'
     WHERE session_id = sid;
    SELECT count(*) INTO v_turns_before FROM pg_temp.turn_rows(sid)
     WHERE metadata->>'kind' = 'turn';
    PERFORM pg_temp.act(a);
    v := public.snakes_roll_die(sid, (SELECT current_round FROM public.game_sessions WHERE id = sid));
    IF v ? 'error' THEN
      RAISE EXCEPTION 'fixture: a''s roll from 99 failed: %', v;
    END IF;
    EXIT WHEN coalesce((v->>'won')::boolean, false);
    UPDATE public.game_sessions
       SET current_turn_user_id = a, board_position_a = 99
     WHERE id = sid;
  END LOOP;

  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'completed' THEN
    RAISE EXCEPTION 'fixture: the winning roll did not complete the game';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): the end left % pending pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM b OR r.metadata->>'kind' IS DISTINCT FROM 'ended' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): the end''s push is kind % for %, expected ended for the partner',
      r.metadata->>'kind', r.user_id;
  END IF;
  IF r.metadata->>'title' IS DISTINCT FROM 'Game finished'
     OR r.metadata->>'body' IS DISTINCT FROM 'Your game has finished. Open Attune to see it.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): the end says more than the fixed sentence: % / %',
      r.metadata->>'title', r.metadata->>'body';
  END IF;
  IF NOT pg_temp.keys_ok(r.metadata) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): the end push carries keys beyond the fixed seven: %', r.metadata;
  END IF;
  IF r.scheduled_for IS DISTINCT FROM now() + interval '60 seconds' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): the end push is due at %, not a minute ahead', r.scheduled_for;
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE metadata->>'kind' = 'turn') <> v_turns_before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): the winning update added a turn push beside the end';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 6  LEFT, DECLINED, LAPSED: NOTHING, AND WHAT WAS PENDING GOES.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  sid uuid;
  v jsonb;
  n_all int;
  n int;
BEGIN
  -- Left: a game with a pending push; a leaves it.
  sid := pg_temp.snakes_game('push-snakes-left');
  PERFORM pg_temp.roll(sid, b);
  IF NOT EXISTS (SELECT 1 FROM pg_temp.pending(sid)) THEN
    RAISE EXCEPTION 'fixture (6): the game to be left has no pending push';
  END IF;
  SELECT count(*) INTO n_all FROM pg_temp.turn_rows(sid);
  PERFORM pg_temp.act(a);
  v := public.snakes_decline_session(sid);
  IF v ? 'error' OR (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'abandoned' THEN
    RAISE EXCEPTION 'fixture (6): the leave did not abandon the game: %', v;
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): a game left still has % pending push(es)', n;
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_all THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): leaving a game queued a push';
  END IF;

  -- Lapsed: a game whose last roll was 25 hours ago, swept with no caller.
  sid := pg_temp.snakes_game('push-snakes-lapse');
  PERFORM pg_temp.roll(sid, b);
  IF NOT EXISTS (SELECT 1 FROM pg_temp.pending(sid)) THEN
    RAISE EXCEPTION 'fixture (6): the game to lapse has no pending push';
  END IF;
  SELECT count(*) INTO n_all FROM pg_temp.turn_rows(sid);
  UPDATE public.game_session_rounds
     SET created_at = now() - interval '25 hours'
   WHERE session_id = sid;
  PERFORM pg_temp.act(NULL);
  PERFORM public.expire_snakes_for_relationship(rel);
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'abandoned' THEN
    RAISE EXCEPTION 'fixture (6): the sweep did not lapse the game';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): a lapsed game still has % pending push(es)', n;
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_all THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): a lapse queued a push';
  END IF;

  -- Declined: an invitation b turns down.
  PERFORM pg_temp.unthrottle();
  PERFORM pg_temp.act(a);
  v := public.snakes_create_session(rel, 'push-snakes-declined');
  sid := (v->>'session_id')::uuid;
  IF sid IS NULL THEN
    RAISE EXCEPTION 'fixture (6): could not create the invitation: %', v;
  END IF;
  PERFORM pg_temp.act(b);
  v := public.snakes_decline_session(sid);
  IF v ? 'error' OR (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'abandoned' THEN
    RAISE EXCEPTION 'fixture (6): the decline did not end the invitation: %', v;
  END IF;
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid);
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): a declined invitation has % game_turn row(s)', n;
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 7  Word Hunt: the Join tells the inviter; the end tells the one who did
--    not make the last write; an end with no caller tells nobody.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  sid uuid;
  v jsonb;
  r public.scheduled_notifications%ROWTYPE;
  n int;
BEGIN
  PERFORM pg_temp.unthrottle();
  PERFORM pg_temp.act(a);
  v := public.word_hunt_create_session(rel, 'push-wh-1');
  sid := (v->>'session_id')::uuid;
  IF sid IS NULL THEN
    RAISE EXCEPTION 'fixture (7): could not create the hunt: %', v;
  END IF;
  PERFORM pg_temp.act(b);
  v := public.word_hunt_accept_session(sid);
  IF v ? 'error' THEN
    RAISE EXCEPTION 'fixture (7): b could not join the hunt: %', v;
  END IF;

  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (7): a Word Hunt Join left % pending pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM a
     OR r.metadata->>'kind' IS DISTINCT FROM 'joined'
     OR r.metadata->>'title' IS DISTINCT FROM 'Game started'
     OR r.metadata->>'body' IS DISTINCT FROM 'Your partner has joined. Open Attune to play.'
     OR r.metadata->>'game_type' IS DISTINCT FROM 'word_hunt'
     OR NOT pg_temp.keys_ok(r.metadata) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (7): the Join push is wrong (for %): %', r.user_id, r.metadata;
  END IF;

  PERFORM pg_temp.act(a);
  PERFORM public.word_hunt_start(sid);
  PERFORM pg_temp.act(b);
  PERFORM public.word_hunt_start(sid);
  PERFORM pg_temp.act(a);
  PERFORM public.word_hunt_give_up(sid);
  PERFORM pg_temp.act(b);
  PERFORM public.word_hunt_give_up(sid);
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'completed' THEN
    RAISE EXCEPTION 'fixture (7): two give-ups did not complete the hunt';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (7): the hunt''s end left % pending pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM a OR r.metadata->>'kind' IS DISTINCT FROM 'ended'
     OR r.metadata->>'title' IS DISTINCT FROM 'Game finished'
     OR r.metadata->>'body' IS DISTINCT FROM 'Your game has finished. Open Attune to see it.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (7): the hunt''s end push is wrong (for %): %', r.user_id, r.metadata;
  END IF;

  -- Decision 19: a completion with no signed-in caller tells nobody.
  PERFORM pg_temp.unthrottle();
  PERFORM pg_temp.act(a);
  v := public.word_hunt_create_session(rel, 'push-wh-2');
  sid := (v->>'session_id')::uuid;
  IF sid IS NULL THEN
    RAISE EXCEPTION 'fixture (7): could not create the second hunt: %', v;
  END IF;
  PERFORM pg_temp.act(b);
  PERFORM public.word_hunt_accept_session(sid);
  PERFORM public.word_hunt_start(sid);
  PERFORM pg_temp.act(a);
  PERFORM public.word_hunt_start(sid);
  PERFORM pg_temp.act(NULL);
  UPDATE public.word_hunt_attempts
     SET status = 'timed_out',
         finished_at = GREATEST(clock_timestamp(), started_at)
   WHERE session_id = sid AND status = 'in_progress';
  PERFORM public.word_hunt_maybe_complete(sid);
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'completed' THEN
    RAISE EXCEPTION 'fixture (7): the unattended completion did not complete the hunt';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid) WHERE metadata->>'kind' = 'ended';
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (7): a completion with no caller queued % end push(es)', n;
  END IF;

  -- The same rule for a turn moved with no caller (a sweep, a cron): the
  -- helper would otherwise queue it, as block 1's roll shows.
  sid := pg_temp.snakes_game('push-snakes-nocaller');
  PERFORM pg_temp.act(NULL);
  UPDATE public.game_sessions SET current_turn_user_id = a WHERE id = sid;
  IF (SELECT current_turn_user_id FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM a THEN
    RAISE EXCEPTION 'fixture (7): the turn did not move';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid);
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (7): a turn moved with no caller queued % push(es)', n;
  END IF;
  PERFORM pg_temp.act(a);
  PERFORM public.snakes_decline_session(sid);
END $$;

-- ---------------------------------------------------------------------
-- 8  This or That, tone spicy: the Join, the next card, the end; the
--    words never name the tone; a reminder stamp or a version bump fires
--    nothing.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  sid uuid;
  v jsonb;
  v_round1 uuid;
  r public.scheduled_notifications%ROWTYPE;
  n int;
  n_all int;
BEGIN
  PERFORM pg_temp.unthrottle();
  PERFORM pg_temp.act(a);
  v := public.create_this_or_that_session(rel, 'spicy', 'push-tot-1');
  sid := (v->>'id')::uuid;
  IF sid IS NULL THEN
    RAISE EXCEPTION 'fixture (8): could not create the This or That game: %', v;
  END IF;
  PERFORM pg_temp.act(b);
  PERFORM public.accept_this_or_that_session(sid, false, NULL);
  IF (SELECT tone FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'spicy' THEN
    RAISE EXCEPTION 'fixture (8): the game is not spicy';
  END IF;

  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): a This or That Join left % pending pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM a OR r.metadata->>'kind' IS DISTINCT FROM 'joined'
     OR r.metadata->>'title' IS DISTINCT FROM 'Game started'
     OR r.metadata->>'body' IS DISTINCT FROM 'Your partner has joined. Open Attune to play.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): the This or That Join push is wrong (for %): %', r.user_id, r.metadata;
  END IF;
  IF position('spicy' IN lower((r.metadata->>'title') || ' ' || (r.metadata->>'body'))) > 0
     OR position('spicy' IN lower(r.metadata::text)) > 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): a push names the game''s tone: %', r.metadata;
  END IF;

  -- Both pick round 1 (their rows are File B's business).
  SELECT id INTO v_round1 FROM public.game_session_rounds
   WHERE session_id = sid AND round_number = 1;
  PERFORM pg_temp.act(a);
  PERFORM public.submit_this_or_that_answer(v_round1, 'a');
  PERFORM pg_temp.act(b);
  PERFORM public.submit_this_or_that_answer(v_round1, 'b');
  IF NOT (SELECT both_answered FROM public.game_session_rounds WHERE id = v_round1) THEN
    RAISE EXCEPTION 'fixture (8): round 1 is not both answered';
  END IF;

  -- Round 2's card is a's to choose (user_a chooses even rounds).
  PERFORM pg_temp.act(a);
  PERFORM public.choose_this_or_that_next_question(sid, 2, 'preset', NULL);
  IF (SELECT current_round FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 2 THEN
    RAISE EXCEPTION 'fixture (8): the next card was not chosen';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): choosing the next card left % pending pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM b OR r.metadata->>'kind' IS DISTINCT FROM 'turn'
     OR r.metadata->>'title' IS DISTINCT FROM 'Your move'
     OR r.metadata->>'body' IS DISTINCT FROM 'A game is waiting for you.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): the next card''s push is wrong (for %): %', r.user_id, r.metadata;
  END IF;
  IF position('spicy' IN lower(r.metadata::text)) > 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): the turn push names the game''s tone: %', r.metadata;
  END IF;

  -- The reminder stamp and a version bump move nothing a push is about:
  -- b's own pending push stays, and nothing is added.
  SELECT count(*) INTO n_all FROM pg_temp.turn_rows(sid);
  PERFORM pg_temp.act(b);
  UPDATE public.game_sessions SET remind_last_sent_at = now() WHERE id = sid;
  UPDATE public.game_sessions SET state_version = state_version + 1 WHERE id = sid;
  IF (SELECT status FROM public.scheduled_notifications WHERE id = r.id) IS DISTINCT FROM 'pending' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): a reminder stamp or a version bump cancelled a pending push';
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_all THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): a reminder stamp or a version bump queued a push';
  END IF;

  -- Played through (rounds closed as the owner), then b completes it.
  PERFORM pg_temp.act(NULL);
  UPDATE public.game_session_rounds SET both_answered = true WHERE session_id = sid;
  PERFORM pg_temp.act(b);
  PERFORM public.complete_this_or_that_session(sid);
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'completed' THEN
    RAISE EXCEPTION 'fixture (8): the game did not complete';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): the end left % pending pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM a OR r.metadata->>'kind' IS DISTINCT FROM 'ended'
     OR r.metadata->>'title' IS DISTINCT FROM 'Game finished'
     OR r.metadata->>'body' IS DISTINCT FROM 'Your game has finished. Open Attune to see it.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): the end push is wrong (for %): %', r.user_id, r.metadata;
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 9  Truth or Dare: Join and Next are the phone's own table UPDATEs.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  sid uuid;
  v_hand uuid;
  r public.scheduled_notifications%ROWTYPE;
  n int;
  n_all int;
BEGIN
  PERFORM pg_temp.act(a);
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, tone, status, total_rounds, current_round)
  VALUES (rel, a, 'truth_or_dare', 'playful', 'invited', 3, 1)
  RETURNING id INTO sid;

  -- Join, as b, under the authenticated role.
  PERFORM pg_temp.act(b);
  SET LOCAL ROLE authenticated;
  UPDATE public.game_sessions
     SET status = 'active', current_round = 1, started_at = now()
   WHERE id = sid;
  RESET ROLE;
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'fixture (9): b''s Join did not reach the row';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (9): a Truth or Dare Join left % pending pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM a OR r.metadata->>'kind' IS DISTINCT FROM 'joined'
     OR r.metadata->>'title' IS DISTINCT FROM 'Game started'
     OR r.metadata->>'body' IS DISTINCT FROM 'Your partner has joined. Open Attune to play.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (9): the Join push is wrong (for %): %', r.user_id, r.metadata;
  END IF;

  -- A pending turn push for b, by hand; b's Next cancels it and adds nothing.
  INSERT INTO public.scheduled_notifications(
    user_id, notification_type, scheduled_for, status, metadata)
  VALUES (b, 'immediate', now() + interval '60 seconds', 'pending',
    jsonb_build_object('type', 'game_turn', 'kind', 'turn', 'title', 'Your move',
      'body', 'A game is waiting for you.', 'relationship_id', rel,
      'session_id', sid, 'game_type', 'truth_or_dare'))
  RETURNING id INTO v_hand;
  SELECT count(*) INTO n_all FROM pg_temp.turn_rows(sid);
  SET LOCAL ROLE authenticated;
  UPDATE public.game_sessions SET current_round = 2 WHERE id = sid;
  RESET ROLE;
  IF (SELECT current_round FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 2 THEN
    RAISE EXCEPTION 'fixture (9): b''s Next did not reach the row';
  END IF;
  SELECT * INTO r FROM public.scheduled_notifications WHERE id = v_hand;
  IF r.status IS DISTINCT FROM 'cancelled' OR r.last_error IS DISTINCT FROM 'game_moved' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (9): Next did not cancel the mover''s own pending push (status %)', r.status;
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_all THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (9): Truth or Dare''s Next queued a push';
  END IF;

  -- Next on the last round ends the game: a is told.
  SET LOCAL ROLE authenticated;
  UPDATE public.game_sessions
     SET current_round = 3, status = 'completed', completed_at = now()
   WHERE id = sid;
  RESET ROLE;
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'completed' THEN
    RAISE EXCEPTION 'fixture (9): the last Next did not reach the row';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (9): the end left % pending pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM a OR r.metadata->>'kind' IS DISTINCT FROM 'ended'
     OR r.metadata->>'title' IS DISTINCT FROM 'Game finished'
     OR r.metadata->>'body' IS DISTINCT FROM 'Your game has finished. Open Attune to see it.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (9): the end push is wrong (for %): %', r.user_id, r.metadata;
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 10 36 Questions: the Join, and the chapter's completion.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  v_journey uuid;
  sid uuid;
  r public.scheduled_notifications%ROWTYPE;
  n int;
BEGIN
  PERFORM pg_temp.act(a);
  INSERT INTO public.thirty_six_question_journeys(relationship_id)
  VALUES (rel) RETURNING id INTO v_journey;
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, status, journey_id, chapter,
    total_rounds, current_round)
  VALUES (rel, a, '36_questions', 'invited', v_journey, 1, 12, 1)
  RETURNING id INTO sid;
  INSERT INTO push_ctx VALUES ('tsq', sid);

  PERFORM pg_temp.act(b);
  SET LOCAL ROLE authenticated;
  UPDATE public.game_sessions
     SET status = 'active', started_at = now()
   WHERE id = sid AND status = 'invited';
  RESET ROLE;
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'fixture (10): b''s Join did not reach the row';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (10): a 36 Questions Join left % pending pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM a OR r.metadata->>'kind' IS DISTINCT FROM 'joined'
     OR r.metadata->>'title' IS DISTINCT FROM 'Game started'
     OR r.metadata->>'body' IS DISTINCT FROM 'Your partner has joined. Open Attune to play.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (10): the Join push is wrong (for %): %', r.user_id, r.metadata;
  END IF;

  -- Twelve rounds both answered (as the owner), then a completes it.
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.game_session_rounds(session_id, round_number, both_answered)
  SELECT sid, g, true FROM generate_series(1, 12) g;
  PERFORM pg_temp.act(a);
  PERFORM * FROM public.complete_thirty_six_chapter(sid);
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'completed' THEN
    RAISE EXCEPTION 'fixture (10): the chapter did not complete';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (10): the chapter''s end left % pending pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM b OR r.metadata->>'kind' IS DISTINCT FROM 'ended'
     OR r.metadata->>'title' IS DISTINCT FROM 'Game finished'
     OR r.metadata->>'body' IS DISTINCT FROM 'Your game has finished. Open Attune to see it.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (10): the end push is wrong (for %): %', r.user_id, r.metadata;
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 11 ENDING NEVER NOTIFIES.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  v_tsq uuid := (SELECT val FROM push_ctx WHERE key = 'tsq');
  v_row uuid;
  sid uuid;
  n int;
BEGIN
  -- (a) The lifecycle's cancel reaches a game push: it carries relationship_id.
  SELECT id INTO v_row FROM pg_temp.pending(v_tsq);
  IF v_row IS NULL THEN
    RAISE EXCEPTION 'fixture (11): no pending game push to cancel';
  END IF;
  PERFORM public.relationship_cancel_pending_pushes(rel);
  IF (SELECT status FROM public.scheduled_notifications WHERE id = v_row) IS DISTINCT FROM 'cancelled' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11a): relationship_cancel_pending_pushes left a game push pending';
  END IF;

  -- A Truth or Dare game in play, for the direct calls below.
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, tone, status, total_rounds, current_round)
  VALUES (rel, a, 'truth_or_dare', 'playful', 'active', 3, 1)
  RETURNING id INTO sid;

  -- (b) A relationship that is not active: nothing.
  UPDATE public.relationships SET status = 'paused' WHERE id = rel;
  -- Pausing now ends the game (20261214100300). Put back by hand as the
  -- table owner, so this asks the helper's own relationship check about a
  -- game still in play rather than about an ended game.
  UPDATE public.game_sessions SET status = 'active', abandoned_at = NULL, abandon_reason = NULL
   WHERE id = sid;
  PERFORM pg_temp.act(b);
  PERFORM public.game_queue_turn_push(sid, a, 'turn');
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid);
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11b): a push was queued for a relationship that is paused';
  END IF;
  UPDATE public.relationships SET status = 'active' WHERE id = rel;

  -- (c) A chat that is archived: nothing.
  UPDATE public.relationships SET chat_archived_at = now() WHERE id = rel;
  -- As above: archiving ends the game; put back by hand.
  UPDATE public.game_sessions SET status = 'active', abandoned_at = NULL, abandon_reason = NULL
   WHERE id = sid;
  PERFORM public.game_queue_turn_push(sid, a, 'turn');
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid);
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11c): a push was queued for a relationship whose chat is archived';
  END IF;
  UPDATE public.relationships SET chat_archived_at = NULL WHERE id = rel;

  -- Control: active and open, the same call queues one.
  PERFORM public.game_queue_turn_push(sid, a, 'turn');
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11 control): an active, open relationship queued % rows, expected one', n;
  END IF;
  INSERT INTO push_ctx VALUES ('tod_direct', sid);
END $$;

-- ---------------------------------------------------------------------
-- 12 A QUIET PERSON, AND PUSHES SWITCHED OFF.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  sid uuid;
  v jsonb;
  n int;
BEGIN
  sid := pg_temp.snakes_game('push-snakes-quiet');

  -- a is in a quiet state: b's roll stands, the turn passes, a is not told.
  INSERT INTO public.quiet_states(user_id, kind, until)
  VALUES (a, 'hard_time', now() + interval '3 days');
  v := pg_temp.roll(sid, b);
  IF v->>'current_turn_user_id' IS DISTINCT FROM a::text THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (12): with a quiet, b''s roll did not pass the turn: %', v;
  END IF;
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid) WHERE user_id = a;
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (12): a person in a quiet state was queued % push(es)', n;
  END IF;

  -- The quiet state ends: the next roll for a queues.
  DELETE FROM public.quiet_states WHERE user_id = a;
  PERFORM pg_temp.roll(sid, a);
  PERFORM pg_temp.roll(sid, b);
  SELECT count(*) INTO n FROM pg_temp.pending(sid) WHERE user_id = a;
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (12): once the quiet state ended, a roll for a queued % rows, expected one', n;
  END IF;

  -- Pushes switched off: nothing.
  INSERT INTO public.notification_settings(user_id, push_enabled) VALUES (a, false);
  PERFORM pg_temp.roll(sid, a);
  PERFORM pg_temp.roll(sid, b);
  SELECT count(*) INTO n FROM pg_temp.pending(sid) WHERE user_id = a;
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (12): a person with pushes switched off has % pending push(es)', n;
  END IF;
  IF (SELECT current_turn_user_id FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM a THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (12): with pushes off, the roll did not pass the turn';
  END IF;

  -- No settings row: pushes are on (the control).
  DELETE FROM public.notification_settings WHERE user_id = a;
  PERFORM pg_temp.roll(sid, a);
  PERFORM pg_temp.roll(sid, b);
  SELECT count(*) INTO n FROM pg_temp.pending(sid) WHERE user_id = a;
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (12 control): with no settings row a roll for a queued % rows, expected one', n;
  END IF;

  PERFORM pg_temp.act(a);
  PERFORM public.snakes_decline_session(sid);
END $$;

-- ---------------------------------------------------------------------
-- 13 A game outside the five, and a kind that is not one of the four.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  sid uuid;
  v_raised text;
  n int;
BEGIN
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, status, current_round, current_turn_user_id)
  VALUES (rel, a, 'paint_ball', 'active', 1, a)
  RETURNING id INTO sid;
  PERFORM pg_temp.act(a);
  UPDATE public.game_sessions SET current_turn_user_id = b WHERE id = sid;
  IF (SELECT current_turn_user_id FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM b THEN
    RAISE EXCEPTION 'fixture (13): the Paint Ball turn did not change';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid);
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (13): a Paint Ball turn change queued % game push(es)', n;
  END IF;

  BEGIN
    PERFORM public.game_queue_turn_push((SELECT val FROM push_ctx WHERE key = 'tod_direct'), a, 'score');
    v_raised := NULL;
  EXCEPTION WHEN OTHERS THEN
    v_raised := SQLERRM;
  END;
  IF v_raised IS DISTINCT FROM 'game_push: unknown kind score' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (13): an unknown kind did not raise game_push: unknown kind (got %)', v_raised;
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 14 Not a member, no recipient, and who may call.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  c uuid := '00000000-0000-0000-0000-0000000a5a03';
  sid uuid := (SELECT val FROM push_ctx WHERE key = 'tod_direct');
  n_before int;
  v_fn text;
  v_role text;
BEGIN
  PERFORM pg_temp.act(b);
  SELECT count(*) INTO n_before FROM pg_temp.turn_rows(sid);
  IF n_before < 1 THEN
    RAISE EXCEPTION 'fixture (14): block 11''s control row is missing';
  END IF;
  PERFORM public.game_queue_turn_push(sid, c, 'turn');
  IF EXISTS (SELECT 1 FROM pg_temp.turn_rows(sid) WHERE user_id = c) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (14): a push was queued for someone outside the couple';
  END IF;
  PERFORM public.game_queue_turn_push(sid, NULL, 'turn');
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (14): an outsider or a NULL recipient added a row';
  END IF;
  -- Never the actor: b (auth.uid() = b) asking for a push to b queues nothing.
  PERFORM public.game_queue_turn_push(sid, b, 'turn');
  IF EXISTS (SELECT 1 FROM pg_temp.turn_rows(sid) WHERE user_id = b) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (14): a push was queued for the actor (b asked for a push to b)';
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_before THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (14): a push to the actor added a row';
  END IF;
  -- Control for all three: the same call, as b, for a member who is not
  -- the actor queues one (it replaces the older one).
  PERFORM public.game_queue_turn_push(sid, a, 'turn');
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_before + 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (14 control): a member''s push was not queued';
  END IF;

  FOREACH v_fn IN ARRAY ARRAY[
    'public.game_cancel_turn_push(uuid,uuid)',
    'public.game_queue_turn_push(uuid,uuid,text)',
    'public.game_push_on_session_change()'] LOOP
    FOREACH v_role IN ARRAY ARRAY['anon', 'authenticated'] LOOP
      IF has_function_privilege(v_role, v_fn, 'EXECUTE') THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (14): % can execute %', v_role, v_fn;
      END IF;
    END LOOP;
  END LOOP;
END $$;

-- ---------------------------------------------------------------------
-- 15 QUIET HOURS, THROUGH THE REAL GUARD.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  v_tz text := pg_temp.zone_at(23);
  sid uuid;
  sid_snakes uuid;
  v jsonb;
  r public.scheduled_notifications%ROWTYPE;
  v_row uuid;
BEGIN
  UPDATE public.users SET timezone = v_tz WHERE id = a;
  DELETE FROM public.chat_presence WHERE user_id = a;

  -- A Word Hunt Join: no rounds, no presence, so not live. It waits for 08:00.
  PERFORM pg_temp.unthrottle();
  PERFORM pg_temp.act(a);
  v := public.word_hunt_create_session(rel, 'push-wh-quiet');
  sid := (v->>'session_id')::uuid;
  IF sid IS NULL THEN
    RAISE EXCEPTION 'fixture (15): could not create the hunt: %', v;
  END IF;
  PERFORM pg_temp.act(b);
  PERFORM public.word_hunt_accept_session(sid);
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.id IS NULL OR r.user_id IS DISTINCT FROM a OR r.metadata->>'kind' IS DISTINCT FROM 'joined' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (15): the night Join queued no joined row for a';
  END IF;
  IF (r.scheduled_for AT TIME ZONE v_tz)
     IS DISTINCT FROM ((now() AT TIME ZONE v_tz)::date + 1) + time '08:00' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (15): a push queued at 23:00 local is due at % local, not 08:00 the next day',
      r.scheduled_for AT TIME ZONE v_tz;
  END IF;
  IF (r.metadata->>'quiet_deferred') IS DISTINCT FROM 'true' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (15): the deferred row is not marked quiet_deferred: %', r.metadata;
  END IF;
  v_row := r.id;

  -- A Snakes roll for a: its round row is seconds old, so the game is live.
  sid_snakes := pg_temp.snakes_game('push-snakes-night');
  PERFORM pg_temp.roll(sid_snakes, b);
  SELECT * INTO r FROM pg_temp.pending(sid_snakes);
  IF r.id IS NULL OR r.user_id IS DISTINCT FROM a THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (15): the live roll queued no row for a';
  END IF;
  IF r.scheduled_for IS DISTINCT FROM now() + interval '60 seconds' OR r.metadata ? 'quiet_deferred' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (15): a live game''s push was deferred (due %, %)', r.scheduled_for, r.metadata;
  END IF;

  -- The deferred row is still cancelled by its recipient's own move: a and
  -- b finish the hunt, a last, so a's own write ends it.
  PERFORM pg_temp.act(b);
  PERFORM public.word_hunt_start(sid);
  PERFORM public.word_hunt_give_up(sid);
  PERFORM pg_temp.act(a);
  PERFORM public.word_hunt_start(sid);
  PERFORM public.word_hunt_give_up(sid);
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'completed' THEN
    RAISE EXCEPTION 'fixture (15): a''s give-up did not complete the hunt';
  END IF;
  SELECT * INTO r FROM public.scheduled_notifications WHERE id = v_row;
  IF r.status IS DISTINCT FROM 'cancelled' OR r.last_error IS DISTINCT FROM 'game_moved' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (15): the deferred push was not cancelled by its recipient''s own move (status %)', r.status;
  END IF;

  PERFORM pg_temp.act(a);
  PERFORM public.snakes_decline_session(sid_snakes);
  UPDATE public.users SET timezone = NULL WHERE id = a;
END $$;

-- ---------------------------------------------------------------------
-- 16 A PUSH THAT FAILS NEVER FAILS A MOVE.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  sid uuid;
  v jsonb;
  v_def text;
  n int;
BEGIN
  sid := pg_temp.snakes_game('push-snakes-fails');
  v_def := pg_get_functiondef('public.game_queue_turn_push(uuid,uuid,text)'::regprocedure);
  CREATE OR REPLACE FUNCTION public.game_queue_turn_push(p_session_id uuid, p_recipient uuid, p_kind text)
    RETURNS void LANGUAGE plpgsql AS $f$
  BEGIN
    RAISE EXCEPTION 'the push is broken on purpose';
  END $f$;

  v := pg_temp.roll(sid, b);
  IF v->>'current_turn_user_id' IS DISTINCT FROM a::text THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (16): a failing push failed the roll or kept the turn: %', v;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.game_session_rounds WHERE session_id = sid) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (16): the roll did not stand';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid);
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (16): a failing helper still left % row(s)', n;
  END IF;

  -- The real helper back (the whole file is rolled back in any case).
  EXECUTE v_def;
  PERFORM pg_temp.act(a);
  PERFORM public.snakes_decline_session(sid);
END $$;

-- ---------------------------------------------------------------------
-- 17 THE INVITATION IS AS IT WAS.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  sid uuid;
  v jsonb;
  n int;
BEGIN
  PERFORM pg_temp.unthrottle();
  PERFORM pg_temp.act(a);
  v := public.snakes_create_session(rel, 'push-snakes-invite');
  sid := (v->>'session_id')::uuid;
  IF sid IS NULL THEN
    RAISE EXCEPTION 'fixture (17): could not create the invitation: %', v;
  END IF;
  SELECT count(*) INTO n FROM public.scheduled_notifications
   WHERE metadata->>'session_id' = sid::text
     AND metadata->>'type' = 'game_invite'
     AND metadata->>'title' = 'A game is waiting'
     AND metadata->>'body' = 'Open Attune to play.'
     AND user_id = b;
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (17): a game created queued % invitation push(es), expected one', n;
  END IF;
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid);
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (17): a game created queued % game_turn row(s)', n;
  END IF;
END $$;

ROLLBACK;
