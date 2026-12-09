-- Grants for 20261214100900_planning_countdown_first.sql: still internal.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_instantiate_blocks(uuid, uuid, uuid, jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.complete_planning_setup(uuid, jsonb, text[], text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.complete_planning_setup(uuid, jsonb, text[], text) TO authenticated;
COMMIT;
