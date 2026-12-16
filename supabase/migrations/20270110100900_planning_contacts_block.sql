-- Contacts, phase 2 (owner 2026-12-11; docs/superpowers/specs/
-- 2026-12-11-contacts-design.md): a Planning block of contacts ("Who to
-- call": the caterer, the midwife, the hotel).
--   * planning_blocks.block_type gains 'contacts' (payload: title only).
--   * planning_block_items.contact jsonb: the person an item holds, checked
--     by public.contact_card_ok (20270110100800), the one shared rule. A
--     CHECK keeps any other writer honest. Later phases (a contact on a
--     to-do / checklist item) use the same column.
--   * Each contact is an item, saved through save_planning_rich_item with
--     fields {"contact": {...}}: planning_v2_rich_item_fields gains a
--     'contacts' branch. The item's text is the name and its notes the
--     role, so search (search_planning_entries reads text and notes, so it
--     is unchanged) finds name and role only, never a number or an address.
--   * Items per block: the existing items_per_block (500; planning_v2_item_limit's
--     default), so the limit function is unchanged.
--   * Restated from their newest definitions, each with only the contacts
--     change: planning_v2_validate_block (20261214102700),
--     planning_v2_rich_item_fields and save_planning_rich_item
--     (20261214102400), planning_v2_item_object (20261214102000),
--     restore_planning_block_item (20261210100300, Undo of a removed
--     contact), planning_v2_copy_blocks (20261214102700: a duplicated plan
--     keeps its contacts) and export_relationship (20261214103500: Download
--     my data has each contact, a table's columns and each row's cells, so
--     a Contact column's cards are in it too).
--   * Purge and deletion: block items are deleted with their plan, block
--     and account (planning_v2_purge, the cascades); the column goes with
--     its row, so nothing changes there.
--   * No push carries a contact: the activity push names only the plan
--     (planning_activity_body), and no worker selects the column.
-- No grants migration: authenticated reaches items only through the
-- functions above; service_role's table grant covers the new column.
BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE public.planning_blocks DROP CONSTRAINT IF EXISTS planning_blocks_block_type_check;
ALTER TABLE public.planning_blocks ADD CONSTRAINT planning_blocks_block_type_check
  CHECK (block_type = ANY (ARRAY['text', 'checklist', 'table', 'date', 'date_poll', 'countdown', 'expenses', 'budget',
                                 'progress', 'photo', 'link', 'place', 'dual_clock', 'wishlist', 'pick_list',
                                 'contacts']));

ALTER TABLE public.planning_block_items ADD COLUMN IF NOT EXISTS contact jsonb;
ALTER TABLE public.planning_block_items DROP CONSTRAINT IF EXISTS planning_items_contact_ok;
ALTER TABLE public.planning_block_items ADD CONSTRAINT planning_items_contact_ok
  CHECK (contact IS NULL OR public.contact_card_ok(contact));
COMMENT ON COLUMN public.planning_block_items.contact IS
  'A contact (public.contact_card_ok shape): a Contacts block item''s person. Never in search text, push or AI.';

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
          ELSE false END;
      IF NOT v_ok THEN
        PERFORM public.planning_v2_fail('invalid_input', jsonb_build_object('field', 'cells', 'column', v_cell.key));
      END IF;
      v_type := NULL;
    END LOOP;
    RETURN jsonb_build_object('cells', p_fields -> 'cells');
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
    v_card := jsonb_strip_nulls(jsonb_build_object(
      'name', btrim(p_fields -> 'contact' ->> 'name'),
      'role', nullif(btrim(coalesce(p_fields -> 'contact' ->> 'role', '')), ''),
      'phones', (SELECT jsonb_agg(btrim(x.v) ORDER BY x.n)
                   FROM jsonb_array_elements_text(CASE WHEN jsonb_typeof(p_fields -> 'contact' -> 'phones') = 'array'
                                                       THEN p_fields -> 'contact' -> 'phones' END)
                        WITH ORDINALITY AS x(v, n)),
      'emails', (SELECT jsonb_agg(btrim(x.v) ORDER BY x.n)
                   FROM jsonb_array_elements_text(CASE WHEN jsonb_typeof(p_fields -> 'contact' -> 'emails') = 'array'
                                                       THEN p_fields -> 'contact' -> 'emails' END)
                        WITH ORDINALITY AS x(v, n))));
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

CREATE OR REPLACE FUNCTION public.save_planning_rich_item(p_id uuid, p_block_id uuid, p_version integer, p_fields jsonb, p_after_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $fn$
DECLARE
  v_block  public.planning_blocks := public.planning_v2_lock_block(p_block_id);
  v_actor  uuid := auth.uid();
  v_row    public.planning_block_items;
  v_cols   jsonb;
  v_before jsonb;
  v_count  int;
  v_limit  record;
  v_taken  public.planning_block_items;
  v_rule   jsonb;
  v_due    date;
  v_roll   boolean := false;
  v_toggle boolean := false;
  v_net0   jsonb;
  v_hyp    jsonb;
  v_ua     uuid;
  v_after  public.planning_block_items;
BEGIN
  SELECT * INTO v_row FROM public.planning_block_items WHERE id = p_id FOR UPDATE;
  IF FOUND AND v_row.block_id <> p_block_id THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"id"}');
  END IF;
  IF FOUND AND v_row.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF p_version IS NULL AND FOUND THEN
    RETURN public.planning_v2_item_object(p_id);         -- create retried
  END IF;
  IF p_version IS NOT NULL AND NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF p_version IS NOT NULL AND p_version <> v_row.version THEN
    PERFORM public.planning_v2_fail('stale_version', jsonb_build_object('current', public.planning_v2_item_object(p_id)));
  END IF;

  v_cols := public.planning_v2_rich_item_fields(v_block, p_fields);

  -- Round 6: a pick list holds each label once (case and spaces ignored).
  -- Fix M4: only a change of name is checked, so an older duplicate (a
  -- restore, the Baby move) never blocks editing either row.
  IF v_block.block_type = 'pick_list' AND v_cols ? 'text'
     AND (p_version IS NULL OR lower(btrim(coalesce(v_row.text, ''))) IS DISTINCT FROM lower(v_cols ->> 'text'))
     AND EXISTS (
       SELECT 1 FROM public.planning_block_items d
        WHERE d.block_id = p_block_id AND d.deleted_at IS NULL AND d.id <> p_id
          AND lower(btrim(d.text)) = lower(v_cols ->> 'text')) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"label","reason":"duplicate"}');
  END IF;

  -- Round 6: a repeating bill. The rule this save leaves (sent, or kept),
  -- anchored to its due date; a repeat always has a date. Turning a repeat
  -- on for a line already paid records that month and moves it on.
  IF v_block.block_type = 'expenses' THEN
    v_rule := CASE WHEN v_cols ? 'repeat_rule' THEN nullif(v_cols -> 'repeat_rule', 'null'::jsonb)
                   WHEN p_version IS NULL THEN NULL ELSE v_row.repeat_rule END;
    v_due := CASE WHEN v_cols ? 'due_date' THEN (v_cols ->> 'due_date')::date
                  WHEN p_version IS NULL THEN NULL ELSE v_row.due_date END;
    IF v_rule IS NOT NULL AND v_due IS NULL THEN v_due := public.planning_v2_local_today(v_actor); END IF;
    IF v_rule IS NOT NULL AND (v_cols ? 'repeat_rule' OR v_due IS DISTINCT FROM v_row.due_date) THEN
      v_rule := (v_rule - 'anchor_day') || jsonb_build_object('anchor_day', extract(day FROM v_due)::int);
    END IF;
    -- Bills v2: a top-up has no repeat and no due date.
    IF coalesce((v_cols ->> 'topup')::boolean, CASE WHEN p_version IS NULL THEN false ELSE v_row.topup END)
       AND (v_rule IS NOT NULL OR v_due IS NOT NULL) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"topup"}');
    END IF;
    v_cols := v_cols || jsonb_build_object('repeat_rule', v_rule, 'due_date', v_due);
    IF p_version IS NOT NULL AND (v_due IS DISTINCT FROM v_row.due_date OR v_rule IS DISTINCT FROM v_row.repeat_rule) THEN
      DELETE FROM public.planning_reminder_snoozes WHERE item_id = p_id;
    END IF;
    v_roll := p_version IS NOT NULL AND v_rule IS NOT NULL AND v_row.repeat_rule IS NULL
              AND v_row.checked_at IS NOT NULL;
    -- Fix I1: repeat on/off moves a line in or out of the split; a settled
    -- plan's baseline moves with it, so turning repeat on or off is never a
    -- balance change by itself.
    v_toggle := p_version IS NOT NULL AND (v_rule IS NULL) <> (v_row.repeat_rule IS NULL);
    IF v_toggle THEN v_net0 := public.planning_v2_split_net(v_block.entry_id); END IF;
  END IF;

  IF p_version IS NULL THEN
    v_limit := public.planning_v2_item_limit(v_block.block_type);
    SELECT count(*) INTO v_count FROM public.planning_block_items WHERE block_id = p_block_id AND deleted_at IS NULL;
    IF v_count >= v_limit.max_items THEN
      PERFORM public.planning_v2_fail('limit_reached', jsonb_build_object('limit', v_limit.limit_name));
    END IF;
    -- Round 5: one habit mark per day for the couple (the block lock
    -- serialises two taps; the partial unique index is the backstop).
    IF v_cols ? 'counts_for' THEN
      SELECT * INTO v_taken FROM public.planning_block_items
       WHERE block_id = p_block_id AND deleted_at IS NULL AND counts_for = (v_cols ->> 'counts_for')::date LIMIT 1;
      IF v_taken.id IS NOT NULL THEN
        PERFORM public.planning_v2_fail('invalid_input', jsonb_build_object('field', 'day', 'reason', 'taken',
          'by', v_taken.created_by, 'at', v_taken.created_at));
      END IF;
    END IF;
    INSERT INTO public.planning_block_items (id, relationship_id, block_id, created_by, sort_key, created_at,
      text, amount_minor, currency, paid_by, split_share_minor, cells, date_start, date_end, due_date, counts_for, split_pct, repeat_rule, notes, topup, url, contact)
    VALUES (p_id, v_block.relationship_id, p_block_id, v_actor,
      public.planning_v2_key_after_item(p_block_id, p_after_id, p_id), clock_timestamp(),
      v_cols ->> 'text', (v_cols ->> 'amount_minor')::bigint, v_cols ->> 'currency',
      (v_cols ->> 'paid_by')::uuid, (v_cols ->> 'split_share_minor')::bigint, v_cols -> 'cells',
      (v_cols ->> 'date_start')::date, (v_cols ->> 'date_end')::date, (v_cols ->> 'due_date')::date,
      (v_cols ->> 'counts_for')::date, (v_cols ->> 'split_pct')::smallint,
      nullif(v_cols -> 'repeat_rule', 'null'::jsonb), v_cols ->> 'notes',
      coalesce((v_cols ->> 'topup')::boolean, false), v_cols ->> 'url',
      -- Contacts (20270110100900): a Contacts block's person.
      v_cols -> 'contact')
    RETURNING * INTO v_row;
    IF char_length(v_row.sort_key) > 32 THEN PERFORM public.planning_v2_rebalance_items(p_block_id); END IF;
    IF v_block.block_type = 'date_poll' THEN PERFORM public.planning_v2_notify_poll(v_block, v_actor); END IF;
  ELSE
    v_before := public.planning_v2_item_object(p_id);
    -- A habit mark moves day only when a day is sent (and that day is free).
    IF v_cols ? 'counts_for' AND p_fields ? 'day' THEN
      SELECT * INTO v_taken FROM public.planning_block_items
       WHERE block_id = p_block_id AND deleted_at IS NULL AND id <> p_id
         AND counts_for = (v_cols ->> 'counts_for')::date LIMIT 1;
      IF v_taken.id IS NOT NULL THEN
        PERFORM public.planning_v2_fail('invalid_input', jsonb_build_object('field', 'day', 'reason', 'taken',
          'by', v_taken.created_by, 'at', v_taken.created_at));
      END IF;
    END IF;
    UPDATE public.planning_block_items SET
      counts_for = CASE WHEN v_cols ? 'counts_for' AND p_fields ? 'day' THEN (v_cols ->> 'counts_for')::date ELSE counts_for END,
      text = CASE WHEN v_cols ? 'text' THEN v_cols ->> 'text' ELSE text END,
      amount_minor = CASE WHEN v_cols ? 'amount_minor' THEN (v_cols ->> 'amount_minor')::bigint ELSE amount_minor END,
      currency = CASE WHEN v_cols ? 'currency' THEN v_cols ->> 'currency' ELSE currency END,
      paid_by = CASE WHEN v_cols ? 'paid_by' THEN (v_cols ->> 'paid_by')::uuid ELSE paid_by END,
      split_share_minor = CASE WHEN v_cols ? 'split_share_minor' THEN (v_cols ->> 'split_share_minor')::bigint ELSE split_share_minor END,
      split_pct = CASE WHEN v_cols ? 'split_pct' THEN (v_cols ->> 'split_pct')::smallint ELSE split_pct END,
      repeat_rule = CASE WHEN v_cols ? 'repeat_rule' THEN nullif(v_cols -> 'repeat_rule', 'null'::jsonb) ELSE repeat_rule END,
      notes = CASE WHEN v_cols ? 'notes' THEN v_cols ->> 'notes' ELSE notes END,
      topup = CASE WHEN v_cols ? 'topup' THEN (v_cols ->> 'topup')::boolean ELSE topup END,
      -- Date nights v2: a new link drops the old link's preview.
      url = CASE WHEN v_cols ? 'url' THEN v_cols ->> 'url' ELSE url END,
      contact = CASE WHEN v_cols ? 'contact' THEN v_cols -> 'contact' ELSE contact END,
      link_preview = CASE WHEN v_cols ? 'url' AND (v_cols ->> 'url') IS DISTINCT FROM url THEN NULL ELSE link_preview END,
      cells = CASE WHEN v_cols ? 'cells' THEN coalesce(cells, '{}'::jsonb) || (v_cols -> 'cells') ELSE cells END,
      date_start = CASE WHEN v_cols ? 'date_start' THEN (v_cols ->> 'date_start')::date ELSE date_start END,
      date_end = CASE WHEN v_cols ? 'date_end' THEN (v_cols ->> 'date_end')::date ELSE date_end END,
      due_date = CASE WHEN v_cols ? 'due_date' THEN (v_cols ->> 'due_date')::date ELSE due_date END,
      version = version + 1
    WHERE id = p_id;
  END IF;

  IF v_roll THEN PERFORM public.planning_v2_bill_roll(p_id); END IF;
  -- Bills v2 (review I3): a paid one-off made a top-up keeps its payment,
  -- as one in its history (dated the day it was paid), and is no longer
  -- ticked; the split and Spent count it once, as before.
  IF p_version IS NOT NULL AND v_block.block_type = 'expenses' AND NOT v_row.topup
     AND v_row.checked_at IS NOT NULL AND (v_cols ->> 'topup')::boolean IS TRUE THEN
    INSERT INTO public.planning_item_occurrences (item_id, due_date, done_by, done_at,
                                                  amount_minor, currency, paid_by, split_share_minor, split_pct)
    SELECT i.id, (v_row.checked_at AT TIME ZONE coalesce(public.notification_recipient_tz(v_actor), 'UTC'))::date,
           coalesce(v_row.checked_by, v_actor), v_row.checked_at,
           i.amount_minor, i.currency, i.paid_by, i.split_share_minor, i.split_pct
      FROM public.planning_block_items i WHERE i.id = p_id;
    UPDATE public.planning_block_items SET checked_at = NULL, checked_by = NULL WHERE id = p_id;
  END IF;
  IF v_toggle THEN
    SELECT r.user_a INTO v_ua FROM public.relationships r WHERE r.id = v_block.relationship_id;
    SELECT * INTO v_after FROM public.planning_block_items WHERE id = p_id;
    -- What the split would be had the line stayed one-off (with this edit).
    v_hyp := CASE WHEN v_rule IS NOT NULL
                  THEN public.planning_v2_net_add(public.planning_v2_net_add(v_net0,
                         public.planning_v2_line_net(v_row, v_ua), -1), public.planning_v2_line_net(v_after, v_ua), 1)
                  ELSE v_net0 END;
    UPDATE public.planning_entries
       SET split_settled_net = public.planning_v2_net_add(split_settled_net,
             public.planning_v2_net_add(public.planning_v2_split_net(v_block.entry_id), v_hyp, -1), 1)
     WHERE id = v_block.entry_id AND split_settled_net IS NOT NULL;
  END IF;
  IF v_block.block_type = 'expenses' THEN
    PERFORM public.planning_v2_audit_expense(v_block.relationship_id, v_block.entry_id, p_id,
      CASE WHEN p_version IS NULL THEN 'create' ELSE 'update' END, v_before, public.planning_v2_item_object(p_id));
  END IF;
  IF v_block.block_type = 'progress' THEN PERFORM public.planning_v2_maybe_celebrate(v_block.entry_id, v_actor); END IF;
  PERFORM public.planning_v2_touch_entry(v_block.entry_id, v_actor);
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_item_object(p_id);
END;
$fn$;

