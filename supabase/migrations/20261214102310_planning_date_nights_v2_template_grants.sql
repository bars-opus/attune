-- Grants for 20261214102300_planning_date_nights_v2_template.sql: internal
-- helpers stay owner-only (hosted has no default grants).
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_check_starter_answers(text, jsonb, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_apply_starter_answers(uuid, text, jsonb, uuid) FROM PUBLIC, anon, authenticated;
COMMIT;
