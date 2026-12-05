-- supabase/tests/planning_goal_checkins_contracts.sql
-- Round 5 Task 5 (docs/superpowers/plans/2026-12-05-planning-workspace-round5.md):
-- the weekly "How's it going?" check-in: off by default (payload.checkin),
-- one line + a feeling, one per person per goal per local week (editable
-- that week), kept as the goal's story for both; no push, no activity, no
-- counts. Your own check-ins are in Download my data.
-- One BEGIN ... ROLLBACK. attune_spec3a only.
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
CREATE FUNCTION pg_temp.checkin(p_user uuid, p_blk uuid, p_line text, p_feeling text) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_h text; v_m text;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  PERFORM public.save_planning_goal_checkin(p_blk, p_line, p_feeling);
  PERFORM pg_temp.no_user();
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_h = PG_EXCEPTION_HINT, v_m = MESSAGE_TEXT;
  PERFORM pg_temp.no_user();
  RETURN v_m || ' ' || coalesce(v_h, '');
END $$;
CREATE FUNCTION pg_temp.del(p_user uuid, p_id uuid) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_m text;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  PERFORM public.delete_planning_goal_checkin(p_id);
  PERFORM pg_temp.no_user();
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_m = MESSAGE_TEXT;
  PERFORM pg_temp.no_user();
  RETURN v_m;
END $$;
CREATE FUNCTION pg_temp.obj(p_user uuid, p_blk uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.planning_v2_block_object(p_blk);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;

DO $$
DECLARE v_e uuid := pg_temp.setup('gc1'); v_rel uuid; v_a uuid; v_b uuid; v_blk uuid; v_o jsonb; v_id uuid;
        v_ev int; v_sn int;
BEGIN
  v_rel := pg_temp.rel_of(v_e); v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_blk := pg_temp.block(v_rel, v_e, 'gc1 goal', 'progress', '{"mode":"numeric"}');
  v_ev := (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel);
  v_sn := (SELECT count(*) FROM public.scheduled_notifications WHERE user_id IN (v_a, v_b));

  PERFORM pg_temp.want('off by default', pg_temp.checkin(v_a, v_blk, 'Going well', 'good'),
    'planning:invalid_input {"field": "checkin"}');
  UPDATE public.planning_blocks SET payload = payload || '{"checkin":true}' WHERE id = v_blk;
  PERFORM pg_temp.want('A saves', pg_temp.checkin(v_a, v_blk, '  Cooked 3 times, felt good ', 'good'), '');
  PERFORM pg_temp.want('A edits in the week', pg_temp.checkin(v_a, v_blk, 'Cooked 4 times', 'great'), '');
  PERFORM pg_temp.want('one row for A', (SELECT count(*)::text FROM public.planning_goal_checkins WHERE user_id = v_a), '1');
  PERFORM pg_temp.want('edited line', (SELECT line FROM public.planning_goal_checkins WHERE user_id = v_a), 'Cooked 4 times');
  PERFORM pg_temp.want('B saves', pg_temp.checkin(v_b, v_blk, 'Hard week', 'hard'), '');
  PERFORM pg_temp.want('week start is the local Monday', (SELECT week_start::text FROM public.planning_goal_checkins WHERE user_id = v_a),
    public.planning_v2_week_start(public.planning_v2_local_today(v_a))::text);

  PERFORM pg_temp.want('newline refused', pg_temp.checkin(v_a, v_blk, E'two\nlines', 'good'), 'planning:invalid_input {"field": "line"}');
  PERFORM pg_temp.want('141 refused', pg_temp.checkin(v_a, v_blk, repeat('x', 141), 'good'), 'planning:invalid_input {"field": "line"}');
  PERFORM pg_temp.want('blank refused', pg_temp.checkin(v_a, v_blk, '   ', 'good'), 'planning:invalid_input {"field": "line"}');
  PERFORM pg_temp.want('feeling meh refused', pg_temp.checkin(v_a, v_blk, 'ok', 'meh'), 'planning:invalid_input {"field": "feeling"}');

  v_o := pg_temp.obj(v_a, v_blk);
  PERFORM pg_temp.want('story has both', jsonb_array_length(v_o -> 'checkins')::text, '2');
  PERFORM pg_temp.want('mine this week', v_o ->> 'checkin_mine_this_week',
    (SELECT id::text FROM public.planning_goal_checkins WHERE user_id = v_a));
  PERFORM pg_temp.want('checkin keys', (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v_o -> 'checkins' -> 0) k),
    'created_at,feeling,id,line,updated_at,user_id,week_start');
  -- story_has_no_counts
  PERFORM pg_temp.want('progress block top-level keys', (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v_o) k
    WHERE k LIKE '%checkin%' OR k LIKE '%streak%' OR k LIKE '%count%'), 'checkin_mine_this_week,checkins');

  -- Next week: A's row moves back a week.
  UPDATE public.planning_goal_checkins SET week_start = week_start - 7 WHERE user_id = v_a;
  v_o := pg_temp.obj(v_a, v_blk);
  PERFORM pg_temp.want('new week: none of mine', v_o ->> 'checkin_mine_this_week', NULL);
  PERFORM pg_temp.want('new week save', pg_temp.checkin(v_a, v_blk, 'Back on it', 'okay'), '');
  PERFORM pg_temp.want('two rows for A', (SELECT count(*)::text FROM public.planning_goal_checkins WHERE user_id = v_a), '2');
  PERFORM pg_temp.want('newest first', pg_temp.obj(v_a, v_blk) -> 'checkins' -> 2 ->> 'line', 'Cooked 4 times');

  SELECT id INTO v_id FROM public.planning_goal_checkins WHERE user_id = v_a AND line = 'Back on it';
  PERFORM pg_temp.want('B cannot delete A''s', pg_temp.del(v_b, v_id), 'planning:not_found');
  PERFORM pg_temp.want('A deletes own', pg_temp.del(v_a, v_id), '');

  -- Export: A's own only.
  PERFORM pg_temp.want('export: A has 1', jsonb_array_length(public.export_bundle(v_a, ARRAY[v_rel]) -> 'personal' -> 'planning_checkins')::text, '1');
  PERFORM pg_temp.want('export: A''s line', public.export_bundle(v_a, ARRAY[v_rel]) -> 'personal' -> 'planning_checkins' -> 0 ->> 'line', 'Cooked 4 times');
  PERFORM pg_temp.want('export: B has 1', jsonb_array_length(public.export_bundle(v_b, ARRAY[v_rel]) -> 'personal' -> 'planning_checkins')::text, '1');

  -- Turned off again: the story stays, saving is refused.
  UPDATE public.planning_blocks SET payload = payload - 'checkin' WHERE id = v_blk;
  PERFORM pg_temp.want('off: story kept', jsonb_array_length(pg_temp.obj(v_a, v_blk) -> 'checkins')::text, '2');
  PERFORM pg_temp.want('off: save refused', pg_temp.checkin(v_b, v_blk, 'x', 'good'), 'planning:invalid_input {"field": "checkin"}');

  PERFORM pg_temp.want('no activity', (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel)::text, v_ev::text);
  PERFORM pg_temp.want('no push', (SELECT count(*) FROM public.scheduled_notifications WHERE user_id IN (v_a, v_b))::text, v_sn::text);

  -- Outsider; cascade on delete.
  PERFORM pg_temp.as_user(pg_temp.id('nobody'));
  PERFORM pg_temp.want('outsider refused', (pg_temp.err(format(
    $q$SELECT public.save_planning_goal_checkin(%L, 'x', 'good')$q$, v_blk)) <> '')::text, 'true');
  PERFORM pg_temp.no_user();
  DELETE FROM public.planning_blocks WHERE id = v_blk;
  PERFORM pg_temp.want('cascade', (SELECT count(*)::text FROM public.planning_goal_checkins WHERE block_id = v_blk), '0');
