-- Subscriptions phase 1 (design §7): the couple's 30-day no-card trial.
-- Granted when the partner accepts (pending -> active), once per person
-- ever; a couple qualifies when at least one partner has never had one,
-- and starting it uses it up for both. Grants in 20270110100050.

CREATE OR REPLACE FUNCTION public.grant_relationship_trial(p_relationship uuid)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_rel public.relationships;
  v_granted uuid;
BEGIN
  IF NOT public.feature_flag_on('subscriptions_enabled') THEN RETURN false; END IF;
  SELECT r.* INTO v_rel FROM public.relationships r WHERE r.id = p_relationship;
  IF v_rel.id IS NULL OR v_rel.status NOT IN ('active', 'paused')
     OR v_rel.user_a IS NULL OR v_rel.user_b IS NULL THEN
    RETURN false;
  END IF;
  -- A couple already paying has nothing to try.
  IF public.couples_coverer(v_rel.id) IS NOT NULL THEN RETURN false; END IF;
  IF EXISTS (SELECT 1 FROM public.subscription_trial_used u WHERE u.user_id = v_rel.user_a)
     AND EXISTS (SELECT 1 FROM public.subscription_trial_used u WHERE u.user_id = v_rel.user_b) THEN
    RETURN false;
  END IF;
  INSERT INTO public.relationship_trials (relationship_id, started_at, ends_at)
  VALUES (v_rel.id, now(), now() + interval '30 days')
  ON CONFLICT (relationship_id) DO NOTHING
  RETURNING relationship_id INTO v_granted;
  IF v_granted IS NULL THEN RETURN false; END IF;
  INSERT INTO public.subscription_trial_used (user_id, relationship_id)
  VALUES (v_rel.user_a, v_rel.id), (v_rel.user_b, v_rel.id)
  ON CONFLICT (user_id) DO NOTHING;
  RETURN true;
END;
$$;

-- Fires on the accept (pending -> active, or a row born active); a resume
-- (paused -> active) never grants. The link must never fail because of the
-- trial, so any error here is a warning and the grant is rolled back alone.
CREATE OR REPLACE FUNCTION public.relationships_grant_trial_trg()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF NEW.status = 'active' AND (TG_OP = 'INSERT' OR OLD.status = 'pending') THEN
    BEGIN
      PERFORM public.grant_relationship_trial(NEW.id);
    EXCEPTION WHEN OTHERS THEN
      RAISE WARNING 'subscription_trial_grant_failed %', SQLSTATE;
    END;
  END IF;
  RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS relationships_grant_trial ON public.relationships;
CREATE TRIGGER relationships_grant_trial
  AFTER INSERT OR UPDATE OF status ON public.relationships
  FOR EACH ROW EXECUTE FUNCTION public.relationships_grant_trial_trg();

-- Run once by the owner right after turning subscriptions_enabled on, so
-- couples linked before the flip get their month too. Safe to re-run.
CREATE OR REPLACE FUNCTION public.backfill_relationship_trials()
RETURNS int LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_id uuid;
  v_n int := 0;
BEGIN
  FOR v_id IN SELECT r.id FROM public.relationships r WHERE r.status IN ('active', 'paused') ORDER BY r.created_at LOOP
    IF public.grant_relationship_trial(v_id) THEN v_n := v_n + 1; END IF;
  END LOOP;
  RETURN v_n;
END;
$$;
