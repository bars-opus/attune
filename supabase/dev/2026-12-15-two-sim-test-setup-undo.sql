-- =====================================================================
-- DEV / MANUAL TESTING ONLY: undo of supabase/dev/2026-12-15-two-sim-test-
-- setup.sql. NOT a migration (supabase/dev/ is never pushed). The owner
-- runs it by hand on the HOSTED development project:
--   psql "<connection string>" -X -v ON_ERROR_STOP=1 \
--     -f supabase/dev/2026-12-15-two-sim-test-setup-undo.sql
-- It needs no emails: everything to reverse is in
-- private.dev_two_sim_test_state, which the setup wrote (first run's prior
-- values) and which this drops at the end. One transaction; raises and
-- changes nothing when that table is missing or anything fails.
--
-- WHAT IT REVERSES, in order
--  U1. The Dating seed de7e5700-5eed-4000-8000-000000000001: the pair
--      markers of every pair it was in (so the Dating test account can be
--      introduced to a new seed), its matches (their messages, signals,
--      guided skips, opener hashes and couple-link requests cascade), its
--      introductions (interest actions cascade), its Dating safety events,
--      then its auth.users and public.users rows (everything else of it
--      cascades). Raises if any of its rows remain in the Dating tables.
--  U2. The AI agreement events the setup recorded (by id): each partner
--      reads as before the setup (no agreement, or their earlier answer).
--  U3. The dev_comp entitlement, if one was written: the prior row is put
--      back, or the row is deleted when there was none.
--  U4. Dating config: introductions_v2 / any config it retired back to
--      their prior state and review refs; dating_chat_v1 back to its prior
--      state and ref (its activated_at stays: the config is frozen once
--      activated, a guard this never bypasses).
--  U5. The Vault age_assurance_mode secret, only if the setup created it.
--  U6. Countries the setup opened are closed again through
--      publish_country_config (a reduction, always published; it ends open
--      introductions and chats in that country, by design).
--  U7. Every flag back to its prior value, in one statement.
--      dating_same_gender_matching: turning it off runs the same-gender
--      kill switch (closes same-gender matches and introductions with no
--      notice, by design). When the setup turned it on and other Dating
--      matches or open introductions exist now, this RAISES unless you
--      choose: -v same_gender_off=yes (turn it off anyway) or
--      -v same_gender_off=keep (leave it on; reported).
--  U8. Drops private.dev_two_sim_test_state.
--
-- WHAT IT DOES NOT DO
--  * Does not touch the three real accounts beyond the rows above: the
--    Dating test account keeps its own profile and setup; the couple keeps
--    everything it did while testing (AI sessions, journal reflections,
--    Ask Attune answers stay; only the agreement events are removed).
--  * Does not delete uploaded seed photo files directly: deleting the
--    seed's photo rows queues them for the normal media-deletion worker.
--  * Leaves metric counters and the Dating test account's own idempotency
--    and rate-limit rows (harmless, self-expiring).
--  * Never sets attune_environment and never records gate evidence.
--
-- CHECK AFTERWARDS: the summary rows printed at the end; Simulator A's
-- Today no longer shows "Test Match (dev)"; Simulator B's AI asks both
-- partners to agree again (unless they had agreed before the setup).
-- =====================================================================

\set ON_ERROR_STOP on
\if :{?same_gender_off}
\else
  \set same_gender_off ''
\endif

BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '120s';
SELECT set_config('dev_two_sim.same_gender_off', :'same_gender_off', true) AS same_gender_off;

DO $$
BEGIN
  PERFORM private.assert_development_project();
  IF to_regclass('private.dev_two_sim_test_state') IS NULL THEN
    RAISE EXCEPTION 'two_sim undo: private.dev_two_sim_test_state does not exist: the setup never ran here, or it was already undone';
  END IF;
END $$;

