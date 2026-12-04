-- Dictation (speech to text in place): the 'dictation' feature flag,
-- seeded on (owner's flags-on testing programme; plan
-- docs/superpowers/plans/2026-12-03-dictation.md, Task 1 and Decision 7).
-- The client reads it through the existing feature_flags select and hides
-- every mic when it is off (refreshed on resume). Rollback:
--   UPDATE public.feature_flags SET enabled = false WHERE key = 'dictation';
BEGIN;
INSERT INTO public.feature_flags (key, enabled) VALUES ('dictation', true)
  ON CONFLICT (key) DO NOTHING;
COMMIT;
