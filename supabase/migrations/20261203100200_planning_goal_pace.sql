-- The goal pace rule in SQL
-- (docs/superpowers/plans/2026-12-03-planning-todos-reminders.md, Task 3).
--
-- planning_goal_behind_pace(done, total, started_on, target_date, today):
-- true exactly when the app's planningGoalPace(...) is PaceBehind
-- (lib/features/planning/domain/goal_pace.dart lines 52-82), so the weekly
-- goal nudge (planning_enqueue_reminders) says "behind" only when the
-- plan's own pace line does. Whole calendar days (date subtraction); the
-- Dart side counts UTC calendar dates for the same answer across DST.
-- Parity is pinned by a seeded 1500-row grid
-- (supabase/tests/planning_goal_pace_contracts.sql).
--
--   total <= 0            -> false  (no pace)
--   done >= total         -> false  (PaceReached)
--   no target date        -> false  (no pace)
--   days_left < 0         -> false  (PaceOverdue)
--   days_left = 0         -> false  (PaceDueToday)
--   done <= 0             -> false  (PaceNotStarted)
--   elapsed := greatest(1, today - coalesce(started_on, today))
--                                    ("a goal made today has had one day")
--   needed  := ceil((total - done) * elapsed / done)
--   behind  := needed > days_left    (PaceBehind iff not needed <= days_left)
--
-- Server-internal: no client may call it.
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE OR REPLACE FUNCTION public.planning_goal_behind_pace(
  p_done bigint, p_total bigint, p_started_on date, p_target_date date, p_today date
) RETURNS boolean LANGUAGE sql IMMUTABLE SET search_path = public AS $$
  SELECT coalesce(CASE
    WHEN p_total <= 0 THEN false
    WHEN p_done >= p_total THEN false
    WHEN p_target_date IS NULL THEN false
    WHEN p_target_date - p_today < 0 THEN false
    WHEN p_target_date - p_today = 0 THEN false
    WHEN p_done <= 0 THEN false
    ELSE ceil((p_total - p_done)::numeric
              * greatest(1, p_today - coalesce(p_started_on, p_today)) / p_done)
         > (p_target_date - p_today)
  END, false);
$$;

REVOKE ALL ON FUNCTION public.planning_goal_behind_pace(bigint, bigint, date, date, date)
  FROM PUBLIC, anon, authenticated;

COMMIT;