-- U1. The seed and everything Dating it took part in.
DO $$
DECLARE
  c_seed constant uuid := 'de7e5700-5eed-4000-8000-000000000001';
  v_seed_hmac text;
  v_other uuid;
  v_n integer;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM private.dev_two_sim_test_state WHERE kind = 'seed')
     AND NOT EXISTS (SELECT 1 FROM auth.users WHERE id = c_seed) THEN
    RAISE NOTICE 'two_sim undo U1: no seed was created';
    RETURN;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM private.dev_two_sim_test_state WHERE kind = 'seed' AND key = 'user')
     AND EXISTS (SELECT 1 FROM auth.users WHERE id = c_seed) THEN
    RAISE EXCEPTION 'two_sim undo: user % exists but this setup did not record creating it; not deleting it', c_seed;
  END IF;
  v_seed_hmac := public.dating_phone_hmac_for_user(c_seed);
  FOR v_other IN
    SELECT CASE WHEN i.user_low_id = c_seed THEN i.user_high_id ELSE i.user_low_id END
      FROM public.dating_introductions AS i WHERE c_seed IN (i.user_low_id, i.user_high_id)
    UNION
    SELECT CASE WHEN m.user_low_id = c_seed THEN m.user_high_id ELSE m.user_low_id END
      FROM public.dating_matches AS m WHERE c_seed IN (m.user_low_id, m.user_high_id)
  LOOP
    IF v_seed_hmac IS NOT NULL AND v_other IS NOT NULL THEN
      DELETE FROM public.dating_pair_markers
       WHERE pair_code = private.dating_pair_code(v_seed_hmac, public.dating_phone_hmac_for_user(v_other));
    END IF;
  END LOOP;
  DELETE FROM public.dating_safety_events
   WHERE match_id IN (SELECT m.id FROM public.dating_matches AS m WHERE c_seed IN (m.user_low_id, m.user_high_id));
  DELETE FROM public.dating_matches WHERE c_seed IN (user_low_id, user_high_id);
  DELETE FROM public.dating_introductions WHERE c_seed IN (user_low_id, user_high_id);
  DELETE FROM auth.users WHERE id = c_seed;
  DELETE FROM public.users WHERE id = c_seed;
  SELECT (SELECT count(*) FROM public.dating_introductions WHERE c_seed IN (user_low_id, user_high_id))
       + (SELECT count(*) FROM public.dating_matches WHERE c_seed IN (user_low_id, user_high_id))
       + (SELECT count(*) FROM public.dating_profiles WHERE user_id = c_seed)
       + (SELECT count(*) FROM public.dating_enrollments WHERE user_id = c_seed)
       + (SELECT count(*) FROM public.users WHERE id = c_seed)
       + (SELECT count(*) FROM auth.users WHERE id = c_seed) INTO v_n;
  IF v_n <> 0 THEN
    RAISE EXCEPTION 'two_sim undo: % seed rows remain after the delete', v_n;
  END IF;
  RAISE NOTICE 'two_sim undo U1: seed % and its introductions, matches and pair markers removed', c_seed;
END $$;

-- U2. AI agreement events.
DO $$
DECLARE
  v_n integer;
BEGIN
  DELETE FROM public.ai_processing_consent_events AS e
   USING private.dev_two_sim_test_state AS s
   WHERE s.kind = 'ai_consent_event' AND e.id = s.key::uuid;
  GET DIAGNOSTICS v_n = ROW_COUNT;
  RAISE NOTICE 'two_sim undo U2: % AI agreement event(s) removed', v_n;
END $$;

-- U3. The dev_comp entitlement.
DO $$
DECLARE
  r record;
  v_user uuid;
BEGIN
  FOR r IN SELECT * FROM private.dev_two_sim_test_state WHERE kind = 'entitlement' LOOP
    v_user := split_part(r.key, ':', 1)::uuid;
    DELETE FROM public.subscription_entitlements WHERE user_id = v_user AND entitlement = split_part(r.key, ':', 2);
    IF jsonb_typeof(r.prior -> 'row') = 'object' THEN
      INSERT INTO public.subscription_entitlements
      SELECT * FROM jsonb_populate_record(NULL::public.subscription_entitlements, r.prior -> 'row');
      RAISE NOTICE 'two_sim undo U3: entitlement % put back to its prior row', r.key;
    ELSE
      RAISE NOTICE 'two_sim undo U3: dev_comp entitlement % deleted (there was none before)', r.key;
    END IF;
  END LOOP;
END $$;

-- U4. Dating configs.
DO $$
DECLARE
  r record;
