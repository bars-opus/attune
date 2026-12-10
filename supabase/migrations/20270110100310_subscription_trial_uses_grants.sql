-- Grants for 20270110100300_subscription_trial_uses.sql.
BEGIN;
REVOKE ALL ON TABLE public.subscription_trial_uses FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.note_trial_use(uuid, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.premium_allows_noting(uuid, text, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.premium_allows_noting(uuid, text, text) TO service_role;
REVOKE ALL ON FUNCTION public.note_my_trial_use(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.note_my_trial_use(text) TO authenticated;
-- Re-created in 100300; grants unchanged, restated.
REVOKE ALL ON FUNCTION public.premium_game_session_start_lock() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.premium_journey_start_lock() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.create_planning_entry(uuid, uuid, text, boolean, text, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_planning_entry(uuid, uuid, text, boolean, text, jsonb) TO authenticated;
REVOKE ALL ON FUNCTION public.create_planning_category_from_gallery(uuid, uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_planning_category_from_gallery(uuid, uuid, text) TO authenticated;
COMMIT;
