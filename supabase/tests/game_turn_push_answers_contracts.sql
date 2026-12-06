-- The game push from the answer tables, the cancel-only triggers, and This
-- or That's reminder.
--
-- These contracts pin 20261201100030_game_turn_push_answers.sql: This or
-- That's pick, 36 Questions' answer and Truth or Dare's answered card queue
-- a push for the player whose move it now is; the caller's own pending push
-- is cancelled by every such write, also one that queues nothing; Word
-- Hunt's Start and Truth or Dare's draw cancel the caller's pending push and
-- queue nothing; request_this_or_that_reminder queues the reminder itself.
-- Blocks are numbered as task 2's brief numbers them (10-13 are the rulings
-- made after task 1's review); each RAISE names the contract it protects.
--
-- The fixture helpers are task 1's (game_turn_push_contracts.sql), copied
-- as they are: a contract file stands alone. Callers are set through
-- request.jwt.claims (pg_temp.act). EVERY READ of the queue is made as the
-- table owner (scheduled_notifications has row security and no policy).
-- Each block asserts a row exists before it asserts what the row holds.
BEGIN;

-- One open session per couple and game (20261214100200): a fixture that
-- starts a new game of a type the couple already has open ends the earlier
-- one first, as no caller (nobody is told), the way the app's create would
-- find the couple.
CREATE FUNCTION pg_temp.end_open(p_rel uuid, p_type text) RETURNS void
LANGUAGE plpgsql AS $end_open$
DECLARE v_claims text := current_setting('request.jwt.claims', true);
BEGIN
  PERFORM set_config('request.jwt.claims', '', true);
  UPDATE public.game_sessions SET status = 'abandoned', abandoned_at = now()
   WHERE relationship_id = p_rel AND game_type = p_type
     AND status IN ('invited', 'active');
  PERFORM set_config('request.jwt.claims', coalesce(v_claims, ''), true);
END $end_open$;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000a5a01'),
  ('00000000-0000-0000-0000-0000000a5a02'),
  ('00000000-0000-0000-0000-0000000a5a03') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name, timezone) VALUES
  ('00000000-0000-0000-0000-0000000a5a01', '+15554550501', 'Wilhelmina', NULL),
  ('00000000-0000-0000-0000-0000000a5a02', '+15554550502', 'Bartholomew', NULL),
  ('00000000-0000-0000-0000-0000000a5a03', '+15554550503', 'Outsider', NULL)
  ON CONFLICT (id) DO NOTHING;
DELETE FROM public.notification_settings
 WHERE user_id IN ('00000000-0000-0000-0000-0000000a5a01',
                   '00000000-0000-0000-0000-0000000a5a02');
DELETE FROM public.quiet_states
 WHERE user_id IN ('00000000-0000-0000-0000-0000000a5a01',
                   '00000000-0000-0000-0000-0000000a5a02');

-- a and b are the couple; their chat is open. Which of them is user_a is
-- read from this row wherever a rule depends on it.
INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000a5ae1',
        '00000000-0000-0000-0000-0000000a5a01',
        '00000000-0000-0000-0000-0000000a5a02', 'active')
ON CONFLICT (id) DO NOTHING;

-- ---- task 1's fixture helpers, as they are --------------------------
CREATE FUNCTION pg_temp.act(p_user uuid) RETURNS void
LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims',
    CASE WHEN p_user IS NULL THEN ''
         ELSE json_build_object('sub', p_user, 'role', 'authenticated')::text END,
    true);
$$;

CREATE FUNCTION pg_temp.pending(p_session uuid)
RETURNS SETOF public.scheduled_notifications LANGUAGE sql AS $$
  SELECT * FROM public.scheduled_notifications
   WHERE status = 'pending'
     AND metadata->>'type' = 'game_turn'
     AND metadata->>'session_id' = p_session::text
   ORDER BY created_at, id;
$$;

CREATE FUNCTION pg_temp.turn_rows(p_session uuid)
RETURNS SETOF public.scheduled_notifications LANGUAGE sql AS $$
  SELECT * FROM public.scheduled_notifications
   WHERE metadata->>'type' = 'game_turn'
     AND metadata->>'session_id' = p_session::text
   ORDER BY created_at, id;
$$;

CREATE FUNCTION pg_temp.zone_at(p_hour int) RETURNS text LANGUAGE sql AS $$
  SELECT CASE WHEN n = 0 THEN 'Etc/GMT'
              WHEN n > 0 THEN 'Etc/GMT-' || n
              ELSE 'Etc/GMT+' || (-n) END
  FROM (SELECT CASE WHEN m > 12 THEN m - 24 ELSE m END AS n
        FROM (SELECT (((p_hour - extract(hour FROM now() AT TIME ZONE 'UTC')::int) % 24) + 24) % 24 AS m) a) b $$;

CREATE FUNCTION pg_temp.unthrottle() RETURNS void LANGUAGE sql AS $$
  UPDATE public.game_sessions
     SET created_at = created_at - interval '2 hours'
   WHERE relationship_id = '00000000-0000-0000-0000-0000000a5ae1'
     AND created_at > now() - interval '1 hour';
$$;

CREATE FUNCTION pg_temp.keys_ok(p_meta jsonb) RETURNS boolean
LANGUAGE sql AS $$
  SELECT (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys(p_meta) k)
         = ARRAY['body', 'game_type', 'kind', 'relationship_id', 'session_id',
                 'title', 'type'];
$$;

-- ---- this file's own fixtures ----------------------------------------
-- A This or That game p_initiator made and the other member joined.
CREATE FUNCTION pg_temp.tot_game(p_key text, p_initiator uuid) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE
  v jsonb;
  sid uuid;
  v_other uuid;
