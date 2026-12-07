-- supabase/tests/planning_reminders_job_contracts.sql
-- Planning to-do reminders and goal nudges, the job (plan 2026-12-03,
-- Tasks 4 and 5): planning_enqueue_reminders(p_now) queues one morning push
-- per person per local day for the to-dos due that day (home_bills: the day
-- before), at most once per item per person ever, in the person's own zone,
-- 08:00-11:00, never for a quiet, held, opted-out or zone-less person, an
-- inactive couple or a dead plan; and at most one goal nudge per person a
-- day, once per goal per ISO week, for goals behind their pace. No item
-- text or plan title in any push. Plus the prune (C21).
-- Contract names follow the plan's "selection algorithm" (C1-C21, G1-G7,
-- P1-P2). One BEGIN ... ROLLBACK.
-- Run only on attune_spec3a (or a clone), after 20261203100400.
BEGIN;
SET LOCAL TIME ZONE 'UTC';

CREATE FUNCTION pg_temp.id(p text) RETURNS uuid LANGUAGE sql IMMUTABLE AS $$
  SELECT ('3e40' || substr(md5(p), 5))::uuid;   -- deterministic per label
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

-- Every item text and plan title used below (for C18), and the metadata of
-- every push queued before a reset.
CREATE TEMP TABLE fx_text (t text NOT NULL);
CREATE TEMP TABLE seen_meta (m jsonb NOT NULL);

CREATE FUNCTION pg_temp.a() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT pg_temp.id('user-a') $$;
CREATE FUNCTION pg_temp.b() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT pg_temp.id('user-b') $$;
CREATE FUNCTION pg_temp.c() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT pg_temp.id('user-c') $$;
CREATE FUNCTION pg_temp.d() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT pg_temp.id('user-d') $$;
CREATE FUNCTION pg_temp.rel() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT pg_temp.id('rel-ab') $$;
CREATE FUNCTION pg_temp.rel2() RETURNS uuid LANGUAGE sql IMMUTABLE AS $$ SELECT pg_temp.id('rel-cd') $$;

CREATE FUNCTION pg_temp.run(p_now timestamptz) RETURNS int LANGUAGE sql AS $$
  SELECT public.planning_enqueue_reminders(p_now) $$;
-- The person's planning reminder pushes of a type (keyed rows).
CREATE FUNCTION pg_temp.pushes(p_user uuid, p_type text) RETURNS int LANGUAGE sql AS $$
  SELECT count(*)::int FROM public.scheduled_notifications
   WHERE user_id = p_user AND metadata->>'type' = p_type AND source_key LIKE 'planning_%' $$;
-- Every to-do or goal push for the person (any type).
CREATE FUNCTION pg_temp.todo_pushes(p_user uuid) RETURNS int LANGUAGE sql AS $$
  SELECT count(*)::int FROM public.scheduled_notifications
   WHERE user_id = p_user AND source_key LIKE 'planning_todo:%' $$;
CREATE FUNCTION pg_temp.goal_pushes(p_user uuid) RETURNS int LANGUAGE sql AS $$
  SELECT count(*)::int FROM public.scheduled_notifications
   WHERE user_id = p_user AND source_key LIKE 'planning_goal:%' $$;
CREATE FUNCTION pg_temp.todo_row(p_user uuid) RETURNS public.scheduled_notifications LANGUAGE sql AS $$
  SELECT * FROM public.scheduled_notifications
   WHERE user_id = p_user AND source_key LIKE 'planning_todo:%' ORDER BY created_at, id LIMIT 1 $$;

-- Forget queued pushes and the ledger (keeping the metadata for C18).
CREATE FUNCTION pg_temp.reset_pushes() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO seen_meta (m)
  SELECT metadata FROM public.scheduled_notifications
   WHERE user_id IN (pg_temp.a(), pg_temp.b(), pg_temp.c(), pg_temp.d())
     AND metadata->>'type' IN ('planning_entry', 'planning_todos');
  DELETE FROM public.scheduled_notifications
   WHERE user_id IN (pg_temp.a(), pg_temp.b(), pg_temp.c(), pg_temp.d())
     AND metadata->>'type' IN ('planning_entry', 'planning_todos');
  DELETE FROM public.scheduled_notifications
   WHERE source_key LIKE 'planning_todo:%' OR source_key LIKE 'planning_goal:%';
  DELETE FROM public.planning_reminder_log;
END $$;
-- A clean slate: no pushes, no ledger, no dated items, everyone in Accra,
-- not quiet, not held, default settings.
CREATE FUNCTION pg_temp.reset() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.reset_pushes();
  DELETE FROM public.planning_block_items
   WHERE relationship_id IN (pg_temp.rel(), pg_temp.rel2()) AND due_date IS NOT NULL;
  UPDATE public.users SET timezone = 'Africa/Accra'
   WHERE id IN (pg_temp.a(), pg_temp.b(), pg_temp.c(), pg_temp.d());
  DELETE FROM public.quiet_states WHERE user_id IN (pg_temp.a(), pg_temp.b());
  DELETE FROM public.account_holds WHERE user_id IN (pg_temp.a(), pg_temp.b());
  UPDATE public.notification_settings SET planning_todo_reminders = true, planning_goal_nudges = false
   WHERE user_id IN (pg_temp.a(), pg_temp.b(), pg_temp.c(), pg_temp.d());
END $$;
-- An item, written directly (the RPCs are covered elsewhere).
CREATE FUNCTION pg_temp.item(p_block uuid, p_text text, p_assigned uuid, p_due date) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE v uuid := gen_random_uuid();
BEGIN
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text, assigned_to, due_date)
  SELECT v, b.relationship_id, b.id, 'k' || replace(v::text, '-', ''), p_text, p_assigned, p_due
    FROM public.planning_blocks b WHERE b.id = p_block;
  INSERT INTO fx_text VALUES (p_text);
  RETURN v;
END $$;
-- Rolls back what a sub-block did: raise this, catch it, carry on.
CREATE FUNCTION pg_temp.undo() RETURNS void LANGUAGE plpgsql AS $$
BEGIN RAISE EXCEPTION 'pg_temp_undo'; END $$;

-- People: Ama (A) and Kofi (B), a couple; C and D, another couple.
INSERT INTO auth.users (id, phone, phone_confirmed_at) VALUES
  (pg_temp.a(), '+15558840001', now()), (pg_temp.b(), '+15558840002', now()),
  (pg_temp.c(), '+15558840003', now()), (pg_temp.d(), '+15558840004', now());
INSERT INTO public.users (id, phone, display_name, timezone) VALUES
  (pg_temp.a(), '+15558840001', 'Ama', 'Africa/Accra'),
  (pg_temp.b(), '+15558840002', 'Kofi', 'Africa/Accra'),
  (pg_temp.c(), '+15558840003', 'Cee', 'Africa/Accra'),
  (pg_temp.d(), '+15558840004', 'Dee', 'Africa/Accra');
INSERT INTO public.relationships (id, user_a, user_b, status, started_at, created_at) VALUES
  (pg_temp.rel(), pg_temp.a(), pg_temp.b(), 'active', now(), now()),
  (pg_temp.rel2(), pg_temp.c(), pg_temp.d(), 'active', now(), now());

-- Categories (starters seeded by get_planning_home, plus Trips and a hidden
-- one), plans and blocks.
DO $$
DECLARE
  v_rel constant uuid := pg_temp.rel();
  v_icon text := (public.planning_v2_icons())[1];
  v_color text := (public.planning_v2_colors())[1];
  v_bills uuid;
