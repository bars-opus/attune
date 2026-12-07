-- Goals' starter answer gains the target date and how far along the couple
-- already are (owner 2026-12-06): {"kind", "target", "current"?, "date"?}.
--   current: money/count only, 1…1e12, saved as the goal's first
--            contribution ("Already saved" / "Done so far").
--   date:    YYYY-MM-DD in the planning window; never for a habit. Absent
--            or null: three months out, as before.
-- Replaces planning_v2_check_starter_answers / _apply_starter_answers from
-- 20261214101100; nothing else changes.
BEGIN;

CREATE OR REPLACE FUNCTION public.planning_v2_check_starter_answers(p_key text, p_answers jsonb, p_actor uuid)
RETURNS void
LANGUAGE plpgsql
STABLE SECURITY DEFINER
SET search_path TO 'public'
AS $function$
DECLARE
  v_today date := public.planning_v2_local_today(p_actor);
  v_keys  text[];
  v_bad   boolean := false;
  v_start date;
  v_end   date;
BEGIN
  IF p_answers IS NULL OR jsonb_typeof(p_answers) <> 'object' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"answers"}');
  END IF;
  v_keys := CASE
    WHEN p_key = 'goals' THEN ARRAY['kind', 'target']
    WHEN p_key IN ('trips', 'next_visit') THEN ARRAY['start', 'end']
    WHEN p_key IN ('wedding', 'baby') THEN ARRAY['date']
    WHEN p_key = 'diet' THEN ARRAY['per_week']
    WHEN p_key IN ('groceries', 'wishlist', 'home_bills') THEN ARRAY['budget']
  END;
  -- Exactly the keys for this template: no other category's answer. A
  -- goal may also say how far along it is and when it's due (101200).
  IF v_keys IS NULL
     OR NOT public.planning_v2_keys_within(p_answers, v_keys || CASE WHEN p_key = 'goals'
                                                                  THEN ARRAY['current', 'date'] ELSE '{}'::text[] END)
     OR EXISTS (SELECT 1 FROM unnest(v_keys) k WHERE NOT p_answers ? k) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"answers"}');
  END IF;

  IF p_key = 'goals' THEN
    v_bad := coalesce(p_answers ->> 'kind', '') NOT IN ('money', 'count', 'steps', 'habit')
      OR (p_answers ->> 'kind' = 'steps' AND jsonb_typeof(p_answers -> 'target') <> 'null')
      -- A habit is always times a week.
      OR (p_answers ->> 'kind' = 'habit' AND NOT (public.planning_v2_is_int(p_answers -> 'target')
          AND (p_answers ->> 'target')::numeric BETWEEN 1 AND 7))
      OR (p_answers ->> 'kind' IN ('money', 'count') AND jsonb_typeof(p_answers -> 'target') <> 'null'
          AND NOT (public.planning_v2_is_int(p_answers -> 'target')
                   AND (p_answers ->> 'target')::numeric BETWEEN 1 AND 1000000000000))
      -- So far: an amount or number already reached, for those two kinds only.
      OR (coalesce(jsonb_typeof(p_answers -> 'current'), 'null') <> 'null'
          AND NOT (p_answers ->> 'kind' IN ('money', 'count')
                   AND public.planning_v2_is_int(p_answers -> 'current')
                   AND (p_answers ->> 'current')::numeric BETWEEN 1 AND 1000000000000))
      -- The target date: never for a habit (owner 2026-12-06).
      OR (coalesce(jsonb_typeof(p_answers -> 'date'), 'null') <> 'null'
          AND (p_answers ->> 'kind' = 'habit' OR jsonb_typeof(p_answers -> 'date') <> 'string'
               OR p_answers ->> 'date' !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'));
    IF NOT v_bad AND jsonb_typeof(p_answers -> 'date') = 'string' THEN
      BEGIN
        v_start := (p_answers ->> 'date')::date;
      EXCEPTION WHEN datetime_field_overflow OR invalid_datetime_format THEN
        v_bad := true;
      END;
      v_bad := v_bad OR v_start < (v_today - interval '5 years')::date
                     OR v_start > (v_today + interval '10 years')::date;
    END IF;
  ELSIF p_key = 'diet' THEN
    v_bad := NOT (public.planning_v2_is_int(p_answers -> 'per_week')
                  AND (p_answers ->> 'per_week')::numeric BETWEEN 1 AND 7);
  ELSIF p_key IN ('groceries', 'wishlist', 'home_bills') THEN
    v_bad := NOT (public.planning_v2_is_int(p_answers -> 'budget')
                  AND (p_answers ->> 'budget')::numeric BETWEEN 1 AND 1000000000000);
  ELSE
    -- Dates: YYYY-MM-DD, real days, from five years back to ten ahead.
    BEGIN
      IF p_key IN ('wedding', 'baby') THEN
        v_bad := jsonb_typeof(p_answers -> 'date') <> 'string' OR p_answers ->> 'date' !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$';
        IF NOT v_bad THEN v_start := (p_answers ->> 'date')::date; END IF;
      ELSE
        v_bad := jsonb_typeof(p_answers -> 'start') <> 'string' OR p_answers ->> 'start' !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
          OR (jsonb_typeof(p_answers -> 'end') <> 'null'
              AND (jsonb_typeof(p_answers -> 'end') <> 'string' OR p_answers ->> 'end' !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'));
        IF NOT v_bad THEN
          v_start := (p_answers ->> 'start')::date;
          v_end := CASE WHEN jsonb_typeof(p_answers -> 'end') = 'string' THEN (p_answers ->> 'end')::date END;
        END IF;
      END IF;
    EXCEPTION WHEN datetime_field_overflow OR invalid_datetime_format THEN
      v_bad := true;
    END;
    v_bad := v_bad OR v_start < (v_today - interval '5 years')::date OR v_start > (v_today + interval '10 years')::date
      OR (v_end IS NOT NULL AND (v_end < v_start OR v_end > (v_today + interval '10 years')::date));
  END IF;
  IF v_bad THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"answers"}');
  END IF;
END;
$function$;

-- Fills a plan just copied from its template. Each part of the answer goes
-- to the first live block of its type; a block the couple deleted from their
-- template is simply not there (never re-added). Activity recording is off
-- for the fill: the partner hears "made a plan", not "changed this plan".
CREATE OR REPLACE FUNCTION public.planning_v2_apply_starter_answers(p_entry uuid, p_key text, p_answers jsonb, p_actor uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
DECLARE
  v_entry  public.planning_entries;
  v_b      public.planning_blocks;
  v_kind   text := p_answers ->> 'kind';
  v_target bigint;
  v_steps  text[];
  v_keys   text[];
  v_skip   text := current_setting('planning.skip_activity', true);
BEGIN
  SELECT * INTO v_entry FROM public.planning_entries WHERE id = p_entry;
  PERFORM set_config('planning.skip_activity', 'on', true);

  IF p_key = 'goals' THEN
    v_target := CASE WHEN jsonb_typeof(p_answers -> 'target') = 'number' THEN (p_answers ->> 'target')::bigint END;
    SELECT * INTO v_b FROM public.planning_blocks
    WHERE entry_id = p_entry AND block_type = 'progress' AND deleted_at IS NULL ORDER BY sort_key, id LIMIT 1;
    IF FOUND THEN
      -- As "Change kind" sets it; a steps goal keeps its checklist link.
      v_b.payload := CASE v_kind
        WHEN 'money' THEN (v_b.payload - 'mode' - 'unit' - 'checklist_block_id') || '{"mode":"numeric","unit":"money"}'
        WHEN 'count' THEN (v_b.payload - 'mode' - 'unit' - 'checklist_block_id') || '{"mode":"numeric","unit":"count"}'
        WHEN 'habit' THEN (v_b.payload - 'mode' - 'unit' - 'checklist_block_id') || '{"mode":"habit"}'
        ELSE (v_b.payload - 'mode') || '{"mode":"checklist"}' END;
      PERFORM public.planning_v2_validate_block('progress', v_b.payload, NULL, NULL);
      UPDATE public.planning_blocks
         SET payload = v_b.payload, target_minor = v_target,
             target_currency = CASE WHEN v_kind = 'money' AND v_target IS NOT NULL THEN v_entry.currency END,
             version = version + 1
       WHERE id = v_b.id;
      -- How far along they already are: the goal's first contribution
      -- (101200), so the bar and chart start where they are.
      IF v_kind IN ('money', 'count') AND jsonb_typeof(p_answers -> 'current') = 'number' THEN
        INSERT INTO public.planning_block_items (id, relationship_id, block_id, created_by, sort_key, text, amount_minor)
        VALUES (gen_random_uuid(), v_entry.relationship_id, v_b.id, p_actor, (public.planning_even_keys(1))[1],
                CASE v_kind WHEN 'money' THEN 'Already saved' ELSE 'Done so far' END,
                (p_answers ->> 'current')::bigint);
      END IF;
    END IF;
    -- Three months out, so the countdown counts; a habit restarts every
    -- Monday and has no target date (owner 2026-12-06).
    -- The date they picked, else three months out (101200).
    IF v_kind <> 'habit' THEN
      UPDATE public.planning_blocks
         SET date_start = coalesce((p_answers ->> 'date')::date,
                                   (public.planning_v2_local_today(p_actor) + interval '3 months')::date),
             date_end = NULL,
             version = version + 1
       WHERE id = (SELECT id FROM public.planning_blocks
                   WHERE entry_id = p_entry AND block_type = 'date' AND deleted_at IS NULL
                   ORDER BY sort_key, id LIMIT 1);
    END IF;
    -- Starter steps for the kind, only into an empty list.
    v_steps := CASE v_kind
      WHEN 'money' THEN ARRAY['Agree on the amount', 'Decide where the savings live', 'Set a monthly amount']
      WHEN 'count' THEN ARRAY['Decide what counts', 'Pick a time to log it']
      WHEN 'steps' THEN ARRAY['Write the first step', 'Do one step this week']
      ELSE ARRAY['Pick the days', 'Decide what counts as done'] END;
    SELECT * INTO v_b FROM public.planning_blocks
    WHERE entry_id = p_entry AND block_type = 'checklist' AND deleted_at IS NULL ORDER BY sort_key, id LIMIT 1;
    IF FOUND AND NOT EXISTS (SELECT 1 FROM public.planning_block_items WHERE block_id = v_b.id AND deleted_at IS NULL) THEN
      v_keys := public.planning_even_keys(array_length(v_steps, 1));
      INSERT INTO public.planning_block_items (id, relationship_id, block_id, created_by, sort_key, text)
      SELECT gen_random_uuid(), v_entry.relationship_id, v_b.id, p_actor, v_keys[i], v_steps[i]
      FROM generate_subscripts(v_steps, 1) i;
    END IF;

  ELSIF p_key IN ('trips', 'next_visit') THEN
    -- The countdown's own dates ("A start and an end date").
    UPDATE public.planning_blocks
       SET date_start = (p_answers ->> 'start')::date,
           date_end = CASE WHEN jsonb_typeof(p_answers -> 'end') = 'string' THEN (p_answers ->> 'end')::date END,
           payload = payload - 'date_block_id', version = version + 1
     WHERE id = (SELECT id FROM public.planning_blocks
                 WHERE entry_id = p_entry AND block_type = 'countdown' AND deleted_at IS NULL
                 ORDER BY sort_key, id LIMIT 1);

  ELSIF p_key IN ('wedding', 'baby') THEN
    UPDATE public.planning_blocks
       SET date_start = (p_answers ->> 'date')::date, date_end = NULL, version = version + 1
     WHERE id = (SELECT id FROM public.planning_blocks
                 WHERE entry_id = p_entry AND block_type = 'date' AND deleted_at IS NULL
                 ORDER BY sort_key, id LIMIT 1);

  ELSIF p_key = 'diet' THEN
    -- Only a habit (the gallery's older Diet template counts; left alone).
    UPDATE public.planning_blocks
       SET target_minor = (p_answers ->> 'per_week')::bigint, version = version + 1
     WHERE id = (SELECT id FROM public.planning_blocks
                 WHERE entry_id = p_entry AND block_type = 'progress' AND deleted_at IS NULL
                   AND payload ->> 'mode' = 'habit'
                 ORDER BY sort_key, id LIMIT 1);

  ELSIF p_key IN ('groceries', 'wishlist', 'home_bills') THEN
    UPDATE public.planning_blocks
       SET target_minor = (p_answers ->> 'budget')::bigint, target_currency = v_entry.currency,
           version = version + 1
     WHERE id = (SELECT id FROM public.planning_blocks
                 WHERE entry_id = p_entry AND block_type = 'budget' AND deleted_at IS NULL
                 ORDER BY sort_key, id LIMIT 1);
  END IF;

  PERFORM set_config('planning.skip_activity', coalesce(v_skip, ''), true);
END;
$function$;

COMMIT;
