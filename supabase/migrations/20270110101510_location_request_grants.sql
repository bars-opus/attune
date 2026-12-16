-- Grants for 20270110101500_location_request.
-- No client reads or writes the request ledger: the hour and the private
-- check are answered by the two RPCs. Replayed by scripts/local_pg_grants.sql,
-- whose blanket grant would otherwise hand authenticated the table locally.
BEGIN;
REVOKE ALL ON public.location_requests FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.location_requests TO service_role;

REVOKE ALL ON FUNCTION public.send_location_request(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.send_location_request(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.location_requests_note(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.location_requests_note(uuid) TO authenticated;

-- Server-only: the triggers.
REVOKE ALL ON FUNCTION public.messages_location_request_guard() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.messages_location_request_no_receipt() FROM PUBLIC, anon, authenticated;
COMMIT;
