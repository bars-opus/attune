-- Grants for 20270110100500_chat_notice_targets.
-- messages SELECT is column-scoped for authenticated: the target must be
-- readable for the chat to open it.
BEGIN;
GRANT SELECT (notice_target) ON public.messages TO authenticated;
GRANT SELECT (notice_target) ON public.messages TO service_role;
COMMIT;
