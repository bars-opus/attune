-- Planning workspace Round 5, Task 2
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round5.md):
-- habit marks. save_planning_rich_item on a habit takes {day?, label?}: one
-- mark per day for the couple (counts_for), today or up to 6 days back. A
-- habit never reaches (no celebration) and gets no weekly nudge (no guilt).
-- A goal's contributions and marks record no activity (Call 3: ticks never
-- reach the grouped push). Progress blocks hold 5,000 contributions and the
-- block object embeds the newest 60 (items_more). Every function here is
-- re-created from its live definition.
BEGIN;

CREATE OR REPLACE FUNCTION public.planning_v2_rich_item_fields(p_block planning_blocks, p_fields jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_cell    record;
  v_type    text;
  v_ok      boolean;
  v_amount  numeric;
  v_share   numeric;
  v_paid_by uuid;
  v_cur     text;
  v_start   date;
  v_today   date;
  v_end     date;
BEGIN
  IF p_fields IS NULL OR jsonb_typeof(p_fields) <> 'object' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"fields"}');
  END IF;
  CASE p_block.block_type
  WHEN 'table' THEN
    IF NOT public.planning_v2_keys_within(p_fields, ARRAY['cells'])
       OR jsonb_typeof(p_fields -> 'cells') IS DISTINCT FROM 'object'
       OR octet_length((p_fields -> 'cells')::text) > 4096 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"cells"}');
    END IF;
    FOR v_cell IN SELECT key, value FROM jsonb_each(p_fields -> 'cells') LOOP
      SELECT c ->> 'type' INTO v_type FROM jsonb_array_elements(p_block.payload -> 'columns') c
      WHERE c ->> 'key' = v_cell.key;
      IF v_type IS NULL THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"cells"}'); END IF;
      -- Assigned first: PL/pgSQL ends an IF condition at the first THEN.
      v_ok := jsonb_typeof(v_cell.value) = 'null' OR CASE v_type
          WHEN 'text'   THEN jsonb_typeof(v_cell.value) = 'string' AND char_length(v_cell.value #>> '{}') <= 200
          WHEN 'number' THEN jsonb_typeof(v_cell.value) = 'number'
          WHEN 'money'  THEN public.planning_v2_is_int(v_cell.value) AND (v_cell.value #>> '{}')::numeric >= 0
          WHEN 'date'   THEN jsonb_typeof(v_cell.value) = 'string' AND (v_cell.value #>> '{}') ~ '^\d{4}-\d{2}-\d{2}$'
          WHEN 'check'  THEN jsonb_typeof(v_cell.value) = 'boolean'
          -- One of the couple, by id.
          WHEN 'person' THEN CASE WHEN public.planning_v2_is_uuid(v_cell.value)
                                  THEN public.planning_v2_is_member(p_block.relationship_id, (v_cell.value #>> '{}')::uuid)
                                  ELSE false END
          ELSE false END;
      IF NOT v_ok THEN
        PERFORM public.planning_v2_fail('invalid_input', jsonb_build_object('field', 'cells', 'column', v_cell.key));
      END IF;
      v_type := NULL;
    END LOOP;
    RETURN jsonb_build_object('cells', p_fields -> 'cells');
  WHEN 'expenses' THEN
    IF NOT public.planning_v2_keys_within(p_fields, ARRAY['label','amount_minor','currency','paid_by','split_share_minor','due_date'])
       OR char_length(btrim(coalesce(p_fields ->> 'label', ''))) NOT BETWEEN 1 AND 120
       OR NOT public.planning_v2_is_int(p_fields -> 'amount_minor') THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"expense"}');
    END IF;
    v_amount := (p_fields ->> 'amount_minor')::numeric;
    IF v_amount < 0 OR v_amount > 1000000000000 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"amount_minor"}');
    END IF;
    v_cur := coalesce(p_fields ->> 'currency',
      (SELECT currency FROM public.planning_entries WHERE id = p_block.entry_id));
    IF v_cur !~ '^[A-Z]{3}$' THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"currency"}'); END IF;
    IF p_fields ? 'paid_by' AND jsonb_typeof(p_fields -> 'paid_by') <> 'null' THEN
      IF NOT public.planning_v2_is_uuid(p_fields -> 'paid_by') THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"paid_by"}');
      END IF;
      v_paid_by := (p_fields ->> 'paid_by')::uuid;
      IF NOT public.planning_v2_is_member(p_block.relationship_id, v_paid_by) THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"paid_by"}');
      END IF;
    END IF;
    IF p_fields ? 'split_share_minor' AND jsonb_typeof(p_fields -> 'split_share_minor') <> 'null' THEN
      IF NOT public.planning_v2_is_int(p_fields -> 'split_share_minor') THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"split_share_minor"}');
      END IF;
      v_share := (p_fields ->> 'split_share_minor')::numeric;
      IF v_share < 0 OR v_share > v_amount THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"split_share_minor"}');
      END IF;
    END IF;
    -- A bill's due date: optional, a real calendar day. Only an edit that
    -- names it changes it, so an older app's edit keeps the date.
    IF p_fields ? 'due_date' AND jsonb_typeof(p_fields -> 'due_date') <> 'null' THEN
      IF jsonb_typeof(p_fields -> 'due_date') <> 'string'
         OR (p_fields ->> 'due_date') !~ '^\d{4}-\d{2}-\d{2}$' THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"due_date"}');
      END IF;
      BEGIN
        v_start := (p_fields ->> 'due_date')::date;
      EXCEPTION WHEN others THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"due_date"}');
      END;
    END IF;
    RETURN jsonb_build_object('text', btrim(p_fields ->> 'label'), 'amount_minor', v_amount::bigint,
      'currency', v_cur, 'paid_by', v_paid_by, 'split_share_minor', v_share::bigint)
      || CASE WHEN p_fields ? 'due_date' THEN jsonb_build_object('due_date', v_start) ELSE '{}'::jsonb END;
  WHEN 'date_poll' THEN
    IF NOT public.planning_v2_keys_within(p_fields, ARRAY['date_start','date_end','label'])
       OR coalesce(p_fields ->> 'date_start', '') !~ '^\d{4}-\d{2}-\d{2}$'
       OR (p_fields ? 'date_end' AND jsonb_typeof(p_fields -> 'date_end') <> 'null'
           AND coalesce(p_fields ->> 'date_end', '') !~ '^\d{4}-\d{2}-\d{2}$')
       OR (p_fields ? 'label' AND char_length(coalesce(p_fields ->> 'label', '')) > 120) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"date"}');
    END IF;
    BEGIN
      v_start := (p_fields ->> 'date_start')::date;
      v_end := (p_fields ->> 'date_end')::date;
    EXCEPTION WHEN others THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"date"}');
    END;
    IF v_end IS NOT NULL AND v_end < v_start THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"date"}');
    END IF;
    RETURN jsonb_build_object('date_start', v_start, 'date_end', v_end,
      'text', nullif(btrim(coalesce(p_fields ->> 'label', '')), ''));
  WHEN 'progress' THEN
    -- Round 5: a habit mark counts 1 for a day: today (the marker's local
    -- day) or up to 6 days back, never forward. amount_minor, when sent,
    -- must be 1 (an older app's "Add to it").
    IF p_block.payload ->> 'mode' = 'habit' THEN
      IF NOT public.planning_v2_keys_within(p_fields, ARRAY['day','label','amount_minor'])
         OR (p_fields ? 'label' AND char_length(coalesce(p_fields ->> 'label', '')) > 120) THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"mark"}');
      END IF;
      IF p_fields ? 'amount_minor' AND (p_fields -> 'amount_minor') IS DISTINCT FROM '1'::jsonb THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"amount_minor"}');
      END IF;
      v_today := public.planning_v2_local_today(auth.uid());
      IF p_fields ? 'day' AND jsonb_typeof(p_fields -> 'day') <> 'null' THEN
        IF jsonb_typeof(p_fields -> 'day') <> 'string' OR (p_fields ->> 'day') !~ '^\d{4}-\d{2}-\d{2}$' THEN
          PERFORM public.planning_v2_fail('invalid_input', '{"field":"day"}');
        END IF;
        BEGIN
          v_start := (p_fields ->> 'day')::date;
        EXCEPTION WHEN others THEN
          v_start := NULL;
        END;
        IF v_start IS NULL THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"day"}'); END IF;
      ELSE
        v_start := v_today;
      END IF;
      IF v_start NOT BETWEEN v_today - 6 AND v_today THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"day"}');
      END IF;
      RETURN jsonb_build_object('amount_minor', 1,
        'text', nullif(btrim(coalesce(p_fields ->> 'label', '')), ''), 'counts_for', v_start);
    END IF;
    IF p_block.payload ->> 'mode' <> 'numeric' THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"mode"}');
    END IF;
    IF NOT public.planning_v2_keys_within(p_fields, ARRAY['amount_minor','label'])
       OR NOT public.planning_v2_is_int(p_fields -> 'amount_minor')
       OR (p_fields ? 'label' AND char_length(coalesce(p_fields ->> 'label', '')) > 120) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"amount_minor"}');
    END IF;
    -- Cast only once it is known to be a whole number (M7).
    IF (p_fields ->> 'amount_minor')::numeric NOT BETWEEN 1 AND 1000000000000 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"amount_minor"}');
    END IF;
    RETURN jsonb_build_object('amount_minor', (p_fields ->> 'amount_minor')::bigint,
      'text', nullif(btrim(coalesce(p_fields ->> 'label', '')), ''));
  ELSE
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}');
  END CASE;
  RETURN NULL;
