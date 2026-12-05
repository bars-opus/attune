-- supabase/tests/planning_habit_marks_contracts.sql
-- Round 5 Task 2 (docs/superpowers/plans/2026-12-05-planning-workspace-round5.md):
-- a habit mark is a progress item made by save_planning_rich_item with
-- {day?, label?}: one per day for the couple, back-dated up to 6 days, never
-- forward. A habit never reaches (no celebration). Contributions and marks
-- record no activity (they are ticks in spirit). Progress blocks hold 5,000
-- contributions and the block object embeds the newest 60.
-- (The habit nudge exclusion is G8 in planning_reminders_job_contracts.sql.)
-- One BEGIN ... ROLLBACK. attune_spec3a only.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.setup(p text, p_seed text DEFAULT 'goals') RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE v_rel uuid := pg_temp.couple(p);
BEGIN
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (pg_temp.a(v_rel), pg_temp.b(v_rel));
  RETURN pg_temp.entry(v_rel, pg_temp.cat(v_rel, p || ' cat', p_seed), p || ' plan');
END $$;
CREATE FUNCTION pg_temp.rel_of(p_entry uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT relationship_id FROM public.planning_entries WHERE id = p_entry $$;
-- save_planning_rich_item (create) as p_user; '' or the error + hint.
CREATE FUNCTION pg_temp.save(p_user uuid, p_blk uuid, p_label text, p_fields jsonb) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_h text; v_m text;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  PERFORM public.save_planning_rich_item(pg_temp.id(p_label), p_blk, NULL, p_fields, NULL);
  PERFORM pg_temp.no_user();
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_h = PG_EXCEPTION_HINT, v_m = MESSAGE_TEXT;
  PERFORM pg_temp.no_user();
  RETURN v_m || ' ' || coalesce(v_h, '');
END $$;
CREATE FUNCTION pg_temp.today(p_user uuid) RETURNS date LANGUAGE sql AS $$
  SELECT public.planning_v2_local_today(p_user) $$;
CREATE FUNCTION pg_temp.events(p_entry uuid) RETURNS int LANGUAGE sql AS $$
  SELECT count(*)::int FROM public.planning_activity_events WHERE entry_id = p_entry $$;

DO $$
DECLARE v_e uuid := pg_temp.setup('hm1'); v_rel uuid; v_a uuid; v_b uuid; v_blk uuid; v_t date; v_r text;
        v_row public.planning_block_items;
BEGIN
  v_rel := pg_temp.rel_of(v_e); v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_blk := pg_temp.block(v_rel, v_e, 'hm1 habit', 'progress', '{"mode":"habit"}');
  UPDATE public.planning_blocks SET target_minor = 1 WHERE id = v_blk;
  v_t := pg_temp.today(v_a);

  PERFORM pg_temp.want('mark today', pg_temp.save(v_a, v_blk, 'hm1 m1', '{}'), '');
  SELECT * INTO v_row FROM public.planning_block_items WHERE id = pg_temp.id('hm1 m1');
  PERFORM pg_temp.want('counts_for = local today', v_row.counts_for::text, v_t::text);
  PERFORM pg_temp.want('amount 1', v_row.amount_minor::text, '1');
  PERFORM pg_temp.want('created_by A', v_row.created_by::text, v_a::text);
  PERFORM pg_temp.want('item object carries counts_for', public.planning_v2_item_object(v_row.id) ->> 'counts_for', v_t::text);

  -- one_mark_per_day
  v_r := pg_temp.save(v_b, v_blk, 'hm1 m2', '{}');
  PERFORM pg_temp.want('same day taken', split_part(v_r, ' ', 1), 'planning:invalid_input');
  PERFORM pg_temp.want('taken reason', (substr(v_r, position(' ' in v_r) + 1)::jsonb) ->> 'reason', 'taken');
  PERFORM pg_temp.want('taken by A', (substr(v_r, position(' ' in v_r) + 1)::jsonb) ->> 'by', v_a::text);
  PERFORM pg_temp.want('taken field', (substr(v_r, position(' ' in v_r) + 1)::jsonb) ->> 'field', 'day');
  PERFORM pg_temp.want('yesterday ok', pg_temp.save(v_b, v_blk, 'hm1 m3',
    jsonb_build_object('day', (v_t - 1)::text, 'label', 'Jollof')), '');

  -- day_window
  PERFORM pg_temp.want('tomorrow refused', pg_temp.save(v_b, v_blk, 'hm1 m4',
    jsonb_build_object('day', (v_t + 1)::text)), 'planning:invalid_input {"field": "day"}');
  PERFORM pg_temp.want('7 days back refused', pg_temp.save(v_b, v_blk, 'hm1 m5',
    jsonb_build_object('day', (v_t - 7)::text)), 'planning:invalid_input {"field": "day"}');
  PERFORM pg_temp.want('6 days back ok', pg_temp.save(v_b, v_blk, 'hm1 m6',
    jsonb_build_object('day', (v_t - 6)::text)), '');
  PERFORM pg_temp.want('bad date refused', pg_temp.save(v_b, v_blk, 'hm1 m7',
    '{"day":"2026-02-30"}'), 'planning:invalid_input {"field": "day"}');
  PERFORM pg_temp.want('amount 2 refused', pg_temp.save(v_b, v_blk, 'hm1 m8',
    jsonb_build_object('day', (v_t - 2)::text, 'amount_minor', 2)), 'planning:invalid_input {"field": "amount_minor"}');
  PERFORM pg_temp.want('amount 1 ok (older app)', pg_temp.save(v_b, v_blk, 'hm1 m9',
    jsonb_build_object('day', (v_t - 2)::text, 'amount_minor', 1)), '');

  -- deleted_mark_frees_the_day
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.delete_planning_block_item(pg_temp.id('hm1 m1'));
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('freed day', pg_temp.save(v_b, v_blk, 'hm1 m10', '{}'), '');

  -- habit_never_celebrates (target 1, marked)
  PERFORM pg_temp.want('habit never celebrates',
    (SELECT celebrated_at IS NULL FROM public.planning_entries WHERE id = v_e)::text, 'true');
  PERFORM pg_temp.want('no goal notice', (SELECT count(*) FROM public.messages
    WHERE relationship_id = v_rel AND content LIKE '%Goal reached%')::text, '0');
  -- Marks record no activity.
  PERFORM pg_temp.want('marks: no activity', pg_temp.events(v_e)::text, '0');
END $$;

-- Numeric contributions: unchanged, still celebrate, no activity; a checklist add still records.
DO $$
DECLARE v_e uuid := pg_temp.setup('hm2'); v_rel uuid; v_a uuid; v_blk uuid; v_list uuid;
BEGIN
  v_rel := pg_temp.rel_of(v_e); v_a := pg_temp.a(v_rel);
  v_blk := pg_temp.block(v_rel, v_e, 'hm2 save', 'progress', '{"mode":"numeric","unit":"money"}');
  UPDATE public.planning_blocks SET target_minor = 100 WHERE id = v_blk;
  PERFORM pg_temp.want('contribution saves', pg_temp.save(v_a, v_blk, 'hm2 c1', '{"amount_minor":50}'), '');
  PERFORM pg_temp.want('no counts_for on numeric',
    (SELECT counts_for IS NULL FROM public.planning_block_items WHERE id = pg_temp.id('hm2 c1'))::text, 'true');
  PERFORM pg_temp.want('day refused on numeric', pg_temp.save(v_a, v_blk, 'hm2 c2', '{"amount_minor":5,"day":"2026-12-01"}'),
    'planning:invalid_input {"field": "amount_minor"}');
  PERFORM pg_temp.want('reach', pg_temp.save(v_a, v_blk, 'hm2 c3', '{"amount_minor":50}'), '');
  PERFORM pg_temp.want('numeric still celebrates',
    (SELECT celebrated_at IS NOT NULL FROM public.planning_entries WHERE id = v_e)::text, 'true');
  PERFORM pg_temp.want('contributions: no activity', pg_temp.events(v_e)::text, '0');
  v_list := pg_temp.block(v_rel, v_e, 'hm2 list');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block_item(pg_temp.id('hm2 step'), v_list, 'a step', NULL, NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('checklist add still records', (pg_temp.events(v_e) > 0)::text, 'true');
END $$;

-- Limits and the embedded newest 60.
DO $$
DECLARE v_e uuid := pg_temp.setup('hm3', NULL); v_rel uuid; v_a uuid; v_blk uuid; v_small uuid; v_o jsonb;
BEGIN
  v_rel := pg_temp.rel_of(v_e); v_a := pg_temp.a(v_rel);
  v_blk := pg_temp.block(v_rel, v_e, 'hm3 count', 'progress', '{"mode":"numeric","unit":"count"}');
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, created_by, amount_minor, created_at)
  SELECT gen_random_uuid(), v_rel, v_blk, 'k' || lpad(g::text, 4, '0'), v_a, 1, now() - (600 - g) * interval '1 minute'
  FROM generate_series(1, 500) g;
  PERFORM pg_temp.want('501st contribution saves', pg_temp.save(v_a, v_blk, 'hm3 c501', '{"amount_minor":1}'), '');
  PERFORM pg_temp.want('limits contributions', public.planning_limits() ->> 'contributions', '5000');
  v_o := public.planning_v2_block_object(v_blk);
  PERFORM pg_temp.want('60 embedded', jsonb_array_length(v_o -> 'items')::text, '60');
  PERFORM pg_temp.want('items_more', v_o ->> 'items_more', 'true');
  PERFORM pg_temp.want('newest included', ((v_o -> 'items') @> jsonb_build_array(jsonb_build_object('id', pg_temp.id('hm3 c501'))))::text, 'true');
  PERFORM pg_temp.want('oldest excluded', ((v_o -> 'items') @> jsonb_build_array(jsonb_build_object('sort_key', 'k0001')))::text, 'false');
  v_small := pg_temp.block(v_rel, v_e, 'hm3 small', 'progress', '{"mode":"numeric"}');
  PERFORM pg_temp.save(v_a, v_small, 'hm3 s1', '{"amount_minor":3}');
  v_o := public.planning_v2_block_object(v_small);
  PERFORM pg_temp.want('small: all items', jsonb_array_length(v_o -> 'items')::text, '1');
  PERFORM pg_temp.want('small: items_more false', v_o ->> 'items_more', 'false');
  v_small := pg_temp.block(v_rel, v_e, 'hm3 list');
  PERFORM pg_temp.want('checklist has no items_more',
    (public.planning_v2_block_object(v_small) ? 'items_more')::text, 'false');
END $$;

-- Final review M3: Undo of a removed mark onto a day the partner has
-- counted since says "taken" (who and when), not a raw unique violation.
CREATE FUNCTION pg_temp.restore(p_user uuid, p_id uuid) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_h text; v_m text;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  PERFORM public.restore_planning_block_item(p_id);
  PERFORM pg_temp.no_user();
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_h = PG_EXCEPTION_HINT, v_m = MESSAGE_TEXT;
  PERFORM pg_temp.no_user();
  RETURN v_m || ' ' || coalesce(v_h, '');
END $$;

DO $$
DECLARE v_e uuid := pg_temp.setup('hm_undo'); v_rel uuid; v_a uuid; v_b uuid; v_blk uuid; v_mine uuid; v_r text;
BEGIN
  v_rel := pg_temp.rel_of(v_e); v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_blk := pg_temp.block(v_rel, v_e, 'hm_undo habit', 'progress', '{"mode":"habit"}');
  PERFORM pg_temp.want('A marks today', pg_temp.save(v_a, v_blk, 'hm_undo a', '{}'), '');
  v_mine := pg_temp.id('hm_undo a');
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = v_mine;
  PERFORM pg_temp.want('B marks today', pg_temp.save(v_b, v_blk, 'hm_undo b', '{}'), '');
  v_r := pg_temp.restore(v_a, v_mine);
  PERFORM pg_temp.want('undo onto a taken day: taken', split_part(v_r, ' ', 1), 'planning:invalid_input');
  PERFORM pg_temp.want('reason taken', (substr(v_r, position('{' in v_r))::jsonb) ->> 'reason', 'taken');
  PERFORM pg_temp.want('by B', (substr(v_r, position('{' in v_r))::jsonb) ->> 'by', v_b::text);
  PERFORM pg_temp.want('field day', (substr(v_r, position('{' in v_r))::jsonb) ->> 'field', 'day');
  PERFORM pg_temp.want('still deleted', (SELECT (deleted_at IS NOT NULL)::text FROM public.planning_block_items WHERE id = v_mine), 'true');
  -- With the day free again, Undo works.
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = pg_temp.id('hm_undo b');
  PERFORM pg_temp.want('undo onto a free day', pg_temp.restore(v_a, v_mine), '');
END $$;

ROLLBACK;
