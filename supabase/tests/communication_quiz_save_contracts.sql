-- supabase/tests/communication_quiz_save_contracts.sql
-- Communication quiz save (owner 2026-12-17: "Could not save your result").
-- quiz_responses, psych_profiles and psych_profile_history have no client
-- write policy, so the app's direct writes were refused. The result is saved
-- by save_communication_quiz_result: checked, as the next version, a retake
-- keeps the earlier result in history, the profile carries the result, and
-- the saved result comes back with its completed_at.
BEGIN;
INSERT INTO auth.users (id) VALUES ('9f710000-0000-0000-0000-0000000000c1')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name, eula_version, eula_accepted_at) VALUES
  ('9f710000-0000-0000-0000-0000000000c1', '+233599720011', 'Kofi', '2', now())
ON CONFLICT (id) DO UPDATE SET eula_version = '2', eula_accepted_at = now();
INSERT INTO public.account_birthdates (user_id, birth_date) VALUES
  ('9f710000-0000-0000-0000-0000000000c1', DATE '1990-01-01')
ON CONFLICT (user_id) DO NOTHING;

CREATE FUNCTION pg_temp.as_user(p uuid) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM set_config('request.jwt.claim.sub', p::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true);
END $$;

DO $$
DECLARE
  v_u uuid := '9f710000-0000-0000-0000-0000000000c1';
  v_answers jsonb := (SELECT jsonb_object_agg('Q' || i, 5) FROM generate_series(1, 20) i);
  v_result jsonb := jsonb_build_object(
    'assertive', 80, 'passive', 40, 'aggressive', 10, 'passive_aggressive', 20,
    'primary', 'assertive', 'secondary', 'passive', 'separation', 40,
    'instrument_version', 2, 'result_version', 1);
  v_msg text; v_n int; v_style jsonb; v_back jsonb;
BEGIN
  IF has_function_privilege('anon', 'public.save_communication_quiz_result(jsonb,jsonb)', 'EXECUTE')
     OR NOT has_function_privilege('authenticated', 'public.save_communication_quiz_result(jsonb,jsonb)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: save_communication_quiz_result grants';
  END IF;

  PERFORM pg_temp.as_user(v_u);

  -- Bad input is refused.
  BEGIN
    PERFORM public.save_communication_quiz_result(v_answers, v_result || '{"primary": "shouty"}');
    RAISE EXCEPTION 'CONTRACT VIOLATED: unknown style saved';
  EXCEPTION WHEN raise_exception THEN
    GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
    IF v_msg <> 'communication_quiz:invalid' THEN RAISE; END IF;
  END;
  BEGIN
    PERFORM public.save_communication_quiz_result(v_answers, v_result || '{"assertive": 150}');
    RAISE EXCEPTION 'CONTRACT VIOLATED: score out of range saved';
  EXCEPTION WHEN raise_exception THEN
    GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
    IF v_msg <> 'communication_quiz:invalid' THEN RAISE; END IF;
  END;
  BEGIN
    PERFORM public.save_communication_quiz_result(jsonb_build_object('Q1', 9), v_result);
    RAISE EXCEPTION 'CONTRACT VIOLATED: answer out of range saved';
  EXCEPTION WHEN raise_exception THEN
    GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
    IF v_msg <> 'communication_quiz:invalid' THEN RAISE; END IF;
  END;
  BEGIN
    PERFORM public.save_communication_quiz_result(v_answers - 'Q20', v_result);
    RAISE EXCEPTION 'CONTRACT VIOLATED: missing answer saved';
  EXCEPTION WHEN raise_exception THEN
    GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
    IF v_msg <> 'communication_quiz:invalid' THEN RAISE; END IF;
  END;

  -- First save: version 1, the profile carries the result, no history.
  v_back := public.save_communication_quiz_result(v_answers, v_result);
  IF v_back->>'primary' IS DISTINCT FROM 'assertive' OR v_back->>'completed_at' IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: returned result %', v_back;
  END IF;
  SELECT count(*) INTO v_n FROM public.quiz_responses
   WHERE user_id = v_u AND quiz_type = 'communication' AND version = 1
     AND result_type = 'assertive' AND result_data->>'primary' = 'assertive';
  IF v_n <> 1 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: first save not version 1'; END IF;
  SELECT communication_style INTO v_style FROM public.psych_profiles WHERE user_id = v_u;
  IF (v_style->>'assertive')::int <> 80 OR v_style->>'completed_at' IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: profile communication_style %', v_style;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.psych_profiles WHERE user_id = v_u AND 'communication' = ANY (completed_quizzes)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: completed_quizzes';
  END IF;
  IF EXISTS (SELECT 1 FROM public.psych_profile_history WHERE user_id = v_u) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: history on first save';
  END IF;

  -- Retake: version 2, the earlier result moves to history.
  PERFORM public.save_communication_quiz_result(v_answers,
    v_result || '{"primary": "passive", "secondary": "assertive"}');
  SELECT communication_style INTO v_style FROM public.psych_profiles WHERE user_id = v_u;
  IF v_style->>'primary' IS DISTINCT FROM 'passive' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: retake profile %', v_style;
  END IF;
  SELECT count(*) INTO v_n FROM public.psych_profile_history
   WHERE user_id = v_u AND quiz_type = 'communication' AND version = 1 AND result_type = 'assertive';
  IF v_n <> 1 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: retake history'; END IF;
  SELECT count(*) INTO v_n FROM public.psych_profiles p
   WHERE p.user_id = v_u AND array_length(array_positions(p.completed_quizzes, 'communication'), 1) = 1;
  IF v_n <> 1 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: completed_quizzes duplicated'; END IF;
END $$;

ROLLBACK;
