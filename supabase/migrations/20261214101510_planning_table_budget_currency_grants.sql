-- Grants for 20261214101500_planning_table_budget_currency.sql.
-- Hosted has no default grants. Replaced functions keep their grants;
-- restated here for hosted. Internal only.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_block_computed(public.planning_blocks) FROM PUBLIC, anon, authenticated;
COMMIT;
