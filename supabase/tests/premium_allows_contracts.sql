-- supabase/tests/premium_allows_contracts.sql
-- Subscriptions phase 3: premium_allows(user, need) — Couples includes
-- Solo; Solo never unlocks couple features; flag off allows everything.
BEGIN;
INSERT INTO auth.users (id) VALUES
  ('5b300000-0000-0000-0000-0000000000a1'), ('5b300000-0000-0000-0000-0000000000b2'),
  ('5b300000-0000-0000-0000-0000000000c3'), ('5b300000-0000-0000-0000-0000000000d4')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name) VALUES
  ('5b300000-0000-0000-0000-0000000000a1', '+15553330001', 'A'),
  ('5b300000-0000-0000-0000-0000000000b2', '+15553330002', 'B'),
  ('5b300000-0000-0000-0000-0000000000c3', '+15553330003', 'C'),
  ('5b300000-0000-0000-0000-0000000000d4', '+15553330004', 'D')
ON CONFLICT (id) DO NOTHING;
-- A pays Couples for A and D.
INSERT INTO public.relationships (id, user_a, user_b, status)
VALUES ('5b300000-0000-0000-0000-00000000aaaa', '5b300000-0000-0000-0000-0000000000a1',
        '5b300000-0000-0000-0000-0000000000d4', 'active');
INSERT INTO public.feature_flags (key, enabled) VALUES ('subscriptions_enabled', true), ('subscriptions_accept_sandbox', false)
ON CONFLICT (key) DO UPDATE SET enabled = EXCLUDED.enabled;

CREATE FUNCTION pg_temp.my_allows(p uuid, p_need text) RETURNS boolean LANGUAGE plpgsql AS $$
DECLARE v boolean;
BEGIN
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM set_config('request.jwt.claim.sub', p::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true);
  v := public.my_premium_allows(p_need);
  EXECUTE 'RESET ROLE';
  RETURN v;
END $$;

DO $$
DECLARE
  A constant uuid := '5b300000-0000-0000-0000-0000000000a1'; -- couples
  B constant uuid := '5b300000-0000-0000-0000-0000000000b2'; -- solo
  C constant uuid := '5b300000-0000-0000-0000-0000000000c3'; -- none
BEGIN
  -- grants
  IF NOT has_function_privilege('service_role', 'public.premium_allows(uuid, text)', 'EXECUTE')
     OR has_function_privilege('authenticated', 'public.premium_allows(uuid, text)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.premium_allows(uuid, text)', 'EXECUTE')
     OR NOT has_function_privilege('authenticated', 'public.my_premium_allows(text)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.my_premium_allows(text)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: grants';
  END IF;

  INSERT INTO public.subscription_entitlements (user_id, entitlement, product_id, store, is_sandbox, purchased_at, expires_at)
  VALUES (A, 'couples', 'attune_couples_annual', 'APP_STORE', false, now() - interval '1 day', now() + interval '1 year'),
         (B, 'solo', 'attune_solo_annual', 'APP_STORE', false, now() - interval '1 day', now() + interval '1 year');

  -- premium_allows_matrix
  IF NOT public.premium_allows(A, 'couples') OR NOT public.premium_allows(A, 'solo')
     OR public.premium_allows(B, 'couples') OR NOT public.premium_allows(B, 'solo')
     OR public.premium_allows(C, 'couples') OR public.premium_allows(C, 'solo') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: premium_allows_matrix';
  END IF;
  IF public.premium_allows(NULL, 'solo') OR public.premium_allows(A, 'gold') OR public.premium_allows(A, NULL) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: null user / unknown need';
  END IF;
  -- my_premium_allows answers for the caller only
  IF NOT pg_temp.my_allows(A, 'couples') OR pg_temp.my_allows(B, 'couples') OR NOT pg_temp.my_allows(B, 'solo') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: my_premium_allows';
  END IF;

  -- flag_off_all_allowed
  UPDATE public.feature_flags SET enabled = false WHERE key = 'subscriptions_enabled';
  IF NOT public.premium_allows(C, 'couples') OR NOT public.premium_allows(C, 'solo') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: flag_off_all_allowed';
  END IF;
  IF public.premium_allows(C, 'gold') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: flag off still refuses an unknown need';
  END IF;
END $$;
DO $$ BEGIN RAISE NOTICE 'premium_allows_contracts: all held'; END $$;
ROLLBACK;
