-- Grants for 20261214100800_planning_countdown_own_date.sql: still internal.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_validate_block(text, jsonb, date, date) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_countdown_target(public.planning_blocks) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_countdown_date_block(public.planning_blocks) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_link_to_first_date() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_link_new_dated_tool() FROM PUBLIC, anon, authenticated;
COMMIT;
