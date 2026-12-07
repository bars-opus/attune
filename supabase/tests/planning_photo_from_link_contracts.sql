-- A photo from a link (owner 2026-12-07): planning_photo_link_target is the
-- check planning-link-preview runs AS the user before it fetches anything.
-- Run: psql -q -d attune_spec3a -f supabase/tests/planning_photo_from_link_contracts.sql
\set ON_ERROR_STOP on

BEGIN;
DO $$
DECLARE
  v_rel uuid := '7f9a0000-0000-0000-0000-000000000001';
  v_a uuid := '7f9a0000-0000-0000-0000-0000000000a1';
  v_b uuid := '7f9a0000-0000-0000-0000-0000000000b1';
  v_x uuid := '7f9a0000-0000-0000-0000-0000000000e1';
  v_trips uuid;
  v_entry uuid := '7f9a0000-0000-0000-0000-00000000e001';
  v_photo uuid := '7f9a0000-0000-0000-0000-00000000b001';
  v_link uuid := '7f9a0000-0000-0000-0000-00000000b002';
  v_url text := 'https://www.pinterest.com/pin/1234567890/';
  v_r jsonb;
  v_i int;
  v_path text;
BEGIN
  INSERT INTO auth.users (id, email) VALUES (v_a,'pl_a@t.test'),(v_b,'pl_b@t.test'),(v_x,'pl_x@t.test') ON CONFLICT DO NOTHING;
  INSERT INTO public.users (id, phone, display_name) VALUES
    (v_a,'+17900000001','Ama'),(v_b,'+17900000002','Kofi'),(v_x,'+17900000003','X') ON CONFLICT DO NOTHING;
  INSERT INTO public.relationships (id, user_a, user_b, status) VALUES (v_rel, v_a, v_b, 'active') ON CONFLICT DO NOTHING;
  PERFORM set_config('request.jwt.claims', format('{"sub":"%s"}', v_a), true);
  PERFORM public.get_planning_home(v_rel);
  SELECT id INTO v_trips FROM public.planning_categories WHERE relationship_id = v_rel AND seed_key = 'trips';
  PERFORM public.create_planning_entry(v_entry, v_trips, 'Bali', false, 'GHS');
  PERFORM public.add_planning_block(v_photo, v_entry, 'photo', '{"title":"Cover"}', NULL, NULL, NULL);
  PERFORM public.add_planning_block(v_link, v_entry, 'link', '{"label":"Stay"}', NULL, NULL, NULL);

  -- 1. A member gets where to store it: the block, its plan and couple.
  v_r := public.planning_photo_link_target(v_photo, v_url);
  IF v_r ->> 'block_id' <> v_photo::text OR v_r ->> 'url' <> v_url
     OR v_r ->> 'relationship_id' <> v_rel::text OR v_r ->> 'entry_id' <> v_entry::text THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: photo link target %', v_r;
  END IF;

  -- 2. Only a photo block, and only a web address.
  BEGIN PERFORM public.planning_photo_link_target(v_link, v_url);
    RAISE EXCEPTION 'EXPLOIT: a link block took a photo';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'planning:invalid_input' THEN RAISE; END IF; END;
  BEGIN PERFORM public.planning_photo_link_target(v_photo, 'file:///etc/passwd');
    RAISE EXCEPTION 'EXPLOIT: a file address accepted';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'planning:invalid_input' THEN RAISE; END IF; END;
  BEGIN PERFORM public.planning_photo_link_target(v_photo, 'https://a.example/' || repeat('x', 2048));
    RAISE EXCEPTION 'EXPLOIT: an over-long address accepted';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'planning:invalid_input' THEN RAISE; END IF; END;
  BEGIN PERFORM public.planning_photo_link_target(v_photo, NULL);
    RAISE EXCEPTION 'EXPLOIT: no address accepted';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'planning:invalid_input' THEN RAISE; END IF; END;

  -- 3. Never for someone outside the couple, nor for a deleted block.
  PERFORM set_config('request.jwt.claims', format('{"sub":"%s"}', v_x), true);
  BEGIN PERFORM public.planning_photo_link_target(v_photo, v_url);
    RAISE EXCEPTION 'EXPLOIT: a stranger fetched into a couple''s photos';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM NOT IN ('planning:not_found', 'planning:forbidden') THEN RAISE; END IF; END;
  PERFORM set_config('request.jwt.claims', format('{"sub":"%s"}', v_a), true);

  -- 4. A full block (10 photos) has no room.
  FOR v_i IN 1..10 LOOP
    v_path := v_rel::text || '/' || v_entry::text || '/full' || v_i || '.jpg';
    INSERT INTO storage.objects (bucket_id, name, metadata)
      VALUES ('planning-media', v_path, '{"mimetype":"image/jpeg","size":1000}');
    PERFORM public.add_planning_photo(v_photo, v_path);
  END LOOP;
  BEGIN PERFORM public.planning_photo_link_target(v_photo, v_url);
    RAISE EXCEPTION 'EXPLOIT: an 11th photo was let through';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'planning:limit_reached' THEN RAISE; END IF; END;
  PERFORM public.remove_planning_photo(v_photo, v_rel::text || '/' || v_entry::text || '/full10.jpg');

  -- 5. The same 30-a-minute limit as link previews, one counter: 1 call
  --    so far (contract 1) plus 29 here makes 30.
  FOR v_i IN 1..29 LOOP PERFORM public.planning_photo_link_target(v_photo, v_url); END LOOP;
  BEGIN PERFORM public.planning_photo_link_target(v_photo, v_url);
    RAISE EXCEPTION 'EXPLOIT: a 31st fetch in a minute allowed';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'planning:rate_limited' THEN RAISE; END IF; END;

  -- 6. A deleted block is gone.
  DELETE FROM public.planning_link_preview_requests WHERE user_id = v_a;
  PERFORM public.delete_planning_block(v_photo);
  BEGIN PERFORM public.planning_photo_link_target(v_photo, v_url);
    RAISE EXCEPTION 'EXPLOIT: a deleted block took a photo';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'planning:not_found' THEN RAISE; END IF; END;
END $$;
ROLLBACK;
