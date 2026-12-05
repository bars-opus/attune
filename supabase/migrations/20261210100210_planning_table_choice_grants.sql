-- Grants for 20261210100200_planning_table_choice.sql.
-- Hosted has no default grants. Re-created functions keep their live grants.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_move_wedding_guests() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_validate_block(text, jsonb, date, date) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_rich_item_fields(public.planning_blocks, jsonb) FROM PUBLIC, anon, authenticated;
COMMIT;
