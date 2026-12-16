-- Grants for 20270110100600_chat_files.
-- messages INSERT and SELECT are column-scoped for authenticated: the
-- client writes a file's name (its size is the server's) and reads both.
BEGIN;
GRANT INSERT (file_name) ON public.messages TO authenticated;
GRANT SELECT (file_name, file_size_bytes) ON public.messages TO authenticated;
GRANT SELECT (file_name, file_size_bytes) ON public.messages TO service_role;

REVOKE ALL ON FUNCTION public.messages_clear_file_on_delete() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.chat_file_extension(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.chat_file_extension(text) TO authenticated, service_role;
COMMIT;
