-- Grants for 20270110100700_chat_plan_shares.
-- The client names the plan; the card and the title are the server's.
BEGIN;
GRANT INSERT (planning_entry_id) ON public.messages TO authenticated;
GRANT SELECT (planning_entry_id, plan_card) ON public.messages TO authenticated;
GRANT SELECT (planning_entry_id, plan_card) ON public.messages TO service_role;

REVOKE ALL ON FUNCTION public.validate_message_plan_share() FROM PUBLIC, anon, authenticated;
COMMIT;
