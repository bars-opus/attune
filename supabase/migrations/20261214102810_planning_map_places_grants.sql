-- Grants for 20261214102800_planning_map_places.
REVOKE ALL ON FUNCTION public.list_planning_calendar_entries(uuid, date, date) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_planning_calendar_entries(uuid, date, date) TO authenticated;
REVOKE ALL ON FUNCTION public.list_planning_map_places(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_planning_map_places(uuid) TO authenticated;
