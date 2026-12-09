-- The Family feature is gone from the app (owner 2026-12-08): no screen
-- adds, edits or lists family members, and nothing reads them. This drops
-- what was left in the database (owner confirmed 2026-12-08):
--   * couple_family_members, its policies and triggers, and
--     upsert_family_member (the only writer);
--   * reminders.family_member_id and its relationship check trigger;
--   * couple_events.about_member_id and together_event_input's attribute
--     (never set by the app);
--   * the family references in export_relationship ("family" key),
--     together_items_for, together_validate_input, create_couple_event and
--     update_couple_event, rewritten from their live bodies with only
--     those lines removed.
-- A birthday reminder a family member made stays: it is an ordinary
-- yearly reminder now.

BEGIN;

-- 1. Functions first, so nothing live names what is dropped below.
CREATE OR REPLACE FUNCTION public.together_validate_input(p_relationship_id uuid, p_actor uuid, e together_event_input, p_existing_owner uuid DEFAULT NULL::uuid)
 RETURNS void
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE v_members uuid[];
BEGIN
  SELECT array_remove(ARRAY[r.user_a, r.user_b], NULL) INTO v_members
  FROM public.relationships r WHERE r.id = p_relationship_id;

  IF e.title IS NULL OR btrim(e.title) = ''
     OR coalesce(e.kind, 'event') NOT IN ('event', 'trip', 'big_day')
     OR e.all_day IS NULL
     OR e.participant_ids IS NULL OR cardinality(e.participant_ids) = 0
     OR NOT (e.participant_ids <@ v_members)
     OR cardinality(ARRAY(SELECT DISTINCT unnest(e.participant_ids))) <> cardinality(e.participant_ids)
     OR (e.tz IS NOT NULL AND NOT EXISTS (SELECT 1 FROM pg_timezone_names WHERE name = e.tz))
     -- busy_only and private events hold only their creator (R9; review fix):
     -- the partner can't be in an event they can't see or leave.
     OR (coalesce(e.visibility, 'shared') <> 'shared' AND e.participant_ids <> ARRAY[p_actor])
     -- a repeat that ends before it starts would never appear
     OR (e.recurrence_until IS NOT NULL AND e.recurrence_until <
          coalesce(e.start_date, (e.starts_at AT TIME ZONE coalesce(e.tz, 'UTC'))::date))
     OR (e.planning_entry_id IS NOT NULL AND NOT EXISTS (
          SELECT 1 FROM public.planning_entries pe
          WHERE pe.id = e.planning_entry_id AND pe.relationship_id = p_relationship_id
            AND pe.deleted_at IS NULL))
  THEN
    PERFORM public.together_fail('invalid_input');
  END IF;

  IF e.owner_id IS NOT NULL AND e.owner_id <> p_actor
     AND e.owner_id IS DISTINCT FROM p_existing_owner THEN
    IF e.owner_id = ANY (v_members) THEN
      PERFORM public.together_fail('owner_handoff');
    END IF;
    PERFORM public.together_fail('invalid_input');
  END IF;
END;
$function$;

CREATE OR REPLACE FUNCTION public.together_items_for(p_actor uuid, p_relationship_id uuid, p_start date, p_end date)
 RETURNS TABLE(item_kind text, item_id uuid, item_date date, starts_at timestamp with time zone, ends_at timestamp with time zone, all_day boolean, tz text, title text, participant_ids uuid[], owner_id uuid, created_by uuid, visibility text, status text, source_ref jsonb)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_actor uuid := p_actor;
  v_members uuid[];
