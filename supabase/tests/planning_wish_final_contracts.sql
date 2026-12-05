-- supabase/tests/planning_wish_final_contracts.sql
-- Round 2 final-review fixes:
--   C1  plans/categories holding a wish can be deleted and restored;
--   M1  guard checks run in a fresh request (as_user clears the bypass);
--   C2  priced wishes/ideas save with exactly the fields the app sends;
--   M4  template Wishlists hold no wishes;
--   M7  deleting a Wishlist block/plan keeps the claimer's thoughts;
--   Export: my own gifts, ideas and notices only.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 20261206100610.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

-- C1 + M1: no other Wishlist exists, so nothing moves; restore returns it all.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('f1'); v_a uuid; v_b uuid; v_cat uuid; v_e uuid; v_blk uuid; v_w uuid; v jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_cat := pg_temp.cat(v_rel, 'f1 cat');
  v_e := pg_temp.entry(v_rel, v_cat, 'f1 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'f1 wl', 'wishlist');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.save_planning_wish(pg_temp.id('f1 w'), v_blk, NULL, '{"text":"Scarf"}', NULL);
  v_w := pg_temp.id('f1 w');
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.claim_planning_wish(v_w, true);
  PERFORM public.save_planning_wish_idea(pg_temp.id('f1 idea'), v_blk, NULL, '{"text":"Candle"}');

  -- M1: right after a wish RPC, a new request is guarded again.
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('guard armed after a wish RPC: update', pg_temp.err(format(
    'SELECT public.update_planning_block_item(%L, %s, ''x'', NULL, NULL, NULL, ''{}''::jsonb)', v_w, pg_temp.ver(v_w))),
    'planning:invalid_input');
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('guard armed after a wish RPC: delete item', pg_temp.err(format(
    'SELECT public.delete_planning_block_item(%L)', v_w)), 'planning:invalid_input');

  -- C1: delete and restore the plan, each in a fresh request.
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('delete plan with a wish', pg_temp.err(format('SELECT public.delete_planning_entry(%L)', v_e)), '');
  PERFORM pg_temp.want('wish deleted with it', ((SELECT deleted_at FROM public.planning_block_items WHERE id = v_w) IS NOT NULL)::text, 'true');
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('guard armed after delete: restore item', (pg_temp.err(format(
    'SELECT public.restore_planning_block_item(%L)', v_w)) IN ('planning:invalid_input', 'planning:not_found'))::text, 'true');
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('restore plan with a wish', pg_temp.err(format('SELECT public.restore_planning_entry(%L)', v_e)), '');
  PERFORM pg_temp.want('wish back', ((SELECT deleted_at FROM public.planning_block_items WHERE id = v_w) IS NULL)::text, 'true');
  PERFORM pg_temp.as_user(v_b);
  v := public.get_planning_entry(v_e);
  PERFORM pg_temp.want('nowhere else to go: claim kept through delete+restore',
    (SELECT it ->> 'claimed_by_me' FROM jsonb_array_elements(v -> 'blocks') b, jsonb_array_elements(b -> 'items') it
     WHERE it ->> 'id' = v_w::text), 'true');
  PERFORM pg_temp.want('idea kept, once', (SELECT count(*) FROM public.planning_wish_ideas WHERE author = v_b AND relationship_id = v_rel)::text, '1');
  PERFORM pg_temp.want('no notice (nothing moved)', (SELECT count(*) FROM public.planning_wish_notices WHERE relationship_id = v_rel)::text, '0');

  -- C1: delete the category that holds it.
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('delete category with a wish', pg_temp.err(format('SELECT public.delete_planning_category(%L)', v_cat)), '');
  PERFORM pg_temp.want('category gone', ((SELECT deleted_at FROM public.planning_categories WHERE id = v_cat) IS NOT NULL)::text, 'true');
  PERFORM pg_temp.no_user();
END $$;

-- C2: exactly the fields the app sends (wish_editor_sheet.dart), with a price.
DO $$
DECLARE v_rel uuid := pg_temp.couple('f2'); v_a uuid; v_blk uuid; v jsonb;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_blk := pg_temp.block(v_rel, pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'f2 cat'), 'f2 plan'), 'f2 wl', 'wishlist');
  UPDATE public.planning_entries SET currency = 'GHS' WHERE id = pg_temp.id('f2 plan');
  PERFORM pg_temp.as_user(v_a);
  v := public.save_planning_wish(pg_temp.id('f2 w'), v_blk, NULL,
    '{"text":"Headphones","url":"https://shop.example/h","amount_minor":1250,"notes":"Black","important":true}', NULL);
  PERFORM pg_temp.want('priced wish saved', v ->> 'amount_minor', '1250');
  PERFORM pg_temp.want('in the plan currency', v ->> 'currency', 'GHS');
  PERFORM pg_temp.as_user(v_a);
  v := public.save_planning_wish(pg_temp.id('f2 w'), v_blk, (v ->> 'version')::int,
    '{"text":"Headphones","url":null,"amount_minor":900,"notes":null,"important":false}', NULL);
  PERFORM pg_temp.want('priced wish edited', v ->> 'amount_minor', '900');
  PERFORM pg_temp.as_user(v_a);
  v := public.save_planning_wish_idea(pg_temp.id('f2 idea'), v_blk, NULL,
    '{"text":"Candle","url":"https://shop.example/c","amount_minor":3000,"notes":"Vanilla"}');
  PERFORM pg_temp.want('priced idea saved', v ->> 'amount_minor', '3000');
  PERFORM pg_temp.as_user(v_a);
  v := public.save_planning_wish_idea(pg_temp.id('f2 idea'), v_blk, 1,
    '{"text":"Candle","url":null,"amount_minor":null,"notes":null}');
  PERFORM pg_temp.want('idea cleared', coalesce(v ->> 'amount_minor', 'null'), 'null');
  PERFORM pg_temp.no_user();
