-- Grants for 20261210100500_planning_r6_fixes.sql. The re-created RPCs keep
-- their grants; the new helpers and the data steps are server-only.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_net_add(jsonb, jsonb, int) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_line_net(public.planning_block_items, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_migrate_bill_repeats() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_move_baby_names() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.save_planning_rich_item(uuid, uuid, integer, jsonb, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_planning_rich_item(uuid, uuid, integer, jsonb, uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.update_planning_block(uuid, integer, jsonb, date, date) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_planning_block(uuid, integer, jsonb, date, date) TO authenticated;
COMMIT;
