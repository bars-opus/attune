-- Grants for 20270110100220_premium_start_locks.sql. The trigger functions
-- run only as triggers; the two re-created RPCs keep their grants (CREATE OR
-- REPLACE keeps them), restated here so a fresh database matches.
BEGIN;
REVOKE ALL ON FUNCTION public.premium_game_session_start_lock() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.premium_journey_start_lock() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.create_planning_entry(uuid, uuid, text, boolean, text, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_planning_entry(uuid, uuid, text, boolean, text, jsonb) TO authenticated;
REVOKE ALL ON FUNCTION public.create_planning_category_from_gallery(uuid, uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_planning_category_from_gallery(uuid, uuid, text) TO authenticated;
-- The cores are internal: only the RPCs and the server's own flows call them.
REVOKE ALL ON FUNCTION public.planning_create_entry_core(uuid, uuid, text, boolean, text, jsonb, boolean) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_create_category_from_gallery_core(uuid, uuid, text, boolean) FROM PUBLIC, anon, authenticated;
-- Re-created here; their grants are unchanged and restated.
REVOKE ALL ON FUNCTION public.planning_setup_category(uuid, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_setup_plan(uuid, text, text, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.plan_planning_date_idea(uuid, uuid, date, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.plan_planning_date_idea(uuid, uuid, date, text) TO authenticated;
COMMIT;
