-- Subscriptions phase 3: locks on starting premium things in the database.
-- Starts only: accepting, continuing and finishing stay open, and anything
-- already made stays. The service role (no caller) is never locked, and with
-- subscriptions_enabled off premium_allows says yes to everyone.
--   * Truth or Dare / This or That spicy or intimate: a BEFORE INSERT OR
--     UPDATE OF tone trigger on game_sessions. It covers the This or That start RPC, the direct
--     Truth or Dare insert, chat invites and play-again in one place.
--   * 36 Questions: a BEFORE INSERT OR UPDATE OF status trigger on
--     thirty_six_question_journeys (re-opening counts as a start)
--     (app starts and game_invite_create). Chapters of a journey that already
--     exists are sessions, not journeys, so they stay open.
--   * Planning templates: create_planning_entry with p_use_template, and
--     create_planning_category_from_gallery. Their bodies move into internal
--     cores with a p_lock switch; the client RPCs lock, and the server's own
--     free flows (couples journal setup, a date idea turned into a plan)
--     call the cores unlocked.
BEGIN;

CREATE OR REPLACE FUNCTION public.premium_game_session_start_lock()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF auth.uid() IS NULL OR coalesce(auth.role(), '') = 'service_role' THEN
    RETURN NEW;
  END IF;
  -- An UPDATE into a premium tone is a start too; moving between the two
  -- premium tones (the intimate -> spicy decline fallback) is not.
  IF NEW.game_type IN ('truth_or_dare', 'this_or_that') AND NEW.tone IN ('spicy', 'intimate')
     AND (TG_OP = 'INSERT' OR OLD.tone IS NULL OR OLD.tone NOT IN ('spicy', 'intimate')) THEN
    PERFORM public.require_premium(auth.uid(), 'couples');
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS premium_start_lock ON public.game_sessions;
CREATE TRIGGER premium_start_lock BEFORE INSERT OR UPDATE OF tone ON public.game_sessions
  FOR EACH ROW EXECUTE FUNCTION public.premium_game_session_start_lock();

CREATE OR REPLACE FUNCTION public.premium_journey_start_lock()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF auth.uid() IS NULL OR coalesce(auth.role(), '') = 'service_role' THEN
    RETURN NEW;
  END IF;
  -- Re-opening a finished or ended journey is a new journey too.
  IF TG_OP = 'INSERT' OR (NEW.status = 'in_progress' AND OLD.status IS DISTINCT FROM 'in_progress') THEN
    PERFORM public.require_premium(auth.uid(), 'couples');
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS premium_start_lock ON public.thirty_six_question_journeys;
CREATE TRIGGER premium_start_lock BEFORE INSERT OR UPDATE OF status ON public.thirty_six_question_journeys
  FOR EACH ROW EXECUTE FUNCTION public.premium_journey_start_lock();

-- The body of create_planning_entry from 20261214101100_planning_starter_
-- answers.sql, as an internal function (no grant to clients) with the
-- template lock behind p_lock. The public RPC below locks; the server's own
-- free flows (journal setup, a date idea turned into a plan) do not.
CREATE OR REPLACE FUNCTION public.planning_create_entry_core(p_id uuid, p_category_id uuid, p_title text, p_use_template boolean, p_currency text,
                                                 p_answers jsonb, p_lock boolean)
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

  -- Subscriptions phase 3 (20270110100220): a plan from the category's
  -- template is a premium start, when the caller locks. Notes always open
  -- from their (blank) template and stay free. Replays above return before
  -- this.
  IF p_lock AND coalesce(p_use_template, false) AND v_cat.seed_key IS DISTINCT FROM 'notes' THEN
    PERFORM public.require_premium(v_actor, 'couples');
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

