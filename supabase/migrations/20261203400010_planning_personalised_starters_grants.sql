-- Grants for 20261203400000_planning_personalised_starters.sql
-- (docs/superpowers/plans/2026-12-03-planning-personalised-starters.md, Phase 1).
-- Hosted has no default grants. The per-couple gallery is for signed-in
-- members (the function refuses non-members); the helpers are server-only.
-- CREATE OR REPLACE kept the grants of the replaced functions
-- (planning_v2_icons, planning_v2_ensure_starters, reset_planning_template,
-- create_planning_category_from_gallery, list_planning_gallery()).
BEGIN;
REVOKE ALL ON FUNCTION public.list_planning_gallery(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_planning_gallery(uuid) TO authenticated;

REVOKE ALL ON FUNCTION public.planning_v2_fit_matches(jsonb, jsonb, boolean) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_personalise_blocks(jsonb, jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_seed_variant(jsonb, jsonb) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_couple_profile(uuid) FROM PUBLIC, anon, authenticated;

-- The offers ledger is server-only (RLS on, no policies). Re-applied by
-- scripts/local_pg_grants.sql after the harness's blanket table grant.
REVOKE ALL ON public.planning_starter_offers FROM PUBLIC, anon, authenticated;
-- The service role, explicitly (journal onboarding final review M-3):
-- every public table is readable and writable by it
-- (service_role_grants_test.sql), and hosted has no default privileges.
GRANT SELECT, INSERT, UPDATE, DELETE ON public.planning_starter_offers TO service_role;

-- Replaced in 400000 (final fix pass); CREATE OR REPLACE keeps grants, but
-- they are restated here so a fresh hosted project gets them explicitly.
REVOKE ALL ON FUNCTION public.list_planning_todos(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_planning_todos(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.get_planning_home(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_planning_home(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.delete_planning_category(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_planning_category(uuid) TO authenticated;
COMMIT;
