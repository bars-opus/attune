-- Grants for 20261205100100_planning_item_ask.sql.
-- Hosted has no default grants. Ask and answer are for signed-in members
-- (the RPCs check membership); the helpers are internal.
BEGIN;
REVOKE ALL ON FUNCTION public.ask_planning_item(uuid, int) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.ask_planning_item(uuid, int) TO authenticated;
REVOKE ALL ON FUNCTION public.answer_planning_item_ask(uuid, int, boolean, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.answer_planning_item_ask(uuid, int, boolean, text) TO authenticated;
REVOKE ALL ON FUNCTION public.update_planning_block_item(uuid, int, text, text, uuid, date, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_planning_block_item(uuid, int, text, text, uuid, date, jsonb) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_first_name(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_partner_of(uuid, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_item_push(uuid, public.planning_block_items, uuid, text, text) FROM PUBLIC, anon, authenticated;
COMMIT;
