-- supabase/tests/planning_bill_repeat_contracts.sql
-- Round 6 Task 2 (docs/superpowers/plans/2026-12-05-planning-workspace-round6.md):
-- bills repeat monthly. Paying a repeating expense line records that month
-- with its money and moves the line exactly one month on (no skipping);
-- split balances count paid months only; undo removes the month; existing
-- open dated Home & bills lines are migrated (ticked ones stay one-off). (The day-before reminder across
-- months is case C5b in planning_reminders_job_contracts.sql.)
-- One BEGIN ... ROLLBACK. attune_spec3a only.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.try(p_user uuid, p_sql text) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_h text; v_m text;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  EXECUTE p_sql;
  PERFORM pg_temp.no_user();
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_h = PG_EXCEPTION_HINT, v_m = MESSAGE_TEXT;
  PERFORM pg_temp.no_user();
  RETURN v_m || ' ' || coalesce(v_h, '');
END $$;
CREATE FUNCTION pg_temp.save(p_user uuid, p_id uuid, p_blk uuid, p_fields jsonb) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb; v_ver int;
BEGIN
  SELECT version INTO v_ver FROM public.planning_block_items WHERE id = p_id;
  PERFORM pg_temp.as_user(p_user);
  v := public.save_planning_rich_item(p_id, p_blk, v_ver, p_fields, NULL);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.tick(p_user uuid, p_id uuid, p_on boolean, p_due date) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.set_planning_block_item_checked(p_id, p_on, gen_random_uuid(), p_due);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.due(p_id uuid) RETURNS text LANGUAGE sql AS $$
  SELECT due_date::text FROM public.planning_block_items WHERE id = p_id $$;
