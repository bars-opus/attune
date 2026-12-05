-- Grants for 20261209100500_planning_goal_celebration.sql.
-- Hosted has no default grants. Replaced functions keep their grants;
-- restated here for hosted.
BEGIN;
REVOKE ALL ON TABLE public.planning_goal_celebration_seen FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_maybe_celebrate(uuid, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_entry_object(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_backfill_celebration_seen() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.mark_planning_goal_celebration_seen(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mark_planning_goal_celebration_seen(uuid) TO authenticated;
COMMIT;
