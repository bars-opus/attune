-- Planning workspace Round 3, Task 1 (plan
-- docs/superpowers/plans/2026-12-05-planning-workspace-round3.md): a
-- checklist with payload mode 'groceries' is a shopping list. Items get a
-- price per unit (price_minor -> amount_minor/currency), the aisle is the
-- item's section, and the aisles the couple moves things to are remembered
-- per plan (planning_grocery_aisles). Groceries starter v3; backfill; flag.
-- Shared functions re-created from their live definitions (after Round 2).

-- ---- The aisle memory ---------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.planning_v2_aisle_key(p_text text)
RETURNS text LANGUAGE sql IMMUTABLE SET search_path = public AS $$
  SELECT left(lower(btrim(regexp_replace(coalesce(p_text, ''), '\s+', ' ', 'g'))), 200);
$$;

CREATE TABLE IF NOT EXISTS public.planning_grocery_aisles (
  entry_id        uuid NOT NULL,
  relationship_id uuid NOT NULL,
  item_key        text NOT NULL CHECK (char_length(item_key) BETWEEN 1 AND 200),
  aisle           text NOT NULL CHECK (char_length(aisle) BETWEEN 1 AND 40),
  updated_at      timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (entry_id, item_key),
  FOREIGN KEY (entry_id, relationship_id) REFERENCES public.planning_entries(id, relationship_id) ON DELETE CASCADE
);
ALTER TABLE public.planning_grocery_aisles ENABLE ROW LEVEL SECURITY;

-- A move to another aisle in a shopping list is remembered for the plan;
-- at most the 500 newest per plan.
CREATE OR REPLACE FUNCTION public.planning_v2_remember_aisle()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_entry uuid; v_key text;
BEGIN
  IF NEW.section IS NULL OR NEW.deleted_at IS NOT NULL OR NEW.section IS NOT DISTINCT FROM OLD.section THEN
    RETURN NULL;
  END IF;
  SELECT b.entry_id INTO v_entry FROM public.planning_blocks b
   WHERE b.id = NEW.block_id AND b.block_type = 'checklist' AND b.payload ->> 'mode' = 'groceries';
  v_key := public.planning_v2_aisle_key(NEW.text);
  IF v_entry IS NULL OR v_key = '' THEN RETURN NULL; END IF;
  INSERT INTO public.planning_grocery_aisles (entry_id, relationship_id, item_key, aisle, updated_at)
  VALUES (v_entry, NEW.relationship_id, v_key, NEW.section, clock_timestamp())
  ON CONFLICT (entry_id, item_key) DO UPDATE SET aisle = excluded.aisle, updated_at = excluded.updated_at;
  DELETE FROM public.planning_grocery_aisles g
   WHERE g.entry_id = v_entry
     AND g.item_key IN (SELECT x.item_key FROM public.planning_grocery_aisles x WHERE x.entry_id = v_entry
                        ORDER BY x.updated_at DESC, x.item_key OFFSET 500);
  RETURN NULL;
END $$;

DROP TRIGGER IF EXISTS planning_block_items_aisle_memory ON public.planning_block_items;
CREATE TRIGGER planning_block_items_aisle_memory
  AFTER UPDATE OF section ON public.planning_block_items
  FOR EACH ROW EXECUTE FUNCTION public.planning_v2_remember_aisle();

-- ---- Shared functions (live definitions + Round 3) ----------------------------------------

CREATE OR REPLACE FUNCTION public.planning_v2_validate_block(p_type text, p_payload jsonb, p_date_start date, p_date_end date)
 RETURNS text
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_col  jsonb;
  v_keys text[] := '{}';
