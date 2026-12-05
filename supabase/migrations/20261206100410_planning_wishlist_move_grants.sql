-- Grants for 20261206100400_planning_wishlist_move.sql: the move runs in
-- the migration only.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_move_wishlist_tables() FROM PUBLIC, anon, authenticated;
COMMIT;
