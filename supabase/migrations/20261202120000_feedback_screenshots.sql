-- Write to us -> Something went wrong: one optional screenshot (owner
-- 2026-12-02).
--   * storage bucket feedback-screenshots: private, JPEG only, 5 MB. A
--     signed-in person may upload only into their own folder
--     (<their id>/<uuid>.jpg), 10 a day; nobody but the service role reads.
--   * app_feedback.screenshot_path, on a problem only, the sender's own.
--   * send_app_feedback gains p_screenshot_path (the 5-argument version is
--     dropped; the app always names its arguments).
--   * A screenshot goes 90 days after it was sent, with its feedback row
--     (account deletion), or a day after upload if it was never sent: each
--     queued for process-media-deletion-queue, which already runs.
-- Grants in 20261202120010_feedback_screenshots_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

INSERT INTO storage.buckets (id, name, public)
VALUES ('feedback-screenshots', 'feedback-screenshots', false)
ON CONFLICT (id) DO UPDATE SET public = false;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_schema = 'storage' AND table_name = 'buckets' AND column_name = 'file_size_limit') THEN
    EXECUTE $q$UPDATE storage.buckets
               SET file_size_limit = 5242880,
                   allowed_mime_types = ARRAY['image/jpeg']
               WHERE id = 'feedback-screenshots'$q$;
  END IF;
END $$;

ALTER TABLE public.app_feedback ADD COLUMN IF NOT EXISTS screenshot_path text;
ALTER TABLE public.app_feedback DROP CONSTRAINT IF EXISTS app_feedback_screenshot_check;
ALTER TABLE public.app_feedback ADD CONSTRAINT app_feedback_screenshot_check CHECK (
  screenshot_path IS NULL
  OR (kind = 'problem' AND screenshot_path ~ ('^' || user_id::text || '/[0-9a-f-]{36}\.jpg$')));
CREATE UNIQUE INDEX IF NOT EXISTS app_feedback_screenshot_idx
  ON public.app_feedback (screenshot_path) WHERE screenshot_path IS NOT NULL;

-- Uploads by the caller in the last day (the policy's limit). Definer: the
-- caller can't read storage.objects.
CREATE OR REPLACE FUNCTION public.feedback_screenshots_today()
RETURNS integer
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT count(*)::integer FROM storage.objects AS o
   WHERE o.bucket_id = 'feedback-screenshots'
     AND o.name LIKE auth.uid()::text || '/%'
     AND o.created_at > now() - interval '1 day';
$$;

DROP POLICY IF EXISTS feedback_screenshots_insert_own ON storage.objects;
CREATE POLICY feedback_screenshots_insert_own
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (
  bucket_id = 'feedback-screenshots'
  AND name ~ ('^' || auth.uid()::text || '/[0-9a-f-]{36}\.jpg$')
  AND public.feedback_screenshots_today() < 10
);

DROP FUNCTION IF EXISTS public.send_app_feedback(text, text, jsonb, text, text);
CREATE OR REPLACE FUNCTION public.send_app_feedback(
  p_kind text,
  p_details text DEFAULT NULL,
  p_answers jsonb DEFAULT NULL,
  p_app_version text DEFAULT NULL,
  p_platform text DEFAULT NULL,
  p_screenshot_path text DEFAULT NULL)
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
  -- A screenshot: only on a problem, only the sender's own upload, and
  -- only one already in the bucket (owner 2026-12-02).
  IF p_screenshot_path IS NOT NULL AND (
       p_kind <> 'problem'
       OR p_screenshot_path !~ ('^' || v_uid::text || '/[0-9a-f-]{36}\.jpg$')
       OR NOT EXISTS (SELECT 1 FROM storage.objects AS o
                       WHERE o.bucket_id = 'feedback-screenshots' AND o.name = p_screenshot_path)
       OR EXISTS (SELECT 1 FROM public.app_feedback AS f WHERE f.screenshot_path = p_screenshot_path)) THEN
    RAISE EXCEPTION 'feedback:invalid';
  END IF;
  -- One count at a time per person, so two quick sends can't both be the 10th.
  PERFORM pg_advisory_xact_lock(hashtextextended('app-feedback:' || v_uid::text, 0));
  IF (SELECT count(*) FROM public.app_feedback AS f
       WHERE f.user_id = v_uid AND f.created_at > now() - interval '1 day') >= 10 THEN
    RAISE EXCEPTION 'feedback:limit';
  END IF;
  INSERT INTO public.app_feedback (user_id, kind, details, answers, app_version, platform, screenshot_path)
  VALUES (v_uid, p_kind, v_details, p_answers, nullif(p_app_version, ''), p_platform, p_screenshot_path);
END;
$$;


-- Gone with its feedback (the account deleted, or the team deleting it).
CREATE OR REPLACE FUNCTION private.feedback_screenshot_gone()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  PERFORM public.queue_media_deletion('feedback-screenshots', OLD.screenshot_path);
  RETURN NULL;
END;
$$;
DROP TRIGGER IF EXISTS app_feedback_screenshot_gone ON public.app_feedback;
CREATE TRIGGER app_feedback_screenshot_gone
  AFTER DELETE ON public.app_feedback
  FOR EACH ROW WHEN (OLD.screenshot_path IS NOT NULL)
  EXECUTE FUNCTION private.feedback_screenshot_gone();

-- Daily: screenshots 90 days after sending, and uploads never sent after a
-- day, queued for deletion.
CREATE OR REPLACE FUNCTION private.expire_feedback_screenshots()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  r record;
BEGIN
  FOR r IN SELECT f.id, f.screenshot_path FROM public.app_feedback AS f
            WHERE f.screenshot_path IS NOT NULL AND f.created_at < now() - interval '90 days' LOOP
    PERFORM public.queue_media_deletion('feedback-screenshots', r.screenshot_path);
    UPDATE public.app_feedback SET screenshot_path = NULL WHERE id = r.id;
  END LOOP;
  FOR r IN SELECT o.name FROM storage.objects AS o
            WHERE o.bucket_id = 'feedback-screenshots' AND o.created_at < now() - interval '1 day'
              AND NOT EXISTS (SELECT 1 FROM public.app_feedback AS f WHERE f.screenshot_path = o.name) LOOP
    PERFORM public.queue_media_deletion('feedback-screenshots', r.name);
  END LOOP;
END;
$$;

DO $$
BEGIN
  PERFORM cron.unschedule(jobid) FROM cron.job WHERE jobname = 'expire-feedback-screenshots';
END;
$$;
SELECT cron.schedule('expire-feedback-screenshots', '41 4 * * *',
                     $cron$SELECT private.expire_feedback_screenshots()$cron$);

REVOKE ALL ON FUNCTION public.feedback_screenshots_today() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.send_app_feedback(text, text, jsonb, text, text, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION private.feedback_screenshot_gone() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.expire_feedback_screenshots() FROM PUBLIC, anon, authenticated;

COMMIT;
