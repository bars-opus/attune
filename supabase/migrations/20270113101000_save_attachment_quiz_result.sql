-- Attachment quiz save (owner 2026-12-16). quiz_responses, psych_profiles and
-- psych_profile_history have no client write policy, so the app's direct
-- writes were refused and the result was never saved. The result is saved
-- here: checked, as the next version; a retake keeps the earlier result in
-- psych_profile_history; the profile's attachment_style carries "type".
CREATE OR REPLACE FUNCTION public.save_attachment_quiz_result(
  p_answers jsonb, p_type text, p_display_name text,
  p_anxiety integer, p_avoidance integer)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_prev public.quiz_responses%ROWTYPE;
  v_version int;
  v_style jsonb;
BEGIN
  -- Entry gates: only a complete account writes (private.account_ready).
  IF auth.uid() IS NOT NULL AND NOT private.account_ready(auth.uid()) THEN
    RAISE EXCEPTION 'account_not_ready' USING ERRCODE = '42501';
  END IF;
  IF v_uid IS NULL THEN RAISE EXCEPTION 'attachment_quiz:not_signed_in'; END IF;
  IF jsonb_typeof(p_answers) IS DISTINCT FROM 'object'
     OR NOT EXISTS (SELECT 1 FROM jsonb_each(p_answers))
     OR EXISTS (SELECT 1 FROM jsonb_each(p_answers) a
                WHERE a.key !~ '^Q([1-9]|1[0-9]|2[0-5])$'
                   OR (jsonb_typeof(a.value) <> 'null'
                       AND (jsonb_typeof(a.value) <> 'number'
                            OR (a.value #>> '{}')::numeric NOT IN (1, 2, 3, 4, 5, 6, 7))))
     OR p_type IS NULL OR p_type NOT IN ('secure', 'anxious', 'avoidant', 'fearful',
        'anxious_secure', 'secure_avoidant', 'anxious_avoidant', 'avoidant_anxious', 'fearful_secure')
     OR p_display_name IS NULL OR length(btrim(p_display_name)) NOT BETWEEN 1 AND 80
     OR p_anxiety IS NULL OR p_anxiety NOT BETWEEN 0 AND 100
     OR p_avoidance IS NULL OR p_avoidance NOT BETWEEN 0 AND 100 THEN
    RAISE EXCEPTION 'attachment_quiz:invalid';
  END IF;

  PERFORM pg_advisory_xact_lock(hashtext('attachment_quiz:' || v_uid::text));
  SELECT * INTO v_prev FROM public.quiz_responses
   WHERE user_id = v_uid AND quiz_type = 'attachment'
   ORDER BY version DESC LIMIT 1;
  v_version := coalesce(v_prev.version, 0) + 1;

  IF v_prev.id IS NOT NULL AND v_prev.result_type IS NOT NULL THEN
    INSERT INTO public.psych_profile_history
      (user_id, quiz_type, result_type, anxiety_score, avoidance_score, version, recorded_at)
    VALUES (v_uid, 'attachment', v_prev.result_type, v_prev.anxiety_score,
            v_prev.avoidance_score, v_prev.version, v_prev.completed_at);
  END IF;

  INSERT INTO public.quiz_responses
    (user_id, quiz_type, responses, anxiety_score, avoidance_score, result_type, version)
  VALUES (v_uid, 'attachment', p_answers, p_anxiety, p_avoidance, p_type, v_version);

  v_style := jsonb_build_object('type', p_type, 'display_name', btrim(p_display_name),
    'anxiety_score', p_anxiety, 'avoidance_score', p_avoidance,
    'version', v_version, 'completed_at', now());
  INSERT INTO public.psych_profiles (user_id, attachment_style, completed_quizzes, last_updated)
  VALUES (v_uid, v_style, ARRAY['attachment'], now())
  ON CONFLICT (user_id) DO UPDATE SET
    attachment_style = EXCLUDED.attachment_style,
    completed_quizzes = CASE WHEN 'attachment' = ANY (public.psych_profiles.completed_quizzes)
                             THEN public.psych_profiles.completed_quizzes
                             ELSE array_append(public.psych_profiles.completed_quizzes, 'attachment') END,
    last_updated = now();
END;
$$;

REVOKE ALL ON FUNCTION public.save_attachment_quiz_result(jsonb, text, text, integer, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_attachment_quiz_result(jsonb, text, text, integer, integer) TO authenticated;