CREATE FUNCTION pg_temp.net(p_entry uuid) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(public.planning_v2_split_net(p_entry) ->> 'GHS', '0') $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('br1'); v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_o jsonb; v_r text;
        v_rent uuid := pg_temp.id('br1 rent'); v_jan uuid := pg_temp.id('br1 jan'); v_plain uuid := pg_temp.id('br1 plain');
        v_pct uuid := pg_temp.id('br1 pct'); v_x uuid := pg_temp.id('br1 x'); v_ev int; v_new uuid;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (v_a, v_b);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'br1 bills', 'home_bills'), 'br1 plan');
  UPDATE public.planning_entries SET currency = 'GHS' WHERE id = v_e;
  v_blk := pg_temp.block(v_rel, v_e, 'br1 exp', 'expenses');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.set_planning_entry_split(v_e, true);
  PERFORM pg_temp.no_user();
  v_o := pg_temp.save(v_a, v_rent, v_blk, jsonb_build_object('label', 'Rent', 'amount_minor', 150000,
    'paid_by', v_a, 'due_date', '2026-11-01', 'repeat', '{"freq":"monthly"}'::jsonb));
  PERFORM pg_temp.want('rule', v_o ->> 'repeat_rule', '{"freq": "monthly", "anchor_day": 1}');
  -- Only monthly.
  v_r := pg_temp.try(v_a, format('SELECT public.save_planning_rich_item(%L, %L, NULL, %L::jsonb, NULL)',
    gen_random_uuid(), v_blk, '{"label":"x","amount_minor":1,"repeat":{"freq":"weekly"}}'));
  PERFORM pg_temp.want('weekly refused', (v_r LIKE '%"repeat"%')::text, 'true');
  -- A repeat with no due date gets today.
  v_o := pg_temp.save(v_a, v_x, v_blk, '{"label":"Water","amount_minor":100,"repeat":{"freq":"monthly"}}');
  PERFORM pg_temp.want('repeat gives a date', v_o ->> 'due_date', public.planning_v2_local_today(v_a)::text);
  PERFORM pg_temp.save(v_a, v_x, v_blk, '{"label":"Water","amount_minor":100,"repeat":null}');
  -- Before any payment the repeating line adds nothing to the balance.
  PERFORM pg_temp.want('open line not in net', pg_temp.net(v_e), '0');
  v_ev := (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel);
  -- no_skipped_month: November paid (late) -> December, not later.
  v_o := pg_temp.tick(v_b, v_rent, true, '2026-11-01');
  PERFORM pg_temp.want('nov paid -> dec', pg_temp.due(v_rent), '2026-12-01');
  PERFORM pg_temp.want('open again', v_o ->> 'checked_at', NULL);
  PERFORM pg_temp.want('last_done due', v_o -> 'last_done' ->> 'due_date', '2026-11-01');
  PERFORM pg_temp.want('snapshot', (SELECT amount_minor || '/' || paid_by FROM public.planning_item_occurrences
    WHERE item_id = v_rent AND due_date = '2026-11-01'), '150000/' || v_a);
  PERFORM pg_temp.want('net one month', pg_temp.net(v_e), '75000');
  v_o := pg_temp.tick(v_a, v_rent, true, '2026-12-01');
  PERFORM pg_temp.want('dec paid -> jan', pg_temp.due(v_rent), '2027-01-01');
  PERFORM pg_temp.want('net two months', pg_temp.net(v_e), '150000');
  v_o := pg_temp.tick(v_b, v_rent, true, '2026-11-01');
  PERFORM pg_temp.want('stale tick noop', v_o ->> 'noop', 'true');
  PERFORM pg_temp.want('stale tick no move', pg_temp.due(v_rent), '2027-01-01');
  PERFORM pg_temp.want('paying records no activity',
    (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel)::text, v_ev::text);
  -- undo_removes_the_month (A's own tick, within 10 minutes).
  v_o := pg_temp.tick(v_a, v_rent, false, NULL);
  PERFORM pg_temp.want('undo date back', pg_temp.due(v_rent), '2026-12-01');
  PERFORM pg_temp.want('undo net', pg_temp.net(v_e), '75000');
  PERFORM pg_temp.want('audit paid,paid,unpaid', (SELECT string_agg(action, ',' ORDER BY created_at)
    FROM public.planning_expense_events WHERE item_id = v_rent AND action IN ('paid', 'unpaid')), 'paid,paid,unpaid');
  PERFORM pg_temp.want('audit snapshot', (SELECT after ->> 'amount_minor' FROM public.planning_expense_events
    WHERE item_id = v_rent AND action = 'paid' ORDER BY created_at LIMIT 1), '150000');
  -- A plain line still counts as today.
  PERFORM pg_temp.save(v_a, v_plain, v_blk, jsonb_build_object('label', 'Sofa', 'amount_minor', 1000, 'paid_by', v_b));
  PERFORM pg_temp.want('plain counts', pg_temp.net(v_e), '74500');
  -- A 40% repeating line paid counts 40%.
  PERFORM pg_temp.save(v_a, v_pct, v_blk, jsonb_build_object('label', 'Net', 'amount_minor', 10000, 'paid_by', v_a,
    'split_pct', 40, 'due_date', '2026-12-05', 'repeat', '{"freq":"monthly"}'::jsonb));
  PERFORM pg_temp.tick(v_a, v_pct, true, '2026-12-05');
  PERFORM pg_temp.want('pct month', pg_temp.net(v_e), '78500');
  -- Anchor clamp: 31 Jan -> 28 Feb -> 31 Mar.
  PERFORM pg_temp.save(v_a, v_jan, v_blk, '{"label":"Gym","amount_minor":100,"due_date":"2027-01-31","repeat":{"freq":"monthly"}}');
  PERFORM pg_temp.tick(v_a, v_jan, true, '2027-01-31');
  PERFORM pg_temp.want('clamp feb', pg_temp.due(v_jan), '2027-02-28');
  PERFORM pg_temp.tick(v_a, v_jan, true, '2027-02-28');
  PERFORM pg_temp.want('clamp mar', pg_temp.due(v_jan), '2027-03-31');
  -- Edit path: a new due date re-anchors; repeat null keeps the date.
  v_o := pg_temp.save(v_a, v_jan, v_blk, '{"label":"Gym","amount_minor":100,"due_date":"2027-03-15"}');
  PERFORM pg_temp.want('re-anchor', v_o -> 'repeat_rule' ->> 'anchor_day', '15');
  v_o := pg_temp.save(v_a, v_jan, v_blk, '{"label":"Gym","amount_minor":100,"repeat":null}');
  PERFORM pg_temp.want('repeat off', v_o ->> 'repeat_rule', NULL);
  PERFORM pg_temp.want('date kept', v_o ->> 'due_date', '2027-03-15');
  -- Turning repeat on for an already-paid line: that month is recorded.
  v_new := gen_random_uuid();
  PERFORM pg_temp.save(v_a, v_new, v_blk, '{"label":"Power","amount_minor":500,"due_date":"2026-11-01"}');
  PERFORM pg_temp.tick(v_a, v_new, true, NULL);
  v_o := pg_temp.save(v_a, v_new, v_blk, '{"label":"Power","amount_minor":500,"repeat":{"freq":"monthly"}}');
  PERFORM pg_temp.want('roll on turn-on', pg_temp.due(v_new), '2026-12-01');
  PERFORM pg_temp.want('roll open', (SELECT (checked_at IS NULL)::text FROM public.planning_block_items WHERE id = v_new), 'true');
  PERFORM pg_temp.want('roll month', (SELECT count(*)::text FROM public.planning_item_occurrences
    WHERE item_id = v_new AND due_date = '2026-11-01'), '1');
  -- The copy carries the rule, never the months.
  v_new := gen_random_uuid();
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.duplicate_planning_entry(v_e, v_new, 'br1 copy');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('copy rule', (SELECT i.repeat_rule ->> 'freq' FROM public.planning_block_items i
    JOIN public.planning_blocks b ON b.id = i.block_id WHERE b.entry_id = v_new AND i.text = 'Rent'), 'monthly');
  PERFORM pg_temp.want('copy no months', (SELECT count(*)::text FROM public.planning_item_occurrences o
    JOIN public.planning_block_items i ON i.id = o.item_id JOIN public.planning_blocks b ON b.id = i.block_id
    WHERE b.entry_id = v_new), '0');
END $$;

-- The data step.
DO $$
DECLARE v_rel uuid := pg_temp.couple('br2'); v_a uuid; v_e uuid; v_blk uuid; v_o2 uuid; v_paid uuid; v_undated uuid;
        v_other uuid; v_oblk uuid;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'br2 bills', 'home_bills'), 'br2 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'br2 exp', 'expenses');
  v_o2 := pg_temp.item(v_rel, v_blk, 'br2 open', v_a, '2026-11-20');
  v_paid := pg_temp.item(v_rel, v_blk, 'br2 paid', v_a, '2026-11-01');
  UPDATE public.planning_block_items SET checked_at = '2026-11-02', checked_by = v_a, amount_minor = 900, currency = 'GHS'
   WHERE id = v_paid;
  v_undated := pg_temp.item(v_rel, v_blk, 'br2 undated', v_a);
  v_other := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'br2 trips'), 'br2 trip');
  v_oblk := pg_temp.block(v_rel, v_other, 'br2 trip exp', 'expenses');
  PERFORM pg_temp.item(v_rel, v_oblk, 'br2 trip line', v_a, '2026-11-20');
  PERFORM pg_temp.want('migrated some', (public.planning_v2_migrate_bill_repeats() >= 1)::text, 'true');
  PERFORM pg_temp.want('open monthly', (SELECT repeat_rule::text FROM public.planning_block_items WHERE id = v_o2),
    '{"freq": "monthly", "anchor_day": 20}');
  -- Final-review I2: a ticked line stays one-off (no month, no move); the
  -- open line moves on to its first month on/after today.
  PERFORM pg_temp.want('open moved on', (pg_temp.due(v_o2)::date >= public.planning_v2_local_today(v_a))::text, 'true');
  PERFORM pg_temp.want('paid untouched', pg_temp.due(v_paid) || '|' || coalesce((SELECT repeat_rule::text
    FROM public.planning_block_items WHERE id = v_paid), 'none'), '2026-11-01|none');
  PERFORM pg_temp.want('paid no month', (SELECT count(*)::text FROM public.planning_item_occurrences
    WHERE item_id = v_paid), '0');
  PERFORM pg_temp.want('undated untouched', (SELECT repeat_rule::text FROM public.planning_block_items WHERE id = v_undated), NULL);
  PERFORM pg_temp.want('other category untouched', (SELECT repeat_rule::text FROM public.planning_block_items
    WHERE id = pg_temp.id('br2 trip line')), NULL);
  PERFORM pg_temp.want('second run', public.planning_v2_migrate_bill_repeats()::text, '0');
END $$;

-- Grants.
DO $$
BEGIN
  PERFORM pg_temp.want('anon roll', has_function_privilege('anon', 'public.planning_v2_bill_roll(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('auth roll', has_function_privilege('authenticated', 'public.planning_v2_bill_roll(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('auth migrate', has_function_privilege('authenticated', 'public.planning_v2_migrate_bill_repeats()', 'EXECUTE')::text, 'false');
END $$;

ROLLBACK;
