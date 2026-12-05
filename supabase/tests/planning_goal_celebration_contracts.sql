-- supabase/tests/planning_goal_celebration_contracts.sql
-- Round 5 Task 6 (docs/superpowers/plans/2026-12-05-planning-workspace-round5.md):
-- reaching a goal celebrates for each of you once: the entry object says
-- celebrated_at and whether the reader has seen it; mark_planning_goal_
-- celebration_seen records it per person. Old celebrated goals are marked
-- seen (no replay); the quiet path marks both seen (nothing later); a habit
-- never celebrates. One BEGIN ... ROLLBACK. attune_spec3a only.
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
CREATE FUNCTION pg_temp.seen(p_user uuid, p_entry uuid) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.planning_v2_entry_object(p_entry);
  PERFORM pg_temp.no_user();
  RETURN v ->> 'celebration_seen';
END $$;
CREATE FUNCTION pg_temp.mark(p_user uuid, p_entry uuid) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.as_user(p_user);
  PERFORM public.mark_planning_goal_celebration_seen(p_entry);
  PERFORM pg_temp.no_user();
END $$;
CREATE FUNCTION pg_temp.reach(p_user uuid, p_entry uuid, p_label text) RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE v_blk uuid;
BEGIN
  v_blk := pg_temp.block(pg_temp.rel_of(p_entry), p_entry, p_label, 'progress', '{"mode":"numeric"}');
  UPDATE public.planning_blocks SET target_minor = 10 WHERE id = v_blk;
  PERFORM pg_temp.as_user(p_user);
  PERFORM public.save_planning_rich_item(gen_random_uuid(), v_blk, NULL, '{"amount_minor":10}', NULL);
  PERFORM pg_temp.no_user();
  RETURN v_blk;
END $$;

-- seen_per_person
DO $$
DECLARE v_e uuid := pg_temp.setup('ce1'); v_rel uuid; v_a uuid; v_b uuid;
BEGIN
  v_rel := pg_temp.rel_of(v_e); v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  PERFORM pg_temp.want('nothing yet', pg_temp.seen(v_a, v_e), 'false');
  PERFORM pg_temp.mark(v_a, v_e);
  PERFORM pg_temp.want('marking an uncelebrated goal writes nothing',
    (SELECT count(*)::text FROM public.planning_goal_celebration_seen WHERE entry_id = v_e), '0');
  PERFORM pg_temp.reach(v_a, v_e, 'ce1 goal');
  PERFORM pg_temp.want('celebrated', (SELECT (celebrated_at IS NOT NULL)::text FROM public.planning_entries WHERE id = v_e), 'true');
  PERFORM pg_temp.want('entry object has celebrated_at', ((SELECT public.planning_v2_entry_object(v_e)) ->> 'celebrated_at' IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('A unseen', pg_temp.seen(v_a, v_e), 'false');
  PERFORM pg_temp.want('B unseen', pg_temp.seen(v_b, v_e), 'false');
  PERFORM pg_temp.mark(v_a, v_e);
  PERFORM pg_temp.want('A seen', pg_temp.seen(v_a, v_e), 'true');
  PERFORM pg_temp.want('B still unseen', pg_temp.seen(v_b, v_e), 'false');
  PERFORM pg_temp.mark(v_b, v_e);
  PERFORM pg_temp.mark(v_b, v_e);
  PERFORM pg_temp.want('B seen', pg_temp.seen(v_b, v_e), 'true');
  PERFORM pg_temp.want('two rows', (SELECT count(*)::text FROM public.planning_goal_celebration_seen WHERE entry_id = v_e), '2');
  PERFORM pg_temp.as_user(pg_temp.id('nobody'));
  PERFORM pg_temp.want('outsider refused', (pg_temp.err(format(
    $q$SELECT public.mark_planning_goal_celebration_seen(%L)$q$, v_e)) <> '')::text, 'true');
  PERFORM pg_temp.no_user();
END $$;

-- backfill_marks_old_goals_seen
DO $$
DECLARE v_e uuid := pg_temp.setup('ce2'); v_rel uuid;
BEGIN
  v_rel := pg_temp.rel_of(v_e);
  UPDATE public.planning_entries SET celebrated_at = now() - interval '30 days' WHERE id = v_e;
  PERFORM public.planning_v2_backfill_celebration_seen();
  PERFORM pg_temp.want('old: A seen', pg_temp.seen(pg_temp.a(v_rel), v_e), 'true');
  PERFORM pg_temp.want('old: B seen', pg_temp.seen(pg_temp.b(v_rel), v_e), 'true');
END $$;

-- quiet_marks_both_seen
DO $$
DECLARE v_e uuid := pg_temp.setup('ce3'); v_rel uuid; v_a uuid; v_b uuid;
BEGIN
  v_rel := pg_temp.rel_of(v_e); v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  INSERT INTO public.quiet_states (user_id, kind, started_at, until) VALUES (v_b, 'hard_time', now(), now() + interval '7 days');
  PERFORM pg_temp.reach(v_a, v_e, 'ce3 goal');
  PERFORM pg_temp.want('quiet: celebrated', (SELECT (celebrated_at IS NOT NULL)::text FROM public.planning_entries WHERE id = v_e), 'true');
  PERFORM pg_temp.want('quiet: no notice', (SELECT count(*)::text FROM public.messages
    WHERE relationship_id = v_rel AND content LIKE '%Goal reached%'), '0');
  PERFORM pg_temp.want('quiet: A seen', pg_temp.seen(v_a, v_e), 'true');
  PERFORM pg_temp.want('quiet: B seen', pg_temp.seen(v_b, v_e), 'true');
END $$;

-- habit_never_celebrates
DO $$
DECLARE v_e uuid := pg_temp.setup('ce4'); v_rel uuid; v_blk uuid;
BEGIN
  v_rel := pg_temp.rel_of(v_e);
  v_blk := pg_temp.block(v_rel, v_e, 'ce4 habit', 'progress', '{"mode":"habit"}');
  UPDATE public.planning_blocks SET target_minor = 1 WHERE id = v_blk;
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM public.save_planning_rich_item(gen_random_uuid(), v_blk, NULL, '{}', NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('habit: not celebrated', ((SELECT public.planning_v2_entry_object(v_e)) ->> 'celebrated_at')::text, NULL);
  PERFORM pg_temp.want('habit: unseen', pg_temp.seen(pg_temp.a(v_rel), v_e), 'false');
  PERFORM pg_temp.want('rpc for authenticated',
    has_function_privilege('authenticated', 'public.mark_planning_goal_celebration_seen(uuid)', 'execute')::text, 'true');
  PERFORM pg_temp.want('rpc not anon',
    has_function_privilege('anon', 'public.mark_planning_goal_celebration_seen(uuid)', 'execute')::text, 'false');
  PERFORM pg_temp.want('backfill internal',
    has_function_privilege('authenticated', 'public.planning_v2_backfill_celebration_seen()', 'execute')::text, 'false');
END $$;

ROLLBACK;
