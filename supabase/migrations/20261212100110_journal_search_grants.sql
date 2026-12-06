-- Grants for 20261212100100_journal_search.sql.
REVOKE ALL ON FUNCTION public.search_journal_entries(text, timestamptz, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.search_journal_entries(text, timestamptz, integer) TO authenticated;
-- Helper: never called directly.
REVOKE ALL ON FUNCTION public.journal_search_excerpt(text, text) FROM PUBLIC, anon, authenticated;
