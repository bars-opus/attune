-- supabase/tests/client_table_grants_contracts.sql
-- 20261202130000: the ten tables are granted to `authenticated`, their
-- row-level security still holds (nobody reads another person's
-- notification settings), and `anon` has nothing. One BEGIN ... ROLLBACK.
-- Run only on attune_spec3a (or a clone of it).
BEGIN;
CREATE FUNCTION pg_temp.want(p_what text, p_got text, p_want text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF p_got IS DISTINCT FROM p_want THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % (got %, want %)', p_what, p_got, p_want;
  END IF;
END $$;

-- The local harness grants every table to authenticated; take that away
-- first, as the hosted project has it, so only the migration's grants count.
REVOKE ALL ON public.notification_settings, public.in_app_notifications,
  public.personal_insights, public.psych_profiles, public.psych_profile_history,
  public.quiz_responses, public.quiz_shares, public.translator_logs,
  public.verdicts, public.verdict_evidence FROM authenticated;
\i supabase/migrations/20261202130000_client_table_grants.sql
BEGIN;

INSERT INTO auth.users (id, phone, phone_confirmed_at) VALUES
  ('5fd00000-0000-0000-0000-000000000001', '15558499921', now()),
  ('5fd00000-0000-0000-0000-000000000002', '15558499922', now());
INSERT INTO public.notification_settings (user_id) VALUES
  ('5fd00000-0000-0000-0000-000000000001'), ('5fd00000-0000-0000-0000-000000000002')
ON CONFLICT (user_id) DO NOTHING;

DO $$
DECLARE
  t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['notification_settings','in_app_notifications','personal_insights',
    'psych_profiles','psych_profile_history','quiz_responses','quiz_shares','translator_logs',
    'verdicts','verdict_evidence'] LOOP
    PERFORM pg_temp.want(t || ': authenticated may read',
      has_table_privilege('authenticated', 'public.' || t, 'SELECT')::text, 'true');
    PERFORM pg_temp.want(t || ': anon may not',
      has_table_privilege('anon', 'public.' || t, 'SELECT')::text, 'false');
    PERFORM pg_temp.want(t || ': row-level security on',
      (SELECT relrowsecurity FROM pg_class WHERE oid = ('public.' || t)::regclass)::text, 'true');
  END LOOP;
  PERFORM pg_temp.want('verdicts: read only',
    has_table_privilege('authenticated', 'public.verdicts', 'INSERT')::text, 'false');
END $$;

-- As person 1: their own settings, never person 2's.
SELECT set_config('request.jwt.claims', '{"sub":"5fd00000-0000-0000-0000-000000000001","role":"authenticated"}', true);
SELECT set_config('request.jwt.claim.sub', '5fd00000-0000-0000-0000-000000000001', true);
SET LOCAL ROLE authenticated;
DO $$
BEGIN
  PERFORM pg_temp.want('own settings readable',
    (SELECT count(*)::text FROM public.notification_settings), '1');
  UPDATE public.notification_settings SET push_enabled = false
   WHERE user_id = '5fd00000-0000-0000-0000-000000000002';
END $$;
RESET ROLE;
DO $$
BEGIN
  PERFORM pg_temp.want('the other person''s untouched',
    (SELECT push_enabled::text FROM public.notification_settings
      WHERE user_id = '5fd00000-0000-0000-0000-000000000002'), 'true');
END $$;

ROLLBACK;
\echo 'client table grants contracts: PASS'
