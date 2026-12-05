-- Grants for 20261206100600_planning_wish_templates.sql: internal only.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_move_template_wishes() FROM PUBLIC, anon, authenticated;
COMMIT;
