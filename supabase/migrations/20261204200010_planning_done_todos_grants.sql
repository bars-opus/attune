-- Grants for 20261204200000_planning_done_todos.sql
-- (docs/superpowers/plans/2026-12-04-todos-done-tab-tick-sequence.md, Phase 1).
-- Hosted has no default grants. The read is for signed-in members (it
-- refuses non-members via planning_v2_actor).
BEGIN;
REVOKE ALL ON FUNCTION public.list_planning_done_todos(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_planning_done_todos(uuid) TO authenticated;
COMMIT;
