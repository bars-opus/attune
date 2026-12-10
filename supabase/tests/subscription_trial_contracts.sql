-- supabase/tests/subscription_trial_contracts.sql
-- Subscriptions phase 1 (design §7): the 30-day no-card trial is granted
-- when the partner accepts, once per person ever, never on resume, never
-- to a couple already paying, and never at the cost of the link itself.
BEGIN;
INSERT INTO auth.users (id) VALUES
  ('5b300000-0000-0000-0000-0000000000a1'), ('5b300000-0000-0000-0000-0000000000b2'),
  ('5b300000-0000-0000-0000-0000000000d4'), ('5b300000-0000-0000-0000-0000000000e5'),
  ('5b300000-0000-0000-0000-0000000000f6'), ('5b300000-0000-0000-0000-0000000000a7'),
  ('5b300000-0000-0000-0000-0000000000b8')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name) VALUES
  ('5b300000-0000-0000-0000-0000000000a1', '+15553330001', 'A'),
  ('5b300000-0000-0000-0000-0000000000b2', '+15553330002', 'B'),
  ('5b300000-0000-0000-0000-0000000000d4', '+15553330004', 'D'),
  ('5b300000-0000-0000-0000-0000000000e5', '+15553330005', 'E'),
  ('5b300000-0000-0000-0000-0000000000f6', '+15553330006', 'F'),
  ('5b300000-0000-0000-0000-0000000000a7', '+15553330007', 'G'),
  ('5b300000-0000-0000-0000-0000000000b8', '+15553330008', 'H')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.feature_flags (key, enabled) VALUES ('subscriptions_enabled', true)
ON CONFLICT (key) DO UPDATE SET enabled = true;

-- An invite from p_a, accepted by p_b: the shape accept_relationship_invite_v2 writes.
CREATE FUNCTION pg_temp.link(p_rel uuid, p_a uuid, p_b uuid) RETURNS void LANGUAGE sql AS $$
  INSERT INTO public.relationships (id, user_a, status, invite_code, invite_expires_at)
  VALUES (p_rel, p_a, 'pending', 'T' || substr(p_rel::text, 1, 8) || substr(p_rel::text, 33, 4), now() + interval '1 day');
  UPDATE public.relationships SET user_b = p_b, status = 'active', invite_code = NULL,
    invite_expires_at = NULL, invite_accepted_at = now()
  WHERE id = p_rel;
$$;
CREATE FUNCTION pg_temp.unlink(p_rel uuid) RETURNS void LANGUAGE sql AS $$
  UPDATE public.relationships SET status = 'ended', ended_at = now() WHERE id = p_rel;
$$;

DO $$
DECLARE
  A constant uuid := '5b300000-0000-0000-0000-0000000000a1';
  B constant uuid := '5b300000-0000-0000-0000-0000000000b2';
  D constant uuid := '5b300000-0000-0000-0000-0000000000d4';
  E constant uuid := '5b300000-0000-0000-0000-0000000000e5';
  F constant uuid := '5b300000-0000-0000-0000-0000000000f6';
  G constant uuid := '5b300000-0000-0000-0000-0000000000a7';
  H constant uuid := '5b300000-0000-0000-0000-0000000000b8';
  R1 constant uuid := '5b300000-0000-0000-0000-000000000001';
  R2 constant uuid := '5b300000-0000-0000-0000-000000000002';
  R3 constant uuid := '5b300000-0000-0000-0000-000000000003';
  R4 constant uuid := '5b300000-0000-0000-0000-000000000004';
  R5 constant uuid := '5b300000-0000-0000-0000-000000000005';
  R6 constant uuid := '5b300000-0000-0000-0000-000000000006';
  v_span interval;
  v_n int;
