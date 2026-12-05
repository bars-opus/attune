-- Grants for 20261210100000_planning_split_percent.sql.
-- Hosted has no default grants. Re-created functions keep their live grants.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_split_share(bigint, bigint, integer) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_rich_item_fields(public.planning_blocks, jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.save_planning_rich_item(uuid, uuid, integer, jsonb, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_planning_rich_item(uuid, uuid, integer, jsonb, uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_split_net(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_item_object(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_copy_blocks(uuid, uuid, uuid, uuid) FROM PUBLIC, anon, authenticated;
COMMIT;
