-- Chat notices that open what they are about (owner 2026-12-11): an event
-- line in the chat ("🎉 Goal reached: …") is tapped to open the thing
-- it is about. The notice carries a small target, written by the server
-- with the notice and never by a client:
--   {"kind": "planning_entry", "entry_id": "<planning_entries.id>"}
-- Only the goal notice has one: the screenshot notice is about nothing to
-- open, and games, places and stories already link through their own
-- columns.

ALTER TABLE public.messages ADD COLUMN IF NOT EXISTS notice_target jsonb;

-- The sync cursor picks the target up like any other visible column, so
-- the backfill below reaches chats already cached on a phone.
CREATE OR REPLACE FUNCTION public.messages_touch_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SET search_path TO 'public'
AS $$
BEGIN
  -- An explicit bump (the reaction touch below) is kept as given.
  IF NEW.updated_at IS DISTINCT FROM OLD.updated_at THEN
    RETURN NEW;
  END IF;
  IF (NEW.content, NEW.media_url, NEW.media_thumbnail_url, NEW.media_type,
      NEW.media_duration_ms, NEW.media_waveform, NEW.media_width, NEW.media_height,
      NEW.delivered_at, NEW.read_receipt_at, NEW.deleted_at, NEW.edited_at,
      NEW.viewed_at, NEW.streak_views_remaining, NEW.sort_at,
      NEW.reply_to_message_id, NEW.quoted_text, NEW.is_view_once,
      NEW.is_system_notice, NEW.game_session_id, NEW.story_item_id,
      NEW.message_origin, NEW.assistant_payload, NEW.notice_target)
     IS DISTINCT FROM
     (OLD.content, OLD.media_url, OLD.media_thumbnail_url, OLD.media_type,
      OLD.media_duration_ms, OLD.media_waveform, OLD.media_width, OLD.media_height,
      OLD.delivered_at, OLD.read_receipt_at, OLD.deleted_at, OLD.edited_at,
      OLD.viewed_at, OLD.streak_views_remaining, OLD.sort_at,
      OLD.reply_to_message_id, OLD.quoted_text, OLD.is_view_once,
      OLD.is_system_notice, OLD.game_session_id, OLD.story_item_id,
      OLD.message_origin, OLD.assistant_payload, OLD.notice_target) THEN
    NEW.updated_at := now();
  END IF;
  RETURN NEW;
END;
$$;

-- Clients may not write a target: only server-written notices carry one.
CREATE OR REPLACE FUNCTION public.messages_system_notice_guard()
RETURNS trigger LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
  IF current_user IN ('authenticated', 'anon') AND (
       (NEW.is_system_notice
        AND (TG_OP = 'INSERT' OR OLD.is_system_notice IS DISTINCT FROM NEW.is_system_notice))
       OR (NEW.notice_target IS NOT NULL
           AND (TG_OP = 'INSERT' OR OLD.notice_target IS DISTINCT FROM NEW.notice_target))) THEN
    RAISE EXCEPTION 'system_notice:server_only';
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS messages_system_notice_guard ON public.messages;
CREATE TRIGGER messages_system_notice_guard
  BEFORE INSERT OR UPDATE OF is_system_notice, notice_target ON public.messages
  FOR EACH ROW EXECUTE FUNCTION public.messages_system_notice_guard();

-- The goal notice now says which goal (latest definition was
-- 20261209100500_planning_goal_celebration.sql; only the INSERT changes).
CREATE OR REPLACE FUNCTION public.planning_v2_maybe_celebrate(p_entry_id uuid, p_actor uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE v_entry public.planning_entries; v_seed text;
BEGIN
  SELECT * INTO v_entry FROM public.planning_entries WHERE id = p_entry_id;
  SELECT seed_key INTO v_seed FROM public.planning_categories WHERE id = v_entry.category_id;
  IF v_entry.id IS NULL OR v_entry.celebrated_at IS NOT NULL OR v_entry.is_template OR v_seed IS DISTINCT FROM 'goals'
     OR p_actor IS NULL THEN
    RETURN;
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.planning_blocks b, LATERAL (SELECT public.planning_v2_block_computed(b) AS c) x
    WHERE b.entry_id = p_entry_id AND b.block_type = 'progress' AND b.deleted_at IS NULL
      AND coalesce(b.payload ->> 'mode', 'numeric') <> 'habit'   -- Round 5: a habit never reaches
      AND CASE WHEN x.c ->> 'mode' = 'checklist'
               THEN (x.c ->> 'total')::int > 0 AND (x.c ->> 'done')::int = (x.c ->> 'total')::int
               ELSE coalesce(b.target_minor, 0) > 0 AND (x.c ->> 'current')::bigint >= b.target_minor END) THEN
    RETURN;
  END IF;
  -- Spec 7 (B9, A9; plan review I1): no goal notice while either member is
  -- quiet (it is shared, so it goes for both and says nothing about who),
  -- and none later either: the goal counts as celebrated.
  IF EXISTS (SELECT 1 FROM public.relationships r
             WHERE r.id = v_entry.relationship_id
               AND (public.user_is_quiet(r.user_a) OR public.user_is_quiet(r.user_b))) THEN
    UPDATE public.planning_entries SET celebrated_at = clock_timestamp() WHERE id = p_entry_id;
    -- Round 5: and no celebration in the app later, for either of you.
    INSERT INTO public.planning_goal_celebration_seen (entry_id, user_id)
    SELECT p_entry_id, u FROM public.relationships r, unnest(ARRAY[r.user_a, r.user_b]) u
    WHERE r.id = v_entry.relationship_id AND u IS NOT NULL
    ON CONFLICT DO NOTHING;
    RETURN;
  END IF;
  INSERT INTO public.messages (id, relationship_id, sender_id, client_message_id, content,
                               is_system_notice, message_analysis_skipped, source, created_at,
                               notice_target)
  VALUES (gen_random_uuid(), v_entry.relationship_id, p_actor, gen_random_uuid(),
          '🎉 Goal reached: ' || v_entry.title, true, true, 'native', clock_timestamp(),
          -- Tapping the notice in the chat opens the goal's plan.
          jsonb_build_object('kind', 'planning_entry', 'entry_id', v_entry.id));
  UPDATE public.planning_entries SET celebrated_at = clock_timestamp() WHERE id = p_entry_id;
END;
$function$;

-- Goal notices already in chats: matched to their goal by the couple and
-- the title, the goal celebrated nearest the notice when titles repeat.
-- Notices whose goal is gone (or the old v1 "Goal completed" ones) stay
-- plain text.
UPDATE public.messages m
SET notice_target = jsonb_build_object('kind', 'planning_entry', 'entry_id', t.entry_id)
FROM (
  SELECT DISTINCT ON (m2.id) m2.id AS message_id, e.id AS entry_id
  FROM public.messages m2
  JOIN public.planning_entries e
    ON e.relationship_id = m2.relationship_id
   AND m2.content = '🎉 Goal reached: ' || e.title
   AND e.celebrated_at IS NOT NULL
  WHERE m2.is_system_notice AND m2.notice_target IS NULL AND m2.deleted_at IS NULL
  ORDER BY m2.id, abs(extract(epoch FROM (e.celebrated_at - m2.created_at)))
) t
WHERE m.id = t.message_id;
