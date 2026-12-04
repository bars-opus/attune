-- The reminder ledger's retention
-- (docs/superpowers/plans/2026-12-03-planning-todos-reminders.md, Task 5).
--
-- planning_reminder_log_prune(), nightly at 03:29 UTC (pg_cron
-- 'planning_reminder_log_prune'):
--   * 'todo' rows go once their item is gone, soft-deleted or ticked: it
--     can never be reminded again, so the row guards nothing. An open item's
--     row stays (its "once, ever" depends on it).
--   * 'goal' rows go after 21 days: they only guard the ISO week they name.
-- Returns the number of rows deleted. Service role only.
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE OR REPLACE FUNCTION public.planning_reminder_log_prune()
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  c_goal_retention constant interval := interval '21 days';
  v_n int;
BEGIN
  DELETE FROM public.planning_reminder_log l
   WHERE (l.kind = 'todo'
          AND NOT EXISTS (SELECT 1 FROM public.planning_block_items i
                           WHERE i.id = l.subject_id
                             AND i.deleted_at IS NULL AND i.checked_at IS NULL))
      OR (l.kind = 'goal' AND l.sent_at < now() - c_goal_retention);
  GET DIAGNOSTICS v_n = ROW_COUNT;
  RETURN v_n;
END;
$$;

REVOKE ALL ON FUNCTION public.planning_reminder_log_prune() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.planning_reminder_log_prune() TO service_role;

DO $$
BEGIN
  PERFORM cron.unschedule(jobid) FROM cron.job WHERE jobname = 'planning_reminder_log_prune';
END;
$$;
SELECT cron.schedule(
  'planning_reminder_log_prune',
  '29 3 * * *',
  $$ SELECT public.planning_reminder_log_prune(); $$
);

COMMIT;
