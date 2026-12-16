-- Share a win also posts a bubble in the chat (owner 2026-12-16).
--
-- WHY. A win went only onto the calendar, and the partner saw it only as a
-- card in Together's agenda, so it could pass unseen. Now the same save
-- writes a 'win' message too: the sharer's, the title as its words.
--
-- WHAT THIS CHANGES.
--   messages_media_type_check: 'win' added. The list is restated from live
--     (last file 20270110101500_location_request.sql).
--   messages_win_guard (new): only share_a_win makes a 'win' message, as
--     messages_appreciation_guard does for a note, and its words are never
--     rewritten (edit_message would part them from the calendar's title).
--   share_a_win: RESTATED FROM LIVE (pg_get_functiondef on attune_spec3a,
--     last file 20261127100070); one INSERT added after the calendar row.
--     Not into an archived chat.
--   enqueue_message_downstream_work: RESTATED FROM LIVE (last file
--     20261214100010); 'win' joins 'game' and 'game_trail' in the types that
--     queue no "New message" push. A win never pushes (Spec 7, B2;
--     share_a_win_contracts). The counter and the safety outbox are
--     unchanged.
-- Grants are unchanged by CREATE OR REPLACE.

ALTER TABLE public.messages DROP CONSTRAINT IF EXISTS messages_media_type_check;
ALTER TABLE public.messages ADD CONSTRAINT messages_media_type_check CHECK (
  media_type IS NULL OR media_type = ANY (ARRAY[
    'image', 'audio', 'video', 'streak', 'game', 'place', 'game_trail',
    'appreciation', 'pause', 'pause_reply', 'file', 'plan', 'contact',
    'live_location', 'location_request', 'win'
  ])
);

CREATE OR REPLACE FUNCTION public.messages_win_guard()
RETURNS trigger LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
  -- A new win, a message turned into one, or a win's words rewritten (they
  -- are the calendar's title; edit_message would part the two). A delete
  -- clears media_type, so it passes.
  IF NEW.media_type = 'win'
     AND (TG_OP = 'INSERT' OR OLD.media_type IS DISTINCT FROM 'win'
          OR OLD.content IS DISTINCT FROM NEW.content)
     AND coalesce(current_setting('attune.share_a_win', true), '') <> 'on' THEN
    RAISE EXCEPTION 'win:server_only';
  END IF;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION public.messages_win_guard() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS messages_win_guard ON public.messages;
CREATE TRIGGER messages_win_guard
  BEFORE INSERT OR UPDATE OF media_type, content ON public.messages
  FOR EACH ROW EXECUTE FUNCTION public.messages_win_guard();

CREATE OR REPLACE FUNCTION public.share_a_win(p_relationship_id uuid, p_title text, p_note text DEFAULT NULL::text, p_occurred_on date DEFAULT NULL::date)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_title text := btrim(coalesce(p_title, ''));
  v_note text := nullif(btrim(coalesce(p_note, '')), '');
  v_today date;
  v_on date;
  v_id uuid;
BEGIN
  -- Entry gates 2026-11-27 (fix round): only a complete account writes
  -- (private.account_ready: users row, 18+ DOB, EULA >= 2, no open hold).
  -- The service role (no auth.uid()) is never gated.
  IF auth.uid() IS NOT NULL AND NOT private.account_ready(auth.uid()) THEN
    RAISE EXCEPTION 'account_not_ready' USING ERRCODE = '42501';
  END IF;
  IF NOT public.feature_flag_on('share_a_win') THEN RAISE EXCEPTION 'win:not_allowed'; END IF;
  IF v_uid IS NULL OR NOT public.relationship_active_for_me(p_relationship_id) THEN
    RAISE EXCEPTION 'win:not_allowed';
  END IF;
  -- The sharer's own day (review M6), a day either side allowed.
  v_today := (now() AT TIME ZONE coalesce(public.notification_recipient_tz(v_uid), 'UTC'))::date;
  v_on := coalesce(p_occurred_on, v_today);
  IF char_length(v_title) = 0 OR char_length(v_title) > 80
     OR char_length(coalesce(v_note, '')) > 300
     OR v_on NOT BETWEEN v_today - 1 AND v_today + 1 THEN
    RAISE EXCEPTION 'win:invalid';
  END IF;
  PERFORM set_config('attune.share_a_win', 'on', true);
  INSERT INTO public.timeline_events (relationship_id, logged_by, event_type, title, note, occurred_at,
                                      visibility, is_win)
  VALUES (p_relationship_id, v_uid, 'highlight', v_title, v_note, v_on, 'shared', true)
  RETURNING id INTO v_id;
  -- The bubble in the chat (owner 2026-12-16): the sharer's, the title as
  -- its words; kept out of analysis like a note (never a Pulse or AI
  -- input), and no push (enqueue_message_downstream_work skips 'win').
  -- Not into a closed chat: the calendar still keeps the win.
  IF NOT EXISTS (SELECT 1 FROM public.relationships r
                  WHERE r.id = p_relationship_id AND r.chat_archived_at IS NOT NULL) THEN
    INSERT INTO public.messages (relationship_id, sender_id, client_message_id, content,
                                 media_type, source, is_system_notice, message_analysis_skipped)
    VALUES (p_relationship_id, v_uid, gen_random_uuid(), v_title, 'win', 'native', false, true);
  END IF;
  PERFORM set_config('attune.share_a_win', 'off', true);
  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.enqueue_message_downstream_work()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $$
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
     AND COALESCE(NEW.media_type, '') NOT IN ('game', 'game_trail', 'win') THEN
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
$$;
