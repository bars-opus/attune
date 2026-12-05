-- Grants for 20261205100400_planning_reminders_v2.sql.
-- Hosted has no default grants. The update and snooze are for signed-in
-- members; snoozes are read only by the job; the job and its helpers are
-- the service role's.
BEGIN;
REVOKE ALL ON TABLE public.planning_reminder_snoozes FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.update_planning_block_item(uuid, int, text, text, uuid, date, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_planning_block_item(uuid, int, text, text, uuid, date, jsonb) TO authenticated;
REVOKE ALL ON FUNCTION public.snooze_planning_item_reminder(uuid, timestamptz) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.snooze_planning_item_reminder(uuid, timestamptz) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_reminder_person_ok(uuid, timestamptz) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.planning_reminder_person_ok(uuid, timestamptz) TO service_role;
REVOKE ALL ON FUNCTION public.planning_todo_reminder_body(int, int, int) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.planning_todo_reminder_body(int, int, int) TO service_role;
REVOKE ALL ON FUNCTION public.planning_enqueue_reminders(timestamptz) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.planning_enqueue_reminders(timestamptz) TO service_role;
REVOKE ALL ON FUNCTION public.planning_v2_check_details(jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_details_keys() FROM PUBLIC, anon, authenticated;
COMMIT;