BEGIN
  PERFORM pg_temp.as_user(pg_temp.a());
  PERFORM public.get_planning_home(v_rel);
  SELECT id INTO v_bills FROM public.planning_categories WHERE relationship_id = v_rel AND seed_key = 'home_bills';
  PERFORM public.create_planning_category(pg_temp.id('cat-trips'), v_rel, 'Trips', v_icon, v_color);
  PERFORM public.create_planning_category(pg_temp.id('cat-secret'), v_rel, 'Secret', v_icon, v_color);

  PERFORM public.create_planning_entry(pg_temp.id('e-lisbon'), pg_temp.id('cat-trips'), 'Lisbon zq7 trip', false, 'GHS');
  PERFORM public.create_planning_entry(pg_temp.id('e-house'), v_bills, 'House zq7 bills', false, 'GHS');
  PERFORM public.create_planning_entry(pg_temp.id('e-gone'), pg_temp.id('cat-trips'), 'Gone zq7 plan', false, 'GHS');
  PERFORM public.create_planning_entry(pg_temp.id('e-done'), pg_temp.id('cat-trips'), 'Finished zq7 plan', false, 'GHS');
  PERFORM public.create_planning_entry(pg_temp.id('e-away'), pg_temp.id('cat-trips'), 'Put away zq7 plan', false, 'GHS');
  PERFORM public.create_planning_entry(pg_temp.id('e-hid'), pg_temp.id('cat-secret'), 'Hidden zq7 plan', false, 'GHS');
  INSERT INTO fx_text VALUES ('Lisbon zq7 trip'), ('House zq7 bills'), ('Gone zq7 plan'),
    ('Finished zq7 plan'), ('Put away zq7 plan'), ('Hidden zq7 plan');

  PERFORM public.add_planning_block(pg_temp.id('b-lisbon'), pg_temp.id('e-lisbon'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b-lisbon-exp'), pg_temp.id('e-lisbon'), 'expenses', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b-lisbon-dead'), pg_temp.id('e-lisbon'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b-house'), pg_temp.id('e-house'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b-house-exp'), pg_temp.id('e-house'), 'expenses', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b-gone'), pg_temp.id('e-gone'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b-done'), pg_temp.id('e-done'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b-away'), pg_temp.id('e-away'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b-hid'), pg_temp.id('e-hid'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.put_planning_entry_away(pg_temp.id('e-away'));
  PERFORM pg_temp.no_user();

  UPDATE public.planning_blocks SET deleted_at = now() WHERE id = pg_temp.id('b-lisbon-dead');
  UPDATE public.planning_entries SET deleted_at = now() WHERE id = pg_temp.id('e-gone');
  UPDATE public.planning_entries SET status = 'done' WHERE id = pg_temp.id('e-done');
  UPDATE public.planning_categories SET hidden_at = now() WHERE id = pg_temp.id('cat-secret');
  -- A checklist in the Home & bills template (written directly).
  INSERT INTO public.planning_blocks (id, relationship_id, entry_id, block_type, sort_key)
  SELECT pg_temp.id('b-tpl'), v_rel, e.id, 'checklist', 'zz'
    FROM public.planning_entries e WHERE e.category_id = v_bills AND e.is_template AND e.deleted_at IS NULL;

  -- The other couple's plan.
  PERFORM pg_temp.as_user(pg_temp.c());
  PERFORM public.create_planning_category(pg_temp.id('cat-cd'), pg_temp.rel2(), 'Theirs', v_icon, v_color);
  PERFORM public.create_planning_entry(pg_temp.id('e-cd'), pg_temp.id('cat-cd'), 'Their zq7 plan', false, 'GHS');
  PERFORM public.add_planning_block(pg_temp.id('b-cd'), pg_temp.id('e-cd'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  INSERT INTO fx_text VALUES ('Their zq7 plan');
END $$;

-- C1 assigned to A, due today: A one push, B none; the other couple's
-- item goes to them only.
DO $$
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Book flights zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-cd'), 'Their errand zq7', pg_temp.c(), DATE '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.want('C1 A', pg_temp.todo_pushes(pg_temp.a())::text, '1');
  PERFORM pg_temp.want('C1 B', pg_temp.todo_pushes(pg_temp.b())::text, '0');
  PERFORM pg_temp.want('C1 C (their own)', pg_temp.todo_pushes(pg_temp.c())::text, '1');
  PERFORM pg_temp.want('C1 D', pg_temp.todo_pushes(pg_temp.d())::text, '0');
END $$;

-- C2 unassigned, due today: both. C19 lifecycle: pausing or ending
-- cancels both rows; a rerun the same morning queues nothing (ledger).
DO $$
DECLARE n int;
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Buy a plug adapter zq7', NULL, DATE '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.want('C2 A', pg_temp.todo_pushes(pg_temp.a())::text, '1');
  PERFORM pg_temp.want('C2 B', pg_temp.todo_pushes(pg_temp.b())::text, '1');
  -- I6: every row carries relationship_id.
  PERFORM pg_temp.want('C2 relationship_id', (pg_temp.todo_row(pg_temp.a())).metadata->>'relationship_id',
    pg_temp.rel()::text);

  PERFORM public.relationship_cancel_pending_pushes(pg_temp.rel());
  SELECT count(*) INTO n FROM public.scheduled_notifications
   WHERE user_id IN (pg_temp.a(), pg_temp.b()) AND metadata->>'type' IN ('planning_entry', 'planning_todos')
     AND status = 'cancelled';
  PERFORM pg_temp.want('C19 both cancelled', n::text, '2');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:45Z');
  SELECT count(*) INTO n FROM public.scheduled_notifications
   WHERE user_id IN (pg_temp.a(), pg_temp.b()) AND metadata->>'type' IN ('planning_entry', 'planning_todos');
  PERFORM pg_temp.want('C19 nothing re-queued', n::text, '2');
END $$;

-- C3 three things today and one home_bills thing tomorrow: one push.
DO $$
DECLARE r public.scheduled_notifications;
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Pack zq7 one', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Pack zq7 two', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Pack zq7 three', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-house'), 'Pay water zq7', pg_temp.a(), DATE '2026-12-11');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.want('C3 exactly one row', pg_temp.todo_pushes(pg_temp.a())::text, '1');
  r := pg_temp.todo_row(pg_temp.a());
  PERFORM pg_temp.want('C3 type', r.metadata->>'type', 'planning_todos');
  PERFORM pg_temp.want('C3 body', r.metadata->>'body', '3 things due today, 1 tomorrow.');
  PERFORM pg_temp.want('C3 title', r.metadata->>'title', 'To-dos');
  PERFORM pg_temp.want('C3 relationship_id', r.metadata->>'relationship_id', pg_temp.rel()::text);
  PERFORM pg_temp.want('C3 no entry_id', (r.metadata ? 'entry_id')::text, 'false');
  PERFORM pg_temp.want('C3 pending now', r.status || ' ' || (r.scheduled_for = TIMESTAMPTZ '2026-12-10 08:30Z'),
    'pending true');
  PERFORM pg_temp.want('C3 ledger', (SELECT count(*) FROM public.planning_reminder_log
    WHERE user_id = pg_temp.a() AND kind = 'todo' AND period IN ('2026-12-10', '2026-12-11'))::text, '4');
END $$;

-- C4 one item: opens the plan at the item.
DO $$
DECLARE v_item uuid; r public.scheduled_notifications;
BEGIN
  PERFORM pg_temp.reset();
  v_item := pg_temp.item(pg_temp.id('b-lisbon'), 'Renew passport zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  r := pg_temp.todo_row(pg_temp.a());
  PERFORM pg_temp.want('C4 type', r.metadata->>'type', 'planning_entry');
  PERFORM pg_temp.want('C4 entry_id', r.metadata->>'entry_id', pg_temp.id('e-lisbon')::text);
  PERFORM pg_temp.want('C4 item_id', r.metadata->>'item_id', v_item::text);
  PERFORM pg_temp.want('C4 relationship_id', r.metadata->>'relationship_id', pg_temp.rel()::text);
  PERFORM pg_temp.want('C4 body', r.metadata->>'body', '1 thing is due today.');
  PERFORM pg_temp.want('C4 title', r.metadata->>'title', 'To-dos');
  PERFORM pg_temp.want('C4 key', r.source_key, 'planning_todo:' || pg_temp.a() || ':2026-12-10');
END $$;

-- C5 home_bills fires the day before: a checklist item and an Expenses
-- line due 12-11 are reminded on 12-10; one due 12-10 is not.
DO $$
DECLARE v_item uuid; v_today uuid; n int;
BEGIN
  PERFORM pg_temp.reset();
  v_item := pg_temp.item(pg_temp.id('b-house'), 'Pay rent zq7', pg_temp.a(), DATE '2026-12-11');
  v_today := pg_temp.item(pg_temp.id('b-house'), 'Pay power zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.as_user(pg_temp.a());
  PERFORM public.save_planning_rich_item(pg_temp.id('x-rent-line'), pg_temp.id('b-house-exp'), NULL,
    '{"label":"Rent line zq7","amount_minor":100,"due_date":"2026-12-11"}'::jsonb, NULL);
  PERFORM pg_temp.no_user();
  INSERT INTO fx_text VALUES ('Rent line zq7');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  SELECT count(*) INTO n FROM public.planning_reminder_log
   WHERE kind = 'todo' AND user_id = pg_temp.a() AND subject_id IN (v_item, pg_temp.id('x-rent-line'));
  PERFORM pg_temp.want('C5 the day before: item and expense line', n::text, '2');
  SELECT count(*) INTO n FROM public.planning_reminder_log
   WHERE kind = 'todo' AND subject_id = v_today;
  PERFORM pg_temp.want('C5 not on the due day itself', n::text, '0');
  PERFORM pg_temp.want('C5 body', (pg_temp.todo_row(pg_temp.a())).metadata->>'body', '2 things are due tomorrow.');
  PERFORM pg_temp.want('C5 B gets the unassigned line', (pg_temp.todo_row(pg_temp.b())).metadata->>'body',
    '1 thing is due tomorrow.');
END $$;

-- C5b (Round 6) a repeating bill is reminded the day before every month:
-- paying moves it a month on, so the same day queues nothing new and the
-- next month's day before queues again.
DO $$
DECLARE n int;
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.as_user(pg_temp.a());
  PERFORM public.save_planning_rich_item(pg_temp.id('x-rent-rep'), pg_temp.id('b-house-exp'), NULL,
    '{"label":"Rent rep zq7","amount_minor":100,"due_date":"2026-12-11","repeat":{"freq":"monthly"}}'::jsonb, NULL);
  PERFORM pg_temp.no_user();
  INSERT INTO fx_text VALUES ('Rent rep zq7');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.want('C5b reminded the day before', (SELECT string_agg(period, ',') FROM public.planning_reminder_log
    WHERE kind = 'todo' AND user_id = pg_temp.a() AND subject_id = pg_temp.id('x-rent-rep')), '2026-12-11');
  PERFORM pg_temp.as_user(pg_temp.a());
  PERFORM public.set_planning_block_item_checked(pg_temp.id('x-rent-rep'), true, gen_random_uuid(), DATE '2026-12-11');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('C5b moved a month', (SELECT due_date::text FROM public.planning_block_items
    WHERE id = pg_temp.id('x-rent-rep')), '2027-01-11');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 09:00Z');
  SELECT count(*) INTO n FROM public.planning_reminder_log WHERE subject_id = pg_temp.id('x-rent-rep');
  PERFORM pg_temp.want('C5b nothing new the same day', n::text, '2');  -- A and B (unassigned), from the first run
  PERFORM pg_temp.run(TIMESTAMPTZ '2027-01-10 08:30Z');
  PERFORM pg_temp.want('C5b next month', (SELECT string_agg(period, ',' ORDER BY period) FROM public.planning_reminder_log
    WHERE kind = 'todo' AND user_id = pg_temp.a() AND subject_id = pg_temp.id('x-rent-rep')), '2026-12-11,2027-01-11');
  DELETE FROM public.planning_block_items WHERE id = pg_temp.id('x-rent-rep');
END $$;

-- C5c (Round 6 final-review I2) deploy day: the bills move turns open past-due
-- Home & bills lines monthly and moves them to the first month on/after
-- today. Neither today's morning run nor tomorrow's queues anything for them
-- (one lands today, one tomorrow: the worst cases). Control: a repeating
-- bill made today for tomorrow is still reminded.
DO $$
DECLARE v_today date; v_a uuid; v_b uuid; t timestamptz; n int;
BEGIN
  PERFORM pg_temp.reset();
  v_today := (now() AT TIME ZONE 'Africa/Accra')::date;
  v_a := pg_temp.item(pg_temp.id('b-house-exp'), 'Old rent zq7', NULL, (v_today - interval '3 months')::date);
  v_b := pg_temp.item(pg_temp.id('b-house-exp'), 'Old water zq7', NULL, (v_today - interval '3 months')::date + 1);
  PERFORM public.planning_v2_migrate_bill_repeats();
  n := (SELECT count(*) FROM public.planning_reminder_log WHERE subject_id IN (v_a, v_b));
  PERFORM pg_temp.want('C5c moved on', (SELECT bool_and(due_date >= v_today AND due_date <= v_today + 31)::text
    FROM public.planning_block_items WHERE id IN (v_a, v_b)), 'true');
  PERFORM pg_temp.want('C5c no paid months', (SELECT count(*)::text FROM public.planning_item_occurrences
    WHERE item_id IN (v_a, v_b)), '0');
  PERFORM pg_temp.as_user(pg_temp.a());
  PERFORM public.save_planning_rich_item(pg_temp.id('x-rent-ctl'), pg_temp.id('b-house-exp'), NULL,
    jsonb_build_object('label', 'Control zq7', 'amount_minor', 100, 'due_date', v_today + 1, 'repeat', '{"freq":"monthly"}'::jsonb), NULL);
  PERFORM pg_temp.no_user();
  INSERT INTO fx_text VALUES ('Control zq7');
  FOR t IN SELECT (d + time '08:30') AT TIME ZONE 'Africa/Accra' FROM unnest(ARRAY[v_today, v_today + 1, v_today + 2]) d LOOP
    PERFORM pg_temp.run(t);
  END LOOP;
  PERFORM pg_temp.want('C5c control reminded', (SELECT count(*)::text FROM public.planning_reminder_log
    WHERE subject_id = pg_temp.id('x-rent-ctl') AND kind = 'todo' AND user_id = pg_temp.a()), '1');
  PERFORM pg_temp.want('C5c nothing picked for moved lines', (SELECT count(*) FROM public.planning_reminder_log
    WHERE subject_id IN (v_a, v_b))::text, n::text);
  DELETE FROM public.planning_block_items WHERE id IN (v_a, v_b, pg_temp.id('x-rent-ctl'));
END $$;

-- C6 exclusions (all A-owned, due today unless stated): no due date;
-- checked; deleted item; deleted block; deleted plan; template; plan done;
-- plan put away; hidden category; an Expenses line outside home_bills.
DO $$
DECLARE v uuid;
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'No date zq7', pg_temp.a(), NULL);
  v := pg_temp.item(pg_temp.id('b-lisbon'), 'Checked zq7', pg_temp.a(), DATE '2026-12-10');
  UPDATE public.planning_block_items SET checked_at = now(), checked_by = pg_temp.a() WHERE id = v;
  v := pg_temp.item(pg_temp.id('b-lisbon'), 'Deleted zq7', pg_temp.a(), DATE '2026-12-10');
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = v;
  PERFORM pg_temp.item(pg_temp.id('b-lisbon-dead'), 'Dead block zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-gone'), 'Gone plan item zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-tpl'), 'Template item zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-done'), 'Done plan item zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-away'), 'Away plan item zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-hid'), 'Hidden item zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-lisbon-exp'), 'Trip expense zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.want('C6 A nothing', pg_temp.todo_pushes(pg_temp.a())::text, '0');
  PERFORM pg_temp.want('C6 B nothing', pg_temp.todo_pushes(pg_temp.b())::text, '0');
  PERFORM pg_temp.want('C6 no ledger', (SELECT count(*) FROM public.planning_reminder_log)::text, '0');
