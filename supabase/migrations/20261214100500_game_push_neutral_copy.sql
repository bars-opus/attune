-- Game pushes never name the game (owner, 2026-12-06). A lock screen is
-- seen by whoever holds the phone; "Truth or Dare: your turn" tells them
-- what the couple is doing. Same reason chat pushes say only "New message
-- in Attune" and Dating's are neutral. The game type stays in the push data
-- so the tap still opens the right game; in-app banners can name it.
--   turn / reminder: "Your move" / "A game is waiting for you."
--   joined:          "Game started" / "Your partner has joined. Open Attune to play."
--   ended:           "Game finished" / "Your game has finished. Open Attune to see it."
--   invite:          "A game is waiting" / "Open Attune to play."
--   Paint Ball done: "Game finished" (body unchanged)
-- Bodies otherwise restated exactly as live. Guard:
-- supabase/tests/game_push_neutral_contracts.sql.

CREATE OR REPLACE FUNCTION public.game_queue_turn_push(p_session_id uuid, p_recipient uuid, p_kind text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
 SET lock_timeout TO '250ms'
AS $function$
DECLARE
  v_actor uuid := auth.uid();
  v_game_type text;
  v_status text;
  v_relationship_id uuid;
  v_user_a uuid;
  v_user_b uuid;
  v_rel_status text;
  v_archived_at timestamptz;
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
  IF p_kind IN ('turn', 'reminder') THEN
    v_title := 'Your move';
    v_body := 'A game is waiting for you.';
  ELSIF p_kind = 'joined' THEN
    v_title := 'Game started';
    v_body := 'Your partner has joined. Open Attune to play.';
  ELSE
    v_title := 'Game finished';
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
$function$;

CREATE OR REPLACE FUNCTION public.notify_game_invite()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_recipient uuid;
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

  INSERT INTO public.scheduled_notifications (
    user_id, notification_type, scheduled_for, status, metadata,
    created_at, updated_at
  ) VALUES (
    v_recipient, 'immediate', now(), 'pending',
    jsonb_build_object(
      'title', 'A game is waiting',
      'body', 'Open Attune to play.',
      'type', 'game_invite',
      'relationship_id', NEW.relationship_id,
      'session_id', NEW.id,
      'game_type', NEW.game_type
    ), now(), now()
  );
  RETURN NEW;
END;
$function$;

CREATE OR REPLACE FUNCTION public.paint_ball_resolve_penalty(p_session_id uuid, p_outcome text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_user uuid := auth.uid();
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
  v_penalty public.paint_ball_penalties%ROWTYPE;
  v_remaining int;
  v_partner uuid;
BEGIN
  IF v_user IS NULL THEN
    RETURN public.paint_ball_error('UNAUTHORIZED');
  END IF;

  IF p_outcome IS NULL OR p_outcome NOT IN ('completed', 'declined') THEN
    RETURN public.paint_ball_error('INVALID_INPUT');
  END IF;

  SELECT * INTO v_session FROM public.game_sessions
  WHERE id = p_session_id AND game_type = 'paint_ball'
  FOR UPDATE;
  IF NOT FOUND THEN
    RETURN public.paint_ball_error('NOT_FOUND');
  END IF;

  SELECT * INTO v_rel FROM public.relationships
  WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a <> v_user AND v_rel.user_b <> v_user) THEN
    RETURN public.paint_ball_error('FORBIDDEN');
  END IF;

  SELECT * INTO v_penalty FROM public.paint_ball_penalties
  WHERE session_id = p_session_id AND user_id = v_user;

  -- Ownership is checked BEFORE the completed-session shortcut. A winner
  -- has no penalty of their own, and must be refused whether or not the
  -- game has since finished -- otherwise completing the session would
  -- quietly turn a forbidden call into a success.
  IF NOT FOUND THEN
    RETURN public.paint_ball_error('FORBIDDEN');
  END IF;

  IF v_session.status = 'completed' THEN
    RETURN jsonb_build_object('ok', true, 'existing', true);
  END IF;

  IF v_penalty.penalty_status <> 'pending' THEN
    RETURN jsonb_build_object('ok', true, 'existing', true);
  END IF;

  UPDATE public.paint_ball_penalties
  SET penalty_status = p_outcome, resolved_at = now()
  WHERE session_id = p_session_id AND user_id = v_user;

  SELECT count(*) INTO v_remaining
  FROM public.paint_ball_penalties
  WHERE session_id = p_session_id AND penalty_status = 'pending';

  IF v_remaining = 0 THEN
    UPDATE public.game_sessions
    SET penalty_status = p_outcome,
        status = 'completed',
        completed_at = now()
    WHERE id = p_session_id;

    -- Tell the other player the game is done. On a draw there is no
    -- winner to congratulate, so the copy must not imply one.
    v_partner := CASE WHEN v_rel.user_a = v_user THEN v_rel.user_b
                      ELSE v_rel.user_a END;

    INSERT INTO public.scheduled_notifications (
      user_id, notification_type, scheduled_for, status, metadata,
      source_key, created_at, updated_at
    )
    VALUES (
      v_partner,
      'immediate',
      now(),
      'pending',
      jsonb_build_object(
        'title', 'Game finished',
        'body', CASE
          WHEN v_session.winner_user_id IS NULL
            THEN 'You got each other. Tap to see how it ended.'
          ELSE 'Tap to see how it ended.'
        END,
        'route', '/paintBallHistory',
        'session_id', p_session_id
      ),
      'paint_ball_done:' || p_session_id::text || ':' || v_partner::text,
      now(),
      now()
    )
    ON CONFLICT (source_key) WHERE source_key IS NOT NULL DO NOTHING;
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'penalty_status', p_outcome,
    'session_completed', v_remaining = 0,
    'awaiting_partner_penalty', v_remaining > 0
  );
END;
$function$;
