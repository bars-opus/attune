-- Games inside the chat, review I-1 (docs/reviews/2026-12-06-games-in-chat-review.md).
--
-- WHAT WAS WRONG. enqueue_message_downstream_work (the AFTER INSERT trigger
-- on messages) queued a message_notification_outbox row for every native
-- insert. post_game_message (a card) and leave_game_trail (the trail a card
-- move leaves) insert native rows, so every invitation also sent "New
-- message in Attune" and an inbox entry, and every move that passed the
-- turn pushed the player who had just moved (the trail carries the card's
-- sender).
--
-- WHAT THIS CHANGES. One condition: no notification outbox row for
-- media_type 'game' or 'game_trail'. Restated from the live definition
-- (20261019100100 as swept by 20260951020000); nothing else moves. The
-- counter and the safety outbox stay as they were. Game invitations and
-- turns keep pushing through notify_game_invite and game_queue_turn_push.
-- The worker (process-chat-notification-outbox) also refuses the two media
-- types, for a row queued before this file.
CREATE OR REPLACE FUNCTION public.enqueue_message_downstream_work()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_relationship public.relationships%ROWTYPE;
  v_recipient_id uuid;
  v_notification_outbox_id uuid;
  v_supabase_url text;
  v_service_role_key text;
BEGIN
  SELECT * INTO v_relationship FROM public.relationships WHERE id = NEW.relationship_id;
  IF NOT FOUND THEN RETURN NEW; END IF;
  -- W1a #9: the per-message count lives off the published relationships row.
  INSERT INTO public.relationship_message_counters (relationship_id, message_count)
  VALUES (NEW.relationship_id, 1)
  ON CONFLICT (relationship_id) DO UPDATE
    SET message_count = public.relationship_message_counters.message_count + 1,
        updated_at = now();
  INSERT INTO public.message_safety_outbox (message_id, relationship_id, source_event_key)
  VALUES (NEW.id, NEW.relationship_id, NULL) ON CONFLICT (message_id) DO NOTHING;

  -- Games review I-1 (20261214100000): a game card and the trail a move
  -- leaves are not things anyone said. The games push through their own
  -- rows (notify_game_invite, game_queue_turn_push); an ordinary "New
  -- message" push here doubled them, and a trail's push went to the player
  -- who had just moved. The counter and the safety outbox above are kept.
  IF NEW.source = 'native'
     AND COALESCE(NEW.media_type, '') NOT IN ('game', 'game_trail') THEN
    v_recipient_id := CASE
      WHEN v_relationship.user_a = NEW.sender_id THEN v_relationship.user_b
      WHEN v_relationship.user_b = NEW.sender_id THEN v_relationship.user_a
      ELSE NULL END;
    IF v_recipient_id IS NOT NULL THEN
      INSERT INTO public.message_notification_outbox (
        message_id, relationship_id, recipient_id, sender_id
      ) VALUES (NEW.id, NEW.relationship_id, v_recipient_id, NEW.sender_id)
      ON CONFLICT (recipient_id, message_id, notification_type) DO NOTHING
      RETURNING id INTO v_notification_outbox_id;
    END IF;
  END IF;

  v_supabase_url := public.app_setting('supabase_url');
  v_service_role_key := public.app_setting('service_role_key');
  IF v_supabase_url IS NOT NULL AND v_service_role_key IS NOT NULL THEN
    BEGIN
      PERFORM net.http_post(
        url := v_supabase_url || '/functions/v1/process-chat-safety-outbox',
        headers := jsonb_build_object('Content-Type','application/json','Authorization','Bearer '||v_service_role_key,'apikey',v_service_role_key),
        body := jsonb_build_object('message_id', NEW.id));
      IF v_notification_outbox_id IS NOT NULL THEN
        PERFORM net.http_post(
          url := v_supabase_url || '/functions/v1/process-chat-notification-outbox',
          headers := jsonb_build_object('Content-Type','application/json','Authorization','Bearer '||v_service_role_key,'apikey',v_service_role_key),
          body := jsonb_build_object('outbox_id', v_notification_outbox_id));
      END IF;
    EXCEPTION WHEN OTHERS THEN NULL;
    END;
  END IF;
  RETURN NEW;
END;
$function$;
