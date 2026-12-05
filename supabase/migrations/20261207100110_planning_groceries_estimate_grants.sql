-- Grants for 20261207100100_planning_groceries_estimate.sql.
-- Hosted has no default grants. All of these are internal.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_block_computed(public.planning_blocks) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_only_grocery_list(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_link_budget_to_groceries() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_link_grocery_budgets() FROM PUBLIC, anon, authenticated;
COMMIT;
