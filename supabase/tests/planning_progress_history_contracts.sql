-- supabase/tests/planning_progress_history_contracts.sql
-- Round 5 Task 4 (docs/superpowers/plans/2026-12-05-planning-workspace-round5.md):
-- progress snapshots, taken by triggers on every contribution, tick,
-- untick, delete, restore and target change (deduped, no user), backfilled
-- for existing goals; get_planning_progress_history returns the points, or
-- the last 12 weeks for a habit. One BEGIN ... ROLLBACK. attune_spec3a only.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.setup(p text) RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE v_rel uuid := pg_temp.couple(p);
BEGIN
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (pg_temp.a(v_rel), pg_temp.b(v_rel));
  RETURN pg_temp.entry(v_rel, pg_temp.cat(v_rel, p || ' cat', 'goals'), p || ' plan');
END $$;
CREATE FUNCTION pg_temp.rel_of(p_entry uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT relationship_id FROM public.planning_entries WHERE id = p_entry $$;
CREATE FUNCTION pg_temp.vals(p_blk uuid) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(string_agg(value || '/' || coalesce(total::text, '-'), ',' ORDER BY taken_at, id), '')
  FROM public.planning_progress_snapshots WHERE block_id = p_blk $$;
CREATE FUNCTION pg_temp.contribute(p_user uuid, p_blk uuid, p_label text, p_amount int) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.as_user(p_user);
  PERFORM public.save_planning_rich_item(pg_temp.id(p_label), p_blk, NULL, jsonb_build_object('amount_minor', p_amount), NULL);
  PERFORM pg_temp.no_user();
END $$;
-- Every key in a jsonb document, at any depth.
CREATE FUNCTION pg_temp.all_keys(p jsonb) RETURNS SETOF text LANGUAGE sql AS $$
  WITH RECURSIVE t(v) AS (SELECT p UNION ALL
    SELECT x.value FROM t, LATERAL (
      SELECT value FROM jsonb_each(CASE WHEN jsonb_typeof(t.v) = 'object' THEN t.v ELSE '{}' END)
      UNION ALL SELECT value FROM jsonb_array_elements(CASE WHEN jsonb_typeof(t.v) = 'array' THEN t.v ELSE '[]' END)) x)
  SELECT k FROM t, LATERAL jsonb_object_keys(CASE WHEN jsonb_typeof(t.v) = 'object' THEN t.v ELSE '{}' END) k $$;

-- Numeric: contributions, target, delete, restore, a text-only edit.
DO $$
DECLARE v_e uuid := pg_temp.setup('ph1'); v_rel uuid; v_a uuid; v_blk uuid; v_h jsonb;
BEGIN
  v_rel := pg_temp.rel_of(v_e); v_a := pg_temp.a(v_rel);
  v_blk := pg_temp.block(v_rel, v_e, 'ph1 save', 'progress', '{"mode":"numeric","unit":"count"}');
  UPDATE public.planning_blocks SET target_minor = 100 WHERE id = v_blk;
  PERFORM pg_temp.want('target alone snapshots the empty goal', pg_temp.vals(v_blk), '0/100');
  PERFORM pg_temp.contribute(v_a, v_blk, 'ph1 c1', 10);
  PERFORM pg_temp.contribute(v_a, v_blk, 'ph1 c2', 20);
  PERFORM pg_temp.contribute(v_a, v_blk, 'ph1 c3', 5);
  PERFORM pg_temp.want('running sum', pg_temp.vals(v_blk), '0/100,10/100,30/100,35/100');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.update_planning_block_target(v_blk, (SELECT version FROM public.planning_blocks WHERE id = v_blk), 200, NULL);
  PERFORM public.delete_planning_block_item(pg_temp.id('ph1 c2'));
  PERFORM public.restore_planning_block_item(pg_temp.id('ph1 c2'));
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('target, delete, restore', pg_temp.vals(v_blk),
    '0/100,10/100,30/100,35/100,35/200,15/200,35/200');
  UPDATE public.planning_block_items SET text = 'renamed' WHERE id = pg_temp.id('ph1 c1');
  UPDATE public.planning_block_items SET amount_minor = amount_minor WHERE id = pg_temp.id('ph1 c1');
  PERFORM pg_temp.want('no-op edits add nothing', (SELECT count(*)::text FROM public.planning_progress_snapshots WHERE block_id = v_blk), '7');

  PERFORM pg_temp.as_user(v_a);
  v_h := public.get_planning_progress_history(v_blk);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('history mode', v_h ->> 'mode', 'numeric');
  PERFORM pg_temp.want('history points', jsonb_array_length(v_h -> 'points')::text, '7');
  PERFORM pg_temp.want('last point', (v_h -> 'points' -> 6 ->> 'value') || '/' || (v_h -> 'points' -> 6 ->> 'total'), '35/200');
  PERFORM pg_temp.want('started_on', v_h ->> 'started_on',
    (SELECT (created_at AT TIME ZONE 'UTC')::date::text FROM public.planning_entries WHERE id = v_e));
  -- history_has_no_user
  PERFORM pg_temp.want('history has no user', (SELECT count(*)::text FROM pg_temp.all_keys(v_h) k
    WHERE k IN ('by', 'user_id', 'created_by', 'done_by', 'actor')), '0');
  PERFORM pg_temp.want('snapshot table has no user column', (SELECT string_agg(column_name::text, ',' ORDER BY column_name)
    FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'planning_progress_snapshots'
      AND data_type = 'uuid'), 'block_id,relationship_id');
  -- Access
  PERFORM pg_temp.as_user(pg_temp.id('nobody'));
  PERFORM pg_temp.want('outsider refused', (pg_temp.err(format(
    $q$SELECT public.get_planning_progress_history(%L)$q$, v_blk)) <> '')::text, 'true');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('anon cannot read history',
    has_function_privilege('anon', 'public.get_planning_progress_history(uuid)', 'execute')::text, 'false');
  PERFORM pg_temp.want('authenticated can read history',
    has_function_privilege('authenticated', 'public.get_planning_progress_history(uuid)', 'execute')::text, 'true');
  PERFORM pg_temp.want('snapshot helper internal',
    has_function_privilege('authenticated', 'public.planning_v2_snapshot_progress(uuid)', 'execute')::text, 'false');
END $$;

-- Checklist goal: ticks, a new step, an untick; a plan with no progress bar adds nothing.
DO $$
DECLARE v_e uuid := pg_temp.setup('ph2'); v_rel uuid; v_list uuid; v_prog uuid; v_e2 uuid; v_l2 uuid;
BEGIN
  v_rel := pg_temp.rel_of(v_e);
  v_list := pg_temp.block(v_rel, v_e, 'ph2 steps');
  PERFORM pg_temp.item(v_rel, v_list, 'ph2 s1'); PERFORM pg_temp.item(v_rel, v_list, 'ph2 s2');
  PERFORM pg_temp.item(v_rel, v_list, 'ph2 s3'); PERFORM pg_temp.item(v_rel, v_list, 'ph2 s4');
  v_prog := pg_temp.block(v_rel, v_e, 'ph2 prog', 'progress', '{"mode":"checklist"}');
  UPDATE public.planning_block_items SET checked_at = now() WHERE id = pg_temp.id('ph2 s1');
  UPDATE public.planning_block_items SET checked_at = now() WHERE id = pg_temp.id('ph2 s2');
  PERFORM pg_temp.item(v_rel, v_list, 'ph2 s5');
  UPDATE public.planning_block_items SET checked_at = NULL WHERE id = pg_temp.id('ph2 s1');
  PERFORM pg_temp.want('checklist snapshots', pg_temp.vals(v_prog), '1/4,2/4,2/5,1/5');

  v_e2 := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'ph2 other', NULL), 'ph2 no goal');
  v_l2 := pg_temp.block(v_rel, v_e2, 'ph2 list2');
  PERFORM pg_temp.item(v_rel, v_l2, 'ph2 x1');
  UPDATE public.planning_block_items SET checked_at = now() WHERE id = pg_temp.id('ph2 x1');
  PERFORM pg_temp.want('no goal, no snapshots', (SELECT count(*)::text FROM public.planning_progress_snapshots s
    JOIN public.planning_blocks b ON b.id = s.block_id WHERE b.entry_id = v_e2), '0');
