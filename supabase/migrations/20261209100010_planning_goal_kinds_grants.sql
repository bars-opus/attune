-- Grants for 20261209100000_planning_goal_kinds.sql.
-- Hosted has no default grants. Replaced functions keep their grants;
-- restated here for hosted. Every function in this migration is internal.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_validate_block(text, jsonb, date, date) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_block_computed(public.planning_blocks) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_week_start(date) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_habit_day(public.planning_block_items) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_habit_week(public.planning_blocks, date) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_progress_guard() FROM PUBLIC, anon, authenticated;
COMMIT;
