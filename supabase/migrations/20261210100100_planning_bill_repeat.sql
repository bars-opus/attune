-- Planning workspace Round 6, Task 2
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round6.md):
-- bills repeat monthly. An expense line takes Round 1's repeat (monthly
-- only). Paying a repeating line records that month with its money (who
-- pays, how much, the split) and moves it exactly one month on, never
-- skipping a month. Split balances count paid months, never the open line.
-- Existing dated Home & bills lines become monthly. The reminder job is
-- unchanged (Call 1: the day before). Re-created from live definitions:
-- planning_v2_rich_item_fields, save_planning_rich_item,
-- planning_v2_item_object, planning_v2_copy_blocks,
-- set_planning_block_item_checked, planning_v2_split_net.
BEGIN;

ALTER TABLE public.planning_item_occurrences
  ADD COLUMN IF NOT EXISTS amount_minor bigint NULL,
  ADD COLUMN IF NOT EXISTS currency character(3) NULL,
  ADD COLUMN IF NOT EXISTS paid_by uuid NULL REFERENCES auth.users (id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS split_share_minor bigint NULL,
  ADD COLUMN IF NOT EXISTS split_pct smallint NULL;

ALTER TABLE public.planning_expense_events DROP CONSTRAINT IF EXISTS planning_expense_events_action_check;
ALTER TABLE public.planning_expense_events ADD CONSTRAINT planning_expense_events_action_check
  CHECK (action = ANY (ARRAY['create', 'update', 'delete', 'restore', 'split_on', 'split_off', 'settle',
                             'paid', 'unpaid']));

-- The next monthly date strictly after p_due, with no today floor: a bill
-- paid late never skips a month.
CREATE OR REPLACE FUNCTION public.planning_v2_bill_next(p_rule jsonb, p_due date)
RETURNS date LANGUAGE sql IMMUTABLE SET search_path = public AS $$
  SELECT public.planning_next_due(p_rule, p_due, p_due + 1);
$$;

-- A paid repeating bill: its month goes into the history (with its money)
-- and the line moves on, unpaid.
CREATE OR REPLACE FUNCTION public.planning_v2_bill_roll(p_item_id uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v public.planning_block_items;
BEGIN
  SELECT i.* INTO v FROM public.planning_block_items i
    JOIN public.planning_blocks b ON b.id = i.block_id AND b.block_type = 'expenses'
   WHERE i.id = p_item_id AND i.deleted_at IS NULL AND i.repeat_rule ->> 'freq' = 'monthly'
     AND i.due_date IS NOT NULL AND i.checked_at IS NOT NULL
   FOR UPDATE OF i;
  IF NOT FOUND THEN RETURN; END IF;
  PERFORM set_config('planning.skip_activity', 'on', true);
  INSERT INTO public.planning_item_occurrences (item_id, due_date, done_by, done_at,
    amount_minor, currency, paid_by, split_share_minor, split_pct)
  VALUES (v.id, v.due_date, v.checked_by, v.checked_at,
    v.amount_minor, v.currency, v.paid_by, v.split_share_minor, v.split_pct);
  UPDATE public.planning_block_items
     SET checked_at = NULL, checked_by = NULL,
         due_date = public.planning_v2_bill_next(v.repeat_rule, v.due_date),
         version = version + 1
   WHERE id = v.id;
  PERFORM set_config('planning.skip_activity', 'off', true);
END;
$$;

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
  v_pct     int;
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
    IF NOT public.planning_v2_keys_within(p_fields, ARRAY['label','amount_minor','currency','paid_by','split_share_minor','due_date','split_pct','repeat'])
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
    -- Round 6: a percentage of the other person's share (0-100), or an
    -- amount, never both. A percentage changes only when one is sent.
    IF p_fields ? 'split_pct' AND jsonb_typeof(p_fields -> 'split_pct') <> 'null' THEN
      IF NOT public.planning_v2_is_int(p_fields -> 'split_pct') THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"split_pct"}');
      END IF;
      IF (p_fields ->> 'split_pct')::numeric NOT BETWEEN 0 AND 100 THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"split_pct"}');
      END IF;
      IF v_share IS NOT NULL THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"split"}'); END IF;
      v_pct := (p_fields ->> 'split_pct')::int;
    END IF;
    -- Round 6: a bill repeats monthly ({"freq":"monthly"}) or not (null).
    -- save_planning_rich_item anchors it to the due date.
    IF p_fields ? 'repeat' AND jsonb_typeof(p_fields -> 'repeat') <> 'null'
       AND (p_fields -> 'repeat') IS DISTINCT FROM '{"freq":"monthly"}'::jsonb THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"repeat"}');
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
      || CASE WHEN p_fields ? 'due_date' THEN jsonb_build_object('due_date', v_start) ELSE '{}'::jsonb END
      || CASE WHEN p_fields ? 'split_pct' THEN jsonb_build_object('split_pct', v_pct)
              WHEN v_share IS NOT NULL THEN jsonb_build_object('split_pct', NULL)
              ELSE '{}'::jsonb END
      || CASE WHEN p_fields ? 'repeat' THEN jsonb_build_object('repeat_rule', p_fields -> 'repeat') ELSE '{}'::jsonb END;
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
  v_rule   jsonb;
  v_due    date;
  v_roll   boolean := false;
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

  -- Round 6: a repeating bill. The rule this save leaves (sent, or kept),
  -- anchored to its due date; a repeat always has a date. Turning a repeat
  -- on for a line already paid records that month and moves it on.
  IF v_block.block_type = 'expenses' THEN
    v_rule := CASE WHEN v_cols ? 'repeat_rule' THEN nullif(v_cols -> 'repeat_rule', 'null'::jsonb)
                   WHEN p_version IS NULL THEN NULL ELSE v_row.repeat_rule END;
    v_due := CASE WHEN v_cols ? 'due_date' THEN (v_cols ->> 'due_date')::date
                  WHEN p_version IS NULL THEN NULL ELSE v_row.due_date END;
    IF v_rule IS NOT NULL AND v_due IS NULL THEN v_due := public.planning_v2_local_today(v_actor); END IF;
    IF v_rule IS NOT NULL AND (v_cols ? 'repeat_rule' OR v_due IS DISTINCT FROM v_row.due_date) THEN
      v_rule := (v_rule - 'anchor_day') || jsonb_build_object('anchor_day', extract(day FROM v_due)::int);
    END IF;
    v_cols := v_cols || jsonb_build_object('repeat_rule', v_rule, 'due_date', v_due);
    IF p_version IS NOT NULL AND (v_due IS DISTINCT FROM v_row.due_date OR v_rule IS DISTINCT FROM v_row.repeat_rule) THEN
      DELETE FROM public.planning_reminder_snoozes WHERE item_id = p_id;
    END IF;
    v_roll := p_version IS NOT NULL AND v_rule IS NOT NULL AND v_row.repeat_rule IS NULL
              AND v_row.checked_at IS NOT NULL;
  END IF;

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
      text, amount_minor, currency, paid_by, split_share_minor, cells, date_start, date_end, due_date, counts_for, split_pct, repeat_rule)
    VALUES (p_id, v_block.relationship_id, p_block_id, v_actor,
      public.planning_v2_key_after_item(p_block_id, p_after_id, p_id), clock_timestamp(),
      v_cols ->> 'text', (v_cols ->> 'amount_minor')::bigint, v_cols ->> 'currency',
      (v_cols ->> 'paid_by')::uuid, (v_cols ->> 'split_share_minor')::bigint, v_cols -> 'cells',
      (v_cols ->> 'date_start')::date, (v_cols ->> 'date_end')::date, (v_cols ->> 'due_date')::date,
      (v_cols ->> 'counts_for')::date, (v_cols ->> 'split_pct')::smallint,
      nullif(v_cols -> 'repeat_rule', 'null'::jsonb))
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
      split_pct = CASE WHEN v_cols ? 'split_pct' THEN (v_cols ->> 'split_pct')::smallint ELSE split_pct END,
      repeat_rule = CASE WHEN v_cols ? 'repeat_rule' THEN nullif(v_cols -> 'repeat_rule', 'null'::jsonb) ELSE repeat_rule END,
      cells = CASE WHEN v_cols ? 'cells' THEN coalesce(cells, '{}'::jsonb) || (v_cols -> 'cells') ELSE cells END,
      date_start = CASE WHEN v_cols ? 'date_start' THEN (v_cols ->> 'date_start')::date ELSE date_start END,
      date_end = CASE WHEN v_cols ? 'date_end' THEN (v_cols ->> 'date_end')::date ELSE date_end END,
      due_date = CASE WHEN v_cols ? 'due_date' THEN (v_cols ->> 'due_date')::date ELSE due_date END,
      version = version + 1
    WHERE id = p_id;
  END IF;

  IF v_roll THEN PERFORM public.planning_v2_bill_roll(p_id); END IF;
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

