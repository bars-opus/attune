-- Journal onboarding: the 'journal_onboarding' feature flag, seeded on
-- (owner's flags-on testing programme; plan
-- docs/superpowers/plans/2026-12-03-journal-onboarding.md, Global
-- constraints). One flag gates all three specs (About us "ask once" and
-- its chat card, the couples journal's setup, the personal journal's first
-- run); off is today's behaviour exactly. The client reads it through the
-- existing feature_flags select (cached last value, refreshed on resume).
-- Data only, no schema: no grants sibling (as 20261203300000_dictation_flag).
-- Numbered after 20261203500110 (final review M-1): one push turns the
-- flag on only once Spec 2's setup RPCs and their grants exist, so no new
-- build meets the flag on without get_planning_setup.
-- Rollback:
--   UPDATE public.feature_flags SET enabled = false WHERE key = 'journal_onboarding';
BEGIN;
INSERT INTO public.feature_flags (key, enabled) VALUES ('journal_onboarding', true)
  ON CONFLICT (key) DO NOTHING;
COMMIT;
