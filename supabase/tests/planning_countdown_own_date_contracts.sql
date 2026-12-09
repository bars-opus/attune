-- A countdown can hold its own date (20261214100800, owner 2026-12-06): tap
-- the countdown, pick a date, it counts to it. A Date block it is linked to
-- still wins; with neither, the plan's first Date block as before. Other
-- blocks (but Date) still refuse dates. Run on attune_spec3a.
BEGIN;
INSERT INTO auth.users (id) VALUES ('7c2a0000-0000-0000-0000-0000000000a1'), ('7c2a0000-0000-0000-0000-0000000000b2')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name) VALUES
  ('7c2a0000-0000-0000-0000-0000000000a1', '+233279970001', 'Ama'),
  ('7c2a0000-0000-0000-0000-0000000000b2', '+233279970002', 'Kofi')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships (id, user_a, user_b, status, started_at, created_at) VALUES
  ('7c2b0000-0000-0000-0000-000000000001', '7c2a0000-0000-0000-0000-0000000000a1',
   '7c2a0000-0000-0000-0000-0000000000b2', 'active', now(), now())
ON CONFLICT (id) DO NOTHING;
DO $$
DECLARE v jsonb; cd uuid := '7c2e0000-0000-0000-0000-000000000001'; dt uuid := '7c2e0000-0000-0000-0000-000000000002';
BEGIN
  PERFORM set_config('request.jwt.claims', json_build_object('sub', '7c2a0000-0000-0000-0000-0000000000a1', 'role', 'authenticated')::text, true);
  PERFORM public.create_planning_category('7c2c0000-0000-0000-0000-000000000001', '7c2b0000-0000-0000-0000-000000000001',
    'Trips', (public.planning_v2_icons())[1], (public.planning_v2_colors())[1]);
  PERFORM public.create_planning_entry('7c2d0000-0000-0000-0000-000000000001', '7c2c0000-0000-0000-0000-000000000001', 'Lisbon', false, 'GHS');
  INSERT INTO public.planning_blocks (id, relationship_id, entry_id, block_type, sort_key, payload)
  VALUES (cd, '7c2b0000-0000-0000-0000-000000000001', '7c2d0000-0000-0000-0000-000000000001', 'countdown', 'a', '{"title":"Until"}');

  -- Its own date: saved, and counted to.
  v := public.update_planning_block(cd, 1, '{"title":"Until"}', '2027-03-20', NULL);
  IF v->>'date_start' <> '2027-03-20' OR v->'computed'->>'target_date' <> '2027-03-20' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the countdown did not keep or count to its own date: %', v;
  END IF;
  IF jsonb_typeof(v->'computed'->'date_block_id') <> 'null' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: its own date follows no Date block: %', v->'computed';
  END IF;
  -- A start and an end (a visit).
  v := public.update_planning_block(cd, 2, '{"title":"Until"}', '2027-03-20', '2027-03-24');
  IF v->>'date_end' <> '2027-03-24' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the end was not kept: %', v;
  END IF;
  -- An end before the start is refused.
  BEGIN
    PERFORM public.update_planning_block(cd, 3, '{"title":"Until"}', '2027-03-20', '2027-03-10');
    RAISE EXCEPTION 'CONTRACT VIOLATED: an end before the start was saved';
  EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE 'CONTRACT VIOLATED%' THEN RAISE; END IF;
  END;

  -- A Date block in the plan does not take over its own date…
  INSERT INTO public.planning_blocks (id, relationship_id, entry_id, block_type, sort_key, date_start)
  VALUES (dt, '7c2b0000-0000-0000-0000-000000000001', '7c2d0000-0000-0000-0000-000000000001', 'date', 'b', '2027-05-01');
  v := public.planning_v2_block_object(cd);
  IF v->'computed'->>'target_date' <> '2027-03-20' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the plan''s Date block took over its own date: %', v->'computed';
  END IF;
  -- …but linking it (and clearing its own) counts to it.
  v := public.update_planning_block(cd, 3, jsonb_build_object('title', 'Until', 'date_block_id', dt), NULL, NULL);
  IF v->'computed'->>'target_date' <> '2027-05-01' OR v->'computed'->>'date_block_id' <> dt::text THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the linked Date block is not followed: %', v->'computed';
  END IF;
  -- Neither: the plan's first Date block, as before.
  v := public.update_planning_block(cd, 4, '{"title":"Until"}', NULL, NULL);
  IF v->'computed'->>'target_date' <> '2027-05-01' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the first Date block fallback is gone: %', v->'computed';
  END IF;

  -- Other blocks still refuse dates.
  BEGIN
    PERFORM public.planning_v2_validate_block('checklist', '{}', '2027-03-20', NULL);
    RAISE EXCEPTION 'CONTRACT VIOLATED: a checklist took a date';
  EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE 'CONTRACT VIOLATED%' THEN RAISE; END IF;
  END;
END $$;
DO $$
BEGIN
  IF has_function_privilege('authenticated', 'public.planning_v2_countdown_target(public.planning_blocks)', 'EXECUTE')
     OR has_function_privilege('authenticated', 'public.planning_v2_countdown_date_block(public.planning_blocks)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.planning_v2_validate_block(text,jsonb,date,date)', 'EXECUTE') THEN
    RAISE EXCEPTION 'EXPLOIT: a countdown helper is callable by clients';
  END IF;
END $$;
ROLLBACK;
