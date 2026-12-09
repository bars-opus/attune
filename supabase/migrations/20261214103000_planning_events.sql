-- Events (owner 2026-12-08): the Wedding category becomes Events, for
-- every couple, and each plan in it is a kind of day: a wedding, a
-- birthday, an anniversary, an engagement, a baby shower, a graduation, a
-- party or something else. The kind picks the plan's "To book" list (a
-- wedding keeps today's bookings and, for an engaged couple, the customary
-- rites; an anniversary has no guest list), its cost lines (no amounts),
-- and the cover's look in the app.
-- Pre-launch: no older app builds, so the 'wedding' key simply goes.
BEGIN;

-- 1. Two icons for Events: a party popper and a cake.
CREATE OR REPLACE FUNCTION public.planning_v2_icons()
 RETURNS text[]
 LANGUAGE sql
 IMMUTABLE
AS $$
  SELECT ARRAY['flag','plane','heart','home','cart','sun','star','gift','book',
               'dumbbell','utensils','baby','ring','box','music','paw','note',
               'check','family','party','cake'];
$$;

-- 2. The kinds of day.
CREATE OR REPLACE FUNCTION public.planning_v2_event_types()
 RETURNS text[]
 LANGUAGE sql
 IMMUTABLE
AS $function$
  SELECT ARRAY['wedding','birthday','anniversary','engagement','baby_shower',
               'graduation','party','other'];
$function$;

ALTER TABLE public.planning_entries ADD COLUMN IF NOT EXISTS event_type text;
ALTER TABLE public.planning_entries DROP CONSTRAINT IF EXISTS planning_entries_event_type_check;
ALTER TABLE public.planning_entries ADD CONSTRAINT planning_entries_event_type_check
  CHECK (event_type IS NULL OR event_type = ANY (ARRAY['wedding','birthday','anniversary','engagement',
                                                       'baby_shower','graduation','party','other']));

-- 3. The key: wedding -> events, in the checks and on every couple's rows.
ALTER TABLE public.planning_categories DROP CONSTRAINT planning_categories_seed_key_check;
ALTER TABLE public.planning_categories DROP CONSTRAINT planning_category_starter_never_deleted;

-- Their wedding plans are wedding-kind events.
UPDATE public.planning_entries e SET event_type = 'wedding'
  FROM public.planning_categories c
 WHERE c.id = e.category_id AND NOT e.is_template AND e.event_type IS NULL
   AND (c.seed_key = 'wedding' OR c.gallery_key = 'wedding');
-- The category keeps a name or icon they chose; the defaults become Events'.
UPDATE public.planning_categories
   SET seed_key = 'events',
       name = CASE WHEN name = 'Wedding' THEN 'Events' ELSE name END,
       icon = CASE WHEN icon = 'ring' THEN 'party' ELSE icon END
 WHERE seed_key = 'wedding';
UPDATE public.planning_categories
   SET gallery_key = 'events',
       name = CASE WHEN name = 'Wedding' THEN 'Events' ELSE name END,
       icon = CASE WHEN icon = 'ring' THEN 'party' ELSE icon END
 WHERE gallery_key = 'wedding';
-- Every couple gets Events, including one that once skipped Wedding.
DELETE FROM public.planning_starter_offers WHERE seed_key = 'wedding';

ALTER TABLE public.planning_categories ADD CONSTRAINT planning_categories_seed_key_check
  CHECK (seed_key = ANY (ARRAY['notes','goals','todos','trips','date_nights','home_bills','groceries',
                               'wishlist','diet','family','events','baby','next_visit','everyday']));
ALTER TABLE public.planning_categories ADD CONSTRAINT planning_category_starter_never_deleted
  CHECK (seed_key IS NULL OR deleted_at IS NULL OR seed_key = ANY (ARRAY['events','baby','family','next_visit']));

