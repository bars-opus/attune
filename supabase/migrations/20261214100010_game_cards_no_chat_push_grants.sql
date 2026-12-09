-- Grants for 20261214100000_game_cards_no_chat_push.sql (restated as live).
-- A trigger function: no client calls it. Its ACL is unchanged by the
-- CREATE OR REPLACE; restated so a rebuild matches.
REVOKE ALL ON FUNCTION public.enqueue_message_downstream_work() FROM anon, authenticated;
