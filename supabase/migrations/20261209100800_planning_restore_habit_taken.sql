-- Planning workspace Round 5, final review M3: Undo of a removed habit mark
-- onto a day your partner has counted since hit the one-a-day unique index
-- (23505, shown as a generic error). restore_planning_block_item now refuses
-- it as the save does: invalid_input {field: day, reason: taken, by, at},
-- which the app shows as who counted it and when. Re-created from the live
-- definition; only the pre-check is new.
CREATE OR REPLACE FUNCTION public.restore_planning_block_item(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE v_block_id uuid; v_block public.planning_blocks; v_count int; v_limit record;
        v_day date; v_taken public.planning_block_items;
BEGIN
  SELECT block_id INTO v_block_id FROM public.planning_block_items WHERE id = p_id AND deleted_at IS NOT NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_block := public.planning_v2_lock_block(v_block_id);
  -- A locked poll is a Date block now; its old options stay history (M2).
  IF v_block.block_type NOT IN ('checklist', 'table', 'expenses', 'date_poll', 'progress') THEN
    PERFORM public.planning_v2_fail('not_found');
  END IF;
  -- A habit mark onto a day counted since (final review M3): the same
  -- "taken" refusal as a new mark, with who and when.
  SELECT counts_for INTO v_day FROM public.planning_block_items WHERE id = p_id;
  IF v_block.block_type = 'progress' AND v_day IS NOT NULL THEN
    SELECT * INTO v_taken FROM public.planning_block_items
     WHERE block_id = v_block_id AND counts_for = v_day AND deleted_at IS NULL AND id <> p_id LIMIT 1;
    IF v_taken.id IS NOT NULL THEN
      PERFORM public.planning_v2_fail('invalid_input', jsonb_build_object('field', 'day', 'reason', 'taken',
        'by', v_taken.created_by, 'at', v_taken.created_at));
    END IF;
  END IF;
  v_limit := public.planning_v2_item_limit(v_block.block_type);
  SELECT count(*) INTO v_count FROM public.planning_block_items WHERE block_id = v_block_id AND deleted_at IS NULL;
  IF v_count >= v_limit.max_items THEN
    PERFORM public.planning_v2_fail('limit_reached', jsonb_build_object('limit', v_limit.limit_name));
  END IF;
  UPDATE public.planning_block_items SET deleted_at = NULL, version = version + 1 WHERE id = p_id;
  IF v_block.block_type = 'expenses' THEN
    PERFORM public.planning_v2_audit_expense(v_block.relationship_id, v_block.entry_id, p_id, 'restore',
              NULL, public.planning_v2_item_object(p_id));
  END IF;
  IF v_block.block_type = 'progress' THEN PERFORM public.planning_v2_maybe_celebrate(v_block.entry_id, auth.uid()); END IF;
  PERFORM public.planning_v2_touch_entry(v_block.entry_id, auth.uid());
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_item_object(p_id);
END;
$function$;
