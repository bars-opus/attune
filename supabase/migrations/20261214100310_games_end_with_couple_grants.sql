-- Grants for 20261214100300_games_end_with_couple.sql.
-- A trigger function: no client calls it.
REVOKE ALL ON FUNCTION public.abandon_session_games_on_relationship_change() FROM PUBLIC, anon, authenticated;
