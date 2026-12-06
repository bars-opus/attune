-- A block says when it was added (20261214100700): the countdown draws the
-- days gone since it was added against the days left. Run on attune_spec3a.
BEGIN;
INSERT INTO auth.users (id) VALUES ('7c1a0000-0000-0000-0000-0000000000a1'), ('7c1a0000-0000-0000-0000-0000000000b2')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name) VALUES
  ('7c1a0000-0000-0000-0000-0000000000a1', '+233279960001', 'Ama'),
  ('7c1a0000-0000-0000-0000-0000000000b2', '+233279960002', 'Kofi')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships (id, user_a, user_b, status, started_at, created_at) VALUES
  ('7c1b0000-0000-0000-0000-000000000001', '7c1a0000-0000-0000-0000-0000000000a1',
   '7c1a0000-0000-0000-0000-0000000000b2', 'active', now(), now())
ON CONFLICT (id) DO NOTHING;
DO $$
DECLARE v jsonb;
BEGIN
  PERFORM set_config('request.jwt.claims', json_build_object('sub', '7c1a0000-0000-0000-0000-0000000000a1', 'role', 'authenticated')::text, true);
  PERFORM public.create_planning_category('7c1c0000-0000-0000-0000-000000000001', '7c1b0000-0000-0000-0000-000000000001',
    'Trips', (public.planning_v2_icons())[1], (public.planning_v2_colors())[1]);
  PERFORM public.create_planning_entry('7c1d0000-0000-0000-0000-000000000001', '7c1c0000-0000-0000-0000-000000000001', 'Lisbon', false, 'GHS');
  INSERT INTO public.planning_blocks (id, relationship_id, entry_id, block_type, sort_key, created_at)
  VALUES ('7c1e0000-0000-0000-0000-000000000001', '7c1b0000-0000-0000-0000-000000000001',
          '7c1d0000-0000-0000-0000-000000000001', 'countdown', 'a', '2026-11-01T09:00:00Z');
  v := public.planning_v2_block_object('7c1e0000-0000-0000-0000-000000000001');
  IF (v->>'created_at')::timestamptz IS DISTINCT FROM '2026-11-01T09:00:00Z'::timestamptz THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the block has no created_at: %', v->>'created_at';
  END IF;
  -- Everything it said before is still there.
  IF v->>'block_type' <> 'countdown' OR v ? 'updated_at' IS NOT TRUE OR v ? 'computed' IS NOT TRUE THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the block lost a field: %', v;
  END IF;
END $$;
-- Still internal: never callable by app users directly.
DO $$
BEGIN
  IF has_function_privilege('authenticated', 'public.planning_v2_block_object(uuid)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.planning_v2_block_object(uuid)', 'EXECUTE') THEN
    RAISE EXCEPTION 'EXPLOIT: planning_v2_block_object is callable by clients';
  END IF;
END $$;
ROLLBACK;
