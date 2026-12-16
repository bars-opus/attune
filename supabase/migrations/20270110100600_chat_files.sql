-- Chat file sharing (owner 2026-12-11): documents in chat, sent the way
-- a voice note is (upload intent, the message-media bucket, the insert
-- trigger), shown as a file bubble.
--   * messages.media_type gains 'file'; message_media_upload_intents too.
--   * messages.file_name (the name it was sent with: 1-255 characters, no
--     path separators or control characters) and messages.file_size_bytes
--     (set by validate_message_media_before_insert from the stored object,
--     never by the client). Cleared when the message is deleted, like its
--     content: a file's name is what it says.
--   * public.chat_file_extension(mime): the allowed documents and the
--     extension each is stored under; NULL for anything else. PDF, Word,
--     Excel, PowerPoint, RTF, plain text, CSV. No archives (a photo inside
--     a ZIP is never scanned), no apps or scripts.
--   * create_chat_media_upload_intent and validate_message_media_before_
--     insert restated from their latest definitions (20260940010000,
--     20260914150000) with a 'file' branch: flag chat_file_sharing, 25MB.
--   * Safety: every object in message-media is already queued for
--     scan-media whatever its declared type, and scan-media decides image /
--     video / other from the bytes (20261103140000, sniff.ts). A disguised
--     photo or video is scanned as one; a real document is skipped, as a
--     voice note is.
--   * Deletion needs nothing new: delete_message and the media deletion
--     queue take whatever media_url a row has.
--   * Export (Spec 3c): export_chat_page and export_media_manifest restated
--     from 20261018120000 / 20261024100700 with 'file' added, and the
--     file's name in the chat page.
--   * feature_flags 'chat_file_sharing', seeded on (owner: all flags on
--     for testing).
-- Grants in 20270110100610_chat_files_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE public.messages ADD COLUMN IF NOT EXISTS file_name text;
ALTER TABLE public.messages ADD COLUMN IF NOT EXISTS file_size_bytes bigint;

ALTER TABLE public.messages DROP CONSTRAINT IF EXISTS messages_file_name_shape;
ALTER TABLE public.messages ADD CONSTRAINT messages_file_name_shape CHECK (
  file_name IS NULL OR (
    char_length(file_name) BETWEEN 1 AND 255
    AND file_name !~ '[/\\[:cntrl:]]'
  )
);
ALTER TABLE public.messages DROP CONSTRAINT IF EXISTS messages_file_size_positive;
ALTER TABLE public.messages ADD CONSTRAINT messages_file_size_positive CHECK (
  file_size_bytes IS NULL OR file_size_bytes > 0
);

ALTER TABLE public.messages DROP CONSTRAINT IF EXISTS messages_media_type_check;
ALTER TABLE public.messages ADD CONSTRAINT messages_media_type_check CHECK (
  media_type IS NULL OR media_type = ANY (ARRAY['image', 'audio', 'video', 'streak', 'game',
                                                'place', 'game_trail', 'appreciation',
                                                'pause', 'pause_reply', 'file'])
);

ALTER TABLE public.message_media_upload_intents
  DROP CONSTRAINT IF EXISTS message_media_upload_intents_media_type_check;
ALTER TABLE public.message_media_upload_intents
  ADD CONSTRAINT message_media_upload_intents_media_type_check
  CHECK (media_type IN ('image', 'audio', 'video', 'streak', 'file'));

CREATE OR REPLACE FUNCTION public.chat_file_extension(p_mime_type text)
RETURNS text
LANGUAGE sql
IMMUTABLE
SET search_path = ''
AS $$
  SELECT CASE p_mime_type
    WHEN 'application/pdf' THEN 'pdf'
    WHEN 'application/msword' THEN 'doc'
    WHEN 'application/vnd.openxmlformats-officedocument.wordprocessingml.document' THEN 'docx'
    WHEN 'application/vnd.ms-excel' THEN 'xls'
    WHEN 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' THEN 'xlsx'
    WHEN 'application/vnd.ms-powerpoint' THEN 'ppt'
    WHEN 'application/vnd.openxmlformats-officedocument.presentationml.presentation' THEN 'pptx'
    WHEN 'application/rtf' THEN 'rtf'
    WHEN 'text/plain' THEN 'txt'
    WHEN 'text/csv' THEN 'csv'
  END;
