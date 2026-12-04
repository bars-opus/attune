-- Grants for 20261203100000_planning_todos_reminders_schema.sql
-- (docs/superpowers/plans/2026-12-03-planning-todos-reminders.md, Task 1).
-- The reminder ledger is the job's alone: no client may read or write it.
-- notification_settings' table-level grant is restated: the two new
-- opt-in columns rely on it (RLS users_own_settings keeps it to the owner).
BEGIN;
REVOKE ALL ON public.planning_reminder_log FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT, DELETE ON public.planning_reminder_log TO service_role;

GRANT SELECT, INSERT, UPDATE ON public.notification_settings TO authenticated;
COMMIT;
