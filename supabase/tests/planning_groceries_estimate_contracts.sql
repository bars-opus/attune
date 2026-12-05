-- supabase/tests/planning_groceries_estimate_contracts.sql
-- Round 3 Task 2 (20261207100100_planning_groceries_estimate): a budget
-- counts a shopping list as Σ round(price × quantity) of its open items.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 100110.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('ge1');
  v_a uuid; v_e uuid; v_list uuid; v_bud uuid; v jsonb; v_e2 uuid; v_e3 uuid; v_n int;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'ge1 cat', 'groceries'), 'ge1 shop');
  UPDATE public.planning_entries SET currency = 'GHS' WHERE id = v_e;
  v_list := pg_temp.block(v_rel, v_e, 'ge1 list', 'checklist', '{"title":"Shopping list","mode":"groceries"}');
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text, amount_minor, currency, quantity, checked_at, deleted_at)
  VALUES (gen_random_uuid(), v_rel, v_list, 'a', 'Tomatoes', 399, 'GHS', 0.5, NULL, NULL),
         (gen_random_uuid(), v_rel, v_list, 'b', 'Bread', 250, 'GHS', NULL, NULL, NULL),
         (gen_random_uuid(), v_rel, v_list, 'c', 'Eggs', 100, 'GHS', 3, NULL, NULL),
         (gen_random_uuid(), v_rel, v_list, 'd', 'Bought', 999, 'GHS', 1, now(), NULL),
         (gen_random_uuid(), v_rel, v_list, 'e', 'Gone', 999, 'GHS', 1, NULL, now()),
         (gen_random_uuid(), v_rel, v_list, 'f', 'No price', NULL, NULL, 2, NULL, NULL),
         (gen_random_uuid(), v_rel, v_list, 'g', 'Imported', 700, 'USD', 2, NULL, NULL);

  -- A new budget in a plan with one shopping list and no expenses links to it.
  PERFORM pg_temp.as_user(v_a);
  v := public.add_planning_block(pg_temp.id('ge1 bud'), v_e, 'budget', '{"title":"Estimated total"}', NULL, NULL, NULL);
  PERFORM pg_temp.want('new budget linked', v -> 'payload' ->> 'source_block_id', v_list::text);
  -- estimate_fractional_rounding: 200 + 250 + 300.
  PERFORM pg_temp.want('estimate', v -> 'computed' ->> 'spent_minor', '750');
  PERFORM pg_temp.want('source groceries', v -> 'computed' ->> 'source', 'groceries');
  PERFORM pg_temp.want('source block', v -> 'computed' ->> 'source_block_id', v_list::text);
  PERFORM pg_temp.want('other currency', v -> 'computed' -> 'other_currencies' -> 0 ->> 'minor', '1400');
  PERFORM pg_temp.want('other currency code', v -> 'computed' -> 'other_currencies' -> 0 ->> 'currency', 'USD');
  PERFORM pg_temp.no_user();

  -- A plan with an expenses block is not auto-linked.
  v_e2 := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'ge2 cat'), 'ge2 shop');
  PERFORM pg_temp.block(v_rel, v_e2, 'ge2 list', 'checklist', '{"mode":"groceries"}');
  PERFORM pg_temp.block(v_rel, v_e2, 'ge2 exp', 'expenses');
  PERFORM pg_temp.block(v_rel, v_e2, 'ge2 plain');
  PERFORM pg_temp.as_user(v_a);
  v := public.add_planning_block(pg_temp.id('ge2 bud'), v_e2, 'budget', '{}', NULL, NULL, NULL);
  PERFORM pg_temp.want('expenses plan not linked', coalesce(v -> 'payload' ->> 'source_block_id', 'none'), 'none');
  -- A plain checklist is never a source, even when linked by hand.
  v := public.add_planning_block(pg_temp.id('ge2 bud2'), v_e2, 'budget',
         jsonb_build_object('source_block_id', pg_temp.id('ge2 plain')), NULL, NULL, NULL);
  PERFORM pg_temp.want('unknown source counts all', v -> 'computed' ->> 'source', 'all');
  PERFORM pg_temp.no_user();

  -- Backfill: an existing unlinked budget in a shopping plan gets linked by the
  -- migration's function (re-run here on a fresh row).
  v_e3 := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'ge3 cat'), 'ge3 shop');
  PERFORM pg_temp.block(v_rel, v_e3, 'ge3 list', 'checklist', '{"mode":"groceries"}');
  ALTER TABLE public.planning_blocks DISABLE TRIGGER planning_blocks_link_budget_to_groceries;
  v_bud := pg_temp.block(v_rel, v_e3, 'ge3 bud', 'budget', '{"title":"Estimated total"}');
  ALTER TABLE public.planning_blocks ENABLE TRIGGER planning_blocks_link_budget_to_groceries;
  v_n := public.planning_v2_link_grocery_budgets();
  PERFORM pg_temp.want('backfill linked one', (v_n >= 1)::text, 'true');
  PERFORM pg_temp.want('backfill target',
    (SELECT payload ->> 'source_block_id' FROM public.planning_blocks WHERE id = v_bud), pg_temp.id('ge3 list')::text);
  PERFORM pg_temp.want('backfill bumps version',
    (SELECT version::text FROM public.planning_blocks WHERE id = v_bud), '2');
  PERFORM pg_temp.want('helper not callable',
    has_function_privilege('authenticated', 'public.planning_v2_link_grocery_budgets()', 'EXECUTE')::text, 'false');
END $$;

ROLLBACK;
\echo 'planning_groceries_estimate_contracts: PASS'