END $$;

-- Habit: no snapshots; history has 12 weeks ending this week.
DO $$
DECLARE v_e uuid := pg_temp.setup('ph3'); v_rel uuid; v_a uuid; v_blk uuid; v_h jsonb; v_t date;
BEGIN
  v_rel := pg_temp.rel_of(v_e); v_a := pg_temp.a(v_rel);
  v_blk := pg_temp.block(v_rel, v_e, 'ph3 habit', 'progress', '{"mode":"habit"}');
  UPDATE public.planning_blocks SET target_minor = 3 WHERE id = v_blk;
  v_t := public.planning_v2_local_today(v_a);
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.save_planning_rich_item(pg_temp.id('ph3 m1'), v_blk, NULL, '{}', NULL);
  PERFORM public.save_planning_rich_item(pg_temp.id('ph3 m2'), v_blk, NULL,
    jsonb_build_object('day', (v_t - 1)::text), NULL);
  v_h := public.get_planning_progress_history(v_blk);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('habit: no snapshots', (SELECT count(*)::text FROM public.planning_progress_snapshots WHERE block_id = v_blk), '0');
  PERFORM pg_temp.want('habit mode', v_h ->> 'mode', 'habit');
  PERFORM pg_temp.want('12 weeks', jsonb_array_length(v_h -> 'weeks')::text, '12');
  PERFORM pg_temp.want('last week is this week', v_h -> 'weeks' -> 11 ->> 'week_start',
    public.planning_v2_week_start(v_t)::text);
  PERFORM pg_temp.want('this week count', (SELECT sum((w ->> 'count')::int)::text FROM jsonb_array_elements(v_h -> 'weeks') w
    WHERE (w ->> 'week_start')::date >= public.planning_v2_week_start(v_t - 1)), '2');
  PERFORM pg_temp.want('empty week is 0', v_h -> 'weeks' -> 0 ->> 'count', '0');
  PERFORM pg_temp.want('per_week', v_h ->> 'per_week', '3');
