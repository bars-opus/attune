-- Games inside the chat, review M-1, M-9 and M-10
-- (docs/reviews/2026-12-06-games-in-chat-review.md). Each function is
-- restated from its live definition with one addition; nothing else moves.
--
-- M-1. edit_message refused appreciation and pause messages but not a game
-- card: an edit replaced the card's label and reply-quote text and showed
-- "Edited". delete_message nulled media_type but kept game_session_id,
-- which messages_game_session_shape_check refuses, so it failed with 23514
-- ("Couldn't delete") every time. Both now refuse media_type 'game' and
-- 'game_trail' with their ordinary error (not_editable / not_deletable).
-- The app no longer offers either on a game card.
--
-- M-9. game_invite_accept checked membership only: the inviter could accept
-- their own invitation, and any game type was accepted, so a Snakes and
-- Ladders invitation accepted here became 'active' with no turn. It now
-- refuses the inviter (FORBIDDEN, while the session is 'invited'; accepting
-- a game already in play stays idempotent) and any type that is not
-- invitable or has its own accept (INVALID_INPUT). game_invite_decline is
-- unchanged: it is also how the inviter withdraws an invitation.
--
-- M-10. mark_thirty_six_questions_seen (SECURITY DEFINER, executable by
-- authenticated) had no caller check: anyone who knew a relationship id
-- could steer which questions that couple's later chapters draw, an
-- ex-partner included. It now answers only a current member of an active
-- couple (relationship_active_for_me), as its two siblings do since
-- 20261213100050. No client or function calls it today.

-- M-1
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