BEGIN
  SELECT CASE WHEN r.user_a = p_initiator THEN r.user_b ELSE r.user_a END
    INTO v_other
    FROM public.relationships r WHERE r.id = '00000000-0000-0000-0000-0000000a5ae1';
  -- FIXTURE: one This or That game is open per couple (create returns the
  -- open one), so any earlier game of this file is set aside first.
  PERFORM pg_temp.act(NULL);
  UPDATE public.game_sessions SET status = 'abandoned'
   WHERE relationship_id = '00000000-0000-0000-0000-0000000a5ae1'
     AND game_type = 'this_or_that' AND status IN ('invited', 'active');
  PERFORM pg_temp.unthrottle();
  PERFORM pg_temp.act(p_initiator);
  v := public.create_this_or_that_session('00000000-0000-0000-0000-0000000a5ae1', 'playful', p_key);
  sid := (v->>'id')::uuid;
  IF sid IS NULL THEN
    RAISE EXCEPTION 'fixture: could not create the This or That game (%): %', p_key, v;
  END IF;
  PERFORM pg_temp.act(v_other);
  PERFORM public.accept_this_or_that_session(sid, false, NULL);
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'active'
     OR (SELECT current_round FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 1
     OR EXISTS (SELECT 1 FROM public.this_or_that_round_answers x
                  JOIN public.game_session_rounds r ON r.id = x.round_id
                 WHERE r.session_id = sid) THEN
    RAISE EXCEPTION 'fixture: the This or That game (%) is not a fresh game in play', p_key;
  END IF;
  RETURN sid;
END $$;

CREATE FUNCTION pg_temp.round_of(p_session uuid, p_round int) RETURNS uuid
LANGUAGE sql AS $$
  SELECT id FROM public.game_session_rounds
   WHERE session_id = p_session AND round_number = p_round;
$$;

-- A pending game_turn row for p_user, made by hand (not by a trigger).
CREATE FUNCTION pg_temp.hand_row(p_user uuid, p_session uuid) RETURNS uuid
LANGUAGE sql AS $$
  INSERT INTO public.scheduled_notifications(
    user_id, notification_type, scheduled_for, status, metadata)
  SELECT p_user, 'immediate', now() + interval '60 seconds', 'pending',
    jsonb_build_object('type', 'game_turn', 'kind', 'turn', 'title', 'Your move',
      'body', public.game_type_display_name(s.game_type) || ' is waiting for you.',
      'relationship_id', s.relationship_id, 'session_id', s.id, 'game_type', s.game_type)
    FROM public.game_sessions s WHERE s.id = p_session
  RETURNING id;
$$;

CREATE FUNCTION pg_temp.status_of(p_row uuid) RETURNS text
LANGUAGE sql AS $$
  SELECT status || '/' || coalesce(last_error, '')
    FROM public.scheduled_notifications WHERE id = p_row;
$$;

-- A 36 Questions chapter (status p_status) with one round on a real
-- question; returns the session. The journey is made once.
CREATE FUNCTION pg_temp.tsq_chapter(p_status text, p_chapter int) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE
  v_journey uuid;
  sid uuid;
BEGIN
  PERFORM pg_temp.act(NULL);
  SELECT id INTO v_journey FROM public.thirty_six_question_journeys
   WHERE relationship_id = '00000000-0000-0000-0000-0000000a5ae1'
   ORDER BY created_at LIMIT 1;
  IF v_journey IS NULL THEN
    INSERT INTO public.thirty_six_question_journeys(relationship_id)
    VALUES ('00000000-0000-0000-0000-0000000a5ae1') RETURNING id INTO v_journey;
  END IF;
  PERFORM pg_temp.end_open('00000000-0000-0000-0000-0000000a5ae1', '36_questions');
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, status, journey_id, chapter,
    total_rounds, current_round)
  VALUES ('00000000-0000-0000-0000-0000000a5ae1', '00000000-0000-0000-0000-0000000a5a01',
          '36_questions', p_status, v_journey, p_chapter, 12, 1)
  RETURNING id INTO sid;
  INSERT INTO public.game_session_rounds(session_id, round_number, canonical_question_id, question_text_snapshot)
  SELECT sid, g, c.id, t.question_text
    FROM generate_series(1, 2) g
    JOIN public.thirty_six_questions_canonical c ON c.chapter = p_chapter AND c.intensity_order = g
    JOIN public.thirty_six_questions_translations t ON t.canonical_id = c.id AND t.locale = 'en';
  IF pg_temp.round_of(sid, 1) IS NULL OR pg_temp.round_of(sid, 2) IS NULL THEN
    RAISE EXCEPTION 'fixture: the 36 Questions chapter has no rounds';
  END IF;
  RETURN sid;
END $$;

-- An answer written as the phone writes it: as p_user, under the
-- authenticated role.
CREATE FUNCTION pg_temp.tsq_answer(p_round uuid, p_user uuid, p_text text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.act(p_user);
  SET LOCAL ROLE authenticated;
  INSERT INTO public.thirty_six_question_answers(round_id, user_id, answer_text)
  VALUES (p_round, p_user, p_text);
  RESET ROLE;
END $$;

-- A Truth or Dare game in play, made as the table owner.
CREATE FUNCTION pg_temp.tod_game() RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE sid uuid;
BEGIN
  PERFORM pg_temp.act(NULL);
  PERFORM pg_temp.end_open('00000000-0000-0000-0000-0000000a5ae1', 'truth_or_dare');
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, tone, status, total_rounds, current_round)
  VALUES ('00000000-0000-0000-0000-0000000a5ae1', '00000000-0000-0000-0000-0000000a5a01',
          'truth_or_dare', 'playful', 'active', 5, 1)
  RETURNING id INTO sid;
  RETURN sid;
END $$;

CREATE TEMP TABLE push_ctx(key text PRIMARY KEY, val uuid) ON COMMIT DROP;

-- ---------------------------------------------------------------------
-- 1  THIS OR THAT: A PICK TELLS THE PARTNER; A CHANGED PICK FIRES NOTHING.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  sid uuid;
  v_round uuid;
  r public.scheduled_notifications%ROWTYPE;
  n int;
  n_all int;
BEGIN
  sid := pg_temp.tot_game('p5t2-tot-1', a);
  INSERT INTO push_ctx VALUES ('tot1', sid);
  v_round := pg_temp.round_of(sid, 1);

  PERFORM pg_temp.act(a);
  PERFORM public.submit_this_or_that_answer(v_round, 'a');
  IF NOT EXISTS (SELECT 1 FROM public.this_or_that_round_answers WHERE round_id = v_round AND user_id = a) THEN
    RAISE EXCEPTION 'fixture (1): a''s pick did not land';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): a first pick left % pending game_turn rows, expected exactly one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM b THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): the pick''s push is for % and not for the partner who has not picked', r.user_id;
  END IF;
  IF r.metadata->>'kind' IS DISTINCT FROM 'turn'
     OR r.metadata->>'title' IS DISTINCT FROM 'Your move'
     OR r.metadata->>'body' IS DISTINCT FROM 'This or That is waiting for you.'
     OR r.metadata->>'game_type' IS DISTINCT FROM 'this_or_that'
     OR r.metadata->>'relationship_id' IS DISTINCT FROM rel::text
     OR r.metadata->>'session_id' IS DISTINCT FROM sid::text
     OR NOT pg_temp.keys_ok(r.metadata) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): the pick''s push is wrong: %', r.metadata;
  END IF;
  IF r.scheduled_for IS DISTINCT FROM now() + interval '60 seconds' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): a pick''s push is due at %, not a minute ahead', r.scheduled_for;
  END IF;
  INSERT INTO push_ctx VALUES ('tot1_row_b', r.id);

  -- a changes the pick: the same call again is an update of the same row.
  SELECT count(*) INTO n_all FROM pg_temp.turn_rows(sid);
  PERFORM pg_temp.act(a);
  PERFORM public.submit_this_or_that_answer(v_round, 'b');
  IF (SELECT choice FROM public.this_or_that_round_answers WHERE round_id = v_round AND user_id = a) IS DISTINCT FROM 'b' THEN
    RAISE EXCEPTION 'fixture (1): a''s changed pick did not land';
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_all THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): a changed pick queued a push';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 OR (SELECT id FROM pg_temp.pending(sid)) IS DISTINCT FROM r.id THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): after a changed pick the pending push is not the same one row (% pending)', n;
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 2  THE ROUND COMPLETE: THE NEXT CARD'S CHOOSER IS TOLD, NEVER THE PICKER.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  v_ua uuid;
  v_ub uuid;
  v_chooser uuid;
  v_other uuid;
  sid uuid := (SELECT val FROM push_ctx WHERE key = 'tot1');
  v_round uuid;
  v_row_first uuid;
  v_hand uuid;
  r public.scheduled_notifications%ROWTYPE;
  n int;
  n_all int;
