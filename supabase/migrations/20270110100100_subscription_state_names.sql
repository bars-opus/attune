-- supabase/migrations/20270110100100_subscription_state_names.sql
-- Subscriptions phase 2: my_subscription_state also gives the caller's
-- current relationship id (for the couple's chosen name) and, only when a
-- partner's plan covers the caller, that partner's display name, so the
-- app can say "{name}'s plan covers {couple}". Nothing else changes.

-- The caller's plan, for the app. Says nothing about the partner's
-- subscription beyond whether it covers the caller (and, then, their name).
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
  v_coverer_name text;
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
  IF v_enabled AND v_covered THEN
    SELECT coalesce(nullif(btrim(u.display_name), ''), 'Your partner') INTO v_coverer_name
    FROM public.users u WHERE u.id = v_coverer;
    v_coverer_name := coalesce(v_coverer_name, 'Your partner');
  END IF;
  v_source := CASE
    WHEN NOT v_enabled THEN NULL
    WHEN v_coverer = v_uid THEN 'own'
    WHEN v_covered THEN 'partner'
    WHEN v_trial_end IS NOT NULL THEN 'trial'
    WHEN v_mine.user_id IS NOT NULL THEN 'own'
    ELSE NULL END;

  RETURN jsonb_build_object(
    'enabled', v_enabled,
    'relationship_id', v_rel.id,
    'coverer_name', v_coverer_name,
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
