-- supabase/tests/planning_goal_kinds_contracts.sql
-- Round 5 Task 1 (docs/superpowers/plans/2026-12-05-planning-workspace-round5.md):
-- a progress block can be a habit ("n times a week", Monday start, the
-- reader's own local week) and carry payload.checkin; the progress guard
-- keeps a habit's target 1-7 and stops a kind change that would garble
-- existing contributions. One BEGIN ... ROLLBACK. attune_spec3a only.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.setup(p text) RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE v_rel uuid := pg_temp.couple(p);
BEGIN
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (pg_temp.a(v_rel), pg_temp.b(v_rel));
  RETURN pg_temp.entry(v_rel, pg_temp.cat(v_rel, p || ' cat', NULL), p || ' plan');
END $$;
CREATE FUNCTION pg_temp.rel_of(p_entry uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT relationship_id FROM public.planning_entries WHERE id = p_entry $$;
-- add_planning_block as the entry's user_a; returns the error or ''.
CREATE FUNCTION pg_temp.add(p_entry uuid, p_label text, p_payload jsonb) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_h text; v_m text;
BEGIN
  PERFORM pg_temp.as_user(pg_temp.a(pg_temp.rel_of(p_entry)));
  PERFORM public.add_planning_block(pg_temp.id(p_label), p_entry, 'progress', p_payload, NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_h = PG_EXCEPTION_HINT, v_m = MESSAGE_TEXT;
  PERFORM pg_temp.no_user();
  RETURN v_m || ' ' || coalesce(v_h, '');
END $$;
CREATE FUNCTION pg_temp.target(p_blk uuid, p_n bigint) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_h text; v_m text; v_rel uuid;
BEGIN
  SELECT relationship_id INTO v_rel FROM public.planning_blocks WHERE id = p_blk;
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM public.update_planning_block_target(p_blk, (SELECT version FROM public.planning_blocks WHERE id = p_blk), p_n, NULL);
  PERFORM pg_temp.no_user();
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_h = PG_EXCEPTION_HINT, v_m = MESSAGE_TEXT;
  PERFORM pg_temp.no_user();
  RETURN v_m || ' ' || coalesce(v_h, '');
END $$;
CREATE FUNCTION pg_temp.payload(p_blk uuid, p_payload jsonb) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_h text; v_m text; v_rel uuid;
BEGIN
  SELECT relationship_id INTO v_rel FROM public.planning_blocks WHERE id = p_blk;
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM public.update_planning_block(p_blk, (SELECT version FROM public.planning_blocks WHERE id = p_blk),
                                       p_payload, NULL, NULL);
  PERFORM pg_temp.no_user();
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_h = PG_EXCEPTION_HINT, v_m = MESSAGE_TEXT;
  PERFORM pg_temp.no_user();
  RETURN v_m || ' ' || coalesce(v_h, '');
END $$;
CREATE FUNCTION pg_temp.mark(p_blk uuid, p_label text, p_day date, p_amount bigint DEFAULT 1) RETURNS uuid
LANGUAGE sql AS $$
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text, created_by, amount_minor, counts_for)
  SELECT pg_temp.id(p_label), b.relationship_id, p_blk, 'm' || p_label, NULL, r.user_a, p_amount, p_day
  FROM public.planning_blocks b JOIN public.relationships r ON r.id = b.relationship_id WHERE b.id = p_blk
  RETURNING id $$;

DO $$
DECLARE v_e uuid := pg_temp.setup('gk1'); v_rel uuid; v_blk uuid; v_c jsonb;
BEGIN
  v_rel := pg_temp.rel_of(v_e);
  PERFORM pg_temp.want('habit saves', pg_temp.add(v_e, 'gk1 habit', '{"mode":"habit","title":"Cook at home"}'), '');
  PERFORM pg_temp.want('habit with checkin saves', pg_temp.add(v_e, 'gk1 habit2', '{"mode":"habit","checkin":true}'), '');
  PERFORM pg_temp.want('checkin must be boolean',
    pg_temp.add(v_e, 'gk1 bad', '{"mode":"numeric","checkin":"yes"}'), 'planning:invalid_input {"field": "progress"}');
  PERFORM pg_temp.want('unknown mode refused',
    pg_temp.add(v_e, 'gk1 bad2', '{"mode":"weekly"}'), 'planning:invalid_input {"field": "progress"}');
  PERFORM pg_temp.want('checkin on numeric saves', pg_temp.add(v_e, 'gk1 num', '{"mode":"numeric","checkin":false}'), '');

  v_blk := pg_temp.id('gk1 habit');
  PERFORM pg_temp.want('habit target 0 refused', pg_temp.target(v_blk, 0), 'planning:invalid_input {"field": "target_minor"}');
  PERFORM pg_temp.want('habit target 8 refused', pg_temp.target(v_blk, 8), 'planning:invalid_input {"field": "target_minor"}');
  PERFORM pg_temp.want('habit target 5 saves', pg_temp.target(v_blk, 5), '');
  PERFORM pg_temp.want('numeric target 8 saves', pg_temp.target(pg_temp.id('gk1 num'), 800), '');

  -- The week: Sunday 2026-12-06 and Monday 2026-12-07.
  PERFORM pg_temp.mark(v_blk, 'gk1 sun', '2026-12-06');
  PERFORM pg_temp.mark(v_blk, 'gk1 mon', '2026-12-07');
  v_c := public.planning_v2_habit_week((SELECT b FROM public.planning_blocks b WHERE id = v_blk), '2026-12-06');
  PERFORM pg_temp.want('Sunday week start', v_c ->> 'week_start', '2026-11-30');
  PERFORM pg_temp.want('Sunday counts', v_c ->> 'current', '1');
  PERFORM pg_temp.want('Sunday marked days', v_c ->> 'marked_days', '["2026-12-06"]');
  PERFORM pg_temp.want('per week', v_c ->> 'per_week', '5');
  v_c := public.planning_v2_habit_week((SELECT b FROM public.planning_blocks b WHERE id = v_blk), '2026-12-07');
  PERFORM pg_temp.want('Monday week start', v_c ->> 'week_start', '2026-12-07');
  PERFORM pg_temp.want('Monday counts only Monday', v_c ->> 'current', '1');
  PERFORM pg_temp.want('no pace keys', (v_c ? 'target_date')::text, 'false');
  -- monday_starts_fresh
  v_c := public.planning_v2_habit_week((SELECT b FROM public.planning_blocks b WHERE id = v_blk), '2026-12-14');
  PERFORM pg_temp.want('next Monday fresh', v_c ->> 'current', '0');
  PERFORM pg_temp.want('next Monday no days', v_c ->> 'marked_days', '[]');
  PERFORM pg_temp.want('week_start helper (Sun)', public.planning_v2_week_start('2026-12-13')::text, '2026-12-07');

  -- The real path uses the caller's local today.
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  v_c := public.planning_v2_block_computed((SELECT b FROM public.planning_blocks b WHERE id = v_blk));
  PERFORM pg_temp.want('computed habit mode', v_c ->> 'mode', 'habit');
  PERFORM pg_temp.want('computed uses local week', v_c ->> 'week_start',
    public.planning_v2_week_start(public.planning_v2_local_today(pg_temp.a(v_rel)))::text);
  PERFORM pg_temp.no_user();
END $$;

-- Old contributions: no counts_for (creator's local created_at day), amount kept.
DO $$
DECLARE v_e uuid := pg_temp.setup('gk2'); v_rel uuid; v_blk uuid; v_c jsonb;
BEGIN
  v_rel := pg_temp.rel_of(v_e);
  v_blk := pg_temp.block(v_rel, v_e, 'gk2 habit', 'progress', '{"mode":"habit"}');
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, created_by, amount_minor, created_at)
  VALUES (pg_temp.id('gk2 old'), v_rel, v_blk, 'm1', pg_temp.a(v_rel), 3, '2026-12-06 23:30+00');
  v_c := public.planning_v2_habit_week((SELECT b FROM public.planning_blocks b WHERE id = v_blk), '2026-12-06');
  PERFORM pg_temp.want('old item counts on creator day with its amount', v_c ->> 'current', '3');
  -- Dubai creator: 23:30Z is already Monday there.
  UPDATE public.users SET timezone = 'Asia/Dubai' WHERE id = pg_temp.a(v_rel);
  v_c := public.planning_v2_habit_week((SELECT b FROM public.planning_blocks b WHERE id = v_blk), '2026-12-07');
  PERFORM pg_temp.want('creator tz decides the day', v_c ->> 'current', '3');
END $$;

-- The guard.
DO $$
DECLARE v_e uuid := pg_temp.setup('gk3'); v_rel uuid; v_money uuid; v_count uuid;
BEGIN
  v_rel := pg_temp.rel_of(v_e);
  v_money := pg_temp.block(v_rel, v_e, 'gk3 money', 'progress', '{"mode":"numeric","unit":"money"}');
  v_count := pg_temp.block(v_rel, v_e, 'gk3 count', 'progress', '{"mode":"numeric","unit":"count"}');
  PERFORM pg_temp.want('empty money -> habit ok', pg_temp.payload(v_money, '{"mode":"habit"}'), '');
  PERFORM pg_temp.want('back to money ok', pg_temp.payload(v_money, '{"mode":"numeric","unit":"money"}'), '');
  PERFORM pg_temp.mark(v_money, 'gk3 m1', NULL, 5000);
  PERFORM pg_temp.mark(v_count, 'gk3 c1', NULL, 2);
  PERFORM pg_temp.want('money with items -> habit refused',
    pg_temp.payload(v_money, '{"mode":"habit"}'), 'planning:invalid_input {"field": "mode"}');
  PERFORM pg_temp.want('money with items -> count refused',
    pg_temp.payload(v_money, '{"mode":"numeric","unit":"count"}'), 'planning:invalid_input {"field": "mode"}');
  PERFORM pg_temp.want('money -> checklist ok', pg_temp.payload(v_money, '{"mode":"checklist"}'), '');
  PERFORM pg_temp.want('items kept', (SELECT count(*) FROM public.planning_block_items
                                       WHERE block_id = v_money AND deleted_at IS NULL)::text, '1');
  PERFORM pg_temp.want('count -> habit ok', pg_temp.payload(v_count, '{"mode":"habit"}'), '');
  PERFORM pg_temp.want('habit -> count ok', pg_temp.payload(v_count, '{"mode":"numeric","unit":"count"}'), '');
  PERFORM pg_temp.want('count -> money refused',
    pg_temp.payload(v_count, '{"mode":"numeric","unit":"money"}'), 'planning:invalid_input {"field": "mode"}');
  -- A direct insert with a bad habit target is refused too.
  PERFORM pg_temp.want('insert habit target 9 refused', pg_temp.err(format(
    $q$INSERT INTO public.planning_blocks (id, relationship_id, entry_id, block_type, sort_key, payload, target_minor)
       VALUES (gen_random_uuid(), %L, %L, 'progress', 'z', '{"mode":"habit"}', 9)$q$, v_rel, v_e)), 'planning:invalid_input');
END $$;

-- Final review I1: "Finish steps" is no way round the guard. A block in
-- checklist mode keeps the kind of its own contributions (its unit), so
-- money -> checklist -> habit / number is refused while they exist.
DO $$
DECLARE v_e uuid := pg_temp.setup('gk3b'); v_rel uuid; v_m uuid; v_m2 uuid; v_h uuid;
BEGIN
  v_rel := pg_temp.rel_of(v_e);
  v_m := pg_temp.block(v_rel, v_e, 'gk3b money', 'progress', '{"mode":"numeric","unit":"money"}');
  PERFORM pg_temp.mark(v_m, 'gk3b m1', NULL, 500000);
  PERFORM pg_temp.want('money -> checklist ok', pg_temp.payload(v_m, '{"mode":"checklist"}'), '');
  PERFORM pg_temp.want('checklist remembers money', (SELECT payload ->> 'unit' FROM public.planning_blocks WHERE id = v_m), 'money');
  PERFORM pg_temp.want('money -> checklist -> habit refused',
    pg_temp.payload(v_m, '{"mode":"habit"}'), 'planning:invalid_input {"field": "mode"}');
  PERFORM pg_temp.want('money -> checklist -> number refused',
    pg_temp.payload(v_m, '{"mode":"numeric","unit":"count"}'), 'planning:invalid_input {"field": "mode"}');
  PERFORM pg_temp.want('money -> checklist (unit kept) -> habit refused',
    pg_temp.payload(v_m, '{"mode":"checklist","unit":"money"}') || pg_temp.payload(v_m, '{"mode":"habit"}'),
    'planning:invalid_input {"field": "mode"}');
  PERFORM pg_temp.want('checklist -> money ok', pg_temp.payload(v_m, '{"mode":"numeric","unit":"money"}'), '');
  -- With the contributions gone, anything goes.
  v_m2 := pg_temp.block(v_rel, v_e, 'gk3b money2', 'progress', '{"mode":"checklist","unit":"money"}');
  PERFORM pg_temp.want('empty checklist(money) -> habit ok', pg_temp.payload(v_m2, '{"mode":"habit"}'), '');
  -- A habit's marks through checklist can't become money either.
  v_h := pg_temp.block(v_rel, v_e, 'gk3b habit', 'progress', '{"mode":"habit"}');
  PERFORM pg_temp.mark(v_h, 'gk3b h1', current_date, 1);
  PERFORM pg_temp.want('habit -> checklist ok', pg_temp.payload(v_h, '{"mode":"checklist"}'), '');
  PERFORM pg_temp.want('habit -> checklist -> money refused',
    pg_temp.payload(v_h, '{"mode":"numeric","unit":"money"}'), 'planning:invalid_input {"field": "mode"}');
  PERFORM pg_temp.want('habit -> checklist -> habit ok', pg_temp.payload(v_h, '{"mode":"habit"}'), '');
END $$;

-- Numeric and checklist computed are unchanged in shape.
DO $$
DECLARE v_e uuid := pg_temp.setup('gk4'); v_rel uuid; v_n uuid; v_cl uuid; v_list uuid; v_c jsonb;
BEGIN
  v_rel := pg_temp.rel_of(v_e);
  v_n := pg_temp.block(v_rel, v_e, 'gk4 num', 'progress', '{"mode":"numeric","unit":"count"}');
  PERFORM pg_temp.mark(v_n, 'gk4 n1', NULL, 4);
  v_c := public.planning_v2_block_computed((SELECT b FROM public.planning_blocks b WHERE id = v_n));
  PERFORM pg_temp.want('numeric keys', (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v_c) k),
    'current,date_block_id,mode,started_on,target_date');
  PERFORM pg_temp.want('numeric current', v_c ->> 'current', '4');
  v_list := pg_temp.block(v_rel, v_e, 'gk4 list');
  PERFORM pg_temp.item(v_rel, v_list, 'gk4 step');
  v_cl := pg_temp.block(v_rel, v_e, 'gk4 cl', 'progress', '{"mode":"checklist"}');
  v_c := public.planning_v2_block_computed((SELECT b FROM public.planning_blocks b WHERE id = v_cl));
  PERFORM pg_temp.want('checklist keys', (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v_c) k),
    'checklist_block_id,date_block_id,done,mode,started_on,target_date,total');
END $$;

DO $$
BEGIN
  PERFORM pg_temp.want('flag on', (SELECT enabled::text FROM public.feature_flags WHERE key = 'planning_workspace_r5'), 'true');
  PERFORM pg_temp.want('habit_week not for authenticated',
    has_function_privilege('authenticated', 'public.planning_v2_habit_week(public.planning_blocks, date)', 'execute')::text, 'false');
  PERFORM pg_temp.want('habit_day not for anon',
    has_function_privilege('anon', 'public.planning_v2_habit_day(public.planning_block_items)', 'execute')::text, 'false');
  PERFORM pg_temp.want('week_start not for authenticated',
    has_function_privilege('authenticated', 'public.planning_v2_week_start(date)', 'execute')::text, 'false');
  PERFORM pg_temp.want('guard not for authenticated',
    has_function_privilege('authenticated', 'public.planning_v2_progress_guard()', 'execute')::text, 'false');
  PERFORM pg_temp.want('computed still internal',
    has_function_privilege('authenticated', 'public.planning_v2_block_computed(public.planning_blocks)', 'execute')::text, 'false');
END $$;

ROLLBACK;