BEGIN
  SELECT user_a, user_b INTO v_ua, v_ub FROM public.relationships
   WHERE id = '00000000-0000-0000-0000-0000000a5ae1';
  -- Round 2's card: user_a when 2 % 2 = 0 (20260934100000:481-486).
  v_chooser := v_ua;

  -- Game 1 (a made it, a picked first): the second picker is b.
  IF b = v_chooser THEN
    RAISE EXCEPTION 'fixture (2): game 1 needs a second picker who is not the chooser';
  END IF;
  v_round := pg_temp.round_of(sid, 1);
  PERFORM pg_temp.act(b);
  PERFORM public.submit_this_or_that_answer(v_round, 'a');
  IF NOT (SELECT both_answered FROM public.game_session_rounds WHERE id = v_round) THEN
    RAISE EXCEPTION 'fixture (2): round 1 is not complete after both picks';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): a completed round left % pending pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM v_chooser OR r.metadata->>'kind' IS DISTINCT FROM 'turn'
     OR r.metadata->>'body' IS DISTINCT FROM 'This or That is waiting for you.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): the completed round''s push is for % (%), not the next card''s chooser',
      r.user_id, r.metadata;
  END IF;
  IF pg_temp.status_of((SELECT val FROM push_ctx WHERE key = 'tot1_row_b')) IS DISTINCT FROM 'cancelled/game_moved' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): the second picker''s own pending push was not cancelled (%)',
      pg_temp.status_of((SELECT val FROM push_ctx WHERE key = 'tot1_row_b'));
  END IF;

  -- Game 2, made by b (so the initiator is not user_a): the chooser picks
  -- second. Nothing for anyone; the chooser's own pending push goes.
  sid := pg_temp.tot_game('p5t2-tot-2', b);
  INSERT INTO push_ctx VALUES ('tot2', sid);
  v_other := CASE WHEN v_chooser = v_ua THEN v_ub ELSE v_ua END;
  v_round := pg_temp.round_of(sid, 1);
  PERFORM pg_temp.act(v_other);
  PERFORM public.submit_this_or_that_answer(v_round, 'a');
  SELECT id INTO v_row_first FROM pg_temp.pending(sid) WHERE user_id = v_chooser;
  IF v_row_first IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): the first pick of game 2 queued nothing for the chooser';
  END IF;
  SELECT count(*) INTO n_all FROM pg_temp.turn_rows(sid);
  PERFORM pg_temp.act(v_chooser);
  PERFORM public.submit_this_or_that_answer(v_round, 'b');
  IF NOT (SELECT both_answered FROM public.game_session_rounds WHERE id = v_round) THEN
    RAISE EXCEPTION 'fixture (2): game 2''s round 1 is not complete';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): the chooser picked last and % push(es) are pending (for %)',
      n, (SELECT array_agg(user_id) FROM pg_temp.pending(sid));
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_all THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): the chooser''s own last pick queued a push';
  END IF;
  IF pg_temp.status_of(v_row_first) IS DISTINCT FROM 'cancelled/game_moved' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): the chooser''s own pending push was not cancelled by their pick (%)',
      pg_temp.status_of(v_row_first);
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 3  THE LAST ROUND'S SECOND PICK QUEUES NO TURN. Both orders: user_a
--    picking last is the one a missing last-round check would show (the
--    chooser of a round after the last would be user_b, not the actor).
-- ---------------------------------------------------------------------
DO $$
DECLARE
  sid uuid;
  v_ua uuid;
  v_ub uuid;
  v_first uuid;
  v_last uuid;
  v_round uuid;
  n_turns int;
  n int;
