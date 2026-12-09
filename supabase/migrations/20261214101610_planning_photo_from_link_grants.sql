-- Grants for 20261214101600_planning_photo_from_link.sql.
-- Hosted has no default grants. Called by the planning-link-preview
-- function with the user's own token, so signed-in users may run it.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_photo_link_target(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.planning_photo_link_target(uuid, text) TO authenticated;
COMMIT;
