-- Planning workspace Round 2, export (owner decision 2026-12-05):
-- "Download my data" gains personal.planning_gifts — the requester's OWN
-- gifts they are getting (wish, plan, claimed/given dates), their OWN private
-- ideas (with notes and price) and their OWN notices. Filtered on the
-- requester as claimer / author / recipient, so claims or ideas others made
-- on the requester's wishes are never included.
-- Body: the live export_bundle (20261102110100_couple_profiles_links.sql)
-- plus the marked 'planning_gifts' key.
-- Grants in 20261206100710_planning_wish_export_grants.sql.

CREATE OR REPLACE FUNCTION public.export_bundle(p_user_id uuid, p_relationship_ids uuid[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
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
$$;
