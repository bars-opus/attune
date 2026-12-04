-- Grants for 20261201120000_app_feedback.sql: feedback is sent through the
-- RPC only and read by the service role only.
BEGIN;
SET LOCAL lock_timeout = '5s';
REVOKE ALL ON public.app_feedback FROM PUBLIC, anon, authenticated;
GRANT SELECT, DELETE ON public.app_feedback TO service_role;
REVOKE ALL ON FUNCTION private.feedback_choices(jsonb, text[], integer) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.feedback_words(jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.send_app_feedback(text, text, jsonb, text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.send_app_feedback(text, text, jsonb, text, text) TO authenticated;
COMMIT;
