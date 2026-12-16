-- A caption on a shared plan (owner 2026-12-11): after picking a plan in
-- the chat you can add a line, the way a photo or video takes a caption,
-- and it shows under the plan's card.
--   * The plan's title moves from messages.content into plan_card.title
--     (still written by the server from the plan). content is now the
--     sender's caption, or NULL with none.
--   * messages_payload_present also accepts a plan or contact card, so a
--     plan sent with no caption (no content, no media_url) is a valid row.
--   * validate_message_plan_share restated from 20270110100800: keeps the
--     sender's trimmed caption, writes the title into the card, and sets
--     the message aside from the AI analysis only when there is no caption
--     (the caption is the sender's own words, analysed like any text; the
--     title never reaches it).
--   * Existing plan shares: the title moves into the card, content NULL.
--   * edit_message restated from 20270110100910: a plan's caption can be
--     edited like a photo's (a plan with no caption has NULL content, which
--     edit_message already refuses). A contact stays refused.
--   * export_chat_page restated from 20270110100800: a plan adds its title
--     as plan_title; text is the caption.
BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE public.messages DROP CONSTRAINT IF EXISTS messages_payload_present;
ALTER TABLE public.messages ADD CONSTRAINT messages_payload_present CHECK (
  deleted_at IS NOT NULL
  OR (is_view_once = true AND viewed_at IS NOT NULL)
  OR (content IS NOT NULL AND char_length(btrim(content)) > 0)
  OR media_url IS NOT NULL
  OR plan_card IS NOT NULL
  OR contact_card IS NOT NULL
) NOT VALID;

-- Existing plan shares: content was the title.
UPDATE public.messages
   SET plan_card = coalesce(plan_card, '{}'::jsonb) || jsonb_build_object('title', content),
       content = NULL
 WHERE media_type = 'plan'
   AND plan_card IS NOT NULL
   AND NOT plan_card ? 'title';

ALTER TABLE public.messages VALIDATE CONSTRAINT messages_payload_present;

CREATE OR REPLACE FUNCTION public.validate_message_plan_share()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_title text;
  v_name text;
  v_icon text;
  v_color text;
BEGIN
  IF NEW.media_type IS DISTINCT FROM 'plan' THEN
    NEW.planning_entry_id := NULL;
    NEW.plan_card := NULL;
    RETURN NEW;
  END IF;

  IF NOT COALESCE(
    (SELECT f.enabled FROM public.feature_flags f WHERE f.key = 'chat_plan_sharing'),
    false
  ) THEN
    RAISE EXCEPTION 'plan sharing is unavailable';
  END IF;

  IF NEW.planning_entry_id IS NULL THEN
    RAISE EXCEPTION 'A shared plan needs its plan';
  END IF;

  SELECT e.title, c.name, c.icon, c.color
    INTO v_title, v_name, v_icon, v_color
  FROM public.planning_entries e
  JOIN public.planning_categories c
    ON c.id = e.category_id AND c.relationship_id = e.relationship_id
  WHERE e.id = NEW.planning_entry_id
    AND e.relationship_id = NEW.relationship_id
    AND NOT e.is_template
    AND e.deleted_at IS NULL;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'That plan is not available to share';
  END IF;

  -- The card is the server's words, never the client's; content is the
  -- sender's caption (owner 2026-12-11), or NULL with none.
  NEW.content := nullif(btrim(NEW.content), '');
  NEW.plan_card := jsonb_build_object(
    'title', v_title,
    'category_name', v_name,
    'category_icon', v_icon,
    'category_color', v_color
  );
  NEW.media_url := NULL;
  -- Contacts final review I-1: the plan's title never reaches the AI
  -- message analysis. A caption is the sender's own words and is analysed
  -- like any text; with none there is nothing to analyse.
  NEW.message_analysis_skipped := NEW.content IS NULL;
  RETURN NEW;
END;
$$;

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
     -- 20270110101200: a plan's text is now the sender's caption, so it
     -- edits like a photo's; a contact's is still its name.
     OR v_media_type = 'contact'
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
      -- A shared contact (20270110100800): name, role, phones, emails.
      'contact', CASE WHEN p.deleted_at IS NULL AND NOT p.is_view_once AND p.media_type = 'contact' THEN p.contact_card END,
      -- A shared plan's title (20270110101200); its text is the caption.
      'plan_title', CASE WHEN p.deleted_at IS NULL AND p.media_type = 'plan' THEN p.plan_card ->> 'title' END,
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
                                WHEN 'contact' THEN 'contact' END
    ) ORDER BY p.created_at, p.id), '[]'::jsonb),
    max(p.created_at),
    (array_agg(p.id ORDER BY p.created_at DESC, p.id DESC))[1]
  FROM page p
  LEFT JOIN public.messages q ON q.id = p.reply_to_message_id;
$$;

COMMIT;
