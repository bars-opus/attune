-- supabase/tests/subscription_tier_contracts.sql
-- Subscriptions phase 1 (design §5, §6): who has no premium, Solo or
-- Couples, worked out at read time from each person's own entitlements,
-- their partner's, the relationship's trial and the relationship status.
BEGIN;
INSERT INTO auth.users (id) VALUES
  ('5b200000-0000-0000-0000-0000000000a1'), ('5b200000-0000-0000-0000-0000000000b2'),
  ('5b200000-0000-0000-0000-0000000000c3')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name) VALUES
  ('5b200000-0000-0000-0000-0000000000a1', '+15552220001', 'A'),
  ('5b200000-0000-0000-0000-0000000000b2', '+15552220002', 'B'),
  ('5b200000-0000-0000-0000-0000000000c3', '+15552220003', 'C')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships (id, user_a, user_b, status)
VALUES ('5b200000-0000-0000-0000-00000000aaaa', '5b200000-0000-0000-0000-0000000000a1',
        '5b200000-0000-0000-0000-0000000000b2', 'active');
INSERT INTO public.feature_flags (key, enabled) VALUES ('subscriptions_enabled', true), ('subscriptions_accept_sandbox', false)
ON CONFLICT (key) DO UPDATE SET enabled = EXCLUDED.enabled;

