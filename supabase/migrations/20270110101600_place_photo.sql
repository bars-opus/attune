-- Send location, place photo (owner 2026-12-12): a photo added to a place
-- is sent IN the place message, not as a second bubble after it.
--   * post_place_update gains p_media_url / p_media_width / p_media_height
--     (all optional; the old 7-argument signature is dropped so there is
--     one function). Without a photo a place is sent exactly as before.
--   * validate_message_media_before_insert (restated from 20270110100600,
--     its last definition) accepts media_type 'place' with an IMAGE upload
--     intent: the sender's own, unused, unexpired, for this space, its
--     object present, the image ceiling (800KB) and mime. A place photo
--     names no separate thumbnail and is never view-once (review). Nothing
--     else about the trigger changes.
--   * Download my data: export_chat_page and export_media_manifest
--     (restated) include a place's photo, as an image.
--   Already covered for any message-media object, whatever the message
--   type: the image safety scan (private.media_scan_buckets), delete_message
--   queueing the object for deletion, and the abandoned-upload cleanup.

BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE OR REPLACE FUNCTION public.validate_message_media_before_insert()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_intent public.message_media_upload_intents%ROWTYPE;
  v_object storage.objects%ROWTYPE;
  v_size bigint;
  v_mime text;
  v_max_size bigint;
  v_thumb_intent public.message_media_upload_intents%ROWTYPE;
  v_thumb_object storage.objects%ROWTYPE;
  v_thumb_size bigint;
  v_thumb_mime text;
BEGIN
  IF NEW.media_url IS NULL THEN RETURN NEW; END IF;
  -- A place's photo (20270110101600) is an image upload like any other.
  IF NEW.media_type NOT IN ('image', 'audio', 'video', 'streak', 'file', 'place') THEN
    RAISE EXCEPTION 'Unsupported chat media type';
  END IF;

  SELECT * INTO v_intent
  FROM public.message_media_upload_intents intent
  WHERE intent.storage_key = NEW.media_url
    AND intent.relationship_id = NEW.relationship_id
    AND intent.requester_id = NEW.sender_id
    AND intent.media_type = CASE NEW.media_type WHEN 'place' THEN 'image' ELSE NEW.media_type END
    AND intent.used_at IS NULL
    AND intent.expires_at > now()
  FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Chat media upload intent is invalid or expired'; END IF;

  SELECT * INTO v_object FROM storage.objects o
  WHERE o.bucket_id = 'message-media' AND o.name = NEW.media_url;
  IF NOT FOUND THEN RAISE EXCEPTION 'Chat media object is missing'; END IF;
  v_size := COALESCE((v_object.metadata->>'size')::bigint, 0);
  v_mime := COALESCE(v_object.metadata->>'mimetype', v_object.metadata->>'contentType');

  v_max_size := CASE NEW.media_type
    WHEN 'audio' THEN 1258291   -- ~1.2MB
    WHEN 'video' THEN 26214400  -- 25MB
    -- A streak segment is up to 60s of 720p with audio. The parent row
    -- carries only the FIRST clip, so this is a per-clip ceiling, not a
    -- whole-streak one.
    WHEN 'streak' THEN 26214400 -- 25MB, same as video
    WHEN 'file' THEN 26214400   -- 25MB (owner 2026-12-11)
    ELSE 819200                 -- 800KB: an image, and a place's photo
  END;

  IF v_size <= 0 OR v_size > v_max_size OR v_mime IS DISTINCT FROM v_intent.mime_type THEN
    RAISE EXCEPTION 'Chat media object failed validation';
  END IF;

  UPDATE public.message_media_upload_intents SET used_at = now() WHERE id = v_intent.id;

  -- A place's photo (20270110101600, review 2026-12-12) is shown at its
  -- own small size: it never names a separate thumbnail (an unchecked key
  -- the storage read policy would then serve), and it is never view-once.
  IF NEW.media_type = 'place' THEN
    IF NEW.media_thumbnail_url IS NOT NULL THEN
      RAISE EXCEPTION 'A place photo carries no thumbnail';
    END IF;
    NEW.is_view_once := false;
  END IF;

  -- A file's size is the stored object's, never the client's word; its
  -- name is required (the bubble and the export show it). Any other type
  -- carries neither.
  IF NEW.media_type = 'file' THEN
    IF NEW.file_name IS NULL THEN
      RAISE EXCEPTION 'A shared file needs its name';
    END IF;
    NEW.file_size_bytes := v_size;
  ELSE
    NEW.file_name := NULL;
    NEW.file_size_bytes := NULL;
  END IF;

  -- Video-only: the client writes media_thumbnail_url directly (no async
  -- worker involved), so it must be independently validated against its
  -- own consumed intent, the same way the main object is above.
  IF NEW.media_type = 'video' AND NEW.media_thumbnail_url IS NOT NULL THEN
    SELECT * INTO v_thumb_intent
    FROM public.message_media_upload_intents intent
    WHERE intent.storage_key = NEW.media_thumbnail_url
      AND intent.relationship_id = NEW.relationship_id
      AND intent.requester_id = NEW.sender_id
      AND intent.media_type = 'image'
      AND intent.used_at IS NULL
      AND intent.expires_at > now()
    FOR UPDATE;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'Chat media thumbnail upload intent is invalid or expired';
    END IF;

    SELECT * INTO v_thumb_object FROM storage.objects o
    WHERE o.bucket_id = 'message-media' AND o.name = NEW.media_thumbnail_url;
    IF NOT FOUND THEN RAISE EXCEPTION 'Chat media thumbnail object is missing'; END IF;
    v_thumb_size := COALESCE((v_thumb_object.metadata->>'size')::bigint, 0);
    v_thumb_mime := COALESCE(v_thumb_object.metadata->>'mimetype', v_thumb_object.metadata->>'contentType');

    IF v_thumb_size <= 0 OR v_thumb_size > 819200 OR v_thumb_mime IS DISTINCT FROM v_thumb_intent.mime_type THEN
      RAISE EXCEPTION 'Chat media thumbnail object failed validation';
    END IF;

    UPDATE public.message_media_upload_intents SET used_at = now() WHERE id = v_thumb_intent.id;
  END IF;

  RETURN NEW;
