-- Grants for 20261202140000_journal_reminder_days.sql: the reminder is set
-- through the RPC only (its new signature); the enqueue stays the cron's
-- and the service role's.
BEGIN;
REVOKE ALL ON FUNCTION public.set_my_journal_reminder(boolean, smallint, time, smallint[]) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_my_journal_reminder(boolean, smallint, time, smallint[]) TO authenticated;
REVOKE ALL ON FUNCTION public.get_my_journal_reminder() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_my_journal_reminder() TO authenticated;
REVOKE ALL ON FUNCTION public.enqueue_journal_reminders(timestamptz) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.enqueue_journal_reminders(timestamptz) TO service_role;
COMMIT;
