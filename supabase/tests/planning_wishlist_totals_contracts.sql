-- supabase/tests/planning_wishlist_totals_contracts.sql
-- Round 2 Task 3 (20261206100200_planning_wishlist_totals): a Wishlist's
-- total and a Budget that follows it count only the viewer's own claims and
-- ideas; never a hidden claim on the viewer's own wishes.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 100210.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.computed(p_user uuid, p_block uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.planning_v2_block_object(p_block) -> 'computed';
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('t3');
  v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_bud uuid; v jsonb; v_e2 uuid;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 't3 cat', 'wishlist'), 't3 plan');
  UPDATE public.planning_entries SET currency = 'GHS' WHERE id = v_e;
  v_blk := pg_temp.block(v_rel, v_e, 't3 wl', 'wishlist');

  PERFORM pg_temp.as_user(v_a);
  PERFORM public.save_planning_wish(pg_temp.id('ama w'), v_blk, NULL, '{"text":"Scarf","amount_minor":5000}', NULL);
  PERFORM public.save_planning_wish(pg_temp.id('ama w2'), v_blk, NULL, '{"text":"Book","amount_minor":800}', NULL);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.save_planning_wish(pg_temp.id('kofi w'), v_blk, NULL, '{"text":"Watch","amount_minor":300}', NULL);
  PERFORM public.claim_planning_wish(pg_temp.id('ama w'), true);
  PERFORM public.save_planning_wish_idea(pg_temp.id('kofi idea'), v_blk, NULL, '{"text":"Perfume","amount_minor":2000}');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.claim_planning_wish(pg_temp.id('kofi w'), true);
  PERFORM pg_temp.no_user();

  v := pg_temp.computed(v_b, v_blk);
  PERFORM pg_temp.want('kofi gifts', v ->> 'gifts_minor', '7000');
  PERFORM pg_temp.want('currency', v ->> 'currency', 'GHS');
  PERFORM pg_temp.want('ama gifts (only her claim)', pg_temp.computed(v_a, v_blk) ->> 'gifts_minor', '300');

  -- A budget following the wishlist (linked automatically: one wishlist, no expenses).
  PERFORM pg_temp.as_user(v_a);
  v := public.add_planning_block(pg_temp.id('t3 bud'), v_e, 'budget', '{}', NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  v_bud := pg_temp.id('t3 bud');
  PERFORM pg_temp.want('auto-linked', v -> 'payload' ->> 'source_block_id', v_blk::text);
  PERFORM pg_temp.want('kofi budget spent', pg_temp.computed(v_b, v_bud) ->> 'spent_minor', '7000');
  PERFORM pg_temp.want('kofi budget source', pg_temp.computed(v_b, v_bud) ->> 'source', 'wishlist');
  PERFORM pg_temp.want('ama budget never counts the claim on her wish', pg_temp.computed(v_a, v_bud) ->> 'spent_minor', '300');

  -- Given still counts; a deleted wish stops counting.
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.give_planning_wish(pg_temp.id('ama w'));
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('given counts', pg_temp.computed(v_b, v_blk) ->> 'gifts_minor', '7000');
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.delete_planning_wish(pg_temp.id('kofi w'));
  PERFORM pg_temp.no_user();
  -- Kofi deleted the wish Ama claimed: it is now her idea, still counted for her.
  PERFORM pg_temp.want('moved claim still counted as an idea', pg_temp.computed(v_a, v_blk) ->> 'gifts_minor', '300');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.delete_planning_wish_idea((SELECT id FROM public.planning_wish_ideas WHERE author = v_a AND block_id = v_blk));
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('deleted idea stops counting', pg_temp.computed(v_a, v_blk) ->> 'gifts_minor', '0');

  -- A plan with Expenses is not auto-linked.
  v_e2 := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 't3 cat2'), 't3 plan2');
  PERFORM pg_temp.block(v_rel, v_e2, 't3 wl2', 'wishlist');
  PERFORM pg_temp.block(v_rel, v_e2, 't3 exp2', 'expenses');
  PERFORM pg_temp.as_user(v_a);
  v := public.add_planning_block(pg_temp.id('t3 bud2'), v_e2, 'budget', '{}', NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('not linked beside expenses', (v -> 'payload' ? 'source_block_id')::text, 'false');
END $$;

-- Backfill: an existing unlinked budget beside one wishlist got linked by the migration.
DO $$
BEGIN
  PERFORM pg_temp.want('no unlinked budget left beside a lone wishlist', (
    SELECT count(*) FROM public.planning_blocks bud
    WHERE bud.block_type = 'budget' AND bud.deleted_at IS NULL AND NOT (bud.payload ? 'source_block_id')
      AND (SELECT count(*) FROM public.planning_blocks w WHERE w.entry_id = bud.entry_id
             AND w.block_type = 'wishlist' AND w.deleted_at IS NULL) = 1
      AND NOT EXISTS (SELECT 1 FROM public.planning_blocks x WHERE x.entry_id = bud.entry_id
             AND x.block_type = 'expenses' AND x.deleted_at IS NULL))::text, '0');
END $$;
ROLLBACK;
