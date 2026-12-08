-- Date nights v2, Task 2 (docs/superpowers/plans/2026-12-07-date-nights-v2.md):
-- an idea can hold a link (with a wish's preview); Plan this date carries
-- the idea's note and link into the plan and remembers the idea; Surprise
-- us leaves out ideas planned in the last 30 days unless none would be
-- left; "Last time" per idea. Grants: 20261214102410.
--
-- Deploy order: save_planning_rich_item and planning_v2_rich_item_fields are
-- re-created from Home & bills v2's bodies (20261214102000_planning_topups:
-- topup, repeat_rule, split_pct), so 101800-102210 must ship first. A later
-- change to either function must start from this file's body, or idea links
-- stop saving (pinned by planning_date_nights_v2_contracts.sql).

ALTER TABLE public.planning_entries
  ADD COLUMN IF NOT EXISTS source_idea_id uuid REFERENCES public.planning_block_items(id) ON DELETE SET NULL;
CREATE INDEX IF NOT EXISTS planning_entries_source_idea_idx
  ON public.planning_entries (source_idea_id) WHERE source_idea_id IS NOT NULL;

CREATE OR REPLACE FUNCTION public.planning_v2_rich_item_fields(p_block planning_blocks, p_fields jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $fn$
DECLARE
  v_cell    record;
  v_type    text;
  v_opts    jsonb;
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
      SELECT c ->> 'type', c -> 'options' INTO v_type, v_opts FROM jsonb_array_elements(p_block.payload -> 'columns') c
      WHERE c ->> 'key' = v_cell.key;
      IF v_type IS NULL THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"cells"}'); END IF;
      -- Assigned first: PL/pgSQL ends an IF condition at the first THEN.
      v_ok := jsonb_typeof(v_cell.value) = 'null' OR CASE v_type
          WHEN 'text'   THEN jsonb_typeof(v_cell.value) = 'string' AND char_length(v_cell.value #>> '{}') <= 200
          WHEN 'number' THEN jsonb_typeof(v_cell.value) = 'number'
          WHEN 'money'  THEN public.planning_v2_is_int(v_cell.value) AND (v_cell.value #>> '{}')::numeric >= 0
          WHEN 'date'   THEN jsonb_typeof(v_cell.value) = 'string' AND (v_cell.value #>> '{}') ~ '^\d{4}-\d{2}-\d{2}$'
          WHEN 'check'  THEN jsonb_typeof(v_cell.value) = 'boolean'
          -- Round 6: one of the column's options.
          WHEN 'choice' THEN jsonb_typeof(v_cell.value) = 'string'
                             AND coalesce(v_opts, '[]'::jsonb) @> jsonb_build_array(v_cell.value)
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
    IF NOT public.planning_v2_keys_within(p_fields, ARRAY['label','amount_minor','currency','paid_by','split_share_minor','due_date','split_pct','repeat','topup'])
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
    -- Round 6: a bill repeats monthly ({"freq":"monthly"}) or not (null);
    -- Bills v2: or every 3 months, or every year.
    -- save_planning_rich_item anchors it to the due date.
    IF p_fields ? 'repeat' AND jsonb_typeof(p_fields -> 'repeat') <> 'null'
       AND (p_fields -> 'repeat') NOT IN ('{"freq":"monthly"}'::jsonb, '{"freq":"quarterly"}'::jsonb,
                                          '{"freq":"yearly"}'::jsonb) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"repeat"}');
    END IF;
    -- Bills v2: a prepaid top-up (a JSON boolean); save_planning_rich_item
    -- holds it to no repeat and no due date.
    IF p_fields ? 'topup' AND jsonb_typeof(p_fields -> 'topup') <> 'boolean' THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"topup"}');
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
      || CASE WHEN p_fields ? 'repeat' THEN jsonb_build_object('repeat_rule', p_fields -> 'repeat') ELSE '{}'::jsonb END
      || CASE WHEN p_fields ? 'topup' THEN jsonb_build_object('topup', p_fields -> 'topup') ELSE '{}'::jsonb END;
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
    -- Cast only once it is known to be a whole number (M7). Below zero is
    -- money taken out (owner 2026-12-06); never zero. The total can't go
    -- below zero: planning_v2_item_amount_guard.
    IF (p_fields ->> 'amount_minor')::numeric NOT BETWEEN -1000000000000 AND 1000000000000
       OR (p_fields ->> 'amount_minor')::numeric = 0 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"amount_minor"}');
    END IF;
    RETURN jsonb_build_object('amount_minor', (p_fields ->> 'amount_minor')::bigint,
      'text', nullif(btrim(coalesce(p_fields ->> 'label', '')), ''));
  -- Round 6: a pick list's item is a label and an optional note.
  -- Date nights v2: an idea may also hold a link (ideas lists only).
  WHEN 'pick_list' THEN
    IF NOT public.planning_v2_keys_within(p_fields, CASE WHEN p_block.payload ->> 'kind' = 'ideas'
                                                         THEN ARRAY['label','note','url'] ELSE ARRAY['label','note'] END)
       OR jsonb_typeof(p_fields -> 'label') IS DISTINCT FROM 'string'
       OR char_length(btrim(p_fields ->> 'label')) NOT BETWEEN 1 AND 120 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"label"}');
    END IF;
    IF p_fields ? 'note' AND jsonb_typeof(p_fields -> 'note') <> 'null'
       AND (jsonb_typeof(p_fields -> 'note') <> 'string' OR char_length(btrim(p_fields ->> 'note')) > 2000) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"note"}');
    END IF;
    IF p_fields ? 'url' AND (jsonb_typeof(p_fields -> 'url') NOT IN ('null', 'string')
       OR (jsonb_typeof(p_fields -> 'url') = 'string'
           AND (char_length(p_fields ->> 'url') > 2048 OR (p_fields ->> 'url') !~* '^https?://[^[:space:]]+$'))) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"url"}');
    END IF;
    RETURN jsonb_build_object('text', btrim(p_fields ->> 'label'))
      || CASE WHEN p_fields ? 'url' THEN jsonb_build_object('url', p_fields -> 'url') ELSE '{}'::jsonb END
      || CASE WHEN p_fields ? 'note' THEN jsonb_build_object('notes', nullif(btrim(coalesce(p_fields ->> 'note', '')), ''))
              ELSE '{}'::jsonb END;
  ELSE
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}');
  END CASE;
  RETURN NULL;
