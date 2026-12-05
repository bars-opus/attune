-- Grants for 20261206100500_planning_wish_bulk_delete.sql.
-- The replaced client RPCs keep their grants (authenticated only); the
-- helpers are internal.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_rehome_wish_secrets(uuid, uuid[], uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_wish_block_purge() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.delete_planning_entry(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_planning_entry(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.restore_planning_entry(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.restore_planning_entry(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.delete_planning_category(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_planning_category(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.delete_planning_block(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_planning_block(uuid) TO authenticated;
COMMIT;