END;
$function$;

CREATE OR REPLACE FUNCTION public.save_planning_rich_item(p_id uuid, p_block_id uuid, p_version integer, p_fields jsonb, p_after_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_block  public.planning_blocks := public.planning_v2_lock_block(p_block_id);
  v_actor  uuid := auth.uid();
  v_row    public.planning_block_items;
  v_cols   jsonb;
  v_before jsonb;
  v_count  int;
  v_limit  record;
  v_taken  public.planning_block_items;
BEGIN
  SELECT * INTO v_row FROM public.planning_block_items WHERE id = p_id FOR UPDATE;
  IF FOUND AND v_row.block_id <> p_block_id THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"id"}');
  END IF;
  IF FOUND AND v_row.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF p_version IS NULL AND FOUND THEN
    RETURN public.planning_v2_item_object(p_id);         -- create retried
  END IF;
  IF p_version IS NOT NULL AND NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF p_version IS NOT NULL AND p_version <> v_row.version THEN
    PERFORM public.planning_v2_fail('stale_version', jsonb_build_object('current', public.planning_v2_item_object(p_id)));
  END IF;

  v_cols := public.planning_v2_rich_item_fields(v_block, p_fields);

  IF p_version IS NULL THEN
    v_limit := public.planning_v2_item_limit(v_block.block_type);
    SELECT count(*) INTO v_count FROM public.planning_block_items WHERE block_id = p_block_id AND deleted_at IS NULL;
    IF v_count >= v_limit.max_items THEN
      PERFORM public.planning_v2_fail('limit_reached', jsonb_build_object('limit', v_limit.limit_name));
    END IF;
    -- Round 5: one habit mark per day for the couple (the block lock
    -- serialises two taps; the partial unique index is the backstop).
    IF v_cols ? 'counts_for' THEN
      SELECT * INTO v_taken FROM public.planning_block_items
       WHERE block_id = p_block_id AND deleted_at IS NULL AND counts_for = (v_cols ->> 'counts_for')::date LIMIT 1;
      IF v_taken.id IS NOT NULL THEN
        PERFORM public.planning_v2_fail('invalid_input', jsonb_build_object('field', 'day', 'reason', 'taken',
          'by', v_taken.created_by, 'at', v_taken.created_at));
      END IF;
    END IF;
    INSERT INTO public.planning_block_items (id, relationship_id, block_id, created_by, sort_key, created_at,
      text, amount_minor, currency, paid_by, split_share_minor, cells, date_start, date_end, due_date, counts_for)
    VALUES (p_id, v_block.relationship_id, p_block_id, v_actor,
      public.planning_v2_key_after_item(p_block_id, p_after_id, p_id), clock_timestamp(),
      v_cols ->> 'text', (v_cols ->> 'amount_minor')::bigint, v_cols ->> 'currency',
      (v_cols ->> 'paid_by')::uuid, (v_cols ->> 'split_share_minor')::bigint, v_cols -> 'cells',
      (v_cols ->> 'date_start')::date, (v_cols ->> 'date_end')::date, (v_cols ->> 'due_date')::date,
      (v_cols ->> 'counts_for')::date)
    RETURNING * INTO v_row;
    IF char_length(v_row.sort_key) > 32 THEN PERFORM public.planning_v2_rebalance_items(p_block_id); END IF;
    IF v_block.block_type = 'date_poll' THEN PERFORM public.planning_v2_notify_poll(v_block, v_actor); END IF;
  ELSE
    v_before := public.planning_v2_item_object(p_id);
    -- A habit mark moves day only when a day is sent (and that day is free).
    IF v_cols ? 'counts_for' AND p_fields ? 'day' THEN
      SELECT * INTO v_taken FROM public.planning_block_items
       WHERE block_id = p_block_id AND deleted_at IS NULL AND id <> p_id
         AND counts_for = (v_cols ->> 'counts_for')::date LIMIT 1;
      IF v_taken.id IS NOT NULL THEN
        PERFORM public.planning_v2_fail('invalid_input', jsonb_build_object('field', 'day', 'reason', 'taken',
          'by', v_taken.created_by, 'at', v_taken.created_at));
      END IF;
    END IF;
    UPDATE public.planning_block_items SET
      counts_for = CASE WHEN v_cols ? 'counts_for' AND p_fields ? 'day' THEN (v_cols ->> 'counts_for')::date ELSE counts_for END,
      text = CASE WHEN v_cols ? 'text' THEN v_cols ->> 'text' ELSE text END,
      amount_minor = CASE WHEN v_cols ? 'amount_minor' THEN (v_cols ->> 'amount_minor')::bigint ELSE amount_minor END,
      currency = CASE WHEN v_cols ? 'currency' THEN v_cols ->> 'currency' ELSE currency END,
      paid_by = CASE WHEN v_cols ? 'paid_by' THEN (v_cols ->> 'paid_by')::uuid ELSE paid_by END,
      split_share_minor = CASE WHEN v_cols ? 'split_share_minor' THEN (v_cols ->> 'split_share_minor')::bigint ELSE split_share_minor END,
      cells = CASE WHEN v_cols ? 'cells' THEN coalesce(cells, '{}'::jsonb) || (v_cols -> 'cells') ELSE cells END,
      date_start = CASE WHEN v_cols ? 'date_start' THEN (v_cols ->> 'date_start')::date ELSE date_start END,
      date_end = CASE WHEN v_cols ? 'date_end' THEN (v_cols ->> 'date_end')::date ELSE date_end END,
      due_date = CASE WHEN v_cols ? 'due_date' THEN (v_cols ->> 'due_date')::date ELSE due_date END,
      version = version + 1
    WHERE id = p_id;
  END IF;

  IF v_block.block_type = 'expenses' THEN
    PERFORM public.planning_v2_audit_expense(v_block.relationship_id, v_block.entry_id, p_id,
      CASE WHEN p_version IS NULL THEN 'create' ELSE 'update' END, v_before, public.planning_v2_item_object(p_id));
  END IF;
  IF v_block.block_type = 'progress' THEN PERFORM public.planning_v2_maybe_celebrate(v_block.entry_id, v_actor); END IF;
  PERFORM public.planning_v2_touch_entry(v_block.entry_id, v_actor);
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_item_object(p_id);
END;
$function$;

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
    RETURN;
  END IF;
  INSERT INTO public.messages (id, relationship_id, sender_id, client_message_id, content,
                               is_system_notice, message_analysis_skipped, source, created_at)
  VALUES (gen_random_uuid(), v_entry.relationship_id, p_actor, gen_random_uuid(),
          '🎉 Goal reached: ' || v_entry.title, true, true, 'native', clock_timestamp());
  UPDATE public.planning_entries SET celebrated_at = clock_timestamp() WHERE id = p_entry_id;
