-- Grants for 20261207100200_planning_shop_trips.sql.
-- Hosted has no default grants. Trips are reached only through the two
-- client RPCs and the block read; the helpers are internal.
BEGIN;
REVOKE ALL ON TABLE public.planning_shop_trips FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_shop_expense_target(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_shop_trip_object(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_block_object(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.start_planning_shop_trip(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.end_planning_shop_trip(uuid, bigint, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.start_planning_shop_trip(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.end_planning_shop_trip(uuid, bigint, boolean) TO authenticated;
COMMIT;
