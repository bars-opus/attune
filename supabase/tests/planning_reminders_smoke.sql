-- Owner step after deploy; never run by an agent.
--
-- supabase/tests/planning_reminders_smoke.sql
-- Planning to-do reminders and goal nudges, post-deploy smoke (plan
-- 2026-12-03, Task 5; checklist 8.2). Read-only: the one call that would
-- write runs inside BEGIN ... ROLLBACK. Run against hosted after pushing
-- 20261203100000 .. 20261203100400:
--   psql "$HOSTED_DB_URL" -X -v ON_ERROR_STOP=1 -f supabase/tests/planning_reminders_smoke.sql
-- Every check raises 'SMOKE FAILED: ...' on failure; the last line prints
-- PASS.
BEGIN;

DO $$
DECLARE
  v_n int;
  v_failed int;
BEGIN
  -- Both cron jobs are scheduled, once each.
  SELECT count(*) INTO v_n FROM cron.job WHERE jobname = 'planning_reminders' AND schedule = '*/15 * * * *';
  IF v_n <> 1 THEN RAISE EXCEPTION 'SMOKE FAILED: % planning_reminders cron jobs', v_n; END IF;
  SELECT count(*) INTO v_n FROM cron.job WHERE jobname = 'planning_reminder_log_prune' AND schedule = '29 3 * * *';
  IF v_n <> 1 THEN RAISE EXCEPTION 'SMOKE FAILED: % planning_reminder_log_prune cron jobs', v_n; END IF;

  -- The rollback switch is on (turn it off to stop every reminder push).
  IF NOT public.feature_flag_on('planning_reminders') THEN
    RAISE EXCEPTION 'SMOKE FAILED: feature flag planning_reminders is off';
  END IF;

  -- The job runs without error (its writes roll back below).
  PERFORM public.planning_enqueue_reminders(now());

  -- The last 24 h of runs succeeded (none yet right after the deploy is fine).
  SELECT count(*) FILTER (WHERE d.status <> 'succeeded') INTO v_failed
    FROM cron.job_run_details d JOIN cron.job j ON j.jobid = d.jobid
   WHERE j.jobname = 'planning_reminders' AND d.start_time > now() - interval '24 hours';
  IF v_failed > 0 THEN
    RAISE EXCEPTION 'SMOKE FAILED: % planning_reminders runs did not succeed in the last 24 h', v_failed;
  END IF;

  -- Clients can't reach the job or the ledger.
  IF has_function_privilege('authenticated', 'public.planning_enqueue_reminders(timestamptz)', 'EXECUTE')
     OR has_table_privilege('authenticated', 'public.planning_reminder_log', 'SELECT') THEN
    RAISE EXCEPTION 'SMOKE FAILED: the job or the ledger is open to clients';
  END IF;
END $$;

ROLLBACK;
\echo 'planning reminders smoke: PASS'
