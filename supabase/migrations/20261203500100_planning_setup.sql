-- Couples journal setup, the server
-- (docs/superpowers/plans/2026-12-03-journal-onboarding.md, Spec 2).
--
-- A new couple's journal sets itself up from About us BEFORE anything is
-- created: the first home read seeds the starter categories, and starters
-- are add-only, so a couple seeded before answering would keep starters
-- that don't fit them. The app asks get_planning_setup before its first
-- home read; while needs_setup it shows a short setup (About us's missing
-- core questions, one question by profile, "what's on your minds"), then
-- calls complete_planning_setup (or skip_planning_setup).
--
--   * planning_setups: one row per couple, completed or skipped, by whom
--     and when. Server-only (RLS on, no policies, no client grants).
--   * get_planning_setup: needs_setup = no row AND the couple has no
--     planning_categories rows at all (deleted included), so a couple that
--     already has a journal is never asked. NEVER seeds.
--   * complete_planning_setup: under the per-couple lock that
--     planning_v2_ensure_starters takes, so two partners finishing at once
--     make one set (the second gets already). If a row exists: already,
--     nothing made. Else: the row, planning_v2_ensure_starters (About us is
--     already saved by the app), then the plans, all in one transaction.
--     Plans are made only through the existing RPCs and helpers
--     (create_planning_entry with its category's template,
--     create_planning_category_from_gallery, add_planning_block,
--     update_planning_block, add_planning_block_item,
--     delete_planning_block_item), the way create_planning_from_assist_message
--     does, so every plan gets its template and every rule those apply.
--   * skip_planning_setup: records skipped (if no row); seeds nothing.
--
-- Answers (step 2, at most one): wedding_date / next_visit ('YYYY-MM-DD'
-- or null = not sure yet), bills (rent, electricity, water, internet, tv,
-- other), date_ideas (a fixed list). Picks (step 3): trip, saving, moving,
-- wedding, baby, todos. The step-2 plan comes first in Recent, then the
-- picks in the order given (they are made in reverse).
-- Grants in 20261203500110_planning_setup_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE TABLE public.planning_setups (
  relationship_id uuid PRIMARY KEY REFERENCES public.relationships(id) ON DELETE CASCADE,
  state           text NOT NULL CHECK (state IN ('completed', 'skipped')),
  by_user         uuid NULL REFERENCES auth.users(id) ON DELETE SET NULL,
  at              timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.planning_setups ENABLE ROW LEVEL SECURITY;   -- server-only, no policies

-- What the app needs to know, for the caller p_actor.
CREATE OR REPLACE FUNCTION public.planning_setup_state(p_rel uuid, p_actor uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_row public.planning_setups;
BEGIN
  SELECT * INTO v_row FROM public.planning_setups WHERE relationship_id = p_rel;
  RETURN jsonb_build_object(
    'needs_setup', v_row.relationship_id IS NULL
                   AND NOT EXISTS (SELECT 1 FROM public.planning_categories WHERE relationship_id = p_rel),
    'state', v_row.state,
    -- A first name, never a phone number (private.invite_first_name).
    'by_name', CASE WHEN v_row.by_user IS NOT NULL THEN private.invite_first_name(v_row.by_user) END,
    'by_me', coalesce(v_row.by_user = p_actor, false));
END;
$$;

-- The couple's live category for a starter or gallery key (a starter
-- first), else, for a gallery idea, one made the way the gallery makes it
-- (create_planning_category_from_gallery: gallery_key, personalised
-- template, offers ledger). NULL when there is neither.
CREATE OR REPLACE FUNCTION public.planning_setup_category(p_rel uuid, p_key text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_id uuid;
BEGIN
  SELECT id INTO v_id FROM public.planning_categories
  WHERE relationship_id = p_rel AND deleted_at IS NULL AND (seed_key = p_key OR gallery_key = p_key)
  ORDER BY (seed_key IS NOT DISTINCT FROM p_key) DESC, sort_key, id
  LIMIT 1;
  IF v_id IS NOT NULL THEN RETURN v_id; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.planning_gallery_templates WHERE key = p_key) THEN RETURN NULL; END IF;
  v_id := gen_random_uuid();
  PERFORM public.create_planning_category_from_gallery(v_id, p_rel, p_key);
  RETURN v_id;
END;
$$;

-- A plan titled p_title in the category for p_key, from that category's
-- template (create_planning_entry), or NULL when there is no category.
CREATE OR REPLACE FUNCTION public.planning_setup_plan(p_rel uuid, p_key text, p_title text, p_currency text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_cat   uuid := public.planning_setup_category(p_rel, p_key);
  v_entry uuid := gen_random_uuid();
BEGIN
  IF v_cat IS NULL THEN RETURN NULL; END IF;
  PERFORM public.create_planning_entry(v_entry, v_cat, p_title, true, p_currency);
  RETURN v_entry;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_planning_setup(p_relationship_id uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
BEGIN
  RETURN public.planning_setup_state(p_relationship_id, public.planning_v2_actor(p_relationship_id));
END;
$$;

CREATE OR REPLACE FUNCTION public.skip_planning_setup(p_relationship_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_actor uuid := public.planning_v2_actor(p_relationship_id);
BEGIN
  PERFORM pg_advisory_xact_lock(hashtext('planning_v2_categories'), hashtext(p_relationship_id::text));
  INSERT INTO public.planning_setups (relationship_id, state, by_user)
  VALUES (p_relationship_id, 'skipped', v_actor)
  ON CONFLICT (relationship_id) DO NOTHING;
  RETURN public.planning_setup_state(p_relationship_id, v_actor);
END;
$$;

CREATE OR REPLACE FUNCTION public.complete_planning_setup(
  p_relationship_id uuid, p_answer jsonb, p_picks text[], p_currency text DEFAULT 'USD')
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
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
    v_entry := public.planning_setup_plan(p_relationship_id, 'date_nights', 'Date ideas', p_currency);
    IF v_entry IS NOT NULL THEN
      v_block := gen_random_uuid();
      PERFORM public.add_planning_block(v_block, v_entry, 'checklist', '{"title":"Ideas to try"}', NULL, NULL, NULL);
      v_after := NULL;
      FOR v_i IN 1..7 LOOP
        CONTINUE WHEN NOT (c_ideas[v_i][1] = ANY (v_list));
        v_val := public.add_planning_block_item(gen_random_uuid(), v_block, c_ideas[v_i][2], NULL, NULL, NULL, v_after);
        v_after := (v_val ->> 'id')::uuid;
      END LOOP;
    END IF;
  END IF;
  IF v_entry IS NOT NULL THEN v_ids := v_entry || v_ids; END IF;

  RETURN public.planning_setup_state(p_relationship_id, v_actor)
         || jsonb_build_object('already', false, 'entry_ids', to_jsonb(v_ids));
END;
$$;

COMMIT;
