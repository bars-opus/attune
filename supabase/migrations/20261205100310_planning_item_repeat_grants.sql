-- Grants for 20261205100300_planning_item_repeat.sql.
-- Hosted has no default grants. The update and tick are for signed-in
-- members; occurrences are read only through the item object; the helpers
-- are internal.
BEGIN;
REVOKE ALL ON TABLE public.planning_item_occurrences FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.update_planning_block_item(uuid, int, text, text, uuid, date, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_planning_block_item(uuid, int, text, text, uuid, date, jsonb) TO authenticated;
REVOKE ALL ON FUNCTION public.set_planning_block_item_checked(uuid, boolean, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_planning_block_item_checked(uuid, boolean, uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_next_due(jsonb, date, date) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_local_today(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_check_repeat(jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_check_details(jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_details_keys() FROM PUBLIC, anon, authenticated;
COMMIT;