BEGIN
  IF p_start IS NULL OR p_end IS NULL OR p_end < p_start THEN PERFORM public.together_fail('range'); END IF;
  SELECT array_remove(ARRAY[r.user_a, r.user_b], NULL) INTO v_members
  FROM public.relationships r WHERE r.id = p_relationship_id;

  RETURN QUERY
  -- 1. Couple events, one row per day they fall on.
  SELECT 'event'::text, ce.id, occ.d,
    CASE WHEN ce.all_day THEN NULL
         WHEN ce.rrule IS NULL THEN ce.starts_at
         ELSE ((occ.d + (ce.starts_at AT TIME ZONE ce.tz)::time) AT TIME ZONE ce.tz) END,
    CASE WHEN ce.all_day OR ce.ends_at IS NULL THEN NULL
         WHEN ce.rrule IS NULL THEN ce.ends_at
         ELSE ((occ.d + (ce.starts_at AT TIME ZONE ce.tz)::time) AT TIME ZONE ce.tz)
              + (ce.ends_at - ce.starts_at) END,
    ce.all_day, ce.tz,
    CASE WHEN ce.visibility = 'busy_only' AND ce.created_by <> v_actor THEN 'Busy' ELSE ce.title END,
    ce.participant_ids, ce.owner_id, ce.created_by, ce.visibility, ce.status,
    -- 'continuation': a later day of a one-off event spanning days; the
    -- client lists it under item_date rather than under starts_at's day.
    CASE WHEN ce.visibility = 'busy_only' AND ce.created_by <> v_actor
      THEN jsonb_build_object('kind', ce.kind, 'continuation', coalesce(occ.d > together_anchor.d, false))
      ELSE jsonb_build_object(
        'kind', ce.kind, 'continuation', coalesce(occ.d > together_anchor.d, false),
        'note', ce.note, 'location_name', ce.location_name,
        'start_date', ce.start_date, 'end_date', ce.end_date,
        'event_starts_at', ce.starts_at, 'event_ends_at', ce.ends_at,
        'rrule', ce.rrule, 'recurrence_until', ce.recurrence_until,
        'remind_offsets_min', to_jsonb(ce.remind_offsets_min),
        'planning_entry_id', ce.planning_entry_id,
        'owner_proposed_to', ce.owner_proposed_to)
    END
  FROM public.couple_events ce
  CROSS JOIN LATERAL (SELECT CASE WHEN ce.rrule IS NOT NULL THEN NULL::date
                                  WHEN ce.all_day THEN ce.start_date
                                  ELSE (ce.starts_at AT TIME ZONE ce.tz)::date END AS d) together_anchor
  CROSS JOIN LATERAL public.together_event_dates(ce, p_start, p_end) AS occ(d)
  WHERE ce.relationship_id = p_relationship_id AND ce.deleted_at IS NULL
    -- Proposals are not plans until accepted (Phase 2a R3).
    AND ce.status = 'confirmed'
    AND (ce.visibility <> 'private' OR ce.created_by = v_actor)

  UNION ALL
  -- 2. Moments.
  SELECT 'moment'::text, te.id, te.occurred_at, NULL::timestamptz, NULL::timestamptz,
    true, NULL::text, te.title, ARRAY[te.logged_by], NULL::uuid, te.logged_by,
    te.visibility, 'confirmed'::text,
    jsonb_build_object('event_type', te.event_type, 'mood_score', te.mood_score, 'note', te.note)
  FROM public.timeline_events te
  WHERE te.relationship_id = p_relationship_id AND te.deleted_at IS NULL
    AND te.occurred_at BETWEEN p_start AND p_end
    -- A private conflict is its logger's alone (Phase 4 R7).
    AND (te.visibility = 'shared' OR te.logged_by = v_actor)

  UNION ALL
  -- 3. Reminders.
  SELECT DISTINCT 'reminder'::text, r.id, x.day, NULL::timestamptz, NULL::timestamptz,
    true, NULL::text, r.title, v_members, NULL::uuid, r.created_by,
    'shared'::text, 'confirmed'::text,
    jsonb_build_object('reminder_type', r.reminder_type, 'recurrence', r.recurrence,
      'linked_timeline_event_id', r.linked_timeline_event_id, 'note', r.note)
  FROM public.reminders r
  CROSS JOIN LATERAL (SELECT (r.remind_at AT TIME ZONE 'UTC')::date AS on_day) rd
  CROSS JOIN LATERAL (
    SELECT CASE WHEN r.recurrence = 'yearly' THEN
             make_date(y, extract(month FROM rd.on_day)::int,
               least(extract(day FROM rd.on_day)::int,
                     public.together_last_day(make_date(y, extract(month FROM rd.on_day)::int, 1))))
           ELSE rd.on_day END AS day
    FROM generate_series(extract(year FROM p_start)::int, extract(year FROM p_end)::int) AS y
  ) x
  WHERE r.relationship_id = p_relationship_id
    AND x.day BETWEEN p_start AND p_end

  UNION ALL
  -- 4. Planning date blocks, one row per day (as list_planning_calendar_entries).
  SELECT 'planning_date'::text, e.id, d::date, NULL::timestamptz, NULL::timestamptz,
    true, NULL::text, e.title, v_members, NULL::uuid, NULL::uuid,
    'shared'::text, 'confirmed'::text,
    -- The plan's look (owner 2026-12-08): its category's name, icon and
    -- colour, which template it came from, and an Events plan's kind, so
    -- the Agenda shows each plan as Planning does.
    jsonb_build_object('entry_id', e.id) || jsonb_build_object('category_name', c.name, 'category_icon', c.icon,
      'category_color', c.color, 'category_key', coalesce(c.seed_key, c.gallery_key),
      'event_type', e.event_type)
  FROM public.planning_blocks b
  JOIN public.planning_entries e ON e.id = b.entry_id
  LEFT JOIN public.planning_categories c ON c.id = e.category_id
  CROSS JOIN LATERAL generate_series(
    greatest(b.date_start, p_start), least(coalesce(b.date_end, b.date_start), p_end), interval '1 day') d
  WHERE b.relationship_id = p_relationship_id AND b.block_type = 'date' AND b.deleted_at IS NULL
    AND b.date_start IS NOT NULL AND b.date_start <= p_end
    AND coalesce(b.date_end, b.date_start) >= p_start
    AND e.deleted_at IS NULL AND NOT e.is_template
    AND e.status <> 'archived'  -- Spec 7 (B9 (c)): put away gently

  UNION ALL
  -- 5. Planning to-dos with a due date.
  SELECT 'planning_item'::text, i.id, i.due_date, NULL::timestamptz, NULL::timestamptz,
    true, NULL::text, coalesce(i.text, ''), v_members, NULL::uuid, NULL::uuid,
    'shared'::text, 'confirmed'::text,
    -- block_type: an expense line here is a bill, not a to-do.
    jsonb_build_object('entry_id', e.id, 'is_complete', i.checked_at IS NOT NULL, 'block_type', b.block_type)
      || jsonb_build_object('category_name', c.name, 'category_icon', c.icon,
      'category_color', c.color, 'category_key', coalesce(c.seed_key, c.gallery_key),
      'event_type', e.event_type)
  FROM public.planning_block_items i
  JOIN public.planning_blocks b ON b.id = i.block_id
  JOIN public.planning_entries e ON e.id = b.entry_id
  LEFT JOIN public.planning_categories c ON c.id = e.category_id
  WHERE i.relationship_id = p_relationship_id AND i.deleted_at IS NULL
    AND i.due_date BETWEEN p_start AND p_end
    AND b.deleted_at IS NULL AND e.deleted_at IS NULL AND NOT e.is_template
    AND e.status <> 'archived';  -- Spec 7 (B9 (c))
