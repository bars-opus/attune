-- Planning to-do reminders and goal nudges, the job
-- (docs/superpowers/plans/2026-12-03-planning-todos-reminders.md, Task 4;
-- rule numbers below are the plan's "selection algorithm").
--
-- planning_enqueue_reminders(p_now), every 15 minutes (pg_cron
-- 'planning_reminders'), queues into scheduled_notifications (the same
-- queue, quiet-hours guard, copy guard and OneSignal worker as every other
-- scheduled push):
--   * To-dos: one push per person per local day (source key
--     planning_todo:<user>:<local day>) for the open checklist items due
--     that day (Home & bills: the day before, Expenses lines with a due
--     date included), in the person's own zone (notification_recipient_tz;
--     no zone, no push), in the window [08:00, 11:00) local. Each item at
--     most once per person, ever (planning_reminder_log). The assignee
--     only; an unassigned item (or a gone assignee) reaches both partners.
--   * Goals: for people who opted in, at most one nudge a day (the goal
--     with the earliest target date), each goal at most once per ISO week,
--     when planning_goal_behind_pace says it is behind.
-- Nobody quiet (quiet_states), on hold (account_holds) or opted out; no
-- inactive couple, dead plan, hidden category, deleted block or ticked
-- item. Copy is the server's, never an item text or a plan title.
-- The push and its ledger rows commit together (one statement each branch,
-- one transaction). An overlapping run returns 0 (advisory lock).
-- Rollback switch: feature_flags 'planning_reminders'.
--
-- planning_reminder_window_ok is the one place the window is named.
-- Grants are in this file (service role only), as journal's are.
-- Key dates are written and read with an explicit YYYY-MM-DD, never the
-- session DateStyle (review M-7).
BEGIN;
SET LOCAL lock_timeout = '5s';

-- Rules 7 and 10: inside the local morning window, not quiet, not on hold.
CREATE OR REPLACE FUNCTION public.planning_reminder_window_ok(p_user uuid, p_tz text, p_now timestamptz)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT (p_now AT TIME ZONE p_tz)::time >= time '08:00'
     AND (p_now AT TIME ZONE p_tz)::time < time '11:00'
     AND NOT EXISTS (SELECT 1 FROM public.quiet_states q
                      WHERE q.user_id = p_user AND q.until > p_now)
     AND NOT EXISTS (SELECT 1 FROM public.account_holds h
                      WHERE h.user_id = p_user AND h.resolved_at IS NULL);
$$;

