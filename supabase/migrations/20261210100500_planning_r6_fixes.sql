-- Round 6 final-review fixes (.superpowers/sdd/2026-12-05-planning-workspace-round6/final-review.md).
-- Every function below was re-read live (pg_get_functiondef) first.
--   I1  a settled split stays settled when repeat turns on/off (save) and
--       when the bills move turns lines monthly (data step);
--   I2  the bills move converts only OPEN dated Home & bills lines; ticked
--       lines stay one-off; a past-due line rolls to its first month on/after
--       today (couple's day) with no paid months, no money and no push on day one;
--   M1  a pick list's kind never changes;
--   M2  last_done carries who PAID that month;
--   M3  renaming a choice option carries the rows' answers;
--   M4  duplicate names never block editing; the Baby move merges them.
-- The two data steps run here (20261210100100 / 100400 no longer run them).
BEGIN;

-- A currency map plus k times another (zeros dropped).
CREATE OR REPLACE FUNCTION public.planning_v2_net_add(p_a jsonb, p_b jsonb, p_k int)
RETURNS jsonb LANGUAGE sql IMMUTABLE SET search_path = public AS $$
  SELECT coalesce(jsonb_object_agg(x.cur, x.s) FILTER (WHERE x.s <> 0), '{}'::jsonb) FROM (
    SELECT cur, sum(v) AS s FROM (
      SELECT key AS cur, value::text::numeric AS v FROM jsonb_each(coalesce(p_a, '{}'::jsonb))
      UNION ALL
      SELECT key, p_k * value::text::numeric FROM jsonb_each(coalesce(p_b, '{}'::jsonb))) y
    GROUP BY cur) x;
$$;

-- One expense line's part of the split, counted as one-off (+ = user_a owed).
CREATE OR REPLACE FUNCTION public.planning_v2_line_net(p_item public.planning_block_items, p_user_a uuid)
RETURNS jsonb LANGUAGE sql IMMUTABLE SET search_path = public AS $$
  SELECT CASE WHEN p_item.paid_by IS NULL OR p_item.amount_minor IS NULL OR p_item.currency IS NULL
              THEN '{}'::jsonb
              ELSE jsonb_build_object(p_item.currency,
                     CASE WHEN p_item.paid_by = p_user_a THEN 1 ELSE -1 END
                     * public.planning_v2_split_share(p_item.amount_minor, p_item.split_share_minor, p_item.split_pct)) END;
$$;

-- Fix I1 + M4.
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
      text, amount_minor, currency, paid_by, split_share_minor, cells, date_start, date_end, due_date, counts_for, split_pct, repeat_rule, notes)
    VALUES (p_id, v_block.relationship_id, p_block_id, v_actor,
      public.planning_v2_key_after_item(p_block_id, p_after_id, p_id), clock_timestamp(),
      v_cols ->> 'text', (v_cols ->> 'amount_minor')::bigint, v_cols ->> 'currency',
      (v_cols ->> 'paid_by')::uuid, (v_cols ->> 'split_share_minor')::bigint, v_cols -> 'cells',
      (v_cols ->> 'date_start')::date, (v_cols ->> 'date_end')::date, (v_cols ->> 'due_date')::date,
      (v_cols ->> 'counts_for')::date, (v_cols ->> 'split_pct')::smallint,
      nullif(v_cols -> 'repeat_rule', 'null'::jsonb), v_cols ->> 'notes')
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
      cells = CASE WHEN v_cols ? 'cells' THEN coalesce(cells, '{}'::jsonb) || (v_cols -> 'cells') ELSE cells END,
      date_start = CASE WHEN v_cols ? 'date_start' THEN (v_cols ->> 'date_start')::date ELSE date_start END,
      date_end = CASE WHEN v_cols ? 'date_end' THEN (v_cols ->> 'date_end')::date ELSE date_end END,
      due_date = CASE WHEN v_cols ? 'due_date' THEN (v_cols ->> 'due_date')::date ELSE due_date END,
      version = version + 1
    WHERE id = p_id;
  END IF;

  IF v_roll THEN PERFORM public.planning_v2_bill_roll(p_id); END IF;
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
$function$;


