-- Planning workspace Round 5, Task 5
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round5.md):
-- the weekly "How's it going?" check-in. Off by default (payload.checkin on
-- the goal's progress block). Each of you adds one line and a feeling, one
-- per goal per local week (Monday start), editable that week. The check-ins
-- are the goal's story, read by both through the block object. No push, no
-- activity, never counted (no streaks). Your own check-ins join Download
-- my data. planning_v2_block_object and export_bundle are re-created from
-- their live definitions.
BEGIN;

CREATE TABLE IF NOT EXISTS public.planning_goal_checkins (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  relationship_id uuid NOT NULL REFERENCES public.relationships (id) ON DELETE CASCADE,
  block_id        uuid NOT NULL REFERENCES public.planning_blocks (id) ON DELETE CASCADE,
  user_id         uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  week_start      date NOT NULL,
  line            text NOT NULL CHECK (char_length(line) BETWEEN 1 AND 140),
  feeling         text NOT NULL CHECK (feeling IN ('great', 'good', 'okay', 'hard')),
  created_at      timestamptz NOT NULL DEFAULT clock_timestamp(),
  updated_at      timestamptz NOT NULL DEFAULT clock_timestamp(),
  UNIQUE (block_id, user_id, week_start)
);
ALTER TABLE public.planning_goal_checkins ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.planning_v2_checkin_object(p public.planning_goal_checkins)
RETURNS jsonb LANGUAGE sql STABLE SET search_path = public AS $$
  SELECT jsonb_build_object('id', p.id, 'user_id', p.user_id, 'week_start', p.week_start,
    'line', p.line, 'feeling', p.feeling, 'created_at', p.created_at, 'updated_at', p.updated_at);
$$;

CREATE OR REPLACE FUNCTION public.save_planning_goal_checkin(p_block_id uuid, p_line text, p_feeling text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_b     public.planning_blocks;
  v_tpl   boolean;
  v_actor uuid;
  v_line  text := btrim(coalesce(p_line, ''));
  v_row   public.planning_goal_checkins;
BEGIN
  SELECT b.* INTO v_b FROM public.planning_blocks b WHERE b.id = p_block_id AND b.deleted_at IS NULL;
  IF v_b.id IS NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_actor := public.planning_v2_actor(v_b.relationship_id);
  SELECT is_template INTO v_tpl FROM public.planning_entries WHERE id = v_b.entry_id;
  IF v_b.block_type <> 'progress' OR v_tpl OR (v_b.payload -> 'checkin') IS DISTINCT FROM 'true'::jsonb THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"checkin"}');
  END IF;
  IF char_length(v_line) NOT BETWEEN 1 AND 140 OR v_line ~ '[\r\n]' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"line"}');
  END IF;
  IF coalesce(p_feeling, '') NOT IN ('great', 'good', 'okay', 'hard') THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"feeling"}');
  END IF;
  INSERT INTO public.planning_goal_checkins (relationship_id, block_id, user_id, week_start, line, feeling)
  VALUES (v_b.relationship_id, v_b.id, v_actor,
          public.planning_v2_week_start(public.planning_v2_local_today(v_actor)), v_line, p_feeling)
  ON CONFLICT (block_id, user_id, week_start)
  DO UPDATE SET line = EXCLUDED.line, feeling = EXCLUDED.feeling, updated_at = clock_timestamp()
  RETURNING * INTO v_row;
  PERFORM public.bump_planning_signal(v_b.relationship_id);
  RETURN public.planning_v2_checkin_object(v_row);
END;
$$;

