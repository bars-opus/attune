-- Planning workspace Round 4, final review fixes
-- (.superpowers/sdd/2026-12-05-planning-workspace-round4/final-review.md):
--  I1 one occurrence, one tick: set_planning_block_item_checked takes the
--     due date the client showed (p_due_date); a repeating tick whose date
--     no longer matches changes nothing and returns the item with
--     "noop": true (replaces the 2-minute guard);
--  M1/M5 Undo undoes only the caller's latest tick and never one the
--     partner ticked after it; an Undo with nothing to undo says "noop";
--  I2 update_planning_block_item refuses turns only when it is newly being
--     turned on without a member owner and a partner; a kept rule ends
--     instead (the repeat stays), so no save fails over turns.
-- Both re-created from their live definitions. Grants: 20261208100210.
BEGIN;

DROP FUNCTION IF EXISTS public.set_planning_block_item_checked(uuid, boolean, uuid);

CREATE OR REPLACE FUNCTION public.set_planning_block_item_checked(p_id uuid, p_checked boolean, p_op_id uuid, p_due_date date DEFAULT NULL)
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
                                                    assigned_to, turned_to, prev_ask)
      VALUES (p_id, v_row.due_date, v_actor, clock_timestamp(), v_row.assigned_to, v_turn,
              CASE WHEN v_turn IS NOT NULL AND v_row.ask_state IS NOT NULL
                   THEN jsonb_build_object('asked_by', v_row.asked_by, 'ask_state', v_row.ask_state,
                                           'ask_note', v_row.ask_note) END);
      -- No push for a turn: the next occurrence's reminder reaches its owner.
      UPDATE public.planning_block_items
         SET due_date = public.planning_next_due(v_row.repeat_rule, v_row.due_date,
                                                 public.planning_v2_local_today(v_actor)),
             assigned_to = coalesce(v_turn, assigned_to),
             asked_by  = CASE WHEN v_turn IS NOT NULL THEN NULL ELSE asked_by END,
             ask_state = CASE WHEN v_turn IS NOT NULL OR ask_state = 'returned' THEN NULL ELSE ask_state END,
             ask_note  = CASE WHEN v_turn IS NOT NULL OR ask_state = 'returned' THEN NULL ELSE ask_note END,
             version = version + 1
       WHERE id = p_id;
      PERFORM set_config('planning.skip_activity', 'off', true);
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
      -- Refused only when it is newly being turned on (final I2); a rule
      -- already taking turns ends instead, so no save fails over it.
      IF v_turns_sent AND v_row.repeat_rule -> 'turns' IS DISTINCT FROM 'true'::jsonb THEN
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

COMMIT;