-- The client RPC: same signature and grants as before, with the lock.
CREATE OR REPLACE FUNCTION public.create_planning_entry(p_id uuid, p_category_id uuid, p_title text, p_use_template boolean, p_currency text,
                                                 p_answers jsonb DEFAULT NULL)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
  RETURN public.planning_create_entry_core(p_id, p_category_id, p_title, p_use_template, p_currency, p_answers, true);
END;
$function$;

-- The body of create_planning_category_from_gallery from 20261203400000_
-- planning_personalised_starters.sql, as an internal function with the lock
-- behind p_lock. A replay (same p_id) returns before it.
CREATE OR REPLACE FUNCTION public.planning_create_category_from_gallery_core(p_id uuid, p_relationship_id uuid, p_gallery_key text,
                                                                        p_lock boolean)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_actor uuid := public.planning_v2_actor(p_relationship_id);
  g       public.planning_gallery_templates;
  v_cat   jsonb;
  v_tpl   uuid;
BEGIN
  SELECT * INTO g FROM public.planning_gallery_templates WHERE key = p_gallery_key;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"gallery_key"}'); END IF;
  IF EXISTS (SELECT 1 FROM public.planning_categories WHERE id = p_id) THEN
    RETURN public.create_planning_category(p_id, p_relationship_id, g.name, g.icon, g.color);
  END IF;
  -- Subscriptions phase 3: a category from the gallery is a template.
  IF p_lock THEN PERFORM public.require_premium(v_actor, 'couples'); END IF;
  PERFORM public.create_planning_category(p_id, p_relationship_id, g.name, g.icon, g.color);
  UPDATE public.planning_categories SET gallery_key = g.key WHERE id = p_id
  RETURNING to_jsonb(planning_categories.*) INTO v_cat;
  INSERT INTO public.planning_starter_offers (relationship_id, seed_key)
  SELECT p_relationship_id, s.seed_key FROM public.planning_starter_templates s WHERE s.seed_key = g.key
  ON CONFLICT DO NOTHING;
  SELECT id INTO v_tpl FROM public.planning_entries WHERE category_id = p_id AND is_template AND deleted_at IS NULL;
  PERFORM public.planning_v2_instantiate_blocks(p_relationship_id, v_tpl, v_actor,
            public.planning_v2_personalise_blocks(g.blocks, public.planning_v2_couple_profile(p_relationship_id)));
  RETURN v_cat;
END;
$$;