END;


$$;

DROP FUNCTION IF EXISTS public.post_place_update(uuid, text, text, numeric, numeric, text, text);

CREATE OR REPLACE FUNCTION public.post_place_update(p_relationship_id uuid, p_label text, p_note text DEFAULT NULL::text, p_latitude numeric DEFAULT NULL::numeric, p_longitude numeric DEFAULT NULL::numeric, p_city text DEFAULT NULL::text, p_country text DEFAULT NULL::text, p_media_url text DEFAULT NULL::text, p_media_width integer DEFAULT NULL::integer, p_media_height integer DEFAULT NULL::integer)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  v_user_id uuid := auth.uid();
  v_message_id uuid;
  v_label text := btrim(p_label);
  v_note text := nullif(btrim(p_note), '');
BEGIN
  -- Entry gates 2026-11-27 (fix round): only a complete account writes
  -- (private.account_ready: users row, 18+ DOB, EULA >= 2, no open hold).
  -- The service role (no auth.uid()) is never gated.
  IF auth.uid() IS NOT NULL AND NOT private.account_ready(auth.uid()) THEN
    RAISE EXCEPTION 'account_not_ready' USING ERRCODE = '42501';
  END IF;
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- Send location (20270110101300): an active space only, like any send.
  IF NOT EXISTS (
    SELECT 1 FROM public.relationships r
    WHERE r.id = p_relationship_id
      AND (r.user_a = v_user_id OR r.user_b = v_user_id)
      AND r.status = 'active'
      AND r.chat_archived_at IS NULL
  ) THEN
    RAISE EXCEPTION 'Not a member of this relationship';
  END IF;

  -- content carries the label: messages_payload_present requires content
  -- or media, and it gives any older client something real to show rather
  -- than an empty bubble. The push never shows it ("Shared a location"),
  -- chat search skips place messages, and the analysis never reads it.
  -- A photo added to the place (20270110101600) travels in this same
  -- message; validate_message_media_before_insert checks it is the
  -- sender's own unused image upload for this space, like any chat photo.
  INSERT INTO public.messages (
    relationship_id, sender_id, client_message_id,
    content, media_type, source, message_analysis_skipped,
    media_url, media_width, media_height
  )
  VALUES (
    p_relationship_id, v_user_id, gen_random_uuid(),
    v_label, 'place', 'native', true,
    p_media_url,
    CASE WHEN p_media_url IS NOT NULL THEN p_media_width END,
    CASE WHEN p_media_url IS NOT NULL THEN p_media_height END
  )
  RETURNING id INTO v_message_id;

  INSERT INTO public.place_updates (
    relationship_id, user_id, message_id,
    label, note, latitude, longitude, city, country
  )
  VALUES (
    p_relationship_id, v_user_id, v_message_id,
    v_label, v_note, p_latitude, p_longitude, p_city, p_country
  );

  RETURN v_message_id;
