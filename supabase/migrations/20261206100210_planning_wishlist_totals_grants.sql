-- Grants for 20261206100200_planning_wishlist_totals.sql: internal helpers only.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_wish_gifts(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_link_budget_to_wishlist() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_block_computed(public.planning_blocks) FROM PUBLIC, anon, authenticated;
COMMIT;
