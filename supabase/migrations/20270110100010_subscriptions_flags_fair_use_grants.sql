-- Subscriptions phase 1: grants for 20270110100000. Server-only.
REVOKE ALL ON public.ai_fair_use_limits FROM PUBLIC, anon, authenticated;
REVOKE ALL ON public.ai_daily_use FROM PUBLIC, anon, authenticated;
GRANT ALL ON public.ai_fair_use_limits TO service_role;
GRANT ALL ON public.ai_daily_use TO service_role;
REVOKE ALL ON FUNCTION public.reserve_ai_use(uuid, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.reserve_ai_use(uuid, text) TO service_role;
