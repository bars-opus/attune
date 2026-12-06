-- Grants for 20261214100500_game_push_neutral_copy.sql (restated as live).
-- The turn push and the invite trigger are server-only; Paint Ball's
-- penalty resolve is called by signed-in players.
REVOKE ALL ON FUNCTION public.game_queue_turn_push(uuid, uuid, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.notify_game_invite() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.paint_ball_resolve_penalty(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.paint_ball_resolve_penalty(uuid, text) TO authenticated;
