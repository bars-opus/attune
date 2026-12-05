-- Round 1 final review fixes (docs/superpowers/plans/2026-12-04-planning-workspace-round1.md,
-- .superpowers final-review.md):
--  I1 a reminder snooze ends with its occurrence: any tick/untick, a due
--     date change, or a reminder change deletes the item's snoozes;
--  I2 a monthly repeat re-anchors when its due date moves (not only when
--     the rule is sent);
--  I5 Undo of the caller's own repeating tick (within 10 minutes) restores
--     the due date and forgets the occurrence;
--  I6 a timed reminder is sent on the first tick at or after its moment,
--     up to a day late (the 15-minute job could miss 23:50 entirely).
-- Functions only; grants are unchanged (CREATE OR REPLACE keeps them),
-- restated in 20261205100710.
BEGIN;

CREATE OR REPLACE FUNCTION public.update_planning_block_item(
  p_id uuid, p_version int, p_text text, p_section text, p_assigned_to uuid, p_due_date date, p_details jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block_id uuid; v_block public.planning_blocks; v_row public.planning_block_items;
        v_d jsonb := coalesce(p_details, '{}'::jsonb); v_actor uuid := auth.uid();
        v_new public.planning_block_items; v_moved boolean;
        v_rule jsonb; v_due date := p_due_date;
        v_kind text; v_time time;
BEGIN
  SELECT block_id INTO v_block_id FROM public.planning_block_items WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_block := public.planning_v2_lock_block(v_block_id);
  SELECT * INTO v_row FROM public.planning_block_items WHERE id = p_id FOR UPDATE;
  IF v_row.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF p_version IS DISTINCT FROM v_row.version THEN
    PERFORM public.planning_v2_fail('stale_version',
      jsonb_build_object('current', public.planning_v2_item_object(p_id)));
  END IF;
  PERFORM public.planning_v2_validate_item(v_block.block_type, v_block.relationship_id, p_text, p_section, p_assigned_to);
  PERFORM public.planning_v2_check_details(v_d);
  -- The rule this save leaves (sent, or kept); a repeat always has a date.
  v_rule := CASE WHEN v_d ? 'repeat' THEN nullif(v_d -> 'repeat', 'null'::jsonb) ELSE v_row.repeat_rule END;
  IF v_rule IS NOT NULL AND v_due IS NULL THEN v_due := public.planning_v2_local_today(v_actor); END IF;
  -- A monthly rule re-anchors when it is sent or its date moves (review I2).
  IF v_rule IS NOT NULL AND (v_d ? 'repeat' OR v_due IS DISTINCT FROM v_row.due_date) THEN
    v_rule := (v_rule - 'anchor_day') || CASE WHEN v_rule ->> 'freq' = 'monthly'
                THEN jsonb_build_object('anchor_day', extract(day FROM v_due)::int) ELSE '{}'::jsonb END;
  END IF;
  -- The reminder this save leaves; a timed one always has a time.
  v_kind := CASE WHEN v_d ? 'reminder' THEN coalesce(v_d ->> 'reminder', 'default') ELSE v_row.reminder END;
  v_time := CASE WHEN v_kind NOT IN ('day_of', 'day_before') THEN NULL
                 ELSE coalesce(CASE WHEN v_d ? 'reminder_time' THEN (v_d ->> 'reminder_time')::time
                                    ELSE v_row.reminder_time END, time '09:00') END;
  v_moved := p_assigned_to IS DISTINCT FROM v_row.assigned_to;
  -- A snooze belongs to the occurrence and reminder it was for (review I1).
  IF v_due IS DISTINCT FROM v_row.due_date OR v_kind IS DISTINCT FROM v_row.reminder
     OR v_time IS DISTINCT FROM v_row.reminder_time THEN
    DELETE FROM public.planning_reminder_snoozes WHERE item_id = p_id;
  END IF;
  UPDATE public.planning_block_items
     SET text = btrim(p_text), section = nullif(btrim(p_section), ''),
         assigned_to = p_assigned_to, due_date = v_due,
         notes     = CASE WHEN v_d ? 'notes' THEN nullif(btrim(v_d ->> 'notes'), '') ELSE notes END,
         quantity  = CASE WHEN v_d ? 'quantity' THEN (v_d ->> 'quantity')::numeric ELSE quantity END,
         unit      = CASE WHEN v_d ? 'unit' THEN nullif(btrim(v_d ->> 'unit'), '') ELSE unit END,
         important = CASE WHEN v_d ? 'important' THEN coalesce((v_d ->> 'important')::boolean, false) ELSE important END,
         subitems  = CASE WHEN v_d ? 'subitems' THEN
                       coalesce((SELECT jsonb_agg(jsonb_build_object('id', s ->> 'id', 'text', btrim(s ->> 'text'),
                                                                     'done', (s ->> 'done')::boolean))
                                   FROM jsonb_array_elements(CASE WHEN jsonb_typeof(v_d -> 'subitems') = 'array'
                                                                  THEN v_d -> 'subitems' ELSE '[]' END) s), '[]'::jsonb)
                     ELSE subitems END,
         repeat_rule = v_rule,
         reminder = v_kind, reminder_time = v_time,
         asked_by  = CASE WHEN v_moved THEN NULL ELSE asked_by END,
         ask_state = CASE WHEN v_moved THEN NULL
                          WHEN ask_state = 'returned' AND asked_by = v_actor THEN NULL
                          ELSE ask_state END,
         ask_note  = CASE WHEN v_moved OR (ask_state = 'returned' AND asked_by = v_actor) THEN NULL
                          ELSE ask_note END,
         version = version + 1
   WHERE id = p_id
  RETURNING * INTO v_new;
  IF v_moved AND p_assigned_to IS NOT NULL AND p_assigned_to IS DISTINCT FROM v_actor THEN
    PERFORM public.planning_v2_item_push(p_assigned_to, v_new, v_block.entry_id,
      public.planning_v2_first_name(v_actor) || ' gave you something to do.',
      'planning_assign:' || p_id || ':' || v_new.version);
  END IF;
  PERFORM public.planning_v2_touch_entry(v_block.entry_id, v_actor);
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_item_object(p_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.set_planning_block_item_checked(p_id uuid, p_checked boolean, p_op_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block_id uuid; v_block public.planning_blocks; v_actor uuid; v_row public.planning_block_items;
        v_occ public.planning_item_occurrences;
BEGIN
  IF p_op_id IS NULL OR p_checked IS NULL THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"op_id"}');
  END IF;
  SELECT block_id INTO v_block_id FROM public.planning_block_items WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_block := public.planning_v2_lock_block(v_block_id);
  v_actor := auth.uid();
  INSERT INTO public.planning_applied_ops (op_id, relationship_id) VALUES (p_op_id, v_block.relationship_id)
  ON CONFLICT (op_id) DO NOTHING;
  IF NOT FOUND THEN
    RETURN public.planning_v2_item_object(p_id);
  END IF;
  SELECT * INTO v_row FROM public.planning_block_items WHERE id = p_id AND deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  -- Any tick or untick ends the snoozed occurrence (review I1).
  DELETE FROM public.planning_reminder_snoozes WHERE item_id = p_id;

  IF p_checked AND v_row.repeat_rule IS NOT NULL AND v_row.due_date IS NOT NULL AND v_row.checked_at IS NULL THEN
    -- A repeating item: this occurrence is done; the item moves on, open.
    PERFORM set_config('planning.skip_activity', 'on', true);
    INSERT INTO public.planning_item_occurrences (item_id, due_date, done_by, done_at)
    VALUES (p_id, v_row.due_date, v_actor, clock_timestamp());
    UPDATE public.planning_block_items
       SET due_date = public.planning_next_due(v_row.repeat_rule, v_row.due_date,
                                               public.planning_v2_local_today(v_actor)),
           ask_state = CASE WHEN ask_state = 'returned' THEN NULL ELSE ask_state END,
           ask_note  = CASE WHEN ask_state = 'returned' THEN NULL ELSE ask_note END,
           version = version + 1
     WHERE id = p_id;
    PERFORM set_config('planning.skip_activity', 'off', true);
  ELSIF NOT p_checked AND v_row.repeat_rule IS NOT NULL AND v_row.checked_at IS NULL THEN
    -- Undo of my repeating tick, within 10 minutes: the date goes back and
    -- the occurrence is forgotten (review I5). Otherwise nothing to untick.
    SELECT * INTO v_occ FROM public.planning_item_occurrences
     WHERE item_id = p_id AND done_by = v_actor AND done_at > clock_timestamp() - interval '10 minutes'
     ORDER BY done_at DESC LIMIT 1;
    IF FOUND THEN
      PERFORM set_config('planning.skip_activity', 'on', true);
      DELETE FROM public.planning_item_occurrences WHERE id = v_occ.id;
      UPDATE public.planning_block_items
         SET due_date = coalesce(v_occ.due_date, due_date), version = version + 1
       WHERE id = p_id;
      PERFORM set_config('planning.skip_activity', 'off', true);
    END IF;
  ELSE
    UPDATE public.planning_block_items
       SET checked_at = CASE WHEN p_checked THEN coalesce(checked_at, clock_timestamp()) ELSE NULL END,
           checked_by = CASE WHEN p_checked THEN coalesce(checked_by, v_actor) ELSE NULL END,
           ask_state = CASE WHEN p_checked AND ask_state = 'returned' THEN NULL ELSE ask_state END,
           ask_note  = CASE WHEN p_checked AND ask_state = 'returned' THEN NULL ELSE ask_note END,
           version = version + 1
     WHERE id = p_id AND deleted_at IS NULL;
    IF p_checked THEN PERFORM public.planning_v2_maybe_celebrate(v_block.entry_id, v_actor); END IF;
  END IF;
  PERFORM public.planning_v2_touch_entry(v_block.entry_id, v_actor);
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_item_object(p_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.planning_enqueue_reminders(p_now timestamptz DEFAULT now())
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_todo int := 0;
  v_goal int := 0;
  v_utc_day constant date := (p_now AT TIME ZONE 'UTC')::date;
BEGIN
  IF NOT public.feature_flag_on('planning_reminders') THEN RETURN 0; END IF;
  -- An overlapping run (a slow previous tick) does nothing (I5).
  IF NOT pg_try_advisory_xact_lock(hashtext('planning_enqueue_reminders')) THEN RETURN 0; END IF;

  WITH live AS (                                         -- open, reachable items
    SELECT i.id AS item_id, i.due_date, i.assigned_to, i.reminder, i.reminder_time,
           e.id AS entry_id, c.seed_key, r.id AS relationship_id, r.user_a, r.user_b
    FROM public.planning_block_items i
    JOIN public.planning_blocks b ON b.id = i.block_id AND b.deleted_at IS NULL
    JOIN public.planning_entries e ON e.id = b.entry_id AND e.deleted_at IS NULL
         AND NOT e.is_template AND e.status = 'active'
    JOIN public.planning_categories c ON c.id = e.category_id
         AND c.deleted_at IS NULL AND c.hidden_at IS NULL
    JOIN public.relationships r ON r.id = i.relationship_id
         AND r.status = 'active' AND r.chat_archived_at IS NULL
    WHERE i.deleted_at IS NULL AND i.checked_at IS NULL AND i.reminder <> 'none'
      AND (b.block_type = 'checklist'
           OR (b.block_type = 'expenses' AND c.seed_key = 'home_bills'))
      AND (-- every zone's local day lies in utc_day ± 1; the day before adds
           -- one; overdue looks back 7 days
           i.due_date BETWEEN v_utc_day - 8 AND v_utc_day + 2
           OR EXISTS (SELECT 1 FROM public.planning_reminder_snoozes s
                       WHERE s.item_id = i.id AND s.until <= p_now))
  ), rcpt AS (                                           -- the assignee, or both
    SELECT live.*, u.user_id, z.tz, (p_now AT TIME ZONE z.tz)::date AS local_day,
           (p_now AT TIME ZONE z.tz)::time AS local_time,
           s.until AS snooze_until
    FROM live CROSS JOIN LATERAL unnest(
      CASE WHEN live.assigned_to IN (live.user_a, live.user_b) THEN ARRAY[live.assigned_to]
           ELSE ARRAY[live.user_a, live.user_b] END) AS u(user_id)
    CROSS JOIN LATERAL (SELECT public.notification_recipient_tz(u.user_id) AS tz) z
    LEFT JOIN public.notification_settings ns ON ns.user_id = u.user_id
    LEFT JOIN public.planning_reminder_snoozes s ON s.item_id = live.item_id AND s.user_id = u.user_id
    WHERE u.user_id IS NOT NULL AND z.tz IS NOT NULL      -- no zone, no push
      AND coalesce(ns.planning_todo_reminders, true)
      AND public.planning_reminder_person_ok(u.user_id, p_now)
  ), morning_open AS (                                   -- the day's morning push not sent yet
    SELECT rcpt.*,
           public.planning_reminder_window_ok(rcpt.user_id, rcpt.tz, p_now)
           AND NOT EXISTS (SELECT 1 FROM public.scheduled_notifications n
                            WHERE n.source_key = 'planning_todo:' || rcpt.user_id || ':'
                                                 || to_char(rcpt.local_day, 'YYYY-MM-DD')) AS morning
    FROM rcpt
  ), picked AS (
    SELECT m.*, CASE
      WHEN m.snooze_until IS NOT NULL THEN
        CASE WHEN m.snooze_until <= p_now THEN 'snooze' END
      WHEN m.due_date IS NULL THEN NULL
      WHEN m.reminder = 'default' AND m.morning
           AND CASE WHEN m.seed_key = 'home_bills' THEN m.due_date - 1 ELSE m.due_date END = m.local_day
           AND NOT EXISTS (SELECT 1 FROM public.planning_reminder_log l
                            WHERE l.kind = 'todo' AND l.subject_id = m.item_id AND l.user_id = m.user_id
                              AND l.period = to_char(m.due_date, 'YYYY-MM-DD'))
        THEN 'default'
      WHEN m.reminder IN ('day_of', 'day_before')
           -- Sent on the first tick at or after its moment, up to a day
           -- late: 23:50 is not lost to the 15-minute job (review I6).
           AND m.local_day + m.local_time
               >= (CASE WHEN m.reminder = 'day_before' THEN m.due_date - 1 ELSE m.due_date END) + m.reminder_time
           AND m.local_day + m.local_time
               < (CASE WHEN m.reminder = 'day_before' THEN m.due_date - 1 ELSE m.due_date END) + m.reminder_time
                 + interval '1 day'
           AND NOT EXISTS (SELECT 1 FROM public.planning_reminder_log l
                            WHERE l.kind = 'todo' AND l.subject_id = m.item_id AND l.user_id = m.user_id
                              AND l.period = to_char(m.due_date, 'YYYY-MM-DD'))
        THEN 'timed'
      WHEN m.morning AND m.due_date BETWEEN m.local_day - 7 AND m.local_day - 1
           AND NOT EXISTS (SELECT 1 FROM public.planning_reminder_log l
                            WHERE l.kind = 'todo_overdue' AND l.subject_id = m.item_id AND l.user_id = m.user_id
                              AND l.period = to_char(m.due_date, 'YYYY-MM-DD'))
        THEN 'overdue'
    END AS src
    FROM morning_open m
  ), due AS (
    SELECT * FROM picked WHERE src IS NOT NULL
  ), grp AS (
    SELECT user_id, relationship_id, local_day, count(*) AS n,
           count(*) FILTER (WHERE coalesce(due_date, local_day) = local_day) AS n_today,
           count(*) FILTER (WHERE due_date > local_day) AS n_tomorrow,
           count(*) FILTER (WHERE due_date < local_day) AS n_overdue,
           (array_agg(entry_id ORDER BY due_date, item_id))[1] AS one_entry,
           (array_agg(item_id ORDER BY due_date, item_id))[1] AS one_item,
           count(DISTINCT entry_id) AS n_entries,
           CASE WHEN bool_or(src IN ('default', 'overdue'))
                THEN 'planning_todo:' || user_id || ':' || to_char(local_day, 'YYYY-MM-DD')
                ELSE 'planning_todo_t:' || user_id || ':' || to_char(local_day, 'YYYY-MM-DD') || ':'
                     || to_char(date_trunc('hour', min(local_time))
                                + (floor(extract(minute FROM min(local_time)) / 15) * interval '15 minutes'),
                                'HH24:MI') END AS source_key
    FROM due GROUP BY user_id, relationship_id, local_day
  ), queued AS (
    INSERT INTO public.scheduled_notifications
      (user_id, notification_type, scheduled_for, status, metadata, source_key, created_at, updated_at)
    SELECT g.user_id, 'immediate', p_now, 'pending',
      -- One item: the plan at the item. Several in one plan: that plan
      -- (no item_id). Several plans: the To-dos list (final review I-1).
      CASE WHEN g.n = 1
           THEN jsonb_build_object('type', 'planning_entry', 'relationship_id', g.relationship_id,
                                   'entry_id', g.one_entry, 'item_id', g.one_item)
           WHEN g.n_entries = 1
           THEN jsonb_build_object('type', 'planning_entry', 'relationship_id', g.relationship_id,
                                   'entry_id', g.one_entry)
           ELSE jsonb_build_object('type', 'planning_todos', 'relationship_id', g.relationship_id) END
      || jsonb_build_object('title', 'To-dos', 'reminder', true,
           'body', public.planning_todo_reminder_body(g.n_today::int, g.n_tomorrow::int, g.n_overdue::int)),
      g.source_key, p_now, p_now
    FROM grp g
    ON CONFLICT (source_key) WHERE source_key IS NOT NULL DO NOTHING
    RETURNING user_id, source_key
  ), sent AS (                                           -- only the items of a queued push
    SELECT d.* FROM due d
    JOIN grp g ON g.user_id = d.user_id AND g.local_day = d.local_day
    JOIN queued q ON q.source_key = g.source_key
  ), logged AS (
    INSERT INTO public.planning_reminder_log (kind, subject_id, user_id, period, sent_at)
    -- A snoozed past-due item's send is its overdue follow-up.
    -- A late timed send (review I6) is still that occurrence's reminder.
    SELECT CASE WHEN s.src <> 'timed' AND s.due_date < s.local_day THEN 'todo_overdue' ELSE 'todo' END,
           s.item_id, s.user_id, coalesce(to_char(s.due_date, 'YYYY-MM-DD'), ''), p_now
    FROM sent s
    ON CONFLICT DO NOTHING
    RETURNING 1
  ), unsnoozed AS (
    DELETE FROM public.planning_reminder_snoozes z
     USING sent s
     WHERE s.src = 'snooze' AND z.item_id = s.item_id AND z.user_id = s.user_id
    RETURNING 1
  )
  SELECT count(*) INTO v_todo FROM queued;

  WITH people AS (                                       -- opted-in only (default off: a small set)
    SELECT ns.user_id, z.tz, (p_now AT TIME ZONE z.tz)::date AS local_day
    FROM public.notification_settings ns
    CROSS JOIN LATERAL (SELECT public.notification_recipient_tz(ns.user_id) AS tz) z
    WHERE ns.planning_goal_nudges AND z.tz IS NOT NULL
      AND public.planning_reminder_window_ok(ns.user_id, z.tz, p_now)
  ), goal AS (                                           -- a goal: rules 3-5, its first progress bar
    SELECT DISTINCT ON (e.id) e.id AS entry_id, e.relationship_id, r.user_a, r.user_b, b.target_minor,
           coalesce(b.payload ->> 'mode', 'numeric') AS mode,
           public.planning_v2_block_computed(b) AS c, public.planning_v2_progress_pace(b) AS p
    FROM people pp
    JOIN public.relationships r ON pp.user_id IN (r.user_a, r.user_b)
         AND r.status = 'active' AND r.chat_archived_at IS NULL
    JOIN public.planning_entries e ON e.relationship_id = r.id AND e.deleted_at IS NULL
         AND NOT e.is_template AND e.status = 'active'
    JOIN public.planning_categories c ON c.id = e.category_id AND c.seed_key = 'goals'
         AND c.deleted_at IS NULL AND c.hidden_at IS NULL
    JOIN public.planning_blocks b ON b.entry_id = e.id AND b.block_type = 'progress' AND b.deleted_at IS NULL
    ORDER BY e.id, b.sort_key, b.id
  ), cand AS (
    SELECT pp.user_id, pp.local_day, g.entry_id, g.relationship_id,
           (g.p ->> 'target_date')::date AS target_date
    FROM goal g
    JOIN people pp ON pp.user_id IN (g.user_a, g.user_b)
    WHERE public.planning_goal_behind_pace(
            CASE WHEN g.mode = 'checklist' THEN (g.c ->> 'done')::bigint ELSE (g.c ->> 'current')::bigint END,
            CASE WHEN g.mode = 'checklist' THEN (g.c ->> 'total')::bigint ELSE coalesce(g.target_minor, 0) END,
            (g.p ->> 'started_on')::date, (g.p ->> 'target_date')::date, pp.local_day)
      AND NOT EXISTS (SELECT 1 FROM public.planning_reminder_log l
                      WHERE l.kind = 'goal' AND l.subject_id = g.entry_id AND l.user_id = pp.user_id
                        AND l.period = to_char(pp.local_day, 'IYYY-IW'))
  ), pick AS (                                           -- one a day: the earliest target date
    SELECT DISTINCT ON (user_id) * FROM cand ORDER BY user_id, target_date, entry_id
  ), queued AS (
    INSERT INTO public.scheduled_notifications
      (user_id, notification_type, scheduled_for, status, metadata, source_key, created_at, updated_at)
    SELECT k.user_id, 'immediate', p_now, 'pending',
      jsonb_build_object('type', 'planning_entry', 'relationship_id', k.relationship_id,
        'entry_id', k.entry_id, 'title', 'Your goal',
        'body', 'A small step this week would get it back on pace.'),
      'planning_goal:' || k.user_id || ':' || to_char(k.local_day, 'YYYY-MM-DD'), p_now, p_now
    FROM pick k
    ON CONFLICT (source_key) WHERE source_key IS NOT NULL DO NOTHING
    RETURNING user_id, (metadata ->> 'entry_id')::uuid AS entry_id,
              to_date(split_part(source_key, ':', 3), 'YYYY-MM-DD') AS local_day
  ), logged AS (
    INSERT INTO public.planning_reminder_log (kind, subject_id, user_id, period, sent_at)
    SELECT 'goal', q.entry_id, q.user_id, to_char(q.local_day, 'IYYY-IW'), p_now FROM queued q
    ON CONFLICT DO NOTHING
    RETURNING 1
  )
  SELECT count(*) INTO v_goal FROM queued;

  RETURN v_todo + v_goal;
END;
$$;

COMMIT;
