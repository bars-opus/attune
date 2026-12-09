-- supabase/migrations/20270110100110_subscription_state_names_grants.sql
-- Re-states 20270110100030's grants for the re-created function.
REVOKE ALL ON FUNCTION public.my_subscription_state() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.my_subscription_state() TO authenticated;
