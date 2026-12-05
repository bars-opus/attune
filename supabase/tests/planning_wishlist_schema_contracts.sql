-- supabase/tests/planning_wishlist_schema_contracts.sql
-- Round 2 Task 1 (20261206100000_planning_wishlist): the wishlist block, wish
-- columns, the secret side tables, caller-only reads and the guard that keeps
-- the generic item RPCs off wishes.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 100010.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('w1');
  v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_w uuid; v_chk uuid; v jsonb; v_new uuid;
  v_tpl uuid; v_tblk uuid; v_tw uuid; v_cat uuid;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_cat := pg_temp.cat(v_rel, 'w1 cat', 'wishlist');
  v_e := pg_temp.entry(v_rel, v_cat, 'w1 plan');

  -- A wishlist block through the RPC; a payload with columns is refused.
  PERFORM pg_temp.as_user(v_a);
  v := public.add_planning_block(pg_temp.id('w1 wl'), v_e, 'wishlist', '{"title":"Wishlist"}', NULL, NULL, NULL);
  PERFORM pg_temp.want('wishlist block type', v ->> 'block_type', 'wishlist');
  PERFORM pg_temp.want('extra payload refused',
    pg_temp.err(format('SELECT public.add_planning_block(%L, %L, ''wishlist'', ''{"title":"x","columns":[]}'', NULL, NULL, NULL)',
      pg_temp.id('w1 wl2'), v_e)), 'planning:invalid_input');
  PERFORM pg_temp.no_user();
  v_blk := pg_temp.id('w1 wl');
  v_chk := pg_temp.block(v_rel, v_e, 'w1 list');

  -- A wish written directly (its RPCs are Task 2).
  v_w := pg_temp.item(v_rel, v_blk, 'Scarf', v_a);
  UPDATE public.planning_block_items
     SET wish_owner = v_a, url = 'https://shop.example/scarf', notes = 'Size M, blue', important = true, amount_minor = 5000
   WHERE id = v_w;

  PERFORM pg_temp.as_user(v_a);
  v := public.planning_v2_item_object(v_w);
  PERFORM pg_temp.want('url', v ->> 'url', 'https://shop.example/scarf');
  PERFORM pg_temp.want('owner', v ->> 'wish_owner', v_a::text);
  PERFORM pg_temp.want('given key present', (v ? 'wish_given_at')::text, 'true');
  PERFORM pg_temp.want('preview key present', (v ? 'link_preview')::text, 'true');
  PERFORM pg_temp.want('not claimed by me', v ->> 'claimed_by_me', 'false');

  -- Kofi claims (directly): only Kofi's read says so.
  INSERT INTO public.planning_wish_claims (item_id, claimer) VALUES (v_w, v_b);
  PERFORM pg_temp.want('wisher read: claimed_by_me false', public.planning_v2_item_object(v_w) ->> 'claimed_by_me', 'false');
  PERFORM pg_temp.want('wisher read: no claimer anywhere',
    (public.planning_v2_item_object(v_w)::text LIKE '%claimer%')::text, 'false');
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('claimer read: claimed_by_me true', public.planning_v2_item_object(v_w) ->> 'claimed_by_me', 'true');

  -- Ideas and notices: each caller sees only their own.
  INSERT INTO public.planning_wish_ideas (id, relationship_id, block_id, author, text)
  VALUES (pg_temp.id('idea b'), v_rel, v_blk, v_b, 'Kofi idea'), (pg_temp.id('idea a'), v_rel, v_blk, v_a, 'Ama idea');
  INSERT INTO public.planning_wish_notices (relationship_id, block_id, user_id, wisher, wish_text)
  VALUES (v_rel, v_blk, v_b, v_a, 'Old hat'), (v_rel, v_blk, v_a, v_b, 'Old shoes');
  v := public.planning_v2_block_object(v_blk);
  PERFORM pg_temp.want('kofi sees one idea', jsonb_array_length(v -> 'ideas')::text, '1');
  PERFORM pg_temp.want('kofi idea text', v -> 'ideas' -> 0 ->> 'text', 'Kofi idea');
  PERFORM pg_temp.want('kofi one notice', v -> 'wish_notices' -> 0 ->> 'text', 'Old hat');
  PERFORM pg_temp.want('kofi never sees Ama idea', (v::text LIKE '%Ama idea%')::text, 'false');
  PERFORM pg_temp.as_user(v_a);
  v := public.planning_v2_block_object(v_blk);
  PERFORM pg_temp.want('ama sees her idea only', v -> 'ideas' -> 0 ->> 'text', 'Ama idea');
  PERFORM pg_temp.want('ama never sees Kofi idea', (v::text LIKE '%Kofi idea%')::text, 'false');
  PERFORM pg_temp.want('ama never sees Kofi notice', (v::text LIKE '%Old hat%')::text, 'false');
  PERFORM pg_temp.want('checklist block has no ideas key', (public.planning_v2_block_object(v_chk) ? 'ideas')::text, 'false');
  PERFORM pg_temp.no_user();

  -- generic_rpcs_refused_on_wishes: either partner, every generic path.
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('update refused', pg_temp.err(format(
    'SELECT public.update_planning_block_item(%L, %s, ''x'', NULL, NULL, NULL, ''{}''::jsonb)', v_w, pg_temp.ver(v_w))),
    'planning:invalid_input');
  PERFORM pg_temp.want('delete refused', pg_temp.err(format('SELECT public.delete_planning_block_item(%L)', v_w)),
    'planning:invalid_input');
  PERFORM pg_temp.want('check refused', pg_temp.err(format(
    'SELECT public.set_planning_block_item_checked(%L, true, %L)', v_w, gen_random_uuid())), 'planning:invalid_input');
  PERFORM pg_temp.want('move refused', pg_temp.err(format('SELECT public.move_planning_block_item(%L, NULL)', v_w)),
    'planning:invalid_input');
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('owner update refused too', pg_temp.err(format(
    'SELECT public.update_planning_block_item(%L, %s, ''x'', NULL, NULL, NULL, ''{}''::jsonb)', v_w, pg_temp.ver(v_w))),
    'planning:invalid_input');
  PERFORM pg_temp.want('owner delete refused too', pg_temp.err(format('SELECT public.delete_planning_block_item(%L)', v_w)),
    'planning:invalid_input');
  PERFORM pg_temp.no_user();
  -- Restore of a (directly) deleted wish: refused.
  PERFORM pg_temp.item(v_rel, v_blk, 'Gone', v_a);
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = pg_temp.id('Gone');
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('restore refused', (pg_temp.err(format('SELECT public.restore_planning_block_item(%L)', pg_temp.id('Gone'))) IN
    ('planning:invalid_input', 'planning:not_found'))::text, 'true');
  PERFORM pg_temp.no_user();
  -- A checklist item is untouched by the guard.
  PERFORM pg_temp.item(v_rel, v_chk, 'Milk', v_a);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.delete_planning_block_item(pg_temp.id('Milk'));
  PERFORM pg_temp.no_user();

  -- A template's wishes stay editable by the template paths.
  v_tpl := gen_random_uuid();
  INSERT INTO public.planning_entries (id, relationship_id, category_id, title, is_template, last_activity_at)
  VALUES (v_tpl, v_rel, v_cat, 'tpl', true, now());
  v_tblk := pg_temp.block(v_rel, v_tpl, 'w1 tpl wl', 'wishlist', '{}');
  v_tw := pg_temp.item(v_rel, v_tblk, 'Tpl wish', v_a);
  PERFORM pg_temp.as_user(v_a);
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = v_tw;
  PERFORM pg_temp.no_user();

  -- Duplicate: wishes copied with owner/url/notes/important, given cleared, no claim/ideas.
  UPDATE public.planning_block_items SET wish_given_at = now() WHERE id = v_w;
  v_new := gen_random_uuid();
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.duplicate_planning_entry(v_e, v_new, 'w1 copy');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('copied wish', (SELECT count(*) FROM public.planning_block_items i
      JOIN public.planning_blocks b ON b.id = i.block_id
     WHERE b.entry_id = v_new AND b.block_type = 'wishlist' AND i.deleted_at IS NULL
       AND i.text = 'Scarf' AND i.wish_owner = v_a AND i.url = 'https://shop.example/scarf'
       AND i.notes = 'Size M, blue' AND i.important AND i.wish_given_at IS NULL)::text, '1');
  PERFORM pg_temp.want('no claim copied', (SELECT count(*) FROM public.planning_wish_claims c
      JOIN public.planning_block_items i ON i.id = c.item_id JOIN public.planning_blocks b ON b.id = i.block_id
     WHERE b.entry_id = v_new)::text, '0');
  PERFORM pg_temp.want('no idea copied', (SELECT count(*) FROM public.planning_wish_ideas d
      JOIN public.planning_blocks b ON b.id = d.block_id WHERE b.entry_id = v_new)::text, '0');

  -- The flag.
  PERFORM pg_temp.want('flag on', (SELECT enabled FROM public.feature_flags WHERE key = 'planning_workspace_r2')::text, 'true');
END $$;

-- Grants and RLS on the secret tables.
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['planning_wish_claims', 'planning_wish_ideas', 'planning_wish_notices'] LOOP
    PERFORM pg_temp.want(t || ' rls on', (SELECT relrowsecurity FROM pg_class WHERE oid = ('public.' || t)::regclass)::text, 'true');
    PERFORM pg_temp.want(t || ' authenticated no select', has_table_privilege('authenticated', 'public.' || t, 'SELECT')::text, 'false');
    PERFORM pg_temp.want(t || ' anon no select', has_table_privilege('anon', 'public.' || t, 'SELECT')::text, 'false');
    PERFORM pg_temp.want(t || ' authenticated no insert', has_table_privilege('authenticated', 'public.' || t, 'INSERT')::text, 'false');
  END LOOP;
  PERFORM pg_temp.want('guard not executable by authenticated',
    has_function_privilege('authenticated', 'public.planning_wish_guard()', 'EXECUTE')::text, 'false');
END $$;
ROLLBACK;
