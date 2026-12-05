-- Round 7 final review fix pass (docs/superpowers/plans/2026-12-05-planning-workspace-round7.md,
-- .superpowers/sdd/2026-12-05-planning-workspace-round7/final-review.md).
-- Each function is re-created from its live definition (pg_get_functiondef on
-- attune_spec3a) with only the fix below.
--   I1  planning_v2_date_bank: reviving a deleted bank is silent (no activity,
--       nobody's name, its old activity time).
--   I2  get_planning_home / delete_planning_category: the bank is never counted
--       as a plan.
--   I4  complete_planning_setup: picked date ideas go into the bank's list (no
--       checklist plan); the bank is titled "Date ideas" again.
--   M1  surprise_planning_date / get_planning_date_nights: ideas lists only.
--   M4  planning_v2_date_bank: a done or put-away bank reopens on read.
-- Grants: 20261211100410_planning_r7_fixes_grants.sql.
BEGIN;

CREATE OR REPLACE FUNCTION public.planning_v2_date_bank(p_category_id uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_cat   public.planning_categories;
  v_id    uuid;
  v_old   uuid;
  v_blk   uuid := gen_random_uuid();
  v_cur   text;
  v_keys  text[];
  v_seeds text[] := public.planning_v2_date_idea_seeds();
  v_skip  text;
  v_at    timestamptz;
BEGIN
  PERFORM pg_advisory_xact_lock(hashtext('planning_date_bank'), hashtext(p_category_id::text));
  SELECT * INTO v_cat FROM public.planning_categories WHERE id = p_category_id;
  SELECT id INTO v_id FROM public.planning_entries
   WHERE category_id = p_category_id AND purpose = 'date_ideas' AND deleted_at IS NULL;
  IF FOUND THEN
    -- Final review M4: the bank is never done or put away; a read reopens
    -- it silently (no activity, the activity time kept).
    IF EXISTS (SELECT 1 FROM public.planning_entries WHERE id = v_id AND status <> 'active') THEN
      v_skip := current_setting('planning.skip_activity', true);
      PERFORM set_config('planning.skip_activity', 'on', true);
      UPDATE public.planning_entries SET status = 'active' WHERE id = v_id;
      PERFORM set_config('planning.skip_activity', coalesce(v_skip, ''), true);
    END IF;
    RETURN v_id;
  END IF;
  -- A deleted bank comes back with its ideas and hearts, never a second one.
  SELECT id INTO v_old FROM public.planning_entries
   WHERE category_id = p_category_id AND purpose = 'date_ideas' AND deleted_at IS NOT NULL
   ORDER BY deleted_at DESC, id LIMIT 1;
  IF v_old IS NOT NULL THEN
    -- Final review I1: opening Date nights is a read, so the revive is
    -- silent: no activity events, nobody's name on it, its old activity
    -- time, so no "new" dot for either partner.
    v_at := (SELECT last_activity_at FROM public.planning_entries WHERE id = v_old);
    v_skip := current_setting('planning.skip_activity', true);
    PERFORM set_config('planning.skip_activity', 'on', true);
    BEGIN
      PERFORM public.restore_planning_entry(v_old);
      UPDATE public.planning_entries
         SET last_activity_by = NULL, last_activity_at = v_at, status = 'active'
       WHERE id = v_old;
      PERFORM set_config('planning.skip_activity', coalesce(v_skip, ''), true);
      RETURN v_old;
    EXCEPTION WHEN OTHERS THEN
      -- Not restorable: it stops being the bank, and a new one is made.
      UPDATE public.planning_entries SET purpose = NULL WHERE id = v_old;
    END;
    PERFORM set_config('planning.skip_activity', coalesce(v_skip, ''), true);
  END IF;
  -- The plan's money: the category's newest plan, else the couple's newest, else USD.
  SELECT currency INTO v_cur FROM public.planning_entries
   WHERE category_id = p_category_id AND NOT is_template AND deleted_at IS NULL
   ORDER BY created_at DESC, id LIMIT 1;
  IF v_cur IS NULL THEN
    SELECT currency INTO v_cur FROM public.planning_entries
     WHERE relationship_id = v_cat.relationship_id AND NOT is_template AND deleted_at IS NULL
     ORDER BY created_at DESC, id LIMIT 1;
  END IF;
  v_skip := current_setting('planning.skip_activity', true);
  PERFORM set_config('planning.skip_activity', 'on', true);
  v_id := gen_random_uuid();
  INSERT INTO public.planning_entries (id, relationship_id, category_id, created_by, title, currency, purpose,
                                       last_activity_at, last_activity_by)
  VALUES (v_id, v_cat.relationship_id, p_category_id, NULL, 'Date ideas', coalesce(v_cur, 'USD'), 'date_ideas',
          clock_timestamp(), NULL);
  INSERT INTO public.planning_blocks (id, relationship_id, entry_id, created_by, block_type, sort_key, payload)
  VALUES (v_blk, v_cat.relationship_id, v_id, NULL, 'pick_list', 'V', '{"title":"Date ideas","kind":"ideas"}');
  v_keys := public.planning_even_keys(cardinality(v_seeds));
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text, created_by)
  SELECT gen_random_uuid(), v_cat.relationship_id, v_blk, v_keys[n], v_seeds[n], NULL
    FROM generate_series(1, cardinality(v_seeds)) n;
  PERFORM set_config('planning.skip_activity', coalesce(v_skip, ''), true);
  RETURN v_id;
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
           'id', c.id, 'seed_key', c.seed_key, 'name', c.name, 'icon', c.icon,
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