END $$;

-- Backfill and downsampling.
DO $$
DECLARE v_e uuid := pg_temp.setup('ph4'); v_rel uuid; v_a uuid; v_blk uuid; v_h jsonb; v_n int;
BEGIN
  v_rel := pg_temp.rel_of(v_e); v_a := pg_temp.a(v_rel);
  v_blk := pg_temp.block(v_rel, v_e, 'ph4 save', 'progress', '{"mode":"numeric"}');
  ALTER TABLE public.planning_block_items DISABLE TRIGGER planning_progress_snapshot_item;
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, created_by, amount_minor, created_at)
  VALUES (pg_temp.id('ph4 a'), v_rel, v_blk, 'm1', v_a, 5, now() - interval '3 days'),
         (pg_temp.id('ph4 b'), v_rel, v_blk, 'm2', v_a, 7, now() - interval '2 days');
  ALTER TABLE public.planning_block_items ENABLE TRIGGER planning_progress_snapshot_item;
  PERFORM pg_temp.want('no snapshots before backfill', pg_temp.vals(v_blk), '');
  v_n := public.planning_v2_backfill_progress_snapshots();
  PERFORM pg_temp.want('backfill', pg_temp.vals(v_blk), '5/-,12/-');
  PERFORM pg_temp.want('backfill keeps item times', (SELECT min(taken_at) < now() - interval '2 days'
    FROM public.planning_progress_snapshots WHERE block_id = v_blk)::text, 'true');
  PERFORM public.planning_v2_backfill_progress_snapshots();
  PERFORM pg_temp.want('backfill once', pg_temp.vals(v_blk), '5/-,12/-');

  -- 300 snapshots over 200 days -> at most 120 points, the latest last.
  DELETE FROM public.planning_progress_snapshots WHERE block_id = v_blk;
  INSERT INTO public.planning_progress_snapshots (relationship_id, block_id, taken_at, value, total)
  SELECT v_rel, v_blk, now() - (200 - g * 200.0 / 300) * interval '1 day', g, NULL FROM generate_series(1, 300) g;
  PERFORM pg_temp.as_user(v_a);
  v_h := public.get_planning_progress_history(v_blk);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('downsampled', (jsonb_array_length(v_h -> 'points') <= 120)::text, 'true');
  PERFORM pg_temp.want('latest last', v_h -> 'points' -> (jsonb_array_length(v_h -> 'points') - 1) ->> 'value', '300');
  PERFORM pg_temp.want('in time order', (SELECT bool_and(a.at <= b.at)::text FROM
    (SELECT (p ->> 'at')::timestamptz AS at, n FROM jsonb_array_elements(v_h -> 'points') WITH ORDINALITY x(p, n)) a
    JOIN (SELECT (p ->> 'at')::timestamptz AS at, n FROM jsonb_array_elements(v_h -> 'points') WITH ORDINALITY x(p, n)) b
      ON b.n = a.n + 1), 'true');
END $$;

ROLLBACK;