-- The client RPC (the plan gallery): locked.
CREATE OR REPLACE FUNCTION public.create_planning_category_from_gallery(p_id uuid, p_relationship_id uuid, p_gallery_key text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  RETURN public.planning_create_category_from_gallery_core(p_id, p_relationship_id, p_gallery_key, true);
END;
$$;

-- Couples journal setup is onboarding and stays free (spec §2, §4.3):
-- re-created from 20261203500100_planning_setup.sql, calling the cores
-- unlocked.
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
  PERFORM public.planning_create_category_from_gallery_core(v_id, p_rel, p_key, false);
  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.planning_setup_plan(p_rel uuid, p_key text, p_title text, p_currency text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_cat   uuid := public.planning_setup_category(p_rel, p_key);
  v_entry uuid := gen_random_uuid();
BEGIN
  IF v_cat IS NULL THEN RETURN NULL; END IF;
  PERFORM public.planning_create_entry_core(v_entry, v_cat, p_title, true, p_currency, NULL, false);
  RETURN v_entry;
END;
$$;

-- A date idea turned into a plan is the Date nights flow and stays free:
-- re-created from 20261214102600_planning_date_nights_memories.sql, calling
-- the entry core unlocked.
CREATE OR REPLACE FUNCTION public.plan_planning_date_idea(p_id uuid, p_idea_id uuid, p_date date, p_currency text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_idea  public.planning_block_items;
  v_cat   uuid;
  v_prior public.planning_entries;
  v_text  public.planning_blocks;
  v_delta jsonb;
  v_note  text;
  v_pay   jsonb;
  v_link  public.planning_blocks;
BEGIN
  IF p_id IS NULL OR p_idea_id IS NULL THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"id"}'); END IF;
  SELECT i.* INTO v_idea
    FROM public.planning_block_items i
    JOIN public.planning_blocks b ON b.id = i.block_id AND b.deleted_at IS NULL AND b.block_type = 'pick_list'
                                 AND b.payload ->> 'kind' = 'ideas'
    JOIN public.planning_entries e ON e.id = b.entry_id AND e.deleted_at IS NULL AND e.purpose = 'date_ideas'
   WHERE i.id = p_idea_id AND i.deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_actor(v_idea.relationship_id);
  SELECT e.category_id INTO v_cat FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
   WHERE b.id = v_idea.block_id;
  -- Two taps (or a retry racing the first) make one plan.
  PERFORM pg_advisory_xact_lock(hashtext('planning_plan_date_idea:' || p_id));
  SELECT * INTO v_prior FROM public.planning_entries WHERE id = p_id;
  IF FOUND THEN
    IF v_prior.relationship_id <> v_idea.relationship_id OR v_prior.source_idea_id IS DISTINCT FROM p_idea_id THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"id"}');
    END IF;
    IF v_prior.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
    RETURN public.planning_v2_entry_detail(p_id);
  END IF;

  PERFORM public.planning_create_entry_core(p_id, v_cat, left(btrim(v_idea.text), 120), true, p_currency,
    CASE WHEN p_date IS NULL THEN NULL ELSE jsonb_build_object('date', p_date) END, false);

  SELECT * INTO v_text FROM public.planning_blocks
   WHERE entry_id = p_id AND block_type = 'text' AND deleted_at IS NULL AND plain_text ILIKE 'The plan%'
   ORDER BY sort_key, id LIMIT 1;
  v_note := nullif(btrim(coalesce(v_idea.notes, '')), '');
  IF v_text.id IS NOT NULL AND v_note IS NOT NULL THEN
    v_delta := coalesce(v_text.payload -> 'delta', '[]'::jsonb);
    IF jsonb_array_length(v_delta) > 0 AND v_delta -> -1 = '{"insert":"\n"}'::jsonb THEN
      v_delta := v_delta - (jsonb_array_length(v_delta) - 1);
    END IF;
    v_delta := v_delta || jsonb_build_array(jsonb_build_object('insert', v_note || E'\n'));
    v_pay := v_text.payload || jsonb_build_object('delta', v_delta);
    UPDATE public.planning_blocks
       SET payload = v_pay, plain_text = public.planning_v2_validate_block('text', v_pay, NULL, NULL)
     WHERE id = v_text.id;
  END IF;
  IF v_idea.url IS NOT NULL THEN
    -- The template's empty "Idea link" takes the idea's address; a plan
    -- without one (an older template) gets a new link after "The plan".
    SELECT * INTO v_link FROM public.planning_blocks
     WHERE entry_id = p_id AND block_type = 'link' AND deleted_at IS NULL
       AND nullif(btrim(coalesce(payload ->> 'url', '')), '') IS NULL
     ORDER BY sort_key, id LIMIT 1;
    IF v_link.id IS NOT NULL THEN
      UPDATE public.planning_blocks SET payload = payload || jsonb_build_object('url', v_idea.url)
       WHERE id = v_link.id;
    ELSE
      INSERT INTO public.planning_blocks (id, relationship_id, entry_id, block_type, sort_key, payload, created_by)
      VALUES (gen_random_uuid(), v_idea.relationship_id, p_id, 'link',
              public.planning_v2_key_after_block(p_id, v_text.id, NULL),
              jsonb_build_object('url', v_idea.url, 'label', 'Idea link'), auth.uid());
    END IF;
  END IF;
  UPDATE public.planning_entries SET source_idea_id = p_idea_id WHERE id = p_id;
  RETURN public.planning_v2_entry_detail(p_id);
END;
$function$;

COMMIT;
