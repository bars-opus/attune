-- An amount goal can be taken out of (owner 2026-12-06): a contribution
-- below zero is money taken out ("Take out"), never more than the goal
-- holds. And "Why this matters to us" sits last in the Goals template.
--   planning_v2_rich_item_fields (copied from the live definition): a
--     numeric goal's amount may be below zero, never zero.
--   planning_block_items: the "amount >= 0" CHECK becomes a trigger
--     (planning_v2_item_amount_guard) that keeps every other block at zero
--     or more, and keeps a goal's live total at zero or more after a
--     take-out, a take-back or a restore (the writers hold the block lock,
--     so the sum is stable).
--   The Goals starter (v6): Why this matters to us after the Steps. Goal
--     templates already made: that line moved below their last block.
--     Couples' own goal plans are left as they arranged them.
-- Grants in 20261214101010_planning_goal_take_out_grants.sql.
BEGIN;

CREATE OR REPLACE FUNCTION public.planning_v2_rich_item_fields(p_block public.planning_blocks, p_fields jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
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
  WHEN 'pick_list' THEN
    IF NOT public.planning_v2_keys_within(p_fields, ARRAY['label','note'])
       OR jsonb_typeof(p_fields -> 'label') IS DISTINCT FROM 'string'
       OR char_length(btrim(p_fields ->> 'label')) NOT BETWEEN 1 AND 120 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"label"}');
    END IF;
    IF p_fields ? 'note' AND jsonb_typeof(p_fields -> 'note') <> 'null'
       AND (jsonb_typeof(p_fields -> 'note') <> 'string' OR char_length(btrim(p_fields ->> 'note')) > 2000) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"note"}');
    END IF;
    RETURN jsonb_build_object('text', btrim(p_fields ->> 'label'))
      || CASE WHEN p_fields ? 'note' THEN jsonb_build_object('notes', nullif(btrim(coalesce(p_fields ->> 'note', '')), ''))
              ELSE '{}'::jsonb END;
  ELSE
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}');
  END CASE;
  RETURN NULL;
END;
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_item_amount_guard()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block public.planning_blocks; v_total numeric;
BEGIN
  SELECT * INTO v_block FROM public.planning_blocks WHERE id = NEW.block_id;
  IF NEW.amount_minor < 0
     AND NOT (v_block.block_type = 'progress' AND v_block.payload ->> 'mode' = 'numeric') THEN
    RAISE EXCEPTION 'planning_block_items amount_minor below zero'
      USING ERRCODE = 'check_violation', CONSTRAINT = 'planning_block_items_amount_minor_check';
  END IF;
  -- A goal's total: only a change that lowers it is checked, so an edit
  -- elsewhere never trips on it.
  IF v_block.block_type = 'progress' AND v_block.payload ->> 'mode' = 'numeric'
     AND (CASE WHEN NEW.deleted_at IS NULL THEN coalesce(NEW.amount_minor, 0) ELSE 0 END)
       < (CASE WHEN TG_OP = 'UPDATE' AND OLD.deleted_at IS NULL THEN coalesce(OLD.amount_minor, 0) ELSE 0 END) THEN
    SELECT coalesce(sum(i.amount_minor), 0) INTO v_total
    FROM public.planning_block_items i
    WHERE i.block_id = NEW.block_id AND i.deleted_at IS NULL AND i.id <> NEW.id;
    IF v_total + (CASE WHEN NEW.deleted_at IS NULL THEN coalesce(NEW.amount_minor, 0) ELSE 0 END) < 0 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"amount_minor","reason":"below_zero"}');
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

ALTER TABLE public.planning_block_items DROP CONSTRAINT IF EXISTS planning_block_items_amount_minor_check;
DROP TRIGGER IF EXISTS planning_block_items_amount_guard ON public.planning_block_items;
CREATE TRIGGER planning_block_items_amount_guard
  BEFORE INSERT OR UPDATE OF amount_minor, deleted_at ON public.planning_block_items
  FOR EACH ROW EXECUTE FUNCTION public.planning_v2_item_amount_guard();

-- The Goals starter: Why this matters to us last.
UPDATE public.planning_starter_templates
SET version = version + 1,
    blocks = (SELECT jsonb_agg(value ORDER BY (value #>> '{payload,delta,0,insert}') = 'Why this matters to us'
                                              AND value ->> 'type' = 'text', ordinality)
              FROM jsonb_array_elements(blocks) WITH ORDINALITY)
WHERE seed_key = 'goals';

-- Goal templates already made: Why this matters to us below the rest.
UPDATE public.planning_blocks w
SET sort_key = public.planning_key_between(
      (SELECT max(x.sort_key) FROM public.planning_blocks x
       WHERE x.entry_id = w.entry_id AND x.deleted_at IS NULL AND x.id <> w.id), NULL),
    version = w.version + 1
FROM public.planning_entries e
JOIN public.planning_categories c ON c.id = e.category_id AND c.seed_key = 'goals'
WHERE w.entry_id = e.id AND e.is_template AND w.deleted_at IS NULL AND w.block_type = 'text'
  AND w.plain_text LIKE 'Why this matters to us%'
  AND EXISTS (SELECT 1 FROM public.planning_blocks x
              WHERE x.entry_id = w.entry_id AND x.deleted_at IS NULL AND x.id <> w.id AND x.sort_key > w.sort_key);

COMMIT;