BEGIN
  SELECT user_a, user_b INTO v_ua, v_ub FROM public.relationships
   WHERE id = '00000000-0000-0000-0000-0000000a5ae1';
  FOREACH v_last IN ARRAY ARRAY[v_ua, v_ub] LOOP
    v_first := CASE WHEN v_last = v_ua THEN v_ub ELSE v_ua END;
    sid := pg_temp.tot_game('p5t2-tot-last-' || v_last::text, v_ua);
    v_round := pg_temp.round_of(sid, 1);
    PERFORM pg_temp.act(v_ua);
    PERFORM public.submit_this_or_that_answer(v_round, 'a');
    PERFORM pg_temp.act(v_ub);
    PERFORM public.submit_this_or_that_answer(v_round, 'a');
    IF NOT (SELECT both_answered FROM public.game_session_rounds WHERE id = v_round) THEN
      RAISE EXCEPTION 'fixture (3): round 1 is not complete';
    END IF;
    -- FIXTURE: a game of two rounds.
    PERFORM pg_temp.act(NULL);
    UPDATE public.game_sessions SET total_rounds = 2 WHERE id = sid;

    PERFORM pg_temp.act(v_ua);
    PERFORM public.choose_this_or_that_next_question(sid, 2, 'preset', NULL);
    v_round := pg_temp.round_of(sid, 2);
    IF v_round IS NULL OR (SELECT current_round FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 2 THEN
      RAISE EXCEPTION 'fixture (3): round 2 was not chosen';
    END IF;
    PERFORM pg_temp.act(v_first);
    PERFORM public.submit_this_or_that_answer(v_round, 'a');
    IF NOT EXISTS (SELECT 1 FROM pg_temp.pending(sid) WHERE user_id = v_last) THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (3): the last round''s first pick queued nothing for the partner (control)';
    END IF;

    SELECT count(*) INTO n_turns FROM pg_temp.turn_rows(sid) WHERE metadata->>'kind' = 'turn';
    PERFORM pg_temp.act(v_last);
    PERFORM public.submit_this_or_that_answer(v_round, 'b');
    IF NOT (SELECT both_answered FROM public.game_session_rounds WHERE id = v_round) THEN
      RAISE EXCEPTION 'fixture (3): the last round is not complete';
    END IF;
    IF (SELECT count(*) FROM pg_temp.turn_rows(sid) WHERE metadata->>'kind' = 'turn') <> n_turns THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (3): the last round''s second pick (by %) queued a turn push',
        CASE WHEN v_last = v_ua THEN 'user_a' ELSE 'user_b' END;
    END IF;
    SELECT count(*) INTO n FROM pg_temp.pending(sid);
    IF n <> 0 THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (3): after the last round''s second pick % push(es) are pending', n;
    END IF;
  END LOOP;
END $$;

-- ---------------------------------------------------------------------
-- 4  THE REMINDER. Queued by the server, due at once; to a quiet partner
--    nothing, and the reply does not tell.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  sid uuid;
  v_round uuid;
  v_turn uuid;
  v jsonb;
  vq jsonb;
  r public.scheduled_notifications%ROWTYPE;
  n int;
  v_raised text;
BEGIN
  -- A round a answered more than two hours ago; b has not.
  sid := pg_temp.tot_game('p5t2-tot-rem', a);
  v_round := pg_temp.round_of(sid, 1);
  PERFORM pg_temp.act(a);
  PERFORM public.submit_this_or_that_answer(v_round, 'a');
  SELECT id INTO v_turn FROM pg_temp.pending(sid) WHERE user_id = b;
  IF v_turn IS NULL THEN
    RAISE EXCEPTION 'fixture (4): a''s pick queued no turn push for b';
  END IF;
  PERFORM pg_temp.act(NULL);
  UPDATE public.this_or_that_round_answers
     SET submitted_at = now() - interval '3 hours'
   WHERE round_id = v_round AND user_id = a;

  PERFORM pg_temp.act(a);
  v := public.request_this_or_that_reminder(sid);
  IF (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys(v) k)
     IS DISTINCT FROM ARRAY['player_id', 'recipient_id', 'sender_name'] THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): the reminder''s reply changed shape: %', v;
  END IF;
  IF v->>'recipient_id' IS DISTINCT FROM b::text
     OR v->'player_id' IS DISTINCT FROM 'null'::jsonb
     OR v->>'sender_name' IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): the reminder''s reply is wrong: %', v;
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): the reminder left % pending pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM b OR r.metadata->>'kind' IS DISTINCT FROM 'reminder'
     OR r.metadata->>'title' IS DISTINCT FROM 'Your move'
     OR r.metadata->>'body' IS DISTINCT FROM 'This or That is waiting for you.'
     OR NOT pg_temp.keys_ok(r.metadata) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): the reminder push is wrong (for %): %', r.user_id, r.metadata;
  END IF;
  IF r.scheduled_for IS DISTINCT FROM now() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): the reminder is due at %, not at once (%)', r.scheduled_for, now();
  END IF;
  IF position('Wilhelmina' IN (r.metadata->>'title') || ' ' || (r.metadata->>'body')) > 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): the reminder names the sender on a lock screen';
  END IF;
  IF pg_temp.status_of(v_turn) IS DISTINCT FROM 'cancelled/game_moved' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): the reminder did not replace b''s pending turn push (%)', pg_temp.status_of(v_turn);
  END IF;
  IF (SELECT remind_last_sent_at FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM now() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): the reminder''s stamp was not written';
  END IF;

  -- A second call: refused, and still one row.
  BEGIN
    PERFORM public.request_this_or_that_reminder(sid);
    v_raised := NULL;
  EXCEPTION WHEN OTHERS THEN
    v_raised := SQLERRM;
  END;
  IF v_raised IS DISTINCT FROM 'A reminder was sent recently' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): a second reminder was not refused as sent recently (got %)', v_raised;
  END IF;
  IF (SELECT count(*) FROM pg_temp.pending(sid)) <> 1
     OR (SELECT id FROM pg_temp.pending(sid)) IS DISTINCT FROM r.id THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): a refused second reminder changed what is pending';
  END IF;

  -- b in a quiet state, in a fresh game: the same reply, the stamp, no row.
  INSERT INTO public.quiet_states(user_id, kind, until)
  VALUES (b, 'hard_time', now() + interval '3 days');
  sid := pg_temp.tot_game('p5t2-tot-rem-quiet', a);
  v_round := pg_temp.round_of(sid, 1);
  PERFORM pg_temp.act(a);
  PERFORM public.submit_this_or_that_answer(v_round, 'a');
  PERFORM pg_temp.act(NULL);
  UPDATE public.this_or_that_round_answers
     SET submitted_at = now() - interval '3 hours'
   WHERE round_id = v_round AND user_id = a;
  PERFORM pg_temp.act(a);
  vq := public.request_this_or_that_reminder(sid);
  IF vq IS DISTINCT FROM v THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): a quiet partner''s reminder answers % where a sent one answers %', vq, v;
  END IF;
  IF (SELECT remind_last_sent_at FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM now() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): a quiet partner''s reminder did not write the stamp';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid) WHERE user_id = b;
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): a partner in a quiet state was queued % push(es)', n;
  END IF;
  DELETE FROM public.quiet_states WHERE user_id = b;

  -- Not available (nobody has picked): refused, no row, no stamp.
  sid := pg_temp.tot_game('p5t2-tot-rem-na', a);
  PERFORM pg_temp.act(a);
  BEGIN
    PERFORM public.request_this_or_that_reminder(sid);
    v_raised := NULL;
  EXCEPTION WHEN OTHERS THEN
    v_raised := SQLERRM;
  END;
  IF v_raised IS DISTINCT FROM 'A reminder is not available for this round' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): an unavailable reminder was not refused (got %)', v_raised;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_temp.turn_rows(sid) WHERE metadata->>'kind' = 'reminder')
     OR EXISTS (SELECT 1 FROM pg_temp.pending(sid) WHERE user_id = b) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): a refused reminder queued a push';
  END IF;
  IF (SELECT remind_last_sent_at FROM public.game_sessions WHERE id = sid) IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (4): a refused reminder wrote the stamp';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 5  TRUTH OR DARE: THE ANSWERED CARD TELLS THE READER.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  sid uuid;
  v_round uuid;
  v jsonb;
  r public.scheduled_notifications%ROWTYPE;
  n int;
  n_all int;
