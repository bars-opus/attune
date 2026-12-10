-- Subscriptions phase 1 (design §10): applying RevenueCat's view of one
-- person. The revenuecat-webhook function reads the person's current
-- entitlements from RevenueCat's REST API (never trusting the event's own
-- fields, which can arrive late or out of order) and hands the whole set
-- here; this makes the table match it exactly. Grants in 20270110100070.

-- Seen events, for audit and to answer "did this arrive". No receipts.
CREATE TABLE IF NOT EXISTS public.revenuecat_webhook_events (
  event_id text PRIMARY KEY,
  event_type text NOT NULL,
  app_user_id text,
  received_at timestamptz NOT NULL DEFAULT now(),
  processed_at timestamptz
);
ALTER TABLE public.revenuecat_webhook_events ENABLE ROW LEVEL SECURITY;

-- Called after a successful sync; true when the event is new.
CREATE OR REPLACE FUNCTION public.record_revenuecat_event(p_event_id text, p_event_type text, p_app_user_id text)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE v_id text;
BEGIN
  IF p_event_id IS NULL OR p_event_type IS NULL THEN RETURN false; END IF;
  INSERT INTO public.revenuecat_webhook_events (event_id, event_type, app_user_id, processed_at)
  VALUES (p_event_id, p_event_type, p_app_user_id, now())
  ON CONFLICT (event_id) DO NOTHING
  RETURNING event_id INTO v_id;
  -- Keep 90 days.
  DELETE FROM public.revenuecat_webhook_events WHERE received_at < now() - interval '90 days';
  RETURN v_id IS NOT NULL;
END;
$$;

-- When RevenueCat produced the last snapshot applied for each person
-- (final review I-1): two deliveries for one person can run at once, and
-- the one that read RevenueCat first must never commit last.
CREATE TABLE IF NOT EXISTS public.subscription_sync_state (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  snapshot_at timestamptz NOT NULL
);
ALTER TABLE public.subscription_sync_state ENABLE ROW LEVEL SECURITY;

-- p_entitlements: a JSON array of {entitlement, product_id, store,
-- is_sandbox, period_type, purchased_at, expires_at, grace_expires_at,
-- will_renew, billing_issue_at}. Anything not 'solo' or 'couples' is
-- ignored; a person with no account is a no-op. p_snapshot_at is when
-- RevenueCat produced the snapshot (its request_date); one older than the
-- last applied for this person changes nothing.
CREATE OR REPLACE FUNCTION public.subscriptions_sync_user(
  p_user uuid, p_entitlements jsonb, p_event_id text, p_snapshot_at timestamptz)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_last timestamptz;
BEGIN
  IF p_user IS NULL OR NOT EXISTS (SELECT 1 FROM auth.users u WHERE u.id = p_user) THEN RETURN; END IF;
  IF p_entitlements IS NULL OR jsonb_typeof(p_entitlements) <> 'array' OR p_snapshot_at IS NULL THEN
    RAISE EXCEPTION 'subscriptions:bad_snapshot';
  END IF;
  -- One sync per person at a time; then the newest snapshot wins.
  PERFORM pg_advisory_xact_lock(hashtextextended('subscriptions_sync:' || p_user::text, 0));
  SELECT s.snapshot_at INTO v_last FROM public.subscription_sync_state s WHERE s.user_id = p_user;
  IF v_last IS NOT NULL AND p_snapshot_at < v_last THEN RETURN; END IF;
  INSERT INTO public.subscription_sync_state (user_id, snapshot_at) VALUES (p_user, p_snapshot_at)
  ON CONFLICT (user_id) DO UPDATE SET snapshot_at = EXCLUDED.snapshot_at;

  DELETE FROM public.subscription_entitlements e
  WHERE e.user_id = p_user
    AND e.entitlement NOT IN (
      SELECT x->>'entitlement' FROM jsonb_array_elements(p_entitlements) x
      WHERE x->>'entitlement' IS NOT NULL);

  INSERT INTO public.subscription_entitlements AS e (
    user_id, entitlement, product_id, store, is_sandbox, period_type, purchased_at,
    expires_at, grace_expires_at, will_renew, billing_issue_at, synced_at)
  SELECT p_user, x->>'entitlement', x->>'product_id', x->>'store',
         coalesce((x->>'is_sandbox')::boolean, false), x->>'period_type',
         (x->>'purchased_at')::timestamptz, (x->>'expires_at')::timestamptz,
         (x->>'grace_expires_at')::timestamptz, coalesce((x->>'will_renew')::boolean, true),
         (x->>'billing_issue_at')::timestamptz, now()
  FROM jsonb_array_elements(p_entitlements) x
  WHERE x->>'entitlement' IN ('solo', 'couples')
  ON CONFLICT (user_id, entitlement) DO UPDATE SET
    product_id = EXCLUDED.product_id, store = EXCLUDED.store, is_sandbox = EXCLUDED.is_sandbox,
    period_type = EXCLUDED.period_type, purchased_at = EXCLUDED.purchased_at,
    expires_at = EXCLUDED.expires_at, grace_expires_at = EXCLUDED.grace_expires_at,
    will_renew = EXCLUDED.will_renew, billing_issue_at = EXCLUDED.billing_issue_at,
    synced_at = EXCLUDED.synced_at;

  IF p_event_id IS NOT NULL THEN
    UPDATE public.revenuecat_webhook_events SET processed_at = now() WHERE event_id = p_event_id;
  END IF;
END;
$$;
