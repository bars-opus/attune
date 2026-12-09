-- One question when a plan starts from a template (owner 2026-12-06,
-- docs/superpowers/specs/2026-12-06-plan-starter-questions-design.md).
-- create_planning_entry takes the answer (p_answers) and fills the new plan
-- in the same transaction: the goal's kind and target, a three-month target
-- date, starter steps; a trip's dates; the day; times a week; a budget.
-- get_planning_home tells the app each category's template_key.
BEGIN;

-- Answer shapes, by template key (seed_key, or gallery_key for a category
-- made from the gallery):
--   goals                        {"kind": money|count|steps|habit, "target": int|null}
--   trips, next_visit            {"start": "YYYY-MM-DD", "end": "YYYY-MM-DD"|null}
--   wedding, baby                {"date": "YYYY-MM-DD"}
--   diet                         {"per_week": 1..7}
--   groceries, wishlist, home_bills {"budget": int}
-- Anything else: invalid_input {"field":"answers"}.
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
  -- Exactly the keys for this template: no other category's answer.
  IF v_keys IS NULL OR NOT public.planning_v2_keys_within(p_answers, v_keys)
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
                   AND (p_answers ->> 'target')::numeric BETWEEN 1 AND 1000000000000));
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
    END IF;
    -- Three months out, so the countdown counts; a habit restarts every
    -- Monday and has no target date (owner 2026-12-06).
    IF v_kind <> 'habit' THEN
      UPDATE public.planning_blocks
         SET date_start = (public.planning_v2_local_today(p_actor) + interval '3 months')::date, date_end = NULL,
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

DROP FUNCTION IF EXISTS public.create_planning_entry(uuid, uuid, text, boolean, text);
CREATE OR REPLACE FUNCTION public.create_planning_entry(p_id uuid, p_category_id uuid, p_title text, p_use_template boolean, p_currency text,
                                                 p_answers jsonb DEFAULT NULL)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_rel   uuid;
  v_actor uuid;
  v_cat   public.planning_categories;
  v_row   public.planning_entries;
  v_tpl   uuid;
  v_title text := btrim(p_title);
  v_key   text;
  v_fill  boolean;
BEGIN
  SELECT relationship_id INTO v_rel FROM public.planning_categories WHERE id = p_category_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_actor := public.planning_v2_actor(v_rel);
  -- FOR SHARE, not just the FK's implicit KEY SHARE: delete_planning_category
  -- updates a non-key column (deleted_at), which KEY SHARE does not block.
  SELECT * INTO v_cat FROM public.planning_categories WHERE id = p_category_id FOR SHARE;
  IF v_cat.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;

  SELECT * INTO v_row FROM public.planning_entries WHERE id = p_id;
  IF FOUND THEN
    IF v_row.relationship_id = v_rel AND v_row.category_id = p_category_id
       AND v_row.title = v_title AND v_row.deleted_at IS NULL AND NOT v_row.is_template THEN
      RETURN public.planning_v2_entry_detail(p_id);
    END IF;
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"id"}');
  END IF;
  IF v_title IS NULL OR char_length(v_title) NOT BETWEEN 1 AND 120 THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"title"}');
  END IF;
  IF p_currency IS NULL OR p_currency !~ '^[A-Z]{3}$' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"currency"}');
  END IF;
  -- The starter question's answer (20261214101100): checked before anything
  -- is written, so a bad answer never leaves a half-made plan. Start blank
  -- ignores it.
  v_key := coalesce(v_cat.seed_key, v_cat.gallery_key);
  v_fill := coalesce(p_use_template, false) AND p_answers IS NOT NULL AND p_answers <> '{}'::jsonb
            AND jsonb_typeof(p_answers) <> 'null';
  IF v_fill THEN
    PERFORM public.planning_v2_check_starter_answers(v_key, p_answers, v_actor);
  END IF;

  INSERT INTO public.planning_entries (id, relationship_id, category_id, created_by, title, currency,
                                       last_activity_at, last_activity_by)
  VALUES (p_id, v_rel, p_category_id, v_actor, v_title, p_currency, clock_timestamp(), v_actor);
  IF coalesce(p_use_template, false) THEN
    SELECT id INTO v_tpl FROM public.planning_entries
    WHERE category_id = p_category_id AND is_template AND deleted_at IS NULL;
    IF v_tpl IS NOT NULL THEN
      PERFORM public.planning_v2_copy_blocks(v_rel, v_tpl, p_id, v_actor);
      IF v_fill THEN
        PERFORM public.planning_v2_apply_starter_answers(p_id, v_key, p_answers, v_actor);
      END IF;
    END IF;
  END IF;
  PERFORM public.bump_planning_signal(v_rel);
  RETURN public.planning_v2_entry_detail(p_id);
END;
$function$;

CREATE OR REPLACE FUNCTION public.get_planning_home(p_relationship_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_actor  uuid := public.planning_v2_actor(p_relationship_id);
  v_result jsonb;
BEGIN
  PERFORM public.planning_v2_ensure_starters(p_relationship_id);
  SELECT coalesce(jsonb_agg(jsonb_build_object(
           'id', c.id, 'seed_key', c.seed_key,
           -- The template it was made from, starter or gallery (20261214101100).
           'template_key', coalesce(c.seed_key, c.gallery_key), 'name', c.name, 'icon', c.icon,
           'color', c.color, 'sort_key', c.sort_key, 'hidden', c.hidden_at IS NOT NULL,
           'template_entry_id', t.id,
           'entry_count', coalesce(e.cnt, 0),
           'has_new', coalesce(e.any_new, false),
           'deletable', c.seed_key IS NULL OR coalesce(st.deletable, false)
         ) ORDER BY c.sort_key, c.id), '[]'::jsonb)
    INTO v_result
  FROM public.planning_categories c
  LEFT JOIN public.planning_starter_templates st ON st.seed_key = c.seed_key
  LEFT JOIN public.planning_entries t
         ON t.category_id = c.id AND t.is_template AND t.deleted_at IS NULL
  LEFT JOIN LATERAL (
    -- Round 7 final review I2: the Date nights ideas bank (purpose) is
    -- never a plan: not counted, and no "new" dot from it.
    SELECT count(*) FILTER (WHERE x.purpose IS NULL) AS cnt,
           -- A plan in here is new to the caller; put-away plans stay quiet.
           bool_or(x.purpose IS NULL AND x.status <> 'archived'
                   AND x.last_activity_by <> v_actor
                   AND x.last_activity_at > coalesce(sn.seen_at, '-infinity'::timestamptz)) AS any_new
    FROM public.planning_entries x
    LEFT JOIN public.planning_entry_seen sn ON sn.entry_id = x.id AND sn.user_id = v_actor
    WHERE x.category_id = c.id AND NOT x.is_template AND x.deleted_at IS NULL
  ) e ON true
  WHERE c.relationship_id = p_relationship_id AND c.deleted_at IS NULL
    AND (c.seed_key IS DISTINCT FROM 'everyday' OR coalesce(e.cnt, 0) > 0);
  RETURN jsonb_build_object('categories', v_result);
END;
$function$;

COMMIT;
