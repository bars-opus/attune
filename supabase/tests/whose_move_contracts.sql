-- Whose move, as session_game_round_state says it.
--
-- These contracts pin 20261201100060_whose_move_between_moves.sql, which
-- restates the real body session_game_round_state__ungated so that it names
-- who is waited on between Truth or Dare moves, for a Word Hunt player who
-- has finished, after a This or That pick and after a This or That reveal.
-- The wrapper clients call is not restated, and a closed chapter still
-- answers its former members nothing.
--
-- The blocks for what must NOT change come first: before the migration
-- every one of them passes, and the file stops at the first block for what
-- must change (tod_card_not_turned_first). Each block is named by a
-- "-- BLOCK <id>" line; Task 12's fixture table carries the same ids.
--
-- Every read is made through the PUBLIC name, as the role authenticated with
-- request.jwt.claims set (pg_temp.rs): that is what a client can call. Both
-- partners are read in every block; where one is waited on, the other reads
-- the opposite row. Who is user_a is read from the relationship wherever a
-- rule depends on it, and the two couples have it the other way round:
-- couple P is (user_a 'e5e01', user_b 'e5e02'), couple Q is (user_a 'e5e04',
-- user_b 'e5e03'). A row is written '(t,f)' (viewer_answered,
-- partner_answered); 'none' is no row.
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
  ('00000000-0000-0000-0000-0000000e5e01'),
  ('00000000-0000-0000-0000-0000000e5e02'),
  ('00000000-0000-0000-0000-0000000e5e03'),
  ('00000000-0000-0000-0000-0000000e5e04'),
  ('00000000-0000-0000-0000-0000000e5e05'),
  ('00000000-0000-0000-0000-0000000e5e06') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-0000000e5e01', '+15554650501', 'Wilhelmina'),
  ('00000000-0000-0000-0000-0000000e5e02', '+15554650502', 'Bartholomew'),
  ('00000000-0000-0000-0000-0000000e5e03', '+15554650503', 'Quentin'),
  ('00000000-0000-0000-0000-0000000e5e04', '+15554650504', 'Quilla'),
  ('00000000-0000-0000-0000-0000000e5e05', '+15554650505', 'Outsider'),
  ('00000000-0000-0000-0000-0000000e5e06', '+15554650506', 'Newcomer')
  ON CONFLICT (id) DO NOTHING;

-- P and Q are open couples. R is Q's user_a with a new partner, pending: it
-- is what closes Q's chapter in closed_chapter_silent, as
-- chapter_canary_contracts.sql closes one. e5e05 is in no relationship.
INSERT INTO public.relationships(id, user_a, user_b, status) VALUES
  ('00000000-0000-0000-0000-0000000e5ee1',
   '00000000-0000-0000-0000-0000000e5e01', '00000000-0000-0000-0000-0000000e5e02', 'active'),
  ('00000000-0000-0000-0000-0000000e5ee2',
   '00000000-0000-0000-0000-0000000e5e04', '00000000-0000-0000-0000-0000000e5e03', 'active');
INSERT INTO public.relationships(id, user_a, user_b, status, invite_code, invite_expires_at, created_at)
VALUES ('00000000-0000-0000-0000-0000000e5ee3',
        '00000000-0000-0000-0000-0000000e5e04', '00000000-0000-0000-0000-0000000e5e06',
        'pending', 'WHOSE-MOVE-R', now() + interval '1 day', now());

-- ---- helpers ---------------------------------------------------------
CREATE FUNCTION pg_temp.p() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000e5ee1'::uuid $$;
CREATE FUNCTION pg_temp.q() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000e5ee2'::uuid $$;
CREATE FUNCTION pg_temp.r() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000e5ee3'::uuid $$;
CREATE FUNCTION pg_temp.outsider() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT '00000000-0000-0000-0000-0000000e5e05'::uuid $$;

