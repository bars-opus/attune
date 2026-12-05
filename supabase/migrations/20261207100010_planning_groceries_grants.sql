-- Grants for 20261207100000_planning_groceries.sql.
-- Hosted has no default grants. The aisle memory is reached only through
-- SECURITY DEFINER reads and its trigger; the helpers are internal.
-- Replaced functions keep their grants; restated here for hosted.
BEGIN;
REVOKE ALL ON TABLE public.planning_grocery_aisles FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_aisle_key(text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_remember_aisle() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_validate_block(text, jsonb, date, date) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_details_keys() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_check_details(jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_block_object(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_copy_blocks(uuid, uuid, uuid, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.update_planning_block(uuid, integer, jsonb, date, date) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.update_planning_block_item(uuid, integer, text, text, uuid, date, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_planning_block(uuid, integer, jsonb, date, date) TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_planning_block_item(uuid, integer, text, text, uuid, date, jsonb) TO authenticated;
COMMIT;
