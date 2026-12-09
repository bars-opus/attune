-- Games inside the chat, review I-2 (docs/reviews/2026-12-06-games-in-chat-review.md).
--
-- WHAT WAS WRONG.
--   1. notify_game_invite queued "A game is waiting" with no push_enabled
--      check and no quiet-state check, so a person who switched pushes off,
--      or is in a quiet state, was still told. No later guard on
--      scheduled_notifications checks push_enabled.
--   2. A pending invitation push was never cancelled. game_cancel_turn_push
--      matches only 'game_turn'. An invitation held overnight by the quiet
--      guard still went out at 08:00 after the inviter had cancelled it, or
--      it had expired, and its tap landed on an ended invitation.
--
-- WHAT THIS CHANGES.
--   1. notify_game_invite returns early, as game_queue_turn_push does (its
--      step 5), when the recipient is quiet (user_is_quiet) or has a
--      notification_settings row with push_enabled = false. Its words, its
--      relationship checks and its trigger are unchanged.
--   2. game_push_on_session_change, on any transition out of 'invited'
--      (accepted, cancelled, declined, expired; with or without a signed-in
--      caller), cancels the session's pending 'game_invite' rows, the same
--      way game_cancel_turn_push cancels a turn row (status 'cancelled',
--      source_key NULL, last_error 'game_moved'). The session row is already
--      held by the UPDATE that fired the trigger, so the lock order (session,
--      then queue) is kept. Everything else in the function is restated
--      verbatim from 20261213100020.
--
-- NOT TOUCHED. game_cancel_turn_push and game_queue_turn_push; the push
-- copy (the lock-screen wording is the owner's decision, review M-11).

CREATE OR REPLACE FUNCTION public.notify_game_invite()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_recipient uuid;
  v_label text;
BEGIN
  IF NEW.status <> 'invited' THEN
    RETURN NEW;
  END IF;
  SELECT CASE WHEN r.user_a = NEW.initiator_id THEN r.user_b ELSE r.user_a END
    INTO v_recipient
    FROM public.relationships r
   WHERE r.id = NEW.relationship_id
     AND r.status = 'active'
     AND r.chat_archived_at IS NULL;
  IF v_recipient IS NULL THEN
    RETURN NEW;
  END IF;

  -- Review I-2: the same two rules as game_queue_turn_push (its step 5).
  IF public.user_is_quiet(v_recipient) THEN
    RETURN NEW;
  END IF;
  IF EXISTS (
    SELECT 1 FROM public.notification_settings ns
     WHERE ns.user_id = v_recipient AND ns.push_enabled = false
  ) THEN
    RETURN NEW;
  END IF;

  v_label := public.game_type_display_name(NEW.game_type);
  INSERT INTO public.scheduled_notifications (
    user_id, notification_type, scheduled_for, status, metadata,
    created_at, updated_at
  ) VALUES (
    v_recipient, 'immediate', now(), 'pending',
    jsonb_build_object(
      'title', 'A game is waiting',
      'body', v_label || U&' \2014 your turn to play.',
      'type', 'game_invite',
      'relationship_id', NEW.relationship_id,
      'session_id', NEW.id,
      'game_type', NEW.game_type
    ), now(), now()
  );
  RETURN NEW;
END;
$function$;

CREATE OR REPLACE FUNCTION public.game_push_on_session_change()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
 SET lock_timeout TO '250ms'
AS $function$
DECLARE
  v_actor uuid;
  v_other uuid;
BEGIN
  BEGIN
    -- Review I-2: an invitation that is no longer an invitation is not
    -- announced. Whoever moved it, and whether or not anyone is signed in
    -- (a sweep expiring it has no caller).
    IF OLD.status = 'invited' AND NEW.status IS DISTINCT FROM 'invited' THEN
      UPDATE public.scheduled_notifications
         SET status = 'cancelled', source_key = NULL, last_error = 'game_moved', updated_at = now()
       WHERE status = 'pending'
         AND metadata->>'type' = 'game_invite'
         AND metadata->>'session_id' = NEW.id::text;
    END IF;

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
$function$;