END $$;

-- C7 once: three runs in the window, one row; the next morning one overdue
-- follow-up (reminders v2), then never again; one ledger row per kind,
-- period = the due date.
DO $$
DECLARE v uuid;
BEGIN
  PERFORM pg_temp.reset();
  v := pg_temp.item(pg_temp.id('b-lisbon'), 'Call the hotel zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:45Z');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 10:30Z');
  PERFORM pg_temp.want('C7 one row', pg_temp.todo_pushes(pg_temp.a())::text, '1');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-11 08:30Z');
  PERFORM pg_temp.want('C7 overdue: one follow-up', pg_temp.todo_pushes(pg_temp.a())::text, '2');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-12 08:30Z');
  PERFORM pg_temp.want('C7 overdue: never again', pg_temp.todo_pushes(pg_temp.a())::text, '2');
  PERFORM pg_temp.want('C7 one ledger row', (SELECT count(*) FROM public.planning_reminder_log
    WHERE kind = 'todo' AND subject_id = v AND user_id = pg_temp.a() AND period = '2026-12-10')::text, '1');
  PERFORM pg_temp.want('C7 one follow-up row', (SELECT count(*) FROM public.planning_reminder_log
    WHERE kind = 'todo_overdue' AND subject_id = v AND user_id = pg_temp.a() AND period = '2026-12-10')::text, '1');
END $$;

-- C8 opted out: A nothing, B still.
DO $$
BEGIN
  PERFORM pg_temp.reset();
  UPDATE public.notification_settings SET planning_todo_reminders = false WHERE user_id = pg_temp.a();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Print tickets zq7', NULL, DATE '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.want('C8 A opted out', pg_temp.todo_pushes(pg_temp.a())::text, '0');
  PERFORM pg_temp.want('C8 B', pg_temp.todo_pushes(pg_temp.b())::text, '1');
END $$;

-- C9 quiet for a while: A nothing while quiet, B still; once quiet ends
-- inside the window, A gets it on the next run.
DO $$
BEGIN
  PERFORM pg_temp.reset();
  INSERT INTO public.quiet_states (user_id, kind, started_at, until)
  VALUES (pg_temp.a(), 'hard_time', TIMESTAMPTZ '2026-12-09 08:00Z', TIMESTAMPTZ '2026-12-10 09:00Z');
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Water the plants zq7', NULL, DATE '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.want('C9 A quiet', pg_temp.todo_pushes(pg_temp.a())::text, '0');
  PERFORM pg_temp.want('C9 B not quiet', pg_temp.todo_pushes(pg_temp.b())::text, '1');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 09:15Z');
  PERFORM pg_temp.want('C9 A after quiet ends', pg_temp.todo_pushes(pg_temp.a())::text, '1');
  PERFORM pg_temp.want('C9 B still one', pg_temp.todo_pushes(pg_temp.b())::text, '1');
END $$;

-- C10 zone unknown: no zone on the profile, no Planning setting, no
-- presence: nothing (never guessed).
DO $$
BEGIN
  PERFORM pg_temp.reset();
  UPDATE public.users SET timezone = NULL WHERE id = pg_temp.a();
  PERFORM pg_temp.want('C10 really no zone', public.notification_recipient_tz(pg_temp.a()), NULL);
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Charge the camera zq7', NULL, DATE '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.want('C10 A no zone', pg_temp.todo_pushes(pg_temp.a())::text, '0');
  PERFORM pg_temp.want('C10 B', pg_temp.todo_pushes(pg_temp.b())::text, '1');
