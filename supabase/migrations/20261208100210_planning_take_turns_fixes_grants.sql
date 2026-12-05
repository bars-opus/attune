-- Grants for 20261208100200_planning_take_turns_fixes.sql.
-- Hosted has no default grants. The tick RPC has a new signature (the
-- 3-argument version was dropped); update_planning_block_item keeps its
-- grants, restated.
BEGIN;
REVOKE ALL ON FUNCTION public.set_planning_block_item_checked(uuid, boolean, uuid, date) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_planning_block_item_checked(uuid, boolean, uuid, date) TO authenticated;
REVOKE ALL ON FUNCTION public.update_planning_block_item(uuid, integer, text, text, uuid, date, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_planning_block_item(uuid, integer, text, text, uuid, date, jsonb) TO authenticated;
COMMIT;
