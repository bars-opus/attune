-- Grants for 20261211100000_planning_itinerary_days.sql.
-- Hosted has no default grants. Re-created functions keep their live grants.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_validate_block(text, jsonb, date, date) FROM PUBLIC, anon, authenticated;
COMMIT;
