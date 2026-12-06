-- Grants for 20261214100600_planning_search.sql: signed-in callers only;
-- the function checks the caller is one of the couple.
REVOKE ALL ON FUNCTION public.search_planning_entries(uuid, text, timestamptz, uuid, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.search_planning_entries(uuid, text, timestamptz, uuid, integer) TO authenticated;
