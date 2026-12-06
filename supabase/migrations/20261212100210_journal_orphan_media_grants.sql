-- Grants for 20261212100200_journal_orphan_media.sql: server-only.
REVOKE ALL ON FUNCTION public.journal_entry_queue_media() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.journal_sweep_orphan_media() FROM PUBLIC, anon, authenticated;
