-- Grants for 20261209100600_planning_item_counts_for.sql.
-- Hosted has no default grants. The item object is internal.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_item_object(uuid) FROM PUBLIC, anon, authenticated;
COMMIT;
