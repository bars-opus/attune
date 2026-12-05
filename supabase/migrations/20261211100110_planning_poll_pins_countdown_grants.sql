-- Grants for 20261211100100_planning_poll_pins_countdown.sql.
-- Hosted has no default grants. A client RPC: authenticated only.
BEGIN;
REVOKE ALL ON FUNCTION public.lock_planning_poll(uuid, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.lock_planning_poll(uuid, uuid) TO authenticated;
COMMIT;
