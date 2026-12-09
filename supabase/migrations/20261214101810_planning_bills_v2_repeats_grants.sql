-- Grants for 20261214101800_planning_bills_v2_repeats.sql.
-- Hosted has no default grants. Re-created functions keep their live grants
-- (internal helpers: no one but the owner).
BEGIN;
REVOKE ALL ON FUNCTION public.planning_next_due(jsonb, date, date) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_rich_item_fields(public.planning_blocks, jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_bill_roll(uuid) FROM PUBLIC, anon, authenticated;
COMMIT;
