-- supabase/migrations/20270110100210_premium_allows_grants.sql
REVOKE ALL ON FUNCTION public.premium_allows(uuid, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.premium_allows(uuid, text) TO service_role;
REVOKE ALL ON FUNCTION public.require_premium(uuid, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.require_premium(uuid, text) TO service_role;
REVOKE ALL ON FUNCTION public.my_premium_allows(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.my_premium_allows(text) TO authenticated;
