-- Grants for 20261214100700_planning_block_created_at.sql: still internal.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_block_object(uuid) FROM PUBLIC, anon, authenticated;
COMMIT;
