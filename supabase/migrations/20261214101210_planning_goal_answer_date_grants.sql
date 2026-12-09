-- Grants for 20261214101200_planning_goal_answer_date.sql: both helpers stay internal.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_check_starter_answers(text, jsonb, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_apply_starter_answers(uuid, text, jsonb, uuid) FROM PUBLIC, anon, authenticated;
COMMIT;
