-- Word Hunt's game card moves to whoever acted last, as every other game's
-- does (20260932180000): a player finishing their hunt (found the word or
-- gave up) takes the card to their side of the chat, leaving a trail where
-- it was. Before this the card stayed with the inviter for the whole game,
-- so the partner's finished round read as the inviter's (owner 2026-12-14).
--
-- Only found and gave_up count. A timed-out attempt is no one's move: the
-- clock expiry can be written lazily by the other player's call, and the
-- end and auto-end sweeps time out both attempts, so moving on timed_out
-- would hand the card to someone who did nothing (20270113100400 keeps
-- the card put on auto-ends for the same reason).
--
-- Snakes and Ladders needs nothing: each roll inserts a round and
-- move_game_card_for_new_round already moves its card to the roller.
--
-- Pinned by supabase/tests/word_hunt_card_moves_contracts.sql.

CREATE OR REPLACE FUNCTION public.move_game_card_for_word_hunt()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM public.move_game_card(NEW.session_id, NEW.user_id);
  RETURN NULL;
END;
$$;

REVOKE ALL ON FUNCTION public.move_game_card_for_word_hunt() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS move_game_card_for_word_hunt ON public.word_hunt_attempts;
CREATE TRIGGER move_game_card_for_word_hunt
AFTER UPDATE OF status ON public.word_hunt_attempts
FOR EACH ROW
WHEN (OLD.status = 'in_progress' AND NEW.status IN ('found', 'gave_up'))
EXECUTE FUNCTION public.move_game_card_for_word_hunt();
