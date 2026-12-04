-- Grants for 20261204100000_planning_partner_ticks.sql
-- (docs/superpowers/plans/2026-12-04-planning-partner-ticks.md, Phase 1).
-- Hosted has no default grants. The two RPCs are for signed-in members
-- (each refuses non-members via planning_v2_actor); the planning_tick_seen
-- table is server-only (RLS on, no policies).
BEGIN;
REVOKE ALL ON public.planning_tick_seen FROM PUBLIC, anon, authenticated;
-- The service role, explicitly: every public table is readable and
-- writable by it (service_role_grants_test.sql), and hosted has no default
-- privileges to give it any.
GRANT SELECT, INSERT, UPDATE, DELETE ON public.planning_tick_seen TO service_role;

REVOKE ALL ON FUNCTION public.list_planning_partner_ticks(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_planning_partner_ticks(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.mark_planning_partner_ticks_seen(uuid, timestamptz) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mark_planning_partner_ticks_seen(uuid, timestamptz) TO authenticated;
COMMIT;
