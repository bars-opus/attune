-- Grants for 20261203500100_planning_setup.sql
-- (docs/superpowers/plans/2026-12-03-journal-onboarding.md, Spec 2).
-- Hosted has no default grants. The three setup RPCs are for signed-in
-- members (each refuses non-members via planning_v2_actor); the helpers
-- and the planning_setups table are server-only (RLS on, no policies).
BEGIN;
REVOKE ALL ON public.planning_setups FROM PUBLIC, anon, authenticated;
-- The service role, explicitly (final review M-3): every public table is
-- readable and writable by it (service_role_grants_test.sql), and hosted
-- has no default privileges to give it any.
GRANT SELECT, INSERT, UPDATE, DELETE ON public.planning_setups TO service_role;

REVOKE ALL ON FUNCTION public.get_planning_setup(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_planning_setup(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.skip_planning_setup(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.skip_planning_setup(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.complete_planning_setup(uuid, jsonb, text[], text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.complete_planning_setup(uuid, jsonb, text[], text) TO authenticated;

REVOKE ALL ON FUNCTION public.planning_setup_state(uuid, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_setup_category(uuid, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_setup_plan(uuid, text, text, text) FROM PUBLIC, anon, authenticated;
COMMIT;
