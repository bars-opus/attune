-- Grants for 20261210100300_planning_pick_list.sql.
-- Hosted has no default grants. The likes table is read only through
-- SECURITY DEFINER functions, and only as the reader's own view.
BEGIN;
REVOKE ALL ON TABLE public.planning_item_likes FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_like_state(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_pick_guard() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.set_planning_item_like(uuid, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_planning_item_like(uuid, boolean) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_validate_block(text, jsonb, date, date) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_rich_item_fields(public.planning_blocks, jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_item_object(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.save_planning_rich_item(uuid, uuid, integer, jsonb, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_planning_rich_item(uuid, uuid, integer, jsonb, uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_copy_blocks(uuid, uuid, uuid, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_activity_item_trg() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.export_bundle(uuid, uuid[]) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.export_bundle(uuid, uuid[]) TO service_role;
REVOKE ALL ON FUNCTION public.restore_planning_block_item(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.restore_planning_block_item(uuid) TO authenticated;
COMMIT;
