-- Grants for 20270110101000_planning_contacts_tables_items.sql.
-- Hosted has no default grants. The trim helper and the restated helpers
-- are internal; update_planning_block_item stays callable by the couple.
-- Replaced functions keep their grants; restated here for hosted.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_contact_trimmed(jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_validate_block(text, jsonb, date, date) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_rich_item_fields(public.planning_blocks, jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_details_keys() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_check_details(jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.update_planning_block_item(uuid, integer, text, text, uuid, date, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_planning_block_item(uuid, integer, text, text, uuid, date, jsonb) TO authenticated;
COMMIT;
