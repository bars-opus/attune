-- Planning workspace Round 1, Task 1: item details
-- (docs/superpowers/plans/2026-12-04-planning-workspace-round1.md;
-- spec docs/superpowers/specs/2026-12-04-planning-workspace-upgrade-design.md).
--
-- Checklist items carry notes (<= 2000), quantity (> 0) + unit (<= 12),
-- important, and sub-steps ([{id, text <= 200, done}], <= 20). One update
-- RPC takes them as p_details: a missing key leaves the value, JSON null
-- clears it (important: false). Pre-launch, so the old 6-argument
-- signature is dropped, not kept. The item read returns the new fields and
-- created_at (created_at already existed). Tables hold 500 rows (was 50).
-- Flags: planning_workspace_r1 (the app's new item UI) and
-- planning_activity_push (Task 6's job), both on.
-- planning_v2_details_keys() lists the p_details keys; later Round 1 tasks
-- re-create it with theirs (repeat, reminder, reminder_time).
-- Grants in 20261205100010_planning_item_details_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE public.planning_block_items
  ADD COLUMN notes text,
  ADD COLUMN quantity numeric(10,2),
  ADD COLUMN unit text,
  ADD COLUMN important boolean NOT NULL DEFAULT false,
  ADD COLUMN subitems jsonb NOT NULL DEFAULT '[]'::jsonb,
  ADD CONSTRAINT planning_items_notes_len CHECK (notes IS NULL OR char_length(notes) BETWEEN 1 AND 2000),
  ADD CONSTRAINT planning_items_quantity_pos CHECK (quantity IS NULL OR quantity > 0),
  ADD CONSTRAINT planning_items_unit_len CHECK (unit IS NULL OR char_length(unit) BETWEEN 1 AND 12),
  ADD CONSTRAINT planning_items_subitems_array CHECK (jsonb_typeof(subitems) = 'array' AND jsonb_array_length(subitems) <= 20);

-- ---- Limits: tables hold 500 rows --------------------------------------------
CREATE OR REPLACE FUNCTION public.planning_limits()
RETURNS jsonb LANGUAGE sql IMMUTABLE AS $$
  SELECT '{"categories":50,"blocks_per_entry":200,"items_per_block":500,"payload_bytes":16384,"table_columns":12,"table_rows":500,"photos_per_block":10,"image_bytes":10485760,"text_plain_chars":10000,"entries_page_default":30,"entries_page_max":100,"title_chars":120,"category_name_chars":40,"item_text_chars":500,"section_chars":40,"pinned_per_category":20,"poll_options":20}'::jsonb;
$$;

CREATE OR REPLACE FUNCTION public.planning_v2_item_limit(p_block_type text, OUT max_items int, OUT limit_name text)
LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE p_block_type WHEN 'table' THEN 500 WHEN 'date_poll' THEN 20 ELSE 500 END,
         CASE p_block_type WHEN 'table' THEN 'table_rows' WHEN 'date_poll' THEN 'poll_options' ELSE 'items_per_block' END;
$$;

-- ---- Details ----------------------------------------------------------------
-- The keys p_details may carry (re-created by later Round 1 tasks).
CREATE OR REPLACE FUNCTION public.planning_v2_details_keys()
RETURNS text[] LANGUAGE sql IMMUTABLE AS $$
  SELECT ARRAY['notes','quantity','unit','important','subitems'];
$$;

-- Validates p_details (only keys present) and returns the normalised values
-- to write; raises invalid_input {"field": <key>} on the first bad one.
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
    'important', i.important, 'subitems', i.subitems)
  FROM public.planning_block_items i WHERE i.id = p_id;
$$;

-- ---- The update ---------------------------------------------------------------
DROP FUNCTION public.update_planning_block_item(uuid, int, text, text, uuid, date);

CREATE OR REPLACE FUNCTION public.update_planning_block_item(
  p_id uuid, p_version int, p_text text, p_section text, p_assigned_to uuid, p_due_date date,
  p_details jsonb
) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block_id uuid; v_block public.planning_blocks; v_row public.planning_block_items;
        v_d jsonb := coalesce(p_details, '{}'::jsonb);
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
         version = version + 1
   WHERE id = p_id;
  PERFORM public.planning_v2_touch_entry(v_block.entry_id, auth.uid());
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_item_object(p_id);
END;
$$;

-- ---- Flags -------------------------------------------------------------------
INSERT INTO public.feature_flags (key, enabled) VALUES
  ('planning_workspace_r1', true), ('planning_activity_push', true)
ON CONFLICT (key) DO NOTHING;

COMMIT;
