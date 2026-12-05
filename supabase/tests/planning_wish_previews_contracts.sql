-- supabase/tests/planning_wish_previews_contracts.sql
-- Round 2 Task 4 (20261206100300_planning_wish_previews): a wish's link
-- preview through the Link block's machinery (the planning-link-preview
-- function with item_id), and the purge keeping/cleaning its picture.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 100310.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('p4'); v_out uuid := pg_temp.couple('p4o');
  v_a uuid; v_e uuid; v_blk uuid; v_w uuid; v jsonb; v_ver int; v_chk uuid;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'p4 cat', 'wishlist'), 'p4 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'p4 wl', 'wishlist');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.save_planning_wish(pg_temp.id('p4 w'), v_blk, NULL, '{"text":"Scarf","url":"https://shop.example/s"}', NULL);
  PERFORM public.save_planning_wish(pg_temp.id('p4 nourl'), v_blk, NULL, '{"text":"Hat"}', NULL);
  v_w := pg_temp.id('p4 w');
  v := public.planning_wish_preview_target(v_w);
  PERFORM pg_temp.want('target url', v ->> 'url', 'https://shop.example/s');
  PERFORM pg_temp.want('target item', v ->> 'item_id', v_w::text);
  PERFORM pg_temp.want('target entry', v ->> 'entry_id', v_e::text);
  PERFORM pg_temp.want('target rel', v ->> 'relationship_id', v_rel::text);
  PERFORM pg_temp.want('no url refused', pg_temp.err(format('SELECT public.planning_wish_preview_target(%L)', pg_temp.id('p4 nourl'))),
    'planning:invalid_input');
  PERFORM pg_temp.no_user();
  v_chk := pg_temp.item(v_rel, pg_temp.block(v_rel, v_e, 'p4 list'), 'Milk', v_a);
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('checklist item refused', pg_temp.err(format('SELECT public.planning_wish_preview_target(%L)', v_chk)),
    'planning:invalid_input');
  PERFORM pg_temp.as_user(pg_temp.a(v_out));
  PERFORM pg_temp.want('outsider', pg_temp.err(format('SELECT public.planning_wish_preview_target(%L)', v_w)), 'planning:not_found');
  PERFORM pg_temp.no_user();

  -- The setter (service role): matching url writes, no version bump.
  v_ver := pg_temp.ver(v_w);
  PERFORM pg_temp.want('applied', public.set_planning_wish_preview(v_w, 'https://shop.example/s',
    jsonb_build_object('status', 'ok', 'title', 'Blue scarf', 'host', 'shop.example',
                       'image_path', v_rel || '/' || v_e || '/preview-1.jpg'))::text, 'true');
  PERFORM pg_temp.want('version kept', pg_temp.ver(v_w)::text, v_ver::text);
  v := (SELECT link_preview FROM public.planning_block_items WHERE id = v_w);
  PERFORM pg_temp.want('title', v ->> 'title', 'Blue scarf');
  PERFORM pg_temp.want('image kept', v ->> 'image_path', v_rel || '/' || v_e || '/preview-1.jpg');
  PERFORM pg_temp.want('stale url ignored', public.set_planning_wish_preview(v_w, 'https://other.example', '{"status":"ok"}')::text, 'false');
  PERFORM public.set_planning_wish_preview(v_w, 'https://shop.example/s',
    jsonb_build_object('status', 'ok', 'image_path', 'someone/else/x.jpg'));
  PERFORM pg_temp.want('foreign image dropped',
    (SELECT link_preview ->> 'image_path' FROM public.planning_block_items WHERE id = v_w), NULL);
  PERFORM pg_temp.want('no image: queued old one', (SELECT count(*) FROM public.media_deletion_queue
     WHERE object_name = v_rel || '/' || v_e || '/preview-1.jpg')::text, '1');
END $$;

DO $$
BEGIN
  PERFORM pg_temp.want('setter not for authenticated',
    has_function_privilege('authenticated', 'public.set_planning_wish_preview(uuid,text,jsonb)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('setter for service_role',
    has_function_privilege('service_role', 'public.set_planning_wish_preview(uuid,text,jsonb)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('target for authenticated',
    has_function_privilege('authenticated', 'public.planning_wish_preview_target(uuid)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('target not anon',
    has_function_privilege('anon', 'public.planning_wish_preview_target(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('purge knows wish previews',
    (pg_get_functiondef('public.planning_v2_purge'::regproc) LIKE '%link_preview%')::text, 'true');
END $$;
ROLLBACK;
