-- Send location, phase 3: request location (spec 2026-12-11-send-location-design,
-- "Phase 3 — request location" and "Privacy and safety").
--
-- "Request location" sends a soft ask: a card in the chat ("Kofi would like
-- to know where you are", with Share my location for the one asked). No
-- declined, ignored, answered or seen state, and no reminders: not
-- answering looks the same as not seeing it.
--
--   * messages: a new media type 'location_request'. Its text is the fixed
--     words "Location request" (messages_payload_present needs text); never
--     a place. Set aside from the AI analysis at insert. Only
--     send_location_request writes one (messages_location_request_guard,
--     like messages_live_location_guard); its text never changes (no edit);
--     delete_message's clear is the one change allowed.
--   * No seen tick, ever: messages_location_request_no_receipt keeps
--     read_receipt_at NULL on a request whatever writes it
--     (mark_conversation_read included), and skips a tick-only write so
--     reading never touches the row. Delivery from the delivery path is
--     still recorded, as for any message: it says the phone got it, not
--     that anyone looked.
--   * location_requests: the ledger behind the hour and the private check.
--     One row per request (who asked whom, when); no place, ever. Readable
--     by no client (20270110101510). It outlives a deleted card, so
--     deleting a request never resets the hour, and rows older than two
--     days are dropped as new requests come in and by the minute job.
--   * send_location_request: an active, open couple space of the caller
--     only (a Dating chat's id is not one; a paused or ended couple is
--     refused). One request per sender per couple per hour: within the
--     hour it answers {status: 'too_soon', next_at} and writes nothing.
--   * location_requests_note: true when the CALLER was asked 3 or more
--     times in the last 24 hours in this couple. It takes no person: it
--     only ever answers about the caller as the one asked, so the person
--     asking cannot learn whether the note was shown (permanent constraint
--     3: safety notices go to the at-risk person only). Rule-based, never
--     AI. Reads only; nothing is written, nothing streams.
--   * export_chat_page: a request is a line with its time ("Asked where you
--     were" / "Asked where they were"), kind 'location_request'.
-- Push (previewBody: the neutral chat body), chat search and the
-- analyse-message backstop are handled in code.
BEGIN;
SET LOCAL lock_timeout = '5s';

-- 1. The card's media type.
ALTER TABLE public.messages DROP CONSTRAINT IF EXISTS messages_media_type_check;
ALTER TABLE public.messages ADD CONSTRAINT messages_media_type_check CHECK (
  media_type IS NULL OR media_type = ANY (ARRAY['image', 'audio', 'video', 'streak', 'game',
                                                'place', 'game_trail', 'appreciation',
                                                'pause', 'pause_reply', 'file', 'plan',
                                                'contact', 'live_location',
                                                'location_request'])
);

-- 2. The ledger. No place in it, ever.
CREATE TABLE IF NOT EXISTS public.location_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  relationship_id uuid NOT NULL REFERENCES public.relationships(id) ON DELETE CASCADE,
  sender_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  recipient_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  -- The card; kept when the card is deleted (the hour still counts).
  message_id uuid REFERENCES public.messages(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT location_requests_not_self CHECK (sender_id <> recipient_id)
);

CREATE INDEX IF NOT EXISTS location_requests_sender_recent
  ON public.location_requests (relationship_id, sender_id, created_at DESC);
CREATE INDEX IF NOT EXISTS location_requests_recipient_recent
  ON public.location_requests (relationship_id, recipient_id, created_at DESC);
CREATE INDEX IF NOT EXISTS location_requests_message
  ON public.location_requests (message_id) WHERE message_id IS NOT NULL;

-- RLS on with no policy: no client reads or writes a row.
ALTER TABLE public.location_requests ENABLE ROW LEVEL SECURITY;

-- 3. Only send_location_request writes a request card; its text never
--    changes while it stands.
CREATE OR REPLACE FUNCTION public.messages_location_request_guard()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_new boolean := coalesce(NEW.media_type, '') = 'location_request';
  v_old boolean;
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF v_new AND coalesce(current_setting('attune.send_location_request', true), '') <> 'on' THEN
      RAISE EXCEPTION 'location_request:server_only' USING ERRCODE = '42501';
    END IF;
    RETURN NEW;
  END IF;
  v_old := coalesce(OLD.media_type, '') = 'location_request';
  -- delete_message clears media_type with the tombstone: that is the one
  -- change of type allowed.
  IF v_new <> v_old AND NOT (v_old AND NEW.deleted_at IS NOT NULL) THEN
    RAISE EXCEPTION 'location_request:server_only' USING ERRCODE = '42501';
  END IF;
  IF v_old AND NEW.deleted_at IS NULL AND NEW.content IS DISTINCT FROM OLD.content THEN
    RAISE EXCEPTION 'location_request:immutable' USING ERRCODE = '42501';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS messages_location_request_guard ON public.messages;
CREATE TRIGGER messages_location_request_guard
BEFORE INSERT OR UPDATE OF media_type, content ON public.messages
FOR EACH ROW EXECUTE FUNCTION public.messages_location_request_guard();

-- 4. No seen tick on a request, whoever writes it. Fix pass (final review
--    M-5): a write that only ticks the request (mark_conversation_read's
--    `ticked` UPDATE, backfill_read_receipts, a direct write) is skipped
--    altogether (RETURN NULL): the row is not touched, so no realtime
--    UPDATE reaches the asker and delivered_at is not set at the moment of
--    reading. Any other change in the same write (a delete) goes through,
--    still without the tick. Named to sort before messages_touch_updated_at,
--    so a skipped write never reaches it.
CREATE OR REPLACE FUNCTION public.messages_location_request_no_receipt()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  NEW.read_receipt_at := OLD.read_receipt_at;
  NEW.delivered_at := OLD.delivered_at;
  IF NEW IS NOT DISTINCT FROM OLD THEN
    RETURN NULL;
  END IF;
  NEW.read_receipt_at := NULL;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS messages_location_request_no_receipt ON public.messages;
CREATE TRIGGER messages_location_request_no_receipt
BEFORE UPDATE OF read_receipt_at ON public.messages
FOR EACH ROW
WHEN (NEW.media_type = 'location_request' AND NEW.read_receipt_at IS NOT NULL)
EXECUTE FUNCTION public.messages_location_request_no_receipt();

-- 5. Send. Always the sender's own tap.
CREATE OR REPLACE FUNCTION public.send_location_request(p_relationship_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_recipient uuid;
  v_last timestamptz;
  v_message_id uuid;
BEGIN
  -- Entry gates (as post_place_update): only a complete account writes.
  IF v_user_id IS NOT NULL AND NOT private.account_ready(v_user_id) THEN
    RAISE EXCEPTION 'account_not_ready' USING ERRCODE = '42501';
  END IF;
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated' USING ERRCODE = '42501';
  END IF;

  -- An active, open couple space of the caller. A Dating chat is not one
  -- (its matches live elsewhere), so a request is never sent in Dating; a
  -- paused or ended couple is refused. FOR SHARE: a pause or end waits.
  SELECT CASE WHEN r.user_a = v_user_id THEN r.user_b ELSE r.user_a END
    INTO v_recipient
    FROM public.relationships r
   WHERE r.id = p_relationship_id
     AND v_user_id IN (r.user_a, r.user_b)
     AND r.status = 'active'
     AND r.chat_archived_at IS NULL
   FOR SHARE;
  IF NOT FOUND OR v_recipient IS NULL THEN
    RAISE EXCEPTION 'location_request:not_open' USING ERRCODE = '42501';
  END IF;

  -- One at a time per sender and couple, so two taps cannot both pass the
  -- hour.
  PERFORM pg_advisory_xact_lock(
    hashtextextended('location_request:' || p_relationship_id::text || ':' || v_user_id::text, 0));

  -- One request per sender per couple per hour. A deleted card still
  -- counts (the ledger keeps it).
  SELECT max(l.created_at) INTO v_last
    FROM public.location_requests l
   WHERE l.relationship_id = p_relationship_id
     AND l.sender_id = v_user_id
     AND l.created_at > now() - interval '1 hour';
  IF v_last IS NOT NULL THEN
    RETURN jsonb_build_object('status', 'too_soon',
                              'next_at', v_last + interval '1 hour');
  END IF;

  PERFORM set_config('attune.send_location_request', 'on', true);
  INSERT INTO public.messages (
    relationship_id, sender_id, client_message_id,
    content, media_type, source, message_analysis_skipped
  )
  VALUES (
    p_relationship_id, v_user_id, gen_random_uuid(),
    'Location request', 'location_request', 'native', true
  )
  RETURNING id INTO v_message_id;
  PERFORM set_config('attune.send_location_request', '', true);

  INSERT INTO public.location_requests (relationship_id, sender_id, recipient_id, message_id)
  VALUES (p_relationship_id, v_user_id, v_recipient, v_message_id);

  -- Kept no longer than the checks need (an hour, a day).
  DELETE FROM public.location_requests
   WHERE relationship_id = p_relationship_id
     AND created_at < now() - interval '2 days';

  RETURN jsonb_build_object('status', 'sent', 'message_id', v_message_id);
END;
$$;

-- 6. The private frequent-request check: only ever about the caller as the
--    one asked. False for anyone outside an open chat of the couple.
CREATE OR REPLACE FUNCTION public.location_requests_note(p_relationship_id uuid)
RETURNS boolean
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user_id uuid := auth.uid();
BEGIN
  IF v_user_id IS NULL
     OR NOT public.relationship_chat_open_for(p_relationship_id, v_user_id) THEN
    RETURN false;
  END IF;
  RETURN (
    SELECT count(*) >= 3
      FROM public.location_requests l
     WHERE l.relationship_id = p_relationship_id
       AND l.recipient_id = v_user_id
       AND l.created_at > now() - interval '24 hours'
  );
END;
$$;

-- Fix pass (final review M-9): the minute job (live-location-expiry) also
-- drops request ledger rows older than two days, so who-asked-whom-when
-- never outlives the checks that need it (an hour, a day) when no new
-- request comes in. Restated from 20270110101400 with the one DELETE added.
CREATE OR REPLACE FUNCTION private.end_expired_live_locations()
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_count integer;
BEGIN
  UPDATE public.live_location_shares
     SET ended_at = ends_at,
         latitude = NULL, longitude = NULL, accuracy_m = NULL, point_at = NULL,
         updated_at = now()
   WHERE ended_at IS NULL AND ends_at <= now();
  GET DIAGNOSTICS v_count = ROW_COUNT;
  DELETE FROM public.location_requests
   WHERE created_at < now() - interval '2 days';
  RETURN v_count;
END;
$$;

REVOKE ALL ON FUNCTION private.end_expired_live_locations() FROM PUBLIC, anon, authenticated;

-- 7. Download my data: a request is a line with its time. Restated from
--    20270110101400 with the location_request kind and its line.
CREATE OR REPLACE FUNCTION public.export_chat_page(p_user_id uuid, p_relationship_id uuid, p_after_at timestamp with time zone, p_after_id uuid, p_limit integer)
 RETURNS TABLE(rows jsonb, last_at timestamp with time zone, last_id uuid)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  WITH page AS (
    SELECT m.* FROM public.messages m
    WHERE m.relationship_id = p_relationship_id
      AND p_user_id IN (SELECT unnest(ARRAY[r.user_a, r.user_b]) FROM public.relationships r WHERE r.id = p_relationship_id)
      AND NOT m.is_system_notice
      AND coalesce(m.media_type, '') <> 'streak'
      AND (p_after_at IS NULL OR (m.created_at, m.id) > (p_after_at, p_after_id))
    ORDER BY m.created_at, m.id
    LIMIT least(greatest(p_limit, 1), 5000)
  )
  SELECT
    coalesce(jsonb_agg(jsonb_build_object(
      'ref', left(md5(p.id::text), 12),
      'from', public.export_who(p_user_id, p.sender_id),
      'at', p.created_at,
      -- A live card's text is fixed words; its times are under 'live'.
      -- A location request (20270110101500) is a line, from the reader's
      -- side; its time is 'at'.
      'text', CASE WHEN p.deleted_at IS NULL AND coalesce(p.media_type, '') = 'location_request'
                    THEN CASE WHEN p.sender_id = p_user_id THEN 'Asked where they were'
                              ELSE 'Asked where you were' END
                   WHEN p.deleted_at IS NULL AND NOT p.is_view_once
                    AND coalesce(p.media_type, '') <> 'live_location' THEN p.content END,
      -- A quote only while the quoted message still exists and is not
      -- view-once (re-review M7).
      'quoted', CASE WHEN p.deleted_at IS NULL AND q.id IS NOT NULL AND NOT q.is_view_once THEN p.quoted_text END,
      'reply_to', CASE WHEN p.reply_to_message_id IS NOT NULL THEN left(md5(p.reply_to_message_id::text), 12) END,
      'media', CASE WHEN p.deleted_at IS NULL AND NOT p.is_view_once
                     AND p.media_type IN ('image', 'audio', 'video', 'file') THEN p.media_type END,
      'media_file', CASE WHEN p.deleted_at IS NULL AND NOT p.is_view_once AND p.media_url IS NOT NULL
                     AND p.media_type IN ('image', 'audio', 'video', 'file')
                     THEN 'media/' || public.export_file_name('chat', p.media_url) END,
      -- A shared file keeps the name it was sent with (20270110100600).
      'file_name', CASE WHEN p.deleted_at IS NULL AND p.media_type = 'file' THEN p.file_name END,
      -- A shared contact (20270110100800): name, role, phones, emails.
      'contact', CASE WHEN p.deleted_at IS NULL AND NOT p.is_view_once AND p.media_type = 'contact' THEN p.contact_card END,
      -- A shared plan's title (20270110101200); its text is the caption.
      'plan_title', CASE WHEN p.deleted_at IS NULL AND p.media_type = 'plan' THEN p.plan_card ->> 'title' END,
      -- A live share (20270110101400): when it started and ended, never a
      -- point. Still live: no end yet.
      'live', CASE WHEN p.deleted_at IS NULL AND p.media_type = 'live_location' AND l.id IS NOT NULL
                   THEN jsonb_build_object(
                     'started_at', l.started_at,
                     'ended_at', coalesce(l.ended_at, CASE WHEN l.ends_at <= now() THEN l.ends_at END)) END,
      'view_once', CASE WHEN p.is_view_once THEN true END,
      'edited_at', p.edited_at,
      'deleted', CASE WHEN p.deleted_at IS NOT NULL THEN true END,
      'source', p.source,
      'from_attune_assist', CASE WHEN p.message_origin = 'attune_assist' THEN true END,
      -- Spec 7 (B1; review I6): an "I noticed…" note; Spec 8 (sync audit
      -- M-2): a pause and its fixed reply.
      'kind', CASE p.media_type WHEN 'appreciation' THEN 'i_noticed'
                                WHEN 'pause' THEN 'pause'
                                WHEN 'pause_reply' THEN 'pause_reply'
                                -- A plan shared in the chat (20270110100700);
                                -- its title is plan_title, its text the
                                -- caption (20270110101200).
                                WHEN 'plan' THEN 'plan'
                                -- A contact shared in the chat
                                -- (20270110100800); its text is the name.
                                WHEN 'contact' THEN 'contact'
                                -- A live share (20270110101400).
                                WHEN 'live_location' THEN 'live_location'
                                -- A location request (20270110101500).
                                WHEN 'location_request' THEN 'location_request' END
    ) ORDER BY p.created_at, p.id), '[]'::jsonb),
    max(p.created_at),
    (array_agg(p.id ORDER BY p.created_at DESC, p.id DESC))[1]
  FROM page p
  LEFT JOIN public.messages q ON q.id = p.reply_to_message_id
  LEFT JOIN public.live_location_shares l ON l.message_id = p.id;
$function$;

COMMIT;
