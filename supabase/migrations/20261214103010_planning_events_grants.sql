-- Grants for 20261214103000_planning_events.sql: the kinds list is
-- internal; set_planning_event_type is new.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_event_types() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.set_planning_event_type(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_planning_event_type(uuid, text) TO authenticated;
COMMIT;
