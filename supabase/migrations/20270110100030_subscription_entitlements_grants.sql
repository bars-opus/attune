-- Subscriptions phase 1: grants for 20270110100020. The tables and the
-- check are server-only; the app reads my_subscription_state.
REVOKE ALL ON public.subscription_entitlements FROM PUBLIC, anon, authenticated;
REVOKE ALL ON public.relationship_trials FROM PUBLIC, anon, authenticated;
REVOKE ALL ON public.subscription_trial_used FROM PUBLIC, anon, authenticated;
GRANT ALL ON public.subscription_entitlements TO service_role;
GRANT ALL ON public.relationship_trials TO service_role;
GRANT ALL ON public.subscription_trial_used TO service_role;
REVOKE ALL ON FUNCTION public.entitlement_active(public.subscription_entitlements) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.current_relationship_of(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.couples_coverer(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.premium_tier(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.premium_tier(uuid) TO service_role;
REVOKE ALL ON FUNCTION public.my_subscription_state() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.my_subscription_state() TO authenticated;
