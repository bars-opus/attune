-- Grants for 20261209100800: restore stays a client RPC, signed-in only.
REVOKE ALL ON FUNCTION public.restore_planning_block_item(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.restore_planning_block_item(uuid) TO authenticated;
