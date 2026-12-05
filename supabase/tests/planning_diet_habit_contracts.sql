-- supabase/tests/planning_diet_habit_contracts.sql
-- Round 5 Task 3 (docs/superpowers/plans/2026-12-05-planning-workspace-round5.md):
-- Diet's "Cook at home" becomes a 5-a-week habit. The starter is v2;
-- existing blocks (exact title, count, in a Diet category) move with their
-- contributions kept; renamed or money blocks are left alone; unedited
-- templates re-seed. One BEGIN ... ROLLBACK. attune_spec3a only.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.contrib(p_blk uuid, p_label text, p_amount bigint) RETURNS void LANGUAGE sql AS $$
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, created_by, amount_minor)
  SELECT pg_temp.id(p_label), b.relationship_id, p_blk, 'm' || p_label, r.user_a, p_amount
  FROM public.planning_blocks b JOIN public.relationships r ON r.id = b.relationship_id WHERE b.id = p_blk $$;

DO $$
DECLARE v_blocks jsonb; v_prog jsonb;
BEGIN
  SELECT blocks INTO v_blocks FROM public.planning_starter_templates WHERE seed_key = 'diet';
  PERFORM pg_temp.want('diet v2', (SELECT version FROM public.planning_starter_templates WHERE seed_key = 'diet')::text, '2');
  SELECT b INTO v_prog FROM jsonb_array_elements(v_blocks) b WHERE b ->> 'type' = 'progress';
  PERFORM pg_temp.want('starter progress is a habit', v_prog::text,
    '{"type": "progress", "payload": {"mode": "habit", "title": "Cook at home"}, "target_minor": 5}');
  PERFORM pg_temp.want('other blocks kept', (SELECT string_agg(b ->> 'type', ',') FROM jsonb_array_elements(v_blocks) b),
    'table,checklist,progress');
  PERFORM pg_temp.want('meal plan kept', (v_blocks -> 0 -> 'payload' ->> 'title'), 'Meal plan');
END $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('dh1'); v_cat uuid; v_e uuid; v_cook uuid; v_more uuid; v_money uuid;
        v_tpl uuid; v_tcook uuid; v_c jsonb; v_n int;
BEGIN
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (pg_temp.a(v_rel), pg_temp.b(v_rel));
  v_cat := pg_temp.cat(v_rel, 'dh1 diet', 'diet');
  v_e := pg_temp.entry(v_rel, v_cat, 'dh1 week');
  v_cook := pg_temp.block(v_rel, v_e, 'dh1 cook', 'progress', '{"title":"Cook at home","mode":"numeric","unit":"count"}');
  UPDATE public.planning_blocks SET target_minor = 5 WHERE id = v_cook;
  PERFORM pg_temp.contrib(v_cook, 'dh1 c1', 1);
  PERFORM pg_temp.contrib(v_cook, 'dh1 c2', 1);
  PERFORM pg_temp.contrib(v_cook, 'dh1 c3', 1);
  PERFORM pg_temp.contrib(v_cook, 'dh1 c4', 2);
  v_more := pg_temp.block(v_rel, v_e, 'dh1 more', 'progress', '{"title":"Cook more","mode":"numeric","unit":"count"}');
  v_money := pg_temp.block(v_rel, v_e, 'dh1 money', 'progress', '{"title":"Cook at home","mode":"numeric","unit":"money"}');
  -- An edited template (seed_version NULL) holding the v1 block.
  v_tpl := gen_random_uuid();
  INSERT INTO public.planning_entries (id, relationship_id, category_id, title, is_template, seed_version, last_activity_at)
  VALUES (v_tpl, v_rel, v_cat, 'Diet template', true, NULL, now());
  v_tcook := pg_temp.block(v_rel, v_tpl, 'dh1 tcook', 'progress', '{"title":"Cook at home","mode":"numeric","unit":"count"}');

  v_n := public.planning_v2_move_cook_at_home();
  PERFORM pg_temp.want('moved count (plan + edited template)', (v_n >= 2)::text, 'true');
  PERFORM pg_temp.want('plan block is a habit', (SELECT payload::text FROM public.planning_blocks WHERE id = v_cook),
    '{"mode": "habit", "title": "Cook at home"}');
  PERFORM pg_temp.want('target kept', (SELECT target_minor::text FROM public.planning_blocks WHERE id = v_cook), '5');
  PERFORM pg_temp.want('items kept', (SELECT count(*)::text FROM public.planning_block_items
                                       WHERE block_id = v_cook AND deleted_at IS NULL), '4');
  v_c := public.planning_v2_habit_week((SELECT b FROM public.planning_blocks b WHERE id = v_cook),
                                       public.planning_v2_local_today(pg_temp.a(v_rel)));
  PERFORM pg_temp.want('old contributions count this week', v_c ->> 'current', '5');
  PERFORM pg_temp.want('per week 5', v_c ->> 'per_week', '5');
  PERFORM pg_temp.want('edited template moved', (SELECT payload ->> 'mode' FROM public.planning_blocks WHERE id = v_tcook), 'habit');
  PERFORM pg_temp.want('renamed untouched', (SELECT payload ->> 'mode' FROM public.planning_blocks WHERE id = v_more), 'numeric');
  PERFORM pg_temp.want('money untouched', (SELECT payload ->> 'unit' FROM public.planning_blocks WHERE id = v_money), 'money');
  PERFORM pg_temp.want('second run moves nothing', public.planning_v2_move_cook_at_home()::text, '0');
