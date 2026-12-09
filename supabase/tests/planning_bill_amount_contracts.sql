-- supabase/tests/planning_bill_amount_contracts.sql
-- Home & bills v2 Task 3 (docs/superpowers/plans/2026-12-08-home-bills.md):
-- "How much this time?" Paying a repeating bill can name this month's
-- amount: the line takes it, and the paid month (and its audit) carry it.
-- Ignored for anything that isn't a repeating expense being paid; a
-- negative amount is refused. One BEGIN ... ROLLBACK. attune_spec3a only.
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
CREATE FUNCTION pg_temp.pay(p_user uuid, p_id uuid, p_due date, p_amount bigint) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.set_planning_block_item_checked(p_id, true, gen_random_uuid(), p_due, p_amount);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('bam'); v_a uuid; v_e uuid; v_blk uuid; v_o jsonb; v_r text;
        v_p uuid := pg_temp.id('bam power'); v_one uuid := pg_temp.id('bam sofa');
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'bam bills', 'home_bills'), 'bam plan');
  UPDATE public.planning_entries SET currency = 'GHS' WHERE id = v_e;
  v_blk := pg_temp.block(v_rel, v_e, 'bam exp', 'expenses');
  PERFORM pg_temp.save(v_a, v_p, v_blk, jsonb_build_object('label', 'Power', 'amount_minor', 30000,
    'paid_by', v_a, 'due_date', '2027-01-10', 'repeat', '{"freq":"monthly"}'::jsonb));

  -- This month was 34,500: the line and the paid month take it.
  v_o := pg_temp.pay(v_a, v_p, '2027-01-10', 34500);
  PERFORM pg_temp.want('line amount', v_o ->> 'amount_minor', '34500');
  PERFORM pg_temp.want('month amount', (SELECT amount_minor::text FROM public.planning_item_occurrences
    WHERE item_id = v_p AND due_date = '2027-01-10'), '34500');
  PERFORM pg_temp.want('audit amount', (SELECT after ->> 'amount_minor' FROM public.planning_expense_events
    WHERE item_id = v_p AND action = 'paid' ORDER BY created_at DESC LIMIT 1), '34500');
  PERFORM pg_temp.want('moved on', v_o ->> 'due_date', '2027-02-10');
  -- No amount: as before (the line's amount).
  v_o := pg_temp.pay(v_a, v_p, '2027-02-10', NULL);
  PERFORM pg_temp.want('no amount keeps it', (SELECT amount_minor::text FROM public.planning_item_occurrences
    WHERE item_id = v_p AND due_date = '2027-02-10'), '34500');
  -- A fixed share above this time's amount goes back to equal (review I2).
  UPDATE public.planning_block_items SET split_share_minor = 20000 WHERE id = v_p;
  v_o := pg_temp.pay(v_a, v_p, '2027-03-10', 15000);
  PERFORM pg_temp.want('share reset on line', v_o ->> 'split_share_minor', NULL);
  PERFORM pg_temp.want('share reset on month', (SELECT coalesce(split_share_minor::text, 'null')
    FROM public.planning_item_occurrences WHERE item_id = v_p AND due_date = '2027-03-10'), 'null');
  -- A share that still fits stays.
  UPDATE public.planning_block_items SET split_share_minor = 5000 WHERE id = v_p;
  v_o := pg_temp.pay(v_a, v_p, '2027-04-10', 15000);
  PERFORM pg_temp.want('share kept', v_o ->> 'split_share_minor', '5000');
  -- Over the cap refused.
  v_r := pg_temp.try(v_a, format('SELECT public.set_planning_block_item_checked(%L, true, %L, %L, 1000000000001)',
    v_p, gen_random_uuid(), '2027-05-10'));
  PERFORM pg_temp.want('over cap refused', (v_r LIKE '%invalid_input%')::text, 'true');
  -- Negative refused.
  v_r := pg_temp.try(v_a, format('SELECT public.set_planning_block_item_checked(%L, true, %L, %L, -1)',
    v_p, gen_random_uuid(), '2027-05-10'));
  PERFORM pg_temp.want('negative refused', (v_r LIKE '%invalid_input%')::text, 'true');
  -- A one-off line ignores it.
  PERFORM pg_temp.save(v_a, v_one, v_blk, jsonb_build_object('label', 'Sofa', 'amount_minor', 1000, 'paid_by', v_a));
  v_o := pg_temp.pay(v_a, v_one, NULL, 99);
  PERFORM pg_temp.want('one-off ignores', v_o ->> 'amount_minor', '1000');
  -- The old 4-argument call is gone (one function, a default).
  PERFORM pg_temp.want('one signature', (SELECT count(*)::text FROM pg_proc WHERE proname = 'set_planning_block_item_checked'), '1');
END $$;

SET LOCAL ROLE anon;
DO $$ BEGIN
  PERFORM public.set_planning_block_item_checked(gen_random_uuid(), true, gen_random_uuid(), NULL, 1);
  RAISE EXCEPTION 'CONTRACT VIOLATED: anon could call set_planning_block_item_checked';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;
RESET ROLE;
ROLLBACK;