END;
$function$;

CREATE OR REPLACE FUNCTION public.export_relationship(p_user_id uuid, p_relationship_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  v_rel public.relationships;
  v_i_am_a boolean;
  v_out jsonb;
  v_start date;
BEGIN
  -- Only a relationship the person is in (re-review M6: callers are the
  -- worker's, but the ids are never trusted).
  SELECT * INTO v_rel FROM public.relationships
  WHERE id = p_relationship_id AND p_user_id IN (user_a, user_b);
  IF NOT FOUND THEN RETURN '{}'::jsonb; END IF;
  v_i_am_a := v_rel.user_a = p_user_id;
  v_start := least(v_rel.created_at::date, coalesce(v_rel.started_at, v_rel.created_at::date));

  v_out := jsonb_build_object(
    'status', v_rel.status,
    'started_on', v_rel.started_at,
    'ended_at', v_rel.ended_at,
    'partner_first_name', (
      SELECT CASE WHEN split_part(btrim(u.display_name), ' ', 1) ~ '^\+?[0-9 ()-]*$' THEN NULL
                  ELSE split_part(btrim(u.display_name), ' ', 1) END
      FROM public.users u
      WHERE u.id = CASE WHEN v_i_am_a THEN v_rel.user_b ELSE v_rel.user_a END),

    -- Chat is paged separately (export_chat_page): a long history must
    -- not be one statement or one in-memory value (plan review I7).
    'chat_messages', (SELECT count(*) FROM public.messages m
                      WHERE m.relationship_id = p_relationship_id AND NOT m.is_system_notice
                        AND coalesce(m.media_type, '') <> 'streak'),

    'places', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'from', public.export_who(p_user_id, pu.user_id), 'at', pu.created_at,
        'label', pu.label, 'note', pu.note, 'city', pu.city, 'country', pu.country,
        -- The partner's exact spots over time would be a location history of
        -- them: their pins keep only the place names (plan review I2).
        'latitude', CASE WHEN pu.user_id = p_user_id THEN pu.latitude END,
        'longitude', CASE WHEN pu.user_id = p_user_id THEN pu.longitude END) ORDER BY pu.created_at)
      FROM public.place_updates pu WHERE pu.relationship_id = p_relationship_id
    ), '[]'::jsonb),

    -- Planning: entries, blocks, items. Templates and deleted rows out;
    -- expenses as a flat per-entry list, no totals (D.2, D6).
    'planning', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'title', e.title, 'status', e.status, 'currency', e.currency,
        'created_by', public.export_who(p_user_id, e.created_by), 'created_at', e.created_at,
        'blocks', coalesce((
          SELECT jsonb_agg(jsonb_build_object(
            'type', b.block_type, 'text', b.plain_text,
            'date_start', b.date_start, 'date_end', b.date_end,
            'photos', CASE WHEN b.block_type = 'photo' THEN (
              SELECT jsonb_agg('media/' || public.export_file_name('planning', x.path))
              FROM jsonb_array_elements_text(coalesce(b.payload->'paths', '[]'::jsonb)) AS x(path)) END,
            'url', CASE WHEN b.block_type = 'link' THEN b.payload->>'url' END,
            'created_by', public.export_who(p_user_id, b.created_by),
            'items', coalesce((
              SELECT jsonb_agg(jsonb_build_object(
                'text', it.text, 'section', it.section, 'done', it.checked_at IS NOT NULL,
                'due', it.due_date, 'amount_minor', it.amount_minor, 'currency', it.currency,
                'paid_by', public.export_who(p_user_id, it.paid_by),
                'assigned_to', public.export_who(p_user_id, it.assigned_to),
                'date_start', it.date_start, 'date_end', it.date_end) ORDER BY it.sort_key)
              FROM public.planning_block_items it
              WHERE it.block_id = b.id AND it.deleted_at IS NULL), '[]'::jsonb)
          ) ORDER BY b.sort_key)
          FROM public.planning_blocks b
          WHERE b.entry_id = e.id AND b.deleted_at IS NULL), '[]'::jsonb)
      ) ORDER BY e.created_at)
      FROM public.planning_entries e
      WHERE e.relationship_id = p_relationship_id AND e.deleted_at IS NULL AND NOT e.is_template
    ), '[]'::jsonb),

    -- Calendar: exactly what the person sees (their private items, shared
    -- items, "Busy" for the partner's busy-only; never the partner's private).
    -- Events the person created or that were shared with them (D.2): never
    -- the partner's private or busy-only items (plan review I3). The whole
    -- relationship, not a window (D.3 #5).
    'calendar', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'kind', t.item_kind, 'id', 'c' || t.rank_id, 'date', t.item_date,
        'starts_at', t.starts_at, 'ends_at', t.ends_at, 'all_day', t.all_day,
        'title', t.title, 'visibility', t.visibility,
        'note', t.note, 'location', t.location,
        'recurring', t.recurring, 'continuation', t.continuation,
        'created_by', public.export_who(p_user_id, t.created_by)) ORDER BY t.item_date)
      FROM (
        SELECT ti.*,
               dense_rank() OVER (ORDER BY ti.item_kind, ti.item_id) AS rank_id,
               CASE WHEN ti.item_kind = 'event' THEN ce.note END AS note,
               CASE WHEN ti.item_kind = 'event' THEN ce.location_name END AS location,
               coalesce(ce.rrule IS NOT NULL OR ce.ritual_id IS NOT NULL, false) AS recurring,
               coalesce(NOT ti.all_day AND ti.starts_at IS NOT NULL
                 AND ti.item_date > (ti.starts_at AT TIME ZONE coalesce(ti.tz, 'UTC'))::date, false) AS continuation
        FROM public.together_items_for(p_user_id, p_relationship_id, v_start, current_date + 365) ti
        LEFT JOIN public.couple_events ce ON ti.item_kind = 'event' AND ce.id = ti.item_id
        WHERE ti.item_kind IN ('event', 'reminder', 'planning_date')
          AND NOT (ti.visibility = 'busy_only' AND ti.created_by IS DISTINCT FROM p_user_id)
      ) t
    ), '[]'::jsonb),

    'reminders', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'type', r.reminder_type, 'title', r.title, 'note', r.note,
        'remind_at', r.remind_at, 'recurrence', r.recurrence) ORDER BY r.remind_at)
      FROM public.reminders r WHERE r.relationship_id = p_relationship_id
    ), '[]'::jsonb),

    -- Spec 1 W5 (§4.3 W5): About us, its values and who changed each one
    -- ('me' or 'partner', never an id) and when.
    'about_us', (
      SELECT jsonb_build_object(
        'together_since', cp.together_since,
        'together_since_precision', cp.together_since_precision,
        'stage', cp.stage, 'stage_words', cp.stage_words,
        'ceremonies', cp.ceremonies, 'living', cp.living,
        'children', cp.children, 'child_age_bands', to_jsonb(cp.child_age_bands),
        'anniversary_source', cp.anniversary_source,
        'changes', coalesce((
          SELECT jsonb_agg(jsonb_build_object(
            'field', c.field, 'by', public.export_who(p_user_id, c.by), 'at', c.at) ORDER BY c.at, c.field)
          FROM (VALUES ('together_since', cp.together_since_changed_by, cp.together_since_changed_at),
                       ('stage', cp.stage_changed_by, cp.stage_changed_at),
                       ('ceremonies', cp.ceremonies_changed_by, cp.ceremonies_changed_at),
                       ('living', cp.living_changed_by, cp.living_changed_at),
                       ('children', cp.children_changed_by, cp.children_changed_at),
                       ('anniversary', cp.anniversary_changed_by, cp.anniversary_changed_at)) AS c(field, by, at)
          WHERE c.at IS NOT NULL), '[]'::jsonb))
      FROM public.couple_profiles cp WHERE cp.relationship_id = p_relationship_id),

    -- Spec 2 W9 (§3.9, I-13): the How we met card, each message as both saw it.
    'how_we_met', (SELECT jsonb_agg(jsonb_build_object( -- Spec 2 W9
        'from', public.export_who(p_user_id, (x.v->>'by')::uuid), 'kind', x.v->>'kind', -- Spec 2 W9
        'question', x.v->'question_id', -- Spec 2 W9 (final server fix, M-2): a guided answer keeps its question
        'text', x.v->>'text', 'at', x.v->'at') ORDER BY x.n) -- Spec 2 W9
      FROM public.couple_how_we_met h, jsonb_array_elements(h.items) WITH ORDINALITY AS x(v, n) -- Spec 2 W9
      WHERE h.relationship_id = p_relationship_id), -- Spec 2 W9

    'moments', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'type', t.event_type, 'title', t.title, 'note', t.note, 'on', t.occurred_at,
        'logged_by', public.export_who(p_user_id, t.logged_by),
        -- Spec 7 (B2; review I6): shared through "Share a win".
        'win', CASE WHEN t.is_win THEN true END) ORDER BY t.occurred_at)
      FROM public.timeline_events t
      WHERE t.relationship_id = p_relationship_id AND t.deleted_at IS NULL
        AND (t.visibility = 'shared' OR t.logged_by = p_user_id)
    ), '[]'::jsonb),

    -- The person's own stories only (the partner's are not exportable).
    'my_stories', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'type', s.media_type, 'on', s.occurred_on, 'at', s.created_at,
        'media_file', 'media/' || public.export_story_file_name(s.media_key, s.media_type),
        'place', (SELECT jsonb_build_object('label', sp.label, 'latitude', sp.lat, 'longitude', sp.lng)
                  FROM public.story_places sp WHERE sp.story_item_id = s.id)) ORDER BY s.created_at)
      FROM public.story_items s
      WHERE s.relationship_id = p_relationship_id AND s.author_id = p_user_id AND s.deleted_at IS NULL
    ), '[]'::jsonb),

    -- Shared Pulse history and verdicts (both already saw them); role-free.
    'pulse', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'week_ending', ps.week_ending, 'overall', ps.overall_score,
        'communication', ps.communication, 'connection', ps.connection,
        'conflict_health', ps.conflict_health, 'alignment', ps.alignment,
        'confidence', ps.data_confidence) ORDER BY ps.week_ending)
      FROM public.pulse_scores ps WHERE ps.relationship_id = p_relationship_id
    ), '[]'::jsonb),
    'verdicts', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'period_start', v.period_start, 'period_end', v.period_end,
        'headline', v.headline,
        'strengths', (SELECT jsonb_agg(jsonb_build_object('title', x->>'title', 'body', x->>'body'))
                      FROM jsonb_array_elements(coalesce(v.strengths, '[]'::jsonb)) x),
        'watch_areas', (SELECT jsonb_agg(jsonb_build_object('title', x->>'title', 'body', x->>'body'))
                        FROM jsonb_array_elements(coalesce(v.watch_areas, '[]'::jsonb)) x),
        'one_action', v.one_action, 'disclaimer', v.disclaimer) ORDER BY v.period_start)
      FROM public.verdicts v WHERE v.relationship_id = p_relationship_id AND v.status = 'published'
    ), '[]'::jsonb),

    -- Games: the person's own answers always; the partner's only once the
    -- round revealed them (both answered).
    'game_rounds', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'game', coalesce(gs.game_type, r.game_type, 'love_map'),
        'question', r.question_text_snapshot,
        'at', r.created_at,
        'my_answer', CASE WHEN v_i_am_a THEN r.answer_a ELSE r.answer_b END,
        'partner_answer', CASE WHEN r.both_answered THEN
                            CASE WHEN v_i_am_a THEN r.answer_b ELSE r.answer_a END END) ORDER BY r.created_at)
      FROM public.game_session_rounds r
      LEFT JOIN public.game_sessions gs ON gs.id = r.session_id
      WHERE coalesce(r.relationship_id, gs.relationship_id) = p_relationship_id
        AND (r.answer_a IS NOT NULL OR r.answer_b IS NOT NULL)
    ), '[]'::jsonb),
    'thirty_six_answers', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'question', r.question_text_snapshot,
        'from', public.export_who(p_user_id, a.user_id),
        'answer', a.answer_text, 'at', a.submitted_at) ORDER BY a.submitted_at)
      FROM public.thirty_six_question_answers a
      JOIN public.game_session_rounds r ON r.id = a.round_id
      JOIN public.game_sessions gs ON gs.id = r.session_id
      WHERE gs.relationship_id = p_relationship_id AND NOT coalesce(a.is_removed, false)
        AND (a.user_id = p_user_id OR r.both_answered)
    ), '[]'::jsonb),
    -- The person's own This-or-That picks (plan review M3).
    'this_or_that_picks', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'question', r.question_text_snapshot, 'picked', a.choice, 'at', r.created_at) ORDER BY r.created_at)
      FROM public.this_or_that_round_answers a
      JOIN public.game_session_rounds r ON r.id = a.round_id
      JOIN public.game_sessions gs ON gs.id = r.session_id
      WHERE gs.relationship_id = p_relationship_id AND a.user_id = p_user_id
    ), '[]'::jsonb),
    'love_map_truths', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'about', public.export_who(p_user_id, t.subject_id), 'truth', t.truth_text))
      FROM public.mirror_round_truth t
      JOIN public.game_session_rounds r ON r.id = t.round_id
      LEFT JOIN public.game_sessions gs ON gs.id = r.session_id
      WHERE coalesce(r.relationship_id, gs.relationship_id) = p_relationship_id
        AND (t.subject_id = p_user_id OR r.both_answered)
    ), '[]'::jsonb)
  );
  RETURN v_out;