CREATE FUNCTION pg_temp.ua(p_rel uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT user_a FROM public.relationships WHERE id = p_rel $$;
CREATE FUNCTION pg_temp.ub(p_rel uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT user_b FROM public.relationships WHERE id = p_rel $$;
CREATE FUNCTION pg_temp.other(p_rel uuid, p_user uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT CASE WHEN user_a = p_user THEN user_b ELSE user_a END
    FROM public.relationships WHERE id = p_rel $$;

-- The caller of an RPC (a fixture write), as the table owner.
CREATE FUNCTION pg_temp.act(p_user uuid) RETURNS void
LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims',
    CASE WHEN p_user IS NULL THEN ''
         ELSE json_build_object('sub', p_user, 'role', 'authenticated')::text END,
    true);
$$;

-- What the PUBLIC function answers p_user (NULL: no user at all), read as
-- the role authenticated.
CREATE FUNCTION pg_temp.rs(p_session uuid, p_user uuid) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v text;
BEGIN
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM set_config('request.jwt.claim.sub', coalesce(p_user::text, ''), true);
  PERFORM set_config('request.jwt.claims',
    CASE WHEN p_user IS NULL THEN ''
         ELSE json_build_object('sub', p_user, 'role', 'authenticated')::text END,
    true);
  SELECT string_agg('(' || CASE WHEN s.viewer_answered THEN 't' WHEN NOT s.viewer_answered THEN 'f' ELSE 'n' END
                    || ',' || CASE WHEN s.partner_answered THEN 't' WHEN NOT s.partner_answered THEN 'f' ELSE 'n' END
                    || ')', ';')
    INTO v
    FROM public.session_game_round_state(p_session) s;
  RESET ROLE;
  PERFORM set_config('request.jwt.claim.sub', '', true);
  RETURN coalesce(v, 'none');
END $$;

-- What the REAL body answers p_user, read as the table owner (no client can
-- call it). Used only to show that a closed chapter's silence is the
-- wrapper's.
CREATE FUNCTION pg_temp.rs_ungated(p_session uuid, p_user uuid) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v text;
BEGIN
  PERFORM pg_temp.act(p_user);
  SELECT string_agg('(' || CASE WHEN s.viewer_answered THEN 't' WHEN NOT s.viewer_answered THEN 'f' ELSE 'n' END
                    || ',' || CASE WHEN s.partner_answered THEN 't' WHEN NOT s.partner_answered THEN 'f' ELSE 'n' END
                    || ')', ';')
    INTO v
    FROM public.session_game_round_state__ungated(p_session) s;
  RETURN coalesce(v, 'none');
END $$;

-- p_user's role in the session's couple, for the messages.
CREATE FUNCTION pg_temp.who(p_session uuid, p_user uuid) RETURNS text
LANGUAGE sql AS $$
  SELECT CASE WHEN p_user IS NULL THEN 'no user'
              WHEN r.user_a = p_user THEN 'user_a'
              WHEN r.user_b = p_user THEN 'user_b'
              ELSE 'outsider' END
    FROM public.game_sessions gs JOIN public.relationships r ON r.id = gs.relationship_id
   WHERE gs.id = p_session $$;

CREATE FUNCTION pg_temp.expect(p_block text, p_session uuid, p_user uuid, p_want text)
RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_got text;
BEGIN
  v_got := pg_temp.rs(p_session, p_user);
  RAISE NOTICE 'BLOCK % | % | %', p_block, pg_temp.who(p_session, p_user), v_got;
  IF v_got IS DISTINCT FROM p_want THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [%]: % read %, expected %',
      p_block, pg_temp.who(p_session, p_user), v_got, p_want;
  END IF;
  RETURN v_got;
END $$;

-- Both partners at once. Where one is waited on the two rows must be
-- opposite: the block itself is checked for that before anything is read.
CREATE FUNCTION pg_temp.both(p_block text, p_session uuid,
  p_u1 uuid, p_want1 text, p_u2 uuid, p_want2 text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  IF (p_want1 = '(t,f)' AND p_want2 <> '(f,t)') OR (p_want1 = '(f,t)' AND p_want2 <> '(t,f)') THEN
    RAISE EXCEPTION 'test bug [%]: a waited-on pair must read opposite rows', p_block;
  END IF;
  PERFORM pg_temp.expect(p_block, p_session, p_u1, p_want1);
  PERFORM pg_temp.expect(p_block, p_session, p_u2, p_want2);
END $$;

CREATE TEMP TABLE ctx(key text PRIMARY KEY, val uuid) ON COMMIT DROP;
GRANT SELECT ON ctx TO authenticated;

CREATE FUNCTION pg_temp.unthrottle(p_rel uuid) RETURNS void LANGUAGE sql AS $$
  UPDATE public.game_sessions
     SET created_at = created_at - interval '2 hours'
   WHERE relationship_id = p_rel AND created_at > now() - interval '1 hour';
$$;

-- ---- This or That fixtures (its own RPCs) ----------------------------
-- A game p_initiator made and the other member joined: round 1 of 10.
CREATE FUNCTION pg_temp.tot_new(p_rel uuid, p_initiator uuid, p_key text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v jsonb; sid uuid;
BEGIN
  -- FIXTURE: one This or That game is open per couple (create returns the
  -- open one), so an earlier game of the couple is set aside first.
  PERFORM pg_temp.act(NULL);
  UPDATE public.game_sessions SET status = 'abandoned'
   WHERE relationship_id = p_rel AND game_type = 'this_or_that' AND status IN ('invited', 'active');
  PERFORM pg_temp.unthrottle(p_rel);
  PERFORM pg_temp.act(p_initiator);
  v := public.create_this_or_that_session(p_rel, 'playful', p_key);
  sid := (v->>'id')::uuid;
  IF sid IS NULL THEN
    RAISE EXCEPTION 'fixture: could not create the This or That game (%): %', p_key, v;
  END IF;
  PERFORM pg_temp.act(pg_temp.other(p_rel, p_initiator));
  PERFORM public.accept_this_or_that_session(sid, false, NULL);
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'active'
     OR (SELECT current_round FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 1 THEN
    RAISE EXCEPTION 'fixture: the This or That game (%) is not in play at round 1', p_key;
  END IF;
  RETURN sid;
END $$;

CREATE FUNCTION pg_temp.round_of(p_session uuid, p_round int) RETURNS uuid
LANGUAGE sql AS $$
  SELECT id FROM public.game_session_rounds
   WHERE session_id = p_session AND round_number = p_round;
$$;

CREATE FUNCTION pg_temp.tot_pick(p_session uuid, p_round int, p_user uuid, p_choice text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.act(p_user);
  PERFORM public.submit_this_or_that_answer(pg_temp.round_of(p_session, p_round), p_choice);
  IF NOT EXISTS (SELECT 1 FROM public.this_or_that_round_answers
                  WHERE round_id = pg_temp.round_of(p_session, p_round) AND user_id = p_user) THEN
    RAISE EXCEPTION 'fixture: the pick of round % did not land', p_round;
  END IF;
END $$;

-- Both members pick in round p_round: it is revealed.
CREATE FUNCTION pg_temp.tot_reveal(p_session uuid, p_round int) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE v_rel uuid := (SELECT relationship_id FROM public.game_sessions WHERE id = p_session);
BEGIN
  PERFORM pg_temp.tot_pick(p_session, p_round, pg_temp.ua(v_rel), 'a');
  PERFORM pg_temp.tot_pick(p_session, p_round, pg_temp.ub(v_rel), 'b');
  IF NOT (SELECT both_answered FROM public.game_session_rounds
           WHERE id = pg_temp.round_of(p_session, p_round)) THEN
    RAISE EXCEPTION 'fixture: round % is not revealed', p_round;
  END IF;
END $$;

-- p_user chooses the card of round p_round (the RPC refuses anyone but the
-- round's chooser).
CREATE FUNCTION pg_temp.tot_choose(p_session uuid, p_round int, p_user uuid) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.act(p_user);
  PERFORM public.choose_this_or_that_next_question(p_session, p_round, 'preset', NULL);
  IF (SELECT current_round FROM public.game_sessions WHERE id = p_session) IS DISTINCT FROM p_round THEN
    RAISE EXCEPTION 'fixture: round % was not chosen', p_round;
  END IF;
END $$;

-- The chooser of round p_round as the server decides it (tot:481-486):
-- user_a on even rounds, user_b on odd. Asked of the RPC itself: the other
-- member is refused.
CREATE FUNCTION pg_temp.tot_chooser(p_session uuid, p_round int) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE
  v_rel uuid := (SELECT relationship_id FROM public.game_sessions WHERE id = p_session);
  v_ua uuid := pg_temp.ua(v_rel);
  v_ub uuid := pg_temp.ub(v_rel);
  v_ok_a boolean := false;
  v_ok_b boolean := false;
BEGIN
  BEGIN
    PERFORM pg_temp.act(v_ua);
    PERFORM public.choose_this_or_that_next_question(p_session, p_round, 'preset', NULL);
    v_ok_a := true;
    RAISE EXCEPTION 'probe_rollback';
  EXCEPTION WHEN OTHERS THEN
    IF SQLERRM <> 'probe_rollback' AND SQLERRM <> 'It is not your turn to choose' THEN RAISE; END IF;
  END;
  BEGIN
    PERFORM pg_temp.act(v_ub);
    PERFORM public.choose_this_or_that_next_question(p_session, p_round, 'preset', NULL);
    v_ok_b := true;
    RAISE EXCEPTION 'probe_rollback';
  EXCEPTION WHEN OTHERS THEN
    IF SQLERRM <> 'probe_rollback' AND SQLERRM <> 'It is not your turn to choose' THEN RAISE; END IF;
  END;
  IF v_ok_a = v_ok_b THEN
    RAISE EXCEPTION 'fixture: the server lets % member(s) choose round %',
      CASE WHEN v_ok_a THEN 'both' ELSE 'no' END, p_round;
  END IF;
  RETURN CASE WHEN v_ok_a THEN v_ua ELSE v_ub END;
END $$;

-- ---- Truth or Dare fixtures (the app writes these tables itself) -----
CREATE FUNCTION pg_temp.tod_new(p_rel uuid, p_initiator uuid, p_status text, p_total int) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE sid uuid;
BEGIN
  PERFORM pg_temp.act(NULL);
  PERFORM pg_temp.end_open(p_rel, 'truth_or_dare');
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, tone, status, total_rounds, current_round)
  VALUES (p_rel, p_initiator, 'truth_or_dare', 'playful', p_status, p_total, 1)
  RETURNING id INTO sid;
  RETURN sid;
END $$;

-- p_user turns the card of round p_round.
CREATE FUNCTION pg_temp.tod_draw(p_session uuid, p_round int, p_user uuid) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE rid uuid;
BEGIN
  PERFORM pg_temp.act(NULL);
  INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id, chosen_type)
  VALUES (p_session, p_round, p_user, 'truth') RETURNING id INTO rid;
  RETURN rid;
END $$;

-- p_user answers the card: the round is done.
CREATE FUNCTION pg_temp.tod_answer(p_round_id uuid, p_user uuid) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.act(p_user);
  v := public.submit_truth_or_dare_answer(p_round_id, 'Done.');
  IF NOT coalesce((v->>'both_answered')::boolean, false) THEN
    RAISE EXCEPTION 'fixture: the answer did not complete the card: %', v;
  END IF;
END $$;

-- Next: the session moves to round p_round, as the app's advanceSession.
CREATE FUNCTION pg_temp.tod_next(p_session uuid, p_round int) RETURNS void
LANGUAGE sql AS $$
  UPDATE public.game_sessions SET current_round = p_round WHERE id = p_session;
$$;

-- ---- Word Hunt fixtures (its own RPCs) -------------------------------
-- A hunt p_initiator made and the other member accepted; nobody started.
CREATE FUNCTION pg_temp.wh_new(p_rel uuid, p_initiator uuid, p_key text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v jsonb; sid uuid;
BEGIN
  PERFORM pg_temp.unthrottle(p_rel);
  PERFORM pg_temp.act(p_initiator);
  v := public.word_hunt_create_session(p_rel, p_key);
  sid := (v->>'session_id')::uuid;
  IF sid IS NULL OR coalesce((v->>'existing')::boolean, false) THEN
    RAISE EXCEPTION 'fixture: could not create a fresh hunt (%): %', p_key, v;
  END IF;
  PERFORM pg_temp.act(pg_temp.other(p_rel, p_initiator));
  v := public.word_hunt_accept_session(sid);
  IF v ? 'error' OR (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'fixture: the hunt (%) was not accepted: %', p_key, v;
  END IF;
  RETURN sid;
END $$;

CREATE FUNCTION pg_temp.wh(p_fn text, p_session uuid, p_user uuid) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.act(p_user);
  EXECUTE format('SELECT public.%I($1)', p_fn) INTO v USING p_session;
  IF v ? 'error' THEN
    RAISE EXCEPTION 'fixture: % by % refused: %', p_fn, p_user, v;
  END IF;
END $$;

-- =====================================================================
-- WHAT MUST NOT CHANGE -- each passes before File E and after it
-- =====================================================================

-- BLOCK wrapper_intact
-- The wrapper is the gated function clients call; the real body is callable
-- by no client. Its name, argument, return type and attributes are what
-- the wrapper and the restatement rely on.
DO $$
DECLARE
  v_def text;
  v_p pg_proc%ROWTYPE;
BEGIN
  v_def := pg_get_functiondef('public.session_game_round_state(uuid)'::regprocedure);
  IF position('chapter_rpc_open' IN v_def) = 0
     OR position('session_game_round_state__ungated' IN v_def) = 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [wrapper_intact]: the wrapper no longer gates and forwards: %', v_def;
  END IF;
  IF NOT has_function_privilege('authenticated', 'public.session_game_round_state(uuid)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [wrapper_intact]: authenticated cannot call the wrapper';
  END IF;
  IF has_function_privilege('authenticated', 'public.session_game_round_state__ungated(uuid)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [wrapper_intact]: authenticated can call the real body';
  END IF;
  IF has_function_privilege('anon', 'public.session_game_round_state(uuid)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.session_game_round_state__ungated(uuid)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [wrapper_intact]: anon can call one of the two';
  END IF;
  -- The real body: one overload, the argument the wrapper passes by
  -- position, the same result and attributes.
  IF (SELECT count(*) FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
       WHERE n.nspname = 'public'
         AND p.proname IN ('session_game_round_state', 'session_game_round_state__ungated')) <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [wrapper_intact]: an overload was added to one of the two names';
  END IF;
  SELECT * INTO v_p FROM pg_proc WHERE oid = 'public.session_game_round_state__ungated(uuid)'::regprocedure;
  IF v_p.proargnames IS DISTINCT FROM ARRAY['p_session_id', 'viewer_answered', 'partner_answered']
     OR pg_get_function_result(v_p.oid) <> 'TABLE(viewer_answered boolean, partner_answered boolean)'
     OR v_p.provolatile <> 's' OR NOT v_p.prosecdef
     OR v_p.proconfig IS DISTINCT FROM ARRAY['search_path=public']
     OR (SELECT lanname FROM pg_language WHERE oid = v_p.prolang) <> 'plpgsql' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [wrapper_intact]: the real body''s signature or attributes moved';
  END IF;
END $$;

-- BLOCK thirty_six_nobody
-- BLOCK thirty_six_one_answered
DO $$
DECLARE
  a uuid := pg_temp.ua(pg_temp.p());
  b uuid := pg_temp.ub(pg_temp.p());
  sid uuid;
  rid uuid;
BEGIN
  PERFORM pg_temp.act(NULL);
  PERFORM pg_temp.end_open(pg_temp.p(), '36_questions');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status, total_rounds, current_round)
  VALUES (pg_temp.p(), a, '36_questions', 'active', 12, 1) RETURNING id INTO sid;
  INSERT INTO public.game_session_rounds(session_id, round_number) VALUES (sid, 1) RETURNING id INTO rid;
  INSERT INTO ctx VALUES ('thirty_six', sid);

  PERFORM pg_temp.both('thirty_six_nobody', sid, a, '(f,f)', b, '(f,f)');

  PERFORM pg_temp.act(NULL);
  INSERT INTO public.thirty_six_question_answers(round_id, user_id, answer_text) VALUES (rid, a, 'an answer');
  PERFORM pg_temp.both('thirty_six_one_answered', sid, a, '(t,f)', b, '(f,t)');

  PERFORM pg_temp.act(NULL);
  UPDATE public.thirty_six_question_answers SET is_removed = true WHERE round_id = rid AND user_id = a;
  PERFORM pg_temp.both('thirty_six_one_answered', sid, a, '(f,f)', b, '(f,f)');
END $$;

-- BLOCK mirror_subject
-- The fixture of game_message_contracts.sql ("A Mirror subject's truth
-- counts as having answered").
DO $$
DECLARE
  a uuid := pg_temp.ua(pg_temp.p());
  b uuid := pg_temp.ub(pg_temp.p());
  sid uuid;
  rid uuid;
BEGIN
  PERFORM pg_temp.act(NULL);
  PERFORM pg_temp.end_open(pg_temp.p(), 'mirror');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (pg_temp.p(), a, 'mirror', 'active') RETURNING id INTO sid;
  INSERT INTO public.game_session_rounds(session_id, round_number, active_partner_id)
  VALUES (sid, 1, a) RETURNING id INTO rid;
  INSERT INTO public.mirror_round_truth(round_id, subject_id, truth_text) VALUES (rid, a, 'my truth');
  INSERT INTO ctx VALUES ('mirror', sid);

  PERFORM pg_temp.both('mirror_subject', sid, a, '(t,f)', b, '(f,t)');
END $$;

-- BLOCK slots_one_answered
DO $$
DECLARE
  a uuid := pg_temp.ua(pg_temp.p());
  b uuid := pg_temp.ub(pg_temp.p());
  sid uuid;
BEGIN
  PERFORM pg_temp.act(NULL);
  PERFORM pg_temp.end_open(pg_temp.p(), 'sliding_scale');
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (pg_temp.p(), a, 'sliding_scale', 'active') RETURNING id INTO sid;
  INSERT INTO public.game_session_rounds(session_id, round_number, answer_a, answer_a_submitted_at)
  VALUES (sid, 1, '7', now());
  INSERT INTO ctx VALUES ('slots', sid);

  PERFORM pg_temp.both('slots_one_answered', sid, a, '(t,f)', b, '(f,t)');
END $$;

-- BLOCK tod_open_turn
DO $$
DECLARE
  a uuid := pg_temp.ua(pg_temp.p());
  b uuid := pg_temp.ub(pg_temp.p());
  sid uuid;
BEGIN
  sid := pg_temp.tod_new(pg_temp.p(), a, 'active', 10);
  PERFORM pg_temp.tod_draw(sid, 1, a);
  INSERT INTO ctx VALUES ('tod_open', sid);

  PERFORM pg_temp.both('tod_open_turn', sid, a, '(f,t)', b, '(t,f)');
END $$;

-- BLOCK snakes_as_before
DO $$
DECLARE
  a uuid := pg_temp.ua(pg_temp.p());
  b uuid := pg_temp.ub(pg_temp.p());
  sid uuid;
  v jsonb;
BEGIN
  PERFORM pg_temp.unthrottle(pg_temp.p());
  PERFORM pg_temp.act(a);
  v := public.snakes_create_session(pg_temp.p(), 'whose-move-snakes');
  sid := (v->>'session_id')::uuid;
  IF sid IS NULL THEN RAISE EXCEPTION 'fixture [snakes_as_before]: %', v; END IF;
  PERFORM pg_temp.act(b);
  v := public.snakes_accept_session(sid);
  IF v ? 'error' THEN RAISE EXCEPTION 'fixture [snakes_as_before]: %', v; END IF;
  -- The joiner holds the opening roll.
  v := public.snakes_roll_die(sid, (SELECT current_round FROM public.game_sessions WHERE id = sid));
  IF v ? 'error' OR NOT coalesce((v->>'ok')::boolean, false) THEN
    RAISE EXCEPTION 'fixture [snakes_as_before]: the roll failed: %', v;
  END IF;
  IF (SELECT count(*) FROM public.game_session_rounds WHERE session_id = sid) <> 1 THEN
    RAISE EXCEPTION 'fixture [snakes_as_before]: expected one roll';
  END IF;
  INSERT INTO ctx VALUES ('snakes', sid);

  PERFORM pg_temp.both('snakes_as_before', sid, a, '(f,f)', b, '(f,f)');
END $$;

-- BLOCK not_active_as_before
-- An 'invited' Truth or Dare, Word Hunt and This or That, and a 'completed'
-- one of each, as their own flows leave them.
DO $$
DECLARE
  a uuid := pg_temp.ua(pg_temp.p());
  b uuid := pg_temp.ub(pg_temp.p());
  sid uuid;
  v jsonb;
  n int;
BEGIN
  -- Truth or Dare, invited.
  sid := pg_temp.tod_new(pg_temp.p(), a, 'invited', 10);
  INSERT INTO ctx VALUES ('tod_invited', sid);
  PERFORM pg_temp.both('not_active_as_before', sid, a, 'none', b, 'none');
  -- Truth or Dare, completed: its last round answered, then ended.
  sid := pg_temp.tod_new(pg_temp.p(), a, 'active', 1);
  PERFORM pg_temp.tod_answer(pg_temp.tod_draw(sid, 1, a), a);
  PERFORM pg_temp.act(NULL);
  UPDATE public.game_sessions SET status = 'completed', completed_at = now(), current_round = 2 WHERE id = sid;
  INSERT INTO ctx VALUES ('tod_completed', sid);
  PERFORM pg_temp.both('not_active_as_before', sid, a, 'none', b, 'none');

  -- Word Hunt, invited.
  PERFORM pg_temp.unthrottle(pg_temp.p());
  PERFORM pg_temp.act(a);
  v := public.word_hunt_create_session(pg_temp.p(), 'whose-move-wh-done');
  sid := (v->>'session_id')::uuid;
  IF sid IS NULL THEN RAISE EXCEPTION 'fixture [not_active_as_before]: %', v; END IF;
  INSERT INTO ctx VALUES ('wh_invited', sid);
  PERFORM pg_temp.both('not_active_as_before', sid, a, 'none', b, 'none');
  -- Word Hunt, completed: the same hunt accepted and played out.
  PERFORM pg_temp.wh('word_hunt_accept_session', sid, b);
  PERFORM pg_temp.wh('word_hunt_start', sid, a);
  PERFORM pg_temp.wh('word_hunt_start', sid, b);
  PERFORM pg_temp.wh('word_hunt_give_up', sid, a);
  PERFORM pg_temp.wh('word_hunt_give_up', sid, b);
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'completed' THEN
    RAISE EXCEPTION 'fixture [not_active_as_before]: two give-ups did not complete the hunt';
  END IF;
  INSERT INTO ctx VALUES ('wh_completed', sid);
  PERFORM pg_temp.both('not_active_as_before', sid, a, 'none', b, 'none');

  -- This or That, invited.
  PERFORM pg_temp.unthrottle(pg_temp.p());
  PERFORM pg_temp.act(a);
  v := public.create_this_or_that_session(pg_temp.p(), 'playful', 'whose-move-tot-done');
  sid := (v->>'id')::uuid;
  IF sid IS NULL THEN RAISE EXCEPTION 'fixture [not_active_as_before]: %', v; END IF;
  INSERT INTO ctx VALUES ('tot_invited', sid);
  PERFORM pg_temp.both('not_active_as_before', sid, a, 'none', b, 'none');
  -- This or That, completed: the same game joined, its ten rounds played.
  PERFORM pg_temp.act(b);
  PERFORM public.accept_this_or_that_session(sid, false, NULL);
  SELECT total_rounds INTO n FROM public.game_sessions WHERE id = sid;
  IF n IS DISTINCT FROM 10 THEN RAISE EXCEPTION 'fixture [not_active_as_before]: % rounds, expected 10', n; END IF;
  FOR i IN 1..n LOOP
    IF i > 1 THEN PERFORM pg_temp.tot_choose(sid, i, pg_temp.tot_chooser(sid, i)); END IF;
    PERFORM pg_temp.tot_reveal(sid, i);
  END LOOP;
  PERFORM pg_temp.act(a);
  PERFORM public.complete_this_or_that_session(sid);
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'completed' THEN
    RAISE EXCEPTION 'fixture [not_active_as_before]: the This or That game did not complete';
  END IF;
  INSERT INTO ctx VALUES ('tot_completed', sid);
  PERFORM pg_temp.both('not_active_as_before', sid, a, 'none', b, 'none');
END $$;

-- BLOCK tod_past_last_round
-- A Truth or Dare past its last round (current_round = total_rounds + 1)
-- whose status is still 'active', set by hand as the table owner (nothing
-- writes this state today: the app completes the game in the same update).
-- Every round is answered, so the old body answered no row; it still names
-- nobody. With the inviter as user_a (P) and as user_b (Q).
DO $$
DECLARE
  v_rel uuid;
  v_inviter uuid;
  v_other uuid;
  sid uuid;
BEGIN
  FOREACH v_rel IN ARRAY ARRAY[pg_temp.p(), pg_temp.q()] LOOP
    v_inviter := CASE WHEN v_rel = pg_temp.p() THEN pg_temp.ua(v_rel) ELSE pg_temp.ub(v_rel) END;
    v_other := pg_temp.other(v_rel, v_inviter);
    sid := pg_temp.tod_new(v_rel, v_inviter, 'active', 2);
    PERFORM pg_temp.tod_answer(pg_temp.tod_draw(sid, 1, v_inviter), v_inviter);
    PERFORM pg_temp.tod_next(sid, 2);
    PERFORM pg_temp.tod_answer(pg_temp.tod_draw(sid, 2, v_other), v_other);
    PERFORM pg_temp.act(NULL);
    PERFORM pg_temp.tod_next(sid, 3);
    IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'active' THEN
      RAISE EXCEPTION 'fixture [tod_past_last_round]: the game is not still active';
    END IF;
    INSERT INTO ctx VALUES ('tod_past_' || v_rel::text, sid);
    PERFORM pg_temp.both('tod_past_last_round', sid, v_inviter, 'none', v_other, 'none');
  END LOOP;
END $$;

-- BLOCK tot_not_active_picked
-- A This or That with one pick in an unrevealed round, then no longer in
-- play ('abandoned'; another game 'completed' by hand as the table owner).
-- The old body read the round's empty answer slots: (false, false) to both.
-- The pick is not read for a session that is not in play.
DO $$
DECLARE
  a uuid := pg_temp.ua(pg_temp.p());
  b uuid := pg_temp.ub(pg_temp.p());
  sid uuid;
  v_status text;
BEGIN
  FOREACH v_status IN ARRAY ARRAY['abandoned', 'completed'] LOOP
    sid := pg_temp.tot_new(pg_temp.p(), a, 'whose-move-tot-gone-' || v_status);
    PERFORM pg_temp.tot_pick(sid, 1, a, 'a');
    PERFORM pg_temp.act(NULL);
    UPDATE public.game_sessions SET status = v_status WHERE id = sid;
    INSERT INTO ctx VALUES ('tot_' || v_status || '_picked', sid);
    PERFORM pg_temp.both('tot_not_active_picked', sid, a, '(f,f)', b, '(f,f)');
  END LOOP;
END $$;

-- BLOCK other_games_after_pick
-- Both members of P now hold This or That picks (a game in play, round 1
-- revealed). The 36 Questions, Mirror and Sliding Scale sessions of the
-- blocks above answer exactly what they answered without them: a pick is
-- read only for its own round of a This or That game.
DO $$
DECLARE
  a uuid := pg_temp.ua(pg_temp.p());
  b uuid := pg_temp.ub(pg_temp.p());
  sid uuid;
BEGIN
  sid := pg_temp.tot_new(pg_temp.p(), a, 'whose-move-tot-alongside');
  PERFORM pg_temp.tot_reveal(sid, 1);
  IF (SELECT count(DISTINCT user_id) FROM public.this_or_that_round_answers x
        JOIN public.game_session_rounds r ON r.id = x.round_id
       WHERE r.session_id = sid) <> 2 THEN
    RAISE EXCEPTION 'fixture [other_games_after_pick]: both members should hold a pick';
  END IF;
  -- As thirty_six_one_answered left it (a's answer removed), mirror_subject
  -- and slots_one_answered.
  PERFORM pg_temp.both('other_games_after_pick', (SELECT val FROM ctx WHERE key = 'thirty_six'), a, '(f,f)', b, '(f,f)');
  PERFORM pg_temp.both('other_games_after_pick', (SELECT val FROM ctx WHERE key = 'mirror'), a, '(t,f)', b, '(f,t)');
  PERFORM pg_temp.both('other_games_after_pick', (SELECT val FROM ctx WHERE key = 'slots'), a, '(t,f)', b, '(f,t)');
END $$;

-- BLOCK outsider_no_row
-- The outsider, and no user at all: no row, for a session of every block
-- above.
DO $$
DECLARE v record; n int := 0;
BEGIN
  FOR v IN SELECT * FROM ctx ORDER BY key LOOP
    n := n + 1;
    PERFORM pg_temp.expect('outsider_no_row', v.val, pg_temp.outsider(), 'none');
    PERFORM pg_temp.expect('outsider_no_row', v.val, NULL, 'none');
  END LOOP;
  IF n < 15 THEN
    RAISE EXCEPTION 'fixture [outsider_no_row]: only % sessions to read', n;
  END IF;
END $$;

-- =====================================================================
-- WHAT MUST CHANGE -- each fails before File E
-- =====================================================================

-- BLOCK tod_card_not_turned_first
-- Just joined: no round, current_round 1. The inviter turns the first card;
-- here the inviter is P's user_b.
DO $$
DECLARE
  a uuid := pg_temp.ua(pg_temp.p());
  b uuid := pg_temp.ub(pg_temp.p());
  sid uuid;
BEGIN
  sid := pg_temp.tod_new(pg_temp.p(), b, 'active', 10);
  PERFORM pg_temp.both('tod_card_not_turned_first', sid, b, '(f,t)', a, '(t,f)');
END $$;

-- BLOCK tod_answered
-- Round 1 turned and answered by the inviter (Q's user_b), current_round
-- still 1: the other reads it and taps Next.
DO $$
DECLARE
  qa uuid := pg_temp.ua(pg_temp.q());
  qb uuid := pg_temp.ub(pg_temp.q());
  sid uuid;
BEGIN
  sid := pg_temp.tod_new(pg_temp.q(), qb, 'active', 10);
  PERFORM pg_temp.tod_answer(pg_temp.tod_draw(sid, 1, qb), qb);
  INSERT INTO ctx VALUES ('closed_tod_answered', sid);
  PERFORM pg_temp.both('tod_answered', sid, qa, '(f,t)', qb, '(t,f)');
END $$;

-- BLOCK tod_card_not_turned_next
-- Next tapped: current_round 2, no round 2. The member who is NOT the
-- inviter turns it. Built with the inviter as user_a (couple P) and as
-- user_b (couple Q).
DO $$
DECLARE
  v_rel uuid;
  v_inviter uuid;
  v_other uuid;
  sid uuid;
BEGIN
  FOREACH v_rel IN ARRAY ARRAY[pg_temp.p(), pg_temp.q()] LOOP
    v_inviter := CASE WHEN v_rel = pg_temp.p() THEN pg_temp.ua(v_rel) ELSE pg_temp.ub(v_rel) END;
    v_other := pg_temp.other(v_rel, v_inviter);
    sid := pg_temp.tod_new(v_rel, v_inviter, 'active', 10);
    PERFORM pg_temp.tod_answer(pg_temp.tod_draw(sid, 1, v_inviter), v_inviter);
    PERFORM pg_temp.tod_next(sid, 2);
    PERFORM pg_temp.both('tod_card_not_turned_next', sid, v_other, '(f,t)', v_inviter, '(t,f)');
  END LOOP;
END $$;

-- BLOCK tod_last_answered
-- A game of five played round by round as the app plays it; the last round
-- answered, Next not tapped: the reader is waited on. Every state on the
-- way is read too.
DO $$
DECLARE
  a uuid := pg_temp.ua(pg_temp.p());
  b uuid := pg_temp.ub(pg_temp.p());
  sid uuid;
  v_turn uuid;
  v_other uuid;
BEGIN
  sid := pg_temp.tod_new(pg_temp.p(), a, 'active', 5);
  FOR i IN 1..5 LOOP
    IF i > 1 THEN PERFORM pg_temp.tod_next(sid, i); END IF;
    v_turn := CASE WHEN i % 2 = 1 THEN a ELSE b END;  -- a is the inviter
    v_other := pg_temp.other(pg_temp.p(), v_turn);
    PERFORM pg_temp.both('tod_last_answered', sid, v_turn, '(f,t)', v_other, '(t,f)');
    PERFORM pg_temp.tod_answer(pg_temp.tod_draw(sid, i, v_turn), v_turn);
    PERFORM pg_temp.both('tod_last_answered', sid, v_other, '(f,t)', v_turn, '(t,f)');
  END LOOP;
END $$;

-- BLOCK word_hunt_nobody_finished
-- Accepted; then both started: (false, false) to both, each time, in both
-- couples.
DO $$
DECLARE
  v_rel uuid;
  a uuid;
  b uuid;
  sid uuid;
BEGIN
  FOREACH v_rel IN ARRAY ARRAY[pg_temp.p(), pg_temp.q()] LOOP
    a := pg_temp.ua(v_rel);
    b := pg_temp.ub(v_rel);
    sid := pg_temp.wh_new(v_rel, a, 'whose-move-wh-' || v_rel::text);
    INSERT INTO ctx VALUES ('wh_' || v_rel::text, sid);
    PERFORM pg_temp.both('word_hunt_nobody_finished', sid, a, '(f,f)', b, '(f,f)');
    PERFORM pg_temp.wh('word_hunt_start', sid, a);
    PERFORM pg_temp.wh('word_hunt_start', sid, b);
    PERFORM pg_temp.both('word_hunt_nobody_finished', sid, a, '(f,f)', b, '(f,f)');
  END LOOP;
END $$;

-- BLOCK word_hunt_one_finished
-- One gives up: that one reads (true, false); the other reads THE SAME ROW
-- they read before (nothing tells them the partner has finished). In P
-- user_b finishes; in Q user_a.
DO $$
DECLARE
  v_rel uuid;
  v_done uuid;
  v_still uuid;
  sid uuid;
  v_before text;
BEGIN
  FOREACH v_rel IN ARRAY ARRAY[pg_temp.p(), pg_temp.q()] LOOP
    v_done := CASE WHEN v_rel = pg_temp.p() THEN pg_temp.ub(v_rel) ELSE pg_temp.ua(v_rel) END;
    v_still := pg_temp.other(v_rel, v_done);
    SELECT val INTO sid FROM ctx WHERE key = 'wh_' || v_rel::text;
    v_before := pg_temp.rs(sid, v_still);
    PERFORM pg_temp.wh('word_hunt_give_up', sid, v_done);
    IF (SELECT status FROM public.word_hunt_attempts WHERE session_id = sid AND user_id = v_done) <> 'gave_up'
       OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'active' THEN
      RAISE EXCEPTION 'fixture [word_hunt_one_finished]: expected one gave_up in a hunt still in play';
    END IF;
    -- Not pg_temp.both: the one place a waited-on pair does NOT read
    -- opposite rows, because the partner's side is never said.
    PERFORM pg_temp.expect('word_hunt_one_finished', sid, v_done, '(t,f)');
    PERFORM pg_temp.expect('word_hunt_one_finished', sid, v_still, '(f,f)');
    IF pg_temp.rs(sid, v_still) IS DISTINCT FROM v_before THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED [word_hunt_one_finished]: the partner still hunting read % before and % after',
        v_before, pg_temp.rs(sid, v_still);
    END IF;
  END LOOP;
  INSERT INTO ctx SELECT 'closed_wh', val FROM ctx WHERE key = 'wh_' || pg_temp.q()::text;
END $$;

-- BLOCK this_or_that_one_picked
-- One picked in round 1: the picker (true, false), the other (false, true).
-- Which side was picked is not said: the other's row is the same for
-- either side.
DO $$
DECLARE
  a uuid := pg_temp.ua(pg_temp.p());
  b uuid := pg_temp.ub(pg_temp.p());
  sid uuid;
BEGIN
  sid := pg_temp.tot_new(pg_temp.p(), a, 'whose-move-tot-picked');
  PERFORM pg_temp.both('this_or_that_one_picked', sid, a, '(f,f)', b, '(f,f)');
  PERFORM pg_temp.tot_pick(sid, 1, a, 'a');
  PERFORM pg_temp.both('this_or_that_one_picked', sid, a, '(t,f)', b, '(f,t)');
  PERFORM pg_temp.tot_pick(sid, 1, a, 'b');  -- a changes the pick
  IF (SELECT choice FROM public.this_or_that_round_answers
       WHERE round_id = pg_temp.round_of(sid, 1) AND user_id = a) <> 'b' THEN
    RAISE EXCEPTION 'fixture [this_or_that_one_picked]: the changed pick did not land';
  END IF;
  PERFORM pg_temp.both('this_or_that_one_picked', sid, a, '(t,f)', b, '(f,t)');
END $$;

-- BLOCK this_or_that_revealed
-- Both picked, round 1 of 10 revealed: the chooser of round 2 (user_a: 2 is
-- even) is waited on; round 2 revealed: user_b. In both couples, with the
-- inviter as user_a (P) and as user_b (Q); the server's own chooser rule
-- (the RPC) is asked who may choose, and the read must name that member.
DO $$
DECLARE
  v_rel uuid;
  a uuid;
  b uuid;
  sid uuid;
  v_chooser uuid;
BEGIN
  FOREACH v_rel IN ARRAY ARRAY[pg_temp.p(), pg_temp.q()] LOOP
    a := pg_temp.ua(v_rel);
    b := pg_temp.ub(v_rel);
    sid := pg_temp.tot_new(v_rel, CASE WHEN v_rel = pg_temp.p() THEN a ELSE b END,
                           'whose-move-tot-revealed-' || v_rel::text);
    PERFORM pg_temp.tot_reveal(sid, 1);
    v_chooser := pg_temp.tot_chooser(sid, 2);
    IF v_chooser IS DISTINCT FROM a THEN
      RAISE EXCEPTION 'fixture [this_or_that_revealed]: round 2''s chooser is not user_a';
    END IF;
    PERFORM pg_temp.both('this_or_that_revealed', sid, a, '(f,t)', b, '(t,f)');

    PERFORM pg_temp.tot_choose(sid, 2, v_chooser);
    PERFORM pg_temp.tot_reveal(sid, 2);
    v_chooser := pg_temp.tot_chooser(sid, 3);
    IF v_chooser IS DISTINCT FROM b THEN
      RAISE EXCEPTION 'fixture [this_or_that_revealed]: round 3''s chooser is not user_b';
    END IF;
    PERFORM pg_temp.both('this_or_that_revealed', sid, b, '(f,t)', a, '(t,f)');
    IF v_rel = pg_temp.q() THEN
      INSERT INTO ctx VALUES ('closed_tot_revealed', sid);
    END IF;
  END LOOP;
END $$;

-- BLOCK this_or_that_round_begun
-- The next card chosen, nobody has picked: (false, false) to both.
DO $$
DECLARE
  a uuid := pg_temp.ua(pg_temp.p());
  b uuid := pg_temp.ub(pg_temp.p());
  sid uuid;
BEGIN
  sid := pg_temp.tot_new(pg_temp.p(), b, 'whose-move-tot-begun');
  PERFORM pg_temp.tot_reveal(sid, 1);
  PERFORM pg_temp.tot_choose(sid, 2, pg_temp.tot_chooser(sid, 2));
  PERFORM pg_temp.both('this_or_that_round_begun', sid, a, '(f,f)', b, '(f,f)');
END $$;

-- BLOCK this_or_that_last_revealed
-- The last round revealed (the game not yet completed): no row for either.
DO $$
DECLARE
  a uuid := pg_temp.ua(pg_temp.p());
  b uuid := pg_temp.ub(pg_temp.p());
  sid uuid;
BEGIN
  sid := pg_temp.tot_new(pg_temp.p(), a, 'whose-move-tot-last');
  FOR i IN 1..10 LOOP
    IF i > 1 THEN PERFORM pg_temp.tot_choose(sid, i, pg_temp.tot_chooser(sid, i)); END IF;
    PERFORM pg_temp.tot_reveal(sid, i);
  END LOOP;
  IF (SELECT status FROM public.game_sessions WHERE id = sid) IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'fixture [this_or_that_last_revealed]: the game is no longer in play';
  END IF;
  PERFORM pg_temp.both('this_or_that_last_revealed', sid, a, 'none', b, 'none');
END $$;

-- BLOCK closed_chapter_silent
-- Q's chapter closes as chapter_canary_contracts.sql closes one (Q ends; its
-- user_a starts R with someone new, which archives Q). For the sessions of
-- tod_answered, word_hunt_one_finished and this_or_that_revealed the public
-- function then answers NO row to either former member. Control: before
-- the chapter closed, each answered one, to both.
DO $$
DECLARE
  qa uuid := pg_temp.ua(pg_temp.q());
  qb uuid := pg_temp.ub(pg_temp.q());
  s_tod uuid := (SELECT val FROM ctx WHERE key = 'closed_tod_answered');
  s_wh uuid := (SELECT val FROM ctx WHERE key = 'closed_wh');
  s_tot uuid := (SELECT val FROM ctx WHERE key = 'closed_tot_revealed');
  v_kept jsonb;
BEGIN
  IF s_tod IS NULL OR s_wh IS NULL OR s_tot IS NULL THEN
    RAISE EXCEPTION 'fixture [closed_chapter_silent]: a session of an earlier block is missing';
  END IF;
  -- One open session per couple and game (20261214100200): a later block
  -- started another Truth or Dare in Q, which ended this one. It is put
  -- back in play by hand, as the table owner, after that one is ended.
  PERFORM pg_temp.end_open(pg_temp.q(), 'truth_or_dare');
  PERFORM set_config('request.jwt.claims', '', true);
  UPDATE public.game_sessions SET status = 'active', abandoned_at = NULL WHERE id = s_tod;
  -- Control.
  PERFORM pg_temp.both('closed_chapter_silent', s_tod, qa, '(f,t)', qb, '(t,f)');
  PERFORM pg_temp.expect('closed_chapter_silent', s_wh, qa, '(t,f)');
  PERFORM pg_temp.expect('closed_chapter_silent', s_wh, qb, '(f,f)');
  PERFORM pg_temp.both('closed_chapter_silent', s_tot, qb, '(f,t)', qa, '(t,f)');

  -- The two games as they are, to put back below.
  SELECT jsonb_object_agg(id::text, to_jsonb(s.*)) INTO v_kept
    FROM public.game_sessions s WHERE id IN (s_tod, s_tot);

  -- Q ends; R begins, which archives Q.
  PERFORM set_config('request.jwt.claims', json_build_object('sub', qa, 'role', 'authenticated')::text, true);
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM public.end_relationship(pg_temp.q());
  RESET ROLE;
  UPDATE public.relationships
     SET status = 'active', invite_code = NULL, invite_accepted_at = now(), started_at = CURRENT_DATE
   WHERE id = pg_temp.r();
  IF (SELECT status FROM public.relationships WHERE id = pg_temp.q()) <> 'archived' THEN
    RAISE EXCEPTION 'fixture [closed_chapter_silent]: Q should be archived';
  END IF;
  -- Ending a couple now ends every open game (20261214100300). The Truth or
  -- Dare and This or That sessions are put back in play by hand, as the
  -- table owner, so the wrapper is still asked about games its real body
  -- would answer (the point of this block).
  PERFORM set_config('request.jwt.claims', '', true);
  UPDATE public.game_sessions g
     SET status = v_kept->g.id::text->>'status',
         abandoned_at = NULL, abandon_reason = NULL,
         current_turn_user_id = (v_kept->g.id::text->>'current_turn_user_id')::uuid
   WHERE id IN (s_tod, s_tot);

  PERFORM pg_temp.both('closed_chapter_silent', s_tod, qa, 'none', qb, 'none');
  PERFORM pg_temp.both('closed_chapter_silent', s_wh, qa, 'none', qb, 'none');
  PERFORM pg_temp.both('closed_chapter_silent', s_tot, qa, 'none', qb, 'none');

  -- What the Word Hunt part proves, and what it does not: the PUBLIC name
  -- is silent for the closed hunt. It does NOT show that the silence is the
  -- wrapper's, because ending a relationship abandons its Word Hunt
  -- (abandon_word_hunt_on_relationship_change), so the real body is silent
  -- for it too. That the silence is the wrapper's is shown for the Truth or
  -- Dare and This or That sessions, put back in play above: the real body,
  -- which no client can call, still names who is waited on.
  IF pg_temp.rs_ungated(s_tod, qa) <> '(f,t)' OR pg_temp.rs_ungated(s_tot, qb) <> '(f,t)' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED [closed_chapter_silent]: the real body no longer answers the closed games (tod %, tot %): the block proves nothing about the wrapper',
      pg_temp.rs_ungated(s_tod, qa), pg_temp.rs_ungated(s_tot, qb);
  END IF;
END $$;

DO $$ BEGIN RAISE NOTICE 'whose_move_contracts: all held'; END $$;
ROLLBACK;