END;
$fn$;

CREATE OR REPLACE FUNCTION public.save_planning_rich_item(p_id uuid, p_block_id uuid, p_version integer, p_fields jsonb, p_after_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $fn$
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
  v_toggle boolean := false;
  v_net0   jsonb;
  v_hyp    jsonb;
  v_ua     uuid;
  v_after  public.planning_block_items;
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

  -- Round 6: a pick list holds each label once (case and spaces ignored).
  -- Fix M4: only a change of name is checked, so an older duplicate (a
  -- restore, the Baby move) never blocks editing either row.
  IF v_block.block_type = 'pick_list' AND v_cols ? 'text'
     AND (p_version IS NULL OR lower(btrim(coalesce(v_row.text, ''))) IS DISTINCT FROM lower(v_cols ->> 'text'))
     AND EXISTS (
       SELECT 1 FROM public.planning_block_items d
        WHERE d.block_id = p_block_id AND d.deleted_at IS NULL AND d.id <> p_id
          AND lower(btrim(d.text)) = lower(v_cols ->> 'text')) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"label","reason":"duplicate"}');
  END IF;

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
    -- Bills v2: a top-up has no repeat and no due date.
    IF coalesce((v_cols ->> 'topup')::boolean, CASE WHEN p_version IS NULL THEN false ELSE v_row.topup END)
       AND (v_rule IS NOT NULL OR v_due IS NOT NULL) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"topup"}');
    END IF;
    v_cols := v_cols || jsonb_build_object('repeat_rule', v_rule, 'due_date', v_due);
    IF p_version IS NOT NULL AND (v_due IS DISTINCT FROM v_row.due_date OR v_rule IS DISTINCT FROM v_row.repeat_rule) THEN
      DELETE FROM public.planning_reminder_snoozes WHERE item_id = p_id;
    END IF;
    v_roll := p_version IS NOT NULL AND v_rule IS NOT NULL AND v_row.repeat_rule IS NULL
              AND v_row.checked_at IS NOT NULL;
    -- Fix I1: repeat on/off moves a line in or out of the split; a settled
    -- plan's baseline moves with it, so turning repeat on or off is never a
    -- balance change by itself.
    v_toggle := p_version IS NOT NULL AND (v_rule IS NULL) <> (v_row.repeat_rule IS NULL);
    IF v_toggle THEN v_net0 := public.planning_v2_split_net(v_block.entry_id); END IF;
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
      text, amount_minor, currency, paid_by, split_share_minor, cells, date_start, date_end, due_date, counts_for, split_pct, repeat_rule, notes, topup, url)
    VALUES (p_id, v_block.relationship_id, p_block_id, v_actor,
      public.planning_v2_key_after_item(p_block_id, p_after_id, p_id), clock_timestamp(),
      v_cols ->> 'text', (v_cols ->> 'amount_minor')::bigint, v_cols ->> 'currency',
      (v_cols ->> 'paid_by')::uuid, (v_cols ->> 'split_share_minor')::bigint, v_cols -> 'cells',
      (v_cols ->> 'date_start')::date, (v_cols ->> 'date_end')::date, (v_cols ->> 'due_date')::date,
      (v_cols ->> 'counts_for')::date, (v_cols ->> 'split_pct')::smallint,
      nullif(v_cols -> 'repeat_rule', 'null'::jsonb), v_cols ->> 'notes',
      coalesce((v_cols ->> 'topup')::boolean, false), v_cols ->> 'url')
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
      notes = CASE WHEN v_cols ? 'notes' THEN v_cols ->> 'notes' ELSE notes END,
      topup = CASE WHEN v_cols ? 'topup' THEN (v_cols ->> 'topup')::boolean ELSE topup END,
      -- Date nights v2: a new link drops the old link's preview.
      url = CASE WHEN v_cols ? 'url' THEN v_cols ->> 'url' ELSE url END,
      link_preview = CASE WHEN v_cols ? 'url' AND (v_cols ->> 'url') IS DISTINCT FROM url THEN NULL ELSE link_preview END,
      cells = CASE WHEN v_cols ? 'cells' THEN coalesce(cells, '{}'::jsonb) || (v_cols -> 'cells') ELSE cells END,
      date_start = CASE WHEN v_cols ? 'date_start' THEN (v_cols ->> 'date_start')::date ELSE date_start END,
      date_end = CASE WHEN v_cols ? 'date_end' THEN (v_cols ->> 'date_end')::date ELSE date_end END,
      due_date = CASE WHEN v_cols ? 'due_date' THEN (v_cols ->> 'due_date')::date ELSE due_date END,
      version = version + 1
    WHERE id = p_id;
  END IF;

  IF v_roll THEN PERFORM public.planning_v2_bill_roll(p_id); END IF;
  -- Bills v2 (review I3): a paid one-off made a top-up keeps its payment,
  -- as one in its history (dated the day it was paid), and is no longer
  -- ticked; the split and Spent count it once, as before.
  IF p_version IS NOT NULL AND v_block.block_type = 'expenses' AND NOT v_row.topup
     AND v_row.checked_at IS NOT NULL AND (v_cols ->> 'topup')::boolean IS TRUE THEN
    INSERT INTO public.planning_item_occurrences (item_id, due_date, done_by, done_at,
                                                  amount_minor, currency, paid_by, split_share_minor, split_pct)
    SELECT i.id, (v_row.checked_at AT TIME ZONE coalesce(public.notification_recipient_tz(v_actor), 'UTC'))::date,
           coalesce(v_row.checked_by, v_actor), v_row.checked_at,
           i.amount_minor, i.currency, i.paid_by, i.split_share_minor, i.split_pct
      FROM public.planning_block_items i WHERE i.id = p_id;
    UPDATE public.planning_block_items SET checked_at = NULL, checked_by = NULL WHERE id = p_id;
  END IF;
  IF v_toggle THEN
    SELECT r.user_a INTO v_ua FROM public.relationships r WHERE r.id = v_block.relationship_id;
    SELECT * INTO v_after FROM public.planning_block_items WHERE id = p_id;
    -- What the split would be had the line stayed one-off (with this edit).
    v_hyp := CASE WHEN v_rule IS NOT NULL
                  THEN public.planning_v2_net_add(public.planning_v2_net_add(v_net0,
                         public.planning_v2_line_net(v_row, v_ua), -1), public.planning_v2_line_net(v_after, v_ua), 1)
                  ELSE v_net0 END;
    UPDATE public.planning_entries
       SET split_settled_net = public.planning_v2_net_add(split_settled_net,
             public.planning_v2_net_add(public.planning_v2_split_net(v_block.entry_id), v_hyp, -1), 1)
     WHERE id = v_block.entry_id AND split_settled_net IS NOT NULL;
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
$fn$;

