-- Settings -> Send feedback (owner 2026-12-01): app_feedback.
--   * public.app_feedback: a suggestion, a problem or a survey, with the
--     app's version and the kind of phone. Written only by
--     send_app_feedback; read by the team (service role). Deleted with the
--     account.
--   * send_app_feedback(p_kind, p_details, p_answers, p_app_version,
--     p_platform) (authenticated): 10 a person a day (feedback:limit). A
--     suggestion or a problem needs 1-2,000 characters; a survey needs at
--     least one answer, each checked: fixed choices, a 0-10, three short
--     texts, and no other key (feedback:invalid).
-- Grants in 20261201120010_app_feedback_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE TABLE IF NOT EXISTS public.app_feedback (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  kind text NOT NULL
    CONSTRAINT app_feedback_kind_check CHECK (kind IN ('suggestion', 'problem', 'survey')),
  details text
    CONSTRAINT app_feedback_details_check CHECK (char_length(details) BETWEEN 1 AND 2000),
  answers jsonb,
  app_version text
    CONSTRAINT app_feedback_app_version_check CHECK (char_length(app_version) <= 20),
  platform text
    CONSTRAINT app_feedback_platform_check CHECK (platform IN ('ios', 'android', 'other')),
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT app_feedback_has_words_check CHECK (
    CASE WHEN kind = 'survey' THEN answers IS NOT NULL ELSE details IS NOT NULL AND answers IS NULL END)
);
CREATE INDEX IF NOT EXISTS app_feedback_user_idx ON public.app_feedback (user_id, created_at);
CREATE INDEX IF NOT EXISTS app_feedback_created_idx ON public.app_feedback (created_at);
ALTER TABLE public.app_feedback ENABLE ROW LEVEL SECURITY;

-- A list of 1 to [p_max] different choices, each from [p_allowed].
CREATE OR REPLACE FUNCTION private.feedback_choices(p_value jsonb, p_allowed text[], p_max integer)
RETURNS boolean
LANGUAGE plpgsql
IMMUTABLE
SET search_path = ''
AS $$
BEGIN
  IF p_value IS NULL OR jsonb_typeof(p_value) <> 'array'
     OR jsonb_array_length(p_value) NOT BETWEEN 1 AND p_max THEN
    RETURN false;
  END IF;
  RETURN (SELECT count(*) = count(DISTINCT x.v)
             AND coalesce(bool_and(jsonb_typeof(x.v) = 'string' AND x.v #>> '{}' = ANY (p_allowed)), false)
            FROM jsonb_array_elements(p_value) AS x(v));
END;
$$;

-- A survey's own words: 1 to 500 characters, not only blanks.
CREATE OR REPLACE FUNCTION private.feedback_words(p_value jsonb)
RETURNS boolean
LANGUAGE sql
IMMUTABLE
SET search_path = ''
AS $$
  SELECT coalesce(jsonb_typeof(p_value) = 'string'
    AND char_length(p_value #>> '{}') BETWEEN 1 AND 500
    AND p_value #>> '{}' ~ '[^[:space:]]', false);
$$;

CREATE OR REPLACE FUNCTION public.send_app_feedback(
  p_kind text,
  p_details text DEFAULT NULL,
  p_answers jsonb DEFAULT NULL,
  p_app_version text DEFAULT NULL,
  p_platform text DEFAULT NULL)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid constant uuid := auth.uid();
  c_features constant text[] := ARRAY['chat', 'stories', 'plans', 'couples_journal', 'map', 'games', 'pulse',
    'quizzes', 'reflection', 'healing', 'opinions', 'ai_help', 'dating', 'other'];
  v_key text;
  v_value jsonb;
  v_ok boolean;
  v_details constant text := nullif(regexp_replace(coalesce(p_details, ''), '^[[:space:]]+|[[:space:]]+$', '', 'g'), '');
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'feedback:not_signed_in';
  END IF;
  IF p_kind IS NULL OR p_kind NOT IN ('suggestion', 'problem', 'survey')
     OR char_length(coalesce(v_details, '')) > 2000
     OR char_length(coalesce(p_app_version, '')) > 20
     OR (p_platform IS NOT NULL AND p_platform NOT IN ('ios', 'android', 'other')) THEN
    RAISE EXCEPTION 'feedback:invalid';
  END IF;
  IF p_kind = 'survey' THEN
    -- Fixed choices, a number and three short texts, each of them optional:
    -- nothing else can be stored under a survey. coalesce: an answer that
    -- can't be read refuses, it is never unknown.
    IF p_answers IS NULL OR jsonb_typeof(p_answers) <> 'object' OR p_answers = '{}'::jsonb
       OR v_details IS NOT NULL THEN
      RAISE EXCEPTION 'feedback:invalid';
    END IF;
    FOR v_key, v_value IN SELECT e.key, e.value FROM jsonb_each(p_answers) AS e LOOP
      v_ok := CASE v_key
        WHEN 'working' THEN v_value #>> '{}' IN ('very_well', 'well', 'okay', 'not_well', 'badly')
        WHEN 'without_it' THEN v_value #>> '{}' IN ('very', 'somewhat', 'not')
        WHEN 'uses_most' THEN v_value #>> '{}' = ANY (c_features)
        WHEN 'likes_least' THEN v_value #>> '{}' = ANY (c_features || ARRAY['none'])
        WHEN 'least_why' THEN private.feedback_choices(v_value,
          ARRAY['hard_to_find', 'confusing', 'slow_or_broken', 'not_needed', 'uncomfortable', 'missing_something'], 6)
        WHEN 'improve' THEN private.feedback_choices(v_value, c_features, 3)
        WHEN 'improve_how' THEN private.feedback_words(v_value)
        WHEN 'add_feature' THEN private.feedback_words(v_value)
        WHEN 'anything_else' THEN private.feedback_words(v_value)
        WHEN 'recommend' THEN jsonb_typeof(v_value) = 'number' AND v_value #>> '{}' ~ '^([0-9]|10)$'
        ELSE false END;
      IF NOT coalesce(v_ok AND (v_key IN ('least_why', 'improve', 'recommend') OR jsonb_typeof(v_value) = 'string'), false) THEN
        RAISE EXCEPTION 'feedback:invalid';
      END IF;
    END LOOP;
  ELSIF v_details IS NULL OR p_answers IS NOT NULL THEN
    RAISE EXCEPTION 'feedback:invalid';
  END IF;
  -- One count at a time per person, so two quick sends can't both be the 10th.
  PERFORM pg_advisory_xact_lock(hashtextextended('app-feedback:' || v_uid::text, 0));
  IF (SELECT count(*) FROM public.app_feedback AS f
       WHERE f.user_id = v_uid AND f.created_at > now() - interval '1 day') >= 10 THEN
    RAISE EXCEPTION 'feedback:limit';
  END IF;
  INSERT INTO public.app_feedback (user_id, kind, details, answers, app_version, platform)
  VALUES (v_uid, p_kind, v_details, p_answers, nullif(p_app_version, ''), p_platform);
END;
$$;

REVOKE ALL ON public.app_feedback FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.feedback_choices(jsonb, text[], integer) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.feedback_words(jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.send_app_feedback(text, text, jsonb, text, text) FROM PUBLIC, anon;

COMMIT;
