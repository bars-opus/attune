-- Word Hunt's game card sits with whoever acted last, as every other game's
-- does (20260932180000): when a player finishes their hunt (finds the word
-- or gives up) the card moves to their side of the chat. A clock running
-- out or an end sweep is no one's move, so a timed-out attempt leaves the
-- card where it is (owner 2026-12-14). Snakes and Ladders already moves its
-- card on each roll through move_game_card_for_new_round; block 4 pins it.
--
-- These contracts pin 20270113100700_word_hunt_card_moves.sql.
--
-- Run on attune_spec3a only. BEGIN; ... ROLLBACK;. Callers are set through
-- request.jwt.claims (pg_temp.act). Writes that are not product paths say
-- FIXTURE and are made with no caller. Each RAISE names its block.
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000e4a01'),
  ('00000000-0000-0000-0000-0000000e4a02') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-0000000e4a01', '+15554564001', 'HuntA'),
  ('00000000-0000-0000-0000-0000000e4a02', '+15554564002', 'HuntB')
  ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000e4ae1',
        '00000000-0000-0000-0000-0000000e4a01',
        '00000000-0000-0000-0000-0000000e4a02', 'active')
ON CONFLICT (id) DO NOTHING;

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
  UPDATE public.word_hunt_attempts
     SET status = 'timed_out', finished_at = GREATEST(clock_timestamp(), started_at)
   WHERE status = 'in_progress'
     AND session_id IN (SELECT id FROM public.game_sessions
                         WHERE relationship_id = '00000000-0000-0000-0000-0000000e4ae1');
  UPDATE public.game_sessions
     SET status = 'abandoned', abandoned_at = now()
   WHERE relationship_id = '00000000-0000-0000-0000-0000000e4ae1'
     AND status IN ('invited', 'active');
  UPDATE public.game_sessions
     SET created_at = created_at - interval '2 hours'
   WHERE relationship_id = '00000000-0000-0000-0000-0000000e4ae1'
     AND created_at > now() - interval '1 hour';
END $$;

-- A Word Hunt a made and b accepted; both have started their clocks.
CREATE FUNCTION pg_temp.hunt(p_key text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v jsonb; sid uuid;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000e4a01');
  v := public.word_hunt_create_session('00000000-0000-0000-0000-0000000e4ae1', p_key);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: create: %', v; END IF;
  sid := (v->>'session_id')::uuid;
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000e4a02');
  v := public.word_hunt_accept_session(sid);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: accept: %', v; END IF;
  v := public.word_hunt_start(sid);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: b start: %', v; END IF;
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000e4a01');
  v := public.word_hunt_start(sid);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: a start: %', v; END IF;
  PERFORM pg_temp.act(NULL);
  RETURN sid;
END $$;

CREATE FUNCTION pg_temp.card_sender(p_session uuid) RETURNS uuid
LANGUAGE sql AS $$
  SELECT sender_id FROM public.messages
   WHERE game_session_id = p_session AND media_type = 'game';
$$;

CREATE FUNCTION pg_temp.trails() RETURNS bigint
LANGUAGE sql AS $$
  SELECT count(*) FROM public.messages
   WHERE relationship_id = '00000000-0000-0000-0000-0000000e4ae1'
     AND media_type = 'game_trail';
$$;

CREATE TEMP TABLE hunt_ids(name text PRIMARY KEY, sid uuid) ON COMMIT DROP;

-- 1  The card starts on the inviter's side; b giving up first moves it to b
--    and leaves one trail where it was.
DO $$
DECLARE sid uuid; t0 bigint; v jsonb;
BEGIN
  sid := pg_temp.hunt('e4-moves-1');
  INSERT INTO hunt_ids VALUES ('one', sid);
  IF pg_temp.card_sender(sid) IS DISTINCT FROM '00000000-0000-0000-0000-0000000e4a01' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): the card starts with %, expected a',
      pg_temp.card_sender(sid);
  END IF;
  t0 := pg_temp.trails();
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000e4a02');
  v := public.word_hunt_give_up(sid);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN RAISE EXCEPTION 'CONTRACT VIOLATED (1): b give up: %', v; END IF;
  IF pg_temp.card_sender(sid) IS DISTINCT FROM '00000000-0000-0000-0000-0000000e4a02' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): b finished but the card is with %',
      pg_temp.card_sender(sid);
  END IF;
  IF pg_temp.trails() <> t0 + 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): % trails left, expected 1', pg_temp.trails() - t0;
  END IF;
