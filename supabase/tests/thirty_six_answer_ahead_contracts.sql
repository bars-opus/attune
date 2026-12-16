-- 36 Questions, answer ahead (20270113100600): each player's reveals seen.
--
-- A player may answer ahead of the partner; a round revealed while they
-- were elsewhere is then shown to them once, on its own screen. The
-- server keeps, per player, which revealed rounds they have seen
-- (thirty_six_reveals_seen) and answers only the viewer's own.
BEGIN;

CREATE FUNCTION pg_temp.as_user(p_user uuid) RETURNS void
LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims',
    json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
$$;

-- Runs p_sql and hands back the message it was refused with (NULL when it
-- went through).
CREATE FUNCTION pg_temp.refusal(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE p_sql;
  RETURN NULL;
EXCEPTION WHEN OTHERS THEN
  RETURN SQLERRM;
END;
$$;

CREATE TEMP TABLE ctx(key text PRIMARY KEY, val uuid);
GRANT ALL ON ctx TO PUBLIC;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-00000036b001'),
  ('00000000-0000-0000-0000-00000036b002'),
  ('00000000-0000-0000-0000-00000036b003') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-00000036b001', '+15553637001', 'AA1'),
  ('00000000-0000-0000-0000-00000036b002', '+15553637002', 'AA2'),
  ('00000000-0000-0000-0000-00000036b003', '+15553637003', 'AA3')
  ON CONFLICT (id) DO NOTHING;

-- A couple (a, b), one Chapter 1 session with four rounds; c is nobody's.
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000036b001';
  b uuid := '00000000-0000-0000-0000-00000036b002';
  q uuid[];
  qt text[];
  v_rel uuid;
  v_journey uuid;
  s uuid;
  r uuid;
BEGIN
  SELECT array_agg(c.id ORDER BY c.intensity_order),
         array_agg(t.question_text ORDER BY c.intensity_order)
    INTO q, qt
    FROM public.thirty_six_questions_canonical c
    JOIN public.thirty_six_questions_translations t
      ON t.canonical_id = c.id AND t.locale = 'en'
   WHERE c.chapter = 1 AND c.active AND c.intensity_order <= 6;

  INSERT INTO public.relationships(user_a, user_b, status)
  VALUES (a, b, 'active') RETURNING id INTO v_rel;
  INSERT INTO public.thirty_six_question_journeys(relationship_id)
  VALUES (v_rel) RETURNING id INTO v_journey;
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, status, journey_id, chapter,
    total_rounds, current_round
  ) VALUES (v_rel, a, '36_questions', 'active', v_journey, 1, 12, 1)
  RETURNING id INTO s;
  INSERT INTO ctx VALUES ('s', s);
  FOR i IN 1..4 LOOP
    INSERT INTO public.game_session_rounds(
      session_id, round_number, canonical_question_id, question_text_snapshot
    ) VALUES (s, i, q[i], qt[i]) RETURNING id INTO r;
    INSERT INTO ctx VALUES ('r' || i, r);
  END LOOP;
END $$;

-- [one_push] a answers rounds 1-3 ahead of b: one pending push for b.
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000036b001';
  b uuid := '00000000-0000-0000-0000-00000036b002';
  s uuid := (SELECT val FROM ctx WHERE key = 's');
  n int;
BEGIN
  PERFORM pg_temp.as_user(a);
  FOR i IN 1..3 LOOP
    INSERT INTO public.thirty_six_question_answers(round_id, user_id, answer_text)
    VALUES ((SELECT val FROM ctx WHERE key = 'r' || i), a, 'A answer ' || i);
  END LOOP;
  SELECT count(*) INTO n FROM public.scheduled_notifications
   WHERE user_id = b AND status = 'pending'
     AND metadata->>'session_id' = s::text
     AND metadata->>'type' = 'game_turn';
  IF n <> 1 THEN
    RAISE EXCEPTION '[one_push] three answers in a row left % pending pushes for b', n;
  END IF;