END;
$function$;

CREATE OR REPLACE FUNCTION public.create_couple_event(p_relationship_id uuid, p_event jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_actor uuid := public.together_actor(p_relationship_id);
  e public.together_event_input;
  v_id uuid;
BEGIN
  BEGIN
    e := jsonb_populate_record(NULL::public.together_event_input, p_event);
  EXCEPTION WHEN OTHERS THEN
    PERFORM public.together_fail('invalid_input');
  END;
  PERFORM public.together_validate_input(p_relationship_id, v_actor, e);
  BEGIN
    INSERT INTO public.couple_events (
      relationship_id, created_by, kind, title, note, location_name, all_day,
      start_date, end_date, starts_at, ends_at, tz, rrule, recurrence_until,
      participant_ids, owner_id, visibility, remind_offsets_min,
      planning_entry_id)
    VALUES (
      p_relationship_id, v_actor, coalesce(e.kind, 'event'), btrim(e.title),
      nullif(btrim(e.note), ''), nullif(btrim(e.location_name), ''), e.all_day,
      e.start_date, e.end_date, e.starts_at, e.ends_at, e.tz, e.rrule, e.recurrence_until,
      e.participant_ids, e.owner_id, coalesce(e.visibility, 'shared'),
      coalesce(e.remind_offsets_min, '{}'), e.planning_entry_id)
    RETURNING id INTO v_id;
  EXCEPTION WHEN check_violation OR not_null_violation THEN
    PERFORM public.together_fail('invalid_input');
  END;
  RETURN v_id;
END;
$function$;

CREATE OR REPLACE FUNCTION public.update_couple_event(p_event_id uuid, p_event jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_row public.couple_events := public.together_editable_event(p_event_id);
  v_actor uuid := auth.uid();
  e public.together_event_input;
  v_anchor date;
BEGIN
  BEGIN
    e := jsonb_populate_record(NULL::public.together_event_input, p_event);
  EXCEPTION WHEN OTHERS THEN
    PERFORM public.together_fail('invalid_input');
  END;
  -- A payload without visibility keeps the event's own (review fix):
  -- defaulting to shared could reveal a private event.
  e.visibility := coalesce(e.visibility, v_row.visibility);
  -- A ritual occurrence stays one when a week is moved (Phase 3 R5); the
  -- validator only knows client kinds, so it checks this as a plain event.
  IF v_row.kind = 'ritual_occurrence' THEN e.kind := 'event'; END IF;
  PERFORM public.together_validate_input(v_row.relationship_id, v_actor, e, v_row.owner_id);
  IF v_row.created_by <> v_actor AND e.visibility <> v_row.visibility THEN
    PERFORM public.together_fail('forbidden');
  END IF;
  v_anchor := coalesce(e.start_date, (e.starts_at AT TIME ZONE coalesce(e.tz, 'UTC'))::date);
  BEGIN
    UPDATE public.couple_events SET
      -- Only the creator decides what kind it is (a partner's save must not
      -- turn their big day back into a plain event; Phase 2b review).
      kind = CASE WHEN v_row.kind = 'ritual_occurrence' OR v_row.created_by <> v_actor
                  THEN v_row.kind ELSE coalesce(e.kind, 'event') END,
      title = btrim(e.title),
      note = nullif(btrim(e.note), ''), location_name = nullif(btrim(e.location_name), ''),
      all_day = e.all_day, start_date = e.start_date, end_date = e.end_date,
      starts_at = e.starts_at, ends_at = e.ends_at, tz = e.tz,
      rrule = e.rrule, recurrence_until = e.recurrence_until,
      -- Skips move the way the series was moved, when the app says how
      -- ("All repeats" from one occurrence); otherwise they stay put.
      excluded_dates = CASE WHEN e.rrule IS NULL THEN '{}'::date[]
        ELSE ARRAY(SELECT DISTINCT x FROM unnest(
               CASE WHEN p_event ? 'excluded_shift'
                    THEN public.together_move_dates(excluded_dates, p_event->'excluded_shift')
                    ELSE excluded_dates END) AS x
             WHERE x >= v_anchor ORDER BY x) END,
      participant_ids = e.participant_ids, owner_id = e.owner_id,
      visibility = coalesce(e.visibility, 'shared'),
      remind_offsets_min = coalesce(e.remind_offsets_min, '{}'),
      planning_entry_id = e.planning_entry_id,
      -- A pending hand-off ends if the event stops being shared with them.
      owner_proposed_to = CASE
        WHEN coalesce(e.visibility, 'shared') <> 'shared'
          OR NOT (owner_proposed_to = ANY (e.participant_ids)) THEN NULL
        ELSE owner_proposed_to END,
      owner_proposed_at = CASE
        WHEN coalesce(e.visibility, 'shared') <> 'shared'
          OR NOT (owner_proposed_to = ANY (e.participant_ids)) THEN NULL
        ELSE owner_proposed_at END
    WHERE id = v_row.id;
  EXCEPTION WHEN check_violation OR not_null_violation THEN
    PERFORM public.together_fail('invalid_input');
  END;
END;
$function$;

-- 2. The input type, the columns and the reminders check.
ALTER TYPE public.together_event_input DROP ATTRIBUTE about_member_id;

DROP TRIGGER IF EXISTS trigger_validate_reminder_family_member_relationship
  ON public.reminders;
DROP FUNCTION IF EXISTS public.validate_reminder_family_member_relationship();

ALTER TABLE public.reminders DROP COLUMN IF EXISTS family_member_id;
ALTER TABLE public.couple_events DROP COLUMN IF EXISTS about_member_id;

-- 3. The writer RPC, the table (its policies and triggers go with it) and
-- its own trigger function.
DROP FUNCTION IF EXISTS public.upsert_family_member(uuid, text, date);
DROP TABLE IF EXISTS public.couple_family_members;
DROP FUNCTION IF EXISTS public.family_member_drop_birthday();

COMMIT;