END $$;

-- 2  a finishing last moves the card back to a; the game completes.
DO $$
DECLARE sid uuid := (SELECT sid FROM hunt_ids WHERE name = 'one'); t0 bigint; v jsonb;
BEGIN
  t0 := pg_temp.trails();
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000e4a01');
  v := public.word_hunt_give_up(sid);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN RAISE EXCEPTION 'CONTRACT VIOLATED (2): a give up: %', v; END IF;
  IF (SELECT status FROM public.game_sessions WHERE id = sid) <> 'completed' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): the game did not complete';
  END IF;
  IF pg_temp.card_sender(sid) IS DISTINCT FROM '00000000-0000-0000-0000-0000000e4a01' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): a finished last but the card is with %',
      pg_temp.card_sender(sid);
  END IF;
  IF pg_temp.trails() <> t0 + 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): % trails left, expected 1', pg_temp.trails() - t0;
  END IF;
END $$;

-- 3  A clock running out is no one's move: b gives up (the card goes to b),
--    then a's clock runs out and the card stays with b, no new trail. The
--    end and auto-end sweeps write the same timed_out, so this covers them
--    (once both have joined a game cannot be ended, only expire).
DO $$
DECLARE sid uuid; t0 bigint; v jsonb;
BEGIN
  sid := pg_temp.hunt('e4-moves-3');
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000e4a02');
  v := public.word_hunt_give_up(sid);
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: b give up: %', v; END IF;
  t0 := pg_temp.trails();
  -- The expiry as the lazy sweep writes it, eleven minutes on.
  PERFORM public.word_hunt_expire_attempts(sid, clock_timestamp() + interval '11 minutes');
  IF (SELECT status FROM public.word_hunt_attempts
       WHERE session_id = sid AND user_id = '00000000-0000-0000-0000-0000000e4a01')
     <> 'timed_out' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (3): fixture did not time a out';
  END IF;
  IF pg_temp.card_sender(sid) IS DISTINCT FROM '00000000-0000-0000-0000-0000000e4a02'
     OR pg_temp.trails() <> t0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (3): a timeout moved the card to % (% trails)',
      pg_temp.card_sender(sid), pg_temp.trails() - t0;
  END IF;
END $$;

-- 4  Snakes and Ladders: b holds the opening roll; rolling moves the card
--    from a (the inviter) to b.
DO $$
DECLARE sid uuid; v jsonb;
BEGIN
  PERFORM pg_temp.fresh();
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000e4a01');
  v := public.snakes_create_session('00000000-0000-0000-0000-0000000e4ae1', 'e4-moves-5');
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: snakes create: %', v; END IF;
  sid := (v->>'session_id')::uuid;
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000e4a02');
  v := public.snakes_accept_session(sid);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: snakes accept: %', v; END IF;
  IF pg_temp.card_sender(sid) IS DISTINCT FROM '00000000-0000-0000-0000-0000000e4a01' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): the Snakes card starts with %', pg_temp.card_sender(sid);
  END IF;
  v := public.snakes_roll_die(sid,
    (SELECT current_round FROM public.game_sessions WHERE id = sid));
  PERFORM pg_temp.act(NULL);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture: b roll: %', v; END IF;
  IF pg_temp.card_sender(sid) IS DISTINCT FROM '00000000-0000-0000-0000-0000000e4a02' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): b rolled but the Snakes card is with %',
      pg_temp.card_sender(sid);
  END IF;
END $$;

-- 5  The trigger function is not callable by app roles.
DO $$
BEGIN
  IF has_function_privilege('authenticated',
       'public.move_game_card_for_word_hunt()', 'EXECUTE')
     OR has_function_privilege('anon',
       'public.move_game_card_for_word_hunt()', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): app roles can call the trigger function';
  END IF;
END $$;

SELECT 'word_hunt_card_moves_contracts: all blocks passed' AS result;
ROLLBACK;