CREATE OR REPLACE FUNCTION public.planning_v2_item_object(p_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT jsonb_build_object(
    'id', i.id, 'sort_key', i.sort_key, 'text', i.text, 'section', i.section,
    'checked_at', i.checked_at, 'checked_by', i.checked_by,
    'assigned_to', i.assigned_to, 'due_date', i.due_date, 'version', i.version,
    'amount_minor', i.amount_minor, 'currency', i.currency, 'paid_by', i.paid_by,
    'split_share_minor', i.split_share_minor, 'split_pct', i.split_pct, 'cells', i.cells,
    'date_start', i.date_start, 'date_end', i.date_end, -- Round 6 (owner): who added a name to a names list is never shown.
    'created_by', CASE WHEN EXISTS (SELECT 1 FROM public.planning_blocks pb WHERE pb.id = i.block_id
                                     AND pb.block_type = 'pick_list' AND pb.payload ->> 'kind' = 'names')
                       THEN NULL ELSE i.created_by END,
    'created_at', i.created_at,
    'notes', i.notes, 'quantity', i.quantity, 'unit', i.unit,
    'important', i.important, 'subitems', i.subitems,
    'asked_by', i.asked_by, 'ask_state', i.ask_state, 'ask_note', i.ask_note,
    'cheered_by', coalesce((SELECT array_agg(c.user_id ORDER BY c.created_at)
                              FROM public.planning_item_cheers c WHERE c.item_id = i.id), '{}'::uuid[]),
    'repeat_rule', i.repeat_rule,
    -- Bills v2: a prepaid top-up.
    'topup', i.topup,
    'last_done', (SELECT jsonb_build_object('by', o.done_by, 'at', o.done_at, 'due_date', o.due_date,
                                       'paid_by', o.paid_by, 'amount_minor', o.amount_minor)
                    FROM public.planning_item_occurrences o WHERE o.item_id = i.id
                   ORDER BY o.done_at DESC, o.id LIMIT 1),
    'reminder', i.reminder,
    'reminder_time', to_char(i.reminder_time, 'HH24:MI'),
    'url', i.url, 'link_preview', i.link_preview,
    -- Round 5: the day a habit mark counts for (NULL on every other item).
    'counts_for', i.counts_for,
    'wish_owner', i.wish_owner, 'wish_given_at', i.wish_given_at,
    -- "I got it" (owner 2026-12-07): the wisher got it themselves.
    'wish_got_self', i.wish_got_self,
    -- Contacts (20270110100900): the person a Contacts block's item holds.
    'contact', i.contact,
    'claimed_by_me', EXISTS (SELECT 1 FROM public.planning_wish_claims w
                             WHERE w.item_id = i.id AND w.claimer = auth.uid()))
    -- Round 6: my own heart and a match, never the partner's heart alone.
    || public.planning_v2_like_state(i.id)
  FROM public.planning_block_items i WHERE i.id = p_id;
$function$

;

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
  IF v_block.block_type NOT IN ('checklist', 'table', 'expenses', 'date_poll', 'progress', 'pick_list', 'contacts') THEN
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
    IF v_b.block_type = 'photo' THEN v_payload := (v_payload - 'videos') || '{"paths":[]}'::jsonb; END IF;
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
      assigned_to, due_date, amount_minor, currency, split_share_minor, split_pct, date_start, date_end, cells,
      wish_owner, url, link_preview, notes, important, quantity, unit, repeat_rule, topup, contact)
    SELECT gen_random_uuid(), p_rel, v_new, p_actor, sort_key, text, section,
      assigned_to,
      -- A bill comes round again: a past due date on an expense moves to the
      -- same day of the first month that isn't past (clamped to its last
      -- day). Anything else keeps its date.
      CASE WHEN v_b.block_type = 'expenses' AND due_date < current_date
           THEN public.planning_v2_next_due(due_date, current_date) ELSE due_date END,
      amount_minor, currency, split_share_minor, split_pct, date_start, date_end,
      CASE WHEN cells IS NULL THEN NULL ELSE cells - v_checks END,
      -- A wish keeps who wished it and what it is; its preview picture is in
      -- the source plan's folder (re-fetched on the next edit).
      CASE WHEN v_b.block_type = 'wishlist' THEN wish_owner END,
      CASE WHEN v_b.block_type = 'wishlist' THEN url END,
      CASE WHEN v_b.block_type = 'wishlist' THEN link_preview - 'image_path' END,
      -- A contact's notes are its role (20270110100900).
      CASE WHEN v_b.block_type IN ('wishlist', 'pick_list', 'contacts') THEN notes END,
      CASE WHEN v_b.block_type = 'wishlist' THEN important ELSE false END,
      -- A shopping list keeps how much of each (Round 3).
      CASE WHEN v_b.payload ->> 'mode' = 'groceries' THEN quantity END,
      CASE WHEN v_b.payload ->> 'mode' = 'groceries' THEN unit END,
      -- A bill keeps repeating (Round 6); its paid months stay behind.
      CASE WHEN v_b.block_type = 'expenses' THEN repeat_rule END,
      -- Bills v2: a top-up stays a top-up.
      CASE WHEN v_b.block_type = 'expenses' THEN topup ELSE false END,
      -- Contacts (20270110100900): the person comes along, as a copy.
      contact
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