END $$;

-- [skip_refused] b cannot skip a question a has already answered.
DO $$
DECLARE
  b uuid := '00000000-0000-0000-0000-00000036b002';
  msg text;
BEGIN
  PERFORM pg_temp.as_user(b);
  msg := pg_temp.refusal(format(
    'SELECT * FROM public.replace_thirty_six_question(%L, %L, %L)',
    (SELECT val FROM ctx WHERE key = 's'),
    (SELECT val FROM ctx WHERE key = 'r2'), 'en'));
  IF msg IS DISTINCT FROM 'partner_answered' THEN
    RAISE EXCEPTION '[skip_refused] skipping a question a answered ahead ended %', msg;
  END IF;
END $$;

-- [not_revealed] a cannot mark round 1 seen before b has answered it.
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000036b001';
  msg text;
BEGIN
  PERFORM pg_temp.as_user(a);
  msg := pg_temp.refusal(format(
    'SELECT public.mark_thirty_six_reveal_seen(%L)',
    (SELECT val FROM ctx WHERE key = 'r1')));
  IF msg IS DISTINCT FROM 'Round is not revealed' THEN
    RAISE EXCEPTION '[not_revealed] got %', msg;
  END IF;
END $$;

-- b catches up on rounds 1 and 2: both reveal.
DO $$
DECLARE
  b uuid := '00000000-0000-0000-0000-00000036b002';
BEGIN
  PERFORM pg_temp.as_user(b);
  FOR i IN 1..2 LOOP
    INSERT INTO public.thirty_six_question_answers(round_id, user_id, answer_text)
    VALUES ((SELECT val FROM ctx WHERE key = 'r' || i), b, 'B answer ' || i);
    PERFORM public.mark_thirty_six_round_complete(
      (SELECT val FROM ctx WHERE key = 'r' || i));
  END LOOP;
END $$;

-- [unseen] a has two revealed rounds unseen; the read is round ids only.
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000036b001';
  st jsonb;
BEGIN
  PERFORM pg_temp.as_user(a);
  st := public.thirty_six_play_state((SELECT val FROM ctx WHERE key = 's'));
  IF (st->>'unseen_reveals')::int IS DISTINCT FROM 2
     OR jsonb_array_length(st->'seen_round_ids') <> 0 THEN
    RAISE EXCEPTION '[unseen] a reads %', st;
  END IF;
  IF st::text ILIKE '%A answer%' OR st::text ILIKE '%B answer%'
     OR st ?| ARRAY['answer_text', 'answers'] THEN
    RAISE EXCEPTION '[unseen] the read carries answers: %', st;
  END IF;
END $$;

-- [first_only] true then false; the session row moves once.
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000036b001';
  s uuid := (SELECT val FROM ctx WHERE key = 's');
  r1 uuid := (SELECT val FROM ctx WHERE key = 'r1');
  v0 bigint;
  v1 bigint;
BEGIN
  SELECT state_version INTO v0 FROM public.game_sessions WHERE id = s;
  PERFORM pg_temp.as_user(a);
  IF public.mark_thirty_six_reveal_seen(r1) IS NOT TRUE THEN
    RAISE EXCEPTION '[first_only] the first mark was not first';
  END IF;
  SELECT state_version INTO v1 FROM public.game_sessions WHERE id = s;
  IF v1 IS NOT DISTINCT FROM v0 THEN
    RAISE EXCEPTION '[first_only] the session row did not move';
  END IF;
  IF public.mark_thirty_six_reveal_seen(r1) IS NOT FALSE THEN
    RAISE EXCEPTION '[first_only] the second mark counted as first';
  END IF;
  IF (SELECT state_version FROM public.game_sessions WHERE id = s) <> v1 THEN
    RAISE EXCEPTION '[first_only] a second mark moved the session row again';
  END IF;
  IF (public.thirty_six_play_state(s)->>'unseen_reveals')::int <> 1
     OR NOT (public.thirty_six_play_state(s)->'seen_round_ids') ? r1::text THEN
    RAISE EXCEPTION '[first_only] a reads %', public.thirty_six_play_state(s);
  END IF;
