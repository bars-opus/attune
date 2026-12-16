-- Chat photo previews (owner 2026-12-12). A photo or video message may
-- carry its BlurHash: a ~28-character code of the picture's colours, made
-- on the sender's phone and drawn as a soft blurred picture while the real
-- one loads, so a photo not yet on this phone never shows a bare box.
--
-- Only a photo or a video that is not view-once (a view-once picture's
-- colours must not outlive it), only a well-formed code (BlurHash's own
-- alphabet, at most 64 characters), and cleared when the message is
-- deleted for everyone, with the picture itself.
BEGIN;

-- Fail fast instead of queueing behind a long transaction on messages.
SET LOCAL lock_timeout = '5s';

ALTER TABLE public.messages
  ADD COLUMN IF NOT EXISTS media_blurhash text;

ALTER TABLE public.messages
  DROP CONSTRAINT IF EXISTS messages_media_blurhash_ok;
ALTER TABLE public.messages
  ADD CONSTRAINT messages_media_blurhash_ok CHECK (
    media_blurhash IS NULL
    OR (
      media_type IN ('image', 'video')
      AND NOT is_view_once
      AND char_length(media_blurhash) BETWEEN 6 AND 64
      AND media_blurhash ~ '^[0-9A-Za-z#$%*+,.:;=?@^_{|}~\[\]-]+$'
    )
  ) NOT VALID;
-- The new column is NULL on every row, so this passes at once; it is
-- validated separately so the check takes no long lock (20270110101200).
ALTER TABLE public.messages VALIDATE CONSTRAINT messages_media_blurhash_ok;

CREATE OR REPLACE FUNCTION public.messages_clear_blurhash_on_delete()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  IF NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL THEN
    NEW.media_blurhash := NULL;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS messages_clear_blurhash_on_delete ON public.messages;
CREATE TRIGGER messages_clear_blurhash_on_delete
BEFORE UPDATE OF deleted_at ON public.messages
FOR EACH ROW
EXECUTE FUNCTION public.messages_clear_blurhash_on_delete();

COMMIT;
