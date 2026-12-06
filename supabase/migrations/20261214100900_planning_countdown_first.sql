-- A countdown starts at the top of a plan or template (owner 2026-12-06);
-- the couple can still move it wherever they like.
--   planning_v2_instantiate_blocks (copied from the live definition):
--     template and starter blocks put any countdown first, the rest in
--     their order. Plans made from a template copy its order
--     (planning_v2_copy_blocks), so they start with it too; Duplicate
--     keeps the couple's own order.
--   Templates already made: each countdown moved above the template's
--     first block (their relative order kept). Couples' own plans are left
--     as they arranged them.
--   complete_planning_setup (copied from the live definition): the next
--     visit's date goes just under its countdown, not above it.
-- The app puts a newly added countdown at the top.
-- Grants in 20261214100910_planning_countdown_first_grants.sql.
BEGIN;

CREATE OR REPLACE FUNCTION public.planning_v2_instantiate_blocks(p_rel uuid, p_entry_id uuid, p_actor uuid, p_blocks jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_def   jsonb;
  v_ord   bigint;
  v_keys  text[];
  v_ikeys text[];
  v_block uuid;
  v_item  jsonb;
  v_iord  bigint;
  v_plain text;
  v_defs  jsonb;
BEGIN
  -- A countdown starts at the top (owner 2026-12-06); the rest keep their
  -- order.
  SELECT coalesce(jsonb_agg(value ORDER BY (value ->> 'type') IS DISTINCT FROM 'countdown', ordinality), '[]'::jsonb)
    INTO v_defs FROM jsonb_array_elements(p_blocks) WITH ORDINALITY;
  v_keys := public.planning_even_keys(jsonb_array_length(v_defs));
  FOR v_def, v_ord IN SELECT value, ordinality FROM jsonb_array_elements(v_defs) WITH ORDINALITY LOOP
    v_block := gen_random_uuid();
    v_plain := public.planning_v2_validate_block(v_def ->> 'type', coalesce(v_def -> 'payload', '{}'::jsonb), NULL, NULL);
    INSERT INTO public.planning_blocks (id, relationship_id, entry_id, created_by, block_type, sort_key, payload,
                                        plain_text, target_minor, target_currency)
    VALUES (v_block, p_rel, p_entry_id, p_actor, v_def ->> 'type', v_keys[v_ord],
            coalesce(v_def -> 'payload', '{}'::jsonb), v_plain,
            (v_def ->> 'target_minor')::bigint, v_def ->> 'target_currency');
    IF jsonb_array_length(coalesce(v_def -> 'items', '[]'::jsonb)) > 0 THEN
      v_ikeys := public.planning_even_keys(jsonb_array_length(v_def -> 'items'));
      FOR v_item, v_iord IN SELECT value, ordinality FROM jsonb_array_elements(v_def -> 'items') WITH ORDINALITY LOOP
        INSERT INTO public.planning_block_items (id, relationship_id, block_id, created_by, sort_key, text, section, cells)
        VALUES (gen_random_uuid(), p_rel, v_block, p_actor, v_ikeys[v_iord],
                v_item ->> 'text', v_item ->> 'section', v_item -> 'cells');
      END LOOP;
    END IF;
  END LOOP;
END;
$function$;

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
    ['moving', 'moving_house', 'Our move'], ['wedding', 'wedding', 'Our wedding'],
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
    IF v_entry IS NOT NULL THEN v_ids := v_entry || v_ids; END IF;
  END LOOP;

  -- 5. The step-2 plan, last made, so first in Recent.
  v_entry := NULL;
  IF v_key = 'wedding_date' THEN
    v_entry := public.planning_setup_plan(p_relationship_id, 'wedding', 'Our wedding', p_currency);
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

DO $$
DECLARE v_b record;
BEGIN
  FOR v_b IN
    SELECT b.id, b.entry_id FROM public.planning_blocks b
    JOIN public.planning_entries e ON e.id = b.entry_id
    WHERE e.is_template AND b.block_type = 'countdown' AND b.deleted_at IS NULL
    ORDER BY b.entry_id, b.sort_key DESC, b.id DESC
  LOOP
    UPDATE public.planning_blocks
    SET sort_key = public.planning_key_between(NULL,
          (SELECT min(x.sort_key) FROM public.planning_blocks x
           WHERE x.entry_id = v_b.entry_id AND x.deleted_at IS NULL AND x.id <> v_b.id)),
        version = version + 1
    WHERE id = v_b.id
      AND EXISTS (SELECT 1 FROM public.planning_blocks x
                  WHERE x.entry_id = v_b.entry_id AND x.deleted_at IS NULL AND x.id <> v_b.id);
  END LOOP;
END $$;

COMMIT;
