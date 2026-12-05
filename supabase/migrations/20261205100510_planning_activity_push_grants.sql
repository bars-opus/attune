-- Grants for 20261205100500_planning_activity_push.sql.
-- Hosted has no default grants. The mute and the entry read are for
-- signed-in members; the events, mutes and last-push tables are the job's;
-- the job and its helpers are the service role's.
BEGIN;
REVOKE ALL ON TABLE public.planning_activity_events FROM PUBLIC, anon, authenticated;
REVOKE ALL ON SEQUENCE public.planning_activity_events_id_seq FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.planning_activity_mutes FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.planning_activity_last_push FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.set_planning_activity_muted(uuid, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_planning_activity_muted(uuid, boolean) TO authenticated;
REVOKE ALL ON FUNCTION public.get_planning_entry(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_planning_entry(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_activity_record(uuid, uuid, uuid, uuid, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_activity_kind(jsonb, jsonb, text[]) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_activity_item_trg() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_activity_block_trg() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_activity_body(text, int, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_enqueue_activity(timestamptz) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.planning_enqueue_activity(timestamptz) TO service_role;
COMMIT;
