-- Subscriptions phase 1: grants for 20270110100040. Server-only.
REVOKE ALL ON FUNCTION public.grant_relationship_trial(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.grant_relationship_trial(uuid) TO service_role;
REVOKE ALL ON FUNCTION public.relationships_grant_trial_trg() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.backfill_relationship_trials() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.backfill_relationship_trials() TO service_role;
