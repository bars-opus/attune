-- A countdown starts at the top of a plan or template (20261214100900,
-- owner 2026-12-06); the couple can still move it. Run on attune_spec3a.
BEGIN;
INSERT INTO auth.users (id) VALUES ('7c3a0000-0000-0000-0000-0000000000a1'), ('7c3a0000-0000-0000-0000-0000000000b2')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name) VALUES
  ('7c3a0000-0000-0000-0000-0000000000a1', '+233279980001', 'Ama'),
  ('7c3a0000-0000-0000-0000-0000000000b2', '+233279980002', 'Kofi')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships (id, user_a, user_b, status, started_at, created_at) VALUES
  ('7c3b0000-0000-0000-0000-000000000001', '7c3a0000-0000-0000-0000-0000000000a1',
   '7c3a0000-0000-0000-0000-0000000000b2', 'active', now(), now())
ON CONFLICT (id) DO NOTHING;
DO $$
DECLARE v_types text[]; v_entry uuid := '7c3d0000-0000-0000-0000-000000000001'; v_cd uuid;
BEGIN
  PERFORM set_config('request.jwt.claims', json_build_object('sub', '7c3a0000-0000-0000-0000-0000000000a1', 'role', 'authenticated')::text, true);
  PERFORM public.create_planning_category('7c3c0000-0000-0000-0000-000000000001', '7c3b0000-0000-0000-0000-000000000001',
    'Trips', (public.planning_v2_icons())[1], (public.planning_v2_colors())[1]);
  PERFORM public.create_planning_entry(v_entry, '7c3c0000-0000-0000-0000-000000000001', 'Lisbon', false, 'GHS');
  DELETE FROM public.planning_blocks WHERE entry_id = v_entry;

  -- A template's blocks: the countdown comes first, the rest in order.
  PERFORM public.planning_v2_instantiate_blocks('7c3b0000-0000-0000-0000-000000000001', v_entry,
    '7c3a0000-0000-0000-0000-0000000000a1',
    '[{"type":"checklist","payload":{"title":"Pack"}},{"type":"date","payload":{"title":"The day"}},{"type":"countdown","payload":{"title":"Until"}},{"type":"expenses","payload":{}}]');
  SELECT array_agg(block_type ORDER BY sort_key, id) INTO v_types FROM public.planning_blocks WHERE entry_id = v_entry AND deleted_at IS NULL;
  IF v_types IS DISTINCT FROM ARRAY['countdown','checklist','date','expenses'] THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the countdown does not start first: %', v_types;
  END IF;

  -- The couple can still move it (down, below the checklist).
  SELECT id INTO v_cd FROM public.planning_blocks WHERE entry_id = v_entry AND block_type = 'countdown';
  PERFORM public.move_planning_block(v_cd,
    (SELECT id FROM public.planning_blocks WHERE entry_id = v_entry AND block_type = 'checklist'));
  SELECT array_agg(block_type ORDER BY sort_key, id) INTO v_types FROM public.planning_blocks WHERE entry_id = v_entry AND deleted_at IS NULL;
  IF v_types[1] = 'countdown' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a moved countdown went back to the top: %', v_types;
  END IF;
END $$;

-- Every template already made: its countdown at the top.
DO $$
DECLARE v_bad int;
BEGIN
  WITH r AS (
    SELECT b.entry_id, b.block_type,
           row_number() OVER (PARTITION BY b.entry_id ORDER BY b.sort_key, b.id) AS rn
    FROM public.planning_blocks b WHERE b.deleted_at IS NULL)
  SELECT count(DISTINCT r.entry_id) INTO v_bad FROM r JOIN public.planning_entries e ON e.id = r.entry_id
  WHERE e.is_template AND r.block_type = 'countdown'
    AND EXISTS (SELECT 1 FROM r r2 WHERE r2.entry_id = r.entry_id AND r2.rn < r.rn AND r2.block_type <> 'countdown');
  IF v_bad > 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % template(s) with a countdown below another block', v_bad;
  END IF;
END $$;

DO $$
BEGIN
  IF has_function_privilege('authenticated', 'public.planning_v2_instantiate_blocks(uuid,uuid,uuid,jsonb)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.planning_v2_instantiate_blocks(uuid,uuid,uuid,jsonb)', 'EXECUTE') THEN
    RAISE EXCEPTION 'EXPLOIT: planning_v2_instantiate_blocks is callable by clients';
  END IF;
END $$;
ROLLBACK;
