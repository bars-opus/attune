-- Grants for 20261204300000_planning_recent_pinned.sql.
-- Hosted has no default grants. CREATE OR REPLACE keeps the existing ACL,
-- but restate it so the pair is self-contained. The read is for signed-in
-- members (it refuses non-members via planning_v2_actor).
BEGIN;
REVOKE ALL ON FUNCTION public.list_planning_recent(uuid, timestamptz, uuid, int) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_planning_recent(uuid, timestamptz, uuid, int) TO authenticated;
COMMIT;