CREATE OR REPLACE FUNCTION public.export_relationship(p_user_id uuid, p_relationship_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  v_rel public.relationships;
  v_i_am_a boolean;
  v_out jsonb;
  v_start date;
BEGIN
  -- Only a relationship the person is in (re-review M6: callers are the
  -- worker's, but the ids are never trusted).
  SELECT * INTO v_rel FROM public.relationships
  WHERE id = p_relationship_id AND p_user_id IN (user_a, user_b);
  IF NOT FOUND THEN RETURN '{}'::jsonb; END IF;
  v_i_am_a := v_rel.user_a = p_user_id;
  v_start := least(v_rel.created_at::date, coalesce(v_rel.started_at, v_rel.created_at::date));

  v_out := jsonb_build_object(
    'status', v_rel.status,
    'started_on', v_rel.started_at,
    'ended_at', v_rel.ended_at,
    'partner_first_name', (
      SELECT CASE WHEN split_part(btrim(u.display_name), ' ', 1) ~ '^\+?[0-9 ()-]*$' THEN NULL
                  ELSE split_part(btrim(u.display_name), ' ', 1) END
      FROM public.users u
      WHERE u.id = CASE WHEN v_i_am_a THEN v_rel.user_b ELSE v_rel.user_a END),

    -- Chat is paged separately (export_chat_page): a long history must
    -- not be one statement or one in-memory value (plan review I7).
    'chat_messages', (SELECT count(*) FROM public.messages m
                      WHERE m.relationship_id = p_relationship_id AND NOT m.is_system_notice
                        AND coalesce(m.media_type, '') <> 'streak'),

    'places', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'from', public.export_who(p_user_id, pu.user_id), 'at', pu.created_at,
        'label', pu.label, 'note', pu.note, 'city', pu.city, 'country', pu.country,
        -- The partner's exact spots over time would be a location history of
        -- them: their pins keep only the place names (plan review I2).
        'latitude', CASE WHEN pu.user_id = p_user_id THEN pu.latitude END,
        'longitude', CASE WHEN pu.user_id = p_user_id THEN pu.longitude END) ORDER BY pu.created_at)
      FROM public.place_updates pu WHERE pu.relationship_id = p_relationship_id
    ), '[]'::jsonb),

    -- Planning: entries, blocks, items. Templates and deleted rows out;
    -- expenses as a flat per-entry list, no totals (D.2, D6).
    'planning', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'title', e.title, 'status', e.status, 'currency', e.currency,
        'created_by', public.export_who(p_user_id, e.created_by), 'created_at', e.created_at,
        'blocks', coalesce((
          SELECT jsonb_agg(jsonb_build_object(
            'type', b.block_type, 'text', b.plain_text,
            'date_start', b.date_start, 'date_end', b.date_end,
            'photos', CASE WHEN b.block_type = 'photo' THEN (
              SELECT jsonb_agg('media/' || public.export_file_name('planning', x.path))
              FROM jsonb_array_elements_text(coalesce(b.payload->'paths', '[]'::jsonb)) AS x(path)) END,
            'url', CASE WHEN b.block_type = 'link' THEN b.payload->>'url' END,
            -- A table's columns (key, label, type), so its rows' cells read
            -- (Contacts final review I-2).
            'columns', CASE WHEN b.block_type = 'table' THEN b.payload->'columns' END,
            'created_by', public.export_who(p_user_id, b.created_by),
            'items', coalesce((
              SELECT jsonb_agg(jsonb_build_object(
                'text', it.text, 'section', it.section, 'done', it.checked_at IS NOT NULL,
                'due', it.due_date, 'amount_minor', it.amount_minor, 'currency', it.currency,
                'paid_by', public.export_who(p_user_id, it.paid_by),
                'assigned_to', public.export_who(p_user_id, it.assigned_to),
                'date_start', it.date_start, 'date_end', it.date_end)
                -- Contacts (20270110100900): the whole card (name, role,
                -- numbers, addresses); it is the couple's own plan.
                || CASE WHEN it.contact IS NOT NULL THEN jsonb_build_object('contact', it.contact)
                        ELSE '{}'::jsonb END
                -- A table row's cells, all of them, a Contact column's card
                -- included (Contacts final review I-2).
                || CASE WHEN it.cells IS NOT NULL THEN jsonb_build_object('cells', it.cells)
                        ELSE '{}'::jsonb END ORDER BY it.sort_key)
              FROM public.planning_block_items it
              WHERE it.block_id = b.id AND it.deleted_at IS NULL), '[]'::jsonb)
          ) ORDER BY b.sort_key)
          FROM public.planning_blocks b
          WHERE b.entry_id = e.id AND b.deleted_at IS NULL), '[]'::jsonb)
      ) ORDER BY e.created_at)
      FROM public.planning_entries e
      WHERE e.relationship_id = p_relationship_id AND e.deleted_at IS NULL AND NOT e.is_template
    ), '[]'::jsonb),

    -- Calendar: exactly what the person sees (their private items, shared
    -- items, "Busy" for the partner's busy-only; never the partner's private).
    -- Events the person created or that were shared with them (D.2): never
    -- the partner's private or busy-only items (plan review I3). The whole
    -- relationship, not a window (D.3 #5).
    'calendar', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'kind', t.item_kind, 'id', 'c' || t.rank_id, 'date', t.item_date,
        'starts_at', t.starts_at, 'ends_at', t.ends_at, 'all_day', t.all_day,
        'title', t.title, 'visibility', t.visibility,
        'note', t.note, 'location', t.location,
        'recurring', t.recurring, 'continuation', t.continuation,
        'created_by', public.export_who(p_user_id, t.created_by)) ORDER BY t.item_date)
      FROM (
        SELECT ti.*,
               dense_rank() OVER (ORDER BY ti.item_kind, ti.item_id) AS rank_id,
               CASE WHEN ti.item_kind = 'event' THEN ce.note END AS note,
               CASE WHEN ti.item_kind = 'event' THEN ce.location_name END AS location,
               coalesce(ce.rrule IS NOT NULL OR ce.ritual_id IS NOT NULL, false) AS recurring,
               coalesce(NOT ti.all_day AND ti.starts_at IS NOT NULL
                 AND ti.item_date > (ti.starts_at AT TIME ZONE coalesce(ti.tz, 'UTC'))::date, false) AS continuation
        FROM public.together_items_for(p_user_id, p_relationship_id, v_start, current_date + 365) ti
        LEFT JOIN public.couple_events ce ON ti.item_kind = 'event' AND ce.id = ti.item_id
        WHERE ti.item_kind IN ('event', 'reminder', 'planning_date')
          AND NOT (ti.visibility = 'busy_only' AND ti.created_by IS DISTINCT FROM p_user_id)
      ) t
    ), '[]'::jsonb),

    'reminders', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'type', r.reminder_type, 'title', r.title, 'note', r.note,
        'remind_at', r.remind_at, 'recurrence', r.recurrence) ORDER BY r.remind_at)
      FROM public.reminders r WHERE r.relationship_id = p_relationship_id
    ), '[]'::jsonb),

    -- Spec 1 W5 (§4.3 W5): About us, its values and who changed each one
    -- ('me' or 'partner', never an id) and when.
    'about_us', (
      SELECT jsonb_build_object(
        'together_since', cp.together_since,
        'together_since_precision', cp.together_since_precision,
        'stage', cp.stage, 'stage_words', cp.stage_words,
        'ceremonies', cp.ceremonies, 'living', cp.living,
        'children', cp.children, 'child_age_bands', to_jsonb(cp.child_age_bands),
        'anniversary_source', cp.anniversary_source,
        'changes', coalesce((
          SELECT jsonb_agg(jsonb_build_object(
            'field', c.field, 'by', public.export_who(p_user_id, c.by), 'at', c.at) ORDER BY c.at, c.field)
          FROM (VALUES ('together_since', cp.together_since_changed_by, cp.together_since_changed_at),
                       ('stage', cp.stage_changed_by, cp.stage_changed_at),
                       ('ceremonies', cp.ceremonies_changed_by, cp.ceremonies_changed_at),
                       ('living', cp.living_changed_by, cp.living_changed_at),
                       ('children', cp.children_changed_by, cp.children_changed_at),
                       ('anniversary', cp.anniversary_changed_by, cp.anniversary_changed_at)) AS c(field, by, at)
          WHERE c.at IS NOT NULL), '[]'::jsonb))
      FROM public.couple_profiles cp WHERE cp.relationship_id = p_relationship_id),

    -- Spec 2 W9 (§3.9, I-13): the How we met card, each message as both saw it.
    'how_we_met', (SELECT jsonb_agg(jsonb_build_object( -- Spec 2 W9
        'from', public.export_who(p_user_id, (x.v->>'by')::uuid), 'kind', x.v->>'kind', -- Spec 2 W9
        'question', x.v->'question_id', -- Spec 2 W9 (final server fix, M-2): a guided answer keeps its question
        'text', x.v->>'text', 'at', x.v->'at') ORDER BY x.n) -- Spec 2 W9
      FROM public.couple_how_we_met h, jsonb_array_elements(h.items) WITH ORDINALITY AS x(v, n) -- Spec 2 W9
      WHERE h.relationship_id = p_relationship_id), -- Spec 2 W9

    'moments', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'type', t.event_type, 'title', t.title, 'note', t.note, 'on', t.occurred_at,
        'logged_by', public.export_who(p_user_id, t.logged_by),
        -- Spec 7 (B2; review I6): shared through "Share a win".
        'win', CASE WHEN t.is_win THEN true END) ORDER BY t.occurred_at)
      FROM public.timeline_events t
      WHERE t.relationship_id = p_relationship_id AND t.deleted_at IS NULL
        AND (t.visibility = 'shared' OR t.logged_by = p_user_id)
    ), '[]'::jsonb),

    -- The person's own stories only (the partner's are not exportable).
    'my_stories', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'type', s.media_type, 'on', s.occurred_on, 'at', s.created_at,
        'media_file', 'media/' || public.export_story_file_name(s.media_key, s.media_type),
        'place', (SELECT jsonb_build_object('label', sp.label, 'latitude', sp.lat, 'longitude', sp.lng)
                  FROM public.story_places sp WHERE sp.story_item_id = s.id)) ORDER BY s.created_at)
      FROM public.story_items s
      WHERE s.relationship_id = p_relationship_id AND s.author_id = p_user_id AND s.deleted_at IS NULL
    ), '[]'::jsonb),

    -- Shared Pulse history and verdicts (both already saw them); role-free.
    'pulse', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'week_ending', ps.week_ending, 'overall', ps.overall_score,
        'communication', ps.communication, 'connection', ps.connection,
        'conflict_health', ps.conflict_health, 'alignment', ps.alignment,
        'confidence', ps.data_confidence) ORDER BY ps.week_ending)
      FROM public.pulse_scores ps WHERE ps.relationship_id = p_relationship_id
    ), '[]'::jsonb),
    'verdicts', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'period_start', v.period_start, 'period_end', v.period_end,
        'headline', v.headline,
        'strengths', (SELECT jsonb_agg(jsonb_build_object('title', x->>'title', 'body', x->>'body'))
                      FROM jsonb_array_elements(coalesce(v.strengths, '[]'::jsonb)) x),
        'watch_areas', (SELECT jsonb_agg(jsonb_build_object('title', x->>'title', 'body', x->>'body'))
                        FROM jsonb_array_elements(coalesce(v.watch_areas, '[]'::jsonb)) x),
        'one_action', v.one_action, 'disclaimer', v.disclaimer) ORDER BY v.period_start)
      FROM public.verdicts v WHERE v.relationship_id = p_relationship_id AND v.status = 'published'
    ), '[]'::jsonb),

    -- Games: the person's own answers always; the partner's only once the
    -- round revealed them (both answered).
    'game_rounds', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'game', coalesce(gs.game_type, r.game_type, 'love_map'),
        'question', r.question_text_snapshot,
        'at', r.created_at,
        'my_answer', CASE WHEN v_i_am_a THEN r.answer_a ELSE r.answer_b END,
        'partner_answer', CASE WHEN r.both_answered THEN
                            CASE WHEN v_i_am_a THEN r.answer_b ELSE r.answer_a END END) ORDER BY r.created_at)
      FROM public.game_session_rounds r
      LEFT JOIN public.game_sessions gs ON gs.id = r.session_id
      WHERE coalesce(r.relationship_id, gs.relationship_id) = p_relationship_id
        AND (r.answer_a IS NOT NULL OR r.answer_b IS NOT NULL)
    ), '[]'::jsonb),
    'thirty_six_answers', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'question', r.question_text_snapshot,
        'from', public.export_who(p_user_id, a.user_id),
        'answer', a.answer_text, 'at', a.submitted_at) ORDER BY a.submitted_at)
      FROM public.thirty_six_question_answers a
      JOIN public.game_session_rounds r ON r.id = a.round_id
      JOIN public.game_sessions gs ON gs.id = r.session_id
      WHERE gs.relationship_id = p_relationship_id AND NOT coalesce(a.is_removed, false)
        AND (a.user_id = p_user_id OR r.both_answered)
    ), '[]'::jsonb),
    -- The person's own This-or-That picks (plan review M3).
    'this_or_that_picks', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'question', r.question_text_snapshot, 'picked', a.choice, 'at', r.created_at) ORDER BY r.created_at)
      FROM public.this_or_that_round_answers a
      JOIN public.game_session_rounds r ON r.id = a.round_id
      JOIN public.game_sessions gs ON gs.id = r.session_id
      WHERE gs.relationship_id = p_relationship_id AND a.user_id = p_user_id
    ), '[]'::jsonb),
    'love_map_truths', coalesce((
      SELECT jsonb_agg(jsonb_build_object(
        'about', public.export_who(p_user_id, t.subject_id), 'truth', t.truth_text))
      FROM public.mirror_round_truth t
      JOIN public.game_session_rounds r ON r.id = t.round_id
      LEFT JOIN public.game_sessions gs ON gs.id = r.session_id
      WHERE coalesce(r.relationship_id, gs.relationship_id) = p_relationship_id
        AND (t.subject_id = p_user_id OR r.both_answered)
    ), '[]'::jsonb)
  );
  RETURN v_out;
END;
$function$;

COMMIT;
