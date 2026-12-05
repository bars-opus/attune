-- Grants for 20261208100000_planning_take_turns.sql.
-- Hosted has no default grants. Replaced functions keep their grants;
-- restated here for hosted. The repeat check is internal.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_check_repeat(jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.update_planning_block_item(uuid, integer, text, text, uuid, date, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_planning_block_item(uuid, integer, text, text, uuid, date, jsonb) TO authenticated;
COMMIT;