END $$;

-- [own_only] a's seen is not b's.
DO $$
DECLARE
  b uuid := '00000000-0000-0000-0000-00000036b002';
  st jsonb;
BEGIN
  PERFORM pg_temp.as_user(b);
  st := public.thirty_six_play_state((SELECT val FROM ctx WHERE key = 's'));
  IF (st->>'unseen_reveals')::int IS DISTINCT FROM 2 THEN
    RAISE EXCEPTION '[own_only] b reads %', st;
  END IF;
END $$;

-- [removed_stays_seen] a removes their round 1 answer: still seen.
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000036b001';
  s uuid := (SELECT val FROM ctx WHERE key = 's');
BEGIN
  UPDATE public.thirty_six_question_answers
     SET is_removed = true, removed_at = now()
   WHERE round_id = (SELECT val FROM ctx WHERE key = 'r1') AND user_id = a;
  PERFORM pg_temp.as_user(a);
  IF (public.thirty_six_play_state(s)->>'unseen_reveals')::int <> 1 THEN
    RAISE EXCEPTION '[removed_stays_seen] a reads %', public.thirty_six_play_state(s);
  END IF;
END $$;

-- [outsider] c is refused, and reads nothing.
DO $$
DECLARE
  c uuid := '00000000-0000-0000-0000-00000036b003';
  msg text;
BEGIN
  PERFORM pg_temp.as_user(c);
  msg := pg_temp.refusal(format(
    'SELECT public.mark_thirty_six_reveal_seen(%L)',
    (SELECT val FROM ctx WHERE key = 'r2')));
  IF msg IS DISTINCT FROM 'Round not found' THEN
    RAISE EXCEPTION '[outsider] mark ended %', msg;
  END IF;
  IF public.thirty_six_play_state((SELECT val FROM ctx WHERE key = 's')) IS NOT NULL THEN
    RAISE EXCEPTION '[outsider] c reads a play state';
  END IF;
END $$;

-- [no_client] the table is not the client's.
DO $$
BEGIN
  IF has_table_privilege('authenticated', 'public.thirty_six_reveals_seen', 'SELECT')
     OR has_table_privilege('anon', 'public.thirty_six_reveals_seen', 'SELECT')
     OR has_function_privilege('anon', 'public.thirty_six_play_state(uuid)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.mark_thirty_six_reveal_seen(uuid)', 'EXECUTE') THEN
    RAISE EXCEPTION '[no_client] the table or the calls are open to clients';
  END IF;
END $$;

-- [backfill] the migration's backfill counts rounds revealed before it as
-- seen by both, and is safe to run twice.
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000036b001';
  b uuid := '00000000-0000-0000-0000-00000036b002';
  r2 uuid := (SELECT val FROM ctx WHERE key = 'r2');
BEGIN
  PERFORM set_config('request.jwt.claims', '', true);
  PERFORM public.thirty_six_backfill_reveals_seen();
  PERFORM public.thirty_six_backfill_reveals_seen();
  IF (SELECT count(*) FROM public.thirty_six_reveals_seen
       WHERE round_id = r2 AND user_id IN (a, b)) <> 2 THEN
    RAISE EXCEPTION '[backfill] round 2 is not seen by both after the backfill';
  END IF;
  IF EXISTS (SELECT 1 FROM public.thirty_six_reveals_seen
              WHERE round_id = (SELECT val FROM ctx WHERE key = 'r3')) THEN
    RAISE EXCEPTION '[backfill] an unrevealed round was counted as seen';
  END IF;
END $$;

ROLLBACK;
