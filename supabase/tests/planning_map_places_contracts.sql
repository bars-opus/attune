-- Memories Round 2 (docs/superpowers/plans/2026-12-07-memories-video-calendar-map.md):
-- a date night or a trip opens from the calendar (its row carries its
-- category) and from a pin on the couple map at its Where / Destination.
-- Run: psql -d attune_spec3a -v ON_ERROR_STOP=1 -q -f this
\set ON_ERROR_STOP on

BEGIN;
DO $$
DECLARE
  v_rel uuid := '36000000-0000-0000-0000-000000000001';
  v_a uuid := '36000000-0000-0000-0000-0000000000a1';
  v_b uuid := '36000000-0000-0000-0000-0000000000b1';
  v_out uuid := '36000000-0000-0000-0000-0000000000c1';
  v_dates uuid; v_trips uuid;
  v_sushi uuid := '36000000-0000-0000-0000-00000000e001';
  v_park uuid := '36000000-0000-0000-0000-00000000e002';
  v_noplace uuid := '36000000-0000-0000-0000-00000000e003';
  v_gone uuid := '36000000-0000-0000-0000-00000000e004';
  v_bali uuid := '36000000-0000-0000-0000-00000000e005';
  v_rows jsonb; v_cal jsonb;
BEGIN
  INSERT INTO auth.users (id, email) VALUES (v_a,'dp_a@t.test'),(v_b,'dp_b@t.test'),(v_out,'dp_c@t.test') ON CONFLICT DO NOTHING;
  INSERT INTO public.users (id, phone, display_name) VALUES (v_a,'+13600000001','Ama'),(v_b,'+13600000002','Kofi'),
    (v_out,'+13600000003','Esi') ON CONFLICT DO NOTHING;
  INSERT INTO public.relationships (id, user_a, user_b, status) VALUES (v_rel, v_a, v_b, 'active') ON CONFLICT DO NOTHING;
  PERFORM set_config('request.jwt.claims', format('{"sub":"%s"}', v_a), true);
  PERFORM public.get_planning_home(v_rel);
  SELECT id INTO v_dates FROM public.planning_categories WHERE relationship_id = v_rel AND seed_key = 'date_nights';
  SELECT id INTO v_trips FROM public.planning_categories WHERE relationship_id = v_rel AND seed_key = 'trips';
  PERFORM public.create_planning_entry(v_sushi, v_dates, 'Sushi', true, 'GHS', '{"date":"2026-12-20"}');
  PERFORM public.create_planning_entry(v_park, v_dates, 'Picnic', true, 'GHS', '{"date":"2026-12-05"}');
  PERFORM public.create_planning_entry(v_noplace, v_dates, 'Movie', true, 'GHS', '{"date":"2026-12-12"}');
  PERFORM public.create_planning_entry(v_gone, v_dates, 'Old', true, 'GHS', '{"date":"2026-12-01"}');
  PERFORM public.create_planning_entry(v_bali, v_trips, 'Bali', false, 'IDR');
  UPDATE public.planning_blocks SET payload = '{"title":"Where","name":"Sushi Bar","lat":5.6,"lng":-0.18}'
   WHERE entry_id = v_sushi AND block_type = 'place';
  UPDATE public.planning_blocks SET payload = '{"title":"Where","name":"Park","lat":5.5,"lng":-0.2}'
   WHERE entry_id IN (v_park, v_gone) AND block_type = 'place';
  PERFORM public.add_planning_block(gen_random_uuid(), v_bali, 'place', '{"name":"Ubud","lat":-8.5,"lng":115.2}', NULL, NULL, NULL);
  UPDATE public.planning_entries SET deleted_at = now() WHERE id = v_gone;
  -- Review fixes: a trip's pin is its Destination even under another place;
  -- the ideas list plan never gets a pin.
  PERFORM public.add_planning_block(gen_random_uuid(), v_bali, 'place', '{"name":"Hotel","lat":-8.6,"lng":115.1}', NULL, NULL, NULL);
  UPDATE public.planning_blocks SET sort_key = '0' WHERE entry_id = v_bali AND payload ->> 'name' = 'Hotel';
  UPDATE public.planning_blocks SET payload = '{"title":"Destination","name":"Ubud","lat":-8.5,"lng":115.2}'
   WHERE entry_id = v_bali AND payload ->> 'name' = 'Ubud';
  UPDATE public.planning_entries SET purpose = 'date_ideas' WHERE id = v_noplace;
  UPDATE public.planning_blocks SET payload = '{"title":"Where","name":"Cinema","lat":5.4,"lng":-0.1}'
   WHERE entry_id = v_noplace AND block_type = 'place';

  -- The map: placed, live date nights and trips, newest date first, undated last.
  SELECT jsonb_agg(to_jsonb(r)) INTO v_rows FROM public.list_planning_map_places(v_rel) r;
  IF jsonb_array_length(v_rows) <> 3 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: places %', v_rows; END IF;
  IF v_rows -> 0 ->> 'entry_id' <> v_sushi::text OR v_rows -> 1 ->> 'entry_id' <> v_park::text
     OR v_rows -> 2 ->> 'entry_id' <> v_bali::text THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: order %', v_rows; END IF;
  IF v_rows -> 0 ->> 'category_key' <> 'date_nights' OR v_rows -> 2 ->> 'category_key' <> 'trips'
     OR v_rows -> 2 ->> 'place_name' <> 'Ubud' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: kinds %', v_rows; END IF;
  IF v_rows -> 0 ->> 'title' <> 'Sushi' OR v_rows -> 0 ->> 'place_name' <> 'Sushi Bar'
     OR (v_rows -> 0 ->> 'lat')::numeric <> 5.6 OR (v_rows -> 0 ->> 'lng')::numeric <> -0.18
     OR v_rows -> 0 ->> 'date_start' <> '2026-12-20' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: row %', v_rows -> 0; END IF;

  -- The calendar says which rows are date nights.
  SELECT jsonb_agg(to_jsonb(r)) INTO v_cal FROM public.list_planning_calendar_entries(v_rel, '2026-12-01', '2026-12-31') r;
  IF (SELECT r ->> 'category_key' FROM jsonb_array_elements(v_cal) r WHERE r ->> 'entry_id' = v_sushi::text) <> 'date_nights' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: calendar key %', v_cal; END IF;

  -- An outsider sees nothing.
  PERFORM set_config('request.jwt.claims', format('{"sub":"%s"}', v_out), true);
  BEGIN
    PERFORM public.list_planning_map_places(v_rel);
    RAISE EXCEPTION 'CONTRACT VIOLATED: an outsider listed places';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM NOT LIKE 'planning:%' THEN RAISE; END IF; END;

  IF has_function_privilege('anon', 'public.list_planning_map_places(uuid)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: anon lists places'; END IF;
  IF NOT has_function_privilege('authenticated', 'public.list_planning_map_places(uuid)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: couples cannot list places'; END IF;
  IF has_function_privilege('anon', 'public.list_planning_calendar_entries(uuid, date, date)', 'EXECUTE')
     OR NOT has_function_privilege('authenticated', 'public.list_planning_calendar_entries(uuid, date, date)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: calendar grants'; END IF;
  RAISE NOTICE 'planning map places contracts: PASS';
END $$;
ROLLBACK;