BEGIN
  sid := pg_temp.tod_game();
  INSERT INTO push_ctx VALUES ('tod5', sid);

  -- Round 1, a's card (a drew it).
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id)
  VALUES (sid, 1, a) RETURNING id INTO v_round;
  PERFORM pg_temp.act(a);
  v := public.submit_truth_or_dare_answer(v_round, 'Done.');
  IF NOT coalesce((v->>'both_answered')::boolean, false) THEN
    RAISE EXCEPTION 'fixture (5): a''s submit did not complete the card: %', v;
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): an answered card left % pending pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM b OR r.metadata->>'kind' IS DISTINCT FROM 'turn'
     OR r.metadata->>'title' IS DISTINCT FROM 'Your move'
     OR r.metadata->>'body' IS DISTINCT FROM 'Truth or Dare is waiting for you.'
     OR NOT pg_temp.keys_ok(r.metadata) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): the answered card''s push is wrong (for %): %', r.user_id, r.metadata;
  END IF;
  IF position('Done' IN r.metadata::text) > 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): the push carries the answer';
  END IF;

  -- A round with no active_partner_id whose second answer lands: no row.
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.game_session_rounds(session_id, round_number)
  VALUES (sid, 2) RETURNING id INTO v_round;
  PERFORM pg_temp.act(a);
  PERFORM public.submit_truth_or_dare_answer(v_round, 'First.');
  SELECT count(*) INTO n_all FROM pg_temp.turn_rows(sid);
  PERFORM pg_temp.act(b);
  v := public.submit_truth_or_dare_answer(v_round, 'Second.');
  IF NOT coalesce((v->>'both_answered')::boolean, false) THEN
    RAISE EXCEPTION 'fixture (5): the second answer did not complete the round: %', v;
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_all THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): a round with no active partner queued a push when it completed';
  END IF;

  -- A round left open by the old rule; a sends it again: b is told.
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, answer_a, both_answered)
  VALUES (sid, 3, a, 'Before.', false) RETURNING id INTO v_round;
  PERFORM pg_temp.act(a);
  v := public.submit_truth_or_dare_answer(v_round, 'Again.');
  IF NOT coalesce((v->>'existing')::boolean, false) OR NOT coalesce((v->>'both_answered')::boolean, false) THEN
    RAISE EXCEPTION 'fixture (5): the old-rule round was not closed by the second send: %', v;
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid) WHERE user_id = b AND metadata->>'kind' = 'turn';
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): the old-rule round closed and b has % pending turn push(es), expected one', n;
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_all + 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): the old-rule round did not queue exactly one new row';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_temp.pending(sid) WHERE user_id = a) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (5): a push is pending for the player who answered';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 6  36 QUESTIONS: AN ANSWER TELLS THE PARTNER; AN EDIT FIRES NOTHING;
--    NOTHING BEFORE JOIN.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  sid uuid;
  v_round uuid;
  v_row_b uuid;
  r public.scheduled_notifications%ROWTYPE;
  n int;
  n_all int;
BEGIN
  sid := pg_temp.tsq_chapter('active', 1);
  v_round := pg_temp.round_of(sid, 1);

  PERFORM pg_temp.tsq_answer(v_round, a, 'a answers');
  IF NOT EXISTS (SELECT 1 FROM public.thirty_six_question_answers WHERE round_id = v_round AND user_id = a) THEN
    RAISE EXCEPTION 'fixture (6): a''s answer did not land';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): an answer left % pending pushes, expected one', n;
  END IF;
  SELECT * INTO r FROM pg_temp.pending(sid);
  IF r.user_id IS DISTINCT FROM b OR r.metadata->>'kind' IS DISTINCT FROM 'turn'
     OR r.metadata->>'title' IS DISTINCT FROM 'Your move'
     OR r.metadata->>'body' IS DISTINCT FROM '36 Questions is waiting for you.'
     OR NOT pg_temp.keys_ok(r.metadata) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): the answer''s push is wrong (for %): %', r.user_id, r.metadata;
  END IF;
  IF r.scheduled_for IS DISTINCT FROM now() + interval '60 seconds' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): the answer''s push is due at %, not a minute ahead', r.scheduled_for;
  END IF;
  v_row_b := r.id;

  -- a edits it: an UPDATE, and the app's upsert onto the same row.
  SELECT count(*) INTO n_all FROM pg_temp.turn_rows(sid);
  PERFORM pg_temp.act(a);
  SET LOCAL ROLE authenticated;
  UPDATE public.thirty_six_question_answers SET answer_text = 'a, edited'
   WHERE round_id = v_round AND user_id = a;
  INSERT INTO public.thirty_six_question_answers(round_id, user_id, answer_text)
  VALUES (v_round, a, 'a, upserted')
  ON CONFLICT (round_id, user_id) DO UPDATE SET answer_text = EXCLUDED.answer_text;
  RESET ROLE;
  IF (SELECT answer_text FROM public.thirty_six_question_answers WHERE round_id = v_round AND user_id = a)
     IS DISTINCT FROM 'a, upserted' THEN
    RAISE EXCEPTION 'fixture (6): a''s edits did not land';
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_all
     OR (SELECT count(*) FROM pg_temp.pending(sid)) <> 1
     OR (SELECT id FROM pg_temp.pending(sid)) IS DISTINCT FROM v_row_b THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): an edited answer queued or cancelled a push';
  END IF;

  -- b answers: b's own row goes; a is told.
  PERFORM pg_temp.tsq_answer(v_round, b, 'b answers');
  IF pg_temp.status_of(v_row_b) IS DISTINCT FROM 'cancelled/game_moved' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): b''s answer did not cancel b''s own pending push (%)', pg_temp.status_of(v_row_b);
  END IF;
  SELECT count(*) INTO n FROM pg_temp.pending(sid);
  IF n <> 1 OR (SELECT user_id FROM pg_temp.pending(sid)) IS DISTINCT FROM a THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): after b''s answer % pending, expected one for a', n;
  END IF;

  -- A chapter still 'invited': the inviter's answer queues nothing.
  sid := pg_temp.tsq_chapter('invited', 2);
  PERFORM pg_temp.tsq_answer(pg_temp.round_of(sid, 1), a, 'a, before b joined');
  IF NOT EXISTS (SELECT 1 FROM public.thirty_six_question_answers
                  WHERE round_id = pg_temp.round_of(sid, 1) AND user_id = a) THEN
    RAISE EXCEPTION 'fixture (6): the inviter''s answer did not land';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid);
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (6): an answer in a chapter not yet joined queued % push(es)', n;
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 7  A MIRROR ROUND COMPLETE, A 36 QUESTIONS ROUND COMPLETE: NOTHING.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  sid uuid;
  v_round uuid;
  v_hand uuid;
  n int;
