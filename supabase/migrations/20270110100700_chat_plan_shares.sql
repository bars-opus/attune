-- Plans shared in the chat (owner 2026-12-11): a trip, a goal, a date
-- night ... the couple already made, sent as a card that opens the plan.
--   * messages.media_type gains 'plan'; messages.planning_entry_id points at
--     the plan (same relationship: a composite foreign key, the way
--     ai_assist_planning_links does it). A plan removed for good only
--     unlinks the card (ON DELETE SET NULL of the id alone).
--   * messages.plan_card: what the card shows besides the title, written by
--     the server at send time from the plan's category (name, icon,
--     colour), so the chat never loads whole plans to draw cards. The
--     title goes in content, also server-written, so the conversations
--     list, search and the export read "Trip to Accra" with no join.
--   * public.validate_message_plan_share() BEFORE INSERT: a plan message
--     must name a plan of this couple that is not a template and not
--     deleted, with chat_plan_sharing on; content and plan_card are always
--     the server's. Any other message carries neither.
--   * messages_clear_file_on_delete (20270110100600) also clears the plan
--     link and card when a message is deleted (delete_message nulls
--     media_type, which the shape check would otherwise refuse).
--   * Push: process-chat-notification-outbox says "Shared a plan", never
--     the title (Spec 1b keeps plan titles off lock screens).
--   * Export (Spec 3c): export_chat_page restated from 20270110100600 with
--     kind 'plan'.
--   * feature_flags 'chat_plan_sharing', seeded on.
-- Grants in 20270110100710_chat_plan_shares_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE public.messages ADD COLUMN IF NOT EXISTS planning_entry_id uuid;
ALTER TABLE public.messages ADD COLUMN IF NOT EXISTS plan_card jsonb;

ALTER TABLE public.messages DROP CONSTRAINT IF EXISTS messages_planning_entry_fkey;
ALTER TABLE public.messages ADD CONSTRAINT messages_planning_entry_fkey
  FOREIGN KEY (planning_entry_id, relationship_id)
  REFERENCES public.planning_entries (id, relationship_id)
  ON DELETE SET NULL (planning_entry_id);

CREATE INDEX IF NOT EXISTS messages_planning_entry_idx
  ON public.messages (planning_entry_id) WHERE planning_entry_id IS NOT NULL;

-- One way only: a plan removed for good leaves its card unlinked.
ALTER TABLE public.messages DROP CONSTRAINT IF EXISTS messages_plan_share_shape;
ALTER TABLE public.messages ADD CONSTRAINT messages_plan_share_shape CHECK (
  (planning_entry_id IS NULL AND plan_card IS NULL) OR media_type = 'plan'
);

ALTER TABLE public.messages DROP CONSTRAINT IF EXISTS messages_media_type_check;
ALTER TABLE public.messages ADD CONSTRAINT messages_media_type_check CHECK (
  media_type IS NULL OR media_type = ANY (ARRAY['image', 'audio', 'video', 'streak', 'game',
                                                'place', 'game_trail', 'appreciation',
                                                'pause', 'pause_reply', 'file', 'plan'])
);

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

  -- The server's words, never the client's.
  NEW.content := v_title;
  NEW.plan_card := jsonb_build_object(
    'category_name', v_name,
    'category_icon', v_icon,
    'category_color', v_color
  );
  NEW.media_url := NULL;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS validate_message_plan_share ON public.messages;
CREATE TRIGGER validate_message_plan_share
BEFORE INSERT ON public.messages
FOR EACH ROW
WHEN (NEW.media_type = 'plan' OR NEW.planning_entry_id IS NOT NULL OR NEW.plan_card IS NOT NULL)
EXECUTE FUNCTION public.validate_message_plan_share();

-- A deleted message keeps no file name or size (20270110100600), and no
-- plan link or card either.
CREATE OR REPLACE FUNCTION public.messages_clear_file_on_delete()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  IF NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL THEN
    NEW.file_name := NULL;
    NEW.file_size_bytes := NULL;
    NEW.planning_entry_id := NULL;
    NEW.plan_card := NULL;
  END IF;
  RETURN NEW;
END;
$$;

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
                                WHEN 'pause_reply' THEN 'pause_reply'
                                -- A plan shared in the chat (20270110100700);
                                -- its text is the plan's title.
                                WHEN 'plan' THEN 'plan' END
    ) ORDER BY p.created_at, p.id), '[]'::jsonb),
    max(p.created_at),
    (array_agg(p.id ORDER BY p.created_at DESC, p.id DESC))[1]
  FROM page p
  LEFT JOIN public.messages q ON q.id = p.reply_to_message_id;
$$;

INSERT INTO public.feature_flags (key, enabled) VALUES ('chat_plan_sharing', true)
ON CONFLICT (key) DO NOTHING;

COMMIT;