BEGIN
  -- grants
  IF has_function_privilege('authenticated', 'public.grant_relationship_trial(uuid)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.grant_relationship_trial(uuid)', 'EXECUTE')
     OR has_function_privilege('authenticated', 'public.backfill_relationship_trials()', 'EXECUTE')
     OR has_function_privilege('anon', 'public.backfill_relationship_trials()', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: grants';
  END IF;

  -- flag_off_no_trial
  UPDATE public.feature_flags SET enabled = false WHERE key = 'subscriptions_enabled';
  PERFORM pg_temp.link(R1, A, B);
  IF EXISTS (SELECT 1 FROM public.relationship_trials WHERE relationship_id = R1)
     OR EXISTS (SELECT 1 FROM public.subscription_trial_used WHERE user_id IN (A, B)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: flag_off_no_trial';
  END IF;
  PERFORM pg_temp.unlink(R1);
  UPDATE public.feature_flags SET enabled = true WHERE key = 'subscriptions_enabled';

  -- accept_grants_trial
  PERFORM pg_temp.link(R2, A, B);
  SELECT ends_at - started_at INTO v_span FROM public.relationship_trials WHERE relationship_id = R2;
  IF v_span IS DISTINCT FROM interval '30 days'
     OR (SELECT count(*) FROM public.subscription_trial_used WHERE user_id IN (A, B) AND relationship_id = R2) <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: accept_grants_trial (span %)', v_span;
  END IF;

  -- resume_does_not_grant
  DELETE FROM public.relationship_trials WHERE relationship_id = R2;
  UPDATE public.relationships SET status = 'paused', paused_at = now(), paused_by = A WHERE id = R2;
  UPDATE public.relationships SET status = 'active', paused_at = NULL, paused_by = NULL WHERE id = R2;
  IF EXISTS (SELECT 1 FROM public.relationship_trials WHERE relationship_id = R2) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: resume_does_not_grant';
  END IF;
  PERFORM pg_temp.unlink(R2);

  -- one_trial_per_person: A and B both used it
  PERFORM pg_temp.link(R3, A, B);
  IF EXISTS (SELECT 1 FROM public.relationship_trials WHERE relationship_id = R3) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: one_trial_per_person';
  END IF;
  PERFORM pg_temp.unlink(R3);

  -- at_least_one_new_partner: A used, D new
  PERFORM pg_temp.link(R4, A, D);
  IF NOT EXISTS (SELECT 1 FROM public.relationship_trials WHERE relationship_id = R4)
     OR NOT EXISTS (SELECT 1 FROM public.subscription_trial_used WHERE user_id = D) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: at_least_one_new_partner';
  END IF;
  IF (SELECT relationship_id FROM public.subscription_trial_used WHERE user_id = A) <> R2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an earlier trial was overwritten';
  END IF;
  PERFORM pg_temp.unlink(R4);

  -- paid_couples_no_trial: E pays for Couples, F is new
  INSERT INTO public.subscription_entitlements (user_id, entitlement, product_id, store, is_sandbox, purchased_at, expires_at)
  VALUES (E, 'couples', 'attune_couples_monthly', 'APP_STORE', false, now() - interval '1 day', now() + interval '29 days');
  PERFORM pg_temp.link(R5, E, F);
  IF EXISTS (SELECT 1 FROM public.relationship_trials WHERE relationship_id = R5)
     OR EXISTS (SELECT 1 FROM public.subscription_trial_used WHERE user_id IN (E, F)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: paid_couples_no_trial';
  END IF;

  -- trial_error_does_not_block_accept
  ALTER TABLE public.relationship_trials RENAME TO relationship_trials_x;
  PERFORM pg_temp.link(R6, G, H);
  IF (SELECT status FROM public.relationships WHERE id = R6) <> 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: trial_error_does_not_block_accept';
  END IF;
  ALTER TABLE public.relationship_trials_x RENAME TO relationship_trials;
  -- G and H lost nothing: their trial is still unused.
  IF EXISTS (SELECT 1 FROM public.subscription_trial_used WHERE user_id IN (G, H)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a failed grant used up the trial';
  END IF;

  -- backfill_once: R6 (G-H, no trial yet) is eligible; R5 is paid; ended ones are not current.
  v_n := public.backfill_relationship_trials();
  IF NOT EXISTS (SELECT 1 FROM public.relationship_trials WHERE relationship_id = R6)
     OR EXISTS (SELECT 1 FROM public.relationship_trials WHERE relationship_id IN (R1, R3, R5)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: backfill granted the wrong relationships';
  END IF;
  IF v_n < 1 OR public.backfill_relationship_trials() <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: backfill_once (first %)', v_n;
  END IF;
END $$;
DO $$ BEGIN RAISE NOTICE 'subscription_trial_contracts: all held'; END $$;
ROLLBACK;
