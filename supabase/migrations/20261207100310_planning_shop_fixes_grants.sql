-- Grants for 20261207100300_planning_shop_fixes.sql.
-- Hosted has no default grants. One new client RPC; the two helpers are
-- internal. CREATE OR REPLACE keeps the grants of the re-created functions;
-- they are restated so this file stands alone.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_shop_result(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_shop_log(uuid, bigint, uuid, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.log_planning_shop_total(uuid, bigint, uuid, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.log_planning_shop_total(uuid, bigint, uuid, uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.start_planning_shop_trip(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.end_planning_shop_trip(uuid, bigint, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.start_planning_shop_trip(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.end_planning_shop_trip(uuid, bigint, boolean) TO authenticated;
REVOKE ALL ON FUNCTION public.scheduled_notifications_quiet_guard() FROM PUBLIC, anon, authenticated;
COMMIT;
