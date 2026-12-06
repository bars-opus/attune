-- Grants for 20261214101000_planning_goal_take_out.sql: both internal.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_rich_item_fields(public.planning_blocks, jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_item_amount_guard() FROM PUBLIC, anon, authenticated;
COMMIT;
