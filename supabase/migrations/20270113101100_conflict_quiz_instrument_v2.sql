-- Conflict style quiz: plain wording, instrument version 2 (owner
-- 2026-12-16; docs/superpowers/specs/2026-12-16-quiz-wording-rewrite.md).
-- Same items, same dimensions, same scoring; only the words changed, so
-- results saved from now on are marked instrument_version 2. The function
-- below is the live definition from 20261127100070 with that one number
-- changed. CREATE OR REPLACE keeps its grants.

CREATE OR REPLACE FUNCTION public.save_conflict_quiz_result(p_responses jsonb, p_idempotency_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  v_user_id uuid := auth.uid();
  v_existing_response public.quiz_responses%ROWTYPE;
  v_previous jsonb;
  v_version int;
  v_completed_at timestamptz := now();
  v_collaborating int;
  v_competing int;
  v_avoiding int;
  v_accommodating int;
  v_compromising int;
  v_primary text;
  v_secondary text;
  v_primary_score int;
  v_secondary_score int;
  v_result jsonb;
  v_response_id uuid;
  v_key text;
  v_value text;
BEGIN
  -- Entry gates 2026-11-27 (fix round): only a complete account writes
  -- (private.account_ready: users row, 18+ DOB, EULA >= 2, no open hold).
  -- The service role (no auth.uid()) is never gated.
  IF auth.uid() IS NOT NULL AND NOT private.account_ready(auth.uid()) THEN
    RAISE EXCEPTION 'account_not_ready' USING ERRCODE = '42501';
  END IF;
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'authentication_required' USING ERRCODE = '28000';
  END IF;
  IF p_idempotency_key IS NULL OR length(p_idempotency_key) < 16
     OR length(p_idempotency_key) > 200 THEN
    RAISE EXCEPTION 'invalid_idempotency_key' USING ERRCODE = '22023';
  END IF;
  IF jsonb_typeof(p_responses) <> 'object' THEN
    RAISE EXCEPTION 'invalid_responses' USING ERRCODE = '22023';
  END IF;
  IF (SELECT count(*) FROM jsonb_object_keys(p_responses)) <> 18 THEN
    RAISE EXCEPTION 'invalid_responses' USING ERRCODE = '22023';
  END IF;

  FOR v_key, v_value IN SELECT key, value FROM jsonb_each_text(p_responses)
  LOOP
    IF v_key !~ '^Q([1-9]|1[0-8])$'
       OR v_value !~ '^[1-7]$' THEN
      RAISE EXCEPTION 'invalid_responses' USING ERRCODE = '22023';
    END IF;
  END LOOP;

  PERFORM pg_advisory_xact_lock(hashtextextended(v_user_id::text || ':conflict', 0));

  SELECT qr.* INTO v_existing_response
  FROM public.quiz_submission_keys sk
  JOIN public.quiz_responses qr ON qr.id = sk.quiz_response_id
  WHERE sk.user_id = v_user_id
    AND sk.quiz_type = 'conflict'
    AND sk.idempotency_key = p_idempotency_key;

  IF FOUND THEN
    RETURN jsonb_build_object(
      'success', true,
      'result_data', v_existing_response.result_data
    );
  END IF;

  v_collaborating := round((((
    (p_responses->>'Q1')::numeric + (p_responses->>'Q6')::numeric
    + (p_responses->>'Q11')::numeric + (p_responses->>'Q16')::numeric
  ) / 4 - 1) / 6) * 100);
  v_competing := round((((
    (p_responses->>'Q2')::numeric + (p_responses->>'Q7')::numeric
    + (p_responses->>'Q12')::numeric + (p_responses->>'Q17')::numeric
  ) / 4 - 1) / 6) * 100);
  v_avoiding := round((((
    (p_responses->>'Q3')::numeric + (p_responses->>'Q8')::numeric
    + (p_responses->>'Q13')::numeric + (p_responses->>'Q18')::numeric
  ) / 4 - 1) / 6) * 100);
  v_accommodating := round((((
    (p_responses->>'Q4')::numeric + (p_responses->>'Q9')::numeric
    + (p_responses->>'Q14')::numeric
  ) / 3 - 1) / 6) * 100);
  v_compromising := round((((
    (p_responses->>'Q5')::numeric + (p_responses->>'Q10')::numeric
    + (p_responses->>'Q15')::numeric
  ) / 3 - 1) / 6) * 100);

  SELECT style, score INTO v_primary, v_primary_score
  FROM (VALUES
    ('collaborating', v_collaborating, 1),
    ('competing', v_competing, 2),
    ('avoiding', v_avoiding, 3),
    ('accommodating', v_accommodating, 4),
    ('compromising', v_compromising, 5)
  ) AS scores(style, score, canonical_order)
  ORDER BY score DESC, canonical_order
  LIMIT 1;

  SELECT style, score INTO v_secondary, v_secondary_score
  FROM (VALUES
    ('collaborating', v_collaborating, 1),
    ('competing', v_competing, 2),
    ('avoiding', v_avoiding, 3),
    ('accommodating', v_accommodating, 4),
    ('compromising', v_compromising, 5)
  ) AS scores(style, score, canonical_order)
  ORDER BY score DESC, canonical_order
  OFFSET 1 LIMIT 1;

  SELECT conflict_style INTO v_previous
  FROM public.psych_profiles
  WHERE user_id = v_user_id;

  SELECT COALESCE(max(version), 0) + 1 INTO v_version
  FROM public.quiz_responses
  WHERE user_id = v_user_id AND quiz_type = 'conflict';

  v_result := jsonb_build_object(
    'collaborating', v_collaborating,
    'competing', v_competing,
    'avoiding', v_avoiding,
    'accommodating', v_accommodating,
    'compromising', v_compromising,
    'primary', v_primary,
    'secondary', v_secondary,
    'separation', v_primary_score - v_secondary_score,
    'instrument_version', 2,
    'result_version', v_version,
    'completed_at', to_jsonb(v_completed_at)
  );

  IF v_previous IS NOT NULL AND v_previous <> '{}'::jsonb THEN
    INSERT INTO public.psych_profile_history (
      user_id, quiz_type, result_type, result_data, recorded_at, version
    ) VALUES (
      v_user_id,
      'conflict',
      COALESCE(v_previous->>'primary', 'unknown'),
      v_previous,
      COALESCE((v_previous->>'completed_at')::timestamptz, v_completed_at),
      COALESCE((v_previous->>'result_version')::int, v_version - 1)
    );
  END IF;

  INSERT INTO public.quiz_responses (
    user_id, quiz_type, responses, result_data, result_type, completed_at, version
  ) VALUES (
    v_user_id, 'conflict', '{}'::jsonb, v_result, v_primary,
    v_completed_at, v_version
  ) RETURNING id INTO v_response_id;

  INSERT INTO public.psych_profiles (
    user_id, conflict_style, completed_quizzes, last_updated
  ) VALUES (
    v_user_id, v_result, ARRAY['conflict'], v_completed_at
  )
  ON CONFLICT (user_id) DO UPDATE SET
    conflict_style = EXCLUDED.conflict_style,
    completed_quizzes = CASE
      WHEN 'conflict' = ANY(public.psych_profiles.completed_quizzes)
        THEN public.psych_profiles.completed_quizzes
      ELSE array_append(public.psych_profiles.completed_quizzes, 'conflict')
    END,
    last_updated = EXCLUDED.last_updated;

  INSERT INTO public.quiz_submission_keys (
    user_id, quiz_type, idempotency_key, quiz_response_id
  ) VALUES (v_user_id, 'conflict', p_idempotency_key, v_response_id);

  UPDATE public.quiz_shares
  SET quiz_response_id = v_response_id
  WHERE sharer_user_id = v_user_id AND quiz_type = 'conflict';

  RETURN jsonb_build_object('success', true, 'result_data', v_result);
END;
$function$;
