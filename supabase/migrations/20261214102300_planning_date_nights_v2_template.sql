-- Date nights v2, Task 1 (docs/superpowers/plans/2026-12-07-date-nights-v2.md):
-- the template counts its spend (Expenses under the Budget) and keeps the
-- night's photos (Photos after "What we loved"); "When's the date?" fills
-- When, as Wedding's and Baby's one date. New plans only.
BEGIN;

UPDATE public.planning_starter_templates t
   SET version = t.version + 1,
       blocks = (SELECT jsonb_agg(x.b ORDER BY x.o, x.n) FROM (
                   SELECT b, o, 0 AS n FROM jsonb_array_elements(t.blocks) WITH ORDINALITY e(b, o)
                   UNION ALL
                   SELECT '{"type":"expenses","payload":{}}'::jsonb, o, 1
                     FROM jsonb_array_elements(t.blocks) WITH ORDINALITY e(b, o) WHERE b ->> 'type' = 'budget'
                   UNION ALL
                   SELECT '{"type":"photo","payload":{"title":"Photos"}}'::jsonb, o, 1
                     FROM jsonb_array_elements(t.blocks) WITH ORDINALITY e(b, o)
                    WHERE b ->> 'type' = 'text' AND b -> 'payload' -> 'delta' -> 0 ->> 'insert' = 'What we loved') x)
 WHERE t.seed_key = 'date_nights'
   AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(t.blocks) b WHERE b ->> 'type' IN ('expenses', 'photo'));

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
    -- A trip whose dates aren't known yet may still say where (101400).
    WHEN p_key = 'trips' AND NOT p_answers ? 'start' AND p_answers ? 'place' THEN '{}'::text[]
    WHEN p_key IN ('trips', 'next_visit') THEN ARRAY['start', 'end']
    WHEN p_key IN ('wedding', 'baby', 'date_nights') THEN ARRAY['date']
    WHEN p_key = 'diet' THEN ARRAY['per_week']
    WHEN p_key IN ('groceries', 'wishlist', 'home_bills') THEN ARRAY['budget']
  END;
  -- Exactly the keys for this template: no other category's answer. A
  -- goal may also say how far along it is and when it's due (101200).
  IF v_keys IS NULL
     OR NOT public.planning_v2_keys_within(p_answers, v_keys || CASE WHEN p_key = 'goals' THEN ARRAY['current', 'date']
                                                                  -- A trip may say where it's going (101400).
                                                                  WHEN p_key = 'trips' THEN ARRAY['place']
                                                                  ELSE '{}'::text[] END)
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
  ELSIF p_key = 'trips' AND NOT p_answers ? 'start' THEN
    -- Where only: the place below must be given.
    v_bad := coalesce(jsonb_typeof(p_answers -> 'place'), 'null') = 'null';
  ELSE
    -- Dates: YYYY-MM-DD, real days, from five years back to ten ahead.
    BEGIN
      IF p_key IN ('wedding', 'baby', 'date_nights') THEN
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
  -- Where the trip goes (101400): absent or null, or a place as the Place
  -- block keeps it — a name, and an address and a pin when search found it.
  IF NOT v_bad AND p_key = 'trips' AND coalesce(jsonb_typeof(p_answers -> 'place'), 'null') <> 'null' THEN
    v_bad := jsonb_typeof(p_answers -> 'place') <> 'object'
      OR NOT (p_answers -> 'place') ? 'name'
      OR (p_answers -> 'place') ? 'title';
    IF NOT v_bad THEN
      PERFORM public.planning_v2_validate_block('place', p_answers -> 'place', NULL, NULL);
    END IF;
  END IF;
  IF v_bad THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"answers"}');
  END IF;
END;
$function$;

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
    -- The date they picked, else three months out, on the countdown itself
    -- (101300: the Goals template has no separate Date block); a habit
    -- restarts every Monday and has no target date (owner 2026-12-06).
    IF v_kind <> 'habit' THEN
      UPDATE public.planning_blocks
         SET date_start = coalesce((p_answers ->> 'date')::date,
                                   (public.planning_v2_local_today(p_actor) + interval '3 months')::date),
             date_end = NULL,
             payload = payload - 'date_block_id',
             version = version + 1
       WHERE id = (SELECT id FROM public.planning_blocks
                   WHERE entry_id = p_entry AND block_type = 'countdown' AND deleted_at IS NULL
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
    -- The countdown's own dates ("A start and an end date"), when known.
    IF p_answers ? 'start' THEN
    UPDATE public.planning_blocks
       SET date_start = (p_answers ->> 'start')::date,
           date_end = CASE WHEN jsonb_typeof(p_answers -> 'end') = 'string' THEN (p_answers ->> 'end')::date END,
           payload = payload - 'date_block_id', version = version + 1
     WHERE id = (SELECT id FROM public.planning_blocks
                 WHERE entry_id = p_entry AND block_type = 'countdown' AND deleted_at IS NULL
                 ORDER BY sort_key, id LIMIT 1);
    -- They know their dates, so no poll to pick them (101400; owner
    -- 2026-12-06). "Not yet" sends no answer and keeps it.
    UPDATE public.planning_blocks SET deleted_at = now(), version = version + 1
     WHERE entry_id = p_entry AND block_type = 'date_poll' AND deleted_at IS NULL;
    END IF;
    -- Where it goes: the template's Destination, its title kept.
    IF p_key = 'trips' AND jsonb_typeof(p_answers -> 'place') = 'object' THEN
      UPDATE public.planning_blocks
         SET payload = (payload - 'name' - 'address' - 'lat' - 'lng') || (p_answers -> 'place'),
             plain_text = public.planning_v2_validate_block('place',
                            (payload - 'name' - 'address' - 'lat' - 'lng') || (p_answers -> 'place'), NULL, NULL),
             version = version + 1
       WHERE id = (SELECT id FROM public.planning_blocks
                   WHERE entry_id = p_entry AND block_type = 'place' AND deleted_at IS NULL
                   ORDER BY sort_key, id LIMIT 1);
    END IF;

  ELSIF p_key IN ('wedding', 'baby', 'date_nights') THEN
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
