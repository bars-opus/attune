-- Grants for 20261208100100_planning_take_turns_tick.sql.
-- Hosted has no default grants. The occurrence table stays server-only
-- (RLS on, no client grants); the replaced RPC keeps its grants, restated.
BEGIN;
REVOKE ALL ON TABLE public.planning_item_occurrences FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.set_planning_block_item_checked(uuid, boolean, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_planning_block_item_checked(uuid, boolean, uuid) TO authenticated;
COMMIT;
