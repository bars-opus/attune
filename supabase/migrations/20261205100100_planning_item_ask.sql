-- Planning workspace Round 1, Task 2: Me / partner / couple, Ask, and the
-- assignment push (docs/superpowers/plans/2026-12-04-planning-workspace-round1.md).
--
-- ask_planning_item: the caller puts a checklist item on their partner
-- with ask_state 'pending' (asked_by = caller); the partner is told at once.
-- answer_planning_item_ask: only the asked person, only while pending.
-- Accept: theirs, the ask is over (no push). Hand back: the asker's again,
-- ask_state 'returned' with an optional note (<= 120), and the asker is
-- told. update_planning_block_item: a change of assignee clears any ask;
-- a change to the partner (not the caller, not nobody) tells the partner;
-- the asker's own save of a handed-back item clears 'returned'.
-- Pushes go through scheduled_notifications (the worker's quiet-hours and
-- copy guards apply), once per item version (source key
-- planning_assign:<item>:<version>). Copy names the caller by first name
-- and never carries item text. The per-plan activity mute (Task 6) never
-- silences these: they need an answer.
-- Grants in 20261205100110_planning_item_ask_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE public.planning_block_items
  ADD COLUMN asked_by uuid REFERENCES auth.users (id) ON DELETE SET NULL,
  ADD COLUMN ask_state text,
  ADD COLUMN ask_note text,
  ADD CONSTRAINT planning_items_ask_state CHECK (ask_state IS NULL OR ask_state IN ('pending', 'returned')),
  ADD CONSTRAINT planning_items_ask_note_len CHECK (ask_note IS NULL OR char_length(ask_note) BETWEEN 1 AND 120);

-- The first word of a person's display name (push copy); never empty.
CREATE OR REPLACE FUNCTION public.planning_v2_first_name(p_user uuid)
RETURNS text LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT coalesce(nullif(split_part(btrim(u.display_name), ' ', 1), ''), 'Your partner')
  FROM (SELECT p_user AS id) x LEFT JOIN public.users u ON u.id = x.id;
$$;

-- The other member of a couple.
CREATE OR REPLACE FUNCTION public.planning_v2_partner_of(p_relationship_id uuid, p_user uuid)
RETURNS uuid LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT CASE WHEN r.user_a = p_user THEN r.user_b WHEN r.user_b = p_user THEN r.user_a END
  FROM public.relationships r WHERE r.id = p_relationship_id;
$$;

-- Queues one immediate push about an item to p_user (once per p_key).
CREATE OR REPLACE FUNCTION public.planning_v2_item_push(
  p_user uuid, p_item public.planning_block_items, p_entry_id uuid, p_body text, p_key text
) RETURNS void LANGUAGE sql SECURITY DEFINER SET search_path = public AS $$
  INSERT INTO public.scheduled_notifications
    (user_id, notification_type, scheduled_for, status, metadata, source_key, created_at, updated_at)
  SELECT p_user, 'immediate', now(), 'pending',
         jsonb_build_object('type', 'planning_entry', 'relationship_id', p_item.relationship_id,
                            'entry_id', p_entry_id, 'item_id', p_item.id,
                            'title', 'To-dos', 'body', p_body),
         p_key, now(), now()
  WHERE p_user IS NOT NULL
  ON CONFLICT (source_key) WHERE source_key IS NOT NULL DO NOTHING;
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
    'asked_by', i.asked_by, 'ask_state', i.ask_state, 'ask_note', i.ask_note)
  FROM public.planning_block_items i WHERE i.id = p_id;
$$;

-- ---- The update (Task 1's, plus the assignee rules) ----------------------------
CREATE OR REPLACE FUNCTION public.update_planning_block_item(
  p_id uuid, p_version int, p_text text, p_section text, p_assigned_to uuid, p_due_date date,
  p_details jsonb
) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block_id uuid; v_block public.planning_blocks; v_row public.planning_block_items;
        v_d jsonb := coalesce(p_details, '{}'::jsonb); v_actor uuid := auth.uid();
        v_new public.planning_block_items; v_moved boolean;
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
  v_moved := p_assigned_to IS DISTINCT FROM v_row.assigned_to;
  UPDATE public.planning_block_items
     SET text = btrim(p_text), section = nullif(btrim(p_section), ''),
         assigned_to = p_assigned_to, due_date = p_due_date,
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
         -- A new owner ends any ask; the asker's own save ends a hand-back.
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

-- ---- Ask ----------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.ask_planning_item(p_id uuid, p_version int)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block_id uuid; v_block public.planning_blocks; v_row public.planning_block_items;
        v_actor uuid := auth.uid(); v_partner uuid; v_new public.planning_block_items;
BEGIN
  SELECT block_id INTO v_block_id FROM public.planning_block_items WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_block := public.planning_v2_lock_block(v_block_id);
  IF v_block.block_type <> 'checklist' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}');
  END IF;
  SELECT * INTO v_row FROM public.planning_block_items WHERE id = p_id FOR UPDATE;
  IF v_row.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF p_version IS DISTINCT FROM v_row.version THEN
    PERFORM public.planning_v2_fail('stale_version',
      jsonb_build_object('current', public.planning_v2_item_object(p_id)));
  END IF;
  v_partner := public.planning_v2_partner_of(v_block.relationship_id, v_actor);
  IF v_partner IS NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  UPDATE public.planning_block_items
     SET assigned_to = v_partner, asked_by = v_actor, ask_state = 'pending', ask_note = NULL,
         version = version + 1
   WHERE id = p_id
  RETURNING * INTO v_new;
  PERFORM public.planning_v2_item_push(v_partner, v_new, v_block.entry_id,
    public.planning_v2_first_name(v_actor) || ' asked you to take something on.',
    'planning_assign:' || p_id || ':' || v_new.version);
  PERFORM public.planning_v2_touch_entry(v_block.entry_id, v_actor);
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_item_object(p_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.answer_planning_item_ask(
  p_id uuid, p_version int, p_accept boolean, p_note text
) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block_id uuid; v_block public.planning_blocks; v_row public.planning_block_items;
        v_actor uuid := auth.uid(); v_new public.planning_block_items; v_note text := nullif(btrim(p_note), '');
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
  IF p_accept IS NULL OR v_row.ask_state IS DISTINCT FROM 'pending'
     OR v_row.assigned_to IS DISTINCT FROM v_actor OR v_row.asked_by IS NULL THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"ask"}');
  END IF;
  IF v_note IS NOT NULL AND char_length(v_note) > 120 THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"note"}');
  END IF;
  IF p_accept THEN
    UPDATE public.planning_block_items
       SET ask_state = NULL, ask_note = NULL, version = version + 1
     WHERE id = p_id RETURNING * INTO v_new;
  ELSE
    UPDATE public.planning_block_items
       SET assigned_to = asked_by, ask_state = 'returned', ask_note = v_note, version = version + 1
     WHERE id = p_id RETURNING * INTO v_new;
    PERFORM public.planning_v2_item_push(v_row.asked_by, v_new, v_block.entry_id,
      public.planning_v2_first_name(v_actor) || ' handed something back.',
      'planning_assign:' || p_id || ':' || v_new.version);
  END IF;
  PERFORM public.planning_v2_touch_entry(v_block.entry_id, v_actor);
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_item_object(p_id);
END;
$$;

COMMIT;
