-- Memories videos (docs/superpowers/plans/2026-12-07-memories-video-calendar-map.md, Round 1):
-- a photo block holds MP4 videos beside its photos, each with a JPEG poster
-- of the same name. Run: psql -d attune_spec3a -v ON_ERROR_STOP=1 -q -f this
\set ON_ERROR_STOP on

BEGIN;
DO $$
DECLARE
  v_rel uuid := '35000000-0000-0000-0000-000000000001';
  v_a uuid := '35000000-0000-0000-0000-0000000000a1';
  v_b uuid := '35000000-0000-0000-0000-0000000000b1';
  v_trips uuid;
  v_trip uuid := '35000000-0000-0000-0000-00000000e001';
  v_photo uuid := '35000000-0000-0000-0000-00000000b001';
  v_text uuid := '35000000-0000-0000-0000-00000000b002';
  v_dir text; v_vid text; v_poster text; v_nop text; v_big text; v_jpg text;
  v_o jsonb; v_v int; v_err text;
BEGIN
  INSERT INTO auth.users (id, email) VALUES (v_a,'pv_a@t.test'),(v_b,'pv_b@t.test') ON CONFLICT DO NOTHING;
  INSERT INTO public.users (id, phone, display_name) VALUES (v_a,'+13500000001','Ama'),(v_b,'+13500000002','Kofi') ON CONFLICT DO NOTHING;
  INSERT INTO public.relationships (id, user_a, user_b, status) VALUES (v_rel, v_a, v_b, 'active') ON CONFLICT DO NOTHING;
  PERFORM set_config('request.jwt.claims', format('{"sub":"%s"}', v_a), true);
  PERFORM public.get_planning_home(v_rel);
  SELECT id INTO v_trips FROM public.planning_categories WHERE relationship_id = v_rel AND seed_key = 'trips';
  PERFORM public.create_planning_entry(v_trip, v_trips, 'Bali', false, 'IDR');
  PERFORM public.add_planning_block(v_photo, v_trip, 'photo', '{"title":"Memories"}', NULL, NULL, NULL);
  PERFORM public.add_planning_block(v_text, v_trip, 'link', '{"url":"https://a.example/"}', NULL, NULL, NULL);

  v_dir := v_rel || '/' || v_trip || '/';
  v_vid := v_dir || 'v1.mp4'; v_poster := v_dir || 'v1.jpg';
  v_nop := v_dir || 'v2.mp4'; v_big := v_dir || 'v3.mp4'; v_jpg := v_dir || 'p1.jpg';
  INSERT INTO storage.objects (bucket_id, name, metadata, created_at) VALUES
    ('planning-media', v_vid, '{"mimetype":"video/mp4","size":2000000}', now() - interval '3 days'),
    ('planning-media', v_poster, '{"mimetype":"image/jpeg","size":40000}', now() - interval '3 days'),
    ('planning-media', v_nop, '{"mimetype":"video/mp4","size":2000}', now()),
    ('planning-media', v_big, '{"mimetype":"video/mp4","size":26214401}', now()),
    ('planning-media', v_dir || 'v3.jpg', '{"mimetype":"image/jpeg","size":40000}', now()),
    ('planning-media', v_jpg, '{"mimetype":"image/jpeg","size":10}', now());

  -- A video joins the photos, in order, with its details.
  PERFORM public.add_planning_photo(v_photo, v_jpg);
  v_o := public.add_planning_video(v_photo, v_vid, 12500, 720, 1280);
  IF v_o -> 'payload' -> 'paths' <> jsonb_build_array(v_jpg, v_vid) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: paths %', v_o -> 'payload' -> 'paths'; END IF;
  IF v_o -> 'payload' -> 'videos' -> v_vid <> '{"duration_ms":12500,"width":720,"height":1280}'::jsonb THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: video details %', v_o -> 'payload' -> 'videos'; END IF;
  -- The same video twice is one.
  v_o := public.add_planning_video(v_photo, v_vid, 12500, 720, 1280);
  IF jsonb_array_length(v_o -> 'payload' -> 'paths') <> 2 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: doubled'; END IF;

  -- Refused: no poster, too big, a jpg path, bad details, not a photo block, an outsider.
  FOREACH v_err IN ARRAY ARRAY[
    format('SELECT public.add_planning_video(%L, %L, 1000, 720, 1280)', v_photo, v_nop),
    format('SELECT public.add_planning_video(%L, %L, 1000, 720, 1280)', v_photo, v_big),
    format('SELECT public.add_planning_video(%L, %L, 1000, 720, 1280)', v_photo, v_jpg),
    format('SELECT public.add_planning_video(%L, %L, 0, 720, 1280)', v_photo, v_vid || 'x'),
    format('SELECT public.add_planning_video(%L, %L, 200000, 720, 1280)', v_photo, v_dir || 'v3.mp4'),
    format('SELECT public.add_planning_video(%L, %L, 1000, 0, 1280)', v_photo, v_dir || 'v3.mp4'),
    format('SELECT public.add_planning_video(%L, %L, 1000, 720, 1280)', v_text, v_vid)]
  LOOP
    BEGIN
      EXECUTE v_err;
      RAISE EXCEPTION 'CONTRACT VIOLATED: accepted %', v_err;
    EXCEPTION WHEN raise_exception THEN
      IF SQLERRM NOT IN ('planning:invalid_input', 'planning:not_found') THEN RAISE; END IF;
    END;
  END LOOP;
  PERFORM set_config('request.jwt.claims', format('{"sub":"%s"}', '35000000-0000-0000-0000-0000000000c1'), true);
  BEGIN
    PERFORM public.add_planning_video(v_photo, v_vid, 1000, 720, 1280);
    RAISE EXCEPTION 'CONTRACT VIOLATED: an outsider added a video';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM NOT LIKE 'planning:%' THEN RAISE; END IF; END;
  PERFORM set_config('request.jwt.claims', format('{"sub":"%s"}', v_a), true);

  -- Review fixes: a file is listed once in a plan; a poster is never a photo.
  PERFORM public.add_planning_block('35000000-0000-0000-0000-00000000b003', v_trip, 'photo', '{"title":"More"}', NULL, NULL, NULL);
  FOREACH v_err IN ARRAY ARRAY[
    format('SELECT public.add_planning_video(%L, %L, 1000, 720, 1280)', '35000000-0000-0000-0000-00000000b003', v_vid),
    format('SELECT public.add_planning_photo(%L, %L)', '35000000-0000-0000-0000-00000000b003', v_poster),
    format('SELECT public.add_planning_photo(%L, %L)', '35000000-0000-0000-0000-00000000b003', v_jpg),
    format('SELECT public.add_planning_photo(%L, %L)', v_photo, v_poster)]
  LOOP
    BEGIN
      EXECUTE v_err;
      RAISE EXCEPTION 'CONTRACT VIOLATED: accepted %', v_err;
    EXCEPTION WHEN raise_exception THEN
      IF SQLERRM <> 'planning:invalid_input' THEN RAISE; END IF;
    END;
  END LOOP;
  -- A new block can't arrive with videos; a copy doesn't carry them.
  v_o := public.add_planning_block('35000000-0000-0000-0000-00000000b004', v_trip, 'photo',
    '{"title":"X","videos":{"x":"forged"}}', NULL, NULL, NULL);
  IF (v_o -> 'payload') ? 'videos' THEN RAISE EXCEPTION 'CONTRACT VIOLATED: forged videos kept %', v_o -> 'payload'; END IF;
  PERFORM public.duplicate_planning_entry(v_trip, '35000000-0000-0000-0000-00000000e009', 'Bali again');
  IF EXISTS (SELECT 1 FROM public.planning_blocks WHERE entry_id = '35000000-0000-0000-0000-00000000e009'
              AND block_type = 'photo' AND payload ? 'videos') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a copy carried videos'; END IF;

  -- A title edit keeps the server's videos (the client never sends them).
  SELECT version INTO v_v FROM public.planning_blocks WHERE id = v_photo;
  v_o := public.update_planning_block(v_photo, v_v, '{"title":"Our night","videos":{}}', NULL, NULL);
  IF NOT (v_o -> 'payload' -> 'videos') ? v_vid THEN RAISE EXCEPTION 'CONTRACT VIOLATED: edit dropped videos'; END IF;

  -- The sweep keeps a listed video's poster.
  PERFORM public.planning_v2_purge();
  IF EXISTS (SELECT 1 FROM public.media_deletion_queue WHERE bucket_id = 'planning-media' AND object_name IN (v_vid, v_poster)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a used video or its poster was swept'; END IF;

  -- Removing a video takes its poster and details with it.
  v_o := public.remove_planning_photo(v_photo, v_vid);
  IF v_o -> 'payload' -> 'paths' <> jsonb_build_array(v_jpg) OR (v_o -> 'payload' -> 'videos') ? v_vid THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: remove left %', v_o -> 'payload'; END IF;
  IF (SELECT count(*) FROM public.media_deletion_queue WHERE bucket_id = 'planning-media' AND object_name IN (v_vid, v_poster)) <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: video or poster not queued'; END IF;

  -- A deleted block's videos and posters go when it is purged.
  UPDATE storage.objects SET metadata = '{"mimetype":"video/mp4","size":3000}' WHERE name = v_big;
  PERFORM public.add_planning_video(v_photo, v_big, 1000, 720, 1280);
  UPDATE public.planning_blocks SET deleted_at = now() - interval '31 days' WHERE id = v_photo;
  DELETE FROM public.media_deletion_queue WHERE bucket_id = 'planning-media';
  PERFORM public.planning_v2_purge();
  IF (SELECT count(*) FROM public.media_deletion_queue WHERE bucket_id = 'planning-media' AND object_name IN (v_big, v_dir || 'v3.jpg')) <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: purge missed a video or poster'; END IF;

  IF has_function_privilege('anon', 'public.add_planning_video(uuid, text, integer, integer, integer)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: anon can add videos'; END IF;
  IF NOT has_function_privilege('authenticated', 'public.add_planning_video(uuid, text, integer, integer, integer)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: couples cannot add videos'; END IF;
  IF has_function_privilege('authenticated', 'public.planning_v2_photo_files(jsonb)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: helper exposed'; END IF;
  RAISE NOTICE 'planning photo videos contracts: PASS';
END $$;
ROLLBACK;