CREATE OR REPLACE FUNCTION public.delete_planning_goal_checkin(p_id uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_row public.planning_goal_checkins;
BEGIN
  SELECT * INTO v_row FROM public.planning_goal_checkins WHERE id = p_id;
  IF v_row.id IS NULL OR v_row.user_id IS DISTINCT FROM auth.uid() THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_actor(v_row.relationship_id);
  DELETE FROM public.planning_goal_checkins WHERE id = p_id;
  PERFORM public.bump_planning_signal(v_row.relationship_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.planning_v2_block_object(p_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT jsonb_build_object(
    'id', b.id, 'block_type', b.block_type, 'sort_key', b.sort_key,
    'payload', b.payload, 'plain_text', b.plain_text,
    'date_start', b.date_start, 'date_end', b.date_end,
    'target_minor', b.target_minor, 'target_currency', b.target_currency,
    'version', b.version, 'updated_at', b.updated_at,
    'computed', public.planning_v2_block_computed(b),
    'items', coalesce((
      SELECT jsonb_agg(public.planning_v2_item_object(i.id) ORDER BY i.sort_key, i.id)
      FROM public.planning_block_items i WHERE i.block_id = b.id AND i.deleted_at IS NULL
        -- Round 5: a goal embeds its newest 60 contributions (it can hold 5,000).
        AND (b.block_type <> 'progress' OR i.id IN (
          SELECT n.id FROM public.planning_block_items n WHERE n.block_id = b.id AND n.deleted_at IS NULL
          ORDER BY n.created_at DESC, n.id DESC LIMIT 60))), '[]'::jsonb))
  || CASE WHEN b.block_type = 'progress' THEN jsonb_build_object('items_more', (
       SELECT count(*) > 60 FROM public.planning_block_items n WHERE n.block_id = b.id AND n.deleted_at IS NULL))
     ELSE '{}'::jsonb END
  || CASE WHEN b.block_type = 'wishlist' THEN jsonb_build_object(
       'ideas', coalesce((
         SELECT jsonb_agg(public.planning_v2_wish_idea_object(d) ORDER BY d.created_at, d.id)
         FROM public.planning_wish_ideas d WHERE d.block_id = b.id AND d.author = auth.uid()), '[]'::jsonb),
       'wish_notices', coalesce((
         SELECT jsonb_agg(jsonb_build_object('id', n.id, 'wisher', n.wisher, 'text', n.wish_text,
                                             'created_at', n.created_at) ORDER BY n.created_at, n.id)
         FROM public.planning_wish_notices n WHERE n.block_id = b.id AND n.user_id = auth.uid()), '[]'::jsonb))
     ELSE '{}'::jsonb END
  -- A shopping list: the aisles the couple moved things to (Round 3).
  || CASE WHEN b.block_type = 'checklist' AND b.payload ->> 'mode' = 'groceries' THEN jsonb_build_object(
       'aisle_memory', coalesce((
         SELECT jsonb_object_agg(g.item_key, g.aisle) FROM public.planning_grocery_aisles g
         WHERE g.entry_id = b.entry_id), '{}'::jsonb),
       -- The open "I'm at the shop" trip, or null (Task 3).
       'shop_trip', public.planning_v2_shop_trip_object(b.id))
     ELSE '{}'::jsonb END
  -- Round 5: a goal's story (the weekly check-ins, both people's, newest
  -- 52) and the reader's own check-in for this week. No counts.
  || CASE WHEN b.block_type = 'progress' THEN jsonb_build_object(
       'checkins', coalesce((
         SELECT jsonb_agg(public.planning_v2_checkin_object(k) ORDER BY k.week_start DESC, k.created_at DESC)
         FROM (SELECT * FROM public.planning_goal_checkins c WHERE c.block_id = b.id
               ORDER BY c.week_start DESC, c.created_at DESC LIMIT 52) k), '[]'::jsonb),
       'checkin_mine_this_week', (
         SELECT c.id FROM public.planning_goal_checkins c
         WHERE c.block_id = b.id AND c.user_id = auth.uid()
           AND c.week_start = public.planning_v2_week_start(public.planning_v2_local_today(auth.uid()))))
     ELSE '{}'::jsonb END
  FROM public.planning_blocks b WHERE b.id = p_id;
$function$;

CREATE OR REPLACE FUNCTION public.export_bundle(p_user_id uuid, p_relationship_ids uuid[] DEFAULT NULL::uuid[])
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  v_rels jsonb := '[]'::jsonb;
  v_ids uuid[] := coalesce(p_relationship_ids, public.export_open_relationships(p_user_id));
  v_n int;
BEGIN
  FOR v_n IN 1 .. coalesce(array_length(v_ids, 1), 0) LOOP
    v_rels := v_rels || jsonb_build_array(
      jsonb_build_object('name', 'relationship-' || v_n, 'chat_folder', 'relationship-' || v_n || '/chat')
      || public.export_relationship(p_user_id, v_ids[v_n]));
  END LOOP;

  RETURN jsonb_build_object(
    'format', 'attune-export', 'version', 1, 'generated_at', now(),
    'relationships', v_rels,
    'personal', jsonb_build_object(
      -- Spec 7 (review I6): notes I kept (by ref, under the chapter they
      -- came from), the dates I hid, and a quiet state if one is on.
      'appreciation_jar', coalesce((SELECT jsonb_agg(jsonb_build_object(
        'relationship', 'relationship-' || array_position(v_ids, m.relationship_id),
        'ref', left(md5(m.id::text), 12), 'text', m.content, 'saved_at', j.saved_at) ORDER BY j.saved_at)
        FROM public.appreciation_jar j JOIN public.messages m ON m.id = j.message_id
        WHERE j.user_id = p_user_id AND m.deleted_at IS NULL
          AND array_position(v_ids, m.relationship_id) IS NOT NULL), '[]'::jsonb),
      'hidden_periods', coalesce((SELECT jsonb_agg(jsonb_build_object(
        'starts_on', h.starts_on, 'ends_on', h.ends_on) ORDER BY h.starts_on)
        FROM public.hidden_periods h WHERE h.user_id = p_user_id), '[]'::jsonb),
      'quiet_state', (SELECT jsonb_build_object('kind', q.kind, 'until', q.until)
        FROM public.quiet_states q WHERE q.user_id = p_user_id AND q.until > now()),
      -- Sync audit M-9: my own settings — my time zone, my own seen-receipt
      -- choice per chapter (never the partner's), my signed-in devices.
      'settings', jsonb_build_object(
        'timezone', (SELECT u.timezone FROM public.users u WHERE u.id = p_user_id),
        'seen_receipts', coalesce((SELECT jsonb_agg(jsonb_build_object(
            'relationship', 'relationship-' || array_position(v_ids, sp.relationship_id),
            'seen_on', sp.seen_on) ORDER BY array_position(v_ids, sp.relationship_id))
          FROM public.seen_receipt_prefs sp
          WHERE sp.user_id = p_user_id AND array_position(v_ids, sp.relationship_id) IS NOT NULL), '[]'::jsonb),
        'devices', coalesce((SELECT jsonb_agg(jsonb_build_object(
            'label', d.label, 'platform', d.platform, 'updated_at', d.updated_at) ORDER BY d.updated_at)
          FROM public.session_devices d WHERE d.user_id = p_user_id), '[]'::jsonb),
        -- Spec 1 W5 (§4.3 W5): my date of birth (in my own export only),
        -- the way I use Attune, and my journal reminder.
        'birth_date', (SELECT ab.birth_date FROM public.account_birthdates ab WHERE ab.user_id = p_user_id),
        'path', (SELECT u.path FROM public.users u WHERE u.id = p_user_id),
        'journal_reminder', (SELECT jsonb_build_object(
            'enabled', jr.enabled, 'iso_weekday', jr.iso_weekday, 'local_time', jr.local_time)
          FROM public.journal_reminder_settings jr WHERE jr.user_id = p_user_id)),
      'insights', coalesce((SELECT jsonb_agg(jsonb_build_object(
        'type', i.insight_type, 'text', i.insight_body, 'at', i.created_at) ORDER BY i.created_at)
        FROM public.personal_insights i WHERE i.user_id = p_user_id), '[]'::jsonb),
      -- Content-free by design: no translated text is ever stored.
      'translator_use', coalesce((SELECT jsonb_agg(jsonb_build_object(
        'at', t.used_at, 'need', t.core_need_identified, 'chose_rewrite', t.chose_rewrite) ORDER BY t.used_at)
        FROM public.translator_logs t WHERE t.user_id = p_user_id), '[]'::jsonb),
      'weekly_checkins', coalesce((SELECT jsonb_agg(jsonb_build_object(
        'week_ending', w.week_ending, 'communication', w.communication_rating,
        'connection', w.connection_rating, 'conflict_health', w.conflict_health_rating,
        'alignment', w.alignment_rating) ORDER BY w.week_ending)
        -- safety_rating is never exported (D.2: the safety check never is;
        -- plan review C1).
        FROM public.weekly_checkins w WHERE w.user_id = p_user_id), '[]'::jsonb),
      'journal', coalesce((SELECT jsonb_agg(jsonb_build_object(
        'title', e.title, 'prompt', e.prompt_used, 'created_at', e.created_at,
        'blocks', coalesce((SELECT jsonb_agg(jsonb_build_object(
          'kind', b.kind, 'text', b.plain_text,
          'photo', CASE WHEN b.kind = 'photo' AND b.payload->>'path' IS NOT NULL
                        THEN 'media/' || public.export_file_name('journal', b.payload->>'path') END) ORDER BY b.position)
          FROM public.reflection_journal_blocks b WHERE b.entry_id = e.id), '[]'::jsonb)) ORDER BY e.created_at)
        FROM public.reflection_journal_entries e WHERE e.user_id = p_user_id AND e.deleted_at IS NULL), '[]'::jsonb),
      'healing', coalesce((SELECT jsonb_agg(jsonb_build_object(
        'breakup_at', h.breakup_at, 'reflection_answers', h.reflection_answers,
        'readiness_answers', (SELECT jsonb_agg(ra.answers ORDER BY ra.submitted_at)
                              FROM public.healing_readiness_attempts ra WHERE ra.journey_id = h.id)) ORDER BY h.created_at)
        FROM public.healing_journeys h WHERE h.user_id = p_user_id), '[]'::jsonb),
      'quiz_responses', coalesce((SELECT jsonb_agg(jsonb_build_object(
        'quiz', q.quiz_type, 'answers', q.responses, 'result', q.result_type,
        'result_data', q.result_data, 'at', q.completed_at) ORDER BY q.completed_at)
        FROM public.quiz_responses q WHERE q.user_id = p_user_id), '[]'::jsonb),
      'profile', (SELECT jsonb_build_object(
        'attachment', p.attachment_style, 'love_languages', p.love_languages,
        'communication', p.communication_style, 'conflict', p.conflict_style)
        FROM public.psych_profiles p WHERE p.user_id = p_user_id),
      'profile_history', coalesce((SELECT jsonb_agg(jsonb_build_object(
        'quiz', h.quiz_type, 'result', h.result_type, 'at', h.recorded_at) ORDER BY h.recorded_at)
        FROM public.psych_profile_history h WHERE h.user_id = p_user_id), '[]'::jsonb),
      'onboarding', (SELECT jsonb_build_object('answers', o.attachment_answers, 'anchors', o.anchors)
        FROM public.onboarding_profiles o WHERE o.user_id = p_user_id),
      -- Planning Round 2 (owner 2026-12-05): my own side of Wishlist gifts —
      -- the wishes I'm getting, my private ideas and my notices. Only rows
      -- where I am the claimer / author / recipient: never a claim or idea
      -- someone else made on my wishes.
      'planning_gifts', jsonb_build_object(
        'gifts_im_getting', coalesce((SELECT jsonb_agg(jsonb_build_object(
            'relationship', 'relationship-' || array_position(v_ids, i.relationship_id),
            'plan', e.title, 'wish', i.text, 'claimed_at', c.claimed_at, 'given_at', i.wish_given_at)
            ORDER BY c.claimed_at, i.id)
          FROM public.planning_wish_claims c
          JOIN public.planning_block_items i ON i.id = c.item_id
          JOIN public.planning_blocks b ON b.id = i.block_id
          JOIN public.planning_entries e ON e.id = b.entry_id
          WHERE c.claimer = p_user_id AND array_position(v_ids, i.relationship_id) IS NOT NULL), '[]'::jsonb),
        'ideas', coalesce((SELECT jsonb_agg(jsonb_build_object(
            'relationship', 'relationship-' || array_position(v_ids, d.relationship_id),
            'plan', e.title, 'text', d.text, 'url', d.url, 'amount_minor', d.amount_minor,
            'currency', CASE WHEN d.amount_minor IS NOT NULL THEN e.currency END,
            'notes', d.notes, 'from_wish', d.from_wish, 'created_at', d.created_at, 'updated_at', d.updated_at)
            ORDER BY d.created_at, d.id)
          FROM public.planning_wish_ideas d
          JOIN public.planning_blocks b ON b.id = d.block_id
          JOIN public.planning_entries e ON e.id = b.entry_id
          WHERE d.author = p_user_id AND array_position(v_ids, d.relationship_id) IS NOT NULL), '[]'::jsonb),
        'notices', coalesce((SELECT jsonb_agg(jsonb_build_object(
            'relationship', 'relationship-' || array_position(v_ids, n.relationship_id),
            'wish', n.wish_text, 'at', n.created_at) ORDER BY n.created_at, n.id)
          FROM public.planning_wish_notices n
          WHERE n.user_id = p_user_id AND array_position(v_ids, n.relationship_id) IS NOT NULL), '[]'::jsonb)),
      -- Planning Round 5: my own weekly goal check-ins (never the partner's).
      'planning_checkins', coalesce((SELECT jsonb_agg(jsonb_build_object(
          'relationship', 'relationship-' || array_position(v_ids, k.relationship_id),
          'plan', e.title, 'goal', b.payload ->> 'title', 'week_start', k.week_start,
          'line', k.line, 'feeling', k.feeling) ORDER BY k.week_start, k.created_at)
        FROM public.planning_goal_checkins k
        JOIN public.planning_blocks b ON b.id = k.block_id
        JOIN public.planning_entries e ON e.id = b.entry_id
        WHERE k.user_id = p_user_id AND array_position(v_ids, k.relationship_id) IS NOT NULL), '[]'::jsonb),
      'my_questions', coalesce((
        SELECT jsonb_agg(x) FROM (
          SELECT jsonb_build_object('game', 'this_or_that', 'question', c.question_text,
                                    'a', c.option_a, 'b', c.option_b) AS x
          FROM public.custom_this_or_that_questions c WHERE c.user_id = p_user_id
          UNION ALL
          SELECT jsonb_build_object('game', 'truth_or_dare', 'type', c.question_type, 'question', c.content)
          FROM public.custom_truth_or_dare_questions c WHERE c.user_id = p_user_id) q), '[]'::jsonb)
    )
  );
END;
$function$;

COMMIT;
