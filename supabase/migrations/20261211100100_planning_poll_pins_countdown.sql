-- Round 7 Task 2 (docs/superpowers/plans/2026-12-05-planning-workspace-round7.md):
-- locking a date poll pins every countdown in the plan that has no live
-- linked date to the locked dates (the poll block, now a Date block).
-- Re-created from the live definition: lock_planning_poll.
BEGIN;

CREATE OR REPLACE FUNCTION public.lock_planning_poll(p_block_id uuid, p_item_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_block   public.planning_blocks := public.planning_v2_lock_block(p_block_id);
  v_item    public.planning_block_items;
  v_votes   int;
  v_history jsonb;
  v_skip    text;
BEGIN
  IF v_block.block_type <> 'date_poll' THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}'); END IF;
  SELECT * INTO v_item FROM public.planning_block_items
  WHERE id = p_item_id AND block_id = p_block_id AND deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  SELECT count(*) INTO v_votes FROM public.planning_poll_votes v JOIN public.relationships r ON r.id = v_block.relationship_id
  WHERE v.item_id = p_item_id AND v.user_id IN (r.user_a, r.user_b);
  IF v_votes < 2 THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"votes"}'); END IF;

  SELECT coalesce(jsonb_agg(jsonb_strip_nulls(jsonb_build_object(
           'date_start', i.date_start, 'date_end', i.date_end, 'label', i.text,
           'votes', (SELECT count(*) FROM public.planning_poll_votes v WHERE v.item_id = i.id),
           'chosen', i.id = p_item_id)) ORDER BY i.sort_key, i.id), '[]'::jsonb)
    INTO v_history
  FROM public.planning_block_items i WHERE i.block_id = p_block_id AND i.deleted_at IS NULL;

  UPDATE public.planning_block_items SET deleted_at = now() WHERE block_id = p_block_id AND deleted_at IS NULL;
  UPDATE public.planning_blocks
     SET block_type = 'date', date_start = v_item.date_start, date_end = v_item.date_end, plain_text = NULL,
         payload = jsonb_build_object('title', coalesce(payload ->> 'title', 'Dates'), 'poll_history', v_history),
         version = version + 1
   WHERE id = p_block_id;
  -- Round 7: a countdown with no live linked date now counts to these dates,
  -- so another Date block in the plan can't take the count. One pinned to a
  -- live Date block keeps it. The pin records no activity of its own.
  v_skip := current_setting('planning.skip_activity', true);
  PERFORM set_config('planning.skip_activity', 'on', true);
  UPDATE public.planning_blocks c
     SET payload = c.payload || jsonb_build_object('date_block_id', p_block_id), version = c.version + 1
   WHERE c.entry_id = v_block.entry_id AND c.block_type = 'countdown' AND c.deleted_at IS NULL
     AND NOT EXISTS (
       SELECT 1 FROM public.planning_blocks d
        WHERE public.planning_v2_is_uuid(c.payload -> 'date_block_id')
          AND d.id = (c.payload ->> 'date_block_id')::uuid
          AND d.entry_id = c.entry_id AND d.block_type = 'date' AND d.deleted_at IS NULL);
  PERFORM set_config('planning.skip_activity', coalesce(v_skip, ''), true);
  PERFORM public.planning_v2_touch_entry(v_block.entry_id, auth.uid());
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_block_object(p_block_id);
END;
$function$;

COMMIT;
