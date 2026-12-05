-- Grants for 20261209100400_planning_goal_checkins.sql.
-- Hosted has no default grants. The table is read only through RPCs.
BEGIN;
REVOKE ALL ON TABLE public.planning_goal_checkins FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_checkin_object(public.planning_goal_checkins) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.save_planning_goal_checkin(uuid, text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_planning_goal_checkin(uuid, text, text) TO authenticated;
REVOKE ALL ON FUNCTION public.delete_planning_goal_checkin(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_planning_goal_checkin(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_block_object(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.export_bundle(uuid, uuid[]) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.export_bundle(uuid, uuid[]) TO service_role;
COMMIT;
