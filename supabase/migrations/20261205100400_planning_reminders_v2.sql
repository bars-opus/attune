-- Planning workspace Round 1, Task 5: reminders v2
-- (docs/superpowers/plans/2026-12-04-planning-workspace-round1.md).
--
-- Each item carries a reminder: 'default' (the grouped morning push, as
-- before), 'day_of' / 'day_before' at reminder_time (09:00 when saved
-- without one), or 'none'. Set through p_details.reminder (null = default)
-- and p_details.reminder_time ("HH:MM").
-- planning_enqueue_reminders, per person per tick, merges into ONE push:
--   * default items due today (bills: the day before), in [08:00, 11:00),
--     only while that day's morning push was not sent yet;
--   * overdue follow-ups (open, due in the last 7 days, never followed up),
--     in the same morning push; log kind 'todo_overdue', never resent;
--   * timed items whose local time has come on their day;
--   * snoozed items whose snooze ran out (the snooze row is then deleted).
-- Source key planning_todo:<user>:<day> when the push carries a morning
-- item, else planning_todo_t:<user>:<day>:<HH:MM of the 15-minute tick>.
-- Ledger period is the item's due date, so a repeating item is reminded
-- once per occurrence. 'none' is never reminded, nor followed up.
-- Snoozed items wait for their snooze, then go out on the next tick.
-- Quiet states and holds block every kind; the window only the morning.
-- Push metadata gains 'reminder': true (the client offers snooze).
-- The goal branch is unchanged.
-- Grants in 20261205100410_planning_reminders_v2_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE public.planning_block_items
  ADD COLUMN reminder text NOT NULL DEFAULT 'default'
    CONSTRAINT planning_items_reminder_kind CHECK (reminder IN ('default', 'none', 'day_of', 'day_before')),
  ADD COLUMN reminder_time time;

ALTER TABLE public.planning_reminder_log DROP CONSTRAINT planning_reminder_log_kind_check;
ALTER TABLE public.planning_reminder_log ADD CONSTRAINT planning_reminder_log_kind_check
  CHECK (kind IN ('todo', 'todo_overdue', 'goal'));