CREATE FUNCTION pg_temp.state_of(p uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM set_config('request.jwt.claim.sub', p::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true);
  v := public.my_subscription_state();
  EXECUTE 'RESET ROLE';
  RETURN v;
END $$;

CREATE FUNCTION pg_temp.give(p uuid, p_ent text, p_bought timestamptz, p_expires timestamptz,
  p_sandbox boolean DEFAULT false, p_grace timestamptz DEFAULT NULL) RETURNS void LANGUAGE sql AS $$
  INSERT INTO public.subscription_entitlements
    (user_id, entitlement, product_id, store, is_sandbox, period_type, purchased_at, expires_at, grace_expires_at)
  VALUES (p, p_ent, 'attune_' || p_ent || '_monthly', 'APP_STORE', p_sandbox, 'NORMAL', p_bought, p_expires, p_grace)
  ON CONFLICT (user_id, entitlement) DO UPDATE SET purchased_at = EXCLUDED.purchased_at,
    expires_at = EXCLUDED.expires_at, is_sandbox = EXCLUDED.is_sandbox, grace_expires_at = EXCLUDED.grace_expires_at;
$$;

DO $$
DECLARE
  A constant uuid := '5b200000-0000-0000-0000-0000000000a1';
  B constant uuid := '5b200000-0000-0000-0000-0000000000b2';
  C constant uuid := '5b200000-0000-0000-0000-0000000000c3';
  R constant uuid := '5b200000-0000-0000-0000-00000000aaaa';
  s jsonb;
BEGIN
  -- grants
  IF has_table_privilege('authenticated', 'public.subscription_entitlements', 'SELECT')
     OR has_table_privilege('authenticated', 'public.relationship_trials', 'SELECT')
     OR has_table_privilege('authenticated', 'public.subscription_trial_used', 'SELECT')
     OR has_function_privilege('authenticated', 'public.premium_tier(uuid)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.premium_tier(uuid)', 'EXECUTE')
     OR NOT has_function_privilege('authenticated', 'public.my_subscription_state()', 'EXECUTE')
     OR has_function_privilege('anon', 'public.my_subscription_state()', 'EXECUTE')
     OR NOT has_function_privilege('service_role', 'public.premium_tier(uuid)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: grants';
  END IF;

  -- flag_off_everyone_couples
  UPDATE public.feature_flags SET enabled = false WHERE key = 'subscriptions_enabled';
  IF public.premium_tier(C) <> 'couples' OR (pg_temp.state_of(C)->>'enabled')::boolean THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: flag_off_everyone_couples';
  END IF;
  UPDATE public.feature_flags SET enabled = true WHERE key = 'subscriptions_enabled';
  IF public.premium_tier(NULL) <> 'none' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: null user is none';
  END IF;

  -- none_by_default
  IF public.premium_tier(A) <> 'none' OR public.premium_tier(B) <> 'none' OR public.premium_tier(C) <> 'none' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: none_by_default';
  END IF;

  -- a_couples_covers_b
  PERFORM pg_temp.give(A, 'couples', now() - interval '3 days', now() + interval '27 days');
  s := pg_temp.state_of(B);
  IF public.premium_tier(A) <> 'couples' OR public.premium_tier(B) <> 'couples'
     OR s->>'source' <> 'partner' OR NOT (s->>'covered_by_partner')::boolean THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a_couples_covers_b %', s;
  END IF;
  -- partner_sees_no_billing
  IF jsonb_typeof(s->'mine') <> 'null' OR s::text LIKE '%attune_couples%' OR s::text LIKE '%APP_STORE%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: partner_sees_no_billing %', s;
  END IF;
  s := pg_temp.state_of(A);
  IF s->>'source' <> 'own' OR (s->>'covered_by_partner')::boolean OR s->'mine'->>'entitlement' <> 'couples'
     OR (s->>'redundant')::boolean THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: payer state %', s;
  END IF;

  -- state_names (phase 2): the covered partner learns who covers them and
  -- the relationship; the payer and the unlinked get no name.
  s := pg_temp.state_of(B);
  IF s->>'coverer_name' IS DISTINCT FROM 'A' OR s->>'relationship_id' IS DISTINCT FROM R::text THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: state_names (B) %', s;
  END IF;
  s := pg_temp.state_of(A);
  IF s->>'coverer_name' IS NOT NULL OR s->>'relationship_id' IS DISTINCT FROM R::text
     OR NOT (s ? 'coverer_name') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: state_names (A) %', s;
  END IF;
  s := pg_temp.state_of(C);
  IF s->>'relationship_id' IS NOT NULL OR NOT (s ? 'relationship_id') OR s->>'coverer_name' IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: state_names (C) %', s;
  END IF;

  -- solo_is_personal
  DELETE FROM public.subscription_entitlements WHERE user_id IN (A, B);
  PERFORM pg_temp.give(A, 'solo', now() - interval '1 day', now() + interval '29 days');
  PERFORM pg_temp.give(B, 'solo', now() - interval '1 day', now() + interval '29 days');
  s := pg_temp.state_of(A);
  IF public.premium_tier(A) <> 'solo' OR public.premium_tier(B) <> 'solo'
     OR NOT (s->>'upgrade_offer')::boolean OR s->>'source' <> 'own' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: solo_is_personal %', s;
  END IF;
  DELETE FROM public.subscription_entitlements WHERE user_id IN (A, B);

  -- expired_and_grace
  PERFORM pg_temp.give(A, 'couples', now() - interval '40 days', now() - interval '1 day');
  IF public.premium_tier(B) <> 'none' THEN RAISE EXCEPTION 'CONTRACT VIOLATED: expired still covers'; END IF;
  PERFORM pg_temp.give(A, 'couples', now() - interval '40 days', now() - interval '1 day', false, now() + interval '5 days');
  s := pg_temp.state_of(A);
  IF public.premium_tier(B) <> 'couples' OR NOT (s->'mine'->>'in_grace')::boolean THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: expired_and_grace %', s;
  END IF;
  DELETE FROM public.subscription_entitlements WHERE user_id IN (A, B);

  -- sandbox_ignored_unless_flag
  PERFORM pg_temp.give(A, 'couples', now() - interval '1 day', now() + interval '29 days', true);
  IF public.premium_tier(B) <> 'none' THEN RAISE EXCEPTION 'CONTRACT VIOLATED: sandbox counted'; END IF;
  UPDATE public.feature_flags SET enabled = true WHERE key = 'subscriptions_accept_sandbox';
  IF public.premium_tier(B) <> 'couples' THEN RAISE EXCEPTION 'CONTRACT VIOLATED: sandbox flag ignored'; END IF;
  UPDATE public.feature_flags SET enabled = false WHERE key = 'subscriptions_accept_sandbox';
  DELETE FROM public.subscription_entitlements WHERE user_id IN (A, B);

  -- trial_covers
  INSERT INTO public.relationship_trials (relationship_id, started_at, ends_at)
  VALUES (R, now() - interval '1 day', now() + interval '29 days');
  s := pg_temp.state_of(A);
  IF public.premium_tier(A) <> 'couples' OR public.premium_tier(B) <> 'couples'
     OR s->>'source' <> 'trial' OR s->>'trial_ends_at' IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: trial_covers %', s;
  END IF;
  UPDATE public.relationship_trials SET ends_at = now() - interval '1 minute' WHERE relationship_id = R;
  s := pg_temp.state_of(A);
  IF public.premium_tier(A) <> 'none' OR s->>'trial_ends_at' IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: ended trial still covers %', s;
  END IF;
  DELETE FROM public.relationship_trials WHERE relationship_id = R;

  -- paused_keeps_couples
  PERFORM pg_temp.give(A, 'couples', now() - interval '3 days', now() + interval '27 days');
  UPDATE public.relationships SET status = 'paused', paused_at = now(), paused_by = A WHERE id = R;
  s := pg_temp.state_of(B);
  IF public.premium_tier(B) <> 'couples' OR NOT (s->>'relationship_paused')::boolean THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: paused_keeps_couples %', s;
  END IF;

  -- ended_payer_solo_partner_none
  UPDATE public.relationships SET status = 'ended', ended_at = now(), ended_by = A WHERE id = R;
  IF public.premium_tier(A) <> 'solo' OR public.premium_tier(B) <> 'none' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: ended_payer_solo_partner_none';
  END IF;
  UPDATE public.relationships SET status = 'active', ended_at = NULL, ended_by = NULL, paused_at = NULL, paused_by = NULL WHERE id = R;

  -- earliest_couples_covers
  PERFORM pg_temp.give(B, 'couples', now() - interval '1 day', now() + interval '29 days');
  s := pg_temp.state_of(B);
  IF s->>'source' <> 'partner' OR NOT (s->>'redundant')::boolean OR s->'mine'->>'entitlement' <> 'couples' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: earliest_couples_covers (B) %', s;
  END IF;
  s := pg_temp.state_of(A);
  IF s->>'source' <> 'own' OR (s->>'redundant')::boolean THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: earliest_couples_covers (A) %', s;
  END IF;
  -- renewing_couples_covers (review I-2): a plan about to lapse (cancelled,
  -- or a billing problem) never covers while the partner's still renews,
  -- so the partner is never told their own plan isn't needed.
  UPDATE public.subscription_entitlements SET will_renew = false WHERE user_id = A;
  s := pg_temp.state_of(A);
  IF s->>'source' <> 'partner' OR NOT (s->>'redundant')::boolean THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: renewing_couples_covers (will_renew) %', s;
  END IF;
  UPDATE public.subscription_entitlements SET will_renew = true, billing_issue_at = now() WHERE user_id = A;
  IF pg_temp.state_of(B)->>'source' <> 'own' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: renewing_couples_covers (billing issue)';
  END IF;
  DELETE FROM public.subscription_entitlements WHERE user_id = B;

  -- deleted_payer
  DELETE FROM auth.users WHERE id = A;
  IF public.premium_tier(B) <> 'none' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: deleted_payer still covers';
  END IF;
END $$;
DO $$ BEGIN RAISE NOTICE 'subscription_tier_contracts: all held'; END $$;
ROLLBACK;