END $$;

-- C11 window edges (Accra, UTC+0): 07:59 no; 08:00 yes; 10:59 yes; 11:00 no.
DO $$
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Check in online zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 07:59Z');
  PERFORM pg_temp.want('C11 07:59', pg_temp.todo_pushes(pg_temp.a())::text, '0');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:00Z');
  PERFORM pg_temp.want('C11 08:00', pg_temp.todo_pushes(pg_temp.a())::text, '1');
  PERFORM pg_temp.reset_pushes();
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 10:59Z');
  PERFORM pg_temp.want('C11 10:59', pg_temp.todo_pushes(pg_temp.a())::text, '1');
  PERFORM pg_temp.reset_pushes();
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 11:00Z');
  PERFORM pg_temp.want('C11 11:00', pg_temp.todo_pushes(pg_temp.a())::text, '0');
END $$;

-- C12 relationship not active: paused, ended, archived chat -> nothing.
DO $$
DECLARE v_case text;
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Book a taxi zq7', NULL, DATE '2026-12-10');
  FOREACH v_case IN ARRAY ARRAY['paused', 'ended', 'chat_archived'] LOOP
    BEGIN
      IF v_case = 'chat_archived' THEN
        UPDATE public.relationships SET chat_archived_at = now(), chat_archived_reason = 'manual_end'
         WHERE id = pg_temp.rel();
      ELSE
        UPDATE public.relationships SET status = v_case WHERE id = pg_temp.rel();
      END IF;
      PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
      PERFORM pg_temp.want('C12 ' || v_case || ' A', pg_temp.todo_pushes(pg_temp.a())::text, '0');
      PERFORM pg_temp.want('C12 ' || v_case || ' B', pg_temp.todo_pushes(pg_temp.b())::text, '0');
      PERFORM pg_temp.undo();
    EXCEPTION WHEN raise_exception THEN
      IF SQLERRM <> 'pg_temp_undo' THEN RAISE; END IF;
    END;
  END LOOP;
  PERFORM pg_temp.want('C12 restored', (SELECT status FROM public.relationships WHERE id = pg_temp.rel()), 'active');
END $$;

-- C13 an open account hold: nothing for A.
DO $$
BEGIN
  PERFORM pg_temp.reset();
  INSERT INTO public.account_holds (user_id, kind) VALUES (pg_temp.a(), 'age_review');
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Pick up keys zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.want('C13 A on hold', pg_temp.todo_pushes(pg_temp.a())::text, '0');
END $$;

-- C14 DST (Toronto): spring forward 2026-03-08 and fall back 2026-11-01,
-- every 15 minutes across the morning: exactly one push, at local >= 08:00.
DO $$
DECLARE
  t timestamptz;
  r public.scheduled_notifications;
  v_local time;
BEGIN
  PERFORM pg_temp.reset();
  UPDATE public.users SET timezone = 'America/Toronto' WHERE id = pg_temp.a();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Spring zq7 task', pg_temp.a(), DATE '2026-03-08');
  FOR t IN SELECT generate_series(TIMESTAMPTZ '2026-03-08 11:00Z', TIMESTAMPTZ '2026-03-08 17:00Z', interval '15 minutes') LOOP
    PERFORM pg_temp.run(t);
  END LOOP;
  PERFORM pg_temp.want('C14 spring forward: one', pg_temp.todo_pushes(pg_temp.a())::text, '1');
  r := pg_temp.todo_row(pg_temp.a());
  v_local := (r.scheduled_for AT TIME ZONE 'America/Toronto')::time;
  IF v_local < time '08:00' OR v_local >= time '11:00'
     OR (r.scheduled_for AT TIME ZONE 'America/Toronto')::date <> DATE '2026-03-08' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: C14 spring push at local %', r.scheduled_for AT TIME ZONE 'America/Toronto';
  END IF;

  PERFORM pg_temp.reset();
  UPDATE public.users SET timezone = 'America/Toronto' WHERE id = pg_temp.a();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Autumn zq7 task', pg_temp.a(), DATE '2026-11-01');
  FOR t IN SELECT generate_series(TIMESTAMPTZ '2026-11-01 12:00Z', TIMESTAMPTZ '2026-11-01 17:00Z', interval '15 minutes') LOOP
    PERFORM pg_temp.run(t);
  END LOOP;
  PERFORM pg_temp.want('C14 fall back: one', pg_temp.todo_pushes(pg_temp.a())::text, '1');
  r := pg_temp.todo_row(pg_temp.a());
  v_local := (r.scheduled_for AT TIME ZONE 'America/Toronto')::time;
  IF v_local < time '08:00' OR v_local >= time '11:00' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: C14 fall push at local %', r.scheduled_for AT TIME ZONE 'America/Toronto';
  END IF;
END $$;

-- C15 two zones: A in Auckland, B in Toronto, an unassigned item due
-- 12-10; every 15 minutes for three UTC days -> each gets exactly one push
-- on their own 12-10 morning, then (reminders v2) one overdue follow-up on
-- their own 12-11 morning.
DO $$
DECLARE
  t timestamptz;
  r public.scheduled_notifications;
  v_user uuid;
  v_tz text;
BEGIN
  PERFORM pg_temp.reset();
  UPDATE public.users SET timezone = 'Pacific/Auckland' WHERE id = pg_temp.a();
  UPDATE public.users SET timezone = 'America/Toronto' WHERE id = pg_temp.b();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Two zones zq7 task', NULL, DATE '2026-12-10');
  FOR t IN SELECT generate_series(TIMESTAMPTZ '2026-12-09 00:00Z', TIMESTAMPTZ '2026-12-11 23:45Z', interval '15 minutes') LOOP
    PERFORM pg_temp.run(t);
  END LOOP;
  FOR v_user, v_tz IN VALUES (pg_temp.a(), 'Pacific/Auckland'), (pg_temp.b(), 'America/Toronto') LOOP
    PERFORM pg_temp.want('C15 due day + follow-up in ' || v_tz, pg_temp.todo_pushes(v_user)::text, '2');
    PERFORM pg_temp.want('C15 follow-up key in ' || v_tz, (SELECT max(split_part(source_key, ':', 3))
      FROM public.scheduled_notifications WHERE user_id = v_user AND source_key LIKE 'planning_todo:%'), '2026-12-11');
    r := pg_temp.todo_row(v_user);
    PERFORM pg_temp.want('C15 key day in ' || v_tz, split_part(r.source_key, ':', 3), '2026-12-10');
    IF (r.scheduled_for AT TIME ZONE v_tz)::date <> DATE '2026-12-10'
       OR (r.scheduled_for AT TIME ZONE v_tz)::time < time '08:00'
       OR (r.scheduled_for AT TIME ZONE v_tz)::time >= time '11:00' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: C15 % push at local %', v_tz, r.scheduled_for AT TIME ZONE v_tz;
    END IF;
  END LOOP;
END $$;

-- C16 travel west repeats a date: Accra 12-10 08:30 (one push), then
-- Honolulu, where 19:00Z is 09:00 on 12-10 again -> still one.
DO $$
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Travel zq7 task', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.want('C16 first', pg_temp.todo_pushes(pg_temp.a())::text, '1');
  UPDATE public.users SET timezone = 'Pacific/Honolulu' WHERE id = pg_temp.a();
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 19:00Z');
  PERFORM pg_temp.want('C16 the repeated date', pg_temp.todo_pushes(pg_temp.a())::text, '1');
END $$;

-- C17 the flag off: returns 0, queues nothing.
DO $$
DECLARE n int;
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Flag zq7 task', NULL, DATE '2026-12-10');
  BEGIN
    UPDATE public.feature_flags SET enabled = false WHERE key = 'planning_reminders';
    n := pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
    PERFORM pg_temp.want('C17 returns 0', n::text, '0');
    PERFORM pg_temp.want('C17 A nothing', pg_temp.todo_pushes(pg_temp.a())::text, '0');
    PERFORM pg_temp.want('C17 B nothing', pg_temp.todo_pushes(pg_temp.b())::text, '0');
    PERFORM pg_temp.want('C17 no ledger', (SELECT count(*) FROM public.planning_reminder_log)::text, '0');
    PERFORM pg_temp.undo();
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'pg_temp_undo' THEN RAISE; END IF;
  END;
  PERFORM pg_temp.want('C17 flag back on', public.feature_flag_on('planning_reminders')::text, 'true');
END $$;

-- C20 atomic: when the ledger insert fails, the push insert goes with it.
DO $$
DECLARE v_raised boolean := false; n int;
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Atomic zq7 task', pg_temp.a(), DATE '2026-12-10');
  BEGIN
    ALTER TABLE public.planning_reminder_log ADD CONSTRAINT pg_temp_no_todo CHECK (kind <> 'todo');
    BEGIN
      PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
    EXCEPTION WHEN check_violation THEN
      v_raised := true;
    END;
    PERFORM pg_temp.want('C20 the call raised', v_raised::text, 'true');
    SELECT count(*) INTO n FROM public.scheduled_notifications WHERE source_key LIKE 'planning_todo:%';
    PERFORM pg_temp.want('C20 no push row survived', n::text, '0');
    PERFORM pg_temp.undo();
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'pg_temp_undo' THEN RAISE; END IF;
  END;