BEGIN
  PERFORM pg_temp.act(NULL);
  PERFORM pg_temp.end_open(rel, 'mirror');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status, total_rounds, current_round)
  VALUES (rel, a, 'mirror', 'active', 3, 1) RETURNING id INTO sid;
  INSERT INTO public.game_session_rounds(session_id, round_number)
  VALUES (sid, 1) RETURNING id INTO v_round;
  PERFORM pg_temp.act(a);
  UPDATE public.game_session_rounds SET both_answered = true WHERE id = v_round;
  IF NOT (SELECT both_answered FROM public.game_session_rounds WHERE id = v_round) THEN
    RAISE EXCEPTION 'fixture (7): the mirror round did not complete';
  END IF;
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid);
  IF n <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (7): a mirror round''s completion queued % push(es)', n;
  END IF;

  -- 36 Questions' round complete: the round trigger does nothing for it
  -- (it must not take the session after mark_thirty_six_round_complete
  -- has updated the round: the skip takes them the other way). A pending
  -- row of the caller's own is left as it is, and nothing is queued; the
  -- lock itself is pinned by race case F of game_turn_push_concurrent_test.sh.
  sid := pg_temp.tsq_chapter('active', 2);
  v_round := pg_temp.round_of(sid, 1);
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.thirty_six_question_answers(round_id, user_id, answer_text)
  VALUES (v_round, a, 'a'), (v_round, '00000000-0000-0000-0000-0000000a5a02', 'b');
  v_hand := pg_temp.hand_row(a, sid);
  SELECT count(*) INTO n FROM pg_temp.turn_rows(sid);
  PERFORM pg_temp.act(a);
  IF NOT public.mark_thirty_six_round_complete(v_round) THEN
    RAISE EXCEPTION 'fixture (7): the 36 Questions round was not marked complete';
  END IF;
  IF pg_temp.status_of(v_hand) IS DISTINCT FROM 'pending/' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (7): the round trigger acted on a 36 Questions round (%)', pg_temp.status_of(v_hand);
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (7): a 36 Questions round''s completion queued a push';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 8  A PUSH THAT FAILS NEVER FAILS THE MOVE: the pick, the answer, the
--    submit (the helper raising), Start and the draw (the cancel raising).
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  sid uuid;
  v_round uuid;
  v jsonb;
  v_def text;
BEGIN
  v_def := pg_get_functiondef('public.game_queue_turn_push(uuid,uuid,text)'::regprocedure);
  CREATE OR REPLACE FUNCTION public.game_queue_turn_push(p_session_id uuid, p_recipient uuid, p_kind text)
    RETURNS void LANGUAGE plpgsql AS $f$
  BEGIN
    RAISE EXCEPTION 'the push is broken on purpose';
  END $f$;

  sid := pg_temp.tot_game('p5t2-tot-fails', a);
  v_round := pg_temp.round_of(sid, 1);
  PERFORM pg_temp.act(a);
  PERFORM public.submit_this_or_that_answer(v_round, 'a');
  IF NOT EXISTS (SELECT 1 FROM public.this_or_that_round_answers WHERE round_id = v_round AND user_id = a) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): a failing push failed the This or That pick';
  END IF;
  PERFORM pg_temp.act(b);
  PERFORM public.submit_this_or_that_answer(v_round, 'b');
  IF NOT (SELECT both_answered FROM public.game_session_rounds WHERE id = v_round) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): a failing push failed the round''s completion';
  END IF;

  sid := pg_temp.tsq_chapter('active', 3);
  v_round := pg_temp.round_of(sid, 1);
  PERFORM pg_temp.tsq_answer(v_round, a, 'a, push broken');
  IF NOT EXISTS (SELECT 1 FROM public.thirty_six_question_answers WHERE round_id = v_round AND user_id = a) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): a failing push failed the 36 Questions answer';
  END IF;

  sid := pg_temp.tod_game();
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id)
  VALUES (sid, 1, a) RETURNING id INTO v_round;
  PERFORM pg_temp.act(a);
  v := public.submit_truth_or_dare_answer(v_round, 'Done.');
  IF NOT coalesce((v->>'both_answered')::boolean, false)
     OR NOT (SELECT both_answered FROM public.game_session_rounds WHERE id = v_round) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): a failing push failed the Truth or Dare submit: %', v;
  END IF;
  EXECUTE v_def;

  -- The cancel raising: Start and the draw still land.
  v_def := pg_get_functiondef('public.game_cancel_turn_push(uuid,uuid)'::regprocedure);
  CREATE OR REPLACE FUNCTION public.game_cancel_turn_push(p_session_id uuid, p_user uuid)
    RETURNS void LANGUAGE plpgsql AS $f$
  BEGIN
    RAISE EXCEPTION 'the cancel is broken on purpose';
  END $f$;

  PERFORM pg_temp.unthrottle();
  PERFORM pg_temp.act(a);
  v := public.word_hunt_create_session(rel, 'p5t2-wh-fails');
  sid := (v->>'session_id')::uuid;
  IF sid IS NULL THEN
    RAISE EXCEPTION 'fixture (8): could not create the hunt: %', v;
  END IF;
  PERFORM pg_temp.act(b);
  PERFORM public.word_hunt_accept_session(sid);
  PERFORM pg_temp.act(a);
  v := public.word_hunt_start(sid);
  IF NOT EXISTS (SELECT 1 FROM public.word_hunt_attempts WHERE session_id = sid AND user_id = a) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): a failing cancel failed Word Hunt''s Start: %', v;
  END IF;

  sid := pg_temp.tod_game();
  PERFORM pg_temp.act(a);
  SET LOCAL ROLE authenticated;
  INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id)
  VALUES (sid, 1, a);
  RESET ROLE;
  IF NOT EXISTS (SELECT 1 FROM public.game_session_rounds WHERE session_id = sid AND round_number = 1) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (8): a failing cancel failed the Truth or Dare draw';
  END IF;
  EXECUTE v_def;
END $$;

-- ---------------------------------------------------------------------
-- 10 THE ACTOR'S OWN PUSH GOES ON A MOVE THAT QUEUES NOTHING: for each
--    answer table a pending row for the actor is made by hand; the actor
--    writes a move that queues nothing; the row is cancelled.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  v_ua uuid;
  v_ub uuid;
  sid uuid;
  v_round uuid;
  v_hand uuid;
  v jsonb;
  n_all int;