CREATE TABLE public.planning_reminder_snoozes (
  item_id uuid NOT NULL REFERENCES public.planning_block_items (id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  until timestamptz NOT NULL,
  PRIMARY KEY (item_id, user_id)
);
ALTER TABLE public.planning_reminder_snoozes ENABLE ROW LEVEL SECURITY;
CREATE INDEX planning_reminder_snoozes_until_idx ON public.planning_reminder_snoozes (until);

-- Quiet and holds, without the morning window (timed and snoozed sends).
CREATE OR REPLACE FUNCTION public.planning_reminder_person_ok(p_user uuid, p_now timestamptz)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT NOT EXISTS (SELECT 1 FROM public.quiet_states q
                      WHERE q.user_id = p_user AND q.until > p_now)
     AND NOT EXISTS (SELECT 1 FROM public.account_holds h
                      WHERE h.user_id = p_user AND h.resolved_at IS NULL);
$$;

-- The body with overdue: today's text (if any), then the overdue sentence.
CREATE OR REPLACE FUNCTION public.planning_todo_reminder_body(p_today int, p_tomorrow int, p_overdue int)
RETURNS text LANGUAGE sql IMMUTABLE SET search_path = public AS $$
  SELECT concat_ws(' ',
    CASE WHEN coalesce(p_today, 0) + coalesce(p_tomorrow, 0) > 0
         THEN public.planning_todo_reminder_body(coalesce(p_today, 0), coalesce(p_tomorrow, 0)) END,
    CASE WHEN coalesce(p_overdue, 0) = 1 THEN '1 thing is overdue.'
         WHEN coalesce(p_overdue, 0) > 1 THEN p_overdue || ' things are overdue.' END);
$$;

CREATE OR REPLACE FUNCTION public.planning_v2_details_keys()
RETURNS text[] LANGUAGE sql IMMUTABLE AS $$
  SELECT ARRAY['notes','quantity','unit','important','subitems','repeat','reminder','reminder_time'];
$$;

CREATE OR REPLACE FUNCTION public.planning_v2_check_details(p_details jsonb)
RETURNS void LANGUAGE plpgsql STABLE SET search_path = public AS $$
DECLARE v_s jsonb; v_n numeric;
BEGIN
  IF p_details IS NULL OR jsonb_typeof(p_details) <> 'object'
     OR NOT public.planning_v2_keys_within(p_details, public.planning_v2_details_keys()) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"details"}');
  END IF;
  IF p_details ? 'notes' AND jsonb_typeof(p_details -> 'notes') <> 'null' AND (
       jsonb_typeof(p_details -> 'notes') <> 'string'
       OR char_length(btrim(p_details ->> 'notes')) NOT BETWEEN 1 AND 2000) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"notes"}');
  END IF;
  IF p_details ? 'quantity' AND jsonb_typeof(p_details -> 'quantity') <> 'null' THEN
    IF jsonb_typeof(p_details -> 'quantity') <> 'number' THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"quantity"}');
    END IF;
    v_n := (p_details ->> 'quantity')::numeric;
    IF v_n <= 0 OR v_n >= 100000000 OR round(v_n, 2) <> v_n THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"quantity"}');
    END IF;
  END IF;
  IF p_details ? 'unit' AND jsonb_typeof(p_details -> 'unit') <> 'null' AND (
       jsonb_typeof(p_details -> 'unit') <> 'string'
       OR char_length(btrim(p_details ->> 'unit')) NOT BETWEEN 1 AND 12) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"unit"}');
  END IF;
  IF p_details ? 'important' AND jsonb_typeof(p_details -> 'important') NOT IN ('boolean', 'null') THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"important"}');
  END IF;
  IF p_details ? 'subitems' AND jsonb_typeof(p_details -> 'subitems') <> 'null' THEN
    IF jsonb_typeof(p_details -> 'subitems') <> 'array' OR jsonb_array_length(p_details -> 'subitems') > 20 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"subitems"}');
    END IF;
    FOR v_s IN SELECT value FROM jsonb_array_elements(p_details -> 'subitems') LOOP
      IF jsonb_typeof(v_s) <> 'object'
         OR NOT public.planning_v2_keys_within(v_s, ARRAY['id','text','done'])
         OR coalesce(v_s ->> 'id', '') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
         OR jsonb_typeof(v_s -> 'text') IS DISTINCT FROM 'string'
         OR char_length(btrim(v_s ->> 'text')) NOT BETWEEN 1 AND 200
         OR jsonb_typeof(v_s -> 'done') IS DISTINCT FROM 'boolean' THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"subitems"}');
      END IF;
    END LOOP;
  END IF;
  IF p_details ? 'repeat' THEN PERFORM public.planning_v2_check_repeat(p_details -> 'repeat'); END IF;
  IF p_details ? 'reminder' AND jsonb_typeof(p_details -> 'reminder') <> 'null' AND (
       jsonb_typeof(p_details -> 'reminder') <> 'string'
       OR p_details ->> 'reminder' NOT IN ('default', 'none', 'day_of', 'day_before')) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"reminder"}');
  END IF;
  IF p_details ? 'reminder_time' AND jsonb_typeof(p_details -> 'reminder_time') <> 'null' AND (
       jsonb_typeof(p_details -> 'reminder_time') <> 'string'
       OR p_details ->> 'reminder_time' !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$') THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"reminder_time"}');
  END IF;
END;
$$;

