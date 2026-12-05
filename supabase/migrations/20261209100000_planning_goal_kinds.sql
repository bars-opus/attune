-- Planning workspace Round 5, Task 1
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round5.md):
-- a progress block can be a habit ("n times a week"): target_minor is the
-- times per week (1-7), each mark counts for one day (counts_for), and the
-- week starts on Monday in the reader's own time zone, so "resets weekly" is
-- computed and needs no job. payload.checkin turns on the weekly check-in.
-- A guard keeps a habit's target 1-7 and stops a kind change that would
-- garble existing contributions (a unit change, or money <-> habit).
-- planning_v2_validate_block and planning_v2_block_computed are re-created
-- from their live definitions. Flag planning_workspace_r5.
BEGIN;

-- The day a habit mark counts for (Task 2 writes it); NULL on every other item.
ALTER TABLE public.planning_block_items ADD COLUMN IF NOT EXISTS counts_for date;
CREATE UNIQUE INDEX IF NOT EXISTS planning_block_items_habit_day_key
  ON public.planning_block_items (block_id, counts_for)
  WHERE deleted_at IS NULL AND counts_for IS NOT NULL;

-- The Monday of p_day's week (ISO).
CREATE OR REPLACE FUNCTION public.planning_v2_week_start(p_day date)
RETURNS date LANGUAGE sql IMMUTABLE SET search_path = public AS $$
  SELECT p_day - (extract(isodow FROM p_day)::int - 1);
$$;

-- The day an item counts for in a habit: its mark day, or (an older
-- contribution) the day it was added in its creator's time zone.
CREATE OR REPLACE FUNCTION public.planning_v2_habit_day(p_item public.planning_block_items)
RETURNS date LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT coalesce(p_item.counts_for,
    (p_item.created_at AT TIME ZONE coalesce(public.notification_recipient_tz(p_item.created_by), 'UTC'))::date);
$$;

-- A habit's week as seen on p_today: the count, the target, the Monday and
-- the days marked. No user anywhere (no scorecards).
CREATE OR REPLACE FUNCTION public.planning_v2_habit_week(p_block public.planning_blocks, p_today date)
RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  WITH ws AS (SELECT public.planning_v2_week_start(p_today) AS d),
  marks AS (
    SELECT public.planning_v2_habit_day(i) AS day, coalesce(i.amount_minor, 1) AS n
    FROM public.planning_block_items i
    WHERE i.block_id = p_block.id AND i.deleted_at IS NULL)
  SELECT jsonb_build_object(
    'mode', 'habit',
    'current', coalesce((SELECT sum(n) FROM marks, ws WHERE day BETWEEN ws.d AND ws.d + 6), 0),
    'per_week', p_block.target_minor,
    'week_start', (SELECT d FROM ws),
    'marked_days', coalesce((SELECT jsonb_agg(DISTINCT day ORDER BY day) FROM marks, ws
                             WHERE day BETWEEN ws.d AND ws.d + 6), '[]'::jsonb));
$$;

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

