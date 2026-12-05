-- Grants for 20261210100400_planning_baby_names.sql (a data step only).
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_move_baby_names() FROM PUBLIC, anon, authenticated;
COMMIT;
