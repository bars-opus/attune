-- supabase/tests/planning_bills_v2_repeats_contracts.sql
-- Home & bills v2 Task 1 (docs/superpowers/plans/2026-12-08-home-bills.md):
-- an expense line repeats monthly, every 3 months or every year. Paying
-- moves it exactly one period on, never skipping one, clamped to month end.
-- Checklists' repeats are unchanged. Flag planning_bills_v2 exists.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 101810.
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
CREATE FUNCTION pg_temp.tick(p_user uuid, p_id uuid, p_due date) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.set_planning_block_item_checked(p_id, true, gen_random_uuid(), p_due);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.due(p_id uuid) RETURNS text LANGUAGE sql AS $$
  SELECT due_date::text FROM public.planning_block_items WHERE id = p_id $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('bv2r'); v_a uuid; v_e uuid; v_blk uuid; v_o jsonb; v_r text;
        v_q uuid := pg_temp.id('bv2r q'); v_y uuid := pg_temp.id('bv2r y'); v_m uuid := pg_temp.id('bv2r m');
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'bv2r bills', 'home_bills'), 'bv2r plan');
  UPDATE public.planning_entries SET currency = 'GHS' WHERE id = v_e;
  v_blk := pg_temp.block(v_rel, v_e, 'bv2r exp', 'expenses');

  -- Every 3 months, due on the 31st: anchored, then month end in April.
  v_o := pg_temp.save(v_a, v_q, v_blk, jsonb_build_object('label', 'Water', 'amount_minor', 9000,
    'due_date', '2027-01-31', 'repeat', '{"freq":"quarterly"}'::jsonb));
  PERFORM pg_temp.want('quarterly rule', v_o ->> 'repeat_rule', '{"freq": "quarterly", "anchor_day": 31}');
  PERFORM pg_temp.tick(v_a, v_q, '2027-01-31');
  PERFORM pg_temp.want('jan -> apr 30', pg_temp.due(v_q), '2027-04-30');
  PERFORM pg_temp.tick(v_a, v_q, '2027-04-30');
  PERFORM pg_temp.want('apr -> jul 31 (anchor kept)', pg_temp.due(v_q), '2027-07-31');
  PERFORM pg_temp.want('quarter history', (SELECT count(*) FROM public.planning_item_occurrences WHERE item_id = v_q)::text, '2');

  -- Every year, due 29 Feb: 28 Feb next year, never skipping a year when
  -- paid late (the next is one year on, not the next one after today).
  v_o := pg_temp.save(v_a, v_y, v_blk, jsonb_build_object('label', 'Insurance', 'amount_minor', 120000,
    'due_date', '2024-02-29', 'repeat', '{"freq":"yearly"}'::jsonb));
  PERFORM pg_temp.tick(v_a, v_y, '2024-02-29');
  PERFORM pg_temp.want('leap -> 28 feb, one year on', pg_temp.due(v_y), '2025-02-28');

  -- Monthly unchanged.
  PERFORM pg_temp.save(v_a, v_m, v_blk, jsonb_build_object('label', 'Rent', 'amount_minor', 1,
    'due_date', '2027-01-31', 'repeat', '{"freq":"monthly"}'::jsonb));
  PERFORM pg_temp.tick(v_a, v_m, '2027-01-31');
  PERFORM pg_temp.want('monthly jan 31 -> feb 28', pg_temp.due(v_m), '2027-02-28');

  -- Weekly and daily stay refused on an expense line.
  v_r := pg_temp.try(v_a, format('SELECT public.save_planning_rich_item(%L, %L, NULL, %L::jsonb, NULL)',
    gen_random_uuid(), v_blk, '{"label":"x","amount_minor":1,"repeat":{"freq":"weekly"}}'));
  PERFORM pg_temp.want('weekly refused', (v_r LIKE '%"repeat"%')::text, 'true');

  -- The pure next-due function, as reminders and checklists use it.
  PERFORM pg_temp.want('next_due quarterly', public.planning_next_due('{"freq":"quarterly","anchor_day":15}', '2027-01-15', '2027-01-16')::text, '2027-04-15');
  PERFORM pg_temp.want('next_due quarterly missed', public.planning_next_due('{"freq":"quarterly","anchor_day":15}', '2027-01-15', '2027-06-01')::text, '2027-07-15');
  PERFORM pg_temp.want('next_due yearly', public.planning_next_due('{"freq":"yearly","anchor_day":10}', '2027-03-10', '2027-03-11')::text, '2028-03-10');
  PERFORM pg_temp.want('bill_next quarterly late no skip', public.planning_v2_bill_next('{"freq":"quarterly","anchor_day":15}', '2027-01-15')::text, '2027-04-15');

  -- The flag, on for testing.
  PERFORM pg_temp.want('flag', (SELECT enabled::text FROM public.feature_flags WHERE key = 'planning_bills_v2'), 'true');
END $$;
ROLLBACK;
