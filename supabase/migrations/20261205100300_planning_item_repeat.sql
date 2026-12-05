-- Planning workspace Round 1, Task 4: repeating items
-- (docs/superpowers/plans/2026-12-04-planning-workspace-round1.md).
--
-- A checklist item may repeat: {"freq":"daily"|"weekly"|"monthly"} or
-- {"freq":"weekdays","days":[ISO 1..7, unique, non-empty]}, set through
-- p_details.repeat (null clears). Monthly remembers its day of the month
-- (anchor_day, from the due date when saved) so Jan 31 -> Feb 28 -> Mar 31.
-- A repeat needs a date: saved with none, the item is due today in the
-- caller's zone (UTC when unknown).
-- Ticking a repeating item logs an occurrence (planning_item_occurrences:
-- due_date, done_by, done_at) and moves it to planning_next_due, unticked;
-- the op_id dedupe keeps a replayed tick from advancing twice. The advance
-- marks the transaction (planning.skip_activity) so Task 6's activity
-- trigger ignores it. A tick by the asker ends a hand-back ('returned').
-- The read adds repeat_rule and last_done {by, at}.
-- Grants in 20261205100310_planning_item_repeat_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE public.planning_block_items
  ADD COLUMN repeat_rule jsonb,
  ADD CONSTRAINT planning_items_repeat_object CHECK (repeat_rule IS NULL OR jsonb_typeof(repeat_rule) = 'object');

CREATE TABLE public.planning_item_occurrences (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  item_id uuid NOT NULL REFERENCES public.planning_block_items (id) ON DELETE CASCADE,
  due_date date,
  done_by uuid REFERENCES auth.users (id) ON DELETE SET NULL,
  done_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX planning_item_occurrences_item_idx ON public.planning_item_occurrences (item_id, done_at DESC);
ALTER TABLE public.planning_item_occurrences ENABLE ROW LEVEL SECURITY;

-- The caller's local today (their notification zone, else UTC).
CREATE OR REPLACE FUNCTION public.planning_v2_local_today(p_user uuid)
RETURNS date LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT (now() AT TIME ZONE coalesce(public.notification_recipient_tz(p_user), 'UTC'))::date;
$$;

-- The next due date: the first matching date after p_from; when that is
-- before p_today (missed occurrences), the first matching date on or after
-- p_today instead.
CREATE OR REPLACE FUNCTION public.planning_next_due(p_rule jsonb, p_from date, p_today date)
RETURNS date LANGUAGE plpgsql IMMUTABLE SET search_path = public AS $$
DECLARE
  v_freq text := p_rule ->> 'freq';
  v_anchor int := coalesce((p_rule ->> 'anchor_day')::int, extract(day FROM p_from)::int);
  v_d date;
  v_floor date;
  v_month date;
  i int;
BEGIN
  IF p_from IS NULL OR v_freq IS NULL THEN RETURN NULL; END IF;
  -- Matching dates strictly after p_from, and (missed) on or after p_today.
  v_floor := greatest(p_from + 1, p_today);
  IF v_freq = 'daily' THEN
    RETURN v_floor;
  ELSIF v_freq = 'weekly' THEN
    v_d := p_from + 7;
    IF v_d < p_today THEN
      v_d := p_from + 7 * ceil((p_today - p_from)::numeric / 7)::int;
    END IF;
    RETURN v_d;
  ELSIF v_freq = 'weekdays' THEN
    FOR i IN 0..6 LOOP
      v_d := v_floor + i;
      IF (p_rule -> 'days') @> to_jsonb(extract(isodow FROM v_d)::int) THEN RETURN v_d; END IF;
    END LOOP;
    RETURN NULL;
  ELSIF v_freq = 'monthly' THEN
    v_month := date_trunc('month', p_from)::date;
    LOOP
      v_month := (v_month + interval '1 month')::date;
      v_d := v_month + (least(v_anchor, extract(day FROM (v_month + interval '1 month' - interval '1 day'))::int) - 1);
      IF v_d >= p_today AND v_d > p_from THEN RETURN v_d; END IF;
    END LOOP;
  END IF;
  RETURN NULL;
END;
$$;

-- ---- Details: + repeat ---------------------------------------------------------
CREATE OR REPLACE FUNCTION public.planning_v2_details_keys()
RETURNS text[] LANGUAGE sql IMMUTABLE AS $$
  SELECT ARRAY['notes','quantity','unit','important','subitems','repeat'];
$$;

CREATE OR REPLACE FUNCTION public.planning_v2_check_repeat(p_rule jsonb)
RETURNS void LANGUAGE plpgsql IMMUTABLE SET search_path = public AS $$
BEGIN
  IF p_rule IS NULL OR jsonb_typeof(p_rule) = 'null' THEN RETURN; END IF;
  IF jsonb_typeof(p_rule) <> 'object'
     OR coalesce(p_rule ->> 'freq', '') NOT IN ('daily', 'weekly', 'monthly', 'weekdays')
     OR NOT public.planning_v2_keys_within(p_rule, ARRAY['freq', 'days', 'anchor_day'])
     OR (p_rule ->> 'freq' <> 'weekdays' AND p_rule ? 'days')
     OR (p_rule ->> 'freq' = 'weekdays' AND (
           jsonb_typeof(p_rule -> 'days') IS DISTINCT FROM 'array'
           OR jsonb_array_length(p_rule -> 'days') NOT BETWEEN 1 AND 7
           OR EXISTS (SELECT 1 FROM jsonb_array_elements(p_rule -> 'days') d
                       WHERE jsonb_typeof(d) <> 'number' OR (d #>> '{}') !~ '^[1-7]$')
           OR (SELECT count(DISTINCT d #>> '{}') FROM jsonb_array_elements(p_rule -> 'days') d)
                <> jsonb_array_length(p_rule -> 'days'))) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"repeat"}');
  END IF;
END;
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
END;
$$;

-- ---- The read ----------------------------------------------------------------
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
                   ORDER BY o.done_at DESC, o.id LIMIT 1))
  FROM public.planning_block_items i WHERE i.id = p_id;
$$;

-- ---- The update (Task 2's, plus repeat) -----------------------------------------
CREATE OR REPLACE FUNCTION public.update_planning_block_item(
  p_id uuid, p_version int, p_text text, p_section text, p_assigned_to uuid, p_due_date date,
  p_details jsonb
) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block_id uuid; v_block public.planning_blocks; v_row public.planning_block_items;
        v_d jsonb := coalesce(p_details, '{}'::jsonb); v_actor uuid := auth.uid();
        v_new public.planning_block_items; v_moved boolean;
        v_rule jsonb; v_due date := p_due_date;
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

-- ---- The tick (20261012200900's, plus repeat) -----------------------------------
CREATE OR REPLACE FUNCTION public.set_planning_block_item_checked(p_id uuid, p_checked boolean, p_op_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block_id uuid; v_block public.planning_blocks; v_actor uuid; v_row public.planning_block_items;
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

COMMIT;