END $$;

-- A template's goal refuses; a non-progress block has no story keys.
DO $$
DECLARE v_e uuid := pg_temp.setup('gc2'); v_rel uuid; v_tpl uuid; v_blk uuid;
BEGIN
  v_rel := pg_temp.rel_of(v_e);
  UPDATE public.planning_entries SET is_template = true WHERE id = v_e;
  v_blk := pg_temp.block(v_rel, v_e, 'gc2 goal', 'progress', '{"mode":"numeric","checkin":true}');
  PERFORM pg_temp.want('template refused', pg_temp.checkin(pg_temp.a(v_rel), v_blk, 'x', 'good'),
    'planning:invalid_input {"field": "checkin"}');
  PERFORM pg_temp.want('checklist has no story keys',
    (pg_temp.obj(pg_temp.a(v_rel), pg_temp.block(v_rel, v_e, 'gc2 list')) ? 'checkins')::text, 'false');
  PERFORM pg_temp.want('save rpc for authenticated',
    has_function_privilege('authenticated', 'public.save_planning_goal_checkin(uuid, text, text)', 'execute')::text, 'true');
  PERFORM pg_temp.want('save rpc not anon',
    has_function_privilege('anon', 'public.save_planning_goal_checkin(uuid, text, text)', 'execute')::text, 'false');
  PERFORM pg_temp.want('delete rpc not anon',
    has_function_privilege('anon', 'public.delete_planning_goal_checkin(uuid)', 'execute')::text, 'false');
END $$;

ROLLBACK;