END;
$function$;

REVOKE ALL ON FUNCTION public.post_place_update(uuid, text, text, numeric, numeric, text, text, text, integer, integer)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.post_place_update(uuid, text, text, numeric, numeric, text, text, text, integer, integer)
  TO authenticated;

-- Download my data: a place's photo is exported like a chat photo.
-- export_chat_page restated from 20270110101500 and export_media_manifest
-- from 20270110100600 (their last definitions); only the media lines
-- change.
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
      -- A place's photo (20270110101600) is an image beside the place.
      'media', CASE WHEN p.deleted_at IS NULL AND NOT p.is_view_once
                     AND p.media_type IN ('image', 'audio', 'video', 'file') THEN p.media_type
                    WHEN p.deleted_at IS NULL AND NOT p.is_view_once
                     AND p.media_type = 'place' AND p.media_url IS NOT NULL THEN 'image' END,
      'media_file', CASE WHEN p.deleted_at IS NULL AND NOT p.is_view_once AND p.media_url IS NOT NULL
                     AND p.media_type IN ('image', 'audio', 'video', 'file', 'place')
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

CREATE OR REPLACE FUNCTION public.export_media_manifest(
  p_user_id uuid, p_relationship_ids uuid[] DEFAULT NULL,
  p_after_bucket text DEFAULT NULL, p_after_name text DEFAULT NULL, p_limit integer DEFAULT NULL
)
RETURNS TABLE (bucket text, object_name text, zip_path text, size_bytes bigint)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  WITH rels AS (
    SELECT r.id
    FROM unnest(coalesce(p_relationship_ids, public.export_open_relationships(p_user_id))) AS x(id)
    JOIN public.relationships r ON r.id = x.id AND p_user_id IN (r.user_a, r.user_b)
  ),
  wanted (bucket, object_name, zip_path) AS (
    SELECT 'message-media', m.media_url, 'media/' || public.export_file_name('chat', m.media_url)
    FROM public.messages m JOIN rels ON rels.id = m.relationship_id
    WHERE m.media_url IS NOT NULL AND m.deleted_at IS NULL AND NOT m.is_view_once
      -- A place's photo (20270110101600) too.
      AND m.media_type IN ('image', 'audio', 'video', 'file', 'place')
    UNION ALL
    SELECT 'story-media', s.media_key, 'media/' || public.export_story_file_name(s.media_key, s.media_type)
    FROM public.story_items s JOIN rels ON rels.id = s.relationship_id
    WHERE s.author_id = p_user_id AND s.deleted_at IS NULL AND s.media_key IS NOT NULL
    UNION ALL
    SELECT 'planning-media', x.path, 'media/' || public.export_file_name('planning', x.path)
    FROM public.planning_blocks b
    JOIN rels ON rels.id = b.relationship_id
    JOIN public.planning_entries e ON e.id = b.entry_id AND e.deleted_at IS NULL AND NOT e.is_template
    CROSS JOIN LATERAL jsonb_array_elements_text(coalesce(b.payload->'paths', '[]'::jsonb)) AS x(path)
    WHERE b.block_type = 'photo' AND b.deleted_at IS NULL
    UNION ALL
    SELECT 'journal-media', b.payload->>'path', 'media/' || public.export_file_name('journal', b.payload->>'path')
    FROM public.reflection_journal_blocks b
    JOIN public.reflection_journal_entries e ON e.id = b.entry_id AND e.deleted_at IS NULL
    WHERE b.user_id = p_user_id AND b.kind = 'photo' AND b.payload->>'path' IS NOT NULL
  )
  -- Stories first (Wave 5); sizes from storage, so the worker can plan the
  -- download before fetching.
  SELECT d.bucket, d.object_name, d.zip_path, d.size_bytes FROM (
    SELECT DISTINCT ON (w.bucket, w.object_name) w.bucket, w.object_name, w.zip_path,
           nullif(o.metadata->>'size', '')::bigint AS size_bytes
    FROM wanted w
    LEFT JOIN storage.objects o ON o.bucket_id = w.bucket AND o.name = w.object_name
    WHERE p_after_bucket IS NULL
       OR (public.export_media_rank(w.bucket), w.bucket, w.object_name)
          > (public.export_media_rank(p_after_bucket), p_after_bucket, p_after_name)
    ORDER BY w.bucket, w.object_name
  ) d
  ORDER BY public.export_media_rank(d.bucket), d.bucket, d.object_name
  LIMIT p_limit;
$$;

COMMIT;