END $$;

-- M4: wishes left in a template move into the newest plan of that category,
-- or (with no plan) are removed; templates never hold wishes again.
DO $$
DECLARE v_rel uuid := pg_temp.couple('f4'); v_cat uuid; v_t uuid; v_old uuid; v_new uuid; v_tblk uuid; v_nblk uuid;
        v_rel2 uuid := pg_temp.couple('f4b'); v_t2blk uuid;
BEGIN
  v_cat := pg_temp.cat(v_rel, 'f4 cat', 'wishlist');
  v_t := pg_temp.entry(v_rel, v_cat, 'f4 template');
  UPDATE public.planning_entries SET is_template = true WHERE id = v_t;
  v_tblk := pg_temp.block(v_rel, v_t, 'f4 tblk', 'wishlist');
  v_old := pg_temp.entry(v_rel, v_cat, 'f4 old');
  PERFORM pg_temp.block(v_rel, v_old, 'f4 oblk', 'wishlist');
  v_new := pg_temp.entry(v_rel, v_cat, 'f4 new');
  UPDATE public.planning_entries SET updated_at = now() + interval '1 minute' WHERE id = v_new;
  v_nblk := pg_temp.block(v_rel, v_new, 'f4 nblk', 'wishlist');
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text)
  VALUES (pg_temp.id('f4 t1'), v_rel, v_tblk, 'a', 'Kettle'), (pg_temp.id('f4 t2'), v_rel, v_tblk, 'b', 'Rug');
  -- A couple with only a template: removed.
  v_t2blk := pg_temp.block(v_rel2, (SELECT pg_temp.entry(v_rel2, pg_temp.cat(v_rel2, 'f4b cat', 'wishlist'), 'f4b template')),
                           'f4b tblk', 'wishlist');
  UPDATE public.planning_entries SET is_template = true WHERE id = pg_temp.id('f4b template');
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text)
  VALUES (pg_temp.id('f4b t1'), v_rel2, v_t2blk, 'a', 'Lamp');

  PERFORM pg_temp.want('handled', public.planning_v2_move_template_wishes()::text, '3');
  PERFORM pg_temp.want('moved into the newest plan', (SELECT string_agg(text, ',' ORDER BY sort_key, id) FROM public.planning_block_items
     WHERE block_id = v_nblk AND deleted_at IS NULL), 'Kettle,Rug');
  PERFORM pg_temp.want('as to sort', (SELECT count(*) FROM public.planning_block_items WHERE block_id = v_nblk AND wish_owner IS NULL)::text, '2');
  PERFORM pg_temp.want('template empty', (SELECT count(*) FROM public.planning_block_items WHERE block_id = v_tblk AND deleted_at IS NULL)::text, '0');
  PERFORM pg_temp.want('no plan: removed', ((SELECT deleted_at FROM public.planning_block_items WHERE id = pg_temp.id('f4b t1')) IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('second run: nothing', public.planning_v2_move_template_wishes()::text, '0');
  -- A new plan from the template starts with no wishes.
  PERFORM pg_temp.want('copy brings no wishes', (SELECT count(*) FROM public.planning_block_items i
     JOIN public.planning_blocks b ON b.id = i.block_id
     WHERE b.entry_id = v_t AND i.deleted_at IS NULL)::text, '0');
END $$;

-- M7: deleting a Wishlist (block, plan) moves the claimer's thoughts to their
-- other Wishlist: a claimed wish becomes their Idea + a private notice, their
-- ideas and notices move with it. Restore does not duplicate. The wisher sees
-- nothing of it.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('f7'); v_a uuid; v_b uuid; v_cat uuid; v_e1 uuid; v_e2 uuid; v_b1 uuid; v_b2 uuid;
  v_w uuid; v_given uuid; v jsonb; v_before text; v_after text;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_cat := pg_temp.cat(v_rel, 'f7 cat', 'wishlist');
  v_e1 := pg_temp.entry(v_rel, v_cat, 'f7 one');
  v_b1 := pg_temp.block(v_rel, v_e1, 'f7 wl1', 'wishlist');
  v_e2 := pg_temp.entry(v_rel, v_cat, 'f7 two');
  v_b2 := pg_temp.block(v_rel, v_e2, 'f7 wl2', 'wishlist');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.save_planning_wish(pg_temp.id('f7 w'), v_b1, NULL, '{"text":"Necklace","amount_minor":12000}', NULL);
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.save_planning_wish(pg_temp.id('f7 g'), v_b1, NULL, '{"text":"Book"}', NULL);
  v_w := pg_temp.id('f7 w'); v_given := pg_temp.id('f7 g');
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.claim_planning_wish(v_w, true);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.claim_planning_wish(v_given, true);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.give_planning_wish(v_given);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.save_planning_wish_idea(pg_temp.id('f7 idea'), v_b1, NULL, '{"text":"Perfume","amount_minor":4000}');
  PERFORM pg_temp.as_user(v_a);
  v_before := public.get_planning_entry(v_e2)::text;

  -- Ama deletes the plan.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.delete_planning_entry(v_e1);
  PERFORM pg_temp.as_user(v_b);
  v := public.get_planning_entry(v_e2);
  PERFORM pg_temp.want('kofi: claimed wish is now his idea, his idea moved',
    (SELECT string_agg(d ->> 'text', ',' ORDER BY d ->> 'text') FROM jsonb_array_elements(v -> 'blocks') b,
     jsonb_array_elements(b -> 'ideas') d), 'Necklace,Perfume');
  PERFORM pg_temp.want('the idea keeps its price', (SELECT d ->> 'amount_minor' FROM jsonb_array_elements(v -> 'blocks') b,
     jsonb_array_elements(b -> 'ideas') d WHERE d ->> 'text' = 'Necklace'), '12000');
  PERFORM pg_temp.want('kofi: a private notice', (SELECT string_agg(n ->> 'text', ',') FROM jsonb_array_elements(v -> 'blocks') b,
     jsonb_array_elements(b -> 'wish_notices') n), 'Necklace');
  PERFORM pg_temp.want('claim gone', (SELECT count(*) FROM public.planning_wish_claims WHERE item_id = v_w)::text, '0');
  PERFORM pg_temp.want('a given gift keeps its claim', (SELECT count(*) FROM public.planning_wish_claims WHERE item_id = v_given)::text, '1');
  PERFORM pg_temp.as_user(v_a);
  v_after := public.get_planning_entry(v_e2)::text;
  PERFORM pg_temp.want('ama: her other Wishlist reads the same', v_after, v_before);

  -- Restore: the wish comes back unclaimed; nothing is duplicated.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.restore_planning_entry(v_e1);
  PERFORM pg_temp.want('restored unclaimed, ideas not duplicated',
    (SELECT count(*) FROM public.planning_wish_claims WHERE item_id = v_w)::text || '/' ||
    (SELECT count(*) FROM public.planning_wish_ideas WHERE author = v_b)::text, '0/2');

  -- Deleting just the Wishlist block does the same.
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.claim_planning_wish(v_w, true);
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.delete_planning_block(v_b1);
  PERFORM pg_temp.want('block delete: claim became an idea',
    (SELECT count(*) FROM public.planning_wish_claims WHERE item_id = v_w)::text || '/' ||
    (SELECT count(*) FROM public.planning_wish_ideas WHERE author = v_b AND block_id = v_b2)::text, '0/3');
  -- Kofi deleting his own claimed wish's plan: no notice about himself.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.restore_planning_block(v_b1);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.claim_planning_wish(v_w, true);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.delete_planning_entry(v_e1);
  PERFORM pg_temp.want('no notice when the claimer deleted it', (SELECT count(*) FROM public.planning_wish_notices
     WHERE user_id = v_b)::text, '2');
  PERFORM pg_temp.no_user();
END $$;

-- M7 at purge: a deleted Wishlist whose thoughts had nowhere to go moves them
-- when the purge runs, if a Wishlist exists by then.
DO $$
DECLARE v_rel uuid := pg_temp.couple('f8'); v_a uuid; v_b uuid; v_cat uuid; v_b1 uuid; v_b2 uuid;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_cat := pg_temp.cat(v_rel, 'f8 cat', 'wishlist');
  v_b1 := pg_temp.block(v_rel, pg_temp.entry(v_rel, v_cat, 'f8 one'), 'f8 wl1', 'wishlist');
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.save_planning_wish_idea(pg_temp.id('f8 idea'), v_b1, NULL, '{"text":"Watch"}');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.delete_planning_block(v_b1);
  PERFORM pg_temp.want('nowhere to go: idea stays', (SELECT block_id FROM public.planning_wish_ideas WHERE id = pg_temp.id('f8 idea'))::text, v_b1::text);
  PERFORM pg_temp.no_user();
  v_b2 := pg_temp.block(v_rel, pg_temp.entry(v_rel, v_cat, 'f8 two'), 'f8 wl2', 'wishlist');
  UPDATE public.planning_blocks SET deleted_at = now() - interval '31 days' WHERE id = v_b1;
  DELETE FROM public.planning_blocks WHERE id = v_b1;
  PERFORM pg_temp.want('purged block: idea moved', (SELECT block_id FROM public.planning_wish_ideas WHERE id = pg_temp.id('f8 idea'))::text, v_b2::text);
END $$;

-- Export: my own gifts, ideas and notices; never what others did on my wishes.
DO $$
DECLARE v_rel uuid := pg_temp.couple('f9'); v_a uuid; v_b uuid; v_blk uuid; v_e uuid; va jsonb; vb jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'f9 cat'), 'f9 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'f9 wl', 'wishlist');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.save_planning_wish(pg_temp.id('f9 w'), v_blk, NULL, '{"text":"Necklace"}', NULL);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.claim_planning_wish(pg_temp.id('f9 w'), true);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.save_planning_wish_idea(pg_temp.id('f9 idea'), v_blk, NULL, '{"text":"SecretPerfume","amount_minor":4000,"notes":"SecretNote"}');
  PERFORM pg_temp.no_user();
  INSERT INTO public.planning_wish_notices (relationship_id, block_id, user_id, wisher, wish_text)
  VALUES (v_rel, v_blk, v_b, v_a, 'SecretNotice');
  va := public.export_bundle(v_a, ARRAY[v_rel]);
  vb := public.export_bundle(v_b, ARRAY[v_rel]);
  PERFORM pg_temp.want('ama: no gifts for her', jsonb_array_length(va -> 'personal' -> 'planning_gifts' -> 'gifts_im_getting')::text, '0');
  PERFORM pg_temp.want('ama: no ideas', jsonb_array_length(va -> 'personal' -> 'planning_gifts' -> 'ideas')::text, '0');
  PERFORM pg_temp.want('ama: nothing secret anywhere', (va::text LIKE '%Secret%')::text, 'false');
  PERFORM pg_temp.want('kofi: his gift', vb -> 'personal' -> 'planning_gifts' -> 'gifts_im_getting' -> 0 ->> 'wish', 'Necklace');
  PERFORM pg_temp.want('kofi: not given yet', vb -> 'personal' -> 'planning_gifts' -> 'gifts_im_getting' -> 0 ->> 'given_at', NULL);
  PERFORM pg_temp.want('kofi: his idea', vb -> 'personal' -> 'planning_gifts' -> 'ideas' -> 0 ->> 'text', 'SecretPerfume');
  PERFORM pg_temp.want('kofi: idea notes', vb -> 'personal' -> 'planning_gifts' -> 'ideas' -> 0 ->> 'notes', 'SecretNote');
  PERFORM pg_temp.want('kofi: idea price', vb -> 'personal' -> 'planning_gifts' -> 'ideas' -> 0 ->> 'amount_minor', '4000');
  PERFORM pg_temp.want('kofi: his notice', vb -> 'personal' -> 'planning_gifts' -> 'notices' -> 0 ->> 'wish', 'SecretNotice');
  PERFORM pg_temp.want('kofi: relationship label', vb -> 'personal' -> 'planning_gifts' -> 'ideas' -> 0 ->> 'relationship', 'relationship-1');
END $$;

-- Grants on the new helpers.
DO $$
BEGIN
  PERFORM pg_temp.want('rehome helper not for authenticated',
    has_function_privilege('authenticated', 'public.planning_v2_rehome_wish_secrets(uuid,uuid[],uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('template move not for authenticated',
    has_function_privilege('authenticated', 'public.planning_v2_move_template_wishes()', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('delete entry still for authenticated',
    has_function_privilege('authenticated', 'public.delete_planning_entry(uuid)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('export_bundle not for authenticated',
    has_function_privilege('authenticated', 'public.export_bundle(uuid,uuid[])', 'EXECUTE')::text, 'false');
END $$;
ROLLBACK;
