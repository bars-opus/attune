-- A countdown and its date are one item (owner 2026-12-06): tap the
-- countdown, pick a date (or a start and an end), and it counts to it.
-- Order: a Date block it is linked to, else its own date, else the plan's
-- first Date block (as before). Only these change:
--   planning_v2_validate_block  (copied from the live definition, last in
--     20261211100000_planning_itinerary_days.sql): countdown takes dates;
--   planning_v2_countdown_target (20261012200900) and
--   planning_v2_countdown_date_block (20261018210000): its own date;
--   planning_v2_link_to_first_date and planning_v2_link_new_dated_tool
--     (20261018230000): never link a countdown that has its own date.
-- Own dates never reach the calendar or plan lists: those read Date blocks
-- only. Grants in 20261214100810_planning_countdown_own_date_grants.sql.
BEGIN;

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
  -- A countdown may hold its own date (20261214100800).
  IF p_type NOT IN ('date', 'countdown') AND (p_date_start IS NOT NULL OR p_date_end IS NOT NULL) THEN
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
    IF p_date_end IS NOT NULL AND (p_date_start IS NULL OR p_date_end < p_date_start) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"date"}');
    END IF;
  WHEN 'progress' THEN
    -- Round 5: mode 'habit' ("n times a week"); checkin: the weekly check-in switch.
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','mode','unit','checklist_block_id','date_block_id','checkin'])
       OR coalesce(p_payload ->> 'mode', '') NOT IN ('numeric', 'checklist', 'habit')
       OR (p_payload ? 'checkin' AND jsonb_typeof(p_payload -> 'checkin') <> 'boolean')
       OR coalesce(p_payload ->> 'unit', 'count') NOT IN ('count', 'money')
       OR (p_payload ? 'checklist_block_id' AND jsonb_typeof(p_payload -> 'checklist_block_id') <> 'null'
           AND NOT public.planning_v2_is_uuid(p_payload -> 'checklist_block_id'))
       -- date_block_id: the date it is due by (its pace).
       OR (p_payload ? 'date_block_id' AND jsonb_typeof(p_payload -> 'date_block_id') <> 'null'
           AND NOT public.planning_v2_is_uuid(p_payload -> 'date_block_id')) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"progress"}');
    END IF;
  WHEN 'table' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','columns','group_by'])
       OR jsonb_typeof(p_payload -> 'columns') IS DISTINCT FROM 'array'
       OR jsonb_array_length(p_payload -> 'columns') NOT BETWEEN 1 AND 12 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"columns"}');
    END IF;
    FOR v_col IN SELECT value FROM jsonb_array_elements(p_payload -> 'columns') LOOP
      IF jsonb_typeof(v_col) <> 'object'
         OR NOT public.planning_v2_keys_within(v_col, ARRAY['key','label','type','hint','options'])
         -- hint: a short example shown in the column's empty field.
         OR (v_col ? 'hint' AND (jsonb_typeof(v_col -> 'hint') <> 'string'
             OR char_length(btrim(v_col ->> 'hint')) NOT BETWEEN 1 AND 60))
         OR coalesce(v_col ->> 'key', '') !~ '^c[0-9]{1,2}$'
         OR (v_col ->> 'key') = ANY (v_keys)
         OR char_length(btrim(coalesce(v_col ->> 'label', ''))) NOT BETWEEN 1 AND 40
         OR coalesce(v_col ->> 'type', '') NOT IN ('text','number','money','date','check','person','choice') THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"columns"}');
      END IF;
      -- Round 6: a choice column has 1-12 distinct options (1-30 chars);
      -- no other column has options.
      IF (v_col ->> 'type' = 'choice') IS DISTINCT FROM (v_col ? 'options') THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"columns"}');
      END IF;
      IF v_col ? 'options' THEN
        IF jsonb_typeof(v_col -> 'options') <> 'array'
           OR jsonb_array_length(v_col -> 'options') NOT BETWEEN 1 AND 12 THEN
          PERFORM public.planning_v2_fail('invalid_input', '{"field":"columns"}');
        END IF;
        IF EXISTS (SELECT 1 FROM jsonb_array_elements(v_col -> 'options') o
                   WHERE jsonb_typeof(o) <> 'string' OR char_length(btrim(o #>> '{}')) NOT BETWEEN 1 AND 30)
           OR (SELECT count(DISTINCT lower(btrim(o #>> '{}'))) FROM jsonb_array_elements(v_col -> 'options') o)
              <> jsonb_array_length(v_col -> 'options') THEN
          PERFORM public.planning_v2_fail('invalid_input', '{"field":"columns"}');
        END IF;
      END IF;
      v_keys := v_keys || (v_col ->> 'key');
    END LOOP;
    -- Round 7: grouped by day, through one of its own date columns.
    IF p_payload ? 'group_by' AND jsonb_typeof(p_payload -> 'group_by') <> 'null'
       AND (jsonb_typeof(p_payload -> 'group_by') <> 'string' OR NOT EXISTS (
             SELECT 1 FROM jsonb_array_elements(p_payload -> 'columns') c
             WHERE c ->> 'key' = p_payload ->> 'group_by' AND c ->> 'type' = 'date')) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"group_by"}');
    END IF;
  -- Round 6: a list each of you hearts privately (names or ideas).
  WHEN 'pick_list' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','kind'])
       OR coalesce(p_payload ->> 'kind', '') NOT IN ('names', 'ideas') THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"payload"}');
    END IF;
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

CREATE OR REPLACE FUNCTION public.planning_v2_countdown_target(p_block public.planning_blocks)
 RETURNS date
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT coalesce(
    (SELECT d.date_start FROM public.planning_blocks d
     WHERE public.planning_v2_is_uuid(p_block.payload -> 'date_block_id')
       AND d.id = (p_block.payload ->> 'date_block_id')::uuid
       AND d.entry_id = p_block.entry_id AND d.block_type = 'date' AND d.deleted_at IS NULL),
    p_block.date_start,
    (SELECT d.date_start FROM public.planning_blocks d
     WHERE d.entry_id = p_block.entry_id AND d.block_type = 'date' AND d.deleted_at IS NULL
       AND d.date_start IS NOT NULL
     ORDER BY d.sort_key, d.id LIMIT 1));
$function$;

-- Null when it counts to its own date.
CREATE OR REPLACE FUNCTION public.planning_v2_countdown_date_block(p_block public.planning_blocks)
 RETURNS uuid
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT coalesce(
    (SELECT d.id FROM public.planning_blocks d
     WHERE public.planning_v2_is_uuid(p_block.payload -> 'date_block_id')
       AND d.id = (p_block.payload ->> 'date_block_id')::uuid
       AND d.entry_id = p_block.entry_id AND d.block_type = 'date' AND d.deleted_at IS NULL
       AND d.date_start IS NOT NULL),
    CASE WHEN p_block.date_start IS NULL THEN
      (SELECT d.id FROM public.planning_blocks d
       WHERE d.entry_id = p_block.entry_id AND d.block_type = 'date' AND d.deleted_at IS NULL
         AND d.date_start IS NOT NULL
       ORDER BY d.sort_key, d.id LIMIT 1)
    END);
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_link_to_first_date()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
BEGIN
  IF NEW.block_type = 'date' AND (
       SELECT count(*) FROM public.planning_blocks d
       WHERE d.entry_id = NEW.entry_id AND d.block_type = 'date' AND d.deleted_at IS NULL) = 1 THEN
    UPDATE public.planning_blocks t
    SET payload = t.payload || jsonb_build_object('date_block_id', NEW.id), version = t.version + 1
    WHERE t.entry_id = NEW.entry_id AND t.block_type IN ('countdown', 'progress')
      AND t.deleted_at IS NULL AND NOT (t.payload ? 'date_block_id')
      -- A countdown with its own date keeps it.
      AND NOT (t.block_type = 'countdown' AND t.date_start IS NOT NULL);
  END IF;
  RETURN NULL;
END;
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_link_new_dated_tool()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
DECLARE v_only uuid;
BEGIN
  IF NEW.block_type IN ('countdown', 'progress') AND NOT (NEW.payload ? 'date_block_id')
     AND NOT (NEW.block_type = 'countdown' AND NEW.date_start IS NOT NULL) THEN
    SELECT min(d.id::text)::uuid INTO v_only FROM public.planning_blocks d
    WHERE d.entry_id = NEW.entry_id AND d.block_type = 'date' AND d.deleted_at IS NULL
    HAVING count(*) = 1;
    IF v_only IS NOT NULL THEN
      NEW.payload := NEW.payload || jsonb_build_object('date_block_id', v_only);
    END IF;
  END IF;
  RETURN NEW;
END;
$function$;

COMMIT;