BEGIN
  IF p_payload IS NULL OR jsonb_typeof(p_payload) <> 'object' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"payload"}');
  END IF;
  IF octet_length(p_payload::text) > 16384 THEN
    PERFORM public.planning_v2_fail('limit_reached', '{"limit":"payload_bytes"}');
  END IF;
  IF p_type <> 'date' AND (p_date_start IS NOT NULL OR p_date_end IS NOT NULL) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"date"}');
  END IF;
  IF NOT public.planning_v2_title_ok(p_payload) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"title"}');
  END IF;

  CASE p_type
  WHEN 'text' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['delta']) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"payload"}');
    END IF;
    RETURN public.planning_validate_delta(p_payload -> 'delta');
  -- mode: 'groceries' makes a checklist a shopping list (Round 3).
  WHEN 'checklist' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','mode'])
       OR (p_payload ? 'mode' AND (p_payload -> 'mode') IS DISTINCT FROM '"groceries"'::jsonb) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"payload"}');
    END IF;
  WHEN 'expenses', 'date_poll', 'dual_clock', 'wishlist' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title']) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"payload"}');
    END IF;
  WHEN 'budget' THEN
    -- source_block_id: the Expenses or table block it counts (any uuid is
    -- stored; planning_v2_block_computed only follows one in this plan).
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','source_block_id'])
       OR (p_payload ? 'source_block_id' AND jsonb_typeof(p_payload -> 'source_block_id') <> 'null'
           AND NOT public.planning_v2_is_uuid(p_payload -> 'source_block_id')) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"payload"}');
    END IF;
  WHEN 'date' THEN
    -- poll_history is written only by lock_planning_poll.
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','poll_history'])
       OR (p_payload ? 'poll_history' AND (jsonb_typeof(p_payload -> 'poll_history') <> 'array'
           OR jsonb_array_length(p_payload -> 'poll_history') > 20)) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"payload"}');
    END IF;
    IF p_date_end IS NOT NULL AND (p_date_start IS NULL OR p_date_end < p_date_start) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"date"}');
    END IF;
  WHEN 'countdown' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','date_block_id'])
       OR (p_payload ? 'date_block_id' AND jsonb_typeof(p_payload -> 'date_block_id') <> 'null'
           AND NOT public.planning_v2_is_uuid(p_payload -> 'date_block_id')) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"date_block_id"}');
    END IF;
  WHEN 'progress' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','mode','unit','checklist_block_id','date_block_id'])
       OR coalesce(p_payload ->> 'mode', '') NOT IN ('numeric', 'checklist')
       OR coalesce(p_payload ->> 'unit', 'count') NOT IN ('count', 'money')
       OR (p_payload ? 'checklist_block_id' AND jsonb_typeof(p_payload -> 'checklist_block_id') <> 'null'
           AND NOT public.planning_v2_is_uuid(p_payload -> 'checklist_block_id'))
       -- date_block_id: the date it is due by (its pace).
       OR (p_payload ? 'date_block_id' AND jsonb_typeof(p_payload -> 'date_block_id') <> 'null'
           AND NOT public.planning_v2_is_uuid(p_payload -> 'date_block_id')) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"progress"}');
    END IF;
  WHEN 'table' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','columns'])
       OR jsonb_typeof(p_payload -> 'columns') IS DISTINCT FROM 'array'
       OR jsonb_array_length(p_payload -> 'columns') NOT BETWEEN 1 AND 12 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"columns"}');
    END IF;
    FOR v_col IN SELECT value FROM jsonb_array_elements(p_payload -> 'columns') LOOP
      IF jsonb_typeof(v_col) <> 'object'
         OR NOT public.planning_v2_keys_within(v_col, ARRAY['key','label','type','hint'])
         -- hint: a short example shown in the column's empty field.
         OR (v_col ? 'hint' AND (jsonb_typeof(v_col -> 'hint') <> 'string'
             OR char_length(btrim(v_col ->> 'hint')) NOT BETWEEN 1 AND 60))
         OR coalesce(v_col ->> 'key', '') !~ '^c[0-9]{1,2}$'
         OR (v_col ->> 'key') = ANY (v_keys)
         OR char_length(btrim(coalesce(v_col ->> 'label', ''))) NOT BETWEEN 1 AND 40
         OR coalesce(v_col ->> 'type', '') NOT IN ('text','number','money','date','check','person') THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"columns"}');
      END IF;
      v_keys := v_keys || (v_col ->> 'key');
    END LOOP;
  WHEN 'photo' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','paths'])
       OR (p_payload ? 'paths' AND (jsonb_typeof(p_payload -> 'paths') <> 'array'
           OR jsonb_array_length(p_payload -> 'paths') > 10)) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"paths"}');
    END IF;
  WHEN 'link' THEN
    -- A template's link has only a label until the couple adds the address.
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['url','label','preview'])
       OR (p_payload ? 'url' AND (jsonb_typeof(p_payload -> 'url') <> 'string'
           OR char_length(p_payload ->> 'url') > 2048
           OR (p_payload ->> 'url') !~* '^https?://[^[:space:]]+$'))
       OR (p_payload ? 'label' AND char_length(btrim(coalesce(p_payload ->> 'label', ''))) NOT BETWEEN 1 AND 80) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"url"}');
    END IF;
  WHEN 'place' THEN
    -- A template's place has only a title until the couple picks one.
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','name','address','lat','lng'])
       OR (p_payload ? 'name' AND char_length(btrim(coalesce(p_payload ->> 'name', ''))) NOT BETWEEN 1 AND 120)
       OR (NOT p_payload ? 'name' AND (p_payload ? 'address' OR p_payload ? 'lat' OR p_payload ? 'lng'))
       OR char_length(coalesce(p_payload ->> 'address', '')) > 300
       OR (p_payload ? 'lat' AND (jsonb_typeof(p_payload -> 'lat') <> 'number'
           OR (p_payload ->> 'lat')::numeric NOT BETWEEN -90 AND 90))
       OR (p_payload ? 'lng' AND (jsonb_typeof(p_payload -> 'lng') <> 'number'
           OR (p_payload ->> 'lng')::numeric NOT BETWEEN -180 AND 180)) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"place"}');
    END IF;
  ELSE
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}');
  END CASE;
  RETURN NULL;
