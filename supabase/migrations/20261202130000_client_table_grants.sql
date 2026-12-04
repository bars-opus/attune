-- Table grants the app's direct reads and writes rely on, for a project
-- that does not grant new tables to `authenticated` by itself (owner
-- 2026-12-02: the hosted project refused Settings -> Notifications with
-- 42501 "permission denied for table notification_settings").
--
-- These ten tables were created relying on Supabase's old automatic grant;
-- every other table the app reads directly already has its own GRANT
-- migration. Each has row-level security on with owner (or couple) policies
-- (listed below), so a grant only lets those policies decide: a command
-- with no permissive policy is still refused, and nobody reads another
-- person's rows. Nothing to `anon`.
--
--   notification_settings   users_own_settings (ALL, own rows)
--   in_app_notifications    users_own_notifications (ALL, own rows)
--   personal_insights       personal_insights_self_only (SELECT, own rows)
--   psych_profiles          owner read / write policies
--   psych_profile_history   owner read / insert policies
--   quiz_responses          owner read, shared aggregate read, owner insert
--   quiz_shares             members read, owner write (account_ready gated)
--   translator_logs         translator_logs_private (ALL, own rows)
--   verdicts                relationship members read
--   verdict_evidence        relationship members read
BEGIN;
SET LOCAL lock_timeout = '5s';

GRANT SELECT, INSERT, UPDATE ON public.notification_settings TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.in_app_notifications TO authenticated;
GRANT SELECT ON public.personal_insights TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.psych_profiles TO authenticated;
GRANT SELECT, INSERT ON public.psych_profile_history TO authenticated;
GRANT SELECT, INSERT ON public.quiz_responses TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.quiz_shares TO authenticated;
GRANT SELECT, INSERT ON public.translator_logs TO authenticated;
GRANT SELECT ON public.verdicts TO authenticated;
GRANT SELECT ON public.verdict_evidence TO authenticated;

REVOKE ALL ON public.notification_settings, public.in_app_notifications,
  public.personal_insights, public.psych_profiles, public.psych_profile_history,
  public.quiz_responses, public.quiz_shares, public.translator_logs,
  public.verdicts, public.verdict_evidence FROM anon;

COMMIT;
