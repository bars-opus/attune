-- supabase/tests/planning_activity_push_contracts.sql
-- Round 1 Task 6 (20261205100500_planning_activity_push): a partner's
-- adds / edits / deletes in a plan become one quiet digest push once the
-- burst settles (10 minutes), at most one per plan per 3 hours, never for
-- ticks, never to the actor, never for a muted plan. Copy names a starter
-- plan by its starter name, any other plan as "a plan". One BEGIN ...
-- ROLLBACK. attune_spec3a only, after 20261205100510.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.run(p_after interval) RETURNS int LANGUAGE sql AS $$
  SELECT public.planning_enqueue_activity(now() + p_after) $$;
CREATE FUNCTION pg_temp.pushes(p_user uuid) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(string_agg(metadata ->> 'body', ' | ' ORDER BY created_at, source_key), '')
  FROM public.scheduled_notifications
  WHERE user_id = p_user AND source_key LIKE 'planning_activity:%' $$;
CREATE FUNCTION pg_temp.events(p_entry uuid) RETURNS int LANGUAGE sql AS $$
  SELECT count(*)::int FROM public.planning_activity_events WHERE entry_id = p_entry $$;
-- An item added by a person, as the app would (the trigger reads auth.uid()).
CREATE FUNCTION pg_temp.add(p_user uuid, p_rel uuid, p_block uuid, p_label text) RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE v uuid;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := pg_temp.item(p_rel, p_block, p_label, p_user);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;

-- A burst of adds; settling; the 3-hour gap; the actor; the copy.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('g1');
  v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_it uuid; v_n jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (v_a, v_b);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'g1 cat', 'groceries'), 'g1 weekly shop');
  v_blk := pg_temp.block(v_rel, v_e, 'g1 list');
  DELETE FROM public.planning_activity_events WHERE entry_id = v_e;   -- the block itself

  v_it := pg_temp.add(v_a, v_rel, v_blk, 'g1 milk');
  PERFORM pg_temp.add(v_a, v_rel, v_blk, 'g1 eggs');
  PERFORM pg_temp.add(v_a, v_rel, v_blk, 'g1 bread');
  PERFORM pg_temp.want('three add events', pg_temp.events(v_e)::text, '3');

  PERFORM pg_temp.run(interval '5 minutes');
  PERFORM pg_temp.want('5 minutes old: held', pg_temp.pushes(v_b), '');
  PERFORM pg_temp.run(interval '11 minutes');
  PERFORM pg_temp.want('settled: one push', pg_temp.pushes(v_b), 'Ama added 3 things to Groceries.');
  PERFORM pg_temp.want('actor never told', pg_temp.pushes(v_a), '');
  SELECT metadata INTO v_n FROM public.scheduled_notifications
   WHERE user_id = v_b AND source_key LIKE 'planning_activity:%';
  PERFORM pg_temp.want('title', v_n ->> 'title', 'Planning');
  PERFORM pg_temp.want('type', v_n ->> 'type', 'planning_entry');
  PERFORM pg_temp.want('entry', v_n ->> 'entry_id', v_e::text);
  PERFORM pg_temp.want('all marked sent',
    (SELECT count(*)::text FROM public.planning_activity_events WHERE entry_id = v_e AND sent_at IS NULL), '0');
  PERFORM pg_temp.run(interval '12 minutes');
  PERFORM pg_temp.want('nothing new: nothing', pg_temp.pushes(v_b), 'Ama added 3 things to Groceries.');

  -- ticks_never_digest: five ticks, no event, no push.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.set_planning_block_item_checked(v_it, true, gen_random_uuid());
  PERFORM public.set_planning_block_item_checked(v_it, false, gen_random_uuid());
  PERFORM public.set_planning_block_item_checked(v_it, true, gen_random_uuid());
  PERFORM public.set_planning_block_item_checked(v_it, false, gen_random_uuid());
  PERFORM public.set_planning_block_item_checked(v_it, true, gen_random_uuid());
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('ticks_never_digest',
    (SELECT count(*)::text FROM public.planning_activity_events WHERE entry_id = v_e AND sent_at IS NULL), '0');

  -- A second burst within 3 hours is held, then sent after 3 hours.
  PERFORM pg_temp.add(v_a, v_rel, v_blk, 'g1 rice');
  PERFORM pg_temp.run(interval '30 minutes');
  PERFORM pg_temp.want('within 3 hours: held', pg_temp.pushes(v_b), 'Ama added 3 things to Groceries.');
  PERFORM pg_temp.run(interval '3 hours 12 minutes');
  PERFORM pg_temp.want('after 3 hours: sent', pg_temp.pushes(v_b),
    'Ama added 3 things to Groceries. | Ama added 1 thing to Groceries.');
END $$;

-- An edit-only burst; Kofi's own edit tells Ama, not Kofi.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('g2');
  v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_it uuid;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (v_a, v_b);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'g2 cat', 'groceries'), 'g2 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'g2 list');
  v_it := pg_temp.item(v_rel, v_blk, 'g2 milk', v_a);
  DELETE FROM public.planning_activity_events WHERE entry_id = v_e;
  -- Kofi adds a note (and a version-only bump is no event).
  PERFORM pg_temp.upd(v_b, v_it, '{"notes":"the oat one"}');
  UPDATE public.planning_block_items SET version = version + 1 WHERE id = v_it;
  PERFORM pg_temp.want('one edit event', pg_temp.events(v_e)::text, '1');
  PERFORM pg_temp.run(interval '11 minutes');
  PERFORM pg_temp.want('edit-only copy', pg_temp.pushes(v_a), 'Kofi made changes to Groceries.');
  PERFORM pg_temp.want('Kofi not told', pg_temp.pushes(v_b), '');
