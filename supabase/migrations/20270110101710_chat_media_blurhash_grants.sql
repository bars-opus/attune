-- Grants for 20270110101700_chat_media_blurhash.
-- messages INSERT and SELECT are column-scoped for authenticated: the app
-- writes a picture's preview code with the message and reads it back. No
-- UPDATE: a sent code never changes.
BEGIN;
GRANT INSERT (media_blurhash) ON public.messages TO authenticated;
GRANT SELECT (media_blurhash) ON public.messages TO authenticated;
GRANT SELECT (media_blurhash) ON public.messages TO service_role;

REVOKE ALL ON FUNCTION public.messages_clear_blurhash_on_delete() FROM PUBLIC, anon, authenticated;
COMMIT;
