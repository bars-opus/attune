-- Grants for 20261210100100_planning_bill_repeat.sql.
-- Hosted has no default grants. Re-created functions keep their live grants.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_bill_next(jsonb, date) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_bill_roll(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_migrate_bill_repeats() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_rich_item_fields(public.planning_blocks, jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.save_planning_rich_item(uuid, uuid, integer, jsonb, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_planning_rich_item(uuid, uuid, integer, jsonb, uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_item_object(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_copy_blocks(uuid, uuid, uuid, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.set_planning_block_item_checked(uuid, boolean, uuid, date) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_planning_block_item_checked(uuid, boolean, uuid, date) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_split_net(uuid) FROM PUBLIC, anon, authenticated;
COMMIT;
