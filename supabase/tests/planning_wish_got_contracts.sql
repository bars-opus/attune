-- supabase/tests/planning_wish_got_contracts.sql
-- "I got it" (20261214101700_planning_wish_got, owner 2026-12-07): the
-- wisher marks their own wish as got; either of you a wish still to sort.
-- A secret claim ends with a private 'got' notice to the claimer only; a
-- gift already given stands; "Not yet" undoes only a self-got wish. No
-- activity event, no plan touch; the signal bumps.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 101710.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.sig(p_rel uuid) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce((SELECT to_jsonb(s)::text FROM public.planning_change_signals s WHERE s.relationship_id = p_rel), '') $$;

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('got');
  v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_w uuid; v_g uuid; v_s uuid; v jsonb; v_blkobj jsonb;
  v_act timestamptz; v_sig text; v_events int; v_mine jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'got cat', 'wishlist'), 'got plan');
  v_blk := pg_temp.block(v_rel, v_e, 'got wl', 'wishlist');

  -- Ama's wish; Kofi secretly claims it.
  PERFORM pg_temp.as_user(v_a);
  v := public.save_planning_wish(pg_temp.id('lamp'), v_blk, NULL, '{"text":"Lamp","amount_minor":4000}', NULL);
  v_w := pg_temp.id('lamp');
  PERFORM pg_temp.want('new wish not got', v ->> 'wish_got_self', 'false');
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.claim_planning_wish(v_w, true);

  -- Kofi can't mark Ama's wish as got.
  PERFORM pg_temp.want('partner got refused', pg_temp.err(format('SELECT public.set_planning_wish_got(%L, true)', v_w)),
    'planning:invalid_input');

  -- Ama got it herself: no activity, no plan touch, the signal bumps.
  PERFORM pg_temp.no_user();
  SELECT last_activity_at INTO v_act FROM public.planning_entries WHERE id = v_e;
  v_sig := pg_temp.sig(v_rel);
  SELECT count(*) INTO v_events FROM public.planning_activity_events WHERE relationship_id = v_rel;
  PERFORM pg_temp.as_user(v_a);
  v_mine := public.set_planning_wish_got(v_w, true);
  PERFORM pg_temp.want('got self', v_mine ->> 'wish_got_self', 'true');
  PERFORM pg_temp.want('reads as given', (v_mine ->> 'wish_given_at' IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('retry same', public.set_planning_wish_got(v_w, true) ->> 'wish_got_self', 'true');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('no activity event', (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel)::text,
    v_events::text);
  PERFORM pg_temp.want('plan not touched', (SELECT last_activity_at FROM public.planning_entries WHERE id = v_e)::text, v_act::text);
  PERFORM pg_temp.want('signal bumped', (pg_temp.sig(v_rel) <> v_sig)::text, 'true');

  -- The claim is gone; only Kofi is told, with kind 'got'; Ama sees no notice.
  PERFORM pg_temp.want('claim ended', (SELECT count(*) FROM public.planning_wish_claims WHERE item_id = v_w)::text, '0');
  PERFORM pg_temp.as_user(v_b);
  v_blkobj := public.planning_v2_block_object(v_blk);
  PERFORM pg_temp.want('Kofi told', jsonb_array_length(v_blkobj -> 'wish_notices')::text, '1');
  PERFORM pg_temp.want('notice kind got', v_blkobj -> 'wish_notices' -> 0 ->> 'kind', 'got');
  PERFORM pg_temp.want('notice text', v_blkobj -> 'wish_notices' -> 0 ->> 'text', 'Lamp');
  PERFORM pg_temp.want('no idea made', jsonb_array_length(v_blkobj -> 'ideas')::text, '0');
  PERFORM pg_temp.want('off his gifts', public.planning_v2_wish_gifts(v_blk)::text, '0');
  PERFORM pg_temp.want('Kofi sees it got', public.planning_v2_item_object(v_w) ->> 'wish_got_self', 'true');
  PERFORM pg_temp.want('no claim after', pg_temp.err(format('SELECT public.claim_planning_wish(%L, true)', v_w)),
    'planning:invalid_input');
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('Ama not told', jsonb_array_length(public.planning_v2_block_object(v_blk) -> 'wish_notices')::text, '0');

  -- "Not yet": undone, open to claim again.
  v := public.set_planning_wish_got(v_w, false);
  PERFORM pg_temp.want('undone', v ->> 'wish_got_self', 'false');
  PERFORM pg_temp.want('given cleared', v ->> 'wish_given_at', NULL);
  PERFORM pg_temp.want('undo retry', public.set_planning_wish_got(v_w, false) ->> 'wish_got_self', 'false');
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('claim again ok', public.claim_planning_wish(v_w, true) ->> 'claimed_by_me', 'true');

  -- With no claim, Ama's answer is the same, and nobody is told.
  PERFORM pg_temp.as_user(v_a);
  v := public.save_planning_wish(pg_temp.id('mug'), v_blk, NULL, '{"text":"Mug"}', NULL);
  v_g := pg_temp.id('mug');
  v := public.set_planning_wish_got(v_g, true);
  PERFORM pg_temp.want('unclaimed got', v ->> 'wish_got_self', 'true');
  PERFORM pg_temp.want('same keys either way', (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys(v) k)::text,
    (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys(v_mine) k)::text);
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('still one notice', jsonb_array_length(public.planning_v2_block_object(v_blk) -> 'wish_notices')::text, '1');

  -- A gift Kofi gave stands: Ama can't mark it got, nor undo it.
  PERFORM public.give_planning_wish(v_w);
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('gift stands', pg_temp.err(format('SELECT public.set_planning_wish_got(%L, true)', v_w)),
    'planning:invalid_input');
  PERFORM pg_temp.want('gift not undone', pg_temp.err(format('SELECT public.set_planning_wish_got(%L, false)', v_w)),
    'planning:invalid_input');
  PERFORM pg_temp.want('gift not self', public.planning_v2_item_object(v_w) ->> 'wish_got_self', 'false');

  -- To sort: either of us.
  PERFORM pg_temp.no_user();
  v_s := pg_temp.item(v_rel, v_blk, 'Rug', v_a);
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('to-sort got by Kofi', public.set_planning_wish_got(v_s, true) ->> 'wish_got_self', 'true');
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('to-sort undone by Ama', public.set_planning_wish_got(v_s, false) ->> 'wish_got_self', 'false');

  PERFORM pg_temp.want('null refused', pg_temp.err(format('SELECT public.set_planning_wish_got(%L, NULL)', v_s)),
    'planning:invalid_input');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('signed out refused', (pg_temp.err(format('SELECT public.set_planning_wish_got(%L, true)', v_s)) <> '')::text, 'true');
END $$;

-- The anon role can't call it.
SET LOCAL ROLE anon;
DO $$ BEGIN
  PERFORM public.set_planning_wish_got(gen_random_uuid(), true);
  RAISE EXCEPTION 'CONTRACT VIOLATED: anon could call set_planning_wish_got';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;
RESET ROLE;

ROLLBACK;
