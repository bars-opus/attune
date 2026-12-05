-- Grants for 20261206100300_planning_wish_previews.sql.
-- The target is called by the edge function as the user; the setter only by
-- the service role; the purge stays internal (pg_cron).
BEGIN;
REVOKE ALL ON FUNCTION public.planning_wish_preview_target(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.planning_wish_preview_target(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.set_planning_wish_preview(uuid, text, jsonb) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.set_planning_wish_preview(uuid, text, jsonb) TO service_role;
REVOKE ALL ON FUNCTION public.planning_v2_purge() FROM PUBLIC, anon, authenticated;
COMMIT;