CREATE OR REPLACE FUNCTION public.delete_planning_category(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE v_rel uuid; v_row public.planning_categories; v_n int; v_now timestamptz := now(); v_actor uuid;
BEGIN
  SELECT relationship_id INTO v_rel FROM public.planning_categories WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_actor := public.planning_v2_actor(v_rel);
  SELECT * INTO v_row FROM public.planning_categories WHERE id = p_id FOR UPDATE;
  IF v_row.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF v_row.seed_key IS NOT NULL AND NOT coalesce(
       (SELECT deletable FROM public.planning_starter_templates WHERE seed_key = v_row.seed_key), false) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"starter"}');
  END IF;
  IF v_row.seed_key IS NOT NULL THEN
    INSERT INTO public.planning_starter_offers (relationship_id, seed_key)
    VALUES (v_rel, v_row.seed_key) ON CONFLICT DO NOTHING;
  END IF;
  -- Lock order is category -> entry -> block -> item. Every block and item
  -- RPC locks its ENTRY first, so take the entries here before touching any
  -- block or item row; updating items/blocks first deadlocked against a
  -- partner's concurrent save (final review I1).
  PERFORM 1 FROM public.planning_entries WHERE category_id = p_id ORDER BY id FOR UPDATE;
  -- Round 7 final review I2: the ideas bank is not counted as a plan.
  SELECT count(*) INTO v_n FROM public.planning_entries
  WHERE category_id = p_id AND NOT is_template AND deleted_at IS NULL AND purpose IS NULL;
  -- Round 2 (M7): the claimer keeps their thoughts.
  PERFORM public.planning_v2_rehome_wish_secrets(v_rel, ARRAY(
    SELECT b.id FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
    WHERE e.category_id = p_id AND b.block_type = 'wishlist' AND b.deleted_at IS NULL), v_actor);
  -- Round 2 (C1): the category's wishes go with it.
  PERFORM set_config('planning.wish_rpc', 'on', true);
  UPDATE public.planning_block_items SET deleted_at = v_now
  WHERE deleted_at IS NULL AND block_id IN (
    SELECT b.id FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
    WHERE e.category_id = p_id);
  UPDATE public.planning_blocks SET deleted_at = v_now
  WHERE deleted_at IS NULL AND entry_id IN (SELECT id FROM public.planning_entries WHERE category_id = p_id);
  UPDATE public.planning_entries SET deleted_at = v_now WHERE category_id = p_id AND deleted_at IS NULL;
  UPDATE public.planning_categories SET deleted_at = v_now WHERE id = p_id;
  PERFORM public.bump_planning_signal(v_rel);
  RETURN jsonb_build_object('deleted_entries', v_n);
END $function$;

CREATE OR REPLACE FUNCTION public.surprise_planning_date(p_category_id uuid, p_skip uuid DEFAULT NULL::uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE v_cat public.planning_categories := public.planning_v2_date_category(p_category_id); v_c uuid[]; v_n int;
BEGIN
  SELECT coalesce(array_agg(i.id ORDER BY i.id), '{}') INTO v_c
    FROM public.planning_entries e
    -- Final review M1: the bank's ideas lists only, never a names list.
    JOIN public.planning_blocks b ON b.entry_id = e.id AND b.block_type = 'pick_list' AND b.deleted_at IS NULL
                                 AND b.payload ->> 'kind' = 'ideas'
    JOIN public.planning_block_items i ON i.block_id = b.id AND i.deleted_at IS NULL
   WHERE e.category_id = v_cat.id AND e.purpose = 'date_ideas' AND e.deleted_at IS NULL
     AND (public.planning_v2_like_state(i.id) ->> 'matched')::boolean;
  -- "Another": not the one just shown, while there is another. Any other
  -- p_skip (unknown, unmatched, foreign) changes nothing and is no error.
  IF cardinality(v_c) > 1 AND p_skip = ANY (v_c) THEN v_c := array_remove(v_c, p_skip); END IF;
  v_n := cardinality(v_c);
  IF v_n = 0 THEN RETURN jsonb_build_object('idea', NULL); END IF;
  RETURN jsonb_build_object('idea', public.planning_v2_item_object(v_c[1 + floor(random() * v_n)::int]));
END;
$function$;

CREATE OR REPLACE FUNCTION public.get_planning_date_nights(p_category_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE v_cat public.planning_categories := public.planning_v2_date_category(p_category_id); v_bank uuid; v_blk uuid;
BEGIN
  v_bank := public.planning_v2_date_bank(v_cat.id);
  -- Final review M1: the bank's ideas lists (the same ones Surprise reads).
  SELECT id INTO v_blk FROM public.planning_blocks
   WHERE entry_id = v_bank AND block_type = 'pick_list' AND deleted_at IS NULL AND payload ->> 'kind' = 'ideas'
   ORDER BY sort_key, id LIMIT 1;
  RETURN jsonb_build_object(
    'ideas_entry_id', v_bank,
    'ideas_block_id', v_blk,
    -- Matches only: both people's current hearts (Round 6's like state).
    'has_matches', coalesce((
      SELECT bool_or((public.planning_v2_like_state(i.id) ->> 'matched')::boolean)
        FROM public.planning_block_items i
        JOIN public.planning_blocks b ON b.id = i.block_id
       WHERE b.entry_id = v_bank AND b.block_type = 'pick_list' AND b.deleted_at IS NULL
         AND b.payload ->> 'kind' = 'ideas' AND i.deleted_at IS NULL), false));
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
      -- Next visit's template has no date block: one goes first, and the
      -- template's countdown links to it (planning_blocks_link_to_first_date).
      PERFORM public.add_planning_block(gen_random_uuid(), v_entry, 'date', '{"title":"When"}', v_date, NULL, NULL);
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

-- I4: banks made before this fix carry the old title.
UPDATE public.planning_entries SET title = 'Date ideas'
 WHERE purpose = 'date_ideas' AND title = 'Ideas bank';

COMMIT;
