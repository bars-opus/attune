-- You are not told a game has finished when its result is already on your
-- screen.
--
-- WHAT WAS MISSING. The end of a game queues 'ended' ("Your game has
-- finished. Open Attune to see it.") a minute ahead for the member who did
-- not make the last move (20261201100020, case b). A pending row is
-- cancelled only by a write of its recipient to the session, and after
-- 'completed' the recipient has no write left to make: looking at a result
-- writes nothing. So a partner who watched the game end, then put the phone
-- away or went back to the chat, was told a minute later about the game they
-- had just seen finish. In 36 Questions the second phone's own close rewrites
-- the same values, the trigger does not fire, and both partners can be on the
-- completion screen while the second is still pushed.
--
-- WHAT THIS ADDS. One function the phone calls from the result screen, after
-- it is drawn, while its route is in front and the app is in the foreground:
-- public.game_result_seen(session). For a session that is 'completed' and
-- the caller's, it cancels the CALLER's pending game push for it through
-- 20261201100020's own cancel (game_cancel_turn_push). The push stays queued
-- a minute ahead exactly as before; nothing is decided at queue time. A
-- report that fails or never comes means the push is sent.
--
-- RULES IT KEEPS.
--   The queue is touched only through 20261201100020's two functions: this
--   file neither reads nor writes public.scheduled_notifications.
--   Lock order: the member check is a plain read (no row lock); the cancel
--   then takes the session's row (FOR NO KEY UPDATE) before the queue.
--   lock_timeout = '250ms': a wait raises lock_not_available (55P03) to the
--   phone, which ignores it, and the push goes. Deliberately not caught:
--   nothing depends on the answer, and an error is the truth.
--   Only 'completed': on a game in play it does nothing, so looking at a
--   game never silences "Your move" (the owner's rule there is "plays").
--   Privacy: it returns nothing and stores nothing of its own (the row reads
--   cancelled / game_moved, as after any move); it acts only for auth.uid();
--   an outsider, an unknown id and a member are all answered with nothing.
--   The partner has no way to learn that a push was not sent.
--
-- WHO MAY CALL. authenticated only (not anon, not PUBLIC). The two functions
-- of 20261201100020 stay callable by no client.
--
-- NOT TOUCHED. No existing function, trigger or table is restated or
-- altered; 20261201100020 and 20261201100030 keep every executable line.

CREATE FUNCTION public.game_result_seen(p_session_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
SET lock_timeout = '250ms'
AS $$
DECLARE
  v_user uuid := auth.uid();
BEGIN
  IF v_user IS NULL OR p_session_id IS NULL THEN
    RETURN;
  END IF;
  -- A plain read: it takes no row lock, so nothing is held before the session.
  IF NOT EXISTS (
    SELECT 1
      FROM public.game_sessions s
      JOIN public.relationships r ON r.id = s.relationship_id
     WHERE s.id = p_session_id
       AND s.status = 'completed'
       AND (r.user_a = v_user OR r.user_b = v_user)
  ) THEN
    RETURN;
  END IF;
  -- 20261201100020's cancel: the session row (FOR NO KEY UPDATE), then the queue.
  PERFORM public.game_cancel_turn_push(p_session_id, v_user);
END;
$$;

REVOKE ALL ON FUNCTION public.game_result_seen(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.game_result_seen(uuid) TO authenticated;