CREATE OR REPLACE FUNCTION public.planning_v2_item_object(p_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT jsonb_build_object(
    'id', i.id, 'sort_key', i.sort_key, 'text', i.text, 'section', i.section,
    'checked_at', i.checked_at, 'checked_by', i.checked_by,
    'assigned_to', i.assigned_to, 'due_date', i.due_date, 'version', i.version,
    'amount_minor', i.amount_minor, 'currency', i.currency, 'paid_by', i.paid_by,
    'split_share_minor', i.split_share_minor, 'split_pct', i.split_pct, 'cells', i.cells,
    'date_start', i.date_start, 'date_end', i.date_end, 'created_by', i.created_by,
    'created_at', i.created_at,
    'notes', i.notes, 'quantity', i.quantity, 'unit', i.unit,
    'important', i.important, 'subitems', i.subitems,
    'asked_by', i.asked_by, 'ask_state', i.ask_state, 'ask_note', i.ask_note,
    'cheered_by', coalesce((SELECT array_agg(c.user_id ORDER BY c.created_at)
                              FROM public.planning_item_cheers c WHERE c.item_id = i.id), '{}'::uuid[]),
    'repeat_rule', i.repeat_rule,
    'last_done', (SELECT jsonb_build_object('by', o.done_by, 'at', o.done_at, 'due_date', o.due_date)
                    FROM public.planning_item_occurrences o WHERE o.item_id = i.id
                   ORDER BY o.done_at DESC, o.id LIMIT 1),
    'reminder', i.reminder,
    'reminder_time', to_char(i.reminder_time, 'HH24:MI'),
    'url', i.url, 'link_preview', i.link_preview,
    -- Round 5: the day a habit mark counts for (NULL on every other item).
    'counts_for', i.counts_for,
    'wish_owner', i.wish_owner, 'wish_given_at', i.wish_given_at,
    'claimed_by_me', EXISTS (SELECT 1 FROM public.planning_wish_claims w
                             WHERE w.item_id = i.id AND w.claimer = auth.uid()))
  FROM public.planning_block_items i WHERE i.id = p_id;
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_copy_blocks(p_rel uuid, p_src uuid, p_dst uuid, p_actor uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_b       public.planning_blocks;
  v_new     uuid;
  v_payload jsonb;
  v_map     jsonb := '{}'::jsonb;
  v_ref     text;
  v_checks  text[];
  v_tpl     boolean := (SELECT is_template FROM public.planning_entries WHERE id = p_dst);
BEGIN
  FOR v_b IN SELECT * FROM public.planning_blocks
             WHERE entry_id = p_src AND deleted_at IS NULL ORDER BY sort_key, id LOOP
    v_new := gen_random_uuid();
    v_map := v_map || jsonb_build_object(v_b.id::text, v_new::text);
    v_payload := v_b.payload;
    IF v_b.block_type = 'photo' THEN v_payload := v_payload || '{"paths":[]}'::jsonb; END IF;
    IF v_b.block_type = 'link' AND v_payload ? 'preview' THEN
      v_payload := jsonb_set(v_payload, '{preview}', (v_payload -> 'preview') - 'image_path');
    END IF;
    INSERT INTO public.planning_blocks (id, relationship_id, entry_id, created_by, block_type, sort_key,
      payload, plain_text, date_start, date_end, target_minor, target_currency)
    VALUES (v_new, p_rel, p_dst, p_actor, v_b.block_type, v_b.sort_key,
      v_payload, v_b.plain_text, v_b.date_start, v_b.date_end, v_b.target_minor, v_b.target_currency);
    -- Contributions belong to the occasion they were made for.
    CONTINUE WHEN v_b.block_type = 'progress';
    -- So do yes/no cells ("Paid ✓"); the rest of a row is the plan's shape.
    v_checks := CASE WHEN v_b.block_type = 'table' THEN ARRAY(
                  SELECT c ->> 'key' FROM jsonb_array_elements(v_b.payload -> 'columns') c WHERE c ->> 'type' = 'check')
                ELSE '{}'::text[] END;
    INSERT INTO public.planning_block_items (id, relationship_id, block_id, created_by, sort_key, text, section,
      assigned_to, due_date, amount_minor, currency, split_share_minor, split_pct, date_start, date_end, cells,
      wish_owner, url, link_preview, notes, important, quantity, unit, repeat_rule)
    SELECT gen_random_uuid(), p_rel, v_new, p_actor, sort_key, text, section,
      assigned_to,
      -- A bill comes round again: a past due date on an expense moves to the
      -- same day of the first month that isn't past (clamped to its last
      -- day). Anything else keeps its date.
      CASE WHEN v_b.block_type = 'expenses' AND due_date < current_date
           THEN public.planning_v2_next_due(due_date, current_date) ELSE due_date END,
      amount_minor, currency, split_share_minor, split_pct, date_start, date_end,
      CASE WHEN cells IS NULL THEN NULL ELSE cells - v_checks END,
      -- A wish keeps who wished it and what it is; its preview picture is in
      -- the source plan's folder (re-fetched on the next edit).
      CASE WHEN v_b.block_type = 'wishlist' THEN wish_owner END,
      CASE WHEN v_b.block_type = 'wishlist' THEN url END,
      CASE WHEN v_b.block_type = 'wishlist' THEN link_preview - 'image_path' END,
      CASE WHEN v_b.block_type = 'wishlist' THEN notes END,
      CASE WHEN v_b.block_type = 'wishlist' THEN important ELSE false END,
      -- A shopping list keeps how much of each (Round 3).
      CASE WHEN v_b.payload ->> 'mode' = 'groceries' THEN quantity END,
      CASE WHEN v_b.payload ->> 'mode' = 'groceries' THEN unit END,
      -- A bill keeps repeating (Round 6); its paid months stay behind.
      CASE WHEN v_b.block_type = 'expenses' THEN repeat_rule END
    FROM public.planning_block_items WHERE block_id = v_b.id AND deleted_at IS NULL;
    IF v_b.block_type = 'expenses' AND NOT v_tpl THEN
      PERFORM public.planning_v2_audit_expense(p_rel, p_dst, i.id, 'create', NULL, public.planning_v2_item_object(i.id))
      FROM public.planning_block_items i WHERE i.block_id = v_new;
    END IF;
  END LOOP;
  -- The aisles the couple chose come along with the plan (Round 3).
  INSERT INTO public.planning_grocery_aisles (entry_id, relationship_id, item_key, aisle, updated_at)
  SELECT p_dst, p_rel, g.item_key, g.aisle, g.updated_at FROM public.planning_grocery_aisles g
  WHERE g.entry_id = p_src
  ON CONFLICT (entry_id, item_key) DO NOTHING;
  FOREACH v_ref IN ARRAY ARRAY['date_block_id', 'checklist_block_id', 'source_block_id'] LOOP
    UPDATE public.planning_blocks d
       SET payload = CASE WHEN v_map ? (d.payload ->> v_ref)
                          THEN jsonb_set(d.payload, ARRAY[v_ref], v_map -> (d.payload ->> v_ref))
                          ELSE d.payload - v_ref END
     WHERE d.entry_id = p_dst AND d.payload ? v_ref;
  END LOOP;
END;
$function$;

CREATE OR REPLACE FUNCTION public.set_planning_block_item_checked(p_id uuid, p_checked boolean, p_op_id uuid, p_due_date date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE v_block_id uuid; v_block public.planning_blocks; v_actor uuid; v_row public.planning_block_items;
        v_occ public.planning_item_occurrences; v_turn uuid; v_noop boolean := false;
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
  -- One occurrence, one tick (Round 4 final I1): a tick names the due date
  -- it was shown; a repeating item that has moved on since (the partner, or
  -- an earlier replay, already did that occurrence) changes nothing, however
  -- late the tick lands, and says so.
  IF p_checked AND v_row.repeat_rule IS NOT NULL AND v_row.checked_at IS NULL
     AND p_due_date IS NOT NULL AND p_due_date IS DISTINCT FROM v_row.due_date THEN
    RETURN public.planning_v2_item_object(p_id) || '{"noop":true}'::jsonb;
  END IF;
  -- Any tick or untick ends the snoozed occurrence (review I1).
  DELETE FROM public.planning_reminder_snoozes WHERE item_id = p_id;

  IF p_checked AND v_row.repeat_rule IS NOT NULL AND v_row.due_date IS NOT NULL AND v_row.checked_at IS NULL THEN
    -- A repeating item: this occurrence is done; the item moves on, open.
    -- (A stale tick returned above; the 2-minute guard is gone.)
    BEGIN
      -- Take turns (Round 4): the next occurrence is the other person's,
      -- strictly from the assignee, whoever ticked. No partner, no turn.
      IF v_row.repeat_rule -> 'turns' = 'true'::jsonb AND v_row.assigned_to IS NOT NULL THEN
        v_turn := public.planning_v2_partner_of(v_block.relationship_id, v_row.assigned_to);
      END IF;
      PERFORM set_config('planning.skip_activity', 'on', true);
      INSERT INTO public.planning_item_occurrences (item_id, due_date, done_by, done_at,
                                                    assigned_to, turned_to, prev_ask,
                                                    amount_minor, currency, paid_by, split_share_minor, split_pct)
      VALUES (p_id, v_row.due_date, v_actor, clock_timestamp(), v_row.assigned_to, v_turn,
              CASE WHEN v_turn IS NOT NULL AND v_row.ask_state IS NOT NULL
                   THEN jsonb_build_object('asked_by', v_row.asked_by, 'ask_state', v_row.ask_state,
                                           'ask_note', v_row.ask_note) END,
              -- Round 6: a bill's paid month keeps its money.
              CASE WHEN v_block.block_type = 'expenses' THEN v_row.amount_minor END,
              CASE WHEN v_block.block_type = 'expenses' THEN v_row.currency END,
              CASE WHEN v_block.block_type = 'expenses' THEN v_row.paid_by END,
              CASE WHEN v_block.block_type = 'expenses' THEN v_row.split_share_minor END,
              CASE WHEN v_block.block_type = 'expenses' THEN v_row.split_pct END);
      -- No push for a turn: the next occurrence's reminder reaches its owner.
      UPDATE public.planning_block_items
         -- A bill moves exactly one month on, never skipping (Round 6).
         SET due_date = CASE WHEN v_block.block_type = 'expenses'
                             THEN public.planning_v2_bill_next(v_row.repeat_rule, v_row.due_date)
                             ELSE public.planning_next_due(v_row.repeat_rule, v_row.due_date,
                                                 public.planning_v2_local_today(v_actor)) END,
             assigned_to = coalesce(v_turn, assigned_to),
             asked_by  = CASE WHEN v_turn IS NOT NULL THEN NULL ELSE asked_by END,
             ask_state = CASE WHEN v_turn IS NOT NULL OR ask_state = 'returned' THEN NULL ELSE ask_state END,
             ask_note  = CASE WHEN v_turn IS NOT NULL OR ask_state = 'returned' THEN NULL ELSE ask_note END,
             version = version + 1
       WHERE id = p_id;
      PERFORM set_config('planning.skip_activity', 'off', true);
      IF v_block.block_type = 'expenses' THEN
        PERFORM public.planning_v2_audit_expense(v_block.relationship_id, v_block.entry_id, p_id, 'paid', NULL,
          jsonb_build_object('due_date', v_row.due_date, 'amount_minor', v_row.amount_minor,
            'currency', v_row.currency, 'paid_by', v_row.paid_by,
            'split_share_minor', v_row.split_share_minor, 'split_pct', v_row.split_pct));
      END IF;
    END;
  ELSIF NOT p_checked AND v_row.repeat_rule IS NOT NULL AND v_row.checked_at IS NULL THEN
    -- Undo of my repeating tick, within 10 minutes: the date goes back and
    -- the occurrence is forgotten (review I5). Otherwise nothing to untick.
    SELECT * INTO v_occ FROM public.planning_item_occurrences
     WHERE item_id = p_id AND done_by = v_actor AND done_at > clock_timestamp() - interval '10 minutes'
       -- Only my own latest tick, never past the partner's later one (final M1).
       AND NOT EXISTS (SELECT 1 FROM public.planning_item_occurrences o2
                        WHERE o2.item_id = p_id AND o2.done_at > planning_item_occurrences.done_at)
     ORDER BY done_at DESC LIMIT 1;
    v_noop := NOT FOUND;
    IF FOUND THEN
      PERFORM set_config('planning.skip_activity', 'on', true);
      DELETE FROM public.planning_item_occurrences WHERE id = v_occ.id;
      IF v_block.block_type = 'expenses' THEN
        PERFORM public.planning_v2_audit_expense(v_block.relationship_id, v_block.entry_id, p_id, 'unpaid',
          jsonb_build_object('due_date', v_occ.due_date, 'amount_minor', v_occ.amount_minor,
            'currency', v_occ.currency, 'paid_by', v_occ.paid_by,
            'split_share_minor', v_occ.split_share_minor, 'split_pct', v_occ.split_pct), NULL);
      END IF;
      -- A turn goes back too, with the ask it cleared, while the item is
      -- still with the person it turned to (a later re-assign wins).
      UPDATE public.planning_block_items
         SET due_date = coalesce(v_occ.due_date, due_date),
             assigned_to = CASE WHEN v_occ.turned_to IS NOT NULL AND assigned_to IS NOT DISTINCT FROM v_occ.turned_to
                                THEN v_occ.assigned_to ELSE assigned_to END,
             asked_by  = CASE WHEN v_occ.turned_to IS NOT NULL AND assigned_to IS NOT DISTINCT FROM v_occ.turned_to
                              THEN (v_occ.prev_ask ->> 'asked_by')::uuid ELSE asked_by END,
             ask_state = CASE WHEN v_occ.turned_to IS NOT NULL AND assigned_to IS NOT DISTINCT FROM v_occ.turned_to
                              THEN v_occ.prev_ask ->> 'ask_state' ELSE ask_state END,
             ask_note  = CASE WHEN v_occ.turned_to IS NOT NULL AND assigned_to IS NOT DISTINCT FROM v_occ.turned_to
                              THEN v_occ.prev_ask ->> 'ask_note' ELSE ask_note END,
             version = version + 1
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
  RETURN public.planning_v2_item_object(p_id)
         || CASE WHEN v_noop THEN '{"noop":true}'::jsonb ELSE '{}'::jsonb END;
END;
$function$;


-- Round 6: a repeating bill counts in the balance by its paid months (each
-- with the money it had), never by its open line.
CREATE OR REPLACE FUNCTION public.planning_v2_split_net(p_entry_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  WITH e AS (SELECT * FROM public.planning_entries WHERE id = p_entry_id),
  m AS (SELECT r.user_a FROM public.relationships r JOIN e ON e.relationship_id = r.id),
  lines AS (
    SELECT i.currency, i.paid_by, i.amount_minor, i.split_share_minor, i.split_pct
    FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id, e
    WHERE b.entry_id = e.id AND b.block_type = 'expenses' AND b.deleted_at IS NULL
      AND i.deleted_at IS NULL AND i.repeat_rule IS NULL
      AND i.paid_by IS NOT NULL AND i.amount_minor IS NOT NULL
    UNION ALL
    SELECT o.currency, o.paid_by, o.amount_minor, o.split_share_minor, o.split_pct
    FROM public.planning_item_occurrences o
    JOIN public.planning_block_items i ON i.id = o.item_id AND i.deleted_at IS NULL
    JOIN public.planning_blocks b ON b.id = i.block_id, e
    WHERE b.entry_id = e.id AND b.block_type = 'expenses' AND b.deleted_at IS NULL
      AND o.paid_by IS NOT NULL AND o.amount_minor IS NOT NULL)
  SELECT coalesce(jsonb_object_agg(x.currency, x.net), '{}'::jsonb) FROM (
    SELECT l.currency,
           sum(CASE WHEN l.paid_by = m.user_a THEN 1 ELSE -1 END
               * public.planning_v2_split_share(l.amount_minor, l.split_share_minor, l.split_pct)) AS net
    FROM lines l, m
    GROUP BY l.currency) x;
$function$;

-- Existing dated Home & bills lines become monthly. Superseded and run by
-- 20261210100500_planning_r6_fixes.sql (final-review I2): open lines only.
CREATE OR REPLACE FUNCTION public.planning_v2_migrate_bill_repeats()
RETURNS int LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE r record; n int := 0; v_payers int := 0;
BEGIN
  PERFORM set_config('planning.skip_activity', 'on', true);
  FOR r IN
    SELECT i.id, i.due_date, i.checked_at, i.paid_by FROM public.planning_block_items i
    JOIN public.planning_blocks b ON b.id = i.block_id AND b.block_type = 'expenses' AND b.deleted_at IS NULL
    JOIN public.planning_entries e ON e.id = b.entry_id AND e.deleted_at IS NULL AND NOT e.is_template
    JOIN public.planning_categories c ON c.id = e.category_id AND c.seed_key = 'home_bills'
    WHERE i.deleted_at IS NULL AND i.due_date IS NOT NULL AND i.repeat_rule IS NULL
    FOR UPDATE OF i
  LOOP
    UPDATE public.planning_block_items
       SET repeat_rule = jsonb_build_object('freq', 'monthly', 'anchor_day', extract(day FROM r.due_date)::int),
           version = version + 1
     WHERE id = r.id;
    IF r.checked_at IS NOT NULL THEN
      PERFORM public.planning_v2_bill_roll(r.id);
    ELSIF r.paid_by IS NOT NULL THEN
      v_payers := v_payers + 1;
    END IF;
    n := n + 1;
  END LOOP;
  PERFORM set_config('planning.skip_activity', 'off', true);
  IF n > 0 THEN
    RAISE NOTICE 'planning bills: % lines now repeat monthly; % open lines with paid_by count in the split only once paid', n, v_payers;
  END IF;
  RETURN n;
END;
$$;

-- The data step runs in 20261210100500_planning_r6_fixes.sql (fix I2).

COMMIT;
