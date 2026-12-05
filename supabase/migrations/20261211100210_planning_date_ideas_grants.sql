-- Grants for 20261211100200_planning_date_ideas.sql.
-- Hosted has no default grants. Re-created functions keep their live grants.
BEGIN;
REVOKE ALL ON FUNCTION public.get_planning_date_nights(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_planning_date_nights(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_date_bank(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_date_idea_seeds() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_entry_object(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_entry_summary(uuid) FROM PUBLIC, anon, authenticated;
COMMIT;
