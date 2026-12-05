-- Grants for 20261209100200_planning_diet_habit.sql.
-- Hosted has no default grants. The move helper is internal.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_move_cook_at_home() FROM PUBLIC, anon, authenticated;
COMMIT;
