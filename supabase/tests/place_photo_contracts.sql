-- Send location, place photo (20270110101600, owner 2026-12-12): a photo
-- added to a place travels IN the place message (media_url), checked
-- exactly like a chat photo: the sender's own unused image upload for this
-- space, its object present, an image's size ceiling and mime. Refused:
-- the partner's upload, a used one, a non-image upload, a missing object.
-- Without a photo a place is sent as before.

BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-00000000f601'),
  ('00000000-0000-0000-0000-00000000f602') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-00000000f601', '+15559991601', 'P1'),
  ('00000000-0000-0000-0000-00000000f602', '+15559991602', 'P2')
  ON CONFLICT (id) DO NOTHING;
UPDATE public.users SET eula_version = '2', eula_accepted_at = now()
 WHERE id IN ('00000000-0000-0000-0000-00000000f601', '00000000-0000-0000-0000-00000000f602');
INSERT INTO public.account_birthdates (user_id, birth_date) VALUES
  ('00000000-0000-0000-0000-00000000f601', DATE '1990-01-01'),
  ('00000000-0000-0000-0000-00000000f602', DATE '1990-01-01')
ON CONFLICT (user_id) DO NOTHING;

-- An upload as the app makes one: its intent, then its stored object.
CREATE FUNCTION pg_temp.upload(p_rel uuid, p_who uuid, p_key text, p_type text,
                               p_mime text, p_size bigint, p_object boolean DEFAULT true)
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO public.message_media_upload_intents
    (relationship_id, requester_id, storage_key, media_type, mime_type, expires_at)
  VALUES (p_rel, p_who, p_key, p_type, p_mime, now() + interval '10 minutes');
  IF p_object THEN
    INSERT INTO storage.objects (bucket_id, name, metadata)
    VALUES ('message-media', p_key,
            jsonb_build_object('size', p_size, 'mimetype', p_mime));
  END IF;
END $$;

-- True when sending the place with [p_key] is refused.
CREATE FUNCTION pg_temp.refused(p_rel uuid, p_key text) RETURNS boolean
LANGUAGE plpgsql AS $$
BEGIN
  PERFORM public.post_place_update(
    p_rel, 'Osu Castle', NULL, 5.5476, -0.1925, 'Accra', 'Ghana',
    p_key, 1200, 900);
  RETURN false;
EXCEPTION WHEN OTHERS THEN
  RETURN true;
END $$;

DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000000f601';
  b uuid := '00000000-0000-0000-0000-00000000f602';
  v_rel uuid;
  v_msg uuid;
  v_url text;
  v_type text;
  v_w int;
  v_h int;
  v_used timestamptz;
