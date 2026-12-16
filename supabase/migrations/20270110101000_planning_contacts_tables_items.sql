-- Contacts, phase 3 (owner 2026-12-11; docs/superpowers/specs/
-- 2026-12-11-contacts-design.md): a Contact column in a table, and a
-- contact on a to-do / checklist item ("who to call" for it).
--   * public.planning_v2_contact_trimmed(jsonb): the one trim of a contact
--     (name, role, each phone and address; empty keys dropped), shared by
--     the Contacts block (20270110100900), a table's contact cell and an
--     item's contact, so every place stores the same shape.
--   * Table: planning_v2_validate_block accepts the column type 'contact'
--     (at most 3 per table, so a row of full cards fits the cells cap);
--     planning_v2_rich_item_fields checks a contact cell with the one shared
--     rule (public.contact_card_ok) and stores it trimmed. Search is
--     unchanged: search_planning_entries reads item text and notes only, and
--     a table row's cells are never in either, so a cell's numbers and
--     addresses are never searched (nor its name: no table cell is).
--     Retyping or removing the column clears its cells (update_planning_block,
--     unchanged), and a copied plan keeps them (planning_v2_copy_blocks copies
--     cells, unchanged).
--   * Item: update_planning_block_item's p_details gains 'contact' (a card,
--     or null to take it off), checked by planning_v2_check_details, stored
--     trimmed in planning_block_items.contact (the Phase 2 column and its
--     CHECK). planning_v2_validate_item already holds it to checklist items.
--     Unchanged and already carrying it: planning_v2_item_object ('contact'),
--     list_planning_todos (the item object), restore_planning_block_item
--     (the row as it was), planning_v2_copy_blocks (copies contact) and
--     export_relationship (an item's 'contact').
--   * Restated from their newest definitions, each with only the change
--     above: planning_v2_validate_block and planning_v2_rich_item_fields
--     (20270110100900), planning_v2_details_keys and
--     planning_v2_check_details (20261207100000), update_planning_block_item
--     (20261208100200).
--   * No push, AI or worker reads a cell or the contact column.
-- Grants in 20270110101010_planning_contacts_tables_items_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE OR REPLACE FUNCTION public.planning_v2_contact_trimmed(p jsonb)
 RETURNS jsonb
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  SELECT CASE WHEN jsonb_typeof(p) = 'object' THEN jsonb_strip_nulls(jsonb_build_object(
    'name', btrim(p ->> 'name'),
    'role', nullif(btrim(coalesce(p ->> 'role', '')), ''),
    'phones', (SELECT jsonb_agg(btrim(x.v) ORDER BY x.n)
                 FROM jsonb_array_elements_text(CASE WHEN jsonb_typeof(p -> 'phones') = 'array'
                                                     THEN p -> 'phones' END)
                      WITH ORDINALITY AS x(v, n)),
    'emails', (SELECT jsonb_agg(btrim(x.v) ORDER BY x.n)
                 FROM jsonb_array_elements_text(CASE WHEN jsonb_typeof(p -> 'emails') = 'array'
                                                     THEN p -> 'emails' END)
                      WITH ORDINALITY AS x(v, n)))) END;
$function$;
COMMENT ON FUNCTION public.planning_v2_contact_trimmed(jsonb) IS
  'A contact (contact_card_ok shape) trimmed: name, role, each phone and email; empty keys dropped. NULL for a non-object.';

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
  -- Contacts (20270110100900): a title only; each contact is an item.
  WHEN 'expenses', 'date_poll', 'dual_clock', 'wishlist', 'contacts' THEN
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
         -- Contacts phase 3 (20270110101000): a contact column.
         OR coalesce(v_col ->> 'type', '') NOT IN ('text','number','money','date','check','person','choice','contact') THEN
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
    -- Contacts final review M-7: at most 3 Contact columns, so a row of
    -- full cards stays inside the 4096-byte cells cap.
    IF (SELECT count(*) FROM jsonb_array_elements(p_payload -> 'columns') c
        WHERE c ->> 'type' = 'contact') > 3 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"columns"}');
    END IF;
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
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','paths','videos'])
       OR (p_payload ? 'paths' AND (jsonb_typeof(p_payload -> 'paths') <> 'array'
           OR jsonb_array_length(p_payload -> 'paths') > 10))
       OR (p_payload ? 'videos' AND jsonb_typeof(p_payload -> 'videos') <> 'object') THEN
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