CREATE OR REPLACE FUNCTION public.planning_wish_preview_target(p_item_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $fn$
DECLARE v_row public.planning_block_items; v_block public.planning_blocks;
BEGIN
  SELECT * INTO v_row FROM public.planning_block_items WHERE id = p_item_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_actor(v_row.relationship_id);
  SELECT * INTO v_block FROM public.planning_blocks WHERE id = v_row.block_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  -- Date nights v2: a date idea's link gets the same preview as a wish.
  IF NOT (v_block.block_type = 'wishlist'
          OR (v_block.block_type = 'pick_list' AND v_block.payload ->> 'kind' = 'ideas'))
     OR v_row.url IS NULL THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"url"}');
  END IF;
  -- Serialize this user's count-then-insert so parallel calls can't all pass.
  PERFORM pg_advisory_xact_lock(hashtext('planning_link_preview:' || auth.uid()));
  IF (SELECT count(*) FROM public.planning_link_preview_requests
      WHERE user_id = auth.uid() AND requested_at > clock_timestamp() - interval '1 minute') >= 30 THEN
    PERFORM public.planning_v2_fail('rate_limited', '{"retry_after":60}');
  END IF;
  INSERT INTO public.planning_link_preview_requests (user_id) VALUES (auth.uid());
  RETURN jsonb_build_object('item_id', v_row.id, 'url', v_row.url,
    'relationship_id', v_row.relationship_id, 'entry_id', v_block.entry_id);