END;
$function$;

CREATE OR REPLACE FUNCTION public.update_planning_block(p_id uuid, p_version integer, p_payload jsonb, p_date_start date, p_date_end date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_entry_id uuid;
  v_entry    public.planning_entries;
  v_row      public.planning_blocks;
  v_plain    text;
  v_payload  jsonb := coalesce(p_payload, '{}'::jsonb);
  v_stale    text[];
BEGIN
  SELECT entry_id INTO v_entry_id FROM public.planning_blocks WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_entry := public.planning_v2_lock_entry(v_entry_id);
  SELECT * INTO v_row FROM public.planning_blocks WHERE id = p_id FOR UPDATE;
  IF v_row.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF p_version IS DISTINCT FROM v_row.version THEN
    PERFORM public.planning_v2_fail('stale_version',
      jsonb_build_object('current', public.planning_v2_block_object(p_id)));
  END IF;
  IF v_row.block_type = 'photo' THEN
    v_payload := (v_payload - 'paths') || jsonb_build_object('paths', coalesce(v_row.payload -> 'paths', '[]'::jsonb));
  ELSIF v_row.block_type = 'date' THEN
    v_payload := v_payload - 'poll_history';
    IF v_row.payload ? 'poll_history' THEN
      v_payload := v_payload || jsonb_build_object('poll_history', v_row.payload -> 'poll_history');
    END IF;
  ELSIF v_row.block_type = 'checklist' THEN
    -- A shopping list stays one: mode is the server's, never the client's.
    v_payload := v_payload - 'mode';
    IF v_row.payload ? 'mode' THEN
      v_payload := v_payload || jsonb_build_object('mode', v_row.payload -> 'mode');
    END IF;
  ELSIF v_row.block_type = 'link' THEN
    v_payload := v_payload - 'preview';
    IF (v_payload ->> 'url') IS NOT DISTINCT FROM (v_row.payload ->> 'url') THEN
      IF v_row.payload ? 'preview' THEN
        v_payload := v_payload || jsonb_build_object('preview', v_row.payload -> 'preview');
      END IF;
    ELSIF v_row.payload -> 'preview' ->> 'image_path' IS NOT NULL THEN
      PERFORM public.queue_media_deletion('planning-media', v_row.payload -> 'preview' ->> 'image_path');
    END IF;
  END IF;
  v_plain := public.planning_v2_validate_block(v_row.block_type, v_payload, p_date_start, p_date_end);
  IF v_row.block_type = 'table' THEN
    SELECT array_agg(o ->> 'key') INTO v_stale FROM jsonb_array_elements(v_row.payload -> 'columns') o
    WHERE NOT EXISTS (SELECT 1 FROM jsonb_array_elements(v_payload -> 'columns') n
                      WHERE n ->> 'key' = o ->> 'key' AND n ->> 'type' = o ->> 'type');
    IF v_stale IS NOT NULL THEN
      -- Deleted rows too, so an Undo can't bring stale values back.
      UPDATE public.planning_block_items SET cells = cells - v_stale, version = version + 1
      WHERE block_id = p_id AND cells ?| v_stale;
    END IF;
  END IF;
  UPDATE public.planning_blocks
     SET payload = v_payload, plain_text = v_plain,
         date_start = p_date_start, date_end = p_date_end, version = version + 1
   WHERE id = p_id;
  IF v_row.block_type = 'progress' THEN PERFORM public.planning_v2_maybe_celebrate(v_entry_id, auth.uid()); END IF;
  PERFORM public.planning_v2_touch_entry(v_entry_id, auth.uid());
  PERFORM public.bump_planning_signal(v_entry.relationship_id);
  RETURN public.planning_v2_block_object(p_id);
END;
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_details_keys()
 RETURNS text[]
 LANGUAGE sql
 IMMUTABLE
AS $function$
  SELECT ARRAY['notes','quantity','unit','important','subitems','repeat','reminder','reminder_time','price_minor'];
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_check_details(p_details jsonb)
 RETURNS void
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'public'
AS $function$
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
  -- price_minor: the price of one (per unit), in minor units (Round 3).
  IF p_details ? 'price_minor' AND jsonb_typeof(p_details -> 'price_minor') <> 'null' AND (
       NOT public.planning_v2_is_int(p_details -> 'price_minor')
       OR (p_details ->> 'price_minor')::numeric NOT BETWEEN 0 AND 100000000000) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"price_minor"}');
  END IF;
  IF p_details ? 'repeat' THEN PERFORM public.planning_v2_check_repeat(p_details -> 'repeat'); END IF;
  IF p_details ? 'reminder' AND jsonb_typeof(p_details -> 'reminder') <> 'null' AND (
       jsonb_typeof(p_details -> 'reminder') <> 'string'
       OR p_details ->> 'reminder' NOT IN ('default', 'none', 'day_of', 'day_before')) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"reminder"}');
  END IF;
  IF p_details ? 'reminder_time' AND jsonb_typeof(p_details -> 'reminder_time') <> 'null' AND (
       jsonb_typeof(p_details -> 'reminder_time') <> 'string'
       OR p_details ->> 'reminder_time' !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$') THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"reminder_time"}');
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
        v_kind text; v_time time;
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

