-- Send location, phase 1: the picker (spec 2026-12-11-send-location-design).
--
-- The picker sends through the existing 'place' message and place_updates
-- row; this migration only tightens what already exists:
--   * post_place_update restated from 20261127100070 (its last definition),
--     same signature and grants, with three changes:
--       - Spec 3a parity: the relationship must be active (a paused or ended
--         space refuses it, as messages_insert_sender_active and
--         place_updates_author_write already do for direct writes; this
--         SECURITY DEFINER function bypassed both).
--       - A place is set aside from the AI message analysis
--         (message_analysis_skipped), like a contact: its text is a place
--         name and its note sits beside a location. Location never reaches
--         AI analysis (spec "Privacy and safety").
--       - The label and note are trimmed; an empty note is stored as NULL.
--   * Deleting a place message (delete_message sets deleted_at; the row
--     stays as a tombstone) now deletes its place_updates row, so the
--     coordinates go with the card. The ON DELETE CASCADE only ever covered
--     a hard delete.
--   * Existing rows: place messages not yet in an AI session are set aside
--     (analysed or not), and the points of already-deleted place messages
--     are removed.
--   * Fix pass (final review): a place's text can't be edited
--     (messages_place_text_guard), and a place row can only be its sender's
--     own place message's, one per message (policy + unique index).
-- Push (process-chat-notification-outbox previewBody), chat search
-- (searchMessages) and the analyse-message backstop are handled in code.
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE OR REPLACE FUNCTION public.post_place_update(p_relationship_id uuid, p_label text, p_note text DEFAULT NULL::text, p_latitude numeric DEFAULT NULL::numeric, p_longitude numeric DEFAULT NULL::numeric, p_city text DEFAULT NULL::text, p_country text DEFAULT NULL::text)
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
  INSERT INTO public.messages (
    relationship_id, sender_id, client_message_id,
    content, media_type, source, message_analysis_skipped
  )
  VALUES (
    p_relationship_id, v_user_id, gen_random_uuid(),
    v_label, 'place', 'native', true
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

REVOKE ALL ON FUNCTION public.post_place_update(uuid, text, text, numeric, numeric, text, text)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.post_place_update(uuid, text, text, numeric, numeric, text, text)
  TO authenticated;

-- A deleted place message keeps no point.
CREATE OR REPLACE FUNCTION public.messages_place_point_on_delete()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  DELETE FROM public.place_updates WHERE message_id = NEW.id;
  RETURN NULL;
END;
$$;

REVOKE ALL ON FUNCTION public.messages_place_point_on_delete() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS messages_place_point_on_delete ON public.messages;
CREATE TRIGGER messages_place_point_on_delete
AFTER UPDATE OF deleted_at ON public.messages
FOR EACH ROW
WHEN (NEW.media_type = 'place' AND NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL)
EXECUTE FUNCTION public.messages_place_point_on_delete();

-- Fix pass (final review M-2): a place's words are its name, set with its
-- point; rewriting them would leave the card and its point saying two
-- things (and keep the old name in the edit history). edit_message is not
-- restated: this guard refuses any change of a standing place's text, with
-- edit_message's own error. delete_message's tombstone is allowed.
CREATE OR REPLACE FUNCTION public.messages_place_text_guard()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  IF NEW.deleted_at IS NULL AND NEW.content IS DISTINCT FROM OLD.content THEN
    RAISE EXCEPTION 'not_editable' USING ERRCODE = '42501';
  END IF;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.messages_place_text_guard() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS messages_place_text_guard ON public.messages;
CREATE TRIGGER messages_place_text_guard
BEFORE UPDATE OF content ON public.messages
FOR EACH ROW
WHEN (OLD.media_type = 'place')
EXECUTE FUNCTION public.messages_place_text_guard();

-- Fix pass (final review M-4): a place row belongs to its sender's own
-- place message, one row per message. The old policy checked only the
-- author and the couple, so the partner could attach a second row to my
-- place message (and the bubble's single-row read then failed). Clients
-- never needed a direct write (post_place_update is SECURITY DEFINER), but
-- the policy stays, narrowed, for parity with place_updates_author_delete.
DELETE FROM public.place_updates pu
 USING public.messages m
 WHERE pu.message_id = m.id
   AND pu.user_id <> m.sender_id;
DELETE FROM public.place_updates pu
 WHERE pu.message_id IS NOT NULL
   AND EXISTS (SELECT 1 FROM public.place_updates older
                WHERE older.message_id = pu.message_id
                  AND (older.created_at, older.id) < (pu.created_at, pu.id));
CREATE UNIQUE INDEX IF NOT EXISTS place_updates_one_per_message
  ON public.place_updates (message_id) WHERE message_id IS NOT NULL;

DROP POLICY IF EXISTS place_updates_author_write ON public.place_updates;
CREATE POLICY place_updates_author_write ON public.place_updates
  FOR INSERT TO authenticated
  WITH CHECK (
    user_id = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.relationships r
       WHERE r.id = place_updates.relationship_id
         AND (r.user_a = auth.uid() OR r.user_b = auth.uid())
         AND r.chat_archived_at IS NULL
         AND r.status = 'active')
    AND message_id IS NOT NULL
    AND EXISTS (
      SELECT 1 FROM public.messages m
       WHERE m.id = place_updates.message_id
         AND m.sender_id = auth.uid()
         AND m.relationship_id = place_updates.relationship_id
         AND m.media_type = 'place'
         AND m.deleted_at IS NULL)
  );

-- Existing rows. Fix pass (final review M-6): a place already through the
-- per-message analysis but not yet in a session would still enter the next
-- session's transcript (analyse-session reads done, not-skipped rows with
-- no session), so every place not yet in a session is set aside.
UPDATE public.messages
   SET message_analysis_skipped = true
 WHERE media_type = 'place'
   AND included_in_session_id IS NULL
   AND NOT message_analysis_skipped;

DELETE FROM public.place_updates pu
 USING public.messages m
 WHERE pu.message_id = m.id
   AND m.media_type = 'place'
   AND m.deleted_at IS NOT NULL;

COMMIT;
