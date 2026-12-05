-- Grants for 20261206100700_planning_wish_export.sql: unchanged — the
-- export worker (service role) only.
BEGIN;
REVOKE ALL ON FUNCTION public.export_bundle(uuid, uuid[]) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.export_bundle(uuid, uuid[]) TO service_role;
COMMIT;
