-- This or That, all at once (20270113100500; owner 2026-12-13).
--
-- Each partner answers all ten cards at their own pace and locks them in.
-- Answers stay private until both have locked in; the second lock-in
-- reveals every round and finishes the game in one transaction. The
-- between-rounds chooser is gone.
--
-- Run on attune_spec3a only: BEGIN; ... ROLLBACK;.
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000f7b01'),
  ('00000000-0000-0000-0000-0000000f7b02'),
  ('00000000-0000-0000-0000-0000000f7b03') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name, timezone) VALUES
  ('00000000-0000-0000-0000-0000000f7b01', '+15554564401', 'Annika', NULL),
  ('00000000-0000-0000-0000-0000000f7b02', '+15554564402', 'Barnaby', NULL),
  ('00000000-0000-0000-0000-0000000f7b03', '+15554564403', 'Outsider', NULL)
  ON CONFLICT (id) DO NOTHING;
-- Annika is user_a, Barnaby user_b.
INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000f7be1',
        '00000000-0000-0000-0000-0000000f7b01',
        '00000000-0000-0000-0000-0000000f7b02', 'active')
ON CONFLICT (id) DO NOTHING;

CREATE FUNCTION pg_temp.as_user(p_user uuid) RETURNS void
LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims',
    json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
$$;

CREATE FUNCTION pg_temp.expect_refused(p_label text, p_sql text, p_expect text)
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  BEGIN
    EXECUTE p_sql;
  EXCEPTION WHEN OTHERS THEN
    IF position(p_expect IN SQLERRM) = 0 THEN
      RAISE EXCEPTION '%: refused with "%", expected "%"', p_label, SQLERRM, p_expect;
    END IF;
    RETURN;
  END;
  RAISE EXCEPTION '%: was not refused', p_label;
END;
$$;

CREATE FUNCTION pg_temp.round_id(p_session uuid, p_round integer) RETURNS uuid
LANGUAGE sql AS $$
  SELECT id FROM public.game_session_rounds
   WHERE session_id = p_session AND round_number = p_round;
$$;