$$;

CREATE OR REPLACE FUNCTION public.create_chat_media_upload_intent(
  p_relationship_id uuid,
  p_mime_type text,
  p_media_type text DEFAULT 'image'
)
RETURNS TABLE (
  intent_id uuid,
  storage_key text,
  expires_at timestamptz,
  bucket text
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  v_user_id uuid;
  v_relationship public.relationships%ROWTYPE;
  v_storage_key text;
  v_extension text;
  v_flag_key text;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  IF p_media_type NOT IN ('image', 'audio', 'video', 'streak', 'file') THEN
    RAISE EXCEPTION 'Unsupported chat media type';
  END IF;

  -- Server-authoritative flag gate (Spec 12.2) — one flag per media type,
  -- same enforcement shape as images/audio. Video additionally requires
  -- chat_image_sharing since every video send also requires a thumbnail
  -- intent through the image path — checked explicitly below rather than
  -- letting a partial failure surface as a confusing thumbnail-intent 403
  -- after the video intent already succeeded.
  v_flag_key := CASE p_media_type
    WHEN 'audio' THEN 'chat_voice_messages'
    WHEN 'video' THEN 'chat_video_sharing'
    -- Streaks ride the ephemeral-video flag: they are the same capture
    -- surface and the same privacy contract, so one switch turns both off.
    WHEN 'streak' THEN 'chat_ephemeral_video'
    WHEN 'file' THEN 'chat_file_sharing'
    ELSE 'chat_image_sharing'
  END;
  IF COALESCE(
    (SELECT enabled FROM public.feature_flags WHERE key = v_flag_key),
    false
  ) = false THEN
    RAISE EXCEPTION '% is unavailable', p_media_type;
  END IF;

  IF p_media_type = 'video' AND COALESCE(
    (SELECT enabled FROM public.feature_flags WHERE key = 'chat_image_sharing'),
    false
  ) = false THEN
    RAISE EXCEPTION 'video is unavailable';
  END IF;

  IF p_media_type = 'audio' THEN
    IF p_mime_type NOT IN ('audio/mp4', 'audio/m4a') THEN
      RAISE EXCEPTION 'Unsupported audio type';
    END IF;
  ELSIF p_media_type = 'streak' THEN
    -- A streak clip is now EITHER container: the same mp4 off the video
    -- half of the camera, or the same still-image types chat images
    -- already accept off the photo half (spec §6.2's capture module
    -- produces both from one adapter).
    IF p_mime_type NOT IN ('video/mp4', 'image/jpeg', 'image/png', 'image/webp') THEN
      RAISE EXCEPTION 'Unsupported streak type';
    END IF;
  ELSIF p_media_type = 'file' THEN
    -- Documents only (owner 2026-12-11). No archives: scan-media reads an
    -- object's own bytes, so a photo inside a ZIP would never be scanned.
    -- No apps or scripts. A photo or video renamed as one of these is still
    -- scanned as what its bytes are (sniff.ts).
    IF p_mime_type IS NULL OR public.chat_file_extension(p_mime_type) IS NULL THEN
      RAISE EXCEPTION 'Unsupported file type';
    END IF;
  ELSIF p_media_type = 'video' THEN
    IF p_mime_type NOT IN ('video/mp4') THEN
      RAISE EXCEPTION 'Unsupported video type';
    END IF;
  ELSE
    IF p_mime_type NOT IN ('image/jpeg', 'image/png', 'image/webp') THEN
      RAISE EXCEPTION 'Unsupported image type';
    END IF;
  END IF;

  SELECT *
  INTO v_relationship
  FROM public.relationships
  WHERE id = p_relationship_id
    AND status = 'active'
    AND chat_archived_at IS NULL
    AND (user_a = v_user_id OR user_b = v_user_id);

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Relationship not available for chat media';
  END IF;

  v_extension := CASE
    WHEN p_media_type = 'file' THEN public.chat_file_extension(p_mime_type)
    ELSE CASE p_mime_type
    WHEN 'image/png' THEN 'png'
    WHEN 'image/webp' THEN 'webp'
    WHEN 'audio/mp4' THEN 'm4a'
    WHEN 'audio/m4a' THEN 'm4a'
    WHEN 'video/mp4' THEN 'mp4'
    ELSE 'jpg'
    END
  END;

  v_storage_key := 'chat-media/' || encode(gen_random_bytes(16), 'hex') || '.' || v_extension;

  INSERT INTO public.message_media_upload_intents (
    relationship_id,
    requester_id,
    storage_key,
    media_type,
    mime_type,
    expires_at
  )
  VALUES (
    p_relationship_id,
    v_user_id,
    v_storage_key,
    p_media_type,
    p_mime_type,
    now() + interval '15 minutes'
  )
  RETURNING
    message_media_upload_intents.id,
    message_media_upload_intents.storage_key,
    message_media_upload_intents.expires_at
  INTO intent_id, storage_key, expires_at;

  bucket := 'message-media';
  RETURN NEXT;
END;

$$;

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
  IF NEW.media_type NOT IN ('image', 'audio', 'video', 'streak', 'file') THEN
    RAISE EXCEPTION 'Unsupported chat media type';
  END IF;

  SELECT * INTO v_intent
  FROM public.message_media_upload_intents intent
  WHERE intent.storage_key = NEW.media_url
    AND intent.relationship_id = NEW.relationship_id
    AND intent.requester_id = NEW.sender_id
    AND intent.media_type = NEW.media_type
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
    ELSE 819200                 -- 800KB, unchanged image ceiling
  END;

  IF v_size <= 0 OR v_size > v_max_size OR v_mime IS DISTINCT FROM v_intent.mime_type THEN
    RAISE EXCEPTION 'Chat media object failed validation';
  END IF;

  UPDATE public.message_media_upload_intents SET used_at = now() WHERE id = v_intent.id;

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

-- A deleted file keeps neither its name nor its size, as its content goes.
CREATE OR REPLACE FUNCTION public.messages_clear_file_on_delete()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  IF NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL THEN
    NEW.file_name := NULL;
    NEW.file_size_bytes := NULL;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS messages_clear_file_on_delete ON public.messages;
CREATE TRIGGER messages_clear_file_on_delete
BEFORE UPDATE OF deleted_at ON public.messages
FOR EACH ROW
EXECUTE FUNCTION public.messages_clear_file_on_delete();

CREATE OR REPLACE FUNCTION public.export_chat_page(
  p_user_id uuid, p_relationship_id uuid, p_after_at timestamptz, p_after_id uuid, p_limit integer
)
RETURNS TABLE (rows jsonb, last_at timestamptz, last_id uuid)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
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
      'text', CASE WHEN p.deleted_at IS NULL AND NOT p.is_view_once THEN p.content END,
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
      'view_once', CASE WHEN p.is_view_once THEN true END,
      'edited_at', p.edited_at,
      'deleted', CASE WHEN p.deleted_at IS NOT NULL THEN true END,
      'source', p.source,
      'from_attune_assist', CASE WHEN p.message_origin = 'attune_assist' THEN true END,
      -- Spec 7 (B1; review I6): an "I noticed…" note; Spec 8 (sync audit
      -- M-2): a pause and its fixed reply.
      'kind', CASE p.media_type WHEN 'appreciation' THEN 'i_noticed'
                                WHEN 'pause' THEN 'pause'
                                WHEN 'pause_reply' THEN 'pause_reply' END
    ) ORDER BY p.created_at, p.id), '[]'::jsonb),
    max(p.created_at),
    (array_agg(p.id ORDER BY p.created_at DESC, p.id DESC))[1]
  FROM page p
  LEFT JOIN public.messages q ON q.id = p.reply_to_message_id;
$$;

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
      AND m.media_type IN ('image', 'audio', 'video', 'file')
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

INSERT INTO public.feature_flags (key, enabled) VALUES ('chat_file_sharing', true)
ON CONFLICT (key) DO NOTHING;

COMMIT;