CREATE OR REPLACE FUNCTION public.planning_v2_block_object(p_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT jsonb_build_object(
    'id', b.id, 'block_type', b.block_type, 'sort_key', b.sort_key,
    'payload', b.payload, 'plain_text', b.plain_text,
    'date_start', b.date_start, 'date_end', b.date_end,
    'target_minor', b.target_minor, 'target_currency', b.target_currency,
    'version', b.version, 'updated_at', b.updated_at,
    'computed', public.planning_v2_block_computed(b),
    'items', coalesce((
      SELECT jsonb_agg(public.planning_v2_item_object(i.id) ORDER BY i.sort_key, i.id)
      FROM public.planning_block_items i WHERE i.block_id = b.id AND i.deleted_at IS NULL), '[]'::jsonb))
  || CASE WHEN b.block_type = 'wishlist' THEN jsonb_build_object(
       'ideas', coalesce((
         SELECT jsonb_agg(public.planning_v2_wish_idea_object(d) ORDER BY d.created_at, d.id)
         FROM public.planning_wish_ideas d WHERE d.block_id = b.id AND d.author = auth.uid()), '[]'::jsonb),
       'wish_notices', coalesce((
         SELECT jsonb_agg(jsonb_build_object('id', n.id, 'wisher', n.wisher, 'text', n.wish_text,
                                             'created_at', n.created_at) ORDER BY n.created_at, n.id)
         FROM public.planning_wish_notices n WHERE n.block_id = b.id AND n.user_id = auth.uid()), '[]'::jsonb))
     ELSE '{}'::jsonb END
  -- A shopping list: the aisles the couple moved things to (Round 3).
  || CASE WHEN b.block_type = 'checklist' AND b.payload ->> 'mode' = 'groceries' THEN jsonb_build_object(
       'aisle_memory', coalesce((
         SELECT jsonb_object_agg(g.item_key, g.aisle) FROM public.planning_grocery_aisles g
         WHERE g.entry_id = b.entry_id), '{}'::jsonb))
     ELSE '{}'::jsonb END
  FROM public.planning_blocks b WHERE b.id = p_id;
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_copy_blocks(p_rel uuid, p_src uuid, p_dst uuid, p_actor uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_b       public.planning_blocks;
  v_new     uuid;
  v_payload jsonb;
  v_map     jsonb := '{}'::jsonb;
  v_ref     text;
  v_checks  text[];
  v_tpl     boolean := (SELECT is_template FROM public.planning_entries WHERE id = p_dst);
BEGIN
  FOR v_b IN SELECT * FROM public.planning_blocks
             WHERE entry_id = p_src AND deleted_at IS NULL ORDER BY sort_key, id LOOP
    v_new := gen_random_uuid();
    v_map := v_map || jsonb_build_object(v_b.id::text, v_new::text);
    v_payload := v_b.payload;
    IF v_b.block_type = 'photo' THEN v_payload := v_payload || '{"paths":[]}'::jsonb; END IF;
    IF v_b.block_type = 'link' AND v_payload ? 'preview' THEN
      v_payload := jsonb_set(v_payload, '{preview}', (v_payload -> 'preview') - 'image_path');
    END IF;
    INSERT INTO public.planning_blocks (id, relationship_id, entry_id, created_by, block_type, sort_key,
      payload, plain_text, date_start, date_end, target_minor, target_currency)
    VALUES (v_new, p_rel, p_dst, p_actor, v_b.block_type, v_b.sort_key,
      v_payload, v_b.plain_text, v_b.date_start, v_b.date_end, v_b.target_minor, v_b.target_currency);
    -- Contributions belong to the occasion they were made for.
    CONTINUE WHEN v_b.block_type = 'progress';
    -- So do yes/no cells ("Paid ✓"); the rest of a row is the plan's shape.
    v_checks := CASE WHEN v_b.block_type = 'table' THEN ARRAY(
                  SELECT c ->> 'key' FROM jsonb_array_elements(v_b.payload -> 'columns') c WHERE c ->> 'type' = 'check')
                ELSE '{}'::text[] END;
    INSERT INTO public.planning_block_items (id, relationship_id, block_id, created_by, sort_key, text, section,
      assigned_to, due_date, amount_minor, currency, split_share_minor, date_start, date_end, cells,
      wish_owner, url, link_preview, notes, important, quantity, unit)
    SELECT gen_random_uuid(), p_rel, v_new, p_actor, sort_key, text, section,
      assigned_to,
      -- A bill comes round again: a past due date on an expense moves to the
      -- same day of the first month that isn't past (clamped to its last
      -- day). Anything else keeps its date.
      CASE WHEN v_b.block_type = 'expenses' AND due_date < current_date
           THEN public.planning_v2_next_due(due_date, current_date) ELSE due_date END,
      amount_minor, currency, split_share_minor, date_start, date_end,
      CASE WHEN cells IS NULL THEN NULL ELSE cells - v_checks END,
      -- A wish keeps who wished it and what it is; its preview picture is in
      -- the source plan's folder (re-fetched on the next edit).
      CASE WHEN v_b.block_type = 'wishlist' THEN wish_owner END,
      CASE WHEN v_b.block_type = 'wishlist' THEN url END,
      CASE WHEN v_b.block_type = 'wishlist' THEN link_preview - 'image_path' END,
      CASE WHEN v_b.block_type = 'wishlist' THEN notes END,
      CASE WHEN v_b.block_type = 'wishlist' THEN important ELSE false END,
      -- A shopping list keeps how much of each (Round 3).
      CASE WHEN v_b.payload ->> 'mode' = 'groceries' THEN quantity END,
      CASE WHEN v_b.payload ->> 'mode' = 'groceries' THEN unit END
    FROM public.planning_block_items WHERE block_id = v_b.id AND deleted_at IS NULL;
    IF v_b.block_type = 'expenses' AND NOT v_tpl THEN
      PERFORM public.planning_v2_audit_expense(p_rel, p_dst, i.id, 'create', NULL, public.planning_v2_item_object(i.id))
      FROM public.planning_block_items i WHERE i.block_id = v_new;
    END IF;
  END LOOP;
  -- The aisles the couple chose come along with the plan (Round 3).
  INSERT INTO public.planning_grocery_aisles (entry_id, relationship_id, item_key, aisle, updated_at)
  SELECT p_dst, p_rel, g.item_key, g.aisle, g.updated_at FROM public.planning_grocery_aisles g
  WHERE g.entry_id = p_src
  ON CONFLICT (entry_id, item_key) DO NOTHING;
  FOREACH v_ref IN ARRAY ARRAY['date_block_id', 'checklist_block_id', 'source_block_id'] LOOP
    UPDATE public.planning_blocks d
       SET payload = CASE WHEN v_map ? (d.payload ->> v_ref)
                          THEN jsonb_set(d.payload, ARRAY[v_ref], v_map -> (d.payload ->> v_ref))
                          ELSE d.payload - v_ref END
     WHERE d.entry_id = p_dst AND d.payload ? v_ref;
  END LOOP;
END;
$function$;

-- ---- Groceries starter v3 and the backfill ------------------------------------------------

UPDATE public.planning_starter_templates
   SET version = 3,
       blocks = (SELECT jsonb_agg(CASE WHEN b ->> 'type' = 'checklist'
                                       THEN jsonb_set(b, '{payload,mode}', '"groceries"') ELSE b END
                                  ORDER BY o)
                 FROM jsonb_array_elements(blocks) WITH ORDINALITY x(b, o))
 WHERE seed_key = 'groceries' AND version < 3;

UPDATE public.planning_blocks b
   SET payload = b.payload || '{"mode":"groceries"}'::jsonb, version = b.version + 1
  FROM public.planning_entries e JOIN public.planning_categories c ON c.id = e.category_id
 WHERE b.entry_id = e.id AND c.seed_key = 'groceries'
   AND b.block_type = 'checklist' AND b.deleted_at IS NULL
   AND NOT (b.payload ? 'mode');

INSERT INTO public.feature_flags (key, enabled) VALUES ('planning_workspace_r3', true)
ON CONFLICT (key) DO NOTHING;