END;
$function$;

CREATE OR REPLACE FUNCTION public.planning_enqueue_reminders(p_now timestamp with time zone DEFAULT now())
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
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
         AND coalesce(b.payload ->> 'mode', 'numeric') <> 'habit'   -- Round 5: no nudge for a habit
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
$function$;

CREATE OR REPLACE FUNCTION public.planning_activity_item_trg()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE v_actor uuid := auth.uid(); v_kind text; v_entry uuid; v_template boolean; v_btype text;
        v_old jsonb := CASE WHEN TG_OP = 'UPDATE' THEN to_jsonb(OLD) END;
        v_new jsonb := to_jsonb(NEW);
        v_ignore constant text[] := ARRAY['checked_at', 'checked_by', 'version', 'updated_at', 'created_at',
                                          'asked_by', 'ask_state', 'ask_note',
                                          'wish_given_at', 'link_preview'];
BEGIN
  IF v_actor IS NULL OR coalesce(current_setting('planning.skip_activity', true), '') = 'on' THEN
    RETURN NULL;
  END IF;
  v_kind := public.planning_activity_kind(v_old, v_new, v_ignore);
  IF v_kind IS NULL THEN RETURN NULL; END IF;
  IF v_kind = 'edit'
     AND (v_new - v_ignore - 'assigned_to') = (v_old - v_ignore - 'assigned_to')
     AND (NEW.ask_state IS DISTINCT FROM OLD.ask_state
          OR NEW.assigned_to = public.planning_v2_partner_of(NEW.relationship_id, v_actor)) THEN
    RETURN NULL;                     -- an assignment the partner was already told about
  END IF;
  SELECT b.entry_id, e.is_template, b.block_type INTO v_entry, v_template, v_btype
    FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
   WHERE b.id = NEW.block_id;
  -- Round 5: a goal's contributions and habit marks are ticks in spirit
  -- (Call 3): never in the grouped push.
  IF v_entry IS NULL OR v_template OR v_btype = 'progress' THEN RETURN NULL; END IF;
  PERFORM public.planning_activity_record(NEW.relationship_id, v_entry, NEW.id, v_actor, v_kind);
  RETURN NULL;