END $$;

-- A Cook at home with a target over 7 is clamped into 1-7.
DO $$
DECLARE v_rel uuid := pg_temp.couple('dh2'); v_e uuid; v_b uuid;
BEGIN
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'dh2 diet', 'diet'), 'dh2 week');
  v_b := pg_temp.block(v_rel, v_e, 'dh2 cook', 'progress', '{"title":"Cook at home","mode":"numeric"}');
  UPDATE public.planning_blocks SET target_minor = 20 WHERE id = v_b;
  PERFORM public.planning_v2_move_cook_at_home();
  PERFORM pg_temp.want('clamped to 7', (SELECT target_minor::text FROM public.planning_blocks WHERE id = v_b), '7');
END $$;

-- An unedited v1 template re-seeds to the habit on the next home read.
DO $$
DECLARE v_rel uuid := pg_temp.couple('dh3'); v_cat uuid; v_tpl uuid;
BEGIN
  v_cat := pg_temp.cat(v_rel, 'dh3 diet', 'diet');
  v_tpl := gen_random_uuid();
  INSERT INTO public.planning_entries (id, relationship_id, category_id, title, is_template, seed_version, last_activity_at)
  VALUES (v_tpl, v_rel, v_cat, 'Diet template', true, 1, now());
  PERFORM pg_temp.block(v_rel, v_tpl, 'dh3 tcook', 'progress', '{"title":"Cook at home","mode":"numeric","unit":"count"}');
  PERFORM public.planning_v2_ensure_starters(v_rel);
  PERFORM pg_temp.want('template re-seeded to habit', (SELECT b.payload ->> 'mode' FROM public.planning_blocks b
    WHERE b.entry_id = v_tpl AND b.block_type = 'progress' AND b.deleted_at IS NULL), 'habit');
  PERFORM pg_temp.want('template target 5', (SELECT b.target_minor::text FROM public.planning_blocks b
    WHERE b.entry_id = v_tpl AND b.block_type = 'progress' AND b.deleted_at IS NULL), '5');
  PERFORM pg_temp.want('template seed_version 2', (SELECT seed_version::text FROM public.planning_entries WHERE id = v_tpl), '2');
END $$;

DO $$
BEGIN
  PERFORM pg_temp.want('move helper internal',
    has_function_privilege('authenticated', 'public.planning_v2_move_cook_at_home()', 'execute')::text, 'false');
END $$;

ROLLBACK;