BEGIN
  INSERT INTO public.relationships(user_a, user_b, status)
  VALUES (a, b, 'active') RETURNING id INTO v_rel;

  PERFORM pg_temp.upload(v_rel, a, 'chat-media/f6-own.jpg', 'image', 'image/jpeg', 120000);
  PERFORM pg_temp.upload(v_rel, b, 'chat-media/f6-partner.jpg', 'image', 'image/jpeg', 120000);
  PERFORM pg_temp.upload(v_rel, a, 'chat-media/f6-voice.m4a', 'audio', 'audio/mp4', 120000);
  PERFORM pg_temp.upload(v_rel, a, 'chat-media/f6-huge.jpg', 'image', 'image/jpeg', 5000000);
  PERFORM pg_temp.upload(v_rel, a, 'chat-media/f6-gone.jpg', 'image', 'image/jpeg', 120000, false);
  PERFORM pg_temp.upload(v_rel, a, 'chat-media/f6-old.jpg', 'image', 'image/jpeg', 120000);
  UPDATE public.message_media_upload_intents SET expires_at = now() - interval '1 minute'
   WHERE storage_key = 'chat-media/f6-old.jpg';
  PERFORM pg_temp.upload(v_rel, a, 'chat-media/f6-png.jpg', 'image', 'image/png', 120000);
  UPDATE storage.objects SET metadata = jsonb_build_object('size', 120000, 'mimetype', 'image/jpeg')
   WHERE name = 'chat-media/f6-png.jpg';
  PERFORM pg_temp.upload(v_rel, a, 'chat-media/f6-thumb.jpg', 'image', 'image/jpeg', 120000);

  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);

  -- 1. The place and its photo, one message.
  v_msg := public.post_place_update(
    v_rel, 'Osu Castle', 'We met here', 5.5476, -0.1925, 'Accra', 'Ghana',
    'chat-media/f6-own.jpg', 1200, 900);
  SELECT media_url, media_type, media_width, media_height
    INTO v_url, v_type, v_w, v_h FROM public.messages WHERE id = v_msg;
  IF v_type IS DISTINCT FROM 'place' OR v_url IS DISTINCT FROM 'chat-media/f6-own.jpg' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the photo is not in the place message (% %)', v_type, v_url;
  END IF;
  IF v_w IS DISTINCT FROM 1200 OR v_h IS DISTINCT FROM 900 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the photo''s size was not kept';
  END IF;
  SELECT used_at INTO v_used FROM public.message_media_upload_intents
   WHERE storage_key = 'chat-media/f6-own.jpg';
  IF v_used IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the photo''s upload was not used up';
  END IF;

  -- 2. Refused, and nothing sent.
  IF NOT pg_temp.refused(v_rel, 'chat-media/f6-own.jpg') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a used upload was sent again';
  END IF;
  IF NOT pg_temp.refused(v_rel, 'chat-media/f6-partner.jpg') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the partner''s upload was sent as mine';
  END IF;
  IF NOT pg_temp.refused(v_rel, 'chat-media/f6-voice.m4a') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a voice upload was sent as a place photo';
  END IF;
  IF NOT pg_temp.refused(v_rel, 'chat-media/f6-huge.jpg') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an image over the ceiling was sent';
  END IF;
  IF NOT pg_temp.refused(v_rel, 'chat-media/f6-gone.jpg') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a photo with no stored object was sent';
  END IF;
  IF NOT pg_temp.refused(v_rel, 'chat-media/f6-old.jpg') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an expired upload was sent';
  END IF;
  IF NOT pg_temp.refused(v_rel, 'chat-media/f6-png.jpg') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an object whose type is not its upload''s was sent';
  END IF;
  IF NOT pg_temp.refused(v_rel, 'chat-media/never-made.jpg') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a made-up key was sent';
  END IF;
  IF (SELECT count(*) FROM public.messages
       WHERE relationship_id = v_rel AND media_type = 'place') <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a refused place left a message behind';
  END IF;

  -- 3. No photo: as before.
  v_msg := public.post_place_update(v_rel, 'Labadi', NULL, 5.56, -0.15, 'Accra', 'Ghana');
  SELECT media_url INTO v_url FROM public.messages WHERE id = v_msg;
  IF v_url IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a place without a photo has one';
  END IF;

  -- 4. Width and height only with a photo.
  v_msg := public.post_place_update(v_rel, 'Labadi', NULL, 5.56, -0.15, 'Accra', 'Ghana',
                                    NULL, 1200, 900);
  SELECT media_width INTO v_w FROM public.messages WHERE id = v_msg;
  IF v_w IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a size was kept without a photo';
  END IF;

  -- 5. Download my data: the photo is among the media files, and the
  -- place's chat line points to it as an image.
  IF NOT EXISTS (SELECT 1 FROM public.export_media_manifest(a, ARRAY[v_rel])
                  WHERE object_name = 'chat-media/f6-own.jpg') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the place photo is missing from the export';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.export_chat_page(a, v_rel, NULL, NULL, 100) pg,
                  jsonb_array_elements(pg.rows) r
     WHERE r->>'text' = 'Osu Castle' AND r->>'media' = 'image'
       AND r->>'media_file' LIKE 'media/%') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the place''s export line does not point to its photo';
  END IF;

  -- 6. A place photo has no thumbnail of its own and is never view-once
  -- (review 2026-12-12): set directly on a row, both are refused / cleared.
  BEGIN
    INSERT INTO public.messages (relationship_id, sender_id, client_message_id, content,
                                 media_type, media_url, media_thumbnail_url)
    VALUES (v_rel, a, gen_random_uuid(), 'Osu Castle', 'place',
            'chat-media/f6-thumb.jpg', 'chat-media/f6-partner.jpg');
    RAISE EXCEPTION 'CONTRACT VIOLATED: a place carried a thumbnail';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM LIKE 'CONTRACT VIOLATED%' THEN RAISE; END IF;
  END;
  -- (that refusal rolled back the insert, so its upload is still unused)
  INSERT INTO public.messages (relationship_id, sender_id, client_message_id, content,
                               media_type, media_url, is_view_once)
  VALUES (v_rel, a, gen_random_uuid(), 'Osu Castle', 'place',
          'chat-media/f6-thumb.jpg', true)
  RETURNING id INTO v_msg;
  IF (SELECT is_view_once FROM public.messages WHERE id = v_msg) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a place photo was made view-once';
  END IF;

  RAISE NOTICE 'place_photo_contracts: OK';
END $$;

ROLLBACK;
