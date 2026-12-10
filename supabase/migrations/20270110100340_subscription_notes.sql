-- Subscriptions phase 4 (design §6, §7, §8): quiet in-app notes. The free
-- month's stage and a lapsed plan are worked out when read; a Couples cover
-- ending with the relationship cannot be (the payer's rows may be gone), so
-- it is stored when the relationship ends. One trigger on the status change
-- covers ending, unlinking and account deletion (prepare_account_deletion
-- ends the relationship before the payer's rows cascade away). No push for
-- any of these (Spec 3a: no push on an ending; §8: only the two trial
-- reminders are pushed). Grants in 100350.
BEGIN;

CREATE TABLE IF NOT EXISTS public.subscription_notes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  kind text NOT NULL CHECK (kind IN ('cover_ended', 'payer_alone')),
  relationship_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  dismissed_at timestamptz
);
CREATE INDEX IF NOT EXISTS subscription_notes_user_idx ON public.subscription_notes (user_id, created_at DESC);
ALTER TABLE public.subscription_notes ENABLE ROW LEVEL SECURITY;

-- Notes worked out when read are dismissed by key.
CREATE TABLE IF NOT EXISTS public.subscription_note_dismissals (
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  note_key text NOT NULL,
  dismissed_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, note_key)
);
ALTER TABLE public.subscription_note_dismissals ENABLE ROW LEVEL SECURITY;

-- When a couple covered by a Couples plan ends: the other partner gets the
-- gentle explanation, the payer the switch-down note. Never blocks an ending.
CREATE OR REPLACE FUNCTION public.subscription_cover_end_notes()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_coverer uuid;
BEGIN
  IF NOT public.feature_flag_on('subscriptions_enabled') THEN RETURN NULL; END IF;
  v_coverer := public.couples_coverer(NEW.id);
  IF v_coverer IS NULL THEN RETURN NULL; END IF;
  INSERT INTO public.subscription_notes (user_id, kind, relationship_id)
  VALUES (CASE WHEN v_coverer = NEW.user_a THEN NEW.user_b ELSE NEW.user_a END, 'cover_ended', NEW.id),
         (v_coverer, 'payer_alone', NEW.id);
  RETURN NULL;
EXCEPTION WHEN OTHERS THEN
  RAISE WARNING 'subscription_cover_end_notes_failed %', SQLSTATE;
  RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS subscription_cover_end_notes ON public.relationships;
CREATE TRIGGER subscription_cover_end_notes
  AFTER UPDATE OF status ON public.relationships
  FOR EACH ROW
  WHEN (OLD.status IN ('active', 'paused') AND NEW.status IN ('ended', 'archived'))
  EXECUTE FUNCTION public.subscription_cover_end_notes();

-- The caller's notes, first shown first: the free month's stage, a plan of
-- their own that lapsed in the last 30 days, then stored notes (newest
-- first). Each {key, kind, body, action}; dismissed keys left out.
-- action: plans (the paywall), solo (the Solo paywall), manage (the store).
CREATE OR REPLACE FUNCTION public.subscription_notes_for(
  p_uid uuid, p_rel public.relationships, p_mine public.subscription_entitlements, p_covered boolean)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_notes jsonb := '[]'::jsonb;
  v_stage text;
  v_last public.subscription_entitlements;
  v_tz text := coalesce(public.notification_recipient_tz(p_uid), 'UTC');
  v_n public.subscription_notes;
BEGIN
  IF p_rel.id IS NOT NULL THEN
    v_stage := public.trial_stage(p_rel.id, now());
    IF v_stage IS NOT NULL THEN
      v_notes := v_notes || jsonb_build_array(jsonb_build_object(
        'key', 'trial:' || p_rel.id::text || ':' || v_stage,
        'kind', 'trial_' || v_stage,
        'body', public.trial_note_body(p_rel.id, p_uid, v_stage, false),
        'action', 'plans'));
    END IF;
  END IF;

  IF p_mine.user_id IS NULL AND NOT p_covered THEN
    SELECT e.* INTO v_last FROM public.subscription_entitlements e
    WHERE e.user_id = p_uid AND NOT public.entitlement_active(e)
      AND e.expires_at > now() - interval '30 days'
    ORDER BY e.expires_at DESC LIMIT 1;
    IF v_last.user_id IS NOT NULL THEN
      v_notes := v_notes || jsonb_build_array(jsonb_build_object(
        'key', 'plan_ended:' || v_last.entitlement || ':' || floor(extract(epoch FROM v_last.expires_at))::bigint::text,
        'kind', 'plan_ended',
        'body', 'Your ' || CASE v_last.entitlement WHEN 'couples' THEN 'Couples' ELSE 'Solo' END
                || ' plan ended on ' || to_char(v_last.expires_at AT TIME ZONE v_tz, 'FMDay, FMMonth FMDD, YYYY')
                || '. Everything you made stays.',
        'action', 'plans'));
    END IF;
  END IF;

  -- Stored notes speak to someone no longer in a couple.
  IF p_rel.id IS NULL THEN
    FOR v_n IN
      SELECT n.* FROM public.subscription_notes n
      WHERE n.user_id = p_uid AND n.dismissed_at IS NULL
        AND n.created_at > now() - interval '30 days'
      ORDER BY n.created_at DESC
    LOOP
      IF v_n.kind = 'cover_ended' THEN
        v_notes := v_notes || jsonb_build_array(jsonb_build_object(
          'key', 'note:' || v_n.id::text, 'kind', 'cover_ended',
          'body', 'The Couples plan that covered you ended with the relationship. Everything you made stays. Solo is there if you''d like your own extras.',
          'action', 'solo'));
      ELSIF v_n.kind = 'payer_alone' AND p_mine.entitlement = 'couples' THEN
        v_notes := v_notes || jsonb_build_array(jsonb_build_object(
          'key', 'note:' || v_n.id::text, 'kind', 'payer_alone',
          'body', 'Your Couples plan is for two. You can switch to Solo or cancel in your store settings.',
          'action', 'manage'));
      END IF;
    END LOOP;
  END IF;

  RETURN coalesce((
    SELECT jsonb_agg(n ORDER BY ord)
    FROM jsonb_array_elements(v_notes) WITH ORDINALITY AS x(n, ord)
    WHERE NOT EXISTS (SELECT 1 FROM public.subscription_note_dismissals d
                      WHERE d.user_id = p_uid AND d.note_key = n->>'key')), '[]'::jsonb);
END;
$$;

-- Dismisses one of the caller's notes. A stored note is also marked on its
-- own row, only when it is the caller's.
CREATE OR REPLACE FUNCTION public.dismiss_plan_note(p_key text)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_uid uuid := auth.uid();
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'subscriptions:not_signed_in'; END IF;
  IF p_key IS NULL OR char_length(p_key) > 200 THEN RETURN; END IF;
  IF p_key LIKE 'note:%' THEN
    UPDATE public.subscription_notes n SET dismissed_at = now()
    WHERE n.user_id = v_uid AND n.id::text = substr(p_key, 6) AND n.dismissed_at IS NULL;
    RETURN;
  END IF;
  INSERT INTO public.subscription_note_dismissals (user_id, note_key) VALUES (v_uid, p_key)
  ON CONFLICT DO NOTHING;
END;
$$;

-- my_subscription_state from 20270110100100, unchanged, plus 'notes'.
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
  v_notes jsonb := '[]'::jsonb;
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

  IF v_enabled THEN
    v_notes := public.subscription_notes_for(v_uid, v_rel, v_mine, v_covered);
  END IF;

  RETURN jsonb_build_object(
    'notes', v_notes,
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

COMMIT;