END;
$fn$;

CREATE OR REPLACE FUNCTION public.set_planning_wish_preview(p_item_id uuid, p_url text, p_preview jsonb)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $fn$
DECLARE v_row public.planning_block_items; v_entry uuid; v_clean jsonb; v_old text;
BEGIN
  SELECT * INTO v_row FROM public.planning_block_items WHERE id = p_item_id AND deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND OR v_row.url IS DISTINCT FROM p_url THEN RETURN false; END IF;
  SELECT entry_id INTO v_entry FROM public.planning_blocks
   WHERE id = v_row.block_id AND (block_type = 'wishlist' OR (block_type = 'pick_list' AND payload ->> 'kind' = 'ideas'));
  IF NOT FOUND THEN RETURN false; END IF;
  v_clean := jsonb_strip_nulls(jsonb_build_object(
    'status', CASE WHEN p_preview ->> 'status' = 'ok' THEN 'ok' ELSE 'failed' END,
    'title', left(p_preview ->> 'title', 200),
    'description', left(p_preview ->> 'description', 500),
    'host', left(p_preview ->> 'host', 255),
    'image_path', CASE WHEN (p_preview ->> 'image_path') ~ ('^' || v_row.relationship_id || '/' || v_entry || '/[A-Za-z0-9._-]{1,100}$')
                       THEN p_preview ->> 'image_path' END,
    'fetched_at', now()));
  v_old := v_row.link_preview ->> 'image_path';
  IF v_old IS NOT NULL AND v_old IS DISTINCT FROM v_clean ->> 'image_path' THEN
    PERFORM public.queue_media_deletion('planning-media', v_old);
  END IF;
  -- Server-owned: no version bump (an edit in flight must not go stale).
  UPDATE public.planning_block_items SET link_preview = v_clean WHERE id = p_item_id;
  PERFORM public.bump_planning_signal(v_row.relationship_id);
  RETURN true;