-- 4. The template: for every couple (no fit), deletable, where Wedding sat.
-- Version 3 (past Wedding's 2) reseeds a migrated category's template.
DELETE FROM public.planning_starter_templates WHERE seed_key = 'wedding';
INSERT INTO public.planning_starter_templates
  (seed_key, version, name, icon, color, rank, template_title, blocks, fit, when_unknown, deletable)
VALUES ('events', 3, 'Events', 'party', 'violet', 10, 'Event', $blocks$[
  {"type": "date", "payload": {"title": "The day"}},
  {"type": "countdown", "payload": {}},
  {"type": "budget", "payload": {}},
  {"type": "expenses", "payload": {},
   "items": [{"text": "Venue"}, {"text": "Food and drinks"}, {"text": "Decorations"},
             {"text": "Photography"}, {"text": "Music or DJ"}, {"text": "Outfits"}]},
  {"type": "checklist", "payload": {"title": "To book"},
   "items": [{"text": "Venue"}, {"text": "Food and drinks"}, {"text": "Invites"}]},
  {"type": "table", "payload": {"title": "Guests", "columns": [
    {"key": "c0", "hint": "Ama Owusu", "type": "text", "label": "Name"},
    {"key": "c4", "type": "choice", "label": "RSVP", "options": ["Invited", "Coming", "Not coming", "No reply"]},
    {"key": "c5", "type": "choice", "label": "Meal", "options": ["Meat", "Fish", "Vegetarian", "Child's meal"]},
    {"key": "c3", "type": "check", "label": "Plus one"}]}},
  {"type": "link", "payload": {"label": "Inspiration"}}
]$blocks$::jsonb, NULL, true, true);

DELETE FROM public.planning_gallery_templates WHERE key = 'wedding';
INSERT INTO public.planning_gallery_templates (key, version, rank, name, icon, color, description, blocks, fit)
VALUES ('events', 4, 5, 'Events', 'party', 'violet',
        'Weddings, birthdays, anniversaries: the day, the guests, the bookings and the budget.',
        $blocks$[
  {"type": "date", "payload": {"title": "The day"}},
  {"type": "countdown", "payload": {}},
  {"type": "budget", "payload": {}},
  {"type": "expenses", "payload": {},
   "items": [{"text": "Venue"}, {"text": "Food and drinks"}, {"text": "Decorations"},
             {"text": "Photography"}, {"text": "Music or DJ"}, {"text": "Outfits"}]},
  {"type": "checklist", "payload": {"title": "To book"},
   "items": [{"text": "Venue"}, {"text": "Food and drinks"}, {"text": "Invites"}]},
  {"type": "table", "payload": {"title": "Guests", "columns": [
    {"key": "c0", "hint": "Ama Owusu", "type": "text", "label": "Name"},
    {"key": "c4", "type": "choice", "label": "RSVP", "options": ["Invited", "Coming", "Not coming", "No reply"]},
    {"key": "c5", "type": "choice", "label": "Meal", "options": ["Meat", "Fish", "Vegetarian", "Child's meal"]},
    {"key": "c3", "type": "check", "label": "Plus one"}]}},
  {"type": "link", "payload": {"label": "Inspiration"}}
]$blocks$::jsonb, NULL);

-- 5. A new Events plan asks what kind of day (and when, if known).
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
    WHEN p_key IN ('baby', 'date_nights') THEN ARRAY['date']
    -- Events (20261214103000): the kind of day; its date when known.
    WHEN p_key = 'events' THEN ARRAY['event_type']
    WHEN p_key = 'diet' THEN ARRAY['per_week']
    WHEN p_key IN ('groceries', 'wishlist', 'home_bills') THEN ARRAY['budget']
  END;
  -- Exactly the keys for this template: no other category's answer. A
  -- goal may also say how far along it is and when it's due (101200).
  IF v_keys IS NULL
     OR NOT public.planning_v2_keys_within(p_answers, v_keys || CASE WHEN p_key = 'goals' THEN ARRAY['current', 'date']
                                                                  -- A trip may say where it's going (101400).
                                                                  WHEN p_key = 'trips' THEN ARRAY['place']
                                                                  WHEN p_key = 'events' THEN ARRAY['date']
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
  ELSIF p_key = 'events' THEN
    v_bad := jsonb_typeof(p_answers -> 'event_type') <> 'string'
      OR NOT (p_answers ->> 'event_type' = ANY (public.planning_v2_event_types()))
      OR (coalesce(jsonb_typeof(p_answers -> 'date'), 'null') <> 'null'
          AND (jsonb_typeof(p_answers -> 'date') <> 'string'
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
  ELSIF p_key = 'trips' AND NOT p_answers ? 'start' THEN
    -- Where only: the place below must be given.
    v_bad := coalesce(jsonb_typeof(p_answers -> 'place'), 'null') = 'null';
  ELSE
    -- Dates: YYYY-MM-DD, real days, from five years back to ten ahead.
    BEGIN
      IF p_key IN ('baby', 'date_nights') THEN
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
  v_type   text := p_answers ->> 'event_type';
  v_pack   text[][];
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

  ELSIF p_key = 'events' THEN
    UPDATE public.planning_entries SET event_type = v_type WHERE id = p_entry;
    IF jsonb_typeof(p_answers -> 'date') = 'string' THEN
      UPDATE public.planning_blocks
         SET date_start = (p_answers ->> 'date')::date, date_end = NULL, version = version + 1
       WHERE id = (SELECT id FROM public.planning_blocks
                   WHERE entry_id = p_entry AND block_type = 'date' AND deleted_at IS NULL
                   ORDER BY sort_key, id LIMIT 1);
    END IF;
    -- To book: the kind's own list in place of the template's general one
    -- (owner 2026-12-08). [text, section]; a wedding's customary rites only
    -- for an engaged couple, as the old Wedding template had them.
    v_pack := CASE v_type
      WHEN 'wedding' THEN ARRAY[['Venue', ''], ['Photographer', ''], ['Catering', ''], ['Music', ''],
                                ['Flowers', ''], ['Rings', '']]
      WHEN 'birthday' THEN ARRAY[['Cake', ''], ['Gift', ''], ['Venue', ''], ['Invites', '']]
      WHEN 'anniversary' THEN ARRAY[['Book dinner or a stay', ''], ['Gift', ''], ['Write a letter', '']]
      WHEN 'engagement' THEN ARRAY[['Ring', ''], ['Venue', ''], ['Photographer', ''], ['Invites', '']]
      WHEN 'baby_shower' THEN ARRAY[['Venue', ''], ['Food and drinks', ''], ['Games', ''], ['Invites', '']]
      WHEN 'graduation' THEN ARRAY[['Venue', ''], ['Gift', ''], ['Photos', ''], ['Invites', '']]
      WHEN 'party' THEN ARRAY[['Venue', ''], ['Food and drinks', ''], ['Music', ''], ['Invites', '']]
      ELSE ARRAY[['Venue', ''], ['Food and drinks', ''], ['Invites', '']] END;
    IF v_type = 'wedding' AND public.planning_v2_fit_matches('{"stage":["engaged"]}'::jsonb,
         public.planning_v2_couple_profile(v_entry.relationship_id), false) THEN
      v_pack := v_pack || ARRAY[['Knocking ceremony', 'Customary rites'],
                                ['The list from the family', 'Customary rites'],
                                ['Customary rites venue', 'Customary rites']];
    END IF;
    SELECT * INTO v_b FROM public.planning_blocks
    WHERE entry_id = p_entry AND block_type = 'checklist' AND deleted_at IS NULL ORDER BY sort_key, id LIMIT 1;
    IF FOUND THEN
      -- Just copied from the template: nothing of theirs yet.
      DELETE FROM public.planning_block_items WHERE block_id = v_b.id;
      v_keys := public.planning_even_keys(array_length(v_pack, 1));
      INSERT INTO public.planning_block_items (id, relationship_id, block_id, created_by, sort_key, text, section)
      SELECT gen_random_uuid(), v_entry.relationship_id, v_b.id, p_actor, v_keys[i], v_pack[i][1],
             nullif(v_pack[i][2], '')
      FROM generate_subscripts(v_pack, 1) i;
    END IF;
    -- What it costs: the kind's own lines, no amounts yet (owner
    -- 2026-12-08), in place of the template's general ones.
    v_pack := CASE v_type
      WHEN 'wedding' THEN ARRAY[['Venue', ''], ['Catering', ''], ['Drinks', ''], ['Photography', ''],
                                ['Music or DJ', ''], ['Decorations', ''], ['Outfits', ''], ['Rings', '']]
      WHEN 'birthday' THEN ARRAY[['Venue', ''], ['Cake', ''], ['Food and drinks', ''], ['Decorations', ''],
                                 ['Gift', '']]
      WHEN 'anniversary' THEN ARRAY[['Dinner or a stay', ''], ['Gift', '']]
      WHEN 'engagement' THEN ARRAY[['Ring', ''], ['Venue', ''], ['Food and drinks', ''], ['Photography', '']]
      WHEN 'baby_shower' THEN ARRAY[['Venue', ''], ['Food and drinks', ''], ['Decorations', ''], ['Games and favours', '']]
      WHEN 'graduation' THEN ARRAY[['Venue', ''], ['Food and drinks', ''], ['Gift', ''], ['Photography', '']]
      ELSE ARRAY[['Venue', ''], ['Food and drinks', ''], ['Decorations', ''], ['Photography', ''],
                 ['Music or DJ', ''], ['Outfits', '']] END;
    SELECT * INTO v_b FROM public.planning_blocks
    WHERE entry_id = p_entry AND block_type = 'expenses' AND deleted_at IS NULL ORDER BY sort_key, id LIMIT 1;
    IF FOUND THEN
      DELETE FROM public.planning_block_items WHERE block_id = v_b.id;
      v_keys := public.planning_even_keys(array_length(v_pack, 1));
      INSERT INTO public.planning_block_items (id, relationship_id, block_id, created_by, sort_key, text)
      SELECT gen_random_uuid(), v_entry.relationship_id, v_b.id, p_actor, v_keys[i], v_pack[i][1]
      FROM generate_subscripts(v_pack, 1) i;
    END IF;
    -- An anniversary is the two of them: no guest list.
    IF v_type = 'anniversary' THEN
      UPDATE public.planning_blocks SET deleted_at = now(), version = version + 1
       WHERE entry_id = p_entry AND block_type = 'table' AND deleted_at IS NULL
         AND payload ->> 'title' = 'Guests';
    END IF;

  ELSIF p_key IN ('baby', 'date_nights') THEN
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

-- 6. Set-up's "Our wedding" is an Events plan of the wedding kind.
CREATE OR REPLACE FUNCTION public.complete_planning_setup(p_relationship_id uuid, p_answer jsonb, p_picks text[], p_currency text DEFAULT 'USD'::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  c_bills constant text[] := ARRAY['rent', 'electricity', 'water', 'internet', 'tv', 'other'];
  c_ideas constant text[][] := ARRAY[
    ['dinner_out', 'Dinner out'], ['movies', 'Movies'], ['cooking', 'Cooking together'],
    ['walks', 'Walks'], ['live_music', 'Live music'], ['games_night', 'Games night'],
    ['new_food', 'Trying new food']];
  c_picks constant text[][] := ARRAY[
    ['trip', 'trips', 'Our next trip'], ['saving', 'goals', 'Saving for something'],
    ['moving', 'moving_house', 'Our move'], ['wedding', 'events', 'Our wedding'],
    ['baby', 'baby', 'Our baby'], ['todos', 'todos', 'This week']];
  v_actor   uuid := public.planning_v2_actor(p_relationship_id);
  v_answer  jsonb := coalesce(p_answer, '{}'::jsonb);
  v_key     text;
  v_val     jsonb;
  v_date    date;
  v_picks   text[];
  v_list    text[];
  v_entry   uuid;
  v_block   uuid;
  v_after   uuid;
  v_ids     uuid[] := '{}';
  v_i       int;
  v_row     public.planning_blocks;
  v_cat     uuid;
  v_bank    uuid;
  v_skip    text;
BEGIN
  -- 1. Everything is checked before anything is written.
  IF jsonb_typeof(v_answer) <> 'object' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"answer"}');
  END IF;
  IF (SELECT count(*) FROM jsonb_object_keys(v_answer)) > 1 THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"answer"}');
  END IF;
  SELECT key, value INTO v_key, v_val FROM jsonb_each(v_answer);
  IF v_key IN ('wedding_date', 'next_visit') THEN
    IF jsonb_typeof(v_val) = 'string' AND (v_val #>> '{}') ~ '^\d{4}-\d{2}-\d{2}$' THEN
      BEGIN
        v_date := (v_val #>> '{}')::date;
      EXCEPTION WHEN others THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"date"}');
      END;
    ELSIF jsonb_typeof(v_val) <> 'null' THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"date"}');
    END IF;
  ELSIF v_key IN ('bills', 'date_ideas') THEN
    IF jsonb_typeof(v_val) <> 'array'
       OR EXISTS (SELECT 1 FROM jsonb_array_elements(v_val) x WHERE jsonb_typeof(x) <> 'string') THEN
      PERFORM public.planning_v2_fail('invalid_input', jsonb_build_object('field', v_key));
    END IF;
    v_list := ARRAY(SELECT DISTINCT x FROM jsonb_array_elements_text(v_val) x);
    IF EXISTS (SELECT 1 FROM unnest(v_list) x
               WHERE NOT (x = ANY (CASE WHEN v_key = 'bills' THEN c_bills
                                        ELSE ARRAY(SELECT c_ideas[i][1] FROM generate_series(1, 7) i) END))) THEN
      PERFORM public.planning_v2_fail('invalid_input', jsonb_build_object('field', v_key));
    END IF;
  ELSIF v_key IS NOT NULL THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"answer"}');
  END IF;
  -- Picks: known ones only, each once, in the order given.
  IF EXISTS (SELECT 1 FROM unnest(coalesce(p_picks, '{}')) x
             WHERE x IS NULL OR NOT (x = ANY (ARRAY(SELECT c_picks[i][1] FROM generate_series(1, 6) i)))) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"picks"}');
  END IF;
  v_picks := ARRAY(SELECT x FROM unnest(coalesce(p_picks, '{}')) WITH ORDINALITY u(x, n)
                   GROUP BY x ORDER BY min(n));
  -- The Wedding plan step 2 makes is the wedding pick's plan too.
  IF v_key = 'wedding_date' THEN v_picks := array_remove(v_picks, 'wedding'); END IF;
  IF p_currency IS NULL OR p_currency !~ '^[A-Z]{3}$' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"currency"}');
  END IF;

  -- 2. Once per couple, under ensure_starters' lock.
  PERFORM pg_advisory_xact_lock(hashtext('planning_v2_categories'), hashtext(p_relationship_id::text));
  INSERT INTO public.planning_setups (relationship_id, state, by_user)
  VALUES (p_relationship_id, 'completed', v_actor)
  ON CONFLICT (relationship_id) DO NOTHING;
  IF NOT FOUND THEN
    RETURN public.planning_setup_state(p_relationship_id, v_actor)
           || jsonb_build_object('already', true, 'entry_ids', '[]'::jsonb);
  END IF;

  -- 3. The starters that fit the couple (About us is already saved).
  PERFORM public.planning_v2_ensure_starters(p_relationship_id);

  -- 4. The picks, last first, so Recent lists them in the order given
  -- under the step-2 plan.
  FOR v_i IN REVERSE coalesce(array_length(v_picks, 1), 0)..1 LOOP
    SELECT public.planning_setup_plan(p_relationship_id, c_picks[i][2], c_picks[i][3], p_currency)
      INTO v_entry
    FROM generate_series(1, 6) i WHERE c_picks[i][1] = v_picks[v_i];
    -- Our wedding is an Events plan of the wedding kind (20261214103000).
    IF v_entry IS NOT NULL AND v_picks[v_i] = 'wedding' THEN
      PERFORM public.planning_v2_apply_starter_answers(v_entry, 'events', '{"event_type":"wedding"}', v_actor);
    END IF;
    IF v_entry IS NOT NULL THEN v_ids := v_entry || v_ids; END IF;
  END LOOP;

  -- 5. The step-2 plan, last made, so first in Recent.
  v_entry := NULL;
  IF v_key = 'wedding_date' THEN
    v_entry := public.planning_setup_plan(p_relationship_id, 'events', 'Our wedding', p_currency);
    IF v_entry IS NOT NULL THEN
      PERFORM public.planning_v2_apply_starter_answers(v_entry, 'events', '{"event_type":"wedding"}', v_actor);
    END IF;
    IF v_entry IS NOT NULL AND v_date IS NOT NULL THEN
      -- The template's own date block ("The day"), which its countdown follows.
      SELECT * INTO v_row FROM public.planning_blocks
      WHERE entry_id = v_entry AND block_type = 'date' AND deleted_at IS NULL
      ORDER BY sort_key, id LIMIT 1;
      IF FOUND THEN
        PERFORM public.update_planning_block(v_row.id, v_row.version, v_row.payload, v_date, NULL);
      ELSE
        PERFORM public.add_planning_block(gen_random_uuid(), v_entry, 'date', '{"title":"The day"}', v_date, NULL, NULL);
      END IF;
    END IF;
  ELSIF v_key = 'next_visit' THEN
    v_entry := public.planning_setup_plan(p_relationship_id, 'next_visit', 'Our next visit', p_currency);
    IF v_entry IS NOT NULL AND v_date IS NOT NULL THEN
      -- Next visit's template has no date block: one goes just under the
      -- countdown (which stays first, owner 2026-12-06), and the countdown
      -- links to it (planning_blocks_link_to_first_date).
      PERFORM public.add_planning_block(gen_random_uuid(), v_entry, 'date', '{"title":"When"}', v_date, NULL,
        (SELECT c.id FROM public.planning_blocks c
         WHERE c.entry_id = v_entry AND c.block_type = 'countdown' AND c.deleted_at IS NULL
         ORDER BY c.sort_key DESC, c.id DESC LIMIT 1));
    END IF;
  ELSIF v_key = 'bills' AND cardinality(v_list) > 0 THEN
    v_entry := public.planning_setup_plan(p_relationship_id, 'home_bills', 'This month', p_currency);
    IF v_entry IS NOT NULL THEN
      -- Only the bills they share stay, in the template's order ("other"
      -- names no line). Removed the way the app removes a line (audited).
      PERFORM public.delete_planning_block_item(i.id)
      FROM public.planning_block_items i
      JOIN public.planning_blocks b ON b.id = i.block_id
      WHERE b.entry_id = v_entry AND b.block_type = 'expenses' AND b.deleted_at IS NULL
        AND b.payload ->> 'title' = 'Bills' AND i.deleted_at IS NULL
        AND NOT (lower(btrim(i.text)) = ANY (v_list));
    END IF;
  ELSIF v_key = 'date_ideas' AND cardinality(v_list) > 0 THEN
    -- Round 7 final review I4: one "date ideas" concept. The picks go into
    -- the Date nights ideas bank's list (made if needed), after what is
    -- there, skipping any already there in any case; no adder, no
    -- activity. The bank is not a setup plan, so it is not in entry_ids.
    v_cat := public.planning_setup_category(p_relationship_id, 'date_nights');
    IF v_cat IS NOT NULL THEN
      v_bank := public.planning_v2_date_bank(v_cat);
      SELECT id INTO v_block FROM public.planning_blocks
       WHERE entry_id = v_bank AND block_type = 'pick_list' AND deleted_at IS NULL AND payload ->> 'kind' = 'ideas'
       ORDER BY sort_key, id LIMIT 1;
      IF v_block IS NULL THEN
        v_block := gen_random_uuid();
        v_skip := current_setting('planning.skip_activity', true);
        PERFORM set_config('planning.skip_activity', 'on', true);
        INSERT INTO public.planning_blocks (id, relationship_id, entry_id, created_by, block_type, sort_key, payload)
        VALUES (v_block, p_relationship_id, v_bank, NULL, 'pick_list',
                public.planning_key_between((SELECT max(sort_key) FROM public.planning_blocks WHERE entry_id = v_bank AND deleted_at IS NULL), NULL),
                '{"title":"Date ideas","kind":"ideas"}');
        PERFORM set_config('planning.skip_activity', coalesce(v_skip, ''), true);
      END IF;
      v_skip := current_setting('planning.skip_activity', true);
      PERFORM set_config('planning.skip_activity', 'on', true);
      FOR v_i IN 1..7 LOOP
        CONTINUE WHEN NOT (c_ideas[v_i][1] = ANY (v_list));
        CONTINUE WHEN EXISTS (SELECT 1 FROM public.planning_block_items
                              WHERE block_id = v_block AND deleted_at IS NULL
                                AND lower(btrim(text)) = lower(c_ideas[v_i][2]));
        INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text, created_by)
        VALUES (gen_random_uuid(), p_relationship_id, v_block,
                public.planning_key_between((SELECT max(sort_key) FROM public.planning_block_items WHERE block_id = v_block), NULL),
                c_ideas[v_i][2], NULL);
      END LOOP;
      PERFORM set_config('planning.skip_activity', coalesce(v_skip, ''), true);
    END IF;
  END IF;
  IF v_entry IS NOT NULL THEN v_ids := v_entry || v_ids; END IF;

  RETURN public.planning_setup_state(p_relationship_id, v_actor)
         || jsonb_build_object('already', false, 'entry_ids', to_jsonb(v_ids));
