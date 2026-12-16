-- Grants for 20270110100800_contacts_chat.
-- The client writes the card (the server checks it and sets the text) and
-- reads it back. contact_card_ok is a pure check of a value the caller
-- already holds, so it is callable like chat_file_extension.
BEGIN;
GRANT INSERT (contact_card) ON public.messages TO authenticated;
GRANT SELECT (contact_card) ON public.messages TO authenticated;
GRANT SELECT (contact_card) ON public.messages TO service_role;

REVOKE ALL ON FUNCTION public.validate_message_contact_share() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.contact_card_ok(jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.contact_card_ok(jsonb) TO authenticated, service_role;
COMMIT;