END $$;

-- Goals. "Run 10k" from the Goals template: made 2026-11-23, due
-- 2026-12-24, 2 of 10 steps done. On 12-03: elapsed 10, needed 40 > 21:
-- behind.
CREATE FUNCTION pg_temp.goal_state(p_entry uuid, p_done int, p_target date, p_made date DEFAULT DATE '2026-11-23')
RETURNS void LANGUAGE plpgsql AS $$
DECLARE v_steps uuid;
BEGIN
  SELECT id INTO v_steps FROM public.planning_blocks
   WHERE entry_id = p_entry AND block_type = 'checklist' AND deleted_at IS NULL ORDER BY sort_key, id LIMIT 1;
  UPDATE public.planning_block_items SET checked_at = NULL, checked_by = NULL WHERE block_id = v_steps;
  UPDATE public.planning_block_items SET checked_at = now()
   WHERE id IN (SELECT id FROM public.planning_block_items WHERE block_id = v_steps AND deleted_at IS NULL
                 ORDER BY sort_key, id LIMIT p_done);
  -- The goal's date is its countdown's own (20261214101300).
  UPDATE public.planning_blocks SET date_start = p_target
   WHERE entry_id = p_entry AND block_type = 'countdown' AND deleted_at IS NULL;
  UPDATE public.planning_entries SET created_at = p_made::timestamptz + interval '9 hours' WHERE id = p_entry;
END $$;
CREATE FUNCTION pg_temp.make_goal(p_entry uuid, p_title text) RETURNS void LANGUAGE plpgsql AS $$
DECLARE v_cat uuid; v_steps uuid;
BEGIN
  SELECT id INTO v_cat FROM public.planning_categories WHERE relationship_id = pg_temp.rel() AND seed_key = 'goals';
  PERFORM pg_temp.as_user(pg_temp.a());
  PERFORM public.create_planning_entry(p_entry, v_cat, p_title, true, 'GHS');
  PERFORM pg_temp.no_user();
  INSERT INTO fx_text VALUES (p_title);
  SELECT id INTO v_steps FROM public.planning_blocks
   WHERE entry_id = p_entry AND block_type = 'checklist' AND deleted_at IS NULL ORDER BY sort_key, id LIMIT 1;
  DELETE FROM public.planning_block_items WHERE block_id = v_steps;
  FOR i IN 1..10 LOOP
    PERFORM pg_temp.item(v_steps, p_title || ' step ' || i, NULL, NULL);
  END LOOP;
END $$;

-- G1 a goal behind: each opted-in partner gets one nudge.
DO $$
DECLARE r public.scheduled_notifications;
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.make_goal(pg_temp.id('g-run'), 'Run zq7 10k');
  PERFORM pg_temp.goal_state(pg_temp.id('g-run'), 2, DATE '2026-12-24');
  UPDATE public.notification_settings SET planning_goal_nudges = true WHERE user_id IN (pg_temp.a(), pg_temp.b());
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 08:30Z');
  PERFORM pg_temp.want('G1 A', pg_temp.goal_pushes(pg_temp.a())::text, '1');
  PERFORM pg_temp.want('G1 B', pg_temp.goal_pushes(pg_temp.b())::text, '1');
  SELECT * INTO r FROM public.scheduled_notifications WHERE user_id = pg_temp.a() AND source_key LIKE 'planning_goal:%';
  PERFORM pg_temp.want('G1 type', r.metadata->>'type', 'planning_entry');
  PERFORM pg_temp.want('G1 title', r.metadata->>'title', 'Your goal');
  PERFORM pg_temp.want('G1 body', r.metadata->>'body', 'A small step this week would get it back on pace.');
  PERFORM pg_temp.want('G1 entry_id', r.metadata->>'entry_id', pg_temp.id('g-run')::text);
  PERFORM pg_temp.want('G1 relationship_id', r.metadata->>'relationship_id', pg_temp.rel()::text);
  PERFORM pg_temp.want('G1 key', r.source_key, 'planning_goal:' || pg_temp.a() || ':2026-12-03');
  PERFORM pg_temp.want('G1 ledger week', (SELECT period FROM public.planning_reminder_log
    WHERE kind = 'goal' AND user_id = pg_temp.a()), '2026-49');
  PERFORM pg_temp.want('G1 no to-do push', pg_temp.todo_pushes(pg_temp.a())::text, '0');
END $$;

-- G2 default off: B not opted in -> nothing for B.
DO $$
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.goal_state(pg_temp.id('g-run'), 2, DATE '2026-12-24');
  UPDATE public.notification_settings SET planning_goal_nudges = true WHERE user_id = pg_temp.a();
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 08:30Z');
  PERFORM pg_temp.want('G2 A', pg_temp.goal_pushes(pg_temp.a())::text, '1');
  PERFORM pg_temp.want('G2 B default off', pg_temp.goal_pushes(pg_temp.b())::text, '0');
END $$;

-- G8 (Planning Round 5 Task 2): a habit gets no nudge (no guilt). A habit
-- bar sorted first is passed over for the goal's first non-habit bar; a
-- goal whose only bar is a habit gets nothing. Undone afterwards.
DO $$
DECLARE v_prog uuid;
BEGIN
  BEGIN
    PERFORM pg_temp.reset();
    PERFORM pg_temp.goal_state(pg_temp.id('g-run'), 2, DATE '2026-12-24');
    UPDATE public.notification_settings SET planning_goal_nudges = true WHERE user_id IN (pg_temp.a(), pg_temp.b());
    SELECT id INTO v_prog FROM public.planning_blocks
     WHERE entry_id = pg_temp.id('g-run') AND block_type = 'progress' AND deleted_at IS NULL;
    INSERT INTO public.planning_blocks (id, relationship_id, entry_id, block_type, sort_key, payload, target_minor)
    VALUES (pg_temp.id('g-run habit'), pg_temp.rel(), pg_temp.id('g-run'), 'progress', '0', '{"mode":"habit"}', 3);
    PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 08:30Z');
    PERFORM pg_temp.want('G8 habit first, numeric still nudged A', pg_temp.goal_pushes(pg_temp.a())::text, '1');
    PERFORM pg_temp.reset();
    PERFORM pg_temp.goal_state(pg_temp.id('g-run'), 2, DATE '2026-12-24');
    UPDATE public.notification_settings SET planning_goal_nudges = true WHERE user_id IN (pg_temp.a(), pg_temp.b());
    -- 1 of 7 this week would read as "behind" if a habit were paced.
    UPDATE public.planning_blocks SET payload = '{"mode":"habit"}', target_minor = 7 WHERE id = v_prog;
    INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, amount_minor, counts_for, created_by)
    VALUES (pg_temp.id('g-run mark'), pg_temp.rel(), v_prog, 'm', 1, (now() AT TIME ZONE 'UTC')::date, pg_temp.a());
    PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 08:30Z');
    PERFORM pg_temp.want('G8 only habits: no nudge A', pg_temp.goal_pushes(pg_temp.a())::text, '0');
    PERFORM pg_temp.want('G8 only habits: no nudge B', pg_temp.goal_pushes(pg_temp.b())::text, '0');
    RAISE EXCEPTION 'pg_temp_undo';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'pg_temp_undo' THEN RAISE; END IF;
  END;
END $$;

-- G3 weekly: 12-03 (week 49) one each; 12-04 and 12-06 (week 49) none
-- more; 12-07 (week 50, still behind) one more each.
DO $$
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.goal_state(pg_temp.id('g-run'), 2, DATE '2026-12-24');
  UPDATE public.notification_settings SET planning_goal_nudges = true WHERE user_id IN (pg_temp.a(), pg_temp.b());
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 08:30Z');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-04 08:30Z');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-06 08:30Z');
  PERFORM pg_temp.want('G3 week 49 A', pg_temp.goal_pushes(pg_temp.a())::text, '1');
  PERFORM pg_temp.want('G3 week 49 B', pg_temp.goal_pushes(pg_temp.b())::text, '1');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-07 08:30Z');
  PERFORM pg_temp.want('G3 week 50 A', pg_temp.goal_pushes(pg_temp.a())::text, '2');
  PERFORM pg_temp.want('G3 week 50 B', pg_temp.goal_pushes(pg_temp.b())::text, '2');
END $$;

-- G4 not behind: on track, ahead, not started, overdue, due today, reached.
DO $$
DECLARE
  v_done int;
  v_target date;
  v_label text;
