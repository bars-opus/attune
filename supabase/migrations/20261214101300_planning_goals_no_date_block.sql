-- The Goals template loses its "Target date" block (owner 2026-12-06): the
-- countdown already shows the date, so the two read as a repeat.
--   Goals starter: no Date block (version + 1). The countdown holds the
--     goal's own date (20261214100800).
--   Goal templates already made: their empty "Target date" block removed,
--     and the countdown/progress links to it dropped. Couples' own plans are
--     left as they are.
--   planning_v2_progress_pace (from the live definition): a goal runs to
--     the Date block it follows, else the plan's first dated countdown, else
--     the first dated Date block. Reminders read it too.
--   planning_v2_link_to_first_date / _link_new_dated_tool (from the live
--     definitions): a Date block added later never takes a goal away from
--     its dated countdown.
--   planning_v2_apply_starter_answers (from 20261214101200): the picked date
--     goes on the countdown, not a Date block; nothing else changes.
-- Grants in 20261214101310_planning_goals_no_date_block_grants.sql.
BEGIN;

-- The Goals starter: no Date block.
UPDATE public.planning_starter_templates
SET version = version + 1,
    blocks = (SELECT coalesce(jsonb_agg(value ORDER BY ordinality), '[]'::jsonb)
              FROM jsonb_array_elements(blocks) WITH ORDINALITY
              WHERE value ->> 'type' <> 'date')
WHERE seed_key = 'goals'
  AND EXISTS (SELECT 1 FROM jsonb_array_elements(blocks) x WHERE x ->> 'type' = 'date');

-- Goal templates already made: the empty Target date block goes, and what
-- followed it lets go.
WITH gone AS (
  UPDATE public.planning_blocks d
     SET deleted_at = now(), version = d.version + 1
    FROM public.planning_entries e
    JOIN public.planning_categories c ON c.id = e.category_id AND c.seed_key = 'goals'
   WHERE d.entry_id = e.id AND e.is_template AND d.deleted_at IS NULL
     AND d.block_type = 'date' AND d.date_start IS NULL AND d.date_end IS NULL
     AND d.payload ->> 'title' = 'Target date'
  RETURNING d.id, d.entry_id)
UPDATE public.planning_blocks t
   SET payload = t.payload - 'date_block_id', version = t.version + 1
  FROM gone
 WHERE t.entry_id = gone.entry_id AND t.deleted_at IS NULL
   AND t.block_type IN ('countdown', 'progress')
   AND t.payload ->> 'date_block_id' = gone.id::text;

CREATE OR REPLACE FUNCTION public.planning_v2_progress_pace(p_block planning_blocks)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  -- What a goal is due by: the Date block it follows; else the plan's first
  -- dated countdown (101300); else the plan's first dated Date block.
  WITH linked AS (
    SELECT d.id, d.date_start FROM public.planning_blocks d
    WHERE public.planning_v2_is_uuid(p_block.payload -> 'date_block_id')
      AND d.id = (p_block.payload ->> 'date_block_id')::uuid
      AND d.entry_id = p_block.entry_id AND d.block_type = 'date' AND d.deleted_at IS NULL),
  cd AS (
    SELECT c.date_start FROM public.planning_blocks c
    WHERE c.entry_id = p_block.entry_id AND c.block_type = 'countdown' AND c.deleted_at IS NULL
      AND c.date_start IS NOT NULL
    ORDER BY c.sort_key, c.id LIMIT 1),
  first_date AS (
    SELECT d.id, d.date_start FROM public.planning_blocks d
    WHERE d.entry_id = p_block.entry_id AND d.block_type = 'date' AND d.deleted_at IS NULL
      AND d.date_start IS NOT NULL
    ORDER BY d.sort_key, d.id LIMIT 1)
  SELECT jsonb_build_object(
    'date_block_id', CASE WHEN EXISTS (SELECT 1 FROM linked) THEN (SELECT id FROM linked)
                          WHEN EXISTS (SELECT 1 FROM cd) THEN NULL
                          ELSE (SELECT id FROM first_date) END,
    'target_date', CASE WHEN EXISTS (SELECT 1 FROM linked) THEN (SELECT date_start FROM linked)
                        ELSE coalesce((SELECT date_start FROM cd), (SELECT date_start FROM first_date)) END,
    'started_on', (SELECT (e.created_at AT TIME ZONE 'UTC')::date FROM public.planning_entries e WHERE e.id = p_block.entry_id));
$function$;

-- A goal whose countdown has its own date keeps running to it: a Date block
-- added later never links its progress (copied from the live definitions,
-- 20261214100800; only the progress condition is new).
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
      AND NOT (t.block_type = 'countdown' AND t.date_start IS NOT NULL)
      -- And a goal keeps running to that countdown (101300).
      AND NOT (t.block_type = 'progress' AND EXISTS (
        SELECT 1 FROM public.planning_blocks c
        WHERE c.entry_id = NEW.entry_id AND c.block_type = 'countdown' AND c.deleted_at IS NULL
          AND c.date_start IS NOT NULL));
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
     AND NOT (NEW.block_type = 'countdown' AND NEW.date_start IS NOT NULL)
     -- A goal added beside a dated countdown runs to it (101300).
     AND NOT (NEW.block_type = 'progress' AND EXISTS (
       SELECT 1 FROM public.planning_blocks c
       WHERE c.entry_id = NEW.entry_id AND c.block_type = 'countdown' AND c.deleted_at IS NULL
         AND c.date_start IS NOT NULL)) THEN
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
