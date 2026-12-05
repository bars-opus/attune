-- supabase/tests/planning_wishlist_move_contracts.sql
-- Round 2 Task 5 (20261206100400_planning_wishlist_move): the Wishlist
-- starter becomes a Wishlist block + a gift budget (v3), and existing
-- Wishlist tables move in place into "Ours — to sort" wishes without losing
-- a typed cell.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 100410.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('m5');
  v_a uuid; v_b uuid; v_e uuid; v_t uuid; v_bud uuid; v_other uuid; v_notext uuid; v_n int; v jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'm5 cat', 'wishlist'), 'm5 plan');
  UPDATE public.planning_entries SET currency = 'GHS' WHERE id = v_e;
  v_t := pg_temp.block(v_rel, v_e, 'm5 table', 'table',
    '{"title":"Our list","columns":[{"key":"c0","label":"Item","type":"text","hint":"Headphones"},{"key":"c1","label":"Price","type":"money"},{"key":"c2","label":"Where to buy","type":"text"},{"key":"c3","label":"Got it","type":"check"},{"key":"c4","label":"For","type":"person"},{"key":"c5","label":"Colour","type":"text"}]}');
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text, cells) VALUES
    (pg_temp.id('m5 r1'), v_rel, v_t, 'a', NULL, jsonb_build_object('c0', 'Headphones', 'c1', 25000, 'c2', 'https://shop.example/h', 'c5', 'Black', 'c4', v_b)),
    (pg_temp.id('m5 r2'), v_rel, v_t, 'b', NULL, '{"c0":"Kettle","c2":"Melcom","c3":true}'),
    (pg_temp.id('m5 r3'), v_rel, v_t, 'c', NULL, '{}'),
    (pg_temp.id('m5 r4'), v_rel, v_t, 'd', NULL, '{"c1":900}'),
    (pg_temp.id('m5 r5'), v_rel, v_t, 'e', NULL, '{"c0":"  ","c3":false}');
  v_bud := pg_temp.block(v_rel, v_e, 'm5 budget', 'budget', jsonb_build_object('source_block_id', v_t));
  -- A table in another category, and one with no text column: untouched.
  v_other := pg_temp.block(v_rel, pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'm5 other'), 'm5 other plan'), 'm5 other t', 'table',
    '{"columns":[{"key":"c0","label":"Item","type":"text"}]}');
  v_notext := pg_temp.block(v_rel, v_e, 'm5 notext', 'table', '{"columns":[{"key":"c0","label":"Cost","type":"money"}]}');

  v_n := public.planning_v2_move_wishlist_tables();
  PERFORM pg_temp.want('moved one table', (v_n >= 1)::text, 'true');

  PERFORM pg_temp.want('same block, now a wishlist', (SELECT block_type FROM public.planning_blocks WHERE id = v_t), 'wishlist');
  PERFORM pg_temp.want('payload is the title', (SELECT payload::text FROM public.planning_blocks WHERE id = v_t), '{"title": "Our list"}');
  -- move_keeps_every_cell
  SELECT jsonb_build_object('text', text, 'amount', amount_minor, 'cur', currency, 'url', url, 'notes', notes,
                            'owner', wish_owner, 'given', wish_given_at IS NOT NULL, 'cells', cells)
    INTO v FROM public.planning_block_items WHERE id = pg_temp.id('m5 r1');
  PERFORM pg_temp.want('r1 name', v ->> 'text', 'Headphones');
  PERFORM pg_temp.want('r1 price', v ->> 'amount', '25000');
  PERFORM pg_temp.want('r1 currency', v ->> 'cur', 'GHS');
  PERFORM pg_temp.want('r1 url from Where', v ->> 'url', 'https://shop.example/h');
  PERFORM pg_temp.want('r1 notes keep the rest', v ->> 'notes', E'For: Kofi\nColour: Black');
  PERFORM pg_temp.want('r1 to sort', v ->> 'owner', NULL);
  PERFORM pg_temp.want('r1 not given', v ->> 'given', 'false');
  PERFORM pg_temp.want('r1 cells cleared', v ->> 'cells', NULL);
  SELECT jsonb_build_object('text', text, 'notes', notes, 'given', wish_given_at IS NOT NULL, 'url', url)
    INTO v FROM public.planning_block_items WHERE id = pg_temp.id('m5 r2');
  PERFORM pg_temp.want('r2 name', v ->> 'text', 'Kettle');
  PERFORM pg_temp.want('r2 Where (not a url) to notes', v ->> 'notes', 'Where to buy: Melcom');
  PERFORM pg_temp.want('r2 no url', v ->> 'url', NULL);
  PERFORM pg_temp.want('r2 Got it -> Given', v ->> 'given', 'true');
  PERFORM pg_temp.want('empty row deleted', ((SELECT deleted_at FROM public.planning_block_items WHERE id = pg_temp.id('m5 r3')) IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('blank name + unticked only: deleted', ((SELECT deleted_at FROM public.planning_block_items WHERE id = pg_temp.id('m5 r5')) IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('price-only row named Wish', (SELECT text || '/' || amount_minor FROM public.planning_block_items WHERE id = pg_temp.id('m5 r4')), 'Wish/900');
  PERFORM pg_temp.want('budget still follows it', (SELECT payload ->> 'source_block_id' FROM public.planning_blocks WHERE id = v_bud), v_t::text);
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('budget source wishlist, nothing claimed',
    (public.planning_v2_block_object(v_bud) -> 'computed' ->> 'source') || '/' || (public.planning_v2_block_object(v_bud) -> 'computed' ->> 'spent_minor'),
    'wishlist/0');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('other category untouched', (SELECT block_type FROM public.planning_blocks WHERE id = v_other), 'table');
  PERFORM pg_temp.want('no-text table untouched', (SELECT block_type FROM public.planning_blocks WHERE id = v_notext), 'table');
  PERFORM pg_temp.want('second run changes nothing', public.planning_v2_move_wishlist_tables()::text, '0');
END $$;

-- Starter v3; an unedited template re-seeds to it.
DO $$
DECLARE v_rel uuid := pg_temp.couple('m5s'); v jsonb;
BEGIN
  PERFORM pg_temp.want('starter v3', (SELECT version FROM public.planning_starter_templates WHERE seed_key = 'wishlist')::text, '3');
  PERFORM pg_temp.want('starter blocks', (SELECT jsonb_path_query_array(blocks, '$[*].type')::text
     FROM public.planning_starter_templates WHERE seed_key = 'wishlist'), '["wishlist", "budget"]');
  PERFORM public.planning_v2_ensure_starters(v_rel);
  SELECT jsonb_agg(b.block_type ORDER BY b.sort_key) INTO v
  FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
  JOIN public.planning_categories c ON c.id = e.category_id
  WHERE c.relationship_id = v_rel AND c.seed_key = 'wishlist' AND e.is_template AND b.deleted_at IS NULL;
  PERFORM pg_temp.want('new couple template', v::text, '["wishlist", "budget"]');
  PERFORM pg_temp.want('template budget follows the wishlist', (
    SELECT (bud.payload ->> 'source_block_id') = w.id::text
    FROM public.planning_blocks bud JOIN public.planning_blocks w ON w.entry_id = bud.entry_id AND w.block_type = 'wishlist'
    JOIN public.planning_entries e ON e.id = bud.entry_id JOIN public.planning_categories c ON c.id = e.category_id
    WHERE c.relationship_id = v_rel AND c.seed_key = 'wishlist' AND bud.block_type = 'budget' AND bud.deleted_at IS NULL)::text, 'true');
  -- Live data moved by the migration: no Wishlist-category table with a text column remains.
  PERFORM pg_temp.want('live data moved', (SELECT count(*) FROM public.planning_blocks b
     JOIN public.planning_entries e ON e.id = b.entry_id JOIN public.planning_categories c ON c.id = e.category_id
     WHERE (c.seed_key = 'wishlist' OR c.gallery_key = 'wishlist') AND b.block_type = 'table' AND b.deleted_at IS NULL
       AND EXISTS (SELECT 1 FROM jsonb_array_elements(b.payload -> 'columns') x WHERE x ->> 'type' = 'text'))::text, '0');
END $$;
ROLLBACK;