BEGIN
  FOR v_label, v_done, v_target IN VALUES
    ('on track', 4, DATE '2026-12-20'),     -- needed 15, 17 left, margin 4
    ('ahead', 8, DATE '2026-12-24'),        -- needed 3, 21 left
    ('not started', 0, DATE '2026-12-24'),
    ('overdue', 2, DATE '2026-12-01'),
    ('due today', 2, DATE '2026-12-03'),
    ('reached', 10, DATE '2026-12-24') LOOP
    PERFORM pg_temp.reset();
    PERFORM pg_temp.goal_state(pg_temp.id('g-run'), v_done, v_target);
    UPDATE public.notification_settings SET planning_goal_nudges = true WHERE user_id IN (pg_temp.a(), pg_temp.b());
    PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 08:30Z');
    PERFORM pg_temp.want('G4 ' || v_label || ' A', pg_temp.goal_pushes(pg_temp.a())::text, '0');
    PERFORM pg_temp.want('G4 ' || v_label || ' B', pg_temp.goal_pushes(pg_temp.b())::text, '0');
  END LOOP;
END $$;

-- G5 one a day: two goals behind for A -> 12-03 the earlier target date,
-- 12-04 the other.
DO $$
DECLARE v_first text; v_second text;
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.make_goal(pg_temp.id('g-save'), 'Save zq7 for a car');
  PERFORM pg_temp.goal_state(pg_temp.id('g-run'), 2, DATE '2026-12-24');
  PERFORM pg_temp.goal_state(pg_temp.id('g-save'), 2, DATE '2026-12-31');   -- needed 40 > 28
  UPDATE public.notification_settings SET planning_goal_nudges = true WHERE user_id = pg_temp.a();
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 08:30Z');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 09:30Z');
  PERFORM pg_temp.want('G5 one on 12-03', pg_temp.goal_pushes(pg_temp.a())::text, '1');
  SELECT metadata->>'entry_id' INTO v_first FROM public.scheduled_notifications
   WHERE user_id = pg_temp.a() AND source_key = 'planning_goal:' || pg_temp.a() || ':2026-12-03';
  PERFORM pg_temp.want('G5 the earlier target first', v_first, pg_temp.id('g-run')::text);
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-04 08:30Z');
  PERFORM pg_temp.want('G5 one more on 12-04', pg_temp.goal_pushes(pg_temp.a())::text, '2');
  SELECT metadata->>'entry_id' INTO v_second FROM public.scheduled_notifications
   WHERE user_id = pg_temp.a() AND source_key = 'planning_goal:' || pg_temp.a() || ':2026-12-04';
  PERFORM pg_temp.want('G5 then the other', v_second, pg_temp.id('g-save')::text);
  UPDATE public.planning_entries SET deleted_at = now() WHERE id = pg_temp.id('g-save');
END $$;

-- G6 quiet: A nothing, B still.
DO $$
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.goal_state(pg_temp.id('g-run'), 2, DATE '2026-12-24');
  UPDATE public.notification_settings SET planning_goal_nudges = true WHERE user_id IN (pg_temp.a(), pg_temp.b());
  INSERT INTO public.quiet_states (user_id, kind, started_at, until)
  VALUES (pg_temp.a(), 'loss', TIMESTAMPTZ '2026-12-01 08:00Z', TIMESTAMPTZ '2026-12-20 08:00Z');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 08:30Z');
  PERFORM pg_temp.want('G6 A quiet', pg_temp.goal_pushes(pg_temp.a())::text, '0');
  PERFORM pg_temp.want('G6 B', pg_temp.goal_pushes(pg_temp.b())::text, '1');
END $$;

-- G7 not a goals plan: a behind progress bar in a Trips plan -> nothing.
DO $$
DECLARE i int;
BEGIN
  PERFORM pg_temp.reset();
  UPDATE public.planning_entries SET deleted_at = now() WHERE id = pg_temp.id('g-run');
  PERFORM pg_temp.as_user(pg_temp.a());
  PERFORM public.create_planning_entry(pg_temp.id('e-marathon'), pg_temp.id('cat-trips'), 'Marathon zq7 prep', false, 'GHS');
  PERFORM public.add_planning_block(pg_temp.id('b-m-progress'), pg_temp.id('e-marathon'), 'progress', '{"mode":"checklist"}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b-m-date'), pg_temp.id('e-marathon'), 'date', '{}'::jsonb, DATE '2026-12-24', NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b-m-steps'), pg_temp.id('e-marathon'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  INSERT INTO fx_text VALUES ('Marathon zq7 prep');
  FOR i IN 1..10 LOOP
    PERFORM pg_temp.item(pg_temp.id('b-m-steps'), 'Marathon zq7 step ' || i, NULL, NULL);
  END LOOP;
  PERFORM pg_temp.goal_state(pg_temp.id('e-marathon'), 2, DATE '2026-12-24');
  PERFORM pg_temp.want('G7 the bar is behind by the rule', public.planning_goal_behind_pace(
    ((public.planning_v2_block_computed(b))->>'done')::bigint, ((public.planning_v2_block_computed(b))->>'total')::bigint,
    ((public.planning_v2_block_computed(b))->>'started_on')::date, ((public.planning_v2_block_computed(b))->>'target_date')::date,
    DATE '2026-12-03')::text, 'true')
  FROM public.planning_blocks b WHERE b.id = pg_temp.id('b-m-progress');
  UPDATE public.notification_settings SET planning_goal_nudges = true WHERE user_id IN (pg_temp.a(), pg_temp.b());
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 08:30Z');
  PERFORM pg_temp.want('G7 A', pg_temp.goal_pushes(pg_temp.a())::text, '0');
  PERFORM pg_temp.want('G7 B', pg_temp.goal_pushes(pg_temp.b())::text, '0');
END $$;

-- Fix pass (review I-1): the goal branch's own exclusions. "Hike the
-- ridge": a live, behind goal (2 of 10 since 11-23, due 12-24); both
-- partners opted in. Each case runs in an undo sub-block.
CREATE FUNCTION pg_temp.hike_ready() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.goal_state(pg_temp.id('g-hike'), 2, DATE '2026-12-24');
  UPDATE public.notification_settings SET planning_goal_nudges = true
   WHERE user_id IN (pg_temp.a(), pg_temp.b());
END $$;
DO $$
BEGIN
  UPDATE public.planning_entries SET deleted_at = now() WHERE id = pg_temp.id('e-marathon');
  PERFORM pg_temp.make_goal(pg_temp.id('g-hike'), 'Hike zq7 the ridge');
  -- Control: live and behind -> one nudge each.
  PERFORM pg_temp.hike_ready();
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 08:30Z');
  PERFORM pg_temp.want('G8 control A', pg_temp.goal_pushes(pg_temp.a())::text, '1');
  PERFORM pg_temp.want('G8 control B', pg_temp.goal_pushes(pg_temp.b())::text, '1');
END $$;

-- G8 an inactive couple: paused, ended, chat archived -> no goal nudges.
DO $$
DECLARE v_case text;
BEGIN
  FOREACH v_case IN ARRAY ARRAY['paused', 'ended', 'chat_archived'] LOOP
    PERFORM pg_temp.hike_ready();
    BEGIN
      IF v_case = 'chat_archived' THEN
        UPDATE public.relationships SET chat_archived_at = now(), chat_archived_reason = 'manual_end'
         WHERE id = pg_temp.rel();
      ELSE
        UPDATE public.relationships SET status = v_case WHERE id = pg_temp.rel();
      END IF;
      PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 08:30Z');
      PERFORM pg_temp.want('G8 ' || v_case || ' A', pg_temp.goal_pushes(pg_temp.a())::text, '0');
      PERFORM pg_temp.want('G8 ' || v_case || ' B', pg_temp.goal_pushes(pg_temp.b())::text, '0');
      PERFORM pg_temp.undo();
    EXCEPTION WHEN raise_exception THEN
      IF SQLERRM <> 'pg_temp_undo' THEN RAISE; END IF;
    END;
  END LOOP;
END $$;

-- G9 a dead goal: done, put away, hidden category, deleted progress bar.
DO $$
DECLARE v_case text;
BEGIN
  FOREACH v_case IN ARRAY ARRAY['done', 'put away', 'hidden category', 'deleted progress'] LOOP
    PERFORM pg_temp.hike_ready();
    BEGIN
      IF v_case = 'done' THEN
        UPDATE public.planning_entries SET status = 'done' WHERE id = pg_temp.id('g-hike');
      ELSIF v_case = 'put away' THEN
        PERFORM pg_temp.as_user(pg_temp.a());
        PERFORM public.put_planning_entry_away(pg_temp.id('g-hike'));
        PERFORM pg_temp.no_user();
      ELSIF v_case = 'hidden category' THEN
        UPDATE public.planning_categories SET hidden_at = now()
         WHERE relationship_id = pg_temp.rel() AND seed_key = 'goals';
      ELSE
        UPDATE public.planning_blocks SET deleted_at = now()
         WHERE entry_id = pg_temp.id('g-hike') AND block_type = 'progress';
      END IF;
      PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 08:30Z');
      PERFORM pg_temp.want('G9 ' || v_case || ' A', pg_temp.goal_pushes(pg_temp.a())::text, '0');
      PERFORM pg_temp.want('G9 ' || v_case || ' B', pg_temp.goal_pushes(pg_temp.b())::text, '0');
      PERFORM pg_temp.undo();
    EXCEPTION WHEN raise_exception THEN
      IF SQLERRM <> 'pg_temp_undo' THEN RAISE; END IF;
    END;
  END LOOP;
