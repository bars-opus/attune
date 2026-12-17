-- Communication quiz save (owner 2026-12-17: "Could not save your result").
-- quiz_responses, psych_profiles and psych_profile_history have no client
-- write policy, so the app's direct writes were refused and the result was
-- never saved (the attachment quiz had the same fault, fixed in
-- 20270113101000). The result is saved here: checked, as the next version;
-- a retake keeps the earlier result in psych_profile_history; the profile's
-- communication_style carries the result. Returns the saved result, with
-- its completed_at.
CREATE OR REPLACE FUNCTION public.save_communication_quiz_result(
  p_answers jsonb, p_result jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_prev public.quiz_responses%ROWTYPE;
  v_version int;
  v_result jsonb;
  v_styles text[] := ARRAY['assertive', 'passive', 'aggressive', 'passive_aggressive'];
BEGIN
  -- Entry gates: only a complete account writes (private.account_ready).
  IF auth.uid() IS NOT NULL AND NOT private.account_ready(auth.uid()) THEN
    RAISE EXCEPTION 'account_not_ready' USING ERRCODE = '42501';
  END IF;
  IF v_uid IS NULL THEN RAISE EXCEPTION 'communication_quiz:not_signed_in'; END IF;

  -- 20 answers, Q1..Q20, each 1..7; four scores 0..100; known styles.
  IF jsonb_typeof(p_answers) IS DISTINCT FROM 'object'
     OR (SELECT count(*) FROM jsonb_each(p_answers)) <> 20
     OR EXISTS (SELECT 1 FROM jsonb_each(p_answers) a
                WHERE a.key !~ '^Q([1-9]|1[0-9]|20)$'
                   OR jsonb_typeof(a.value) <> 'number'
                   OR (a.value #>> '{}')::numeric NOT IN (1, 2, 3, 4, 5, 6, 7))
     OR jsonb_typeof(p_result) IS DISTINCT FROM 'object'
     OR EXISTS (SELECT 1 FROM unnest(v_styles) s
                WHERE jsonb_typeof(p_result -> s) IS DISTINCT FROM 'number'
                   OR (p_result ->> s)::numeric NOT BETWEEN 0 AND 100)
     OR NOT (p_result ->> 'primary') = ANY (v_styles)
     OR NOT (p_result ->> 'secondary') = ANY (v_styles)
     OR jsonb_typeof(p_result -> 'separation') IS DISTINCT FROM 'number'
     OR (p_result ->> 'separation')::numeric NOT BETWEEN 0 AND 100 THEN
    RAISE EXCEPTION 'communication_quiz:invalid';
  END IF;

  PERFORM pg_advisory_xact_lock(hashtext('communication_quiz:' || v_uid::text));
  SELECT * INTO v_prev FROM public.quiz_responses
   WHERE user_id = v_uid AND quiz_type = 'communication'
   ORDER BY version DESC LIMIT 1;
  v_version := coalesce(v_prev.version, 0) + 1;

  IF v_prev.id IS NOT NULL AND v_prev.result_type IS NOT NULL THEN
    INSERT INTO public.psych_profile_history
      (user_id, quiz_type, result_type, result_data, version, recorded_at)
    VALUES (v_uid, 'communication', v_prev.result_type, v_prev.result_data,
            v_prev.version, v_prev.completed_at);
  END IF;

  -- Only the known fields, with the server's time.
  v_result := jsonb_build_object(
    'assertive', (p_result ->> 'assertive')::int,
    'passive', (p_result ->> 'passive')::int,
    'aggressive', (p_result ->> 'aggressive')::int,
    'passive_aggressive', (p_result ->> 'passive_aggressive')::int,
    'primary', p_result ->> 'primary',
    'secondary', p_result ->> 'secondary',
    'separation', (p_result ->> 'separation')::int,
    'instrument_version', coalesce((p_result ->> 'instrument_version')::int, 1),
    'result_version', coalesce((p_result ->> 'result_version')::int, 1),
    'completed_at', to_jsonb(now()));

  INSERT INTO public.quiz_responses
    (user_id, quiz_type, responses, result_type, result_data, version)
  VALUES (v_uid, 'communication', p_answers, p_result ->> 'primary', v_result, v_version);

  INSERT INTO public.psych_profiles (user_id, communication_style, completed_quizzes, last_updated)
  VALUES (v_uid, v_result, ARRAY['communication'], now())
  ON CONFLICT (user_id) DO UPDATE SET
    communication_style = EXCLUDED.communication_style,
    completed_quizzes = CASE WHEN 'communication' = ANY (public.psych_profiles.completed_quizzes)
                             THEN public.psych_profiles.completed_quizzes
                             ELSE array_append(public.psych_profiles.completed_quizzes, 'communication') END,
    last_updated = now();

  RETURN v_result;
END;
$$;

REVOKE ALL ON FUNCTION public.save_communication_quiz_result(jsonb, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_communication_quiz_result(jsonb, jsonb) TO authenticated;