END;
$function$;

-- 7. The kind travels with the plan.
CREATE OR REPLACE FUNCTION public.planning_v2_entry_object(p_entry_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT jsonb_build_object(
    'id', e.id, 'category_id', e.category_id, 'category_name', c.name,
    'category_seed_key', c.seed_key, 'is_template', e.is_template, 'title', e.title,
    'status', e.status, 'currency', e.currency, 'cover_path', e.cover_path,
    'pinned_at', e.pinned_at,
    'split', CASE WHEN e.split_enabled THEN jsonb_build_object(
               'settled_at', e.split_settled_at,
               'balances', public.planning_v2_split_balances(e.id))
             ELSE 'null'::jsonb END,
    -- Round 5: a reached goal, and whether the reader has seen it celebrated.
    'celebrated_at', e.celebrated_at,
    'celebration_seen', EXISTS (SELECT 1 FROM public.planning_goal_celebration_seen s
                                WHERE s.entry_id = e.id AND s.user_id = auth.uid()),
    'last_activity_at', e.last_activity_at, 'created_at', e.created_at, 'updated_at', e.updated_at,
    -- Round 7: 'date_ideas' marks a Date nights category's shared ideas bank.
    'purpose', e.purpose,
    -- Events (20261214103000): the kind of day; null elsewhere.
    'event_type', e.event_type)
  FROM public.planning_entries e JOIN public.planning_categories c ON c.id = e.category_id
  WHERE e.id = p_entry_id;
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_entry_summary(p_entry_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT jsonb_build_object(
    'id', e.id, 'title', e.title, 'status', e.status, 'last_activity_at', e.last_activity_at,
    'pinned', e.pinned_at IS NOT NULL, 'purpose', e.purpose, 'event_type', e.event_type,
    'date_start', d.date_start, 'date_end', d.date_end,
    'checklist_done', coalesce(cl.done, 0), 'checklist_total', coalesce(cl.total, 0),
    -- New to the caller: their partner changed it after they last opened it.
    'has_new', coalesce(e.last_activity_by <> auth.uid()
                        AND e.last_activity_at > coalesce(sn.seen_at, '-infinity'::timestamptz), false))
  FROM public.planning_entries e
  LEFT JOIN public.planning_entry_seen sn ON sn.entry_id = e.id AND sn.user_id = auth.uid()
  LEFT JOIN LATERAL (
    SELECT b.date_start, b.date_end FROM public.planning_blocks b
    WHERE b.entry_id = e.id AND b.deleted_at IS NULL AND b.block_type = 'date' AND b.date_start IS NOT NULL
    ORDER BY b.sort_key, b.id LIMIT 1) d ON true
  LEFT JOIN LATERAL (
    SELECT count(*) FILTER (WHERE i.checked_at IS NOT NULL) AS done, count(*) AS total
    FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
    WHERE b.entry_id = e.id AND b.block_type = 'checklist' AND b.deleted_at IS NULL AND i.deleted_at IS NULL) cl ON true
  WHERE e.id = p_entry_id;
$function$;

-- 8. Change the kind later (the cover's kind line).
CREATE OR REPLACE FUNCTION public.set_planning_event_type(p_id uuid, p_type text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_rel uuid;
BEGIN
  SELECT e.relationship_id INTO v_rel
  FROM public.planning_entries e JOIN public.planning_categories c ON c.id = e.category_id
  WHERE e.id = p_id AND e.deleted_at IS NULL AND NOT e.is_template AND c.deleted_at IS NULL
    AND coalesce(c.seed_key, c.gallery_key) = 'events';
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_actor(v_rel);
  IF p_type IS NULL OR NOT (p_type = ANY (public.planning_v2_event_types())) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"type"}');
  END IF;
  UPDATE public.planning_entries SET event_type = p_type WHERE id = p_id AND event_type IS DISTINCT FROM p_type;
  PERFORM public.bump_planning_signal(v_rel);
  RETURN public.planning_v2_entry_detail(p_id);
END;
$function$;

COMMIT;
