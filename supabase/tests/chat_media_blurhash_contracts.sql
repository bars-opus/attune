-- Chat photo previews (20270110101700, owner 2026-12-12): a photo or
-- video message may carry its BlurHash, a short code of its colours drawn
-- while the picture loads. Only a photo or a video that is not view-once,
-- only a well-formed code, cleared when the message is deleted for
-- everyone. The app may write and read it, never change it later.

BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-00000000f701'),
  ('00000000-0000-0000-0000-00000000f702') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-00000000f701', '+15559991701', 'B1'),
  ('00000000-0000-0000-0000-00000000f702', '+15559991702', 'B2')
  ON CONFLICT (id) DO NOTHING;
UPDATE public.users SET eula_version = '2', eula_accepted_at = now()
 WHERE id IN ('00000000-0000-0000-0000-00000000f701', '00000000-0000-0000-0000-00000000f702');
INSERT INTO public.account_birthdates (user_id, birth_date) VALUES
  ('00000000-0000-0000-0000-00000000f701', DATE '1990-01-01'),
  ('00000000-0000-0000-0000-00000000f702', DATE '1990-01-01')
ON CONFLICT (user_id) DO NOTHING;

CREATE FUNCTION pg_temp.upload(p_rel uuid, p_who uuid, p_key text, p_type text, p_mime text)
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO public.message_media_upload_intents
    (relationship_id, requester_id, storage_key, media_type, mime_type, expires_at)
  VALUES (p_rel, p_who, p_key, p_type, p_mime, now() + interval '10 minutes');
  INSERT INTO storage.objects (bucket_id, name, metadata)
  VALUES ('message-media', p_key, jsonb_build_object('size', 120000, 'mimetype', p_mime));
END $$;

-- Sends a message; true when it is refused.
CREATE FUNCTION pg_temp.refused(p_rel uuid, p_who uuid, p_cid uuid, p_type text,
                                p_key text, p_hash text, p_view_once boolean DEFAULT false)
RETURNS boolean LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO public.messages (relationship_id, sender_id, client_message_id, content,
                               media_type, media_url, media_blurhash, is_view_once)
  VALUES (p_rel, p_who, p_cid, '', p_type, p_key, p_hash, p_view_once);
  RETURN false;
EXCEPTION WHEN OTHERS THEN
  IF SQLERRM LIKE '%media_blurhash%' OR SQLSTATE = '23514' THEN RETURN true; END IF;
  RAISE;
END $$;

DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000000f701';
  b uuid := '00000000-0000-0000-0000-00000000f702';
  ok_hash constant text := 'LEHV6nWB2yk8pyo0adR*.7kCMdnj';
  v_rel uuid;
  v_hash text;
BEGIN
  INSERT INTO public.relationships(user_a, user_b, status)
  VALUES (a, b, 'active') RETURNING id INTO v_rel;
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);

  -- 1. A photo with its code: kept.
  PERFORM pg_temp.upload(v_rel, a, 'chat-media/f7-photo.jpg', 'image', 'image/jpeg');
  IF pg_temp.refused(v_rel, a, '00000000-0000-0000-0000-0000000f7001',
                     'image', 'chat-media/f7-photo.jpg', ok_hash) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a photo''s preview code was refused';
  END IF;
  SELECT media_blurhash INTO v_hash FROM public.messages
   WHERE client_message_id = '00000000-0000-0000-0000-0000000f7001';
  IF v_hash IS DISTINCT FROM ok_hash THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the preview code was not kept (%)', v_hash;
  END IF;

  -- 2. A text message carries none.
  IF NOT pg_temp.refused(v_rel, a, '00000000-0000-0000-0000-0000000f7002',
                         NULL, NULL, ok_hash) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a text message carried a preview code';
  END IF;

  -- 3. A view-once picture carries none (its colours would outlive it).
  PERFORM pg_temp.upload(v_rel, a, 'chat-media/f7-once.mp4', 'video', 'video/mp4');
  IF NOT pg_temp.refused(v_rel, a, '00000000-0000-0000-0000-0000000f7003',
                         'video', 'chat-media/f7-once.mp4', ok_hash, true) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a view-once video carried a preview code';
  END IF;

  -- 4. Only a well-formed code.
  PERFORM pg_temp.upload(v_rel, a, 'chat-media/f7-bad1.jpg', 'image', 'image/jpeg');
  IF NOT pg_temp.refused(v_rel, a, '00000000-0000-0000-0000-0000000f7004',
                         'image', 'chat-media/f7-bad1.jpg', 'LEHV6nWB2yk8<b>adR*.7kCMdnj') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a code with foreign characters was kept';
  END IF;
  PERFORM pg_temp.upload(v_rel, a, 'chat-media/f7-bad2.jpg', 'image', 'image/jpeg');
  IF NOT pg_temp.refused(v_rel, a, '00000000-0000-0000-0000-0000000f7005',
                         'image', 'chat-media/f7-bad2.jpg', repeat('L', 65)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an over-long code was kept';
  END IF;

  -- 5. Deleted for everyone: the code goes with the picture.
  UPDATE public.messages SET deleted_at = now()
   WHERE client_message_id = '00000000-0000-0000-0000-0000000f7001';
  SELECT media_blurhash INTO v_hash FROM public.messages
   WHERE client_message_id = '00000000-0000-0000-0000-0000000f7001';
  IF v_hash IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a deleted photo kept its preview code';
  END IF;

  -- 6. The app writes and reads it; it never changes it afterwards.
  IF NOT has_column_privilege('authenticated', 'public.messages', 'media_blurhash', 'INSERT')
     OR NOT has_column_privilege('authenticated', 'public.messages', 'media_blurhash', 'SELECT') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the app cannot write or read the preview code';
  END IF;
  IF has_column_privilege('authenticated', 'public.messages', 'media_blurhash', 'UPDATE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the app can change a sent preview code';
  END IF;
  IF has_column_privilege('anon', 'public.messages', 'media_blurhash', 'SELECT') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: signed-out readers can see preview codes';
  END IF;

  RAISE NOTICE 'chat_media_blurhash_contracts: all passed';
END $$;

ROLLBACK;
