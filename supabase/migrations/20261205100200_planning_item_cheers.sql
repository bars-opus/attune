-- Planning workspace Round 1, Task 3: Cheers
-- (docs/superpowers/plans/2026-12-04-planning-workspace-round1.md).
--
-- set_planning_item_cheer: a quiet cheer on something the partner ticked.
-- Allowed only while the item is ticked and checked_by is the caller's
-- partner (not the caller); otherwise invalid_input {"field":"cheer"}.
-- On is idempotent, off deletes. No push of any kind: the finisher sees it
-- in the app. Unticking an item deletes its cheers (trigger, so the tick
-- RPC is left alone). The item object carries cheered_by as an array of
-- user ids; there is no count anywhere.
-- The table has RLS on, no policies and no grants: access only through the
-- SECURITY DEFINER functions. Grants in 20261205100210_planning_item_cheers_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE TABLE public.planning_item_cheers (
  item_id uuid NOT NULL REFERENCES public.planning_block_items (id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (item_id, user_id)
);
ALTER TABLE public.planning_item_cheers ENABLE ROW LEVEL SECURITY;   -- server-only, no policies

-- Unticking ends the cheers.
CREATE OR REPLACE FUNCTION public.planning_v2_clear_cheers()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  DELETE FROM public.planning_item_cheers WHERE item_id = NEW.id;
  RETURN NEW;
END;
$$;

CREATE TRIGGER planning_block_items_clear_cheers
  AFTER UPDATE OF checked_at ON public.planning_block_items
  FOR EACH ROW WHEN (NEW.checked_at IS NULL AND OLD.checked_at IS NOT NULL)
  EXECUTE FUNCTION public.planning_v2_clear_cheers();

-- ---- The read (Task 2's, plus cheered_by) ---------------------------------------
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
                            FROM public.planning_item_cheers c WHERE c.item_id = i.id), '{}'::uuid[]))
  FROM public.planning_block_items i WHERE i.id = p_id;
$$;

-- ---- Cheer --------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.set_planning_item_cheer(p_id uuid, p_on boolean)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block_id uuid; v_block public.planning_blocks; v_row public.planning_block_items;
        v_actor uuid := auth.uid();
BEGIN
  SELECT block_id INTO v_block_id FROM public.planning_block_items WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_block := public.planning_v2_lock_block(v_block_id);
  SELECT * INTO v_row FROM public.planning_block_items WHERE id = p_id FOR UPDATE;
  IF v_row.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF p_on IS NULL OR v_row.checked_at IS NULL OR v_row.checked_by IS NULL
     OR v_row.checked_by IS DISTINCT FROM public.planning_v2_partner_of(v_block.relationship_id, v_actor) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"cheer"}');
  END IF;
  IF p_on THEN
    INSERT INTO public.planning_item_cheers (item_id, user_id) VALUES (p_id, v_actor)
    ON CONFLICT (item_id, user_id) DO NOTHING;
  ELSE
    DELETE FROM public.planning_item_cheers WHERE item_id = p_id AND user_id = v_actor;
  END IF;
  PERFORM public.planning_v2_touch_entry(v_block.entry_id, v_actor);
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_item_object(p_id);
END;
$$;

COMMIT;