CREATE OR REPLACE FUNCTION public.delete_message(p_message_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_uid uuid := auth.uid();
  v_locked_id uuid;
  v_locked_origin text;
  v_media_url text;
  v_thumbnail_url text;
  v_updated_id uuid;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '42501';
  END IF;

  -- Lock BEFORE the ownership/window check (Checklist 2.16); the media keys
  -- are read under the same lock so a concurrent delete cannot read them
  -- after this transaction has already nulled them.
  SELECT id, message_origin, media_url, media_thumbnail_url
    INTO v_locked_id, v_locked_origin, v_media_url, v_thumbnail_url
  FROM public.messages
  WHERE id = p_message_id
  FOR UPDATE;

  UPDATE public.messages
  SET content = NULL,
      media_url = NULL,
      media_type = NULL,
      media_thumbnail_url = NULL,
      deleted_at = now(),
      assistant_payload = CASE
        WHEN v_locked_origin = 'attune_assist' THEN NULL
        ELSE assistant_payload
      END,
      message_origin = CASE
        WHEN v_locked_origin = 'attune_assist' THEN 'user'
        ELSE message_origin
      END
  WHERE id = p_message_id
    AND sender_id = v_uid
    AND deleted_at IS NULL
    AND created_at > now() - interval '5 minutes'
    -- Chat review #19 (20261019110320): a system notice is never erased by
    -- the member it is attributed to. Kept verbatim.
    AND NOT messages.is_system_notice
    -- Games review M-1 (20261214100400): a game card and its trail are not
    -- deleted by a member. (Nulling a card's media_type broke
    -- messages_game_session_shape_check, so the delete failed with a 23514
    -- every time; it is now refused plainly as not_deletable.)
    AND COALESCE(messages.media_type, '') NOT IN ('game', 'game_trail')
    AND EXISTS (
      SELECT 1 FROM public.relationships r
      WHERE r.id = messages.relationship_id
        AND r.status = 'active'
        AND r.chat_archived_at IS NULL
    )
  RETURNING id INTO v_updated_id;

  IF v_updated_id IS NULL THEN
    RAISE EXCEPTION 'not_deletable' USING ERRCODE = '42501';
  END IF;

  -- Only after the tombstone is committed to this transaction: a rejected
  -- delete must never queue someone else's media.
  -- Final review M4: older rows may carry the bucket-prefixed form
  -- ('message-media/<key>', which the client tolerates); queued as-is the
  -- deletion worker would look for a non-existent object and the bytes
  -- would stay. A leading 'message-media/' is stripped before queueing.
  PERFORM public.queue_media_deletion(
    'message-media', regexp_replace(v_media_url, '^message-media/', ''));
  PERFORM public.queue_media_deletion(
    'message-media', regexp_replace(v_thumbnail_url, '^message-media/', ''));

  IF v_locked_origin = 'attune_assist' THEN
    DELETE FROM public.ai_assist_planning_links WHERE message_id = p_message_id;
  END IF;
END;
$function$;

-- M-9
CREATE OR REPLACE FUNCTION public.game_invite_accept(p_session_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_user uuid := auth.uid();
  v_session record;
  v_is_member boolean;
BEGIN
  IF v_user IS NULL THEN
    RETURN public.game_invite_error('UNAUTHORIZED');
  END IF;
  IF p_session_id IS NULL THEN
    RETURN public.game_invite_error('INVALID_INPUT');
  END IF;

  -- Locked for update: two taps racing must not both move the row.
  SELECT * INTO v_session
    FROM public.game_sessions
   WHERE id = p_session_id
   FOR UPDATE;
  IF NOT FOUND THEN
    RETURN public.game_invite_error('NOT_FOUND');
  END IF;

  SELECT EXISTS (
    SELECT 1 FROM public.relationships
     WHERE id = v_session.relationship_id
       AND (user_a = v_user OR user_b = v_user)
  ) INTO v_is_member;
  IF NOT v_is_member THEN
    -- Deliberately FORBIDDEN and not NOT_FOUND: membership was already
    -- established as the question, and the row's existence is not a
    -- secret from a signed-in user who guessed a uuid.
    RETURN public.game_invite_error('FORBIDDEN');
  END IF;

  -- Games review M-9 (20261214100400): only a game whose invitation needs
  -- no setup is accepted here. This or That, Paint Ball, Snakes and Ladders
  -- and Word Hunt have their own accept (a Snakes and Ladders game started
  -- here had no turn, so nobody could roll); an unknown type is refused.
  IF NOT public.game_invite_type_allowed(v_session.game_type)
     OR v_session.game_type IN ('this_or_that', 'paint_ball', 'snakes_and_ladders', 'word_hunt') THEN
    RETURN public.game_invite_error('INVALID_INPUT');
  END IF;

  IF v_session.status = 'active' THEN
    RETURN jsonb_build_object('session_id', p_session_id, 'status', 'active');
  END IF;

  -- Games review M-9: the inviter never accepts their own invitation (it
  -- would play both sides of it). Withdrawing it is game_invite_decline.
  IF v_session.initiator_id = v_user THEN
    RETURN public.game_invite_error('FORBIDDEN');
  END IF;
  IF v_session.status <> 'invited' THEN
    RETURN public.game_invite_error('NOT_FOUND');
  END IF;

  UPDATE public.game_sessions
     SET status = 'active',
         started_at = COALESCE(started_at, now())
   WHERE id = p_session_id;

  RETURN jsonb_build_object('session_id', p_session_id, 'status', 'active');
END;
$function$;

-- M-10
CREATE OR REPLACE FUNCTION public.mark_thirty_six_questions_seen(p_relationship_id uuid, p_canonical_question_ids uuid[])
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
  -- Games review M-10: only a current member of an active couple.
  IF NOT public.relationship_active_for_me(p_relationship_id) THEN
    RAISE EXCEPTION 'forbidden' USING ERRCODE = '42501';
  END IF;
  INSERT INTO public.thirty_six_questions_seen (relationship_id, canonical_question_id)
  SELECT p_relationship_id, unnest(p_canonical_question_ids)
  ON CONFLICT (relationship_id, canonical_question_id)
  DO UPDATE SET seen_at = EXCLUDED.seen_at;
END;
$function$;
