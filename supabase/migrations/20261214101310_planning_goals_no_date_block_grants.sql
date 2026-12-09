-- Grants for 20261214101300_planning_goals_no_date_block.sql: all stay internal.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_progress_pace(public.planning_blocks) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_apply_starter_answers(uuid, text, jsonb, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_link_to_first_date() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_link_new_dated_tool() FROM PUBLIC, anon, authenticated;
COMMIT;
