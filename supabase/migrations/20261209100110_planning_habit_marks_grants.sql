-- Grants for 20261209100100_planning_habit_marks.sql.
-- Hosted has no default grants. Replaced functions keep their grants;
-- restated here for hosted, exactly as live before this round.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_rich_item_fields(public.planning_blocks, jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.save_planning_rich_item(uuid, uuid, integer, jsonb, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_planning_rich_item(uuid, uuid, integer, jsonb, uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_maybe_celebrate(uuid, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_enqueue_reminders(timestamptz) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.planning_enqueue_reminders(timestamptz) TO service_role;
REVOKE ALL ON FUNCTION public.planning_activity_item_trg() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_item_limit(text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_limits() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.planning_limits() TO authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_block_object(uuid) FROM PUBLIC, anon, authenticated;
COMMIT;
