-- supabase/tests/planning_reminders_v2_contracts.sql
-- Round 1 Task 5 (20261205100400_planning_reminders_v2): per-item
-- reminders. 'default' keeps the grouped morning push; 'day_of' /
-- 'day_before' at a chosen time (grouped per person per 15-minute tick);
-- 'none' never; one overdue follow-up the next morning; snooze; once per
-- occurrence (ledger period = the due date). Accra (UTC+0) throughout.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 20261205100410.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.run(p_now timestamptz) RETURNS int LANGUAGE sql AS $$
  SELECT public.planning_enqueue_reminders(p_now) $$;
-- The to-do reminder bodies a person has, oldest first.
CREATE FUNCTION pg_temp.bodies(p_user uuid) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(string_agg(metadata ->> 'body', ' | ' ORDER BY created_at, source_key), '')
  FROM public.scheduled_notifications
  WHERE user_id = p_user AND source_key LIKE 'planning_todo%' $$;
CREATE FUNCTION pg_temp.clear(p_rel uuid) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  DELETE FROM public.scheduled_notifications
   WHERE user_id IN (pg_temp.a(p_rel), pg_temp.b(p_rel)) AND source_key LIKE 'planning_%';
  DELETE FROM public.planning_reminder_log WHERE user_id IN (pg_temp.a(p_rel), pg_temp.b(p_rel));
  DELETE FROM public.planning_block_items WHERE relationship_id = p_rel;
END $$;
-- A couple in Accra with a list; returns the list block.
CREATE FUNCTION pg_temp.setup(p text) RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE v_rel uuid := pg_temp.couple(p); v_e uuid;
BEGIN
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (pg_temp.a(v_rel), pg_temp.b(v_rel));
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, p || ' cat'), p || ' plan');
  RETURN pg_temp.block(v_rel, v_e, p || ' list');
END $$;
CREATE FUNCTION pg_temp.remind(p_item uuid, p_kind text, p_time text DEFAULT NULL) RETURNS void LANGUAGE sql AS $$
  UPDATE public.planning_block_items SET reminder = p_kind,
         reminder_time = p_time::time WHERE id = p_item $$;

-- Copy, and the RPC that saves a reminder.
DO $$
DECLARE v_blk uuid := pg_temp.setup('m0'); v_rel uuid; v_it uuid; v jsonb;
BEGIN
  v_rel := (SELECT relationship_id FROM public.planning_blocks WHERE id = v_blk);
  PERFORM pg_temp.want('body today+overdue', public.planning_todo_reminder_body(1, 0, 1),
    '1 thing is due today. 1 thing is overdue.');
  PERFORM pg_temp.want('body overdue only', public.planning_todo_reminder_body(0, 0, 3), '3 things are overdue.');
  PERFORM pg_temp.want('body unchanged', public.planning_todo_reminder_body(2, 1, 0), '2 things due today, 1 tomorrow.');

  v_it := pg_temp.item(v_rel, v_blk, 'm0 item', pg_temp.a(v_rel), DATE '2026-12-10');
  v := pg_temp.upd(pg_temp.a(v_rel), v_it, '{"reminder":"day_of"}');
  PERFORM pg_temp.want('day_of default time', v ->> 'reminder_time', '09:00');
  v := pg_temp.upd(pg_temp.a(v_rel), v_it, '{"reminder":"day_before","reminder_time":"20:15"}');
  PERFORM pg_temp.want('saved kind', v ->> 'reminder', 'day_before');
  PERFORM pg_temp.want('saved time', v ->> 'reminder_time', '20:15');
  v := pg_temp.upd(pg_temp.a(v_rel), v_it, '{"reminder":null}');
  PERFORM pg_temp.want('null = default', v ->> 'reminder', 'default');
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM pg_temp.want('bad kind',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''x'', NULL, NULL, NULL, %L)',
      v_it, pg_temp.ver(v_it), '{"reminder":"hourly"}')), 'planning:invalid_input');
  PERFORM pg_temp.want('bad time',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''x'', NULL, NULL, NULL, %L)',
      v_it, pg_temp.ver(v_it), '{"reminder":"day_of","reminder_time":"25:00"}')), 'planning:invalid_input');
  PERFORM pg_temp.no_user();
END $$;

