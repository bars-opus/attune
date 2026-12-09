-- Subscriptions phase 1 (design §5, §6, §10): what each person has bought,
-- the couple's trial, and the one check every lock uses. Grants in
-- 20270110100030.
--
-- Coverage is worked out when it is read, never stored: pause, ending,
-- unlinking and account deletion change the inputs (relationship status,
-- rows that cascade away) and the answer follows with no hook of its own.

-- One row per person per entitlement, written only by the RevenueCat sync
-- (subscriptions_sync_user, 20270110100060). Clients read their own state
-- through my_subscription_state, never this table.
CREATE TABLE IF NOT EXISTS public.subscription_entitlements (
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  entitlement text NOT NULL CHECK (entitlement IN ('solo', 'couples')),
  product_id text NOT NULL,
  store text NOT NULL,
  is_sandbox boolean NOT NULL,
  period_type text,
  purchased_at timestamptz NOT NULL,
  expires_at timestamptz,
  grace_expires_at timestamptz,
  will_renew boolean NOT NULL DEFAULT true,
  billing_issue_at timestamptz,
  synced_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, entitlement)
);
ALTER TABLE public.subscription_entitlements ENABLE ROW LEVEL SECURITY;

-- The couple's no-card trial (design §7), granted by 20270110100040.
CREATE TABLE IF NOT EXISTS public.relationship_trials (
  relationship_id uuid PRIMARY KEY REFERENCES public.relationships(id) ON DELETE CASCADE,
  started_at timestamptz NOT NULL,
  ends_at timestamptz NOT NULL
);
ALTER TABLE public.relationship_trials ENABLE ROW LEVEL SECURITY;

-- One trial per person, ever.
CREATE TABLE IF NOT EXISTS public.subscription_trial_used (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  relationship_id uuid,
  used_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.subscription_trial_used ENABLE ROW LEVEL SECURITY;

-- Paid up (or in the store's grace period); sandbox purchases count only
-- while subscriptions_accept_sandbox is on. A null expiry never expires.
CREATE OR REPLACE FUNCTION public.entitlement_active(e public.subscription_entitlements)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT (e.expires_at IS NULL OR e.expires_at > now() OR coalesce(e.grace_expires_at > now(), false))
     AND (NOT e.is_sandbox OR public.feature_flag_on('subscriptions_accept_sandbox'));
$$;

-- The person's current relationship: active or paused, newest first.
CREATE OR REPLACE FUNCTION public.current_relationship_of(p_user uuid)
RETURNS public.relationships LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT r.* FROM public.relationships r
  WHERE p_user IS NOT NULL AND p_user IN (r.user_a, r.user_b) AND r.status IN ('active', 'paused')
  ORDER BY r.created_at DESC
  LIMIT 1;
$$;

-- The partner whose Couples plan covers the relationship: a plan that will
-- renew with no billing problem first (final review I-2), then the earliest
-- first purchase, then the lower id, so two paying partners get one answer
-- that does not swap at each renewal.
CREATE OR REPLACE FUNCTION public.couples_coverer(p_relationship uuid)
RETURNS uuid LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT e.user_id
  FROM public.relationships r
  JOIN public.subscription_entitlements e ON e.user_id IN (r.user_a, r.user_b)
  WHERE r.id = p_relationship AND e.entitlement = 'couples' AND public.entitlement_active(e)
  ORDER BY (e.will_renew AND e.billing_issue_at IS NULL) DESC, e.purchased_at, e.user_id
  LIMIT 1;
$$;

-- The one check: 'none' | 'solo' | 'couples'. Flag off means everyone has
-- Couples, which is exactly how Attune behaves today.
CREATE OR REPLACE FUNCTION public.premium_tier(p_user uuid)
RETURNS text LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_rel public.relationships;
BEGIN
  IF p_user IS NULL THEN RETURN 'none'; END IF;
  IF NOT public.feature_flag_on('subscriptions_enabled') THEN RETURN 'couples'; END IF;
  v_rel := public.current_relationship_of(p_user);
  IF v_rel.id IS NOT NULL AND (
       public.couples_coverer(v_rel.id) IS NOT NULL
       OR EXISTS (SELECT 1 FROM public.relationship_trials t
                  WHERE t.relationship_id = v_rel.id AND t.ends_at > now())) THEN
    RETURN 'couples';
  END IF;
  IF EXISTS (SELECT 1 FROM public.subscription_entitlements e
             WHERE e.user_id = p_user AND public.entitlement_active(e)) THEN
    RETURN 'solo';
  END IF;
  RETURN 'none';
END;
$$;

-- The caller's plan, for the app. Says nothing about the partner's
-- subscription beyond whether it covers the caller.
CREATE OR REPLACE FUNCTION public.my_subscription_state()
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_enabled boolean := public.feature_flag_on('subscriptions_enabled');
  v_rel public.relationships;
  v_coverer uuid;
  v_trial_end timestamptz;
  v_mine public.subscription_entitlements;
  v_source text;
  v_covered boolean;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'subscriptions:not_signed_in'; END IF;
  v_rel := public.current_relationship_of(v_uid);
  IF v_rel.id IS NOT NULL THEN
    v_coverer := public.couples_coverer(v_rel.id);
    SELECT t.ends_at INTO v_trial_end FROM public.relationship_trials t
    WHERE t.relationship_id = v_rel.id AND t.ends_at > now();
  END IF;
  SELECT e.* INTO v_mine FROM public.subscription_entitlements e
  WHERE e.user_id = v_uid AND public.entitlement_active(e)
  ORDER BY (e.entitlement = 'couples') DESC, e.expires_at DESC NULLS FIRST
  LIMIT 1;

  v_covered := v_coverer IS NOT NULL AND v_coverer <> v_uid;
  v_source := CASE
    WHEN NOT v_enabled THEN NULL
    WHEN v_coverer = v_uid THEN 'own'
    WHEN v_covered THEN 'partner'
    WHEN v_trial_end IS NOT NULL THEN 'trial'
    WHEN v_mine.user_id IS NOT NULL THEN 'own'
    ELSE NULL END;

  RETURN jsonb_build_object(
    'enabled', v_enabled,
    'tier', public.premium_tier(v_uid),
    'source', v_source,
    'covered_by_partner', v_enabled AND v_covered,
    'trial_ends_at', v_trial_end,
    'relationship_paused', coalesce(v_rel.status = 'paused', false),
    'redundant', v_enabled AND v_covered AND v_mine.user_id IS NOT NULL,
    'upgrade_offer', v_enabled AND v_rel.id IS NOT NULL AND v_coverer IS NULL
                     AND coalesce(v_mine.entitlement = 'solo', false),
    'mine', CASE WHEN v_mine.user_id IS NULL THEN NULL ELSE jsonb_build_object(
      'entitlement', v_mine.entitlement,
      'product_id', v_mine.product_id,
      'store', v_mine.store,
      'expires_at', v_mine.expires_at,
      'will_renew', v_mine.will_renew,
      'billing_issue', v_mine.billing_issue_at IS NOT NULL,
      'in_grace', v_mine.expires_at IS NOT NULL AND v_mine.expires_at <= now()
                  AND coalesce(v_mine.grace_expires_at > now(), false)) END
  );
END;
$$;
