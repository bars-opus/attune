-- Contacts, phase 2 (owner 2026-12-11; docs/superpowers/specs/
-- 2026-12-11-contacts-design.md): a shared plan or contact can't be edited.
-- Its text is the server's words: validate_message_plan_share (20270110100700)
-- sets a plan share's content to the plan's title, and
-- validate_message_contact_share (20270110100800) a contact's to its name.
-- The app already hides Edit on both (Message.canEdit); this makes
-- edit_message refuse them too, with the same not_editable as every other
-- message that isn't the sender's own words.
-- edit_message restated from its newest definition (20261214100400,
-- game_caller_checks) with only that rule added; grants are kept by
-- CREATE OR REPLACE (20261214100410).
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE OR REPLACE FUNCTION public.edit_message(p_message_id uuid, p_new_content text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_uid uuid := auth.uid();
  v_sender_id uuid;
  v_created_at timestamptz;
  v_deleted_at timestamptz;
  v_current_content text;
  v_relationship_id uuid;
  v_message_origin text;
  v_media_type text;
  v_is_system_notice boolean;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '42501';
  END IF;

  -- Length bound matches the messages_content_length CHECK (<= 10000) so the
  -- RPC rejects with a clean error code instead of letting a 23514 surface
  -- (Checklist 2.1 -- validated server-side, not just in the client).
  IF p_new_content IS NULL OR char_length(btrim(p_new_content)) = 0
     OR char_length(p_new_content) > 10000 THEN
    RAISE EXCEPTION 'invalid_content' USING ERRCODE = '22023';
  END IF;

  -- Lock first, check second (Checklist 2.16). Reading the fields into
  -- variables rather than testing content IS NULL directly matters here: a
  -- media-only message has NULL content legitimately, so the brief's
  -- "v_current_content IS NULL means not editable" shortcut would both
  -- misreport a media message as not-editable and, worse, mask a NOT NULL
  -- violation on message_edit_history.previous_content.
  SELECT sender_id, created_at, deleted_at, content, relationship_id,
         message_origin, media_type, is_system_notice
    INTO v_sender_id, v_created_at, v_deleted_at, v_current_content,
         v_relationship_id, v_message_origin, v_media_type, v_is_system_notice
  FROM public.messages
  WHERE id = p_message_id
  FOR UPDATE;

  -- Attune Assist messages are immutable-in-place regardless of
  -- sender/window (spec §5.3). Checked with its own dedicated error code
  -- so a client can distinguish "this is an Assist message" from every
  -- other not_editable cause and skip straight to offering delete instead
  -- of a retry. Placed right after the lock/read, before the general
  -- not_editable predicate below, so an Assist message never falls through
  -- to that shared error and loses this distinction.
  IF v_message_origin = 'attune_assist' THEN
    RAISE EXCEPTION 'assist_message_immutable' USING ERRCODE = '42501';
  END IF;

  -- Single error for every failure mode, same rationale as delete_message.
  -- The final NOT EXISTS disjunct is the same "active, not archived"
  -- condition pin_message enforces: editing is a write into a live
  -- conversation, so a paused/ended/archived chat (reachable via the
  -- read-only "Previous relationships" view) must reject it.
  IF v_sender_id IS NULL
     OR v_sender_id <> v_uid
     OR v_deleted_at IS NOT NULL
     OR v_created_at <= now() - interval '5 minutes'
     OR v_current_content IS NULL
     -- Spec 7 (plan review I4): an "I noticed…" note is never rewritten
     -- under its leaf; it can be deleted. Spec 8 (plan review I4): nor is
     -- a pause or its fixed reply.
     OR v_media_type IN ('appreciation', 'pause', 'pause_reply')
     -- Games review M-1 (20261214100400): a game card is the game's live
     -- record and its trail is a move; neither is text anyone wrote.
     OR v_media_type IN ('game', 'game_trail')
     -- Contacts (20270110100910): a shared plan's or contact's text is the
     -- server's words (the plan's title, the contact's name), set from the
     -- plan or the card; rewriting it would leave the card saying one thing
     -- and the line another.
     OR v_media_type IN ('plan', 'contact')
     -- Chat review #19: a system notice is server-authored; the member it
     -- is attributed to never rewrites it (it would become a forged
     -- official line).
     OR v_is_system_notice
     OR NOT EXISTS (
       SELECT 1 FROM public.relationships r
       WHERE r.id = v_relationship_id
         AND r.status = 'active'
         AND r.chat_archived_at IS NULL
     ) THEN
    RAISE EXCEPTION 'not_editable' USING ERRCODE = '42501';
  END IF;

  -- Append the PRE-edit content. Written under SECURITY DEFINER, which is
  -- the only write path into this table -- authenticated holds SELECT only.
  INSERT INTO public.message_edit_history (message_id, previous_content)
  VALUES (p_message_id, v_current_content);

  UPDATE public.messages
  SET content = p_new_content,
      edited_at = now()
  WHERE id = p_message_id;
END;
$function$;

COMMIT;