-- R1 default unchanged; R6 overdue follow-up once; ledger period = due date.
DO $$
DECLARE v_blk uuid := pg_temp.setup('m1'); v_rel uuid; v_a uuid; v_it uuid;
BEGIN
  v_rel := (SELECT relationship_id FROM public.planning_blocks WHERE id = v_blk); v_a := pg_temp.a(v_rel);
  v_it := pg_temp.item(v_rel, v_blk, 'm1 item', v_a, DATE '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 07:45Z');
  PERFORM pg_temp.want('R1 before the window', pg_temp.bodies(v_a), '');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.want('R1 morning', pg_temp.bodies(v_a), '1 thing is due today.');
  PERFORM pg_temp.want('R1 key', (SELECT source_key FROM public.scheduled_notifications
    WHERE user_id = v_a AND source_key LIKE 'planning_todo%'), 'planning_todo:' || v_a || ':2026-12-10');
  PERFORM pg_temp.want('R1 ledger period', (SELECT period FROM public.planning_reminder_log
    WHERE kind = 'todo' AND subject_id = v_it AND user_id = v_a), '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 09:30Z');
  PERFORM pg_temp.want('R1 once', pg_temp.bodies(v_a), '1 thing is due today.');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-11 08:30Z');
  PERFORM pg_temp.want('R6 overdue next morning', pg_temp.bodies(v_a), '1 thing is due today. | 1 thing is overdue.');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-12 08:30Z');
  PERFORM pg_temp.want('R6 never again', pg_temp.bodies(v_a), '1 thing is due today. | 1 thing is overdue.');
END $$;

-- R2 day_of at 18:30; R3 two timed items in one tick are one push; R10
-- a morning tick with a default and a timed item is one push.
DO $$
DECLARE v_blk uuid := pg_temp.setup('m2'); v_rel uuid; v_a uuid; v1 uuid; v2 uuid; v3 uuid; v4 uuid;
BEGIN
  v_rel := (SELECT relationship_id FROM public.planning_blocks WHERE id = v_blk); v_a := pg_temp.a(v_rel);
  v1 := pg_temp.item(v_rel, v_blk, 'm2 a', v_a, DATE '2026-12-10'); PERFORM pg_temp.remind(v1, 'day_of', '18:30');
  v2 := pg_temp.item(v_rel, v_blk, 'm2 b', v_a, DATE '2026-12-10'); PERFORM pg_temp.remind(v2, 'day_of', '18:20');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.want('R2 not in the morning push', pg_temp.bodies(v_a), '');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 18:15Z');
  PERFORM pg_temp.want('R2 not before its time', pg_temp.bodies(v_a), '');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 18:30Z');
  PERFORM pg_temp.want('R3 one push for both', pg_temp.bodies(v_a), '2 things are due today.');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 18:45Z');
  PERFORM pg_temp.want('R2 once', pg_temp.bodies(v_a), '2 things are due today.');

  PERFORM pg_temp.clear(v_rel);
  v3 := pg_temp.item(v_rel, v_blk, 'm2 c', v_a, DATE '2026-12-10');
  v4 := pg_temp.item(v_rel, v_blk, 'm2 d', v_a, DATE '2026-12-10'); PERFORM pg_temp.remind(v4, 'day_of', '09:00');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 09:00Z');
  PERFORM pg_temp.want('R10 merged', pg_temp.bodies(v_a), '2 things are due today.');
END $$;

-- R4 day_before at its time; R5 none never (nor overdue).
DO $$
DECLARE v_blk uuid := pg_temp.setup('m3'); v_rel uuid; v_a uuid; v1 uuid; v2 uuid;
BEGIN
  v_rel := (SELECT relationship_id FROM public.planning_blocks WHERE id = v_blk); v_a := pg_temp.a(v_rel);
  v1 := pg_temp.item(v_rel, v_blk, 'm3 a', v_a, DATE '2026-12-11'); PERFORM pg_temp.remind(v1, 'day_before', '20:00');
  v2 := pg_temp.item(v_rel, v_blk, 'm3 b', v_a, DATE '2026-12-10'); PERFORM pg_temp.remind(v2, 'none');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 19:45Z');
  PERFORM pg_temp.want('R4 not yet', pg_temp.bodies(v_a), '');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 20:00Z');
  PERFORM pg_temp.want('R4 the evening before', pg_temp.bodies(v_a), '1 thing is due tomorrow.');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-11 08:30Z');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-12 08:30Z');
  PERFORM pg_temp.want('R5 none: never, not even overdue', (SELECT count(*)::text FROM public.planning_reminder_log
    WHERE subject_id = v2), '0');
END $$;