END $$;

-- Muted: nothing sent, events marked sent, unmuting does not flood.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('g3');
  v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (v_a, v_b);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'g3 cat', 'groceries'), 'g3 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'g3 list');
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.set_planning_activity_muted(v_e, true);
  v := public.get_planning_entry(v_e);
  PERFORM pg_temp.want('entry says muted', v ->> 'activity_muted', 'true');
  PERFORM pg_temp.as_user(v_a);
  v := public.get_planning_entry(v_e);
  PERFORM pg_temp.want('not muted for Ama', v ->> 'activity_muted', 'false');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.add(v_a, v_rel, v_blk, 'g3 a');
  PERFORM pg_temp.add(v_a, v_rel, v_blk, 'g3 b');
  PERFORM pg_temp.run(interval '11 minutes');
  PERFORM pg_temp.want('muted: nothing', pg_temp.pushes(v_b), '');
  PERFORM pg_temp.want('muted: marked sent',
    (SELECT count(*)::text FROM public.planning_activity_events WHERE entry_id = v_e AND sent_at IS NULL), '0');
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.set_planning_activity_muted(v_e, false);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.run(interval '12 minutes');
  PERFORM pg_temp.want('unmuted: no flood', pg_temp.pushes(v_b), '');

  -- A stranger cannot mute.
  PERFORM pg_temp.as_user(pg_temp.a(pg_temp.couple('g3-o')));
  PERFORM pg_temp.want('stranger mute',
    pg_temp.err(format('SELECT public.set_planning_activity_muted(%L, true)', v_e)), 'planning:not_found');
  PERFORM pg_temp.no_user();
END $$;

-- custom_title_not_in_push; deletes and blocks are activity too.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('g4');
  v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_it uuid; v_n jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (v_a, v_b);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'g4 Our secret things'), 'Surprise party for Kofi');
  v_blk := pg_temp.block(v_rel, v_e, 'g4 list');
  v_it := pg_temp.item(v_rel, v_blk, 'g4 cake', v_a);
  DELETE FROM public.planning_activity_events WHERE entry_id = v_e;
  PERFORM pg_temp.as_user(v_a);
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = v_it;
  INSERT INTO public.planning_blocks (id, relationship_id, entry_id, block_type, sort_key, payload)
  VALUES (pg_temp.id('g4 note'), v_rel, v_e, 'text', 'n', '{}');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('delete + block add events',
    (SELECT string_agg(kind, ',' ORDER BY id) FROM public.planning_activity_events WHERE entry_id = v_e), 'delete,add');
  PERFORM pg_temp.run(interval '11 minutes');
  PERFORM pg_temp.want('custom plan copy', pg_temp.pushes(v_b), 'Ama added 1 thing to a plan.');
  SELECT metadata INTO v_n FROM public.scheduled_notifications
   WHERE user_id = v_b AND source_key LIKE 'planning_activity:%';
  PERFORM pg_temp.want('custom_title_not_in_push',
    (v_n::text LIKE '%Surprise%' OR v_n::text LIKE '%secret%' OR v_n::text LIKE '%cake%')::text, 'false');

  -- An add undone before it was sent cancels out; so does an undone delete.
  DELETE FROM public.planning_activity_events WHERE entry_id = v_e;
  v_it := pg_temp.add(v_a, v_rel, v_blk, 'g4 oops');
  PERFORM pg_temp.as_user(v_a);
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = v_it;
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('add + delete: nothing', pg_temp.events(v_e)::text, '0');
  v_it := pg_temp.item(v_rel, v_blk, 'g4 keep', v_a);
  PERFORM pg_temp.as_user(v_a);
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = v_it;
  UPDATE public.planning_block_items SET deleted_at = NULL WHERE id = v_it;
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('delete + undo: nothing', pg_temp.events(v_e)::text, '0');
  -- Giving it to Kofi pushes already ("gave you something to do"): no event.
  PERFORM pg_temp.upd(v_a, v_it, '{}', v_b, false);
  PERFORM pg_temp.want('assign to partner: no event', pg_temp.events(v_e)::text, '0');
  -- Taking it herself is news.
  PERFORM pg_temp.upd(v_a, v_it, '{}', v_a, false);
  PERFORM pg_temp.want('take it myself: edit', pg_temp.events(v_e)::text, '1');

  -- Writes with no signed-in person (jobs, migrations) are not activity.
  DELETE FROM public.planning_activity_events WHERE entry_id = v_e;
  PERFORM pg_temp.item(v_rel, v_blk, 'g4 system');
  PERFORM pg_temp.want('no actor: no event', pg_temp.events(v_e)::text, '0');
END $$;

-- Grants.
DO $$
BEGIN
  PERFORM pg_temp.want('mute grant',
    has_function_privilege('authenticated', 'public.set_planning_activity_muted(uuid,boolean)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('mute anon',
    has_function_privilege('anon', 'public.set_planning_activity_muted(uuid,boolean)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('job not for clients',
    has_function_privilege('authenticated', 'public.planning_enqueue_activity(timestamptz)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('events closed',
    has_table_privilege('authenticated', 'public.planning_activity_events', 'SELECT')::text, 'false');
  PERFORM pg_temp.want('mutes closed',
    has_table_privilege('authenticated', 'public.planning_activity_mutes', 'SELECT')::text, 'false');
  PERFORM pg_temp.want('cron', (SELECT count(*)::text FROM cron.job WHERE jobname = 'planning_activity'), '1');
END $$;

\echo 'planning_activity_push_contracts: PASS'
ROLLBACK;
