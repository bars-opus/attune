-- Trip dates given at the start show on the calendar and the itinerary
-- (owner 2026-12-10): the date poll becomes the plan's Dates, as Lock it in
-- makes it, instead of the dates going on the countdown alone.
BEGIN;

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
    -- They know their dates (owner 2026-12-10): the poll becomes the plan's
    -- Dates, as Lock it in makes it (lock_planning_poll), so the calendar
    -- and the itinerary's days read them too, and the countdown counts to
    -- it. "Not yet" sends no answer and keeps the poll.
    IF p_answers ? 'start' THEN
      SELECT * INTO v_b FROM public.planning_blocks
      WHERE entry_id = p_entry AND block_type = 'date_poll' AND deleted_at IS NULL
      ORDER BY sort_key, id LIMIT 1;
      IF FOUND THEN
        UPDATE public.planning_block_items SET deleted_at = now()
         WHERE block_id = v_b.id AND deleted_at IS NULL;
        UPDATE public.planning_blocks
           SET block_type = 'date', plain_text = NULL,
               date_start = (p_answers ->> 'start')::date,
               date_end = CASE WHEN jsonb_typeof(p_answers -> 'end') = 'string' THEN (p_answers ->> 'end')::date END,
               payload = jsonb_build_object('title', coalesce(v_b.payload ->> 'title', 'Dates')),
               version = version + 1
         WHERE id = v_b.id;
        -- A second poll, if a plan ever had one, is not needed.
        UPDATE public.planning_blocks SET deleted_at = now(), version = version + 1
         WHERE entry_id = p_entry AND block_type = 'date_poll' AND deleted_at IS NULL;
        UPDATE public.planning_blocks
           SET date_start = NULL, date_end = NULL,
               payload = payload || jsonb_build_object('date_block_id', v_b.id), version = version + 1
         WHERE id = (SELECT id FROM public.planning_blocks
                     WHERE entry_id = p_entry AND block_type = 'countdown' AND deleted_at IS NULL
                     ORDER BY sort_key, id LIMIT 1);
      ELSE
        -- No poll to turn into dates: the countdown's own, as before.
        UPDATE public.planning_blocks
           SET date_start = (p_answers ->> 'start')::date,
               date_end = CASE WHEN jsonb_typeof(p_answers -> 'end') = 'string' THEN (p_answers ->> 'end')::date END,
               payload = payload - 'date_block_id', version = version + 1
         WHERE id = (SELECT id FROM public.planning_blocks
                     WHERE entry_id = p_entry AND block_type = 'countdown' AND deleted_at IS NULL
                     ORDER BY sort_key, id LIMIT 1);
      END IF;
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

-- Trips and visits already started with their dates (owner 2026-12-10):
-- the poll deleted at setup comes back as their Dates, holding the
-- countdown's dates, and the countdown counts to it. Only a poll deleted
-- within a minute of the plan's start (setup's, never a couple's own).
DO $repair$
DECLARE
  r record;
BEGIN
  PERFORM set_config('planning.skip_activity', 'on', true);
  FOR r IN
    SELECT DISTINCT ON (e.id) p.id AS poll_id, c.id AS countdown_id,
           c.date_start, c.date_end, p.payload ->> 'title' AS title
      FROM public.planning_entries e
      JOIN public.planning_categories cat ON cat.id = e.category_id
      JOIN public.planning_blocks c ON c.entry_id = e.id AND c.block_type = 'countdown'
                                   AND c.deleted_at IS NULL AND c.date_start IS NOT NULL
      JOIN public.planning_blocks p ON p.entry_id = e.id AND p.block_type = 'date_poll'
                                   AND p.deleted_at IS NOT NULL
                                   AND p.deleted_at < e.created_at + interval '1 minute'
     WHERE cat.seed_key IN ('trips', 'next_visit')
       AND e.deleted_at IS NULL AND e.is_template IS NOT TRUE
       AND NOT coalesce(public.planning_v2_is_uuid(c.payload -> 'date_block_id'), false)
       AND NOT EXISTS (SELECT 1 FROM public.planning_blocks d
                        WHERE d.entry_id = e.id AND d.block_type = 'date' AND d.deleted_at IS NULL)
     ORDER BY e.id, c.sort_key, c.id, p.sort_key, p.id
  LOOP
    UPDATE public.planning_block_items SET deleted_at = coalesce(deleted_at, now())
     WHERE block_id = r.poll_id;
    UPDATE public.planning_blocks
       SET block_type = 'date', deleted_at = NULL, plain_text = NULL,
           date_start = r.date_start, date_end = r.date_end,
           payload = jsonb_build_object('title', coalesce(r.title, 'Dates')),
           version = version + 1
     WHERE id = r.poll_id;
    UPDATE public.planning_blocks
       SET date_start = NULL, date_end = NULL,
           payload = payload || jsonb_build_object('date_block_id', r.poll_id),
           version = version + 1
     WHERE id = r.countdown_id;
  END LOOP;
END
$repair$;

COMMIT;