END;
$fn$;

CREATE OR REPLACE FUNCTION public.surprise_planning_date(p_category_id uuid, p_skip uuid DEFAULT NULL::uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $fn$
DECLARE v_cat public.planning_categories := public.planning_v2_date_category(p_category_id); v_c uuid[]; v_f uuid[]; v_n int;
BEGIN
  SELECT coalesce(array_agg(i.id ORDER BY i.id), '{}') INTO v_c
    FROM public.planning_entries e
    -- Final review M1: the bank's ideas lists only, never a names list.
    JOIN public.planning_blocks b ON b.entry_id = e.id AND b.block_type = 'pick_list' AND b.deleted_at IS NULL
                                 AND b.payload ->> 'kind' = 'ideas'
    JOIN public.planning_block_items i ON i.block_id = b.id AND i.deleted_at IS NULL
   WHERE e.category_id = v_cat.id AND e.purpose = 'date_ideas' AND e.deleted_at IS NULL
     AND (public.planning_v2_like_state(i.id) ->> 'matched')::boolean;
  -- Date nights v2: leave out ideas planned in the last 30 days, unless
  -- that leaves none.
  SELECT coalesce(array_agg(c ORDER BY c), '{}') INTO v_f FROM unnest(v_c) c
   WHERE NOT EXISTS (SELECT 1 FROM public.planning_entries p
                      WHERE p.source_idea_id = c AND p.deleted_at IS NULL AND NOT p.is_template
                        AND p.created_at > now() - interval '30 days');
  IF cardinality(v_f) > 0 THEN v_c := v_f; END IF;
  -- "Another": not the one just shown, while there is another. Any other
  -- p_skip (unknown, unmatched, foreign) changes nothing and is no error.
  IF cardinality(v_c) > 1 AND p_skip = ANY (v_c) THEN v_c := array_remove(v_c, p_skip); END IF;
  v_n := cardinality(v_c);
  IF v_n = 0 THEN RETURN jsonb_build_object('idea', NULL); END IF;
  RETURN jsonb_build_object('idea', public.planning_v2_item_object(v_c[1 + floor(random() * v_n)::int]));
END;
$fn$;

-- Plan this date: the plan from the template, with the date when given,
-- the idea's note under "The plan", its link in a Link block after it, and
-- the idea remembered. A retried p_id returns the plan, untouched.
CREATE OR REPLACE FUNCTION public.plan_planning_date_idea(p_id uuid, p_idea_id uuid, p_date date, p_currency text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $fn$
DECLARE
  v_idea  public.planning_block_items;
  v_cat   uuid;
  v_prior public.planning_entries;
  v_text  public.planning_blocks;
  v_delta jsonb;
  v_note  text;
  v_pay   jsonb;
BEGIN
  IF p_id IS NULL OR p_idea_id IS NULL THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"id"}'); END IF;
  SELECT i.* INTO v_idea
    FROM public.planning_block_items i
    JOIN public.planning_blocks b ON b.id = i.block_id AND b.deleted_at IS NULL AND b.block_type = 'pick_list'
                                 AND b.payload ->> 'kind' = 'ideas'
    JOIN public.planning_entries e ON e.id = b.entry_id AND e.deleted_at IS NULL AND e.purpose = 'date_ideas'
   WHERE i.id = p_idea_id AND i.deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_actor(v_idea.relationship_id);
  SELECT e.category_id INTO v_cat FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
   WHERE b.id = v_idea.block_id;
  -- Two taps (or a retry racing the first) make one plan.
  PERFORM pg_advisory_xact_lock(hashtext('planning_plan_date_idea:' || p_id));
  SELECT * INTO v_prior FROM public.planning_entries WHERE id = p_id;
  IF FOUND THEN
    IF v_prior.relationship_id <> v_idea.relationship_id OR v_prior.source_idea_id IS DISTINCT FROM p_idea_id THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"id"}');
    END IF;
    IF v_prior.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
    RETURN public.planning_v2_entry_detail(p_id);
  END IF;

  PERFORM public.create_planning_entry(p_id, v_cat, left(btrim(v_idea.text), 120), true, p_currency,
    CASE WHEN p_date IS NULL THEN NULL ELSE jsonb_build_object('date', p_date) END);

  SELECT * INTO v_text FROM public.planning_blocks
   WHERE entry_id = p_id AND block_type = 'text' AND deleted_at IS NULL AND plain_text ILIKE 'The plan%'
   ORDER BY sort_key, id LIMIT 1;
  v_note := nullif(btrim(coalesce(v_idea.notes, '')), '');
  IF v_text.id IS NOT NULL AND v_note IS NOT NULL THEN
    v_delta := coalesce(v_text.payload -> 'delta', '[]'::jsonb);
    IF jsonb_array_length(v_delta) > 0 AND v_delta -> -1 = '{"insert":"\n"}'::jsonb THEN
      v_delta := v_delta - (jsonb_array_length(v_delta) - 1);
    END IF;
    v_delta := v_delta || jsonb_build_array(jsonb_build_object('insert', v_note || E'\n'));
    v_pay := v_text.payload || jsonb_build_object('delta', v_delta);
    UPDATE public.planning_blocks
       SET payload = v_pay, plain_text = public.planning_v2_validate_block('text', v_pay, NULL, NULL)
     WHERE id = v_text.id;
  END IF;
  IF v_idea.url IS NOT NULL THEN
    INSERT INTO public.planning_blocks (id, relationship_id, entry_id, block_type, sort_key, payload, created_by)
    VALUES (gen_random_uuid(), v_idea.relationship_id, p_id, 'link',
            public.planning_v2_key_after_block(p_id, v_text.id, NULL),
            jsonb_build_object('url', v_idea.url, 'label', 'Link'), auth.uid());
  END IF;
  UPDATE public.planning_entries SET source_idea_id = p_idea_id WHERE id = p_id;
  RETURN public.planning_v2_entry_detail(p_id);
