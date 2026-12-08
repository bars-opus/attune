-- Grants for 20261214102200_planning_budget_skips_topups.sql: an internal
-- helper, owner only (hosted has no default grants).
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_block_computed(public.planning_blocks) FROM PUBLIC, anon, authenticated;
COMMIT;
