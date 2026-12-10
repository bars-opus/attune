-- Grants for 20270110100320_subscription_trial_reminders.sql: all internal
-- (the cron runs them; my_subscription_state reads the copy).
BEGIN;
REVOKE ALL ON FUNCTION public.trial_feature_labels(uuid, uuid, boolean) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.trial_stage(uuid, timestamptz) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.trial_note_body(uuid, uuid, text, boolean) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.enqueue_trial_reminders(timestamptz) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.cancel_trial_reminders(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.trial_reminders_relationship_trg() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.trial_reminders_entitlement_trg() FROM PUBLIC, anon, authenticated;
COMMIT;
