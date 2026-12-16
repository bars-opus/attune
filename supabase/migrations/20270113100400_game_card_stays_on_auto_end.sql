-- A game that ends on its own keeps its chat card where it is.
--
-- resurface_game_message() moved a game's card to the bottom of the chat
-- on any status or turn change. That is right while a game is played, but
-- an old game the stale-game sweep ends ('inactivity'), or an invitation
-- that lapses or is replaced by a newer game of the same type
-- ('invite_expired'), is not news: the card jumped past everything said
-- since, as if it were a new message (owner 2026-12-13).
--
-- Now an end with one of those two reasons leaves sort_at alone. Turns,
-- accepting, finishing and a partner ending the game ('user_initiated')
-- still move the card. Same signature, owner, SECURITY DEFINER and
-- search_path as 20260931200000; the trigger itself is unchanged.

CREATE OR REPLACE FUNCTION public.resurface_game_message()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  -- Ended on its own: stays in place.
  IF NEW.status = 'abandoned'
     AND OLD.status IS DISTINCT FROM NEW.status
     AND NEW.abandon_reason IN ('inactivity', 'invite_expired') THEN
    RETURN NEW;
  END IF;

  IF NEW.current_turn_user_id IS DISTINCT FROM OLD.current_turn_user_id
     OR NEW.status IS DISTINCT FROM OLD.status THEN
    -- clock_timestamp(), not now(): now() is fixed for the whole
    -- transaction, so a turn change committed in the same transaction as
    -- the insert would set sort_at equal to created_at and the card would
    -- not move at all.
    UPDATE public.messages
    SET sort_at = clock_timestamp()
    WHERE game_session_id = NEW.id;
  END IF;

  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.resurface_game_message() FROM PUBLIC, anon, authenticated;