-- Fix M1 + M3.
CREATE OR REPLACE FUNCTION public.update_planning_block(p_id uuid, p_version integer, p_payload jsonb, p_date_start date, p_date_end date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_entry_id uuid;
  v_entry    public.planning_entries;
  v_row      public.planning_blocks;
  v_plain    text;
  v_payload  jsonb := coalesce(p_payload, '{}'::jsonb);
  v_stale    text[];
  v_ren      jsonb;
  v_key      text;
  v_map      jsonb;
  v_ncol     jsonb;
BEGIN
  SELECT entry_id INTO v_entry_id FROM public.planning_blocks WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_entry := public.planning_v2_lock_entry(v_entry_id);
  SELECT * INTO v_row FROM public.planning_blocks WHERE id = p_id FOR UPDATE;
  IF v_row.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF p_version IS DISTINCT FROM v_row.version THEN
    PERFORM public.planning_v2_fail('stale_version',
      jsonb_build_object('current', public.planning_v2_block_object(p_id)));
  END IF;
  IF v_row.block_type = 'photo' THEN
    v_payload := (v_payload - 'paths') || jsonb_build_object('paths', coalesce(v_row.payload -> 'paths', '[]'::jsonb));
  ELSIF v_row.block_type = 'date' THEN
    v_payload := v_payload - 'poll_history';
    IF v_row.payload ? 'poll_history' THEN
      v_payload := v_payload || jsonb_build_object('poll_history', v_row.payload -> 'poll_history');
    END IF;
  ELSIF v_row.block_type = 'checklist' THEN
    -- A shopping list stays one: mode is the server's, never the client's.
    v_payload := v_payload - 'mode';
    IF v_row.payload ? 'mode' THEN
      v_payload := v_payload || jsonb_build_object('mode', v_row.payload -> 'mode');
    END IF;
  ELSIF v_row.block_type = 'pick_list' THEN
    -- Fix M1: names stay names (the adder stays hidden), ideas stay ideas.
    IF (v_payload ->> 'kind') IS DISTINCT FROM (v_row.payload ->> 'kind') THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"kind"}');
    END IF;
  ELSIF v_row.block_type = 'table' THEN
    -- Fix M3: renamed choice options ({"key": {"old": "new"}}), never stored.
    v_ren := v_payload -> 'renames';
    v_payload := v_payload - 'renames';
  ELSIF v_row.block_type = 'link' THEN
    v_payload := v_payload - 'preview';
    IF (v_payload ->> 'url') IS NOT DISTINCT FROM (v_row.payload ->> 'url') THEN
      IF v_row.payload ? 'preview' THEN
        v_payload := v_payload || jsonb_build_object('preview', v_row.payload -> 'preview');
      END IF;
    ELSIF v_row.payload -> 'preview' ->> 'image_path' IS NOT NULL THEN
      PERFORM public.queue_media_deletion('planning-media', v_row.payload -> 'preview' ->> 'image_path');
    END IF;
  END IF;
  v_plain := public.planning_v2_validate_block(v_row.block_type, v_payload, p_date_start, p_date_end);
  IF v_row.block_type = 'table' THEN
    SELECT array_agg(o ->> 'key') INTO v_stale FROM jsonb_array_elements(v_row.payload -> 'columns') o
    WHERE NOT EXISTS (SELECT 1 FROM jsonb_array_elements(v_payload -> 'columns') n
                      WHERE n ->> 'key' = o ->> 'key' AND n ->> 'type' = o ->> 'type');
    IF v_stale IS NOT NULL THEN
      -- Deleted rows too, so an Undo can't bring stale values back.
      UPDATE public.planning_block_items SET cells = cells - v_stale, version = version + 1
      WHERE block_id = p_id AND cells ?| v_stale;
    END IF;
    IF v_ren IS NOT NULL AND jsonb_typeof(v_ren) <> 'null' THEN
      IF jsonb_typeof(v_ren) <> 'object' THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"renames"}'); END IF;
      FOR v_key, v_map IN SELECT key, value FROM jsonb_each(v_ren) LOOP
        v_ncol := (SELECT n FROM jsonb_array_elements(v_payload -> 'columns') n
                    WHERE n ->> 'key' = v_key AND n ->> 'type' = 'choice' LIMIT 1);
        IF v_ncol IS NULL OR jsonb_typeof(v_map) <> 'object' OR EXISTS (
             SELECT 1 FROM jsonb_each(v_map) m
              WHERE jsonb_typeof(m.value) <> 'string' OR NOT ((v_ncol -> 'options') @> jsonb_build_array(m.value))) THEN
          PERFORM public.planning_v2_fail('invalid_input', '{"field":"renames"}');
        END IF;
        -- One statement, so a swap (A->B, B->A) lands right. Deleted rows
        -- too, so an Undo brings back the new name.
        UPDATE public.planning_block_items
           SET cells = cells || jsonb_build_object(v_key, v_map -> (cells ->> v_key)), version = version + 1
         WHERE block_id = p_id AND jsonb_typeof(cells -> v_key) = 'string'
           AND v_map ? (cells ->> v_key) AND v_map ->> (cells ->> v_key) <> cells ->> v_key;
      END LOOP;
    END IF;
  END IF;
  UPDATE public.planning_blocks
     SET payload = v_payload, plain_text = v_plain,
         date_start = p_date_start, date_end = p_date_end, version = version + 1
   WHERE id = p_id;
  IF v_row.block_type = 'progress' THEN PERFORM public.planning_v2_maybe_celebrate(v_entry_id, auth.uid()); END IF;
  PERFORM public.planning_v2_touch_entry(v_entry_id, auth.uid());
  PERFORM public.bump_planning_signal(v_entry.relationship_id);
  RETURN public.planning_v2_block_object(p_id);
