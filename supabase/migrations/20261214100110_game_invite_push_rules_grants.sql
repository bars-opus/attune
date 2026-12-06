-- Grants for 20261214100100_game_invite_push_rules.sql (restated as live).
-- Both are trigger functions; no client calls either.
REVOKE ALL ON FUNCTION public.notify_game_invite() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.game_push_on_session_change() FROM PUBLIC, anon, authenticated;
