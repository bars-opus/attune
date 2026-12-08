-- supabase/tests/together_plan_look_contracts.sql
-- The Agenda shows each plan as Planning does (20261214103300): a plan's
-- rows from together_items_for (its dates, dated to-dos and bills) carry
-- its category's name/icon/colour, category_key and an Events plan's kind.
-- One BEGIN ... ROLLBACK. Run only on attune_spec3a (or a clone).
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';

CREATE FUNCTION pg_temp.id(p text) RETURNS uuid LANGUAGE sql IMMUTABLE AS $$
  SELECT ('7a11' || substr(md5(p), 5))::uuid;   -- deterministic per label
$$;
CREATE FUNCTION pg_temp.as_user(p uuid) RETURNS void LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true) $$;
CREATE FUNCTION pg_temp.no_user() RETURNS void LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims', '', true) $$;
CREATE FUNCTION pg_temp.want(p_what text, p_got text, p_want text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF p_got IS DISTINCT FROM p_want THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % (got %, want %)', p_what, p_got, p_want;
  END IF;
END $$;
-- The error a statement raises ('' when it succeeds).
CREATE FUNCTION pg_temp.err(p_sql text) RETURNS text LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE p_sql;
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  RETURN SQLERRM;
END $$;
-- A couple 'lbl': users lbl-a / lbl-b, relationship lbl. Optional profile.
CREATE FUNCTION pg_temp.couple(p text) RETURNS uuid LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO auth.users (id) VALUES (pg_temp.id(p || '-a')), (pg_temp.id(p || '-b'));
  INSERT INTO public.users (id, phone, display_name) VALUES
    (pg_temp.id(p || '-a'), '+1558' || lpad((abs(hashtext(p || 'a')) % 10000000)::text, 7, '0'), 'Ama Mensah'),
    (pg_temp.id(p || '-b'), '+1558' || lpad((abs(hashtext(p || 'b')) % 10000000)::text, 7, '0'), 'Kofi');
  INSERT INTO public.relationships (id, user_a, user_b, status, started_at, created_at)
  VALUES (pg_temp.id(p), pg_temp.id(p || '-a'), pg_temp.id(p || '-b'), 'active', now(), now());
  RETURN pg_temp.id(p);
END $$;
CREATE FUNCTION pg_temp.profile(p_rel uuid, p_stage text, p_living text, p_children text) RETURNS void LANGUAGE sql AS $$
  INSERT INTO public.couple_profiles (relationship_id, stage, living, children)
  VALUES (p_rel, p_stage, p_living, p_children)
  ON CONFLICT (relationship_id) DO UPDATE
    SET stage = EXCLUDED.stage, living = EXCLUDED.living, children = EXCLUDED.children $$;
-- Home read as partner A (seeds the starters).
CREATE FUNCTION pg_temp.home(p_rel uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user((SELECT user_a FROM public.relationships WHERE id = p_rel));
  v := public.get_planning_home(p_rel);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.cat(p_rel uuid, p_seed text) RETURNS uuid LANGUAGE sql AS $$
  SELECT id FROM public.planning_categories WHERE relationship_id = p_rel AND seed_key = p_seed AND deleted_at IS NULL $$;
-- An Events plan made by partner A from the template with the given answers.
CREATE FUNCTION pg_temp.plan(p_rel uuid, p_label text, p_answers jsonb) RETURNS uuid LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.as_user((SELECT user_a FROM public.relationships WHERE id = p_rel));
  PERFORM public.create_planning_entry(pg_temp.id(p_label), pg_temp.cat(p_rel, 'events'), p_label, true, 'GHS', p_answers);
  PERFORM pg_temp.no_user();
  RETURN pg_temp.id(p_label);
END $$;
-- The first row of a kind for an entry/item over the next 60 days, as A.
CREATE FUNCTION pg_temp.ref(p_rel uuid, p_kind text, p_id uuid) RETURNS jsonb LANGUAGE sql AS $$
  SELECT t.source_ref FROM public.together_items_for(
    (SELECT user_a FROM public.relationships WHERE id = p_rel), p_rel, current_date, current_date + 60) t
  WHERE t.item_kind = p_kind AND t.item_id = p_id ORDER BY t.item_date LIMIT 1 $$;
CREATE FUNCTION pg_temp.look(r jsonb) RETURNS text LANGUAGE sql AS $$
  SELECT concat_ws('/', r ->> 'category_name', r ->> 'category_icon', r ->> 'category_color',
                   r ->> 'category_key', coalesce(r ->> 'event_type', '-')) $$;

-- T1: an Events plan's day carries Events, party/violet, 'events' and its kind.
DO $$
DECLARE v_rel uuid; v_e uuid := pg_temp.id('t1 bday');
BEGIN
  v_rel := pg_temp.couple('t1');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.as_user(pg_temp.id('t1-a'));
  PERFORM public.create_planning_entry(v_e, pg_temp.cat(v_rel, 'events'), 'Ama''s 30th', true, 'GHS',
    jsonb_build_object('event_type', 'birthday', 'date', (current_date + 10)::text));
  PERFORM pg_temp.want('T1 events date look', pg_temp.look(pg_temp.ref(v_rel, 'planning_date', v_e)),
    'Events/party/violet/events/birthday');
  PERFORM pg_temp.want('T1 entry_id kept', pg_temp.ref(v_rel, 'planning_date', v_e) ->> 'entry_id', v_e::text);
END $$;

-- T2: a custom category's plan: its own name/icon/colour, no key, no kind;
--     its bill keeps block_type and is_complete and carries the same look.
DO $$
DECLARE v_rel uuid; v_c uuid := pg_temp.id('t2 cat'); v_e uuid := pg_temp.id('t2 plan');
        v_b uuid := pg_temp.id('t2 exp'); v_i uuid := pg_temp.id('t2 bill'); v_r jsonb;
BEGIN
  v_rel := pg_temp.couple('t2');
  PERFORM pg_temp.as_user(pg_temp.id('t2-a'));
  PERFORM public.create_planning_category(v_c, v_rel, 'Garden', 'sun', 'amber');
  PERFORM public.create_planning_entry(v_e, v_c, 'Spring beds', false, 'GHS');
  PERFORM public.add_planning_block(pg_temp.id('t2 date'), v_e, 'date', '{}', current_date + 3, NULL, NULL);
  PERFORM public.add_planning_block(v_b, v_e, 'expenses', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.save_planning_rich_item(v_i, v_b, NULL,
    jsonb_build_object('label', 'Seeds', 'amount_minor', 500, 'due_date', (current_date + 5)::text), NULL);
  PERFORM pg_temp.want('T2 custom date look', pg_temp.look(pg_temp.ref(v_rel, 'planning_date', v_e)),
    'Garden/sun/amber/-');
  v_r := pg_temp.ref(v_rel, 'planning_item', v_i);
  PERFORM pg_temp.want('T2 bill look', pg_temp.look(v_r), 'Garden/sun/amber/-');
  PERFORM pg_temp.want('T2 bill fields kept',
    (v_r ->> 'block_type') || '/' || (v_r ->> 'is_complete') || '/' || (v_r ->> 'entry_id'),
    'expenses/false/' || v_e::text);
  -- A renamed / recoloured category shows its new look at once.
  UPDATE public.planning_categories SET name = 'Yard', color = 'teal' WHERE id = v_c;
  PERFORM pg_temp.want('T2 follows the category', pg_temp.look(pg_temp.ref(v_rel, 'planning_date', v_e)),
    'Yard/sun/teal/-');
END $$;

-- T3: a starter's plan carries its seed key (date nights).
DO $$
DECLARE v_rel uuid; v_e uuid := pg_temp.id('t3 date');
BEGIN
  v_rel := pg_temp.couple('t3');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.as_user(pg_temp.id('t3-a'));
  PERFORM public.create_planning_entry(v_e, pg_temp.cat(v_rel, 'date_nights'), 'Beach day', false, 'GHS');
  PERFORM public.add_planning_block(pg_temp.id('t3 when'), v_e, 'date', '{}', current_date + 1, NULL, NULL);
  PERFORM pg_temp.want('T3 date nights key', pg_temp.ref(v_rel, 'planning_date', v_e) ->> 'category_key', 'date_nights');
END $$;

DO $$ BEGIN RAISE NOTICE 'together_plan_look_contracts: PASS'; END $$;
ROLLBACK;