-- The one item read: adds reminder and reminder_time ("HH:MM").
CREATE OR REPLACE FUNCTION public.planning_v2_item_object(p_id uuid)
RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object(
    'id', i.id, 'sort_key', i.sort_key, 'text', i.text, 'section', i.section,
    'checked_at', i.checked_at, 'checked_by', i.checked_by,
    'assigned_to', i.assigned_to, 'due_date', i.due_date, 'version', i.version,
    'amount_minor', i.amount_minor, 'currency', i.currency, 'paid_by', i.paid_by,
    'split_share_minor', i.split_share_minor, 'cells', i.cells,
    'date_start', i.date_start, 'date_end', i.date_end, 'created_by', i.created_by,
    'created_at', i.created_at,
    'notes', i.notes, 'quantity', i.quantity, 'unit', i.unit,
    'important', i.important, 'subitems', i.subitems,
    'asked_by', i.asked_by, 'ask_state', i.ask_state, 'ask_note', i.ask_note,
    'cheered_by', coalesce((SELECT array_agg(c.user_id ORDER BY c.created_at)
                              FROM public.planning_item_cheers c WHERE c.item_id = i.id), '{}'::uuid[]),
    'repeat_rule', i.repeat_rule,
    'last_done', (SELECT jsonb_build_object('by', o.done_by, 'at', o.done_at)
                    FROM public.planning_item_occurrences o WHERE o.item_id = i.id
                   ORDER BY o.done_at DESC, o.id LIMIT 1),
    'reminder', i.reminder,
    'reminder_time', to_char(i.reminder_time, 'HH24:MI'))
  FROM public.planning_block_items i WHERE i.id = p_id;
$$;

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
  IF v_rule IS NOT NULL AND v_d ? 'repeat' THEN
    v_rule := (v_rule - 'anchor_day') || CASE WHEN v_rule ->> 'freq' = 'monthly'
                THEN jsonb_build_object('anchor_day', extract(day FROM v_due)::int) ELSE '{}'::jsonb END;
  END IF;
  -- The reminder this save leaves; a timed one always has a time.
  v_kind := CASE WHEN v_d ? 'reminder' THEN coalesce(v_d ->> 'reminder', 'default') ELSE v_row.reminder END;
  v_time := CASE WHEN v_kind NOT IN ('day_of', 'day_before') THEN NULL
                 ELSE coalesce(CASE WHEN v_d ? 'reminder_time' THEN (v_d ->> 'reminder_time')::time
                                    ELSE v_row.reminder_time END, time '09:00') END;
  v_moved := p_assigned_to IS DISTINCT FROM v_row.assigned_to;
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

-- "Remind me again": the caller must be someone this item reminds (its
-- assignee, or either partner when nobody is). Within 7 days, in the future.
CREATE OR REPLACE FUNCTION public.snooze_planning_item_reminder(p_id uuid, p_until timestamptz)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_actor uuid := auth.uid(); v_assigned uuid; v_a uuid; v_b uuid;
BEGIN
  IF v_actor IS NULL THEN PERFORM public.planning_v2_fail('unauthenticated'); END IF;
  SELECT i.assigned_to, r.user_a, r.user_b INTO v_assigned, v_a, v_b
    FROM public.planning_block_items i
    JOIN public.planning_blocks b ON b.id = i.block_id AND b.deleted_at IS NULL
    JOIN public.relationships r ON r.id = i.relationship_id
   WHERE i.id = p_id AND i.deleted_at IS NULL;
  IF NOT FOUND OR v_actor NOT IN (v_a, v_b) THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF v_assigned IN (v_a, v_b) AND v_assigned <> v_actor THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"recipient"}');
  END IF;
  IF p_until IS NULL OR p_until <= now() OR p_until > now() + interval '7 days' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"until"}');
  END IF;
  INSERT INTO public.planning_reminder_snoozes (item_id, user_id, until)
  VALUES (p_id, v_actor, p_until)
  ON CONFLICT (item_id, user_id) DO UPDATE SET until = excluded.until;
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
           AND CASE WHEN m.reminder = 'day_before' THEN m.due_date - 1 ELSE m.due_date END = m.local_day
           AND m.local_time >= m.reminder_time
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
    SELECT CASE WHEN s.due_date < s.local_day THEN 'todo_overdue' ELSE 'todo' END,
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