BEGIN
  SELECT user_a, user_b INTO v_ua, v_ub FROM public.relationships
   WHERE id = '00000000-0000-0000-0000-0000000a5ae1';

  -- (a) This or That: the chooser of round 2 (user_a) picks second.
  sid := pg_temp.tot_game('p5t2-tot-hand', v_ub);
  v_round := pg_temp.round_of(sid, 1);
  PERFORM pg_temp.act(v_ub);
  PERFORM public.submit_this_or_that_answer(v_round, 'a');
  v_hand := pg_temp.hand_row(v_ua, sid);
  SELECT count(*) INTO n_all FROM pg_temp.turn_rows(sid);
  PERFORM pg_temp.act(v_ua);
  PERFORM public.submit_this_or_that_answer(v_round, 'a');
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_all THEN
    RAISE EXCEPTION 'fixture (10a): the chooser''s last pick queued a push; it is meant to queue nothing';
  END IF;
  IF pg_temp.status_of(v_hand) IS DISTINCT FROM 'cancelled/game_moved' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (10a): a This or That pick that queued nothing left the picker''s own push %', pg_temp.status_of(v_hand);
  END IF;
  -- Control: a pick that does queue (block 1's first pick did).

  -- (b) 36 Questions: b is quiet, so a's answer queues nothing.
  sid := pg_temp.tsq_chapter('active', 1);
  v_hand := pg_temp.hand_row(a, sid);
  INSERT INTO public.quiet_states(user_id, kind, until)
  VALUES (b, 'hard_time', now() + interval '3 days');
  PERFORM pg_temp.tsq_answer(pg_temp.round_of(sid, 1), a, 'a, b is quiet');
  IF EXISTS (SELECT 1 FROM pg_temp.pending(sid) WHERE user_id = b) THEN
    RAISE EXCEPTION 'fixture (10b): a push was queued for a quiet partner';
  END IF;
  IF pg_temp.status_of(v_hand) IS DISTINCT FROM 'cancelled/game_moved' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (10b): a 36 Questions answer that queued nothing left the answerer''s own push %', pg_temp.status_of(v_hand);
  END IF;
  DELETE FROM public.quiet_states WHERE user_id = b;
  -- Control: the same move with b not quiet queues one.
  PERFORM pg_temp.tsq_answer(pg_temp.round_of(sid, 2), a, 'a, b is back');
  IF (SELECT count(*) FROM pg_temp.pending(sid) WHERE user_id = b) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (10b control): with b not quiet, a''s answer did not queue one push for b';
  END IF;

  -- (c) Truth or Dare: a round with no active partner; b's answer completes it.
  sid := pg_temp.tod_game();
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.game_session_rounds(session_id, round_number)
  VALUES (sid, 1) RETURNING id INTO v_round;
  PERFORM pg_temp.act(a);
  PERFORM public.submit_truth_or_dare_answer(v_round, 'First.');
  v_hand := pg_temp.hand_row(b, sid);
  SELECT count(*) INTO n_all FROM pg_temp.turn_rows(sid);
  PERFORM pg_temp.act(b);
  v := public.submit_truth_or_dare_answer(v_round, 'Second.');
  IF NOT coalesce((v->>'both_answered')::boolean, false) THEN
    RAISE EXCEPTION 'fixture (10c): b''s answer did not complete the round: %', v;
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_all THEN
    RAISE EXCEPTION 'fixture (10c): the round with no active partner queued a push';
  END IF;
  IF pg_temp.status_of(v_hand) IS DISTINCT FROM 'cancelled/game_moved' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (10c): a Truth or Dare submit that queued nothing left the submitter''s own push %', pg_temp.status_of(v_hand);
  END IF;
  -- Control: block 5's first submit queued one.
END $$;

-- ---------------------------------------------------------------------
-- 11 WORD HUNT'S START CANCELS THE STARTER'S PENDING PUSH; QUEUES NOTHING.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  sid uuid;
  v jsonb;
  v_joined uuid;
  v_hand_b uuid;
  n_all int;
BEGIN
  -- FIXTURE: block 8's hunt is still open, and create returns an open one.
  PERFORM pg_temp.act(NULL);
  UPDATE public.game_sessions SET status = 'abandoned'
   WHERE relationship_id = rel AND game_type = 'word_hunt' AND status IN ('invited', 'active');
  PERFORM pg_temp.unthrottle();
  PERFORM pg_temp.act(a);
  v := public.word_hunt_create_session(rel, 'p5t2-wh-start');
  sid := (v->>'session_id')::uuid;
  IF sid IS NULL THEN
    RAISE EXCEPTION 'fixture (11): could not create the hunt: %', v;
  END IF;
  PERFORM pg_temp.act(b);
  PERFORM public.word_hunt_accept_session(sid);
  SELECT id INTO v_joined FROM pg_temp.pending(sid)
   WHERE user_id = a AND metadata->>'kind' = 'joined';
  IF v_joined IS NULL THEN
    RAISE EXCEPTION 'fixture (11): b''s Join queued no joined push for a';
  END IF;
  v_hand_b := pg_temp.hand_row(b, sid);
  SELECT count(*) INTO n_all FROM pg_temp.turn_rows(sid);

  -- Only the row's own player, and only a real caller: an attempt for a
  -- written with b as the caller, or with no caller, cancels nothing.
  PERFORM pg_temp.act(b);
  INSERT INTO public.word_hunt_attempts(session_id, user_id, started_at) VALUES (sid, a, now());
  IF pg_temp.status_of(v_joined) IS DISTINCT FROM 'pending/' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11): an attempt for a written by b cancelled a''s push (%)', pg_temp.status_of(v_joined);
  END IF;
  DELETE FROM public.word_hunt_attempts WHERE session_id = sid AND user_id = a;
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.word_hunt_attempts(session_id, user_id, started_at) VALUES (sid, a, now());
  IF pg_temp.status_of(v_joined) IS DISTINCT FROM 'pending/' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11): an attempt written with no caller cancelled a''s push (%)', pg_temp.status_of(v_joined);
  END IF;
  DELETE FROM public.word_hunt_attempts WHERE session_id = sid AND user_id = a;

  -- a taps Start inside the minute.
  PERFORM pg_temp.act(a);
  v := public.word_hunt_start(sid);
  IF NOT EXISTS (SELECT 1 FROM public.word_hunt_attempts WHERE session_id = sid AND user_id = a) THEN
    RAISE EXCEPTION 'fixture (11): a''s Start did not land: %', v;
  END IF;
  IF pg_temp.status_of(v_joined) IS DISTINCT FROM 'cancelled/game_moved' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11): a''s Start did not cancel "Your partner has joined" (%)', pg_temp.status_of(v_joined);
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_all THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11): Word Hunt''s Start queued a push';
  END IF;
  IF pg_temp.status_of(v_hand_b) IS DISTINCT FROM 'pending/' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (11): a''s Start touched the partner''s pending push (%)', pg_temp.status_of(v_hand_b);
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 12 TRUTH OR DARE'S DRAW CANCELS THE DRAWER'S PENDING PUSH; QUEUES NOTHING.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  rel uuid := '00000000-0000-0000-0000-0000000a5ae1';
  sid uuid;
  v_joined uuid;
  v_hand_b uuid;
  n_all int;