BEGIN
  -- Whatever is active now that was not active before goes first, so two
  -- configs are never active together.
  FOR r IN SELECT * FROM private.dev_two_sim_test_state WHERE kind = 'algorithm_config'
            ORDER BY (prior ->> 'state' = 'active') LOOP
    UPDATE public.dating_algorithm_configs AS c
       SET state = r.prior ->> 'state',
           activated_at = (r.prior ->> 'activated_at')::timestamptz,
           retired_at = (r.prior ->> 'retired_at')::timestamptz,
           product_review_ref = r.prior ->> 'product_review_ref',
           clinical_review_ref = r.prior ->> 'clinical_review_ref',
           fairness_review_ref = r.prior ->> 'fairness_review_ref',
           safety_review_ref = r.prior ->> 'safety_review_ref'
     WHERE c.version = r.key;
    RAISE NOTICE 'two_sim undo U4: algorithm config % back to %', r.key, r.prior ->> 'state';
  END LOOP;
  FOR r IN SELECT * FROM private.dev_two_sim_test_state WHERE kind = 'safety_config' LOOP
    UPDATE public.dating_safety_configs AS c
       SET state = r.prior ->> 'state', review_ref = r.prior ->> 'review_ref'
     WHERE c.version = r.key;
    RAISE NOTICE 'two_sim undo U4: safety config % back to % (activated_at kept: frozen)', r.key, r.prior ->> 'state';
  END LOOP;
END $$;

-- U5. The Vault verification mode, if the setup created it.
DO $$
DECLARE
  r record;
BEGIN
  FOR r IN SELECT * FROM private.dev_two_sim_test_state WHERE kind = 'vault_secret' LOOP
    DELETE FROM vault.secrets WHERE id = (r.prior ->> 'created_id')::uuid AND name = r.key;
    RAISE NOTICE 'two_sim undo U5: Vault secret % removed', r.key;
  END LOOP;
END $$;

-- U6. Countries the setup opened.
DO $$
DECLARE
  r record;
  v jsonb;
BEGIN
  FOR r IN SELECT * FROM private.dev_two_sim_test_state WHERE kind = 'country' LOOP
    IF (public.dating_country_config(r.key)).dating_enabled IS TRUE THEN
      v := public.publish_country_config(r.key, '{"dating_enabled": false, "published_by": "dev_two_sim_test_setup_undo"}'::jsonb);
      IF (v ->> 'ok')::boolean IS NOT TRUE THEN
        RAISE EXCEPTION 'two_sim undo: % was not closed again: %', r.key, v;
      END IF;
      RAISE NOTICE 'two_sim undo U6: % closed for Dating again', r.key;
    END IF;
  END LOOP;
END $$;

-- U7. Flags back to their prior values (one statement).
DO $$
DECLARE
  v_choice constant text := lower(btrim(current_setting('dev_two_sim.same_gender_off')));
  v_open integer;
  v_skip text[] := '{}';
  v_back text[];
BEGIN
  IF EXISTS (SELECT 1 FROM private.dev_two_sim_test_state AS s JOIN public.feature_flags AS f ON f.key = s.key
              WHERE s.kind = 'flag' AND s.key = 'dating_same_gender_matching'
                AND (s.prior ->> 'enabled')::boolean IS FALSE AND f.enabled) THEN
    SELECT (SELECT count(*) FROM public.dating_matches WHERE state = 'active')
         + (SELECT count(*) FROM public.dating_introductions WHERE state IN ('generated', 'presented', 'interested'))
      INTO v_open;
    IF v_choice = 'keep' THEN
      v_skip := ARRAY['dating_same_gender_matching'];
      RAISE WARNING 'two_sim undo U7: dating_same_gender_matching left ON (same_gender_off=keep); it was off before the setup';
    ELSIF v_open > 0 AND v_choice IS DISTINCT FROM 'yes' THEN
      RAISE EXCEPTION 'two_sim undo: % active Dating matches / open introductions exist; turning dating_same_gender_matching off runs the same-gender kill switch on them (no notice). Re-run with -v same_gender_off=yes, or -v same_gender_off=keep to leave it on. Nothing was changed.', v_open;
    END IF;
  END IF;
  WITH u AS (
    UPDATE public.feature_flags AS f
       SET enabled = (s.prior ->> 'enabled')::boolean, updated_at = now()
      FROM private.dev_two_sim_test_state AS s
     WHERE s.kind = 'flag' AND f.key = s.key AND NOT (s.key = ANY (v_skip))
       AND f.enabled IS DISTINCT FROM (s.prior ->> 'enabled')::boolean
    RETURNING f.key)
  SELECT array_agg(key ORDER BY key) INTO v_back FROM u;
  RAISE NOTICE 'two_sim undo U7: flags set back: %', coalesce(v_back, '{}');
END $$;

-- U8. Summary, then drop the state table.
SELECT kind, key, prior FROM private.dev_two_sim_test_state ORDER BY kind, key;
DROP TABLE private.dev_two_sim_test_state;

COMMIT;