END $$;

-- G10 an open account hold: no goal nudge for A; B still.
DO $$
BEGIN
  PERFORM pg_temp.hike_ready();
  INSERT INTO public.account_holds (user_id, kind) VALUES (pg_temp.a(), 'age_review');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 08:30Z');
  PERFORM pg_temp.want('G10 A on hold', pg_temp.goal_pushes(pg_temp.a())::text, '0');
  PERFORM pg_temp.want('G10 B', pg_temp.goal_pushes(pg_temp.b())::text, '1');
END $$;

-- C22 (review I-2) an item assigned to someone outside the couple: rule 6
-- treats it as unassigned -> both partners, never the outsider.
DO $$
DECLARE n int;
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Outsider zq7 task', pg_temp.c(), DATE '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM pg_temp.want('C22 A', pg_temp.todo_pushes(pg_temp.a())::text, '1');
  PERFORM pg_temp.want('C22 B', pg_temp.todo_pushes(pg_temp.b())::text, '1');
  PERFORM pg_temp.want('C22 C (not a member)', pg_temp.todo_pushes(pg_temp.c())::text, '0');
  PERFORM pg_temp.want('C22 D', pg_temp.todo_pushes(pg_temp.d())::text, '0');
  SELECT count(*) INTO n FROM public.scheduled_notifications
   WHERE user_id IN (pg_temp.c(), pg_temp.d()) AND metadata->>'relationship_id' = pg_temp.rel()::text;
  PERFORM pg_temp.want('C22 nothing of the couple reaches outsiders', n::text, '0');
END $$;

-- C23 (review M-7) keys and periods don't depend on the session DateStyle.
DO $$
DECLARE
  v_style text := current_setting('datestyle');
  v_key text;
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Datestyle zq7 task', pg_temp.a(), DATE '2026-12-10');
  PERFORM set_config('datestyle', 'SQL, DMY', true);
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  PERFORM set_config('datestyle', 'German', true);
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:45Z');
  PERFORM set_config('datestyle', v_style, true);
  PERFORM pg_temp.want('C23 one push across date styles', pg_temp.todo_pushes(pg_temp.a())::text, '1');
  SELECT source_key INTO v_key FROM public.scheduled_notifications
   WHERE user_id = pg_temp.a() AND source_key LIKE 'planning_todo:%';
  PERFORM pg_temp.want('C23 to-do key', v_key, 'planning_todo:' || pg_temp.a() || ':2026-12-10');
  PERFORM pg_temp.want('C23 to-do ledger', (SELECT count(*) FROM public.planning_reminder_log
    WHERE kind = 'todo' AND user_id = pg_temp.a())::text, '1');

  PERFORM pg_temp.hike_ready();
  PERFORM set_config('datestyle', 'SQL, DMY', true);
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 08:30Z');
  PERFORM set_config('datestyle', 'Postgres, MDY', true);
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-03 09:30Z');
  PERFORM set_config('datestyle', v_style, true);
  PERFORM pg_temp.want('C23 one goal push across date styles', pg_temp.goal_pushes(pg_temp.a())::text, '1');
  SELECT source_key INTO v_key FROM public.scheduled_notifications
   WHERE user_id = pg_temp.a() AND source_key LIKE 'planning_goal:%';
  PERFORM pg_temp.want('C23 goal key', v_key, 'planning_goal:' || pg_temp.a() || ':2026-12-03');
  PERFORM pg_temp.want('C23 goal ledger week', (SELECT period FROM public.planning_reminder_log
    WHERE kind = 'goal' AND user_id = pg_temp.a()), '2026-49');
END $$;

-- C24 (final review I-1) a group in one plan opens that plan: two Home &
-- bills Expenses lines due tomorrow -> planning_entry for the bills plan,
-- with no item_id (more than one item).
DO $$
DECLARE r public.scheduled_notifications;
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.as_user(pg_temp.a());
  PERFORM public.save_planning_rich_item(gen_random_uuid(), pg_temp.id('b-house-exp'), NULL,
    '{"label":"Water line zq7","amount_minor":100,"due_date":"2026-12-11"}'::jsonb, NULL);
  PERFORM public.save_planning_rich_item(gen_random_uuid(), pg_temp.id('b-house-exp'), NULL,
    '{"label":"Power line zq7","amount_minor":100,"due_date":"2026-12-11"}'::jsonb, NULL);
  PERFORM pg_temp.no_user();
  INSERT INTO fx_text VALUES ('Water line zq7'), ('Power line zq7');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  r := pg_temp.todo_row(pg_temp.a());
  PERFORM pg_temp.want('C24 type', r.metadata->>'type', 'planning_entry');
  PERFORM pg_temp.want('C24 entry_id', r.metadata->>'entry_id', pg_temp.id('e-house')::text);
  PERFORM pg_temp.want('C24 no item_id', (r.metadata ? 'item_id')::text, 'false');
  PERFORM pg_temp.want('C24 relationship_id', r.metadata->>'relationship_id', pg_temp.rel()::text);
  PERFORM pg_temp.want('C24 body', r.metadata->>'body', '2 things are due tomorrow.');
  PERFORM pg_temp.want('C24 title', r.metadata->>'title', 'To-dos');
  PERFORM pg_temp.want('C24 B the same', (pg_temp.todo_row(pg_temp.b())).metadata->>'type', 'planning_entry');
  -- Two checklist items in one plan, today: the same.
  PERFORM pg_temp.reset();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Pack zq7 shoes', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Pack zq7 hats', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  r := pg_temp.todo_row(pg_temp.a());
  PERFORM pg_temp.want('C24 checklist type', r.metadata->>'type', 'planning_entry');
  PERFORM pg_temp.want('C24 checklist entry_id', r.metadata->>'entry_id', pg_temp.id('e-lisbon')::text);
  PERFORM pg_temp.want('C24 checklist no item_id', (r.metadata ? 'item_id')::text, 'false');
  PERFORM pg_temp.want('C24 checklist body', r.metadata->>'body', '2 things are due today.');
END $$;

-- C25 (final review I-1) a group across plans opens the To-dos list: a
-- Lisbon to-do today and a Home & bills line tomorrow -> planning_todos,
-- no entry_id, no item_id.
DO $$
DECLARE r public.scheduled_notifications;
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Call the hotel zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.as_user(pg_temp.a());
  PERFORM public.save_planning_rich_item(gen_random_uuid(), pg_temp.id('b-house-exp'), NULL,
    '{"label":"Internet line zq7","amount_minor":100,"due_date":"2026-12-11"}'::jsonb, NULL);
  PERFORM pg_temp.no_user();
  INSERT INTO fx_text VALUES ('Internet line zq7');
  PERFORM pg_temp.run(TIMESTAMPTZ '2026-12-10 08:30Z');
  r := pg_temp.todo_row(pg_temp.a());
  PERFORM pg_temp.want('C25 type', r.metadata->>'type', 'planning_todos');
  PERFORM pg_temp.want('C25 no entry_id', (r.metadata ? 'entry_id')::text, 'false');
  PERFORM pg_temp.want('C25 no item_id', (r.metadata ? 'item_id')::text, 'false');
  PERFORM pg_temp.want('C25 body', r.metadata->>'body', '1 thing due today, 1 tomorrow.');
  -- The list it opens holds both: the to-do and the bill (kind 'bill').
  PERFORM pg_temp.as_user(pg_temp.a());
  PERFORM pg_temp.want('C25 the list holds both',
    (SELECT string_agg(x->>'kind', ',' ORDER BY x->>'kind')
       FROM jsonb_array_elements(public.list_planning_todos(pg_temp.rel())->'todos') x
      WHERE x->>'due_date' IS NOT NULL), 'bill,todo');
  PERFORM pg_temp.no_user();
  -- B gets only the unassigned bill: one item, the plan at it.
  r := pg_temp.todo_row(pg_temp.b());
  PERFORM pg_temp.want('C25 B single', r.metadata->>'type', 'planning_entry');
  PERFORM pg_temp.want('C25 B plan', r.metadata->>'entry_id', pg_temp.id('e-house')::text);
END $$;

-- C26 (final review I-1) the invariant: a reminder's tap lands on a screen
-- that holds every item it mentions. For every to-do push queued in a
-- mixed morning (checklist items across plans, unassigned and assigned
-- Home & bills lines, an item given to someone outside the couple):
-- planning_todos -> every item of the push (its ledger rows) is in the
-- recipient's list_planning_todos under Mine (assigned to them or
-- unassigned); planning_entry -> every item is in that plan.
DO $$
DECLARE
  v_now constant timestamptz := TIMESTAMPTZ '2026-12-10 08:30Z';
  v_bill uuid := gen_random_uuid();
  p record;
  v jsonb;
  v_items uuid[];
  v_mine uuid[];
  n_todos int := 0;
  n_entry int := 0;