END;
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_item_limit(p_block_type text, OUT max_items integer, OUT limit_name text)
 RETURNS record
 LANGUAGE sql
 IMMUTABLE
AS $function$
  SELECT CASE p_block_type WHEN 'table' THEN 500 WHEN 'date_poll' THEN 20 WHEN 'progress' THEN 5000 ELSE 500 END,
         CASE p_block_type WHEN 'table' THEN 'table_rows' WHEN 'date_poll' THEN 'poll_options' WHEN 'progress' THEN 'contributions' ELSE 'items_per_block' END;
$function$;

CREATE OR REPLACE FUNCTION public.planning_limits()
 RETURNS jsonb
 LANGUAGE sql
 IMMUTABLE
AS $$
  SELECT '{"categories":50,"blocks_per_entry":200,"items_per_block":500,"payload_bytes":16384,"table_columns":12,"table_rows":500,"photos_per_block":10,"image_bytes":10485760,"text_plain_chars":10000,"entries_page_default":30,"entries_page_max":100,"title_chars":120,"category_name_chars":40,"item_text_chars":500,"section_chars":40,"pinned_per_category":20,"poll_options":20,"contributions":5000}'::jsonb;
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
  FROM public.planning_blocks b WHERE b.id = p_id;
$function$;

COMMIT;
