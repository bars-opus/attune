-- Send location, phase 2: live location (spec 2026-12-11-send-location-design,
-- "Phase 2 — live location" and "Privacy and safety").
--
-- A person shares where they are, live, for 15 minutes, 1 hour or 8 hours,
-- never open-ended. Exact position (emergency use). No history: one row per
-- live share, holding only the latest point; the point is deleted the moment
-- the share ends. The partner never sees a trail.
--
--   * messages: a new media type 'live_location', the card in the chat. Its
--     text is the fixed words "Live location" (messages_payload_present
--     needs text, and it gives any older client something real to show);
--     never a place or a number. It is set aside from the AI analysis at
--     insert. Only start_live_location writes one
--     (messages_live_location_guard, like messages_pause_guard), and its
--     text cannot be rewritten while it stands.
--   * live_location_shares: the share. Points are never client-readable from
--     the table (column grants, 20270110101410); members read the times
--     through RLS (relationship_chat_open, like messages) so realtime can
--     signal a change, and read the point through get_live_location, which
--     shows it only while the share is live.
--   * start_live_location: an active couple space of the caller only (a
--     Dating chat's id is not one; the server refuses it), the three
--     durations only, a point required. A newer share by the same sender in
--     the same space ends the older one.
--   * update_live_location: the sender only, only while live and the space
--     active; a point within 5 seconds of the last one is refused
--     ('too_soon', coalesced) so a phone cannot stream a trail.
--   * stop_live_location (the sender's Stop), stop_my_live_locations
--     (sign-out, quick exit, location turned off on the phone).
--   * Ending, everywhere: time up (private.end_expired_live_locations, every
--     minute by pg_cron, and on any read or update past the end, so a dead
--     phone cannot leave a point alive); the card deleted; the couple paused,
--     ended or archived (which account deletion does through
--     relationship_end_internal). The cascade covers a hard delete of the
--     message, the couple or the account.
--   * export_chat_page: a live share is its start and end times, never a
--     point (kind 'live_location', key 'live').
--   * Fix to phase 1 (20270110101300): messages_place_point_on_delete now
--     fires on OLD.media_type, because delete_message clears media_type in
--     the same update (a place deleted in the app kept its point).
-- Push (previewBody "Started sharing live location"), chat search and the
-- analyse-message backstop are handled in code.
BEGIN;
SET LOCAL lock_timeout = '5s';

-- 1. The card's media type.
ALTER TABLE public.messages DROP CONSTRAINT IF EXISTS messages_media_type_check;
ALTER TABLE public.messages ADD CONSTRAINT messages_media_type_check CHECK (
  media_type IS NULL OR media_type = ANY (ARRAY['image', 'audio', 'video', 'streak', 'game',
                                                'place', 'game_trail', 'appreciation',
                                                'pause', 'pause_reply', 'file', 'plan',
                                                'contact', 'live_location'])
);

-- 2. The share: one row, one point at most, none once ended.
CREATE TABLE IF NOT EXISTS public.live_location_shares (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  relationship_id uuid NOT NULL REFERENCES public.relationships(id) ON DELETE CASCADE,
  sender_id uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  message_id uuid NOT NULL UNIQUE REFERENCES public.messages(id) ON DELETE CASCADE,
  started_at timestamptz NOT NULL DEFAULT now(),
  ends_at timestamptz NOT NULL,
  ended_at timestamptz,
  latitude numeric(9,6),
  longitude numeric(9,6),
  accuracy_m real,
  point_at timestamptz,
  updated_at timestamptz NOT NULL DEFAULT now(),
  -- Fix pass (final review I-3): sha256 of the one-time stop token the start
  -- hands the sender's phone, so a stop that could not reach the server
  -- (offline Stop, quick exit, sign-out) can be retried later, signed out
  -- too (stop_live_location_with_token). No client reads it (column grants).
  stop_token_hash bytea,
  -- Never open-ended: 8 hours at most (the RPC allows 15 min, 1 h, 8 h).
  CONSTRAINT live_location_shares_window
    CHECK (ends_at > started_at AND ends_at <= started_at + interval '8 hours'),
  CONSTRAINT live_location_shares_coord_range
    CHECK ((latitude IS NULL OR latitude BETWEEN -90 AND 90)
           AND (longitude IS NULL OR longitude BETWEEN -180 AND 180)),
  CONSTRAINT live_location_shares_point_whole
    CHECK ((latitude IS NULL) = (longitude IS NULL) AND (latitude IS NULL) = (point_at IS NULL)),
  CONSTRAINT live_location_shares_accuracy
    CHECK (accuracy_m IS NULL OR (accuracy_m >= 0 AND accuracy_m <= 100000)),
  -- No history: an ended share keeps its times, never a point.
  CONSTRAINT live_location_shares_no_point_once_ended
    CHECK (ended_at IS NULL OR (latitude IS NULL AND longitude IS NULL
                                AND accuracy_m IS NULL AND point_at IS NULL))
);

-- One live share per sender per couple.
CREATE UNIQUE INDEX IF NOT EXISTS live_location_shares_one_live
  ON public.live_location_shares (relationship_id, sender_id) WHERE ended_at IS NULL;
-- The expiry job's scan.
CREATE INDEX IF NOT EXISTS live_location_shares_open_ends
  ON public.live_location_shares (ends_at) WHERE ended_at IS NULL;
CREATE INDEX IF NOT EXISTS live_location_shares_sender_open
  ON public.live_location_shares (sender_id) WHERE ended_at IS NULL;

ALTER TABLE public.live_location_shares ENABLE ROW LEVEL SECURITY;

-- Members of an open chat read a share's times (never its point: column
-- grants), like messages_select_members. No client policy writes.
DROP POLICY IF EXISTS live_location_shares_members_read ON public.live_location_shares;
CREATE POLICY live_location_shares_members_read ON public.live_location_shares
  FOR SELECT TO authenticated
  USING (public.relationship_chat_open(relationship_id));

-- Realtime: the partner's card and the sender's banner hear a change and
-- read again through get_live_location / my_live_location.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime')
     AND NOT EXISTS (SELECT 1 FROM pg_publication_tables
                      WHERE pubname = 'supabase_realtime' AND schemaname = 'public'
                        AND tablename = 'live_location_shares') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.live_location_shares;
  END IF;
END $$;

-- 3. Only start_live_location writes a live card; its text never changes
--    while it stands (edit_message would part it from the share).
CREATE OR REPLACE FUNCTION public.messages_live_location_guard()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_new boolean := coalesce(NEW.media_type, '') = 'live_location';
  v_old boolean;
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF v_new AND coalesce(current_setting('attune.send_live_location', true), '') <> 'on' THEN
      RAISE EXCEPTION 'live_location:server_only' USING ERRCODE = '42501';
    END IF;
    RETURN NEW;
  END IF;
  v_old := coalesce(OLD.media_type, '') = 'live_location';
  -- delete_message clears media_type with the tombstone: that is the one
  -- change of type allowed.
  IF v_new <> v_old AND NOT (v_old AND NEW.deleted_at IS NOT NULL) THEN
    RAISE EXCEPTION 'live_location:server_only' USING ERRCODE = '42501';
  END IF;
  IF v_old AND NEW.deleted_at IS NULL AND NEW.content IS DISTINCT FROM OLD.content THEN
    RAISE EXCEPTION 'live_location:immutable' USING ERRCODE = '42501';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS messages_live_location_guard ON public.messages;
CREATE TRIGGER messages_live_location_guard
BEFORE INSERT OR UPDATE OF media_type, content ON public.messages
FOR EACH ROW EXECUTE FUNCTION public.messages_live_location_guard();

-- 4. The card deleted: the share ends and its point goes. OLD.media_type:
--    delete_message clears media_type in the same update.
CREATE OR REPLACE FUNCTION public.messages_live_location_on_delete()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  UPDATE public.live_location_shares
     SET ended_at = least(now(), ends_at),
         latitude = NULL, longitude = NULL, accuracy_m = NULL, point_at = NULL,
         updated_at = now()
   WHERE message_id = NEW.id AND ended_at IS NULL;
  RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS messages_live_location_on_delete ON public.messages;
CREATE TRIGGER messages_live_location_on_delete
AFTER UPDATE OF deleted_at ON public.messages
FOR EACH ROW
WHEN (OLD.media_type = 'live_location' AND NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL)
EXECUTE FUNCTION public.messages_live_location_on_delete();

-- Phase 1's place trigger (20270110101300) had the same gap: it tested
-- NEW.media_type, which delete_message has already cleared, so deleting a
-- place through the app kept its point. Recreated on OLD.media_type, and
-- the points of place messages already deleted that way are removed.
DROP TRIGGER IF EXISTS messages_place_point_on_delete ON public.messages;
CREATE TRIGGER messages_place_point_on_delete
AFTER UPDATE OF deleted_at ON public.messages
FOR EACH ROW
WHEN (OLD.media_type = 'place' AND NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL)
EXECUTE FUNCTION public.messages_place_point_on_delete();

DELETE FROM public.place_updates pu
 USING public.messages m
 WHERE pu.message_id = m.id
   AND m.deleted_at IS NOT NULL;

-- 5. The couple paused, ended or its chat archived: every live share in it
--    ends (both people's), points gone. Account deletion ends the couple
--    first (prepare_account_deletion -> relationship_end_internal).
CREATE OR REPLACE FUNCTION public.end_live_locations_on_relationship_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NEW.status = 'active' AND NEW.chat_archived_at IS NULL THEN
    RETURN NULL;
  END IF;
  UPDATE public.live_location_shares
     SET ended_at = least(now(), ends_at),
         latitude = NULL, longitude = NULL, accuracy_m = NULL, point_at = NULL,
         updated_at = now()
   WHERE relationship_id = NEW.id AND ended_at IS NULL;
  RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS end_live_locations_on_relationship_change ON public.relationships;
CREATE TRIGGER end_live_locations_on_relationship_change
AFTER UPDATE OF status, chat_archived_at ON public.relationships
FOR EACH ROW
WHEN (OLD.status IS DISTINCT FROM NEW.status
      OR OLD.chat_archived_at IS DISTINCT FROM NEW.chat_archived_at)
EXECUTE FUNCTION public.end_live_locations_on_relationship_change();

-- 6. Time up, enforced by the server: every minute, and on any read or
--    update past the end. An expired share reads as ended at its end time.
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
  RETURN v_count;
END;
$$;

-- The one shape both reads return. The point only while live.
CREATE OR REPLACE FUNCTION private.live_location_json(s public.live_location_shares)
RETURNS jsonb
LANGUAGE sql
IMMUTABLE
SET search_path = ''
AS $$
  SELECT jsonb_build_object(
    'share_id', s.id,
    'message_id', s.message_id,
    'relationship_id', s.relationship_id,
    'sender_id', s.sender_id,
    'started_at', s.started_at,
    'ends_at', s.ends_at,
    'ended_at', s.ended_at,
    'latitude', CASE WHEN s.ended_at IS NULL THEN s.latitude END,
    'longitude', CASE WHEN s.ended_at IS NULL THEN s.longitude END,
    'accuracy_m', CASE WHEN s.ended_at IS NULL THEN s.accuracy_m END,
    'point_at', CASE WHEN s.ended_at IS NULL THEN s.point_at END
  );
$$;

-- Ends one share if its time is up or its couple is no longer an active,
-- open space. Returns the row as it now stands.
CREATE OR REPLACE FUNCTION private.settle_live_location(p_share_id uuid)
RETURNS public.live_location_shares
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v public.live_location_shares;
BEGIN
  UPDATE public.live_location_shares s
     SET ended_at = least(now(), s.ends_at),
         latitude = NULL, longitude = NULL, accuracy_m = NULL, point_at = NULL,
         updated_at = now()
   WHERE s.id = p_share_id
     AND s.ended_at IS NULL
     AND (s.ends_at <= now()
          OR NOT EXISTS (SELECT 1 FROM public.relationships r
                          WHERE r.id = s.relationship_id
                            AND r.status = 'active'
                            AND r.chat_archived_at IS NULL
                            AND s.sender_id IN (r.user_a, r.user_b)));
  SELECT * INTO v FROM public.live_location_shares WHERE id = p_share_id;
  RETURN v;
END;
$$;

-- 7. Start. Always the sender's own tap; nothing here runs on its own.
CREATE OR REPLACE FUNCTION public.start_live_location(
  p_relationship_id uuid,
  p_minutes integer,
  p_latitude double precision,
  p_longitude double precision,
  p_accuracy_m double precision DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_message_id uuid;
  v_share public.live_location_shares;
  -- Two random uuids (244 random bits); returned once, only its hash kept.
  v_token text := replace(gen_random_uuid()::text, '-', '')
                  || replace(gen_random_uuid()::text, '-', '');
BEGIN
  -- Entry gates (as post_place_update): only a complete account writes.
  IF v_user_id IS NOT NULL AND NOT private.account_ready(v_user_id) THEN
    RAISE EXCEPTION 'account_not_ready' USING ERRCODE = '42501';
  END IF;
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated' USING ERRCODE = '42501';
  END IF;
  -- 15 minutes, 1 hour or 8 hours. Never open-ended.
  IF p_minutes IS NULL OR p_minutes NOT IN (15, 60, 480) THEN
    RAISE EXCEPTION 'live_location:bad_duration' USING ERRCODE = '22023';
  END IF;
  IF p_latitude IS NULL OR p_longitude IS NULL
     OR p_latitude NOT BETWEEN -90 AND 90 OR p_longitude NOT BETWEEN -180 AND 180
     OR (p_accuracy_m IS NOT NULL AND (p_accuracy_m < 0 OR p_accuracy_m > 100000)) THEN
    RAISE EXCEPTION 'live_location:bad_point' USING ERRCODE = '22023';
  END IF;

  -- An active, open couple space of the caller. A Dating chat is not one
  -- (its matches live elsewhere), so live location is never in Dating.
  -- FOR SHARE: a pause or end waits for this start, then its trigger ends it.
  PERFORM 1 FROM public.relationships r
   WHERE r.id = p_relationship_id
     AND v_user_id IN (r.user_a, r.user_b)
     AND r.status = 'active'
     AND r.chat_archived_at IS NULL
   FOR SHARE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'live_location:not_open' USING ERRCODE = '42501';
  END IF;

  -- One live share per sender per couple: a new one ends the old.
  UPDATE public.live_location_shares
     SET ended_at = least(now(), ends_at),
         latitude = NULL, longitude = NULL, accuracy_m = NULL, point_at = NULL,
         updated_at = now()
   WHERE relationship_id = p_relationship_id
     AND sender_id = v_user_id
     AND ended_at IS NULL;

  PERFORM set_config('attune.send_live_location', 'on', true);
  INSERT INTO public.messages (
    relationship_id, sender_id, client_message_id,
    content, media_type, source, message_analysis_skipped
  )
  VALUES (
    p_relationship_id, v_user_id, gen_random_uuid(),
    'Live location', 'live_location', 'native', true
  )
  RETURNING id INTO v_message_id;
  PERFORM set_config('attune.send_live_location', '', true);

  INSERT INTO public.live_location_shares (
    relationship_id, sender_id, message_id, started_at, ends_at,
    latitude, longitude, accuracy_m, point_at, stop_token_hash
  )
  VALUES (
    p_relationship_id, v_user_id, v_message_id, now(),
    now() + make_interval(mins => p_minutes),
    round(p_latitude::numeric, 6), round(p_longitude::numeric, 6),
    p_accuracy_m, now(), sha256(convert_to(v_token, 'UTF8'))
  )
  RETURNING * INTO v_share;

  -- The stop token only here, to the sender's own phone (never in a read).
  RETURN private.live_location_json(v_share)
         || jsonb_build_object('stop_token', v_token);
END;
$$;

-- 8. A new point: the sender only, while live, never within 5 seconds of the
--    last. Returns 'ok', 'too_soon' or 'ended' (the phone stops on 'ended').
CREATE OR REPLACE FUNCTION public.update_live_location(
  p_share_id uuid,
  p_latitude double precision,
  p_longitude double precision,
  p_accuracy_m double precision DEFAULT NULL
)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_share public.live_location_shares;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated' USING ERRCODE = '42501';
  END IF;
  SELECT * INTO v_share FROM public.live_location_shares
   WHERE id = p_share_id FOR UPDATE;
  IF NOT FOUND OR v_share.sender_id IS DISTINCT FROM v_user_id THEN
    RAISE EXCEPTION 'live_location:not_yours' USING ERRCODE = '42501';
  END IF;
  IF v_share.ended_at IS NOT NULL THEN
    RETURN 'ended';
  END IF;
  v_share := private.settle_live_location(p_share_id);
  IF v_share.ended_at IS NOT NULL THEN
    RETURN 'ended';
  END IF;
  IF p_latitude IS NULL OR p_longitude IS NULL
     OR p_latitude NOT BETWEEN -90 AND 90 OR p_longitude NOT BETWEEN -180 AND 180
     OR (p_accuracy_m IS NOT NULL AND (p_accuracy_m < 0 OR p_accuracy_m > 100000)) THEN
    RAISE EXCEPTION 'live_location:bad_point' USING ERRCODE = '22023';
  END IF;
  -- Coalesced: a phone cannot stream points faster than every 5 seconds.
  IF v_share.point_at IS NOT NULL AND v_share.point_at > now() - interval '5 seconds' THEN
    RETURN 'too_soon';
  END IF;
  UPDATE public.live_location_shares
     SET latitude = round(p_latitude::numeric, 6),
         longitude = round(p_longitude::numeric, 6),
         accuracy_m = p_accuracy_m,
         point_at = now(),
         updated_at = now()
   WHERE id = p_share_id;
  RETURN 'ok';
END;
$$;

-- 9. Stop: the sender's own, at any time, whatever the couple's state.
--    True when this call ended it.
CREATE OR REPLACE FUNCTION public.stop_live_location(p_share_id uuid)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_sender uuid;
  v_count integer;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated' USING ERRCODE = '42501';
  END IF;
  SELECT sender_id INTO v_sender FROM public.live_location_shares WHERE id = p_share_id;
  IF NOT FOUND OR v_sender IS DISTINCT FROM v_user_id THEN
    RAISE EXCEPTION 'live_location:not_yours' USING ERRCODE = '42501';
  END IF;
  UPDATE public.live_location_shares
     SET ended_at = least(now(), ends_at),
         latitude = NULL, longitude = NULL, accuracy_m = NULL, point_at = NULL,
         updated_at = now()
   WHERE id = p_share_id AND ended_at IS NULL;
  GET DIAGNOSTICS v_count = ROW_COUNT;
  RETURN v_count > 0;
END;
$$;

-- Fix pass (final review I-3): the retry of a stop that never reached the
-- server. Whoever holds the share's stop token (only the phone that started
-- it was ever given it) ends that one share, signed in or not: a quick
-- exit or sign-out made offline is still honoured when the phone is next
-- online, whoever is signed in then. True when this call ended it; a
-- repeat, a wrong token or an unknown share is simply false.
CREATE OR REPLACE FUNCTION public.stop_live_location_with_token(p_share_id uuid, p_token text)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_count integer;
BEGIN
  IF p_share_id IS NULL OR p_token IS NULL OR length(p_token) < 32 OR length(p_token) > 128 THEN
    RETURN false;
  END IF;
  UPDATE public.live_location_shares
     SET ended_at = least(now(), ends_at),
         latitude = NULL, longitude = NULL, accuracy_m = NULL, point_at = NULL,
         updated_at = now()
   WHERE id = p_share_id
     AND ended_at IS NULL
     AND stop_token_hash = sha256(convert_to(p_token, 'UTF8'));
  GET DIAGNOSTICS v_count = ROW_COUNT;
  RETURN v_count > 0;
END;
$$;

-- Every live share of the caller's, in every space: sign-out, quick exit,
-- location turned off. Never anyone else's. Returns how many it ended.
CREATE OR REPLACE FUNCTION public.stop_my_live_locations()
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_count integer;
BEGIN
  IF v_user_id IS NULL THEN
    RETURN 0;
  END IF;
  UPDATE public.live_location_shares
     SET ended_at = least(now(), ends_at),
         latitude = NULL, longitude = NULL, accuracy_m = NULL, point_at = NULL,
         updated_at = now()
   WHERE sender_id = v_user_id AND ended_at IS NULL;
  GET DIAGNOSTICS v_count = ROW_COUNT;
  RETURN v_count;
END;
$$;

-- 10. Reads. A member of an open chat reads a card's share; anyone else
--     reads nothing. Past its end (or its couple no longer active) it is
--     ended here and then, so a read never shows a point the server should
--     already have dropped.
CREATE OR REPLACE FUNCTION public.get_live_location(p_message_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_share public.live_location_shares;
BEGIN
  IF auth.uid() IS NULL THEN
    RETURN NULL;
  END IF;
  SELECT * INTO v_share FROM public.live_location_shares WHERE message_id = p_message_id;
  IF NOT FOUND OR NOT public.relationship_chat_open_for(v_share.relationship_id, auth.uid()) THEN
    RETURN NULL;
  END IF;
  IF v_share.ended_at IS NULL THEN
    v_share := private.settle_live_location(v_share.id);
  END IF;
  RETURN private.live_location_json(v_share);
END;
$$;

-- The caller's own live share in a space (the sender's banner), or null.
CREATE OR REPLACE FUNCTION public.my_live_location(p_relationship_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_share public.live_location_shares;
BEGIN
  IF auth.uid() IS NULL THEN
    RETURN NULL;
  END IF;
  SELECT * INTO v_share FROM public.live_location_shares
   WHERE relationship_id = p_relationship_id
     AND sender_id = auth.uid()
     AND ended_at IS NULL;
  IF NOT FOUND THEN
    RETURN NULL;
  END IF;
  v_share := private.settle_live_location(v_share.id);
  IF v_share.ended_at IS NOT NULL THEN
    RETURN NULL;
  END IF;
  RETURN private.live_location_json(v_share);
END;
$$;

-- 11. Download my data: a live share is when it started and ended, never a
--     point. Restated from 20270110101200 with the live_location kind, the
--     'live' key and the card's fixed text left out.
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
      'text', CASE WHEN p.deleted_at IS NULL AND NOT p.is_view_once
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
                                WHEN 'live_location' THEN 'live_location' END
    ) ORDER BY p.created_at, p.id), '[]'::jsonb),
    max(p.created_at),
    (array_agg(p.id ORDER BY p.created_at DESC, p.id DESC))[1]
  FROM page p
  LEFT JOIN public.messages q ON q.id = p.reply_to_message_id
  LEFT JOIN public.live_location_shares l ON l.message_id = p.id;
$function$;

-- 12. The expiry job, every minute.
DO $$
BEGIN
  PERFORM cron.unschedule(jobid) FROM cron.job WHERE jobname = 'live-location-expiry';
END;
$$;
SELECT cron.schedule(
  'live-location-expiry',
  '* * * * *',
  $$ SELECT private.end_expired_live_locations(); $$
);

COMMIT;
