-- Grants for 20261203100100_planning_todos_read.sql
-- (docs/superpowers/plans/2026-12-03-planning-todos-reminders.md, Task 2).
-- Signed-in members only; the function itself refuses non-members.
BEGIN;
REVOKE ALL ON FUNCTION public.list_planning_todos(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_planning_todos(uuid) TO authenticated;
COMMIT;