END;
$function$;


-- Fix M2.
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
    'date_start', i.date_start, 'date_end', i.date_end, -- Round 6 (owner): who added a name to a names list is never shown.
    'created_by', CASE WHEN EXISTS (SELECT 1 FROM public.planning_blocks pb WHERE pb.id = i.block_id
                                     AND pb.block_type = 'pick_list' AND pb.payload ->> 'kind' = 'names')
                       THEN NULL ELSE i.created_by END,
    'created_at', i.created_at,
    'notes', i.notes, 'quantity', i.quantity, 'unit', i.unit,
    'important', i.important, 'subitems', i.subitems,
    'asked_by', i.asked_by, 'ask_state', i.ask_state, 'ask_note', i.ask_note,
    'cheered_by', coalesce((SELECT array_agg(c.user_id ORDER BY c.created_at)
                              FROM public.planning_item_cheers c WHERE c.item_id = i.id), '{}'::uuid[]),
    'repeat_rule', i.repeat_rule,
    'last_done', (SELECT jsonb_build_object('by', o.done_by, 'at', o.done_at, 'due_date', o.due_date,
                                       'paid_by', o.paid_by)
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
    -- Round 6: my own heart and a match, never the partner's heart alone.
    || public.planning_v2_like_state(i.id)
  FROM public.planning_block_items i WHERE i.id = p_id;
$function$;


-- Fix I2 (+I1): only open dated Home & bills lines become monthly. A line
-- already past due moves to its first month on/after today in the couple's
-- day, with no paid month recorded; its old snooze goes, and the push it
-- would get on day one (the day before / the morning after) is marked as
-- sent. A settled plan's baseline moves by what left the split.
CREATE OR REPLACE FUNCTION public.planning_v2_migrate_bill_repeats()
RETURNS int LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE e record; r record; n int := 0; v_today date; v_rule jsonb; v_due date; v_net0 jsonb;
BEGIN
  PERFORM set_config('planning.skip_activity', 'on', true);
  FOR e IN
    SELECT DISTINCT b.entry_id, rel.user_a, rel.user_b FROM public.planning_block_items i
    JOIN public.planning_blocks b ON b.id = i.block_id AND b.block_type = 'expenses' AND b.deleted_at IS NULL
    JOIN public.planning_entries pe ON pe.id = b.entry_id AND pe.deleted_at IS NULL AND NOT pe.is_template
    JOIN public.planning_categories c ON c.id = pe.category_id AND c.seed_key = 'home_bills'
    JOIN public.relationships rel ON rel.id = pe.relationship_id
    WHERE i.deleted_at IS NULL AND i.due_date IS NOT NULL AND i.repeat_rule IS NULL AND i.checked_at IS NULL
  LOOP
    PERFORM 1 FROM public.planning_entries WHERE id = e.entry_id FOR UPDATE;
    v_net0 := public.planning_v2_split_net(e.entry_id);
    v_today := public.planning_v2_local_today(coalesce(e.user_a, e.user_b));
    FOR r IN
      SELECT i.id, i.due_date FROM public.planning_block_items i
      JOIN public.planning_blocks b ON b.id = i.block_id AND b.block_type = 'expenses' AND b.deleted_at IS NULL
      WHERE b.entry_id = e.entry_id AND i.deleted_at IS NULL AND i.due_date IS NOT NULL
        AND i.repeat_rule IS NULL AND i.checked_at IS NULL
      FOR UPDATE OF i
    LOOP
      v_rule := jsonb_build_object('freq', 'monthly', 'anchor_day', extract(day FROM r.due_date)::int);
      v_due := CASE WHEN r.due_date < v_today THEN public.planning_next_due(v_rule, r.due_date, v_today)
                    ELSE r.due_date END;
      UPDATE public.planning_block_items
         SET repeat_rule = v_rule, due_date = v_due, version = version + 1
       WHERE id = r.id;
      IF v_due <> r.due_date THEN
        DELETE FROM public.planning_reminder_snoozes WHERE item_id = r.id;
        INSERT INTO public.planning_reminder_log (kind, subject_id, user_id, period)
        SELECT k.kind, r.id, u.user_id, to_char(v_due, 'YYYY-MM-DD')
          FROM unnest(ARRAY[e.user_a, e.user_b]) AS u(user_id)
         CROSS JOIN unnest(ARRAY['todo', 'todo_overdue']) AS k(kind)
         WHERE u.user_id IS NOT NULL AND v_due <= public.planning_v2_local_today(u.user_id) + 1
        ON CONFLICT DO NOTHING;
      END IF;
      n := n + 1;
    END LOOP;
    UPDATE public.planning_entries
       SET split_settled_net = public.planning_v2_net_add(split_settled_net,
             public.planning_v2_net_add(public.planning_v2_split_net(e.entry_id), v_net0, -1), 1)
     WHERE id = e.entry_id AND split_settled_net IS NOT NULL;
  END LOOP;
  PERFORM set_config('planning.skip_activity', 'off', true);
  IF n > 0 THEN
    RAISE NOTICE 'planning bills: % open lines now repeat monthly (ticked lines stay one-off)', n;
  END IF;
  RETURN n;
END;
$$;

-- Fix M4 (the Baby move merges duplicates).
CREATE OR REPLACE FUNCTION public.planning_v2_move_baby_names()
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_b record; v_i public.planning_block_items; v_col jsonb; v_val jsonb; v_name text; v_full text;
  v_notes text[]; v_s text; v_love boolean; v_any boolean; n int := 0; v_digits int;
  v_done uuid[]; v_keep public.planning_block_items; v_note text;
BEGIN
  PERFORM set_config('planning.skip_activity', 'on', true);
  FOR v_b IN
    SELECT b.*, e.is_template, e.currency AS plan_currency, r.user_a, r.user_b FROM public.planning_blocks b
    JOIN public.planning_entries e ON e.id = b.entry_id AND e.deleted_at IS NULL
    JOIN public.planning_categories c ON c.id = e.category_id
    JOIN public.relationships r ON r.id = b.relationship_id
    WHERE b.block_type = 'table' AND b.deleted_at IS NULL
      AND (c.seed_key = 'baby' OR c.gallery_key = 'baby')
      AND EXISTS (SELECT 1 FROM jsonb_array_elements(b.payload -> 'columns') x WHERE x ->> 'type' = 'text')
      AND (b.payload ->> 'title' = 'Names we like'
           OR EXISTS (SELECT 1 FROM jsonb_array_elements(b.payload -> 'columns') x
                      WHERE x ->> 'type' = 'check' AND lower(btrim(x ->> 'label')) = 'we both love it'))
    FOR UPDATE OF b
  LOOP
    v_digits := CASE WHEN v_b.plan_currency IN ('JPY', 'KRW', 'IDR', 'VND', 'CLP', 'ISK', 'UGX') THEN 0 ELSE 2 END;
    UPDATE public.planning_blocks
       SET block_type = 'pick_list',
           payload = jsonb_build_object('title', coalesce(nullif(btrim(v_b.payload ->> 'title'), ''), 'Names we like'),
                                        'kind', 'names'),
           version = version + 1
     WHERE id = v_b.id;
    v_done := '{}';
    FOR v_i IN SELECT * FROM public.planning_block_items WHERE block_id = v_b.id AND deleted_at IS NULL
               ORDER BY sort_key, id FOR UPDATE LOOP
      v_name := NULL; v_full := NULL; v_notes := '{}'; v_love := false; v_any := false;
      -- The name: the first non-empty text cell, in column order.
      FOR v_col IN SELECT value FROM jsonb_array_elements(v_b.payload -> 'columns') LOOP
        v_val := coalesce(v_i.cells, '{}'::jsonb) -> (v_col ->> 'key');
        IF v_name IS NULL AND v_col ->> 'type' = 'text' AND jsonb_typeof(v_val) = 'string'
           AND btrim(v_val #>> '{}') <> '' THEN
          v_full := btrim(v_val #>> '{}');
          v_name := left(v_full, 120);
          v_any := true;
          v_i.cells := v_i.cells - (v_col ->> 'key');
        END IF;
      END LOOP;
      IF v_full IS NOT NULL AND char_length(v_full) > 120 THEN v_notes := v_notes || v_full; END IF;
      FOR v_col IN SELECT value FROM jsonb_array_elements(v_b.payload -> 'columns') LOOP
        v_val := coalesce(v_i.cells, '{}'::jsonb) -> (v_col ->> 'key');
        CONTINUE WHEN v_val IS NULL OR jsonb_typeof(v_val) = 'null';
        IF v_col ->> 'type' = 'check' THEN
          IF lower(btrim(v_col ->> 'label')) = 'we both love it' THEN
            IF v_val = 'true'::jsonb THEN v_love := true; END IF;
            CONTINUE;
          END IF;
          IF v_val <> 'true'::jsonb THEN CONTINUE; END IF;
          v_s := 'Yes';
        ELSIF v_col ->> 'type' = 'money' AND jsonb_typeof(v_val) = 'number' THEN
          v_s := CASE WHEN v_digits = 0 THEN (v_val #>> '{}')::numeric::bigint::text
                      ELSE to_char((v_val #>> '{}')::numeric / 100, 'FM999999999990.00') END;
        ELSIF v_col ->> 'type' = 'person' AND public.planning_v2_is_uuid(v_val) THEN
          v_s := public.planning_v2_first_name((v_val #>> '{}')::uuid);
        ELSE
          v_s := btrim(v_val #>> '{}');
        END IF;
        CONTINUE WHEN v_s IS NULL OR v_s = '';
        v_any := true;
        v_notes := v_notes || (btrim(coalesce(v_col ->> 'label', '')) || ': ' || v_s);
      END LOOP;
      IF NOT v_any AND NOT v_love THEN
        UPDATE public.planning_block_items SET deleted_at = now(), cells = NULL WHERE id = v_i.id;
        CONTINUE;
      END IF;
      -- Fix M4: the same name twice (case and spaces ignored) becomes one
      -- row: the first keeps its place, the other's notes and hearts join it.
      v_keep := NULL;
      IF v_name IS NOT NULL THEN
        SELECT * INTO v_keep FROM public.planning_block_items
         WHERE id = ANY (v_done) AND deleted_at IS NULL AND lower(btrim(text)) = lower(btrim(v_name))
         ORDER BY sort_key, id LIMIT 1;
      END IF;
      IF v_keep.id IS NOT NULL THEN
        v_note := nullif(array_to_string(v_notes, E'\n'), '');
        IF v_note IS NOT NULL AND position(v_note IN coalesce(v_keep.notes, '')) = 0 THEN
          UPDATE public.planning_block_items
             SET notes = left(concat_ws(E'\n', v_keep.notes, v_note), 2000), version = version + 1
           WHERE id = v_keep.id;
        END IF;
        IF v_love AND NOT v_b.is_template AND v_b.user_a IS NOT NULL AND v_b.user_b IS NOT NULL THEN
          INSERT INTO public.planning_item_likes (item_id, user_id)
          VALUES (v_keep.id, v_b.user_a), (v_keep.id, v_b.user_b)
          ON CONFLICT (item_id, user_id) DO NOTHING;
        END IF;
        UPDATE public.planning_block_items SET deleted_at = now(), cells = NULL WHERE id = v_i.id;
        CONTINUE;
      END IF;
      v_done := v_done || v_i.id;
      UPDATE public.planning_block_items
         SET text = coalesce(v_name, 'Name'),
             notes = nullif(left(array_to_string(v_notes, E'\n'), 2000), ''),
             cells = NULL, version = version + 1
       WHERE id = v_i.id;
      IF v_love AND NOT v_b.is_template AND v_b.user_a IS NOT NULL AND v_b.user_b IS NOT NULL THEN
        INSERT INTO public.planning_item_likes (item_id, user_id)
        VALUES (v_i.id, v_b.user_a), (v_i.id, v_b.user_b)
        ON CONFLICT (item_id, user_id) DO NOTHING;
      END IF;
    END LOOP;
    n := n + 1;
  END LOOP;
  PERFORM set_config('planning.skip_activity', 'off', true);
  IF n > 0 THEN RAISE NOTICE 'planning baby names: % tables moved to the private pick list', n; END IF;
  RETURN n;
END;
$function$;


SELECT public.planning_v2_migrate_bill_repeats();
SELECT public.planning_v2_move_baby_names();

COMMIT;
