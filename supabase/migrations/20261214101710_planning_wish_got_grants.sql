-- Grants for 20261214101700_planning_wish_got.sql.
BEGIN;
REVOKE ALL ON FUNCTION public.set_planning_wish_got(uuid, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_planning_wish_got(uuid, boolean) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_item_object(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_block_object(uuid) FROM PUBLIC, anon, authenticated;
COMMIT;
