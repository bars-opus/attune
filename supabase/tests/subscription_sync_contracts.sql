-- supabase/tests/subscription_sync_contracts.sql
-- Subscriptions phase 1 (design §10): the webhook hands over the person's
-- whole current set of entitlements, read fresh from RevenueCat; the sync
-- makes the table match it exactly, and replays change nothing.
BEGIN;
INSERT INTO auth.users (id) VALUES ('5b400000-0000-0000-0000-0000000000a1') ON CONFLICT (id) DO NOTHING;
DO $$
DECLARE
  A constant uuid := '5b400000-0000-0000-0000-0000000000a1';
  v_couples constant jsonb := '[{"entitlement":"couples","product_id":"attune_couples_monthly","store":"APP_STORE",
    "is_sandbox":false,"period_type":"NORMAL","purchased_at":"2026-12-01T10:00:00Z","expires_at":"2027-01-01T10:00:00Z",
    "grace_expires_at":null,"will_renew":true,"billing_issue_at":null}]';
  v_solo constant jsonb := '[{"entitlement":"solo","product_id":"attune_solo_annual","store":"PLAY_STORE",
    "is_sandbox":true,"period_type":"NORMAL","purchased_at":"2026-12-05T10:00:00Z","expires_at":"2027-12-05T10:00:00Z",
    "grace_expires_at":"2027-12-20T10:00:00Z","will_renew":false,"billing_issue_at":"2027-12-05T10:00:00Z"}]';
  v_row public.subscription_entitlements;
  v_before jsonb;
BEGIN
  -- grants
  IF has_function_privilege('authenticated', 'public.subscriptions_sync_user(uuid,jsonb,text,timestamptz)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.subscriptions_sync_user(uuid,jsonb,text,timestamptz)', 'EXECUTE')
     OR has_function_privilege('authenticated', 'public.record_revenuecat_event(text,text,text)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.record_revenuecat_event(text,text,text)', 'EXECUTE')
     OR NOT has_function_privilege('service_role', 'public.subscriptions_sync_user(uuid,jsonb,text,timestamptz)', 'EXECUTE')
     OR has_table_privilege('authenticated', 'public.revenuecat_webhook_events', 'SELECT') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: grants';
  END IF;

  -- sync_inserts
  PERFORM public.subscriptions_sync_user(A, v_couples, NULL, now() + interval '1 seconds');
  SELECT * INTO v_row FROM public.subscription_entitlements WHERE user_id = A AND entitlement = 'couples';
  IF v_row.user_id IS NULL OR v_row.product_id <> 'attune_couples_monthly' OR v_row.store <> 'APP_STORE'
     OR v_row.is_sandbox OR v_row.expires_at <> '2027-01-01T10:00:00Z'::timestamptz OR NOT v_row.will_renew THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: sync_inserts';
  END IF;

  -- sync_is_idempotent
  SELECT to_jsonb(e) - 'synced_at' INTO v_before FROM public.subscription_entitlements e WHERE user_id = A;
  PERFORM public.subscriptions_sync_user(A, v_couples, NULL, now() + interval '2 seconds');
  IF (SELECT to_jsonb(e) - 'synced_at' FROM public.subscription_entitlements e WHERE user_id = A) <> v_before
     OR (SELECT count(*) FROM public.subscription_entitlements WHERE user_id = A) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: sync_is_idempotent';
  END IF;

  -- sync_replaces
  PERFORM public.subscriptions_sync_user(A, v_solo, NULL, now() + interval '3 seconds');
  SELECT * INTO v_row FROM public.subscription_entitlements WHERE user_id = A AND entitlement = 'solo';
  IF EXISTS (SELECT 1 FROM public.subscription_entitlements WHERE user_id = A AND entitlement = 'couples')
     OR v_row.user_id IS NULL OR NOT v_row.is_sandbox OR v_row.will_renew
     OR v_row.grace_expires_at IS NULL OR v_row.billing_issue_at IS NULL OR v_row.store <> 'PLAY_STORE' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: sync_replaces';
  END IF;

  -- sync_empty_clears
  PERFORM public.subscriptions_sync_user(A, '[]'::jsonb, NULL, now() + interval '4 seconds');
  IF EXISTS (SELECT 1 FROM public.subscription_entitlements WHERE user_id = A) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: sync_empty_clears';
  END IF;

  -- unknown_entitlement_ignored
  PERFORM public.subscriptions_sync_user(A, jsonb_set(v_couples, '{0,entitlement}', '"gold"'), NULL, now() + interval '5 seconds');
  IF EXISTS (SELECT 1 FROM public.subscription_entitlements WHERE user_id = A) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: unknown_entitlement_ignored';
  END IF;

  -- unknown_user_noop
  PERFORM public.subscriptions_sync_user('5b400000-0000-0000-0000-00000000dead', v_couples, NULL, now() + interval '6 seconds');
  IF EXISTS (SELECT 1 FROM public.subscription_entitlements WHERE user_id = '5b400000-0000-0000-0000-00000000dead') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: unknown_user_noop';
  END IF;

  -- older_snapshot_ignored (review I-1): a snapshot read before the one
  -- already applied never overwrites it, whatever order they commit in.
  PERFORM public.subscriptions_sync_user(A, v_couples, NULL, now() + interval '1 hour');
  PERFORM public.subscriptions_sync_user(A, v_solo, NULL, now() + interval '30 minutes');
  IF NOT EXISTS (SELECT 1 FROM public.subscription_entitlements WHERE user_id = A AND entitlement = 'couples')
     OR EXISTS (SELECT 1 FROM public.subscription_entitlements WHERE user_id = A AND entitlement = 'solo') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: older_snapshot_ignored';
  END IF;
  -- A null snapshot time is refused rather than guessed.
  BEGIN
    PERFORM public.subscriptions_sync_user(A, v_solo, NULL, NULL);
    RAISE EXCEPTION 'CONTRACT VIOLATED: null snapshot time accepted';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM LIKE 'CONTRACT VIOLATED%' THEN RAISE; END IF;
  END;

  -- event_recorded_once
  IF NOT public.record_revenuecat_event('5b4-evt-1', 'INITIAL_PURCHASE', A::text)
     OR public.record_revenuecat_event('5b4-evt-1', 'INITIAL_PURCHASE', A::text) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: event_recorded_once';
  END IF;
  PERFORM public.subscriptions_sync_user(A, v_couples, '5b4-evt-1', now() + interval '7 seconds');
  IF (SELECT processed_at FROM public.revenuecat_webhook_events WHERE event_id = '5b4-evt-1') IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: event processed_at not set';
  END IF;
END $$;
DO $$ BEGIN RAISE NOTICE 'subscription_sync_contracts: all held'; END $$;
ROLLBACK;
