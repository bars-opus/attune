-- Grants for 20270110101400_live_location.
-- Clients never write a live share directly and never read a point (or the
-- stop token's hash) from the table: members read the times (RLS, for
-- realtime's change signal), and the point only through get_live_location
-- while the share is live. Replayed by
-- scripts/local_pg_grants.sql, whose blanket grant would otherwise hand
-- authenticated every column and every write locally.
BEGIN;
REVOKE ALL ON public.live_location_shares FROM PUBLIC, anon, authenticated;
GRANT SELECT (id, relationship_id, sender_id, message_id, started_at, ends_at, ended_at, updated_at)
  ON public.live_location_shares TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.live_location_shares TO service_role;

REVOKE ALL ON FUNCTION public.start_live_location(uuid, integer, double precision, double precision, double precision)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.start_live_location(uuid, integer, double precision, double precision, double precision)
  TO authenticated;
REVOKE ALL ON FUNCTION public.update_live_location(uuid, double precision, double precision, double precision)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_live_location(uuid, double precision, double precision, double precision)
  TO authenticated;
REVOKE ALL ON FUNCTION public.stop_live_location(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.stop_live_location(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.stop_my_live_locations() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.stop_my_live_locations() TO authenticated;
-- Fix pass (final review I-3): the stop retry runs signed out too (after an
-- offline sign-out); the token is its only key.
REVOKE ALL ON FUNCTION public.stop_live_location_with_token(uuid, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.stop_live_location_with_token(uuid, text) TO anon, authenticated;
REVOKE ALL ON FUNCTION public.get_live_location(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_live_location(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.my_live_location(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.my_live_location(uuid) TO authenticated;

-- Server-only: the job, the helpers and the triggers.
REVOKE ALL ON FUNCTION private.end_expired_live_locations() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.settle_live_location(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.live_location_json(public.live_location_shares) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.messages_live_location_guard() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.messages_live_location_on_delete() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.end_live_locations_on_relationship_change() FROM PUBLIC, anon, authenticated;
COMMIT;