-- The to-do push body (the plan's copy table). Counts only, never text.
CREATE OR REPLACE FUNCTION public.planning_todo_reminder_body(p_today int, p_tomorrow int)
RETURNS text LANGUAGE sql IMMUTABLE SET search_path = public AS $$
  SELECT CASE
    WHEN coalesce(p_tomorrow, 0) = 0 THEN
      CASE WHEN p_today = 1 THEN '1 thing is due today.'
           ELSE p_today || ' things are due today.' END
    WHEN coalesce(p_today, 0) = 0 THEN
      CASE WHEN p_tomorrow = 1 THEN '1 thing is due tomorrow.'
           ELSE p_tomorrow || ' things are due tomorrow.' END
    ELSE p_today || CASE WHEN p_today = 1 THEN ' thing' ELSE ' things' END
         || ' due today, ' || p_tomorrow || ' tomorrow.'
  END;
$$;

CREATE OR REPLACE FUNCTION public.planning_enqueue_reminders(p_now timestamptz DEFAULT now())
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_todo int := 0;
  v_goal int := 0;
  v_utc_day constant date := (p_now AT TIME ZONE 'UTC')::date;
BEGIN
  IF NOT public.feature_flag_on('planning_reminders') THEN RETURN 0; END IF;
  -- An overlapping run (a slow previous tick) does nothing (I5).
  IF NOT pg_try_advisory_xact_lock(hashtext('planning_enqueue_reminders')) THEN RETURN 0; END IF;

  WITH cand AS (                                         -- rules 1-5
    SELECT i.id AS item_id, i.due_date, i.assigned_to, e.id AS entry_id,
           c.seed_key, r.id AS relationship_id, r.user_a, r.user_b
    FROM public.planning_block_items i
    JOIN public.planning_blocks b ON b.id = i.block_id AND b.deleted_at IS NULL
    JOIN public.planning_entries e ON e.id = b.entry_id AND e.deleted_at IS NULL
         AND NOT e.is_template AND e.status = 'active'
    JOIN public.planning_categories c ON c.id = e.category_id
         AND c.deleted_at IS NULL AND c.hidden_at IS NULL
    JOIN public.relationships r ON r.id = i.relationship_id
         AND r.status = 'active' AND r.chat_archived_at IS NULL
    WHERE i.deleted_at IS NULL AND i.checked_at IS NULL AND i.due_date IS NOT NULL
      -- every zone's local day lies in utc_day ± 1; the day before adds one
      AND i.due_date BETWEEN v_utc_day - 1 AND v_utc_day + 2
      AND (b.block_type = 'checklist'
           OR (b.block_type = 'expenses' AND c.seed_key = 'home_bills'))
  ), rcpt AS (                                           -- rule 6
    SELECT cand.*, u.user_id
    FROM cand CROSS JOIN LATERAL unnest(
      CASE WHEN cand.assigned_to IN (cand.user_a, cand.user_b) THEN ARRAY[cand.assigned_to]
           ELSE ARRAY[cand.user_a, cand.user_b] END) AS u(user_id)
    WHERE u.user_id IS NOT NULL
  ), due AS (                                            -- rules 7-11
    SELECT rcpt.*, (p_now AT TIME ZONE z.tz)::date AS local_day
    FROM rcpt
    CROSS JOIN LATERAL (SELECT public.notification_recipient_tz(rcpt.user_id) AS tz) z
    LEFT JOIN public.notification_settings ns ON ns.user_id = rcpt.user_id
    WHERE z.tz IS NOT NULL                               -- rule 7: no zone, no push
      AND coalesce(ns.planning_todo_reminders, true)     -- rule 9
      AND public.planning_reminder_window_ok(rcpt.user_id, z.tz, p_now)   -- rules 7, 10
      AND CASE WHEN rcpt.seed_key = 'home_bills' THEN rcpt.due_date - 1 ELSE rcpt.due_date END
          = (p_now AT TIME ZONE z.tz)::date               -- rule 8
      AND NOT EXISTS (SELECT 1 FROM public.planning_reminder_log l       -- rule 11
                      WHERE l.kind = 'todo' AND l.subject_id = rcpt.item_id
                        AND l.user_id = rcpt.user_id AND l.period = '')
  ), grp AS (
    SELECT user_id, relationship_id, local_day, count(*) AS n,
           count(*) FILTER (WHERE due_date = local_day) AS n_today,
           count(*) FILTER (WHERE due_date = local_day + 1) AS n_tomorrow,
           (array_agg(entry_id ORDER BY due_date, item_id))[1] AS one_entry,
           (array_agg(item_id ORDER BY due_date, item_id))[1] AS one_item
    FROM due GROUP BY user_id, relationship_id, local_day
  ), queued AS (
    INSERT INTO public.scheduled_notifications
      (user_id, notification_type, scheduled_for, status, metadata, source_key, created_at, updated_at)
    SELECT g.user_id, 'immediate', p_now, 'pending',
      CASE WHEN g.n = 1
           THEN jsonb_build_object('type', 'planning_entry', 'relationship_id', g.relationship_id,
                                   'entry_id', g.one_entry, 'item_id', g.one_item)
           ELSE jsonb_build_object('type', 'planning_todos', 'relationship_id', g.relationship_id) END
      || jsonb_build_object('title', 'To-dos',
           'body', public.planning_todo_reminder_body(g.n_today::int, g.n_tomorrow::int)),
      'planning_todo:' || g.user_id || ':' || to_char(g.local_day, 'YYYY-MM-DD'), p_now, p_now
    FROM grp g
    ON CONFLICT (source_key) WHERE source_key IS NOT NULL DO NOTHING
    RETURNING user_id, to_date(split_part(source_key, ':', 3), 'YYYY-MM-DD') AS local_day
  ), logged AS (
    -- Only the items of a push that was actually queued.
    INSERT INTO public.planning_reminder_log (kind, subject_id, user_id, period, sent_at)
    SELECT 'todo', d.item_id, d.user_id, '', p_now
    FROM due d JOIN queued q ON q.user_id = d.user_id AND q.local_day = d.local_day
    ON CONFLICT DO NOTHING
    RETURNING 1
  )
  SELECT count(*) INTO v_todo FROM queued;

  WITH people AS (                                       -- opted-in only (default off: a small set)
    SELECT ns.user_id, z.tz, (p_now AT TIME ZONE z.tz)::date AS local_day
    FROM public.notification_settings ns
    CROSS JOIN LATERAL (SELECT public.notification_recipient_tz(ns.user_id) AS tz) z
    WHERE ns.planning_goal_nudges AND z.tz IS NOT NULL
      AND public.planning_reminder_window_ok(ns.user_id, z.tz, p_now)
  ), goal AS (                                           -- a goal: rules 3-5, its first progress bar
    SELECT DISTINCT ON (e.id) e.id AS entry_id, e.relationship_id, r.user_a, r.user_b, b.target_minor,
           coalesce(b.payload ->> 'mode', 'numeric') AS mode,
           public.planning_v2_block_computed(b) AS c, public.planning_v2_progress_pace(b) AS p
    FROM people pp
    JOIN public.relationships r ON pp.user_id IN (r.user_a, r.user_b)
         AND r.status = 'active' AND r.chat_archived_at IS NULL
    JOIN public.planning_entries e ON e.relationship_id = r.id AND e.deleted_at IS NULL
         AND NOT e.is_template AND e.status = 'active'
    JOIN public.planning_categories c ON c.id = e.category_id AND c.seed_key = 'goals'
         AND c.deleted_at IS NULL AND c.hidden_at IS NULL
    JOIN public.planning_blocks b ON b.entry_id = e.id AND b.block_type = 'progress' AND b.deleted_at IS NULL
    ORDER BY e.id, b.sort_key, b.id
  ), cand AS (
    SELECT pp.user_id, pp.local_day, g.entry_id, g.relationship_id,
           (g.p ->> 'target_date')::date AS target_date
    FROM goal g
    JOIN people pp ON pp.user_id IN (g.user_a, g.user_b)
    WHERE public.planning_goal_behind_pace(
            CASE WHEN g.mode = 'checklist' THEN (g.c ->> 'done')::bigint ELSE (g.c ->> 'current')::bigint END,
            CASE WHEN g.mode = 'checklist' THEN (g.c ->> 'total')::bigint ELSE coalesce(g.target_minor, 0) END,
            (g.p ->> 'started_on')::date, (g.p ->> 'target_date')::date, pp.local_day)
      AND NOT EXISTS (SELECT 1 FROM public.planning_reminder_log l
                      WHERE l.kind = 'goal' AND l.subject_id = g.entry_id AND l.user_id = pp.user_id
                        AND l.period = to_char(pp.local_day, 'IYYY-IW'))
  ), pick AS (                                           -- one a day: the earliest target date
    SELECT DISTINCT ON (user_id) * FROM cand ORDER BY user_id, target_date, entry_id
  ), queued AS (
    INSERT INTO public.scheduled_notifications
      (user_id, notification_type, scheduled_for, status, metadata, source_key, created_at, updated_at)
    SELECT k.user_id, 'immediate', p_now, 'pending',
      jsonb_build_object('type', 'planning_entry', 'relationship_id', k.relationship_id,
        'entry_id', k.entry_id, 'title', 'Your goal',
        'body', 'A small step this week would get it back on pace.'),
      'planning_goal:' || k.user_id || ':' || to_char(k.local_day, 'YYYY-MM-DD'), p_now, p_now
    FROM pick k
    ON CONFLICT (source_key) WHERE source_key IS NOT NULL DO NOTHING
    RETURNING user_id, (metadata ->> 'entry_id')::uuid AS entry_id,
              to_date(split_part(source_key, ':', 3), 'YYYY-MM-DD') AS local_day
  ), logged AS (
    INSERT INTO public.planning_reminder_log (kind, subject_id, user_id, period, sent_at)
    SELECT 'goal', q.entry_id, q.user_id, to_char(q.local_day, 'IYYY-IW'), p_now FROM queued q
    ON CONFLICT DO NOTHING
    RETURNING 1
  )
  SELECT count(*) INTO v_goal FROM queued;

  RETURN v_todo + v_goal;
END;
$$;

REVOKE ALL ON FUNCTION public.planning_reminder_window_ok(uuid, text, timestamptz) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_todo_reminder_body(int, int) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_enqueue_reminders(timestamptz) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.planning_reminder_window_ok(uuid, text, timestamptz) TO service_role;
GRANT EXECUTE ON FUNCTION public.planning_todo_reminder_body(int, int) TO service_role;
GRANT EXECUTE ON FUNCTION public.planning_enqueue_reminders(timestamptz) TO service_role;

DO $$
BEGIN
  PERFORM cron.unschedule(jobid) FROM cron.job WHERE jobname = 'planning_reminders';
END;
$$;
SELECT cron.schedule(
  'planning_reminders',
  '*/15 * * * *',
  $$ SELECT public.planning_enqueue_reminders(); $$
);

COMMIT;