-- As p_user, picks p_choice on rounds p_from..p_to of p_session.
CREATE FUNCTION pg_temp.pick(p_user uuid, p_session uuid, p_from integer,
                             p_to integer, p_choice text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.as_user(p_user);
  FOR n IN p_from..p_to LOOP
    PERFORM public.submit_this_or_that_answer(pg_temp.round_id(p_session, n), p_choice);
  END LOOP;
END;
$$;

CREATE FUNCTION pg_temp.queued(p_user uuid, p_session uuid) RETURNS integer
LANGUAGE sql AS $$
  SELECT count(*)::integer FROM public.scheduled_notifications
   WHERE user_id = p_user AND metadata->>'session_id' = p_session::text
     AND status = 'pending';
$$;

-- One open game per couple (game_sessions_one_open_per_game): each game
-- below is opened once the one before it has closed.
CREATE FUNCTION pg_temp.open_game(p_id uuid, p_round integer,
                                  p_started timestamptz) RETURNS void
LANGUAGE sql AS $$
  INSERT INTO public.game_sessions(id, relationship_id, initiator_id, game_type,
                                   status, tone, current_round, total_rounds,
                                   started_at, created_at)
  VALUES (p_id, '00000000-0000-0000-0000-0000000f7be1',
          '00000000-0000-0000-0000-0000000f7b01', 'this_or_that',
          'active', 'playful', p_round, 10, p_started, p_started);
  INSERT INTO public.game_session_rounds(session_id, round_number, question_id)
  SELECT p_id, n, q.id
    FROM generate_series(1, 10) n
    JOIN LATERAL (SELECT id FROM public.game_questions
                   WHERE game_type = 'this_or_that'
                   ORDER BY id OFFSET n LIMIT 1) q ON true;
$$;

-- g1: a fresh game of ten.
SELECT pg_temp.open_game('00000000-0000-0000-0000-0000000f7b51', 1, now());

-- [any_order] any round, in any order, and a change: the rounds stay sealed.
DO $$
DECLARE g uuid := '00000000-0000-0000-0000-0000000f7b51';
BEGIN
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000f7b01');
  PERFORM public.submit_this_or_that_answer(pg_temp.round_id(g, 7), 'a');
  PERFORM public.submit_this_or_that_answer(pg_temp.round_id(g, 2), 'a');
  PERFORM public.submit_this_or_that_answer(pg_temp.round_id(g, 10), 'b');
  PERFORM public.submit_this_or_that_answer(pg_temp.round_id(g, 2), 'b');
  IF EXISTS (SELECT 1 FROM public.game_session_rounds
              WHERE session_id = g AND (both_answered OR answer_a IS NOT NULL)) THEN
    RAISE EXCEPTION '[any_order] a round was written before the reveal';
  END IF;
END $$;

-- Both answer everything: rounds 1-4 the same, 5-10 different.
SELECT pg_temp.pick('00000000-0000-0000-0000-0000000f7b01',
                    '00000000-0000-0000-0000-0000000f7b51', 1, 10, 'a');
SELECT pg_temp.pick('00000000-0000-0000-0000-0000000f7b02',
                    '00000000-0000-0000-0000-0000000f7b51', 1, 4, 'a');
SELECT pg_temp.pick('00000000-0000-0000-0000-0000000f7b02',
                    '00000000-0000-0000-0000-0000000f7b51', 5, 9, 'b');

-- [hidden] neither has locked in: each sees only their own side.
DO $$
DECLARE g uuid := '00000000-0000-0000-0000-0000000f7b51';
BEGIN
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000f7b02');
  IF EXISTS (SELECT 1 FROM public.this_or_that_round_state(g) j
              WHERE j->>'answer_a' IS NOT NULL) THEN
    RAISE EXCEPTION '[hidden] Barnaby can read Annika''s picks';
  END IF;
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000f7b01');
  IF EXISTS (SELECT 1 FROM public.this_or_that_round_state(g) j
              WHERE j->>'answer_b' IS NOT NULL) THEN
    RAISE EXCEPTION '[hidden] Annika can read Barnaby''s picks';
  END IF;
  IF EXISTS (SELECT 1 FROM public.this_or_that_round_state(g) j
              WHERE j ? 'next_chooser_id') THEN
    RAISE EXCEPTION '[hidden] the round state still names a chooser';
  END IF;
END $$;

-- [lock_needs_all] Barnaby has nine.
SELECT pg_temp.as_user('00000000-0000-0000-0000-0000000f7b02');
SELECT pg_temp.expect_refused('[lock_needs_all]',
  $q$SELECT public.lock_in_this_or_that_answers('00000000-0000-0000-0000-0000000f7b51')$q$,
  'Answer every question first');

-- [no_push_per_answer] Barnaby's tenth pick queues nothing for Annika.
DO $$
DECLARE before integer;
BEGIN
  before := pg_temp.queued('00000000-0000-0000-0000-0000000f7b01',
                           '00000000-0000-0000-0000-0000000f7b51');
  PERFORM pg_temp.pick('00000000-0000-0000-0000-0000000f7b02',
                       '00000000-0000-0000-0000-0000000f7b51', 10, 10, 'b');
  IF pg_temp.queued('00000000-0000-0000-0000-0000000f7b01',
                    '00000000-0000-0000-0000-0000000f7b51') <> before THEN
    RAISE EXCEPTION '[no_push_per_answer] an answer queued a push';
  END IF;
END $$;

-- [first_lock] Annika locks in first.
DO $$
DECLARE
  g uuid := '00000000-0000-0000-0000-0000000f7b51';
  r jsonb;
  st jsonb;
  m record;
  v0 bigint;
  v1 bigint;
BEGIN
  SELECT state_version INTO v0 FROM public.game_sessions WHERE id = g;
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000f7b01');
  r := public.lock_in_this_or_that_answers(g);
  IF (r->>'revealed')::boolean IS NOT FALSE THEN
    RAISE EXCEPTION '[first_lock] revealed on the first lock-in: %', r;
  END IF;
  -- [live_lock] the session row moves, so the cards and the partner's
  -- screen (which listen to game_sessions) hear of the lock-in.
  SELECT state_version INTO v1 FROM public.game_sessions WHERE id = g;
  IF v1 IS NOT DISTINCT FROM v0 THEN
    RAISE EXCEPTION '[live_lock] the first lock-in left the session row as it was';
  END IF;
  r := public.lock_in_this_or_that_answers(g);
  IF (SELECT state_version FROM public.game_sessions WHERE id = g) <> v1 THEN
    RAISE EXCEPTION '[live_lock] a repeated lock-in moved the session row again';
  END IF;
  IF (SELECT status FROM public.game_sessions WHERE id = g) <> 'active' THEN
    RAISE EXCEPTION '[first_lock] the game is no longer active';
  END IF;
  IF pg_temp.queued('00000000-0000-0000-0000-0000000f7b02', g) <> 1 THEN
    RAISE EXCEPTION '[first_lock] no turn push queued for Barnaby';
  END IF;

  -- [locked_final]
  PERFORM pg_temp.expect_refused('[locked_final]',
    format('SELECT public.submit_this_or_that_answer(%L, %L)',
           pg_temp.round_id(g, 3), 'b'),
    'Answers are locked in');

  -- [whose_move]
  SELECT * INTO m FROM public.session_game_round_state__ungated(g);
  IF m.viewer_answered IS NOT TRUE OR m.partner_answered IS NOT FALSE THEN
    RAISE EXCEPTION '[whose_move] Annika sees %', m;
  END IF;

  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000f7b02');
  SELECT * INTO m FROM public.session_game_round_state__ungated(g);
  IF m.viewer_answered IS NOT FALSE OR m.partner_answered IS NOT TRUE THEN
    RAISE EXCEPTION '[whose_move] Barnaby sees %', m;
  END IF;

  st := public.this_or_that_play_state(g);
  IF st->>'partner_locked_at' IS NULL OR st->>'my_locked_at' IS NOT NULL
     OR (st->>'partner_answered_count')::integer <> 10
     OR (st->>'my_answered_count')::integer <> 10 THEN
    RAISE EXCEPTION '[first_lock] Barnaby''s play state is %', st;
  END IF;
END $$;

-- [second_lock] Barnaby locks in: everything turns over, the game ends.
DO $$
DECLARE
  g uuid := '00000000-0000-0000-0000-0000000f7b51';
  r jsonb;
  s public.game_sessions%ROWTYPE;
BEGIN
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000f7b02');
  r := public.lock_in_this_or_that_answers(g);
  IF (r->>'revealed')::boolean IS NOT TRUE THEN
    RAISE EXCEPTION '[second_lock] not revealed: %', r;
  END IF;
  SELECT * INTO s FROM public.game_sessions WHERE id = g;
  IF s.status <> 'completed' OR s.match_count <> 4
     OR s.total_rounds_completed <> 10 OR s.current_round <> 10
     OR s.completed_at IS NULL THEN
    RAISE EXCEPTION '[second_lock] session is %', to_jsonb(s);
  END IF;
  IF (SELECT count(*) FROM public.game_session_rounds
       WHERE session_id = g AND both_answered
         AND answer_a IS NOT NULL AND answer_b IS NOT NULL) <> 10 THEN
    RAISE EXCEPTION '[second_lock] not every round is revealed';
  END IF;

  -- Again, by either: nothing changes.
  r := public.lock_in_this_or_that_answers(g);
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000f7b01');
  r := public.lock_in_this_or_that_answers(g);
  IF (r->>'revealed')::boolean IS NOT TRUE
     OR (SELECT match_count FROM public.game_sessions WHERE id = g) <> 4 THEN
    RAISE EXCEPTION '[second_lock] a repeat lock-in changed the game: %', r;
  END IF;
END $$;

-- [seen] the first opening of the reveal, per player.
DO $$
DECLARE
  g uuid := '00000000-0000-0000-0000-0000000f7b51';
  v0 bigint;
  v1 bigint;
BEGIN
  SELECT state_version INTO v0 FROM public.game_sessions WHERE id = g;
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000f7b01');
  IF public.mark_this_or_that_reveal_seen(g) IS NOT TRUE THEN
    RAISE EXCEPTION '[seen] Annika''s first opening was not first';
  END IF;
  -- [live_seen] the card's "Reveal ready" hears that it was watched.
  SELECT state_version INTO v1 FROM public.game_sessions WHERE id = g;
  IF v1 IS NOT DISTINCT FROM v0 THEN
    RAISE EXCEPTION '[live_seen] marking the reveal seen left the session row as it was';
  END IF;
  IF public.mark_this_or_that_reveal_seen(g) IS NOT FALSE THEN
    RAISE EXCEPTION '[seen] Annika''s second opening counted as first';
  END IF;
  IF (SELECT state_version FROM public.game_sessions WHERE id = g) <> v1 THEN
    RAISE EXCEPTION '[live_seen] a second opening moved the session row again';
  END IF;
  IF public.this_or_that_play_state(g)->>'my_reveal_seen_at' IS NULL THEN
    RAISE EXCEPTION '[seen] the play state does not say it was seen';
  END IF;
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000f7b02');
  IF public.mark_this_or_that_reveal_seen(g) IS NOT TRUE THEN
    RAISE EXCEPTION '[seen] Barnaby''s first opening was not first';
  END IF;
END $$;

-- [old_game] g2, begun under the old rules: round 1 is already revealed.
SELECT pg_temp.open_game('00000000-0000-0000-0000-0000000f7b52', 2, now());
UPDATE public.game_session_rounds
   SET answer_a = 'a', answer_b = 'b', both_answered = true,
       answer_a_submitted_at = now(), answer_b_submitted_at = now(),
       reveal_triggered_at = now()
 WHERE session_id = '00000000-0000-0000-0000-0000000f7b52' AND round_number = 1;
INSERT INTO public.this_or_that_round_answers(round_id, user_id, choice)
VALUES (pg_temp.round_id('00000000-0000-0000-0000-0000000f7b52', 1),
        '00000000-0000-0000-0000-0000000f7b01', 'a'),
       (pg_temp.round_id('00000000-0000-0000-0000-0000000f7b52', 1),
        '00000000-0000-0000-0000-0000000f7b02', 'b');
DO $$
DECLARE g uuid := '00000000-0000-0000-0000-0000000f7b52';
BEGIN
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000f7b01');
  PERFORM pg_temp.expect_refused('[old_game]',
    format('SELECT public.submit_this_or_that_answer(%L, %L)',
           pg_temp.round_id(g, 1), 'b'),
    'Round is already revealed');
  PERFORM pg_temp.pick('00000000-0000-0000-0000-0000000f7b01', g, 2, 10, 'a');
  PERFORM pg_temp.pick('00000000-0000-0000-0000-0000000f7b02', g, 2, 10, 'a');
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000f7b01');
  PERFORM public.lock_in_this_or_that_answers(g);
  PERFORM pg_temp.as_user('00000000-0000-0000-0000-0000000f7b02');
  PERFORM public.lock_in_this_or_that_answers(g);
  IF (SELECT status FROM public.game_sessions WHERE id = g) <> 'completed'
     OR (SELECT match_count FROM public.game_sessions WHERE id = g) <> 9
     OR (SELECT count(*) FROM public.game_session_rounds
          WHERE session_id = g AND both_answered) <> 10 THEN
    RAISE EXCEPTION '[old_game] did not finish as expected';
  END IF;
END $$;

-- [outsider]
SELECT pg_temp.as_user('00000000-0000-0000-0000-0000000f7b03');
SELECT pg_temp.expect_refused('[outsider] lock',
  $q$SELECT public.lock_in_this_or_that_answers('00000000-0000-0000-0000-0000000f7b51')$q$,
  'unavailable');
SELECT pg_temp.expect_refused('[outsider] seen',
  $q$SELECT public.mark_this_or_that_reveal_seen('00000000-0000-0000-0000-0000000f7b51')$q$,
  'unavailable');
DO $$
BEGIN
  IF public.this_or_that_play_state('00000000-0000-0000-0000-0000000f7b51') IS NOT NULL THEN
    RAISE EXCEPTION '[outsider] read a play state';
  END IF;
END $$;

-- [expiry] 72 hours from the start for both to lock in.
SELECT set_config('request.jwt.claims', '', true);
SELECT pg_temp.open_game('00000000-0000-0000-0000-0000000f7b53', 1,
                         now() - interval '73 hours');
SELECT public.expire_stale_session_games();
DO $$
BEGIN
  IF (SELECT status FROM public.game_sessions
       WHERE id = '00000000-0000-0000-0000-0000000f7b53') <> 'abandoned' THEN
    RAISE EXCEPTION '[expiry] a game 73 hours old was kept';
  END IF;
END $$;
SELECT pg_temp.open_game('00000000-0000-0000-0000-0000000f7b54', 1,
                         now() - interval '71 hours');
SELECT public.expire_stale_session_games();
DO $$
BEGIN
  IF (SELECT status FROM public.game_sessions
       WHERE id = '00000000-0000-0000-0000-0000000f7b54') <> 'active' THEN
    RAISE EXCEPTION '[expiry] a game 71 hours old was ended';
  END IF;
END $$;

-- [gone] the chooser.
DO $$
BEGIN
  IF to_regprocedure('public.choose_this_or_that_next_question(uuid,integer,text,uuid)') IS NOT NULL
     OR to_regprocedure('public.this_or_that_chooser(uuid,integer)') IS NOT NULL
     OR to_regprocedure('public.complete_this_or_that_session(uuid)') IS NOT NULL THEN
    RAISE EXCEPTION '[gone] the chooser or the client completion is still there';
  END IF;
END $$;

ROLLBACK;