BEGIN
  PERFORM pg_temp.reset();
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Book a taxi zq7', pg_temp.a(), DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Print tickets zq7', NULL, DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Kofi packs zq7', pg_temp.b(), DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-lisbon'), 'Outsider errand zq7', pg_temp.c(), DATE '2026-12-10');
  PERFORM pg_temp.item(pg_temp.id('b-house'), 'Fix the tap zq7', pg_temp.a(), DATE '2026-12-11');
  PERFORM pg_temp.as_user(pg_temp.a());
  PERFORM public.save_planning_rich_item(v_bill, pg_temp.id('b-house-exp'), NULL,
    '{"label":"Rates line zq7","amount_minor":100,"due_date":"2026-12-11"}'::jsonb, NULL);
  PERFORM public.save_planning_rich_item(gen_random_uuid(), pg_temp.id('b-house-exp'), NULL,
    '{"label":"Gas line zq7","amount_minor":100,"due_date":"2026-12-11"}'::jsonb, NULL);
  PERFORM pg_temp.no_user();
  -- One line given to Kofi (an expense line carries the item's owner as is).
  UPDATE public.planning_block_items SET assigned_to = pg_temp.b() WHERE id = v_bill;
  INSERT INTO fx_text VALUES ('Rates line zq7'), ('Gas line zq7');
  PERFORM pg_temp.run(v_now);

  FOR p IN
    SELECT user_id, metadata FROM public.scheduled_notifications
     WHERE user_id IN (pg_temp.a(), pg_temp.b()) AND source_key LIKE 'planning_todo:%'
  LOOP
    SELECT array_agg(l.subject_id) INTO v_items FROM public.planning_reminder_log l
     WHERE l.kind = 'todo' AND l.user_id = p.user_id AND l.sent_at = v_now;
    IF coalesce(cardinality(v_items), 0) = 0 THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: C26 a push with no ledger items';
    END IF;
    IF p.metadata->>'type' = 'planning_todos' THEN
      n_todos := n_todos + 1;
      PERFORM pg_temp.as_user(p.user_id);
      v := public.list_planning_todos(pg_temp.rel());
      PERFORM pg_temp.no_user();
      SELECT coalesce(array_agg((x->>'id')::uuid), '{}') INTO v_mine
        FROM jsonb_array_elements(v->'todos') x
       WHERE x->>'assigned_to' IS NULL OR x->>'assigned_to' = p.user_id::text;
      IF NOT v_mine @> v_items THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED: C26 % pushed items missing from Mine: %', p.user_id,
          (SELECT array_agg(i) FROM unnest(v_items) i WHERE NOT i = ANY(v_mine));
      END IF;
    ELSE
      n_entry := n_entry + 1;
      IF EXISTS (SELECT 1 FROM public.planning_block_items i
                   JOIN public.planning_blocks b ON b.id = i.block_id
                  WHERE i.id = ANY(v_items) AND b.entry_id::text <> p.metadata->>'entry_id') THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED: C26 a planning_entry push names an item of another plan';
      END IF;
    END IF;
  END LOOP;
  -- Both partners have cross-plan mornings here: the list branch ran.
  PERFORM pg_temp.want('C26 planning_todos pushes checked', n_todos::text, '2');
END $$;

-- C18 no item text or plan title in any push queued above (I3).
DO $$
DECLARE v_bad text;
BEGIN
  PERFORM pg_temp.reset_pushes();
  IF (SELECT count(*) FROM seen_meta) < 20 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: C18 saw only % pushes', (SELECT count(*) FROM seen_meta);
  END IF;
  SELECT f.t INTO v_bad FROM seen_meta s JOIN fx_text f ON position(f.t IN s.m::text) > 0 LIMIT 1;
  IF v_bad IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: C18 a push carries "%"', v_bad;
  END IF;
  -- The distinctive marker in every fixture text never reaches a push.
  IF EXISTS (SELECT 1 FROM seen_meta WHERE m::text LIKE '%zq7%') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: C18 a push carries fixture text';
  END IF;
END $$;

-- P1 privileges: the job and its helpers are the service role's only.
DO $$
DECLARE
  f text;
BEGIN
  FOREACH f IN ARRAY ARRAY['public.planning_enqueue_reminders(timestamptz)',
                           'public.planning_reminder_window_ok(uuid,text,timestamptz)',
                           'public.planning_todo_reminder_body(integer,integer)'] LOOP
    PERFORM pg_temp.want('P1 authenticated ' || f, has_function_privilege('authenticated', f, 'EXECUTE')::text, 'false');
    PERFORM pg_temp.want('P1 anon ' || f, has_function_privilege('anon', f, 'EXECUTE')::text, 'false');
    PERFORM pg_temp.want('P1 service_role ' || f, has_function_privilege('service_role', f, 'EXECUTE')::text, 'true');
  END LOOP;
END $$;

-- P2 the cron job: exactly one, every 15 minutes.
DO $$
BEGIN
  PERFORM pg_temp.want('P2 one job', (SELECT count(*) FROM cron.job WHERE jobname = 'planning_reminders')::text, '1');
  PERFORM pg_temp.want('P2 schedule', (SELECT schedule FROM cron.job WHERE jobname = 'planning_reminders'), '*/15 * * * *');
END $$;

-- The copy table (planning_todo_reminder_body).
DO $$
BEGIN
  PERFORM pg_temp.want('copy 1/0', public.planning_todo_reminder_body(1, 0), '1 thing is due today.');
  PERFORM pg_temp.want('copy 4/0', public.planning_todo_reminder_body(4, 0), '4 things are due today.');
  PERFORM pg_temp.want('copy 0/1', public.planning_todo_reminder_body(0, 1), '1 thing is due tomorrow.');
  PERFORM pg_temp.want('copy 0/2', public.planning_todo_reminder_body(0, 2), '2 things are due tomorrow.');
  PERFORM pg_temp.want('copy 3/1', public.planning_todo_reminder_body(3, 1), '3 things due today, 1 tomorrow.');
  PERFORM pg_temp.want('copy 1/2', public.planning_todo_reminder_body(1, 2), '1 thing due today, 2 tomorrow.');
END $$;

-- C21 the prune (Task 5): to-do rows for a checked, deleted or gone item
-- and goal rows older than 21 days go; a live item's row stays.
DO $$
DECLARE v_live uuid; v_checked uuid; v_deleted uuid; n int;
BEGIN
  PERFORM pg_temp.reset();
  v_live := pg_temp.item(pg_temp.id('b-lisbon'), 'Prune live zq7', pg_temp.a(), DATE '2026-12-10');
  v_checked := pg_temp.item(pg_temp.id('b-lisbon'), 'Prune checked zq7', pg_temp.a(), DATE '2026-12-10');
  v_deleted := pg_temp.item(pg_temp.id('b-lisbon'), 'Prune deleted zq7', pg_temp.a(), DATE '2026-12-10');
  UPDATE public.planning_block_items SET checked_at = now(), checked_by = pg_temp.a() WHERE id = v_checked;
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = v_deleted;
  INSERT INTO public.planning_reminder_log (kind, subject_id, user_id, period, sent_at) VALUES
    ('todo', v_live, pg_temp.a(), '', now() - interval '40 days'),
    ('todo', v_checked, pg_temp.a(), '', now()),
    ('goal', pg_temp.id('g-run'), pg_temp.a(), '2026-45', now() - interval '30 days');
  n := public.planning_reminder_log_prune();
  PERFORM pg_temp.want('C21 returns 2', n::text, '2');
  PERFORM pg_temp.want('C21 only the live row stays',
    (SELECT string_agg(subject_id::text, ',') FROM public.planning_reminder_log), v_live::text);
  -- Soft-deleted and gone items, and a fresh goal row.
  INSERT INTO public.planning_reminder_log (kind, subject_id, user_id, period, sent_at) VALUES
    ('todo', v_deleted, pg_temp.a(), '', now()),
    ('todo', gen_random_uuid(), pg_temp.a(), '', now()),
    ('goal', pg_temp.id('g-run'), pg_temp.a(), '2026-49', now() - interval '20 days');
  n := public.planning_reminder_log_prune();
  PERFORM pg_temp.want('C21 deleted and gone items', n::text, '2');
  PERFORM pg_temp.want('C21 a 20-day goal row stays', (SELECT count(*) FROM public.planning_reminder_log
    WHERE kind = 'goal')::text, '1');
  PERFORM pg_temp.want('C21 authenticated',
    has_function_privilege('authenticated', 'public.planning_reminder_log_prune()', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('C21 anon',
    has_function_privilege('anon', 'public.planning_reminder_log_prune()', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('C21 service_role',
    has_function_privilege('service_role', 'public.planning_reminder_log_prune()', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('C21 cron', (SELECT count(*) || ' ' || min(schedule) FROM cron.job
    WHERE jobname = 'planning_reminder_log_prune'), '1 29 3 * * *');
END $$;

ROLLBACK;
\echo 'planning reminders job contracts: PASS'
