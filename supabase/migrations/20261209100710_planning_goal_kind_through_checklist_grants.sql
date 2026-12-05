-- Grants for 20261209100700: the guard is a trigger function, internal only.
REVOKE ALL ON FUNCTION public.planning_v2_progress_guard() FROM PUBLIC, anon, authenticated;