BEGIN
  PERFORM pg_temp.act(a);
  PERFORM pg_temp.end_open(rel, 'truth_or_dare');
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, tone, status, total_rounds, current_round)
  VALUES (rel, a, 'truth_or_dare', 'playful', 'invited', 3, 1)
  RETURNING id INTO sid;
  PERFORM pg_temp.act(b);
  SET LOCAL ROLE authenticated;
  UPDATE public.game_sessions SET status = 'active', current_round = 1, started_at = now()
   WHERE id = sid;
  RESET ROLE;
  SELECT id INTO v_joined FROM pg_temp.pending(sid)
   WHERE user_id = a AND metadata->>'kind' = 'joined';
  IF v_joined IS NULL THEN
    RAISE EXCEPTION 'fixture (12): b''s Join queued no joined push for a';
  END IF;
  v_hand_b := pg_temp.hand_row(b, sid);
  SELECT count(*) INTO n_all FROM pg_temp.turn_rows(sid);

  -- Not the caller's own card: b writes a round whose player is a.
  PERFORM pg_temp.act(b);
  INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id) VALUES (sid, 9, a);
  IF pg_temp.status_of(v_joined) IS DISTINCT FROM 'pending/' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (12): a round for a written by b cancelled a''s push (%)', pg_temp.status_of(v_joined);
  END IF;
  DELETE FROM public.game_session_rounds WHERE session_id = sid AND round_number = 9;

  -- a draws the first card inside the minute, as the phone does.
  PERFORM pg_temp.act(a);
  SET LOCAL ROLE authenticated;
  INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id) VALUES (sid, 1, a);
  RESET ROLE;
  IF NOT EXISTS (SELECT 1 FROM public.game_session_rounds WHERE session_id = sid AND round_number = 1) THEN
    RAISE EXCEPTION 'fixture (12): a''s draw did not land';
  END IF;
  IF pg_temp.status_of(v_joined) IS DISTINCT FROM 'cancelled/game_moved' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (12): a''s draw did not cancel "Your partner has joined" (%)', pg_temp.status_of(v_joined);
  END IF;
  IF (SELECT count(*) FROM pg_temp.turn_rows(sid)) <> n_all THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (12): the draw queued a push';
  END IF;
  IF pg_temp.status_of(v_hand_b) IS DISTINCT FROM 'pending/' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (12): a''s draw touched the partner''s pending push (%)', pg_temp.status_of(v_hand_b);
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 13 WHO MAY CALL: the new trigger functions by no client; the reminder
--    by a signed-in player only, as before. Every push function carries
--    the lock_timeout valve.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  v_fn text;
  v_role text;
BEGIN
  FOREACH v_fn IN ARRAY ARRAY[
    'public.game_push_on_this_or_that_pick()',
    'public.game_push_on_round_complete()',
    'public.game_push_lock_on_thirty_six_answer()',
    'public.game_push_on_thirty_six_answer()',
    'public.game_push_lock_on_round_answer()',
    'public.game_push_cancel_on_word_hunt_start()',
    'public.game_push_cancel_on_round_drawn()',
    -- task 1's three carry the same valve (20261201100020's LOCK TIMEOUT)
    'public.game_cancel_turn_push(uuid,uuid)',
    'public.game_queue_turn_push(uuid,uuid,text)',
    'public.game_push_on_session_change()'] LOOP
    IF to_regprocedure(v_fn) IS NULL THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (13): % does not exist', v_fn;
    END IF;
    IF (SELECT NOT prosecdef
               OR proconfig IS DISTINCT FROM ARRAY['search_path=""', 'lock_timeout=250ms']
          FROM pg_proc WHERE oid = to_regprocedure(v_fn)) THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (13): % is not SECURITY DEFINER with search_path = '''' and lock_timeout = 250ms (%)',
        v_fn, (SELECT proconfig FROM pg_proc WHERE oid = to_regprocedure(v_fn));
    END IF;
    FOREACH v_role IN ARRAY ARRAY['anon', 'authenticated'] LOOP
      IF has_function_privilege(v_role, v_fn, 'EXECUTE') THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED (13): % can execute %', v_role, v_fn;
      END IF;
    END LOOP;
  END LOOP;
  IF has_function_privilege('anon', 'public.request_this_or_that_reminder(uuid)', 'EXECUTE')
     OR NOT has_function_privilege('authenticated', 'public.request_this_or_that_reminder(uuid)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (13): the reminder''s grants changed';
  END IF;
  IF (SELECT count(*) FROM pg_proc WHERE proname = 'request_this_or_that_reminder') <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (13): request_this_or_that_reminder has a second overload';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- 14 THE VALVE IS PUSH CODE'S ONLY: the caller's own lock_timeout is what
--    it was after every push path, also after an error caught inside one.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000a5a01';
  b uuid := '00000000-0000-0000-0000-0000000a5a02';
  sid uuid;
  v_round uuid;
  v_def text;
  v_seen text;
BEGIN
  PERFORM set_config('lock_timeout', '7s', true);

  -- The trigger paths: a pick, a 36 Questions answer, a Truth or Dare submit.
  sid := pg_temp.tot_game('p5t2-tot-valve', a);
  PERFORM pg_temp.act(a);
  PERFORM public.submit_this_or_that_answer(pg_temp.round_of(sid, 1), 'a');
  v_seen := current_setting('lock_timeout');
  IF v_seen IS DISTINCT FROM '7s' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (14): after a pick the caller''s lock_timeout is %, not 7s', v_seen;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_temp.pending(sid) WHERE user_id = b) THEN
    RAISE EXCEPTION 'fixture (14): the pick queued nothing (the push path did not run)';
  END IF;

  sid := pg_temp.tsq_chapter('active', 3);
  PERFORM pg_temp.tsq_answer(pg_temp.round_of(sid, 2), a, 'a, valve');
  v_seen := current_setting('lock_timeout');
  IF v_seen IS DISTINCT FROM '7s' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (14): after a 36 Questions answer the caller''s lock_timeout is %, not 7s', v_seen;
  END IF;

  sid := pg_temp.tod_game();
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id)
  VALUES (sid, 1, a) RETURNING id INTO v_round;
  PERFORM pg_temp.act(a);
  PERFORM public.submit_truth_or_dare_answer(v_round, 'Done.');
  v_seen := current_setting('lock_timeout');
  IF v_seen IS DISTINCT FROM '7s' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (14): after a Truth or Dare submit the caller''s lock_timeout is %, not 7s', v_seen;
  END IF;

  -- The two functions called directly.
  PERFORM public.game_cancel_turn_push(sid, a);
  PERFORM public.game_queue_turn_push(sid, b, 'turn');
  v_seen := current_setting('lock_timeout');
  IF v_seen IS DISTINCT FROM '7s' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (14): after the helper the caller''s lock_timeout is %, not 7s', v_seen;
  END IF;

  -- An error caught inside a push trigger (the helper raising).
  v_def := pg_get_functiondef('public.game_queue_turn_push(uuid,uuid,text)'::regprocedure);
  CREATE OR REPLACE FUNCTION public.game_queue_turn_push(p_session_id uuid, p_recipient uuid, p_kind text)
    RETURNS void LANGUAGE plpgsql AS $f$
  BEGIN
    RAISE EXCEPTION 'the push is broken on purpose';
  END $f$;
  PERFORM pg_temp.tsq_answer(pg_temp.round_of(pg_temp.tsq_chapter('active', 1), 1), a, 'a, caught');
  v_seen := current_setting('lock_timeout');
  EXECUTE v_def;
  IF v_seen IS DISTINCT FROM '7s' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (14): after an error caught in push code the caller''s lock_timeout is %, not 7s', v_seen;
  END IF;
END $$;

ROLLBACK;
