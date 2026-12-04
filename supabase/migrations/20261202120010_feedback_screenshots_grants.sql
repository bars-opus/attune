-- Grants for 20261202120000_feedback_screenshots.sql: feedback (and its
-- screenshot) is sent through the RPC only; the upload limit is asked by
-- the storage policy as the person; the clean-up runs as the cron owner.
BEGIN;
SET LOCAL lock_timeout = '5s';
REVOKE ALL ON FUNCTION public.feedback_screenshots_today() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.feedback_screenshots_today() TO authenticated;
REVOKE ALL ON FUNCTION public.send_app_feedback(text, text, jsonb, text, text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.send_app_feedback(text, text, jsonb, text, text, text) TO authenticated;
REVOKE ALL ON FUNCTION private.feedback_screenshot_gone() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.expire_feedback_screenshots() FROM PUBLIC, anon, authenticated;
COMMIT;
