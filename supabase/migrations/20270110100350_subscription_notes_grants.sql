-- Grants for 20270110100340_subscription_notes.sql.
BEGIN;
REVOKE ALL ON TABLE public.subscription_notes FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.subscription_note_dismissals FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.subscription_cover_end_notes() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.subscription_notes_for(uuid, public.relationships, public.subscription_entitlements, boolean) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.dismiss_plan_note(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.dismiss_plan_note(text) TO authenticated;
-- Re-created in 100340; grants unchanged, restated.
REVOKE ALL ON FUNCTION public.my_subscription_state() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.my_subscription_state() TO authenticated;
COMMIT;
