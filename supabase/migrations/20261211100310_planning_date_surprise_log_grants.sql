-- Grants for 20261211100300_planning_date_surprise_log.sql.
-- Hosted has no default grants. Client RPCs: authenticated only.
BEGIN;
REVOKE ALL ON FUNCTION public.surprise_planning_date(uuid, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.surprise_planning_date(uuid, uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.list_planning_date_log(uuid, date, uuid, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_planning_date_log(uuid, date, uuid, integer) TO authenticated;
REVOKE ALL ON FUNCTION public.get_planning_date_nights(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_planning_date_nights(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_date_category(uuid) FROM PUBLIC, anon, authenticated;
COMMIT;