CREATE OR REPLACE FUNCTION public.planning_v2_block_computed(p_block planning_blocks)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT CASE p_block.block_type
  WHEN 'budget' THEN (
    -- What it counts: the linked Expenses or table block when that is live
    -- and in THIS plan, else every Expenses block in the plan.
    WITH src AS (
      SELECT s.id, s.block_type, s.payload FROM public.planning_blocks s
      WHERE public.planning_v2_is_uuid(p_block.payload -> 'source_block_id')
        AND s.id = (p_block.payload ->> 'source_block_id')::uuid
        AND s.entry_id = p_block.entry_id AND s.deleted_at IS NULL
        AND (s.block_type IN ('expenses', 'table', 'wishlist')
             -- A shopping list: its Estimated total (Round 3).
             OR (s.block_type = 'checklist' AND s.payload ->> 'mode' = 'groceries'))),
    -- Before a target is set the budget has no currency: the plan's counts.
    cur AS (
      SELECT coalesce(p_block.target_currency, e.currency) AS budget_currency, e.currency AS plan_currency
      FROM public.planning_entries e WHERE e.id = p_block.entry_id),
    spent AS (
      SELECT i.currency, sum(i.amount_minor) AS minor
      FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
      WHERE b.entry_id = p_block.entry_id AND b.block_type = 'expenses' AND b.deleted_at IS NULL
        AND i.deleted_at IS NULL AND i.amount_minor IS NOT NULL
        AND (NOT EXISTS (SELECT 1 FROM src) OR b.id IN (SELECT id FROM src WHERE block_type = 'expenses'))
      GROUP BY i.currency
      UNION ALL
      -- A table: every money cell (minor units, the plan's currency).
      SELECT (SELECT plan_currency FROM cur), sum((i.cells ->> col.k)::numeric)
      FROM src
      JOIN public.planning_block_items i ON i.block_id = src.id AND i.deleted_at IS NULL
      CROSS JOIN LATERAL (
        SELECT c ->> 'key' AS k FROM jsonb_array_elements(src.payload -> 'columns') c
        WHERE c ->> 'type' = 'money') col
      WHERE src.block_type = 'table' AND jsonb_typeof(i.cells -> col.k) = 'number'
      HAVING count(*) > 0
      UNION ALL
      -- A Wishlist: only what the viewer is giving (their claims and ideas).
      SELECT (SELECT plan_currency FROM cur), public.planning_v2_wish_gifts(src.id)
      FROM src WHERE src.block_type = 'wishlist'
      UNION ALL
      -- A shopping list: each open item's price × quantity, rounded per item.
      SELECT i.currency, sum(round(i.amount_minor * coalesce(i.quantity, 1)))
      FROM src JOIN public.planning_block_items i ON i.block_id = src.id
      WHERE src.block_type = 'checklist' AND i.deleted_at IS NULL AND i.checked_at IS NULL
        AND i.amount_minor IS NOT NULL
      GROUP BY i.currency),
    totals AS (SELECT currency, sum(minor)::bigint AS minor FROM spent GROUP BY currency)
    SELECT jsonb_build_object(
      'spent_minor', coalesce((SELECT minor FROM totals WHERE currency = (SELECT budget_currency FROM cur)), 0),
      'other_currencies', coalesce((
        SELECT jsonb_agg(jsonb_build_object('currency', currency, 'minor', minor) ORDER BY currency)
        FROM totals WHERE currency IS DISTINCT FROM (SELECT budget_currency FROM cur)), '[]'::jsonb),
      'source', coalesce((SELECT CASE WHEN block_type = 'checklist' THEN 'groceries' ELSE block_type END FROM src), 'all'),
      'source_block_id', (SELECT id FROM src)))
  WHEN 'wishlist' THEN jsonb_build_object(
    'currency', (SELECT currency FROM public.planning_entries WHERE id = p_block.entry_id),
    'gifts_minor', public.planning_v2_wish_gifts(p_block.id))
  -- date_block_id: the Date block it counts to (null while there is none).
  WHEN 'countdown' THEN jsonb_build_object('target_date', public.planning_v2_countdown_target(p_block),
    'date_block_id', public.planning_v2_countdown_date_block(p_block))
  WHEN 'progress' THEN
    CASE WHEN p_block.payload ->> 'mode' = 'checklist' THEN (
      -- checklist_block_id: the checklist it tracks (null while there is none).
      SELECT jsonb_build_object('mode', 'checklist',
               'done', count(*) FILTER (WHERE i.checked_at IS NOT NULL), 'total', count(*),
               'checklist_block_id', public.planning_v2_progress_checklist(p_block))
             || public.planning_v2_progress_pace(p_block)
      FROM public.planning_block_items i
      WHERE i.block_id = public.planning_v2_progress_checklist(p_block) AND i.deleted_at IS NULL)
    -- Round 5: a habit counts this week (the reader's local week, Monday start).
    WHEN p_block.payload ->> 'mode' = 'habit' THEN
      public.planning_v2_habit_week(p_block, public.planning_v2_local_today(auth.uid()))
    ELSE (
      SELECT jsonb_build_object('mode', 'numeric', 'current', coalesce(sum(i.amount_minor), 0))
             || public.planning_v2_progress_pace(p_block)
      FROM public.planning_block_items i WHERE i.block_id = p_block.id AND i.deleted_at IS NULL)
    END
  ELSE NULL END;
$function$;

-- A progress block's kind, for the guard: checklist, habit, numeric-count or numeric-money.
CREATE OR REPLACE FUNCTION public.planning_v2_progress_guard()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_new text := CASE NEW.payload ->> 'mode' WHEN 'checklist' THEN 'checklist' WHEN 'habit' THEN 'habit'
                ELSE 'numeric-' || coalesce(NEW.payload ->> 'unit', 'count') END;
  v_old text;
BEGIN
  IF TG_OP = 'UPDATE' THEN
    v_old := CASE OLD.payload ->> 'mode' WHEN 'checklist' THEN 'checklist' WHEN 'habit' THEN 'habit'
             ELSE 'numeric-' || coalesce(OLD.payload ->> 'unit', 'count') END;
    IF v_old IS DISTINCT FROM v_new AND v_old <> 'checklist' AND v_new <> 'checklist'
       AND (v_old = 'numeric-money' OR v_new = 'numeric-money')
       AND EXISTS (SELECT 1 FROM public.planning_block_items i WHERE i.block_id = NEW.id AND i.deleted_at IS NULL) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"mode"}');
    END IF;
    -- Becoming a habit with a target it can't hold: the target is cleared
    -- (the app then asks "Times a week").
    IF v_new = 'habit' AND v_old <> 'habit' AND NEW.target_minor IS NOT NULL
       AND NEW.target_minor IS NOT DISTINCT FROM OLD.target_minor AND NEW.target_minor NOT BETWEEN 1 AND 7 THEN
      NEW.target_minor := NULL;
    END IF;
  END IF;
  IF v_new = 'habit' AND NEW.target_minor IS NOT NULL AND NEW.target_minor NOT BETWEEN 1 AND 7 THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"target_minor"}');
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS planning_progress_guard ON public.planning_blocks;
CREATE TRIGGER planning_progress_guard
  BEFORE INSERT OR UPDATE OF payload, target_minor ON public.planning_blocks
  FOR EACH ROW WHEN (NEW.block_type = 'progress')
  EXECUTE FUNCTION public.planning_v2_progress_guard();

INSERT INTO public.feature_flags (key, enabled) VALUES ('planning_workspace_r5', true)
ON CONFLICT (key) DO UPDATE SET enabled = true;

COMMIT;