-- R7 snooze: held until its time, then sent once; the snooze is gone.
DO $$
DECLARE v_blk uuid := pg_temp.setup('m4'); v_rel uuid; v_a uuid; v_b uuid; v_it uuid; v_other uuid;
BEGIN
  v_rel := (SELECT relationship_id FROM public.planning_blocks WHERE id = v_blk);
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_it := pg_temp.item(v_rel, v_blk, 'm4 a', v_a, (now() AT TIME ZONE 'UTC')::date + 1, v_a);
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('snooze over 7 days',
    pg_temp.err(format('SELECT public.snooze_planning_item_reminder(%L, %L)', v_it, now() + interval '8 days')),
    'planning:invalid_input');
  PERFORM pg_temp.want('snooze in the past',
    pg_temp.err(format('SELECT public.snooze_planning_item_reminder(%L, %L)', v_it, now() - interval '1 minute')),
    'planning:invalid_input');
  PERFORM public.snooze_planning_item_reminder(v_it, now() + interval '2 hours');
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('not my reminder',
    pg_temp.err(format('SELECT public.snooze_planning_item_reminder(%L, %L)', v_it, now() + interval '1 hour')),
    'planning:invalid_input');
  PERFORM pg_temp.no_user();
  -- Fixed snooze time for the job runs below.
  UPDATE public.planning_reminder_snoozes SET until = TIMESTAMPTZ '2026-12-10 10:00Z' WHERE item_id = v_it;
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 09:45Z');
  PERFORM pg_temp.want('R7 held', pg_temp.bodies(v_a), '');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 10:00Z');
  PERFORM pg_temp.want('R7 sent at its time (due tomorrow)', (pg_temp.bodies(v_a) <> '')::text, 'true');
  PERFORM pg_temp.want('R7 snooze gone', (SELECT count(*)::text FROM public.planning_reminder_snoozes WHERE item_id = v_it), '0');
  PERFORM pg_temp.want('R7 metadata reminder flag', (SELECT metadata ->> 'reminder' FROM public.scheduled_notifications
    WHERE user_id = v_a AND source_key LIKE 'planning_todo%' LIMIT 1), 'true');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 10:15Z');
  PERFORM pg_temp.want('R7 once', (SELECT count(*)::text FROM public.scheduled_notifications
    WHERE user_id = v_a AND source_key LIKE 'planning_todo%'), '1');
END $$;

-- R8 a repeating item is reminded again for its next date; R9 quiet blocks.
DO $$
DECLARE v_blk uuid := pg_temp.setup('m5'); v_rel uuid; v_a uuid; v_it uuid; v_next date;
BEGIN
  v_rel := (SELECT relationship_id FROM public.planning_blocks WHERE id = v_blk); v_a := pg_temp.a(v_rel);
  v_it := pg_temp.item(v_rel, v_blk, 'm5 a', v_a, (now() AT TIME ZONE 'UTC')::date);
  PERFORM pg_temp.upd(v_a, v_it, '{"repeat":{"freq":"weekly"}}');
  PERFORM pg_temp.run(date_trunc('day', now() AT TIME ZONE 'UTC') AT TIME ZONE 'UTC' + interval '8 hours 30 minutes');
  PERFORM pg_temp.want('R8 first date', pg_temp.bodies(v_a), '1 thing is due today.');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.set_planning_block_item_checked(v_it, true, gen_random_uuid());
  PERFORM pg_temp.no_user();
  v_next := (SELECT due_date FROM public.planning_block_items WHERE id = v_it);
  PERFORM pg_temp.run(v_next::timestamp AT TIME ZONE 'UTC' + interval '8 hours 30 minutes');
  PERFORM pg_temp.want('R8 next date reminded', pg_temp.bodies(v_a), '1 thing is due today. | 1 thing is due today.');

  PERFORM pg_temp.clear(v_rel);
  v_it := pg_temp.item(v_rel, v_blk, 'm5 b', v_a, DATE '2026-12-10'); PERFORM pg_temp.remind(v_it, 'day_of', '18:00');
  INSERT INTO public.quiet_states (user_id, kind, until) VALUES (v_a, 'hard_time', TIMESTAMPTZ '2026-12-11 00:00Z');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 18:00Z');
  PERFORM pg_temp.want('R9 quiet: nothing', pg_temp.bodies(v_a), '');
END $$;

-- Grants.
DO $$
BEGIN
  PERFORM pg_temp.want('snooze grant',
    has_function_privilege('authenticated', 'public.snooze_planning_item_reminder(uuid,timestamptz)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('snooze anon',
    has_function_privilege('anon', 'public.snooze_planning_item_reminder(uuid,timestamptz)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('job not for clients',
    has_function_privilege('authenticated', 'public.planning_enqueue_reminders(timestamptz)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('snoozes closed',
    has_table_privilege('authenticated', 'public.planning_reminder_snoozes', 'SELECT')::text, 'false');
END $$;

\echo 'planning_reminders_v2_contracts: PASS'
ROLLBACK;
