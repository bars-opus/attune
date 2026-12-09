-- Home & bills v2 Task 3 (docs/superpowers/plans/2026-12-08-home-bills.md):
-- "How much this time?" set_planning_block_item_checked gains
-- p_amount_minor: paying a repeating expense line with it sets the line's
-- amount first, so the paid month and its audit carry it. Ignored for
-- anything else; negative refused. The 4-argument version is replaced (a
-- new trailing default), so one function remains.
BEGIN;
DROP FUNCTION IF EXISTS public.set_planning_block_item_checked(uuid, boolean, uuid, date);
CREATE OR REPLACE FUNCTION public.set_planning_block_item_checked(p_id uuid, p_checked boolean, p_op_id uuid, p_due_date date DEFAULT NULL::date,
  p_amount_minor bigint DEFAULT NULL::bigint)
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
  -- Bills v2: "How much this time?" (whole minor units, never negative).
  IF p_amount_minor IS NOT NULL AND (p_amount_minor < 0 OR p_amount_minor > 1000000000000) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"amount_minor"}');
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
      -- Bills v2: paying a bill can name this time's amount; the line takes
      -- it (next time's guess), and the paid month and its audit carry it.
      IF v_block.block_type = 'expenses' AND p_amount_minor IS NOT NULL THEN
        v_row.amount_minor := p_amount_minor;
        -- A fixed share above this time's amount can't stand: back to an
        -- equal split, on the month and the line (review I2).
        IF v_row.split_share_minor > p_amount_minor THEN v_row.split_share_minor := NULL; END IF;
      END IF;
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
             amount_minor = CASE WHEN v_block.block_type = 'expenses' THEN v_row.amount_minor ELSE amount_minor END,
             split_share_minor = CASE WHEN v_block.block_type = 'expenses' THEN v_row.split_share_minor ELSE split_share_minor END,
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
$function$

;
COMMIT;