END;
$fn$;

-- "Last time": per idea in this list, the latest When date before today of
-- a live plan made from it. Undated plans don't count.
CREATE OR REPLACE FUNCTION public.list_planning_idea_last_dates(p_block_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $fn$
DECLARE v_block public.planning_blocks; v_today date; v jsonb;
BEGIN
  SELECT * INTO v_block FROM public.planning_blocks
   WHERE id = p_block_id AND deleted_at IS NULL AND block_type = 'pick_list';
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_actor(v_block.relationship_id);
  v_today := public.planning_v2_local_today(auth.uid());
  SELECT coalesce(jsonb_object_agg(x.idea, x.last_date), '{}'::jsonb) INTO v
    FROM (SELECT e.source_idea_id AS idea, max(d.date_start) AS last_date
            FROM public.planning_entries e
            JOIN public.planning_block_items i ON i.id = e.source_idea_id AND i.block_id = p_block_id
            CROSS JOIN LATERAL (
              SELECT b.date_start, b.date_end FROM public.planning_blocks b
               WHERE b.entry_id = e.id AND b.deleted_at IS NULL AND b.block_type = 'date' AND b.date_start IS NOT NULL
               ORDER BY b.sort_key, b.id LIMIT 1) d
           WHERE e.relationship_id = v_block.relationship_id AND e.deleted_at IS NULL AND NOT e.is_template
             AND coalesce(d.date_end, d.date_start) < v_today
           GROUP BY e.source_idea_id) x;
  RETURN v;
END;
$fn$;
