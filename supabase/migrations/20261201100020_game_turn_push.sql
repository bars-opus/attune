-- A push when a move passes to a player, when their partner joins, and when
-- a game ends.
--
-- WHAT WAS MISSING. The server queued a push for a game only when it was
-- created (notify_game_invite, an AFTER INSERT trigger on game_sessions).
-- Nothing told a partner who was elsewhere that it was their move, that the
-- other had joined, or that the game was over.
--
-- WHY TRIGGERS. Paint Ball once queued its own 'game_turn' push from inside
-- its take-turn function (20260933190000); when that function was written out
-- again (20260933220000) the push was silently dropped. Three of the five
-- launch games also write their moves straight to the table from the phone,
-- so there is no RPC to put a line in. A trigger on the table the move is
-- written to survives every later restatement of the functions that write it.
-- This file adds the trigger on game_sessions; the answer tables and the
-- This or That reminder are 20261201100030.
--
-- THE ROW. One row in public.scheduled_notifications per push:
--   user_id            the recipient
--   notification_type  'immediate' (as notify_game_invite)
--   scheduled_for      now() + 60 seconds; now() for a reminder
--   status             'pending'
--   delivery_channel   the column's default, 'push'
--   source_key         none (the key's unique index covers sent rows too)
--   metadata           type 'game_turn', kind (turn | joined | ended |
--                      reminder; not on the worker's allowlist, never sent to
--                      a phone), title, body, relationship_id (so the
--                      lifecycle's relationship_cancel_pending_pushes reaches
--                      it), session_id, game_type
-- Queued a minute ahead, so the recipient's own move inside that minute
-- cancels it: nobody is pushed about a game they are playing. An 'ended' row
-- is also cancelled when its recipient's phone reports the result on screen
-- (public.game_result_seen, 20261201100070). The words are
-- fixed sentences with no partner name, score, tone, number or time:
--   turn / reminder  'Your move' / '{Game} is waiting for you.'
--   joined           '{Game}' / 'Your partner has joined. Open Attune to play.'
--   ended            '{Game}' / 'Your game has finished. Open Attune to see it.'
-- {Game} is public.game_type_display_name(game_type).
--
-- THE HELPER, game_queue_turn_push(session, recipient, kind), in this order
-- (the actor is auth.uid()):
--   1. An unknown kind raises 'game_push: unknown kind %'.
--   2. It returns, queuing nothing, when there is no such session; the game
--      is not one of this_or_that, truth_or_dare, 36_questions, word_hunt,
--      snakes_and_ladders; the relationship is not 'active' or its chat is
--      archived; the recipient is NULL or not one of the couple; the session
--      is not 'completed' for 'ended', or not 'active' for the other kinds.
--   3. It returns when the recipient is the actor.
--   4. It cancels the recipient's pending game push for the session: a newer
--      push replaces an older one, so at most one is ever pending.
--   5. It returns when the recipient is in a quiet state (user_is_quiet) or
--      has pushes switched off (notification_settings.push_enabled = false;
--      no row means pushes are on).
--   6. It inserts the row above.
-- Quiet hours need no code here: the queue's own BEFORE INSERT guard
-- (20261017170000) moves a row due 22:00-08:00 local to 08:00 unless the game
-- is live; a deferred row is still 'pending', so a move still cancels it.
--
-- THE TRIGGER on game_sessions fires AFTER UPDATE OF status,
-- current_turn_user_id, current_round, and only when one of them changed
-- (bump_this_or_that_session_version updates the row on every round change,
-- and the reminder stamps remind_last_sent_at: neither is a move). It first
-- cancels the actor's own pending push for the session, then, first match:
--   a. now 'abandoned' (left, declined, lapsed): every pending push of the
--      session is cancelled; nothing is queued.
--   b. now 'completed': 'ended' to the member who is not the actor.
--   c. 'invited' -> 'active' and the turn is NULL or the inviter's: 'joined'
--      to the inviter. (Snakes and Ladders hands the opening roll to the
--      joiner: nothing to tell the inviter yet.)
--   d. still 'active' and the turn moved to someone: 'turn' to them.
--   e. still 'active', This or That, and the round went up: 'turn' to the
--      member who is not the actor (the next card was chosen).
--   f. anything else: nothing (the actor's own push was still cancelled).
-- A write with no signed-in caller (a sweep, a cron) queues nothing; it still
-- cancels on 'abandoned'. A push never fails a move: the trigger's whole body
-- is caught, and an error becomes a WARNING that names the trigger.
--
-- NOT TOUCHED. notify_game_invite (its words and its trigger) and
-- game_type_display_name are not restated, and no existing function is.
-- Every function here is new and runs with search_path = '': every name is
-- schema-qualified. None is callable by anon or authenticated.
--
-- LOCK ORDER, everywhere: the session's game_sessions row, then the queue.
-- The helper and the cancel each take that row lock first, so at most one
-- push is pending per session whoever calls them. The lock is FOR NO KEY
-- UPDATE: it excludes every other push and every update of the session, not
-- an insert that merely references it (a round, an attempt, a card message).
--
-- LOCK TIMEOUT. Every push function runs with SET lock_timeout = '250ms': a
-- wait inside push code ends in lock_not_available, which the triggers turn
-- into a WARNING (the push or the cancel is lost, the move lands).
-- lock_timeout makes a wait inside push code give up after about 0.3-0.4 s
-- (a 250 ms setting, as this server's timer fires). In a lock cycle it
-- protects the other transaction only when that transaction had been
-- waiting less than about (deadlock_timeout - that give-up, summed over the
-- push triggers that wait) before push code began waiting. It narrows
-- unknown deadlocks into lost pushes; it is not a guarantee. The guarantee
-- for the known paths is the lock order: the session first. 250 ms is ten
-- times the longest a game write was measured holding the row (28 ms).

-- Finds a session's pending game pushes for the cancel below.
CREATE INDEX IF NOT EXISTS idx_scheduled_notifications_pending_game_turn
  ON public.scheduled_notifications ((metadata->>'session_id'), user_id)
  WHERE status = 'pending' AND metadata->>'type' = 'game_turn';

-- Cancels the pending game_turn pushes of one session: [p_user]'s, or
-- everyone's when p_user is NULL.
CREATE FUNCTION public.game_cancel_turn_push(p_session_id uuid, p_user uuid)
RETURNS void
LANGUAGE sql
SECURITY DEFINER
SET search_path = ''
SET lock_timeout = '250ms'
AS $$
  -- The session's row first, then the queue (the lock order above).
  SELECT 1 FROM public.game_sessions WHERE id = p_session_id FOR NO KEY UPDATE;
  UPDATE public.scheduled_notifications
     SET status = 'cancelled', source_key = NULL, last_error = 'game_moved', updated_at = now()
   WHERE status = 'pending'
     AND metadata->>'type' = 'game_turn'
     AND metadata->>'session_id' = p_session_id::text
     AND (p_user IS NULL OR user_id = p_user);
$$;

-- Queues one game_turn push for [p_recipient], or nothing.
CREATE FUNCTION public.game_queue_turn_push(p_session_id uuid, p_recipient uuid, p_kind text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
SET lock_timeout = '250ms'
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_game_type text;
  v_status text;
  v_relationship_id uuid;
  v_user_a uuid;
  v_user_b uuid;
  v_rel_status text;
  v_archived_at timestamptz;
  v_game text;
  v_title text;
  v_body text;
BEGIN
  -- 1
  IF p_kind IS NULL OR p_kind NOT IN ('turn', 'joined', 'ended', 'reminder') THEN
    RAISE EXCEPTION 'game_push: unknown kind %', p_kind;
  END IF;

  -- 2 (this read takes the session's row lock, before the queue is touched)
  SELECT s.game_type, s.status, s.relationship_id
    INTO v_game_type, v_status, v_relationship_id
    FROM public.game_sessions s
   WHERE s.id = p_session_id
     FOR NO KEY UPDATE;
  IF NOT FOUND THEN
    RETURN;
  END IF;
  IF v_game_type IS NULL OR v_game_type NOT IN
     ('this_or_that', 'truth_or_dare', '36_questions', 'word_hunt', 'snakes_and_ladders') THEN
    RETURN;
  END IF;
  SELECT r.user_a, r.user_b, r.status, r.chat_archived_at
    INTO v_user_a, v_user_b, v_rel_status, v_archived_at
    FROM public.relationships r
   WHERE r.id = v_relationship_id;
  IF NOT FOUND OR v_rel_status IS DISTINCT FROM 'active' OR v_archived_at IS NOT NULL THEN
    RETURN;
  END IF;
  IF p_recipient IS NULL
     OR (p_recipient IS DISTINCT FROM v_user_a AND p_recipient IS DISTINCT FROM v_user_b) THEN
    RETURN;
  END IF;
  IF (p_kind = 'ended' AND v_status IS DISTINCT FROM 'completed')
     OR (p_kind <> 'ended' AND v_status IS DISTINCT FROM 'active') THEN
    RETURN;
  END IF;

  -- 3
  IF p_recipient = v_actor THEN
    RETURN;
  END IF;

  -- 4
  PERFORM public.game_cancel_turn_push(p_session_id, p_recipient);

  -- 5
  IF public.user_is_quiet(p_recipient) THEN
    RETURN;
  END IF;
  IF EXISTS (
    SELECT 1 FROM public.notification_settings ns
     WHERE ns.user_id = p_recipient AND ns.push_enabled = false
  ) THEN
    RETURN;
  END IF;

  -- 6
  v_game := public.game_type_display_name(v_game_type);
  IF p_kind IN ('turn', 'reminder') THEN
    v_title := 'Your move';
    v_body := v_game || ' is waiting for you.';
  ELSIF p_kind = 'joined' THEN
    v_title := v_game;
    v_body := 'Your partner has joined. Open Attune to play.';
  ELSE
    v_title := v_game;
    v_body := 'Your game has finished. Open Attune to see it.';
  END IF;

  INSERT INTO public.scheduled_notifications (
    user_id, notification_type, scheduled_for, status, metadata
  ) VALUES (
    p_recipient,
    'immediate',
    CASE WHEN p_kind = 'reminder' THEN now() ELSE now() + interval '60 seconds' END,
    'pending',
    jsonb_build_object(
      'type', 'game_turn',
      'kind', p_kind,
      'title', v_title,
      'body', v_body,
      'relationship_id', v_relationship_id,
      'session_id', p_session_id,
      'game_type', v_game_type
    )
  );
END;
$$;

-- The session's own moves: Join, Snakes and Ladders' roll, This or That's
-- next card, every game's end, and the cancel when a game is abandoned.
CREATE FUNCTION public.game_push_on_session_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
SET lock_timeout = '250ms'
AS $$
DECLARE
  v_actor uuid;
  v_other uuid;
BEGIN
  BEGIN
    v_actor := auth.uid();
    IF v_actor IS NOT NULL THEN
      PERFORM public.game_cancel_turn_push(NEW.id, v_actor);
    END IF;

    IF NEW.status = 'abandoned' AND OLD.status IS DISTINCT FROM 'abandoned' THEN
      -- a
      PERFORM public.game_cancel_turn_push(NEW.id, NULL);
    ELSIF v_actor IS NULL THEN
      -- No signed-in caller: nobody is told.
      NULL;
    ELSIF NEW.status = 'completed' AND OLD.status IS DISTINCT FROM 'completed' THEN
      -- b
      SELECT CASE WHEN r.user_a = v_actor THEN r.user_b
                  WHEN r.user_b = v_actor THEN r.user_a END
        INTO v_other
        FROM public.relationships r
       WHERE r.id = NEW.relationship_id;
      PERFORM public.game_queue_turn_push(NEW.id, v_other, 'ended');
    ELSIF OLD.status = 'invited' AND NEW.status = 'active'
          AND (NEW.current_turn_user_id IS NULL
               OR NEW.current_turn_user_id = NEW.initiator_id) THEN
      -- c
      PERFORM public.game_queue_turn_push(NEW.id, NEW.initiator_id, 'joined');
    ELSIF OLD.status = 'active' AND NEW.status = 'active'
          AND NEW.current_turn_user_id IS NOT NULL
          AND NEW.current_turn_user_id IS DISTINCT FROM OLD.current_turn_user_id THEN
      -- d
      PERFORM public.game_queue_turn_push(NEW.id, NEW.current_turn_user_id, 'turn');
    ELSIF OLD.status = 'active' AND NEW.status = 'active'
          AND NEW.game_type = 'this_or_that'
          AND NEW.current_round > OLD.current_round THEN
      -- e
      SELECT CASE WHEN r.user_a = v_actor THEN r.user_b
                  WHEN r.user_b = v_actor THEN r.user_a END
        INTO v_other
        FROM public.relationships r
       WHERE r.id = NEW.relationship_id;
      PERFORM public.game_queue_turn_push(NEW.id, v_other, 'turn');
    END IF;
    -- f: anything else queues nothing.
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'game_push_on_session_change: %', SQLERRM;
  END;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.game_cancel_turn_push(uuid, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.game_queue_turn_push(uuid, uuid, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.game_push_on_session_change() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS game_push_on_session_change ON public.game_sessions;
CREATE TRIGGER game_push_on_session_change
  AFTER UPDATE OF status, current_turn_user_id, current_round ON public.game_sessions
  FOR EACH ROW
  WHEN (OLD.status IS DISTINCT FROM NEW.status
     OR OLD.current_turn_user_id IS DISTINCT FROM NEW.current_turn_user_id
     OR OLD.current_round IS DISTINCT FROM NEW.current_round)
  EXECUTE FUNCTION public.game_push_on_session_change();
