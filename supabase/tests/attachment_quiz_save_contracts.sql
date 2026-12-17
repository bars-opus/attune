-- supabase/tests/attachment_quiz_save_contracts.sql
-- Attachment quiz save (owner 2026-12-16): quiz_responses, psych_profiles and
-- psych_profile_history have no client write policy, so the result is saved
-- by save_attachment_quiz_result: checked, as the next version, a retake
-- keeps the earlier result in history, and the profile's attachment_style
-- carries "type".
BEGIN;
INSERT INTO auth.users (id) VALUES ('9f710000-0000-0000-0000-0000000000a1')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name, eula_version, eula_accepted_at) VALUES
  ('9f710000-0000-0000-0000-0000000000a1', '+233599720001', 'Ama', '2', now())
ON CONFLICT (id) DO UPDATE SET eula_version = '2', eula_accepted_at = now();
INSERT INTO public.account_birthdates (user_id, birth_date) VALUES
  ('9f710000-0000-0000-0000-0000000000a1', DATE '1990-01-01')
ON CONFLICT (user_id) DO NOTHING;

CREATE FUNCTION pg_temp.as_user(p uuid) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM set_config('request.jwt.claim.sub', p::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true);
END $$;

DO $$
DECLARE
  v_u uuid := '9f710000-0000-0000-0000-0000000000a1';
  v_answers jsonb := (SELECT jsonb_object_agg('Q' || i, 4) FROM generate_series(1, 25) i);
  v_msg text; v_n int; v_style jsonb;
BEGIN
  IF has_function_privilege('anon', 'public.save_attachment_quiz_result(jsonb,text,text,integer,integer)', 'EXECUTE')
     OR NOT has_function_privilege('authenticated', 'public.save_attachment_quiz_result(jsonb,text,text,integer,integer)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: save_attachment_quiz_result grants';
  END IF;

  PERFORM pg_temp.as_user(v_u);

  -- Bad input is refused.
  BEGIN
    PERFORM public.save_attachment_quiz_result(v_answers, 'made_up', 'Made up', 50, 50);
    RAISE EXCEPTION 'CONTRACT VIOLATED: unknown type saved';
  EXCEPTION WHEN raise_exception THEN
    GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
    IF v_msg <> 'attachment_quiz:invalid' THEN RAISE; END IF;
  END;
  BEGIN
    PERFORM public.save_attachment_quiz_result(v_answers, 'secure', 'Secure', 150, 10);
    RAISE EXCEPTION 'CONTRACT VIOLATED: score out of range saved';
  EXCEPTION WHEN raise_exception THEN
    GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
    IF v_msg <> 'attachment_quiz:invalid' THEN RAISE; END IF;
  END;
  BEGIN
    PERFORM public.save_attachment_quiz_result(jsonb_build_object('Q1', 9), 'secure', 'Secure', 10, 10);
    RAISE EXCEPTION 'CONTRACT VIOLATED: answer out of range saved';
  EXCEPTION WHEN raise_exception THEN
    GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
    IF v_msg <> 'attachment_quiz:invalid' THEN RAISE; END IF;
  END;

  -- First save: version 1, profile carries type, no history.
  PERFORM public.save_attachment_quiz_result(v_answers, 'secure', 'Secure', 20, 30);
  SELECT count(*) INTO v_n FROM public.quiz_responses
   WHERE user_id = v_u AND quiz_type = 'attachment' AND version = 1 AND result_type = 'secure'
     AND anxiety_score = 20 AND avoidance_score = 30;
  IF v_n <> 1 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: first save not version 1'; END IF;
  SELECT attachment_style INTO v_style FROM public.psych_profiles WHERE user_id = v_u;
  IF v_style->>'type' IS DISTINCT FROM 'secure' OR (v_style->>'version')::int <> 1
     OR v_style->>'display_name' IS DISTINCT FROM 'Secure' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: profile attachment_style %', v_style;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.psych_profiles WHERE user_id = v_u AND 'attachment' = ANY (completed_quizzes)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: completed_quizzes';
  END IF;
  IF EXISTS (SELECT 1 FROM public.psych_profile_history WHERE user_id = v_u) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: history on first save';
  END IF;

  -- Retake: version 2, the earlier result moves to history.
  PERFORM public.save_attachment_quiz_result(v_answers, 'anxious', 'Anxious', 70, 20);
  SELECT attachment_style INTO v_style FROM public.psych_profiles WHERE user_id = v_u;
  IF v_style->>'type' IS DISTINCT FROM 'anxious' OR (v_style->>'version')::int <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: retake profile %', v_style;
  END IF;
  SELECT count(*) INTO v_n FROM public.psych_profile_history
   WHERE user_id = v_u AND quiz_type = 'attachment' AND version = 1 AND result_type = 'secure';
  IF v_n <> 1 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: retake history'; END IF;
  SELECT count(*) INTO v_n FROM public.psych_profiles p
   WHERE p.user_id = v_u AND array_length(array_positions(p.completed_quizzes, 'attachment'), 1) = 1;
  IF v_n <> 1 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: completed_quizzes duplicated'; END IF;
END $$;

ROLLBACK;
