-- Subscriptions phase 1 (design §9, §10): the two subscription flags and a
-- per-person, per-feature daily AI allowance. Grants in 20270110100010.
--
-- Flags are seeded OFF. subscriptions_enabled off means everyone is treated
-- as Couples (premium_tier, 20270110100020), so seeding off changes nothing.
-- subscriptions_accept_sandbox lets store sandbox purchases count (dev).
INSERT INTO public.feature_flags (key, enabled) VALUES
  ('subscriptions_enabled', false),
  ('subscriptions_accept_sandbox', false)
ON CONFLICT (key) DO NOTHING;

-- Limits are tuned here by the owner, without an app release.
CREATE TABLE IF NOT EXISTS public.ai_fair_use_limits (
  feature text PRIMARY KEY,
  daily_limit int NOT NULL CHECK (daily_limit >= 0),
  updated_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.ai_fair_use_limits ENABLE ROW LEVEL SECURITY;

INSERT INTO public.ai_fair_use_limits (feature, daily_limit) VALUES
  ('ask_attune', 50),
  ('ai_session', 20),
  ('ai_together', 30),
  ('journal_reflection', 30),
  ('thirty_six_reflection', 10),
  ('healing_portrait', 10),
  ('healing_post_mortem', 10)
ON CONFLICT (feature) DO NOTHING;

-- Counts only; nothing about what was asked is kept.
CREATE TABLE IF NOT EXISTS public.ai_daily_use (
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  feature text NOT NULL,
  day date NOT NULL,
  uses int NOT NULL DEFAULT 0,
  PRIMARY KEY (user_id, feature, day)
);
ALTER TABLE public.ai_daily_use ENABLE ROW LEVEL SECURITY;

-- True (and counted) while today's (UTC) uses are under the feature's
-- limit. False for an unknown feature or no person. Called by edge
-- functions with the service role, for the person they have verified.
CREATE OR REPLACE FUNCTION public.reserve_ai_use(p_user uuid, p_feature text)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_limit int;
  v_uses int;
  v_today date := (now() AT TIME ZONE 'UTC')::date;
BEGIN
  IF p_user IS NULL OR p_feature IS NULL THEN RETURN false; END IF;
  SELECT l.daily_limit INTO v_limit FROM public.ai_fair_use_limits l WHERE l.feature = p_feature;
  IF v_limit IS NULL OR v_limit <= 0 THEN RETURN false; END IF;
  INSERT INTO public.ai_daily_use AS u (user_id, feature, day, uses)
  VALUES (p_user, p_feature, v_today, 1)
  ON CONFLICT (user_id, feature, day) DO UPDATE SET uses = u.uses + 1
  WHERE u.uses < v_limit
  RETURNING uses INTO v_uses;
  -- Keep a month of counts at most.
  DELETE FROM public.ai_daily_use WHERE user_id = p_user AND day < v_today - 30;
  RETURN v_uses IS NOT NULL;
END;
$$;
