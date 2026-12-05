-- supabase/tests/planning_wishes_rpc_contracts.sql
-- Round 2 Task 2 (20261206100100_planning_wishes_rpc): wishes (wisher-only
-- edits, "Ours — to sort" moves), the secret claim, Given, private ideas and
-- the private "removed" notice.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 100110.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.sig(p_rel uuid) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce((SELECT to_jsonb(s)::text FROM public.planning_change_signals s WHERE s.relationship_id = p_rel), '') $$;

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('r2');
  v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_w uuid; v_s uuid; v jsonb; v2 jsonb; v_ver int;
  v_upd timestamptz; v_act timestamptz; v_sig text; v_events int; v_idea uuid; v_g uuid;
  v_out uuid := pg_temp.couple('r2out');
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'r2 cat', 'wishlist'), 'r2 plan');
  UPDATE public.planning_entries SET currency = 'GHS' WHERE id = v_e;
  v_blk := pg_temp.block(v_rel, v_e, 'r2 wl', 'wishlist');

  -- Ama adds a wish: hers, in the plan's currency.
  PERFORM pg_temp.as_user(v_a);
  v := public.save_planning_wish(pg_temp.id('scarf'), v_blk, NULL,
         '{"text":" Scarf ","url":"https://shop.example/s","amount_minor":5000,"notes":"Size M","important":true}', NULL);
  v_w := pg_temp.id('scarf');
  PERFORM pg_temp.want('owner is Ama', v ->> 'wish_owner', v_a::text);
  PERFORM pg_temp.want('trimmed name', v ->> 'text', 'Scarf');
  PERFORM pg_temp.want('currency from plan', v ->> 'currency', 'GHS');
  PERFORM pg_temp.want('most wanted', v ->> 'important', 'true');
  -- Create retried: same object.
  PERFORM pg_temp.want('create retry', (public.save_planning_wish(v_w, v_blk, NULL, '{"text":"Scarf"}', NULL) ->> 'id'), v_w::text);
  PERFORM pg_temp.want('empty name refused', pg_temp.err(format(
    'SELECT public.save_planning_wish(%L, %L, NULL, ''{"text":"  "}'', NULL)', gen_random_uuid(), v_blk)), 'planning:invalid_input');
  PERFORM pg_temp.want('bad url refused', pg_temp.err(format(
    'SELECT public.save_planning_wish(%L, %L, NULL, ''{"text":"x","url":"ftp://x"}'', NULL)', gen_random_uuid(), v_blk)), 'planning:invalid_input');
  PERFORM pg_temp.want('unknown key refused', pg_temp.err(format(
    'SELECT public.save_planning_wish(%L, %L, NULL, ''{"text":"x","wish_owner":"%s"}'', NULL)', gen_random_uuid(), v_blk, v_b)), 'planning:invalid_input');
  PERFORM pg_temp.want('negative price refused', pg_temp.err(format(
    'SELECT public.save_planning_wish(%L, %L, NULL, ''{"text":"x","amount_minor":-1}'', NULL)', gen_random_uuid(), v_blk)), 'planning:invalid_input');
  -- Edit by the owner; a changed url drops the preview.
  UPDATE public.planning_block_items SET link_preview = '{"status":"ok"}' WHERE id = v_w;
  v := public.save_planning_wish(v_w, v_blk, pg_temp.ver(v_w), '{"url":"https://shop.example/s2","notes":null}', NULL);
  PERFORM pg_temp.want('url changed', v ->> 'url', 'https://shop.example/s2');
  PERFORM pg_temp.want('preview dropped', v ->> 'link_preview', NULL);
  PERFORM pg_temp.want('notes cleared', v ->> 'notes', NULL);
  PERFORM pg_temp.want('stale edit', pg_temp.err(format(
    'SELECT public.save_planning_wish(%L, %L, 1, ''{"text":"y"}'', NULL)', v_w, v_blk)), 'planning:stale_version');
  -- Kofi can't edit, move or delete Ama's wish.
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('partner edit refused', pg_temp.err(format(
    'SELECT public.save_planning_wish(%L, %L, %s, ''{"text":"y"}'', NULL)', v_w, v_blk, pg_temp.ver(v_w))), 'planning:invalid_input');
  PERFORM pg_temp.want('partner delete refused', pg_temp.err(format('SELECT public.delete_planning_wish(%L)', v_w)),
    'planning:invalid_input');
  PERFORM pg_temp.want('owner change refused once owned', pg_temp.err(format(
    'SELECT public.set_planning_wish_owner(%L, %s, %L)', v_w, pg_temp.ver(v_w), v_b)), 'planning:invalid_input');

  -- "Ours — to sort": either edits; one move, then it's owned.
  PERFORM pg_temp.no_user();
  v_s := pg_temp.item(v_rel, v_blk, 'Lamp', v_a);
  PERFORM pg_temp.as_user(v_b);
  v := public.save_planning_wish(v_s, v_blk, pg_temp.ver(v_s), '{"amount_minor":1200}', NULL);
  PERFORM pg_temp.want('to-sort edited by Kofi', v ->> 'amount_minor', '1200');
  PERFORM pg_temp.want('outsider owner refused', pg_temp.err(format(
    'SELECT public.set_planning_wish_owner(%L, %s, %L)', v_s, pg_temp.ver(v_s), pg_temp.a(v_out))), 'planning:invalid_input');
  v := public.set_planning_wish_owner(v_s, pg_temp.ver(v_s), v_b);
  PERFORM pg_temp.want('moved to Kofi', v ->> 'wish_owner', v_b::text);
  PERFORM pg_temp.want('second move refused', pg_temp.err(format(
    'SELECT public.set_planning_wish_owner(%L, %s, %L)', v_s, pg_temp.ver(v_s), v_a)), 'planning:invalid_input');

  -- Claims: never on your own wish; claim leaves no trace on the row, plan,
  -- signal or activity.
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('own wish claim refused', pg_temp.err(format('SELECT public.claim_planning_wish(%L, true)', v_w)),
    'planning:invalid_input');
  PERFORM pg_temp.no_user();
  SELECT version, updated_at INTO v_ver, v_upd FROM public.planning_block_items WHERE id = v_w;
  SELECT last_activity_at INTO v_act FROM public.planning_entries WHERE id = v_e;
  v_sig := pg_temp.sig(v_rel);
  SELECT count(*) INTO v_events FROM public.planning_activity_events WHERE relationship_id = v_rel;
  PERFORM pg_temp.as_user(v_b);
  v := public.claim_planning_wish(v_w, true);
  PERFORM pg_temp.want('claimed by me', v ->> 'claimed_by_me', 'true');
  v := public.claim_planning_wish(v_w, true);
  PERFORM pg_temp.want('claim twice ok', v ->> 'claimed_by_me', 'true');
  v := public.claim_planning_wish(v_w, false);
  PERFORM pg_temp.want('unclaimed', v ->> 'claimed_by_me', 'false');
  v := public.claim_planning_wish(v_w, true);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('version untouched', pg_temp.ver(v_w)::text, v_ver::text);
  PERFORM pg_temp.want('updated_at untouched', (SELECT updated_at FROM public.planning_block_items WHERE id = v_w)::text, v_upd::text);
  PERFORM pg_temp.want('plan activity untouched', (SELECT last_activity_at FROM public.planning_entries WHERE id = v_e)::text, v_act::text);
  PERFORM pg_temp.want('signal untouched', pg_temp.sig(v_rel), v_sig);
  PERFORM pg_temp.want('no activity event', (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel)::text, v_events::text);
  -- To-sort wishes can't be claimed.
  PERFORM pg_temp.item(v_rel, v_blk, 'Unsorted', v_a);
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('to-sort claim refused', pg_temp.err(format('SELECT public.claim_planning_wish(%L, true)', pg_temp.id('Unsorted'))),
    'planning:invalid_input');

  -- Given: only the claimer; after it, no unclaim and no new claim.
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('wisher cannot give', pg_temp.err(format('SELECT public.give_planning_wish(%L)', v_w)), 'planning:invalid_input');
  PERFORM pg_temp.as_user(v_b);
  v := public.give_planning_wish(v_w);
  PERFORM pg_temp.want('given set', (v ->> 'wish_given_at' IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('given bumps version', pg_temp.ver(v_w)::text, (v_ver + 1)::text);
  PERFORM pg_temp.want('unclaim after given refused', pg_temp.err(format('SELECT public.claim_planning_wish(%L, false)', v_w)),
    'planning:invalid_input');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('given is not activity', (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel)::text, v_events::text);

  -- delete_claimed_moves_to_ideas / delete_return_same_shape.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.save_planning_wish(pg_temp.id('hat'), v_blk, NULL, '{"text":"Hat","amount_minor":900,"notes":"Red","url":"https://h.example/x"}', NULL);
  PERFORM public.save_planning_wish(pg_temp.id('mug'), v_blk, NULL, '{"text":"Mug"}', NULL);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.claim_planning_wish(pg_temp.id('hat'), true);
  PERFORM pg_temp.as_user(v_a);
  v := public.delete_planning_wish(pg_temp.id('hat'));
  v2 := public.delete_planning_wish(pg_temp.id('mug'));
  PERFORM pg_temp.want('same return either way', v::text, v2::text);
  PERFORM pg_temp.want('ama has no ideas', (SELECT count(*) FROM public.planning_wish_ideas WHERE author = v_a)::text, '0');
  PERFORM pg_temp.want('ama has no notices', (SELECT count(*) FROM public.planning_wish_notices WHERE user_id = v_a)::text, '0');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('kofi got the idea', (SELECT count(*) FROM public.planning_wish_ideas
     WHERE author = v_b AND block_id = v_blk AND text = 'Hat' AND amount_minor = 900 AND notes = 'Red'
       AND url = 'https://h.example/x' AND from_wish)::text, '1');
  PERFORM pg_temp.want('kofi got one notice', (SELECT count(*) FROM public.planning_wish_notices
     WHERE user_id = v_b AND wisher = v_a AND wish_text = 'Hat')::text, '1');
  PERFORM pg_temp.want('claim gone', (SELECT count(*) FROM public.planning_wish_claims WHERE item_id = pg_temp.id('hat'))::text, '0');
  PERFORM pg_temp.want('wish soft-deleted', ((SELECT deleted_at FROM public.planning_block_items WHERE id = pg_temp.id('hat')) IS NOT NULL)::text, 'true');
  -- A given wish deleted moves nothing.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.delete_planning_wish(v_w);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('given delete moves nothing', (SELECT count(*) FROM public.planning_wish_ideas WHERE author = v_b)::text, '1');

  -- Ideas: author only.
  PERFORM pg_temp.as_user(v_b);
  v := public.save_planning_wish_idea(pg_temp.id('idea1'), v_blk, NULL, '{"text":"Perfume","amount_minor":3000}');
  v_idea := pg_temp.id('idea1');
  PERFORM pg_temp.want('idea saved', v ->> 'text', 'Perfume');
  PERFORM pg_temp.want('idea not from wish', v ->> 'from_wish', 'false');
  v := public.save_planning_wish_idea(v_idea, v_blk, 1, '{"notes":"The blue bottle"}');
  PERFORM pg_temp.want('idea edited', v ->> 'notes', 'The blue bottle');
  PERFORM pg_temp.want('idea stale', pg_temp.err(format('SELECT public.save_planning_wish_idea(%L, %L, 1, ''{"text":"z"}'')', v_idea, v_blk)),
    'planning:stale_version');
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('ama cannot edit kofi idea', pg_temp.err(format(
    'SELECT public.save_planning_wish_idea(%L, %L, 2, ''{"text":"z"}'')', v_idea, v_blk)), 'planning:not_found');
  PERFORM pg_temp.want('ama cannot delete kofi idea', pg_temp.err(format('SELECT public.delete_planning_wish_idea(%L)', v_idea)),
    'planning:not_found');
  PERFORM pg_temp.want('ama cannot dismiss kofi notice', pg_temp.err(format('SELECT public.dismiss_planning_wish_notice(%L)',
    (SELECT id FROM public.planning_wish_notices WHERE user_id = v_b LIMIT 1))), 'planning:not_found');
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('idea delete', public.delete_planning_wish_idea(v_idea) ->> 'deleted', 'true');
  PERFORM pg_temp.want('notice dismiss', public.dismiss_planning_wish_notice(
    (SELECT id FROM public.planning_wish_notices WHERE user_id = v_b LIMIT 1)) ->> 'dismissed', 'true');

  -- Not a wishlist block; a template; an outsider.
  PERFORM pg_temp.want('checklist block refused', pg_temp.err(format(
    'SELECT public.save_planning_wish(%L, %L, NULL, ''{"text":"x"}'', NULL)', gen_random_uuid(), pg_temp.block(v_rel, v_e, 'r2 list'))),
    'planning:invalid_input');
  PERFORM pg_temp.want('generic add refused', pg_temp.err(format(
    'SELECT public.add_planning_block_item(%L, %L, ''x'', NULL, NULL, NULL, NULL)', gen_random_uuid(), v_blk)), 'planning:invalid_input');
  PERFORM pg_temp.want('rich save refused', pg_temp.err(format(
    'SELECT public.save_planning_rich_item(%L, %L, NULL, ''{"label":"x"}'', NULL)', gen_random_uuid(), v_blk)), 'planning:invalid_input');
  PERFORM pg_temp.as_user(pg_temp.a(v_out));
  PERFORM pg_temp.want('outsider save', pg_temp.err(format(
    'SELECT public.save_planning_wish(%L, %L, NULL, ''{"text":"x"}'', NULL)', gen_random_uuid(), v_blk)), 'planning:not_found');
  PERFORM pg_temp.want('outsider claim', pg_temp.err(format('SELECT public.claim_planning_wish(%L, true)', v_s)), 'planning:not_found');
  PERFORM pg_temp.want('outsider idea', pg_temp.err(format(
    'SELECT public.save_planning_wish_idea(%L, %L, NULL, ''{"text":"x"}'')', gen_random_uuid(), v_blk)), 'planning:not_found');
  PERFORM pg_temp.no_user();
END $$;

-- Templates take no wishes.
DO $$
DECLARE v_rel uuid := pg_temp.couple('r2t'); v_tpl uuid := gen_random_uuid(); v_blk uuid;
BEGIN
  INSERT INTO public.planning_entries (id, relationship_id, category_id, title, is_template, last_activity_at)
  VALUES (v_tpl, v_rel, pg_temp.cat(v_rel, 'r2t cat', 'wishlist'), 'tpl', true, now());
  v_blk := pg_temp.block(v_rel, v_tpl, 'r2t wl', 'wishlist');
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM pg_temp.want('template refused', pg_temp.err(format(
    'SELECT public.save_planning_wish(%L, %L, NULL, ''{"text":"x"}'', NULL)', gen_random_uuid(), v_blk)), 'planning:invalid_input');
  PERFORM pg_temp.no_user();
END $$;

-- Grants.
DO $$
DECLARE f text;
BEGIN
  FOREACH f IN ARRAY ARRAY['public.save_planning_wish(uuid,uuid,integer,jsonb,uuid)', 'public.set_planning_wish_owner(uuid,integer,uuid)',
    'public.delete_planning_wish(uuid)', 'public.claim_planning_wish(uuid,boolean)', 'public.give_planning_wish(uuid)',
    'public.save_planning_wish_idea(uuid,uuid,integer,jsonb)', 'public.delete_planning_wish_idea(uuid)',
    'public.dismiss_planning_wish_notice(uuid)'] LOOP
    PERFORM pg_temp.want(f || ' authenticated', has_function_privilege('authenticated', f, 'EXECUTE')::text, 'true');
    PERFORM pg_temp.want(f || ' anon', has_function_privilege('anon', f, 'EXECUTE')::text, 'false');
  END LOOP;
END $$;
ROLLBACK;
