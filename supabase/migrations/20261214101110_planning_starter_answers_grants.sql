-- Grants for 20261214101100_planning_starter_answers.sql: the two helpers
-- are internal; create_planning_entry has a new signature; get_planning_home
-- replaced.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_check_starter_answers(text, jsonb, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_apply_starter_answers(uuid, text, jsonb, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.create_planning_entry(uuid, uuid, text, boolean, text, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_planning_entry(uuid, uuid, text, boolean, text, jsonb) TO authenticated;
REVOKE ALL ON FUNCTION public.get_planning_home(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_planning_home(uuid) TO authenticated;
COMMIT;
