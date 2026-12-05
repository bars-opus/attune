-- Grants for 20261205100000_planning_item_details.sql.
-- Hosted has no default grants. The update is for signed-in members; the
-- helpers are internal (called by SECURITY DEFINER RPCs only).
BEGIN;
REVOKE ALL ON FUNCTION public.update_planning_block_item(uuid, int, text, text, uuid, date, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_planning_block_item(uuid, int, text, text, uuid, date, jsonb) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_details_keys() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_check_details(jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_item_object(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_item_limit(text) FROM PUBLIC, anon, authenticated;
COMMIT;