CREATE OR REPLACE FUNCTION public.planning_v2_rich_item_fields(p_block planning_blocks, p_fields jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $fn$
DECLARE
  v_cell    record;
  v_type    text;
  v_opts    jsonb;
  v_ok      boolean;
  v_amount  numeric;
  v_share   numeric;
  v_paid_by uuid;
  v_cur     text;
  v_start   date;
  v_today   date;
  v_end     date;
  v_pct     int;
  v_card    jsonb;
  v_cells   jsonb := '{}'::jsonb;
BEGIN
  IF p_fields IS NULL OR jsonb_typeof(p_fields) <> 'object' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"fields"}');
  END IF;
  CASE p_block.block_type
  WHEN 'table' THEN
    IF NOT public.planning_v2_keys_within(p_fields, ARRAY['cells'])
       OR jsonb_typeof(p_fields -> 'cells') IS DISTINCT FROM 'object'
       OR octet_length((p_fields -> 'cells')::text) > 4096 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"cells"}');
    END IF;
    FOR v_cell IN SELECT key, value FROM jsonb_each(p_fields -> 'cells') LOOP
      SELECT c ->> 'type', c -> 'options' INTO v_type, v_opts FROM jsonb_array_elements(p_block.payload -> 'columns') c
      WHERE c ->> 'key' = v_cell.key;
      IF v_type IS NULL THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"cells"}'); END IF;
      -- Assigned first: PL/pgSQL ends an IF condition at the first THEN.
      v_ok := jsonb_typeof(v_cell.value) = 'null' OR CASE v_type
          WHEN 'text'   THEN jsonb_typeof(v_cell.value) = 'string' AND char_length(v_cell.value #>> '{}') <= 200
          WHEN 'number' THEN jsonb_typeof(v_cell.value) = 'number'
          WHEN 'money'  THEN public.planning_v2_is_int(v_cell.value) AND (v_cell.value #>> '{}')::numeric >= 0
          WHEN 'date'   THEN jsonb_typeof(v_cell.value) = 'string' AND (v_cell.value #>> '{}') ~ '^\d{4}-\d{2}-\d{2}$'
          WHEN 'check'  THEN jsonb_typeof(v_cell.value) = 'boolean'
          -- Round 6: one of the column's options.
          WHEN 'choice' THEN jsonb_typeof(v_cell.value) = 'string'
                             AND coalesce(v_opts, '[]'::jsonb) @> jsonb_build_array(v_cell.value)
          -- One of the couple, by id.
          WHEN 'person' THEN CASE WHEN public.planning_v2_is_uuid(v_cell.value)
                                  THEN public.planning_v2_is_member(p_block.relationship_id, (v_cell.value #>> '{}')::uuid)
                                  ELSE false END
          -- Contacts phase 3: a contact, by the one shared rule, and still
          -- one once trimmed.
          WHEN 'contact' THEN coalesce(public.contact_card_ok(v_cell.value), false)
                              AND coalesce(public.contact_card_ok(public.planning_v2_contact_trimmed(v_cell.value)), false)
          ELSE false END;
      IF NOT v_ok THEN
        PERFORM public.planning_v2_fail('invalid_input', jsonb_build_object('field', 'cells', 'column', v_cell.key));
      END IF;
      -- A contact is stored trimmed; every other cell as sent.
      v_cells := v_cells || jsonb_build_object(v_cell.key,
        CASE WHEN v_type = 'contact' AND jsonb_typeof(v_cell.value) <> 'null'
             THEN public.planning_v2_contact_trimmed(v_cell.value) ELSE v_cell.value END);
      v_type := NULL;
    END LOOP;
    RETURN jsonb_build_object('cells', v_cells);
  WHEN 'expenses' THEN
    IF NOT public.planning_v2_keys_within(p_fields, ARRAY['label','amount_minor','currency','paid_by','split_share_minor','due_date','split_pct','repeat','topup'])
       OR char_length(btrim(coalesce(p_fields ->> 'label', ''))) NOT BETWEEN 1 AND 120
       OR NOT public.planning_v2_is_int(p_fields -> 'amount_minor') THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"expense"}');
    END IF;
    v_amount := (p_fields ->> 'amount_minor')::numeric;
    IF v_amount < 0 OR v_amount > 1000000000000 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"amount_minor"}');
    END IF;
    v_cur := coalesce(p_fields ->> 'currency',
      (SELECT currency FROM public.planning_entries WHERE id = p_block.entry_id));
    IF v_cur !~ '^[A-Z]{3}$' THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"currency"}'); END IF;
    IF p_fields ? 'paid_by' AND jsonb_typeof(p_fields -> 'paid_by') <> 'null' THEN
      IF NOT public.planning_v2_is_uuid(p_fields -> 'paid_by') THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"paid_by"}');
      END IF;
      v_paid_by := (p_fields ->> 'paid_by')::uuid;
      IF NOT public.planning_v2_is_member(p_block.relationship_id, v_paid_by) THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"paid_by"}');
      END IF;
    END IF;
    IF p_fields ? 'split_share_minor' AND jsonb_typeof(p_fields -> 'split_share_minor') <> 'null' THEN
      IF NOT public.planning_v2_is_int(p_fields -> 'split_share_minor') THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"split_share_minor"}');
      END IF;
      v_share := (p_fields ->> 'split_share_minor')::numeric;
      IF v_share < 0 OR v_share > v_amount THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"split_share_minor"}');
      END IF;
    END IF;
    -- Round 6: a percentage of the other person's share (0-100), or an
    -- amount, never both. A percentage changes only when one is sent.
    IF p_fields ? 'split_pct' AND jsonb_typeof(p_fields -> 'split_pct') <> 'null' THEN
      IF NOT public.planning_v2_is_int(p_fields -> 'split_pct') THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"split_pct"}');
      END IF;
      IF (p_fields ->> 'split_pct')::numeric NOT BETWEEN 0 AND 100 THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"split_pct"}');
      END IF;
      IF v_share IS NOT NULL THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"split"}'); END IF;
      v_pct := (p_fields ->> 'split_pct')::int;
    END IF;
    -- Round 6: a bill repeats monthly ({"freq":"monthly"}) or not (null);
    -- Bills v2: or every 3 months, or every year.
    -- save_planning_rich_item anchors it to the due date.
    IF p_fields ? 'repeat' AND jsonb_typeof(p_fields -> 'repeat') <> 'null'
       AND (p_fields -> 'repeat') NOT IN ('{"freq":"monthly"}'::jsonb, '{"freq":"quarterly"}'::jsonb,
                                          '{"freq":"yearly"}'::jsonb) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"repeat"}');
    END IF;
    -- Bills v2: a prepaid top-up (a JSON boolean); save_planning_rich_item
    -- holds it to no repeat and no due date.
    IF p_fields ? 'topup' AND jsonb_typeof(p_fields -> 'topup') <> 'boolean' THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"topup"}');
    END IF;
    -- A bill's due date: optional, a real calendar day. Only an edit that
    -- names it changes it, so an older app's edit keeps the date.
    IF p_fields ? 'due_date' AND jsonb_typeof(p_fields -> 'due_date') <> 'null' THEN
      IF jsonb_typeof(p_fields -> 'due_date') <> 'string'
         OR (p_fields ->> 'due_date') !~ '^\d{4}-\d{2}-\d{2}$' THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"due_date"}');
      END IF;
      BEGIN
        v_start := (p_fields ->> 'due_date')::date;
      EXCEPTION WHEN others THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"due_date"}');
      END;
    END IF;
    RETURN jsonb_build_object('text', btrim(p_fields ->> 'label'), 'amount_minor', v_amount::bigint,
      'currency', v_cur, 'paid_by', v_paid_by, 'split_share_minor', v_share::bigint)
      || CASE WHEN p_fields ? 'due_date' THEN jsonb_build_object('due_date', v_start) ELSE '{}'::jsonb END
      || CASE WHEN p_fields ? 'split_pct' THEN jsonb_build_object('split_pct', v_pct)
              WHEN v_share IS NOT NULL THEN jsonb_build_object('split_pct', NULL)
              ELSE '{}'::jsonb END
      || CASE WHEN p_fields ? 'repeat' THEN jsonb_build_object('repeat_rule', p_fields -> 'repeat') ELSE '{}'::jsonb END
      || CASE WHEN p_fields ? 'topup' THEN jsonb_build_object('topup', p_fields -> 'topup') ELSE '{}'::jsonb END;
  WHEN 'date_poll' THEN
    IF NOT public.planning_v2_keys_within(p_fields, ARRAY['date_start','date_end','label'])
       OR coalesce(p_fields ->> 'date_start', '') !~ '^\d{4}-\d{2}-\d{2}$'
       OR (p_fields ? 'date_end' AND jsonb_typeof(p_fields -> 'date_end') <> 'null'
           AND coalesce(p_fields ->> 'date_end', '') !~ '^\d{4}-\d{2}-\d{2}$')
       OR (p_fields ? 'label' AND char_length(coalesce(p_fields ->> 'label', '')) > 120) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"date"}');
    END IF;
    BEGIN
      v_start := (p_fields ->> 'date_start')::date;
      v_end := (p_fields ->> 'date_end')::date;
    EXCEPTION WHEN others THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"date"}');
    END;
    IF v_end IS NOT NULL AND v_end < v_start THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"date"}');
    END IF;
    RETURN jsonb_build_object('date_start', v_start, 'date_end', v_end,
      'text', nullif(btrim(coalesce(p_fields ->> 'label', '')), ''));
  WHEN 'progress' THEN
    -- Round 5: a habit mark counts 1 for a day: today (the marker's local
    -- day) or up to 6 days back, never forward. amount_minor, when sent,
    -- must be 1 (an older app's "Add to it").
    IF p_block.payload ->> 'mode' = 'habit' THEN
      IF NOT public.planning_v2_keys_within(p_fields, ARRAY['day','label','amount_minor'])
         OR (p_fields ? 'label' AND char_length(coalesce(p_fields ->> 'label', '')) > 120) THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"mark"}');
      END IF;
      IF p_fields ? 'amount_minor' AND (p_fields -> 'amount_minor') IS DISTINCT FROM '1'::jsonb THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"amount_minor"}');
      END IF;
      v_today := public.planning_v2_local_today(auth.uid());
      IF p_fields ? 'day' AND jsonb_typeof(p_fields -> 'day') <> 'null' THEN
        IF jsonb_typeof(p_fields -> 'day') <> 'string' OR (p_fields ->> 'day') !~ '^\d{4}-\d{2}-\d{2}$' THEN
          PERFORM public.planning_v2_fail('invalid_input', '{"field":"day"}');
        END IF;
        BEGIN
          v_start := (p_fields ->> 'day')::date;
        EXCEPTION WHEN others THEN
          v_start := NULL;
        END;
        IF v_start IS NULL THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"day"}'); END IF;
      ELSE
        v_start := v_today;
      END IF;
      IF v_start NOT BETWEEN v_today - 6 AND v_today THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"day"}');
      END IF;
      RETURN jsonb_build_object('amount_minor', 1,
        'text', nullif(btrim(coalesce(p_fields ->> 'label', '')), ''), 'counts_for', v_start);
    END IF;
    IF p_block.payload ->> 'mode' <> 'numeric' THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"mode"}');
    END IF;
    IF NOT public.planning_v2_keys_within(p_fields, ARRAY['amount_minor','label'])
       OR NOT public.planning_v2_is_int(p_fields -> 'amount_minor')
       OR (p_fields ? 'label' AND char_length(coalesce(p_fields ->> 'label', '')) > 120) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"amount_minor"}');
    END IF;
    -- Cast only once it is known to be a whole number (M7). Below zero is
    -- money taken out (owner 2026-12-06); never zero. The total can't go
    -- below zero: planning_v2_item_amount_guard.
    IF (p_fields ->> 'amount_minor')::numeric NOT BETWEEN -1000000000000 AND 1000000000000
       OR (p_fields ->> 'amount_minor')::numeric = 0 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"amount_minor"}');
    END IF;
    RETURN jsonb_build_object('amount_minor', (p_fields ->> 'amount_minor')::bigint,
      'text', nullif(btrim(coalesce(p_fields ->> 'label', '')), ''));
  -- Contacts (20270110100900): one contact per item, checked by the one
  -- shared rule (public.contact_card_ok) and stored trimmed. The item's
  -- text is the name and its notes the role, so search and the excerpt
  -- read "Kofi Mensah — Caterer" and never a number or an address.
  WHEN 'contacts' THEN
    IF NOT public.planning_v2_keys_within(p_fields, ARRAY['contact'])
       OR NOT coalesce(public.contact_card_ok(p_fields -> 'contact'), false) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"contact"}');
    END IF;
    -- Contacts phase 3: the same trim as a table cell's and an item's.
    v_card := public.planning_v2_contact_trimmed(p_fields -> 'contact');
    IF NOT public.contact_card_ok(v_card) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"contact"}');
    END IF;
    RETURN jsonb_build_object('text', v_card ->> 'name', 'notes', v_card ->> 'role', 'contact', v_card);
  -- Round 6: a pick list's item is a label and an optional note.
  -- Date nights v2: an idea may also hold a link (ideas lists only).
  WHEN 'pick_list' THEN
    IF NOT public.planning_v2_keys_within(p_fields, CASE WHEN p_block.payload ->> 'kind' = 'ideas'
                                                         THEN ARRAY['label','note','url'] ELSE ARRAY['label','note'] END)
       OR jsonb_typeof(p_fields -> 'label') IS DISTINCT FROM 'string'
       OR char_length(btrim(p_fields ->> 'label')) NOT BETWEEN 1 AND 120 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"label"}');
    END IF;
    IF p_fields ? 'note' AND jsonb_typeof(p_fields -> 'note') <> 'null'
       AND (jsonb_typeof(p_fields -> 'note') <> 'string' OR char_length(btrim(p_fields ->> 'note')) > 2000) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"note"}');
    END IF;
    IF p_fields ? 'url' AND (jsonb_typeof(p_fields -> 'url') NOT IN ('null', 'string')
       OR (jsonb_typeof(p_fields -> 'url') = 'string'
           AND (char_length(p_fields ->> 'url') > 2048 OR (p_fields ->> 'url') !~* '^https?://[^[:space:]]+$'))) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"url"}');
    END IF;
    RETURN jsonb_build_object('text', btrim(p_fields ->> 'label'))
      || CASE WHEN p_fields ? 'url' THEN jsonb_build_object('url', p_fields -> 'url') ELSE '{}'::jsonb END
      || CASE WHEN p_fields ? 'note' THEN jsonb_build_object('notes', nullif(btrim(coalesce(p_fields ->> 'note', '')), ''))
              ELSE '{}'::jsonb END;
  ELSE
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}');
  END CASE;
  RETURN NULL;
END;
$fn$;

CREATE OR REPLACE FUNCTION public.planning_v2_details_keys()
 RETURNS text[]
 LANGUAGE sql
 IMMUTABLE
AS $function$
  -- contact: Contacts phase 3 (20270110101000), a checklist item's person.
  SELECT ARRAY['notes','quantity','unit','important','subitems','repeat','reminder','reminder_time','price_minor','contact'];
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
  -- Contacts phase 3: one contact (the one shared rule, still one once
  -- trimmed), or null to take it off.
  IF p_details ? 'contact' AND jsonb_typeof(p_details -> 'contact') <> 'null' AND NOT (
       coalesce(public.contact_card_ok(p_details -> 'contact'), false)
       AND coalesce(public.contact_card_ok(public.planning_v2_contact_trimmed(p_details -> 'contact')), false)) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"contact"}');
  END IF;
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
         -- Contacts phase 3: who to call for it; null takes it off.
         contact   = CASE WHEN v_d ? 'contact' THEN public.planning_v2_contact_trimmed(v_d -> 'contact') ELSE contact END,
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
