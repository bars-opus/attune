-- supabase/tests/planning_split_percent_contracts.sql
-- Round 6 Task 1 (docs/superpowers/plans/2026-12-05-planning-workspace-round6.md):
-- an expense line's split can be a percentage of the other person's share
-- (split_pct 0-100, round half up), as well as equal or an amount. One
-- formula (planning_v2_split_share) on the server, mirrored by the client.
-- One BEGIN ... ROLLBACK. attune_spec3a only.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

-- Runs p_sql as p_user; returns '' or the error message + hint.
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
CREATE FUNCTION pg_temp.balances(p_entry uuid) RETURNS jsonb LANGUAGE sql AS $$
  SELECT public.planning_v2_split_balances(p_entry) $$;

-- percent_rounding: written out by hand (round half up; equal = amount / 2).
DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT * FROM (VALUES
    (1::bigint, 0::smallint, 0::bigint), (1, 1, 0), (1, 33, 0), (1, 50, 1), (1, 67, 1), (1, 100, 1),
    (3, 0, 0), (3, 1, 0), (3, 33, 1), (3, 50, 2), (3, 67, 2), (3, 100, 3),
    (999, 0, 0), (999, 1, 10), (999, 33, 330), (999, 50, 500), (999, 67, 669), (999, 100, 999),
    (1001, 0, 0), (1001, 1, 10), (1001, 33, 330), (1001, 50, 501), (1001, 67, 671), (1001, 100, 1001),
    (100000000000, 0, 0), (100000000000, 1, 1000000000), (100000000000, 33, 33000000000),
    (100000000000, 50, 50000000000), (100000000000, 67, 67000000000), (100000000000, 100, 100000000000)
  ) t(amount, pct, want) LOOP
    PERFORM pg_temp.want(format('share %s at %s%%', r.amount, r.pct),
      public.planning_v2_split_share(r.amount, NULL, r.pct)::text, r.want::text);
  END LOOP;
  PERFORM pg_temp.want('equal 999', public.planning_v2_split_share(999, NULL, NULL)::text, '499');
  PERFORM pg_temp.want('equal 1', public.planning_v2_split_share(1, NULL, NULL)::text, '0');
  PERFORM pg_temp.want('share wins', public.planning_v2_split_share(1000, 300, NULL)::text, '300');
  PERFORM pg_temp.want('null amount', public.planning_v2_split_share(NULL, NULL, 40)::text, NULL);
END $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('sp1'); v_a uuid; v_b uuid; v_e uuid; v_blk uuid;
        v_id uuid := pg_temp.id('sp1 line'); v_o jsonb; v_r text; v_copy jsonb; v_new uuid;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (v_a, v_b);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'sp1 cat'), 'sp1 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'sp1 exp', 'expenses');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.set_planning_entry_split(v_e, true);
  -- A 40% line paid by A: B owes A 4000.
  v_o := public.save_planning_rich_item(v_id, v_blk, NULL,
    jsonb_build_object('label', 'Dinner', 'amount_minor', 10000, 'paid_by', v_a, 'split_pct', 40), NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('pct stored', v_o ->> 'split_pct', '40');
  PERFORM pg_temp.want('share null', v_o ->> 'split_share_minor', NULL);
  PERFORM pg_temp.want('balance 40%', pg_temp.balances(v_e) -> 0 ->> 'minor', '4000');
  PERFORM pg_temp.want('owed to A', pg_temp.balances(v_e) -> 0 ->> 'owed_to', v_a::text);
  -- An edit without split_pct keeps it (a flag-off client sends share null).
  v_o := pg_temp.save(v_b, v_id, v_blk, jsonb_build_object('label', 'Dinner', 'amount_minor', 10000,
    'paid_by', v_a, 'split_share_minor', NULL));
  PERFORM pg_temp.want('pct kept', v_o ->> 'split_pct', '40');
  -- An amount replaces the percentage.
  v_o := pg_temp.save(v_b, v_id, v_blk, jsonb_build_object('label', 'Dinner', 'amount_minor', 10000,
    'paid_by', v_a, 'split_share_minor', 2500));
  PERFORM pg_temp.want('pct cleared', v_o ->> 'split_pct', NULL);
  PERFORM pg_temp.want('share 2500', v_o ->> 'split_share_minor', '2500');
  PERFORM pg_temp.want('balance 2500', pg_temp.balances(v_e) -> 0 ->> 'minor', '2500');
  -- Equal: neither sent.
  v_o := pg_temp.save(v_b, v_id, v_blk, jsonb_build_object('label', 'Dinner', 'amount_minor', 10000,
    'paid_by', v_a, 'split_share_minor', NULL));
  PERFORM pg_temp.want('equal share', v_o ->> 'split_share_minor', NULL);
  PERFORM pg_temp.want('equal pct', v_o ->> 'split_pct', NULL);
  PERFORM pg_temp.want('balance equal', pg_temp.balances(v_e) -> 0 ->> 'minor', '5000');
  -- Errors.
  FOREACH v_r IN ARRAY ARRAY['101', '-1', '40.5', '"40"'] LOOP
    PERFORM pg_temp.want('bad pct ' || v_r,
      (position('split_pct' IN pg_temp.try(v_a, format(
        'SELECT public.save_planning_rich_item(%L, %L, NULL, %L::jsonb, NULL)', gen_random_uuid(), v_blk,
        '{"label":"x","amount_minor":100,"split_pct":' || v_r || '}'))) > 0)::text, 'true');
  END LOOP;
  v_r := pg_temp.try(v_a, format('SELECT public.save_planning_rich_item(%L, %L, NULL, %L::jsonb, NULL)',
    gen_random_uuid(), v_blk, '{"label":"x","amount_minor":100,"split_pct":40,"split_share_minor":10}'));
  PERFORM pg_temp.want('both refused', (v_r LIKE '%invalid_input%' AND v_r LIKE '%"split"%')::text, 'true');
  -- Back to 40%, then the copy carries it.
  v_o := pg_temp.save(v_a, v_id, v_blk, jsonb_build_object('label', 'Dinner', 'amount_minor', 10000,
    'paid_by', v_a, 'split_pct', 40));
  v_new := gen_random_uuid();
  PERFORM pg_temp.as_user(v_a);
  v_copy := public.duplicate_planning_entry(v_e, v_new, 'sp1 copy');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('copy keeps pct', (SELECT i.split_pct::text FROM public.planning_block_items i
    JOIN public.planning_blocks b ON b.id = i.block_id WHERE b.entry_id = v_new AND i.deleted_at IS NULL), '40');
  -- Settle, then a new 40% line shows alone.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.settle_planning_split(v_e);
  PERFORM public.save_planning_rich_item(gen_random_uuid(), v_blk, NULL,
    jsonb_build_object('label', 'Taxi', 'amount_minor', 2000, 'paid_by', v_b, 'split_pct', 40), NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('after settle', pg_temp.balances(v_e) -> 0 ->> 'minor', '800');
  PERFORM pg_temp.want('after settle owed to B', pg_temp.balances(v_e) -> 0 ->> 'owed_to', v_b::text);
END $$;

-- The flag and the grants.
DO $$
BEGIN
  PERFORM pg_temp.want('flag', (SELECT enabled::text FROM public.feature_flags WHERE key = 'planning_workspace_r6'), 'true');
  PERFORM pg_temp.want('anon helper', has_function_privilege('anon',
    'public.planning_v2_split_share(bigint, bigint, integer)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('auth helper', has_function_privilege('authenticated',
    'public.planning_v2_split_share(bigint, bigint, integer)', 'EXECUTE')::text, 'false');
END $$;

ROLLBACK;
