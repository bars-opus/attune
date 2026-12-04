-- supabase/tests/dictation_flag_contracts.sql
-- Dictation (plan docs/superpowers/plans/2026-12-03-dictation.md, Task 1):
-- the 'dictation' flag is seeded on, and a signed-in person can read it
-- through the existing feature_flags select (the client's read path).
-- One BEGIN ... ROLLBACK. Run only on attune_spec3a (or a clone), after
-- 20261203300000.
BEGIN;

CREATE FUNCTION pg_temp.id(p_n text) RETURNS uuid LANGUAGE sql AS $$
  SELECT ('4d4d0000-0000-0000-0000-0000000000' || p_n)::uuid;
$$;
CREATE FUNCTION pg_temp.as_user(p uuid) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM set_config('request.jwt.claim.sub', p::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true);
END $$;
CREATE FUNCTION pg_temp.want(p_what text, p_got text, p_want text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF p_got IS DISTINCT FROM p_want THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % (got %, want %)', p_what, p_got, p_want;
  END IF;
END $$;

INSERT INTO auth.users (id, phone, phone_confirmed_at) VALUES
  (pg_temp.id('01'), '+15558830001', now());

-- D1 the flag is seeded on.
DO $$
BEGIN
  PERFORM pg_temp.want('D1 dictation flag seeded on', public.feature_flag_on('dictation')::text, 'true');
END $$;

-- D2 the client read path: a signed-in person selects it as on.
DO $$
DECLARE
  v text;
BEGIN
  PERFORM pg_temp.as_user(pg_temp.id('01'));
  SELECT enabled::text INTO v FROM public.feature_flags WHERE key = 'dictation';
  PERFORM pg_temp.want('D2 authenticated read of the dictation flag', v, 'true');
  RESET ROLE;
END $$;

ROLLBACK;
\echo 'dictation flag contracts: PASS'
