-- Subscriptions phase 1: grants for 20270110100060. Server-only.
REVOKE ALL ON public.revenuecat_webhook_events FROM PUBLIC, anon, authenticated;
GRANT ALL ON public.revenuecat_webhook_events TO service_role;
REVOKE ALL ON FUNCTION public.record_revenuecat_event(text, text, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.record_revenuecat_event(text, text, text) TO service_role;
REVOKE ALL ON FUNCTION public.subscriptions_sync_user(uuid, jsonb, text, timestamptz) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.subscriptions_sync_user(uuid, jsonb, text, timestamptz) TO service_role;
REVOKE ALL ON public.subscription_sync_state FROM PUBLIC, anon, authenticated;
GRANT ALL ON public.subscription_sync_state TO service_role;
