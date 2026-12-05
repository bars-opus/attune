-- Planning workspace Round 4, Task 1
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round4.md):
-- "Take turns" is repeat_rule.turns = true on a checklist item. The repeat
-- check accepts a boolean `turns`; update_planning_block_item stores only
-- turns:true, refuses it sent without a member assignee and a linked
-- partner, and ends it when a save moves the item to Us / no one. Seeds the
-- planning_workspace_r4 flag. Both functions re-created from their live
-- definitions (attune_spec3a, after Round 3's fixes). Grants: 20261208100010.
BEGIN;

CREATE OR REPLACE FUNCTION public.planning_v2_check_repeat(p_rule jsonb)
 RETURNS void
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO 'public'
AS $function$
BEGIN
  IF p_rule IS NULL OR jsonb_typeof(p_rule) = 'null' THEN RETURN; END IF;
  IF jsonb_typeof(p_rule) <> 'object'
     OR coalesce(p_rule ->> 'freq', '') NOT IN ('daily', 'weekly', 'monthly', 'weekdays')
     OR NOT public.planning_v2_keys_within(p_rule, ARRAY['freq', 'days', 'anchor_day', 'turns'])
     -- Round 4: take turns, a JSON boolean.
     OR (p_rule ? 'turns' AND jsonb_typeof(p_rule -> 'turns') <> 'boolean')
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
$function$;

CREATE OR REPLACE FUNCTION public.update_planning_block_item(p_id uuid, p_version integer, p_text text, p_section text, p_assigned_to uuid, p_due_date date, p_details jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE v_block_id uuid; v_block public.planning_blocks; v_row public.planning_block_items;
        v_d jsonb := coalesce(p_details, '{}'::jsonb); v_actor uuid := auth.uid();
        v_new public.planning_block_items; v_moved boolean;
        v_rule jsonb; v_due date := p_due_date;
        v_kind text; v_time time; v_turns_sent boolean;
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
  IF v_d ? 'price_minor' AND v_block.block_type <> 'checklist' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"price_minor"}');
  END IF;
  -- The rule this save leaves (sent, or kept); a repeat always has a date.
  v_rule := CASE WHEN v_d ? 'repeat' THEN nullif(v_d -> 'repeat', 'null'::jsonb) ELSE v_row.repeat_rule END;
  IF v_rule IS NOT NULL AND v_due IS NULL THEN v_due := public.planning_v2_local_today(v_actor); END IF;
  -- A monthly rule re-anchors when it is sent or its date moves (review I2).
  IF v_rule IS NOT NULL AND (v_d ? 'repeat' OR v_due IS DISTINCT FROM v_row.due_date) THEN
    v_rule := (v_rule - 'anchor_day') || CASE WHEN v_rule ->> 'freq' = 'monthly'
                THEN jsonb_build_object('anchor_day', extract(day FROM v_due)::int) ELSE '{}'::jsonb END;
  END IF;
  -- Round 4: take turns. Only turns:true is stored; it needs a checklist,
  -- a member assignee and a linked partner. Sent without one, refused; kept
  -- while the item moves to Us / no one, it ends (the repeat stays).
  IF v_rule IS NOT NULL AND v_rule -> 'turns' IS DISTINCT FROM 'true'::jsonb THEN
    v_rule := v_rule - 'turns';
  END IF;
  IF v_rule ? 'turns' THEN
    v_turns_sent := v_d ? 'repeat' AND v_d -> 'repeat' -> 'turns' = 'true'::jsonb;
    IF v_block.block_type <> 'checklist'
       OR p_assigned_to IS NULL
       OR public.planning_v2_partner_of(v_block.relationship_id, p_assigned_to) IS NULL THEN
      IF v_turns_sent THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"turns"}');
      END IF;
      v_rule := v_rule - 'turns';
    END IF;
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
         amount_minor = CASE WHEN v_d ? 'price_minor' THEN (v_d ->> 'price_minor')::bigint ELSE amount_minor END,
         currency  = CASE WHEN NOT v_d ? 'price_minor' THEN currency
                          WHEN jsonb_typeof(v_d -> 'price_minor') = 'null' THEN NULL
                          ELSE (SELECT e.currency FROM public.planning_entries e WHERE e.id = v_block.entry_id) END,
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
$function$;

INSERT INTO public.feature_flags (key, enabled) VALUES ('planning_workspace_r4', true)
ON CONFLICT (key) DO UPDATE SET enabled = true;

COMMIT;
