-- Grants for 20261212100000_journal_offline_save.sql (restated as live).
REVOKE ALL ON FUNCTION public.create_journal_entry_v2(text, uuid, uuid, timestamptz) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_journal_entry_v2(text, uuid, uuid, timestamptz) TO authenticated;
REVOKE ALL ON FUNCTION public.save_journal_text(uuid, integer, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_journal_text(uuid, integer, jsonb) TO authenticated;
REVOKE ALL ON FUNCTION public.rename_journal_entry(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.rename_journal_entry(uuid, text) TO authenticated;
REVOKE ALL ON FUNCTION public.save_journal_title(uuid, integer, text, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_journal_title(uuid, integer, text, boolean) TO authenticated;
REVOKE ALL ON FUNCTION public.split_journal_block(uuid, integer, jsonb, jsonb, uuid, text, jsonb, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.split_journal_block(uuid, integer, jsonb, jsonb, uuid, text, jsonb, uuid) TO authenticated;

-- M-11: the legacy unversioned RPCs (no current client calls them; pre-launch,
-- no older builds to support). Kept as functions, no longer callable.
REVOKE ALL ON FUNCTION public.create_journal_entry(text, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.update_journal_entry(uuid, text) FROM PUBLIC, anon, authenticated;
