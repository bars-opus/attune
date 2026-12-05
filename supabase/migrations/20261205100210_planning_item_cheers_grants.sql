-- Grants for 20261205100200_planning_item_cheers.sql.
-- Hosted has no default grants. The cheers table is reached only through
-- the SECURITY DEFINER functions; the RPC is for signed-in members.
BEGIN;
REVOKE ALL ON TABLE public.planning_item_cheers FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.set_planning_item_cheer(uuid, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_planning_item_cheer(uuid, boolean) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_clear_cheers() FROM PUBLIC, anon, authenticated;
COMMIT;
