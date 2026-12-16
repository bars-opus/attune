-- Contacts, phase 1 (owner 2026-12-11; docs/superpowers/specs/
-- 2026-12-11-contacts-design.md): a contact shared in the couple chat as a
-- card (the plumber, the babysitter, the caterer).
--   * public.contact_card_ok(jsonb): THE single check of the shared contact
--     shape. Chat calls it here; the Planning Contacts block, the table
--     column and item details (later phases) call the same function, so
--     the rules live in one place (mirrored by ContactCard.isValid in
--     lib/core/contacts/contact_card.dart).
--   * messages.media_type gains 'contact'; messages.contact_card jsonb holds
--     the card. Any other message carries no card.
--   * public.validate_message_contact_share() BEFORE INSERT: flag
--     chat_contact_sharing on, the card passes contact_card_ok, content is
--     the server-set name (the conversations list, search and the export
--     read "Kofi Mensah" with no jsonb), media_url is nulled, the row is
--     set aside from the AI message analysis (message_analysis_skipped;
--     third-party data never goes to AI) and is never view-once.
--   * validate_message_plan_share restated from 20270110100700: a plan
--     share is set aside from the AI message analysis too.
--   * Dating is not affected: Dating chat writes to public.dating_messages
--     (20261120100000), which has no contact kind, so there is nothing to
--     refuse here.
--   * messages_clear_file_on_delete (restated from 20270110100700) also
--     clears the card when a message is deleted.
--   * Push: process-chat-notification-outbox says "Shared a contact", never
--     the name or the number.
--   * Export (Spec 3c): export_chat_page restated from 20270110100700 with
--     kind 'contact' and the card (it is the user's own message).
--   * feature_flags 'chat_contact_sharing', seeded on.
-- Grants in 20270110100810_contacts_chat_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

-- The shared contact, one shape everywhere:
--   {"name": "Kofi Mensah", "role": "Caterer",
--    "phones": ["+233 24 123 4567"], "emails": ["kofi@example.com"]}
-- Rules (keep in step with ContactCard.isValid):
--   * an object with no keys other than name, role, phones, emails;
--   * name: a string, 1-80 characters once trimmed, no control characters;
--   * role: absent/null, or a string of 1-40 characters once trimmed with
--     no control characters;
--   * phones: absent/null, or an array of at most 3 strings, each 3-32
--     characters of digits, + ( ) space . - with at least 3 digits;
--   * emails: absent/null, or an array of at most 2 strings, each 3-254
--     characters shaped x@y with no spaces or control characters;
--   * at least one phone or one email.
-- Pure and IMMUTABLE so CHECK constraints and triggers can both call it.
CREATE OR REPLACE FUNCTION public.contact_card_ok(p jsonb)
RETURNS boolean
LANGUAGE plpgsql
IMMUTABLE
SET search_path = ''
AS $$
DECLARE
  v_name text;
  v_role text;
  v_item jsonb;
  v_text text;
  v_phones int := 0;
  v_emails int := 0;
BEGIN
  IF p IS NULL OR jsonb_typeof(p) <> 'object' THEN
    RETURN false;
  END IF;

  -- No other keys.
  IF EXISTS (
    SELECT 1 FROM jsonb_object_keys(p) k
    WHERE k NOT IN ('name', 'role', 'phones', 'emails')
  ) THEN
    RETURN false;
  END IF;

  -- name: required, 1-80 trimmed, no control characters.
  IF jsonb_typeof(p -> 'name') IS DISTINCT FROM 'string' THEN
    RETURN false;
  END IF;
  v_name := btrim(p ->> 'name');
  IF char_length(v_name) NOT BETWEEN 1 AND 80 OR v_name ~ '[[:cntrl:]]' THEN
    RETURN false;
  END IF;

  -- role: optional, 1-40 trimmed, no control characters.
  IF p ? 'role' AND jsonb_typeof(p -> 'role') <> 'null' THEN
    IF jsonb_typeof(p -> 'role') <> 'string' THEN
      RETURN false;
    END IF;
    v_role := btrim(p ->> 'role');
    IF char_length(v_role) NOT BETWEEN 1 AND 40 OR v_role ~ '[[:cntrl:]]' THEN
      RETURN false;
    END IF;
  END IF;

  -- phones: optional array of at most 3.
  IF p ? 'phones' AND jsonb_typeof(p -> 'phones') <> 'null' THEN
    IF jsonb_typeof(p -> 'phones') <> 'array' OR jsonb_array_length(p -> 'phones') > 3 THEN
      RETURN false;
    END IF;
    FOR v_item IN SELECT * FROM jsonb_array_elements(p -> 'phones') LOOP
      IF jsonb_typeof(v_item) <> 'string' THEN
        RETURN false;
      END IF;
      v_text := v_item #>> '{}';
      IF v_text !~ '^[0-9+(). -]{3,32}$'
         OR char_length(regexp_replace(v_text, '[^0-9]', '', 'g')) < 3 THEN
        RETURN false;
      END IF;
      v_phones := v_phones + 1;
    END LOOP;
  END IF;

  -- emails: optional array of at most 2.
  IF p ? 'emails' AND jsonb_typeof(p -> 'emails') <> 'null' THEN
    IF jsonb_typeof(p -> 'emails') <> 'array' OR jsonb_array_length(p -> 'emails') > 2 THEN
      RETURN false;
    END IF;
    FOR v_item IN SELECT * FROM jsonb_array_elements(p -> 'emails') LOOP
      IF jsonb_typeof(v_item) <> 'string' THEN
        RETURN false;
      END IF;
      v_text := v_item #>> '{}';
      IF char_length(v_text) NOT BETWEEN 3 AND 254
         OR v_text ~ '[[:space:][:cntrl:]]'
         OR v_text !~ '^[^@]+@[^@]+$' THEN
        RETURN false;
      END IF;
      v_emails := v_emails + 1;
    END LOOP;
  END IF;

  RETURN v_phones + v_emails >= 1;
END;
$$;

COMMENT ON FUNCTION public.contact_card_ok(jsonb) IS
  'The single check of the shared contact shape (chat, Planning block, table column, item details). Mirrored by ContactCard.isValid.';

ALTER TABLE public.messages ADD COLUMN IF NOT EXISTS contact_card jsonb;

ALTER TABLE public.messages DROP CONSTRAINT IF EXISTS messages_contact_share_shape;
ALTER TABLE public.messages ADD CONSTRAINT messages_contact_share_shape CHECK (
  contact_card IS NULL OR media_type = 'contact'
);

ALTER TABLE public.messages DROP CONSTRAINT IF EXISTS messages_media_type_check;
ALTER TABLE public.messages ADD CONSTRAINT messages_media_type_check CHECK (
  media_type IS NULL OR media_type = ANY (ARRAY['image', 'audio', 'video', 'streak', 'game',
                                                'place', 'game_trail', 'appreciation',
                                                'pause', 'pause_reply', 'file', 'plan',
                                                'contact'])
);

CREATE OR REPLACE FUNCTION public.validate_message_contact_share()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NEW.media_type IS DISTINCT FROM 'contact' THEN
    NEW.contact_card := NULL;
    RETURN NEW;
  END IF;

  IF NOT COALESCE(
    (SELECT f.enabled FROM public.feature_flags f WHERE f.key = 'chat_contact_sharing'),
    false
  ) THEN
    RAISE EXCEPTION 'contact sharing is unavailable';
  END IF;

  IF NOT public.contact_card_ok(NEW.contact_card) THEN
    RAISE EXCEPTION 'That contact cannot be shared';
  END IF;

  -- Stored trimmed; the name is the message text, set here, never the
  -- client's.
  NEW.contact_card := jsonb_set(NEW.contact_card, '{name}', to_jsonb(btrim(NEW.contact_card ->> 'name')));
  NEW.content := NEW.contact_card ->> 'name';
  NEW.media_url := NULL;
  -- Third-party data never goes to AI (final review I-1): set aside from
  -- Layer 1, Layer 2 and Pulse. Never view-once (final review M-4).
  NEW.message_analysis_skipped := true;
  NEW.is_view_once := false;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS validate_message_contact_share ON public.messages;
CREATE TRIGGER validate_message_contact_share
BEFORE INSERT ON public.messages
FOR EACH ROW
WHEN (NEW.media_type = 'contact' OR NEW.contact_card IS NOT NULL)
EXECUTE FUNCTION public.validate_message_contact_share();

-- Restated from 20270110100700 (its only definition) with one line added:
-- a plan share is set aside from the AI message analysis (Contacts final
-- review I-1). Its trigger and grants (20270110100710) are unchanged.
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
  -- Contacts final review I-1: a plan share (its text is the plan's title)
  -- is set aside from the AI message analysis, like a contact.
  NEW.message_analysis_skipped := true;
  RETURN NEW;
END;
$$;

-- A deleted message keeps no file name or size (20270110100600), no plan
-- link or card (20270110100700), and no contact card.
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
    NEW.contact_card := NULL;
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
      -- A shared contact (20270110100800): name, role, phones, emails.
      'contact', CASE WHEN p.deleted_at IS NULL AND NOT p.is_view_once AND p.media_type = 'contact' THEN p.contact_card END,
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

INSERT INTO public.feature_flags (key, enabled) VALUES ('chat_contact_sharing', true)
ON CONFLICT (key) DO NOTHING;

COMMIT;
