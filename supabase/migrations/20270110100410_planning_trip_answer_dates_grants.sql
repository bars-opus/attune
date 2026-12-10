BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_apply_starter_answers(uuid, text, jsonb, uuid) FROM PUBLIC, anon, authenticated;
COMMIT;
