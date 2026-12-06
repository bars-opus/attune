-- Games inside the chat, review M-2 (docs/reviews/2026-12-06-games-in-chat-review.md).
--
-- WHAT WAS WRONG. When a couple leaves 'active' (paused, ended) or its chat
-- is archived, Snakes and Ladders, Word Hunt and Paint Ball are abandoned by
-- their own triggers on relationships. Every other game stayed 'active': in
-- the ended chat's read window a Truth or Dare, This or That or 36 Questions
-- card could still say "Your turn", and the game then failed with a bare
-- lifecycle:not_active ("Something went wrong") because game_write_guard
-- refuses the write.
--
-- WHAT THIS CHANGES. One more trigger, in the shape of
-- abandon_snakes_on_relationship_change: on the same transition it ends
-- every other open session of the couple as 'abandoned' ('user_initiated',
-- as the three existing triggers do). The card then reads "Ended" and
-- takes no tap, and the push trigger cancels the session's pending pushes
-- (game_push_on_session_change, case a). The three games with their own
-- trigger are left to it: Word Hunt's also times out its attempts.
-- And once, for a couple already paused, ended or archived, the open
-- sessions they still hold are ended the same way.

CREATE OR REPLACE FUNCTION public.abandon_session_games_on_relationship_change()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
  IF NEW.status = 'active' AND NEW.chat_archived_at IS NULL THEN
    RETURN NEW;
  END IF;

  UPDATE public.game_sessions
     SET status = 'abandoned',
         abandon_reason = 'user_initiated',
         abandoned_at = now(),
         current_turn_user_id = NULL
   WHERE relationship_id = NEW.id
     AND game_type NOT IN ('snakes_and_ladders', 'word_hunt', 'paint_ball')
     AND status IN ('invited', 'active');
  RETURN NEW;
END;
$function$;

DROP TRIGGER IF EXISTS abandon_session_games_on_relationship_change ON public.relationships;
CREATE TRIGGER abandon_session_games_on_relationship_change
  AFTER UPDATE OF status, chat_archived_at ON public.relationships
  FOR EACH ROW
  WHEN (OLD.status IS DISTINCT FROM NEW.status
        OR OLD.chat_archived_at IS DISTINCT FROM NEW.chat_archived_at)
  EXECUTE FUNCTION public.abandon_session_games_on_relationship_change();

-- Once: the couples that left 'active' before this trigger existed.
UPDATE public.game_sessions s
   SET status = 'abandoned',
       abandon_reason = 'user_initiated',
       abandoned_at = now(),
       current_turn_user_id = NULL
  FROM public.relationships r
 WHERE r.id = s.relationship_id
   AND (r.status <> 'active' OR r.chat_archived_at IS NOT NULL)
   AND s.game_type NOT IN ('snakes_and_ladders', 'word_hunt', 'paint_ball')
   AND s.status IN ('invited', 'active');
