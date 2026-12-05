-- Grants for 20261211100400_planning_r7_fixes.sql (restated as live).
-- Hosted has no default grants. Client RPCs: authenticated only; helpers: nobody.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_date_bank(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.get_planning_home(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_planning_home(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.delete_planning_category(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_planning_category(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.surprise_planning_date(uuid, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.surprise_planning_date(uuid, uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.get_planning_date_nights(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_planning_date_nights(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.complete_planning_setup(uuid, jsonb, text[], text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.complete_planning_setup(uuid, jsonb, text[], text) TO authenticated;
COMMIT;
