-- Planning workspace Round 4, Task 2
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round4.md):
-- a done take-turns occurrence hands the item to the partner of its
-- assignee and clears its ask (no push, no activity); the occurrence row
-- remembers who it was for, who it turned to and the ask, so the ticker's
-- Undo (within 10 minutes) restores them while the item is still with the
-- person it turned to. A tick within 2 minutes of the other member's
-- occurrence of the same item does nothing (one occurrence, one turn).
-- These columns are Undo bookkeeping only: no read returns them, so
-- nothing can count turns. set_planning_block_item_checked re-created from
-- its live definition (attune_spec3a). Grants: 20261208100110.
BEGIN;

ALTER TABLE public.planning_item_occurrences
  ADD COLUMN IF NOT EXISTS assigned_to uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS turned_to uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS prev_ask jsonb
    CHECK (prev_ask IS NULL OR jsonb_typeof(prev_ask) = 'object');

CREATE OR REPLACE FUNCTION public.set_planning_block_item_checked(p_id uuid, p_checked boolean, p_op_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE v_block_id uuid; v_block public.planning_blocks; v_actor uuid; v_row public.planning_block_items;
        v_occ public.planning_item_occurrences; v_turn uuid;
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
  -- Any tick or untick ends the snoozed occurrence (review I1).
  DELETE FROM public.planning_reminder_snoozes WHERE item_id = p_id;

  IF p_checked AND v_row.repeat_rule IS NOT NULL AND v_row.due_date IS NOT NULL AND v_row.checked_at IS NULL THEN
    -- A repeating item: this occurrence is done; the item moves on, open.
    -- Both of you ticking the same occurrence (stale screens, a replay)
    -- counts once: the other member's occurrence of it in the last 2
    -- minutes means this one is already done (Round 4).
    IF NOT EXISTS (SELECT 1 FROM public.planning_item_occurrences o
                    WHERE o.item_id = p_id AND o.done_by IS DISTINCT FROM v_actor
                      AND o.done_at > clock_timestamp() - interval '2 minutes'
                      -- ...and the item still sits where that tick moved it
                      -- (a date edited back since is a new occurrence).
                      AND o.due_date < v_row.due_date) THEN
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
    END IF;
  ELSIF NOT p_checked AND v_row.repeat_rule IS NOT NULL AND v_row.checked_at IS NULL THEN
    -- Undo of my repeating tick, within 10 minutes: the date goes back and
    -- the occurrence is forgotten (review I5). Otherwise nothing to untick.
    SELECT * INTO v_occ FROM public.planning_item_occurrences
     WHERE item_id = p_id AND done_by = v_actor AND done_at > clock_timestamp() - interval '10 minutes'
     ORDER BY done_at DESC LIMIT 1;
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
  RETURN public.planning_v2_item_object(p_id);
END;
$function$;

COMMIT;
