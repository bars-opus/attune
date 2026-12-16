-- =====================================================================
-- DEV / MANUAL TESTING ONLY: two-simulator test setup (2026-12-15).
-- NOT a migration: it lives in supabase/dev/, which `supabase db push`
-- never reads. The owner runs it by hand on the HOSTED development project.
-- Undo: supabase/dev/2026-12-15-two-sim-test-setup-undo.sql.
--
-- Run (psql; the SQL editor cannot run the \ lines, see the report):
--   psql "<connection string>" -X -v ON_ERROR_STOP=1 \
--     -v couple_a_email='<partner A email or +phone>' \
--     -v couple_b_email='<partner B email or +phone>' \
--     -v dating_email='<Dating test account email or +phone>' \
--     -f supabase/dev/2026-12-15-two-sim-test-setup.sql
-- Each value is matched against auth.users.email (case-insensitive) or,
-- when it is digits with an optional '+', against auth.users.phone (sign-in
-- v2 accounts are phone-only and have no email).
--
-- One transaction. Safe to re-run: every change is made only when it is
-- not already in place, and the prior value is recorded once (the first
-- run's), in private.dev_two_sim_test_state, for the undo. Anything
-- missing RAISES and nothing is changed.
--
-- Run it TWICE in a normal test day:
--   1. Now: switches on, consents, plan access. The Dating seed waits
--      (a WARNING says so) until the Dating test account has finished
--      Dating setup on Simulator A.
--   2. After Simulator A finishes Dating setup (D1-D13, profile active):
--      the seed "Test Match (dev)" is created to suit that profile and is
--      introduced to it, already liking it.
--   3. (Optional) after the owner taps Interested and the match opens:
--      a third run makes the seed send one hello message.
--
-- ---------------------------------------------------------------------
-- WHAT IT CHANGES, in order
-- ---------------------------------------------------------------------
-- Block 0. Guard: private.assert_development_project() (the dev-script
--   guard every supabase/sql/dev_enable_*.sql uses): refuses unless the
--   project reads 'development' and any configured supabase_url names the
--   development ref. Resolves the three accounts; checks partners A and B
--   share one active relationship and that the Dating account is in no
--   relationship. Creates private.dev_two_sim_test_state (prior values;
--   no API role can read it).
-- Block 1. Dating ON (the same steps as supabase/sql/dev_enable_spec2_
--   dating_flags.sql, the sanctioned dev path, plus the two Spec 1 flags
--   the Dating entry needs):
--   flags dating_mode_enabled, dating_candidate_generation,
--   dating_match_messaging, dating_profile_photos,
--   dating_same_gender_matching, dating_age_assurance,
--   dating_traveller_detection, dating_couple_link, support_resources_v2,
--   flow_signin_v2, flow_paths_v2;
--   introductions_v2 active with DEV- review refs if no intro config is
--   active; dating_chat_v1 active with a DEV- ref if no chat safety config
--   is active; Vault age_assurance_mode = 'fake' only if none is set;
--   Ghana and the UK opened through publish_country_config if closed.
--   REQUIRES dating_exclusion_key + dating_field_key set and their
--   fingerprints seeded (raises otherwise: Dating is unavailable without).
-- Block 2. The Dating seed (only once the Dating account's enrolment is
--   active): auth user de7e5700-5eed-4000-8000-000000000001, "Test Match
--   (dev)", a complete profile built from the contract-test fixture
--   (supabase/tests/dating_v2_matching_contracts.sql, pg_temp.ready) and
--   shaped to pass the hard filters with the Dating account (same country,
--   region and side; identity from who they want to meet; age inside their
--   range; same intention; compatible children and faith answers; its own
--   age range narrowed to the Dating account's age, so generation rarely
--   offers it to anyone else). A session context through the app's own
--   writer, public.record_dating_session_context. One introduction for the
--   pair (presented, visible now), then the seed's "interested" through
--   public.act_on_dating_introduction AS the seed (so the match is made by
--   the app's own function when the owner taps Interested). Once a match
--   is active, one hello from the seed through public.send_dating_message.
-- Block 3. AI agreement for partners A and B: public.record_ai_processing_
--   consent(rel, 'granted', key) AS each partner who has not agreed at the
--   current policy version. Checked with get_ai_processing_consent_status.
-- Block 4. Plan access: with subscriptions_enabled OFF (the hosted state
--   since the payments deploy) premium_tier() is 'couples' for everyone,
--   so nothing is written. With it ON, a 14-day 'couples' row for partner
--   A in subscription_entitlements (store 'dev_comp', not sandbox), the
--   closest safe stand-in for a RevenueCat promotional grant. Checked with
--   premium_allows(.., 'couples') and (.., 'solo') for both partners.
-- Block 5. Couple AI ON: journal_ai_insights (safety-gated, see below),
--   ai_assist_enabled, ai_understand_enabled, ai_sessions_private_enabled,
--   ai_sessions_shared_enabled, ai_sessions_recent_window_enabled,
--   ai_sessions_nearby_enabled, ai_together_enabled.
-- Block 6. A summary table, and a final check that raises if any expected
--   state is not there.
--
-- Gated flags (private.flag_production_gates): every flag above with a
-- gate row (the Dating flags, flow_signin_v2, flow_paths_v2,
-- support_resources_v2, journal_ai_insights) can only be switched on
-- without evidence while the project reads 'development'
-- (private.guard_flag_production_gate bites in production only). This
-- script records NO gate evidence (no record_flag_gate_evidence call) and
-- never sets attune_environment: the guard in Block 0 refuses to run in
-- production, so the gates are respected, not bypassed. The flags show up
-- in public.production_flag_violations() until real evidence is recorded;
-- that is expected in development.
--
-- journal_ai_insights WARNING: W9c gate (the clinician and the
-- suicide-prevention reviewer sign the journal card and the self-harm
-- corpus) is NOT signed. It is on here through the sanctioned dev path
-- (supabase/sql/dev_enable_spec1_flags.sql turns it on the same way,
-- under the same guard). Every account on this project gets journal AI
-- reflections while it is on. Run the undo (or set it false) before any
-- real user is on this project.
--
-- ---------------------------------------------------------------------
-- WHAT TO CHECK AFTERWARDS
-- ---------------------------------------------------------------------
-- Simulator A (Dating test account, debug/profile build):
--   * before run 2: Dating setup D1-D13 completes (fake verification);
--   * after run 2: Today shows "Test Match (dev)"; tap Interested; the
--     match moment shows; the chat opens and sends; Get help opens the
--     directory; after run 3 the hello arrives;
--   * the seed's photos show the app's missing-photo state unless the
--     owner uploads two images (see "does NOT do").
-- Simulator B (couple, partner A or B):
--   * Ask Attune answers (no "both of you need to agree" card, no paywall);
--   * AI sessions: private and shared start; Together AI ideas;
--   * personal journal: an entry gets an AI reflection, and patterns load
--     (no "Reflections are part of Solo." paywall);
--   * the AI agreement screen shows both partners agreed.
--
-- ---------------------------------------------------------------------
-- WHAT IT DELIBERATELY DOES NOT DO
-- ---------------------------------------------------------------------
-- * Never sets attune_environment, never records gate evidence, never
--   writes a DEV- reference anywhere production could read as evidence.
-- * Never switches a safety control off. platform_age_signals,
--   csam_hash_matching, private_safety_check, healing_ai_insights,
--   chat_hostility_signals_enabled and opinions_safety_v1 are untouched
--   (Dating does not need them; healing_ai_insights is its own W9e gate).
-- * Never touches subscriptions_enabled or subscriptions_accept_sandbox,
--   and never calls RevenueCat. A subscription-refresh for partner A
--   while subscriptions_enabled is on REPLACES the mirror with RevenueCat's
--   answer and deletes the dev_comp row (subscriptions_sync_user); the
--   durable path is a RevenueCat promotional entitlement (owner decision).
-- * Does not verify the Dating test account or approve its photos: that
--   account goes through the app's own setup (fake verification, the
--   photo-vision stub). The seed's verification row is marked vendor
--   'dev_seed'; it never went through a vendor.
-- * Places the one introduction directly (as the contract tests do), so
--   generation's per-pair rules that are not filters are not applied to
--   this pair: the 72 h new-account cool-off, the drop time and the daily
--   cap. Every filter is still checked (hard filters both ways, blocks,
--   never-introduce, former partners, the pair marker) and the seed's
--   like goes through act_on_dating_introduction. Waiting 72 h and letting
--   generation run is the alternative (owner decision).
-- * Uploads no image files (SQL cannot write Storage objects). The seed's
--   photo rows point at dating-profile-photos/dating-photos/dev-test-
--   match-1.jpg and -2.jpg; upload two JPEGs there to see real photos.
-- * Does not create a trusted device for the seed (an unbound account
--   passes the device gate), and does not refresh the seed's freshness
--   more than once a day: re-run within 14 days or the seed drops out of
--   Today.
-- * Does not touch the couple's data, chat, journal or quotas.
-- =====================================================================

\set ON_ERROR_STOP on
\if :{?couple_a_email}
\else
  \set couple_a_email 'SET_ME'
\endif
\if :{?couple_b_email}
\else
  \set couple_b_email 'SET_ME'
\endif
\if :{?dating_email}
\else
  \set dating_email 'SET_ME'
\endif

BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '120s';

SELECT set_config('dev_two_sim.couple_a', :'couple_a_email', true) AS couple_a,
       set_config('dev_two_sim.couple_b', :'couple_b_email', true) AS couple_b,
       set_config('dev_two_sim.dating', :'dating_email', true) AS dating;

-- ---------------------------------------------------------------------
-- Block 0. Guard and state table (accounts after the helpers).
-- ---------------------------------------------------------------------
DO $$
BEGIN
  -- The dev-script guard (raises env:not_development otherwise).
  PERFORM private.assert_development_project();
END $$;

CREATE TABLE IF NOT EXISTS private.dev_two_sim_test_state (
  kind text NOT NULL,
  key text NOT NULL,
  prior jsonb,
  recorded_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (kind, key)
);
COMMENT ON TABLE private.dev_two_sim_test_state IS
  'DEV ONLY (supabase/dev/2026-12-15-two-sim-test-setup.sql): prior values for the undo, which drops this table.';
DO $$
DECLARE
  r text;
BEGIN
  FOREACH r IN ARRAY ARRAY['PUBLIC', 'anon', 'authenticated', 'service_role'] LOOP
    IF r = 'PUBLIC' OR to_regrole(r) IS NOT NULL THEN
      EXECUTE format('REVOKE ALL ON TABLE private.dev_two_sim_test_state FROM %s', r);
    END IF;
  END LOOP;
END $$;

-- ---------------------------------------------------------------------
-- Helpers (session-temporary; gone when the connection closes).
-- ---------------------------------------------------------------------
-- One account by email or phone, else a clear error.
CREATE FUNCTION pg_temp.dev_resolve(p_label text, p_value text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE
  v constant text := btrim(coalesce(p_value, ''));
  v_ids uuid[];
BEGIN
  IF v = '' OR v = 'SET_ME' THEN
    RAISE EXCEPTION 'two_sim: % is not set: pass -v %=<email or +phone>', p_label, p_label;
  END IF;
  IF v ~ '^\+?[0-9 ()-]{6,}$' THEN
    SELECT array_agg(a.id) INTO v_ids FROM auth.users AS a
     WHERE regexp_replace(coalesce(a.phone, ''), '\D', '', 'g') = regexp_replace(v, '\D', '', 'g')
       AND a.deleted_at IS NULL;
  ELSE
    SELECT array_agg(a.id) INTO v_ids FROM auth.users AS a
     WHERE lower(a.email) = lower(v) AND a.deleted_at IS NULL;
  END IF;
  IF coalesce(cardinality(v_ids), 0) = 0 THEN
    RAISE EXCEPTION 'two_sim: no account in auth.users for % = % (sign it up in the app first; phone-only accounts: pass the phone, +233...)', p_label, v;
  ELSIF cardinality(v_ids) > 1 THEN
    RAISE EXCEPTION 'two_sim: % = % matches % accounts; pass a phone instead', p_label, v, cardinality(v_ids);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.users AS u WHERE u.id = v_ids[1]) THEN
    RAISE EXCEPTION 'two_sim: % = % has no public.users row (finish sign-up in the app first)', p_label, v;
  END IF;
  RETURN v_ids[1];
END $$;

-- Act as an app user (the contract tests' pattern): the JWT claims, the
-- device header, and the authenticated role when this login may take it.
CREATE FUNCTION pg_temp.dev_as(p_user uuid) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM set_config('request.jwt.claim.sub', p_user::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
  PERFORM set_config('request.headers', '', true);
  BEGIN
    EXECUTE 'SET LOCAL ROLE authenticated';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;  -- the SECURITY DEFINER functions read auth.uid() from the claims either way
  END;
END $$;
CREATE FUNCTION pg_temp.dev_as_db() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  RESET ROLE;
  PERFORM set_config('request.jwt.claim.sub', '', true);
  PERFORM set_config('request.jwt.claims', '', true);
  PERFORM set_config('request.headers', '', true);
END $$;

-- The first prior value of anything this script changes wins.
CREATE FUNCTION pg_temp.dev_record(p_kind text, p_key text, p_prior jsonb) RETURNS void
LANGUAGE sql AS $$
  INSERT INTO private.dev_two_sim_test_state (kind, key, prior) VALUES (p_kind, p_key, p_prior)
  ON CONFLICT (kind, key) DO NOTHING;
$$;

-- Flags on, recording each prior value; raises on a flag the database
-- doesn't have (its migration is missing). Answers the keys it turned on.
CREATE FUNCTION pg_temp.dev_flags_on(p_keys text[]) RETURNS text[] LANGUAGE plpgsql AS $$
DECLARE
  v_missing text[];
  v_on text[];
BEGIN
  SELECT array_agg(k ORDER BY k) INTO v_missing FROM unnest(p_keys) AS k
   WHERE NOT EXISTS (SELECT 1 FROM public.feature_flags AS f WHERE f.key = k);
  IF v_missing IS NOT NULL THEN
    RAISE EXCEPTION 'two_sim: feature_flags has no row for % (that migration is not on this database)', v_missing;
  END IF;
  INSERT INTO private.dev_two_sim_test_state (kind, key, prior)
  SELECT 'flag', f.key, jsonb_build_object('enabled', f.enabled)
    FROM public.feature_flags AS f WHERE f.key = ANY (p_keys)
  ON CONFLICT (kind, key) DO NOTHING;
  -- One statement, so the statement-level flag triggers judge the end state.
  WITH u AS (
    UPDATE public.feature_flags SET enabled = true, updated_at = now()
     WHERE key = ANY (p_keys) AND NOT enabled
    RETURNING key)
  SELECT array_agg(key ORDER BY key) INTO v_on FROM u;
  RETURN coalesce(v_on, '{}');
END $$;

DO $$
DECLARE
  v_a constant uuid := pg_temp.dev_resolve('couple_a_email', current_setting('dev_two_sim.couple_a'));
  v_b constant uuid := pg_temp.dev_resolve('couple_b_email', current_setting('dev_two_sim.couple_b'));
  v_d constant uuid := pg_temp.dev_resolve('dating_email', current_setting('dev_two_sim.dating'));
  v_rel uuid;
  v_n integer;
  v_status text;
BEGIN
  IF v_a = v_b OR v_a = v_d OR v_b = v_d THEN
    RAISE EXCEPTION 'two_sim: the three accounts must be different (couple A %, couple B %, Dating %)', v_a, v_b, v_d;
  END IF;
  SELECT count(*), min(r.id::text)::uuid INTO v_n, v_rel FROM public.relationships AS r
   WHERE r.status = 'active' AND r.chat_archived_at IS NULL
     AND ((r.user_a = v_a AND r.user_b = v_b) OR (r.user_a = v_b AND r.user_b = v_a));
  IF v_n <> 1 THEN
    SELECT string_agg(r.status || CASE WHEN r.chat_archived_at IS NOT NULL THEN ' (chat archived)' ELSE '' END, ', ')
      INTO v_status FROM public.relationships AS r
     WHERE (r.user_a = v_a AND r.user_b = v_b) OR (r.user_a = v_b AND r.user_b = v_a);
    RAISE EXCEPTION 'two_sim: couple A and B share no single active relationship (found: %)', coalesce(v_status, 'none');
  END IF;
  IF public.dating_has_relationship(v_d) IS NOT FALSE THEN
    RAISE EXCEPTION 'two_sim: the Dating test account % is in a relationship; Dating needs an account with none', v_d;
  END IF;
  PERFORM set_config('dev_two_sim.couple_a_id', v_a::text, true);
  PERFORM set_config('dev_two_sim.couple_b_id', v_b::text, true);
  PERFORM set_config('dev_two_sim.dating_id', v_d::text, true);
  PERFORM set_config('dev_two_sim.rel_id', v_rel::text, true);
  PERFORM set_config('dev_two_sim.seed_status', 'not_reached', true);
  RAISE NOTICE 'two_sim: couple A %, couple B %, relationship %, Dating account %', v_a, v_b, v_rel, v_d;
END $$;

-- ---------------------------------------------------------------------
-- Block 1. Dating switches ON (dev_enable_spec2_dating_flags.sql's steps).
-- ---------------------------------------------------------------------
DO $$
DECLARE
  v_on text[];
  v jsonb;
  v_country text;
  v_secret uuid;
  r record;
BEGIN
  IF private.dating_exclusion_key_ready() IS NOT TRUE OR private.dating_field_key_ready() IS NOT TRUE THEN
    RAISE EXCEPTION 'two_sim: Dating keys not ready (exclusion key %, field key %): set dating_exclusion_key and dating_field_key in Vault and seed both fingerprints (deploy checklist 8.3); Dating answers feature_unavailable until then',
      private.dating_exclusion_key_ready(), private.dating_field_key_ready();
  END IF;

  v_on := pg_temp.dev_flags_on(ARRAY['dating_mode_enabled', 'dating_candidate_generation', 'dating_match_messaging',
    'dating_profile_photos', 'dating_same_gender_matching', 'dating_age_assurance', 'dating_traveller_detection',
    'dating_couple_link', 'support_resources_v2', 'flow_signin_v2', 'flow_paths_v2']);
  RAISE NOTICE 'two_sim block 1: Dating flags turned on now: %', v_on;

  -- The introductions config (W5a): only when none is active.
  IF (private.dating_intro_config()).o_version IS NULL THEN
    IF NOT EXISTS (SELECT 1 FROM public.dating_algorithm_configs WHERE version = 'introductions_v2') THEN
      RAISE EXCEPTION 'two_sim: dating_algorithm_configs has no introductions_v2 row (W5a migration missing)';
    END IF;
    FOR r IN SELECT * FROM public.dating_algorithm_configs
              WHERE (state = 'active' AND version <> 'introductions_v2') OR version = 'introductions_v2' LOOP
      PERFORM pg_temp.dev_record('algorithm_config', r.version,
        jsonb_build_object('state', r.state, 'activated_at', r.activated_at, 'retired_at', r.retired_at,
          'product_review_ref', r.product_review_ref, 'clinical_review_ref', r.clinical_review_ref,
          'fairness_review_ref', r.fairness_review_ref, 'safety_review_ref', r.safety_review_ref));
    END LOOP;
    UPDATE public.dating_algorithm_configs SET state = 'retired', retired_at = now()
     WHERE state = 'active' AND version <> 'introductions_v2';
    UPDATE public.dating_algorithm_configs
       SET state = 'active', activated_at = coalesce(activated_at, now()),
           product_review_ref = coalesce(product_review_ref, 'DEV-product'), clinical_review_ref = coalesce(clinical_review_ref, 'DEV-clinical'),
           fairness_review_ref = coalesce(fairness_review_ref, 'DEV-fairness'), safety_review_ref = coalesce(safety_review_ref, 'DEV-safety')
     WHERE version = 'introductions_v2' AND state <> 'active';
    IF (private.dating_intro_config()).o_version IS NULL THEN
      RAISE EXCEPTION 'two_sim: introductions_v2 did not become a usable active config';
    END IF;
    RAISE NOTICE 'two_sim block 1: introductions_v2 activated with DEV- review refs';
  END IF;

  -- The chat's safety config (W6b): only when none is active.
  IF NOT EXISTS (SELECT 1 FROM public.dating_safety_configs WHERE state = 'active') THEN
    SELECT * INTO r FROM public.dating_safety_configs WHERE version = 'dating_chat_v1';
    IF NOT FOUND THEN
      RAISE EXCEPTION 'two_sim: dating_safety_configs has no dating_chat_v1 row (W6b migration missing)';
    END IF;
    PERFORM pg_temp.dev_record('safety_config', r.version,
      jsonb_build_object('state', r.state, 'review_ref', r.review_ref, 'activated_at', r.activated_at));
    UPDATE public.dating_safety_configs
       SET state = 'active', review_ref = coalesce(review_ref, 'DEV-safety'), activated_at = coalesce(activated_at, now())
     WHERE version = 'dating_chat_v1';
    RAISE NOTICE 'two_sim block 1: dating_chat_v1 activated with a DEV- review ref';
  END IF;

  -- The verification mode (W4a): 'fake' only when none is set (an owner's
  -- value is kept). Fake verification needs a debug/profile build.
  IF public.app_setting('age_assurance_mode') IS NULL THEN
    v_secret := vault.create_secret('fake', 'age_assurance_mode', 'dev two-sim test setup 2026-12-15 (undo deletes it)');
    PERFORM pg_temp.dev_record('vault_secret', 'age_assurance_mode', jsonb_build_object('created_id', v_secret));
    RAISE NOTICE 'two_sim block 1: Vault age_assurance_mode created as fake';
  ELSE
    RAISE NOTICE 'two_sim block 1: age_assurance_mode is already %, kept', private.dating_verification_mode();
  END IF;

  -- Ghana and the UK open (only through publish_country_config).
  FOREACH v_country IN ARRAY ARRAY['GH', 'GB'] LOOP
    IF (public.dating_country_config(v_country)).dating_enabled IS NOT TRUE THEN
      PERFORM pg_temp.dev_record('country', v_country, jsonb_build_object('dating_enabled', false));
      v := public.publish_country_config(v_country,
             '{"dating_enabled": true, "published_by": "dev_two_sim_test_setup"}'::jsonb);
      IF (v ->> 'ok')::boolean IS NOT TRUE THEN
        RAISE EXCEPTION 'two_sim: % was not opened for Dating: %', v_country, v;
      END IF;
      RAISE NOTICE 'two_sim block 1: % opened for Dating', v_country;
    END IF;
  END LOOP;

  IF coalesce(public.app_setting('dating_push_key'), '') = '' THEN
    RAISE WARNING 'two_sim block 1: dating_push_key is not set: Dating pushes fail (the in-app chat still works)';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- Block 2. The Dating seed, its introduction and its like.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  c_seed constant uuid := 'de7e5700-5eed-4000-8000-000000000001';
  v_test constant uuid := current_setting('dev_two_sim.dating_id')::uuid;
  v_cfg jsonb;
  t private.dating_gen_person;
  s private.dating_gen_person;
  v_identity text;
  v_age integer;
  v_phone text;
  v_ctx public.dating_session_context;
  v_intro public.dating_introductions;
  v_seed_action text;
  v_match uuid;
  v jsonb;
  v_why text;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.dating_enrollments AS e WHERE e.user_id = v_test AND e.state = 'active') THEN
    RAISE WARNING 'two_sim block 2 WAITING: the Dating test account has no active Dating enrolment yet (state %). Finish Dating setup on Simulator A, then run this script again to create "Test Match (dev)".',
      coalesce((SELECT e.state FROM public.dating_enrollments AS e WHERE e.user_id = v_test), 'none');
    PERFORM set_config('dev_two_sim.seed_status', 'waiting_for_setup', true);
    RETURN;
  END IF;
  IF coalesce(public.dating_candidate_is_current(v_test), false) IS NOT TRUE THEN
    RAISE EXCEPTION 'two_sim: the Dating test account is active but not introducible: eligibility %, profile ready %, age check %, last seen % (open Dating on Simulator A; photos must be approved)',
      public.dating_eligibility(v_test, 'candidate'), public.dating_profile_ready(v_test),
      public.dating_age_gate_holds(v_test), private.dating_last_seen_at(v_test);
  END IF;
  v_cfg := (private.dating_intro_config()).o_config;
  t := private.dating_person(v_test, now(), v_cfg);

  -- The seed, once, shaped to suit the Dating account.
  IF NOT EXISTS (SELECT 1 FROM auth.users WHERE id = c_seed) THEN
    v_identity := (SELECT x FROM unnest(t.seeking) AS x WHERE x IN ('woman', 'man', 'non_binary')
                    ORDER BY array_position(ARRAY['woman', 'man', 'non_binary'], x) LIMIT 1);
    IF v_identity IS NULL OR t.pools IS NULL THEN
      RAISE EXCEPTION 'two_sim: cannot read who the Dating account is and wants to meet (identity %, seeking %)', t.pools, t.seeking;
    END IF;
    v_age := greatest(t.min_age, least(t.max_age, coalesce(t.age, t.min_age)));
    v_phone := CASE t.country WHEN 'GB' THEN '447700900142'   -- Ofcom's drama range
                              WHEN 'GH' THEN '233599990142'
                              ELSE '15555550142' END;          -- NANP 555-01xx
    IF EXISTS (SELECT 1 FROM auth.users AS a WHERE regexp_replace(coalesce(a.phone, ''), '\D', '', 'g') = v_phone)
       OR EXISTS (SELECT 1 FROM public.users AS u WHERE regexp_replace(coalesce(u.phone, ''), '\D', '', 'g') = v_phone) THEN
      RAISE EXCEPTION 'two_sim: the seed phone +% is already used by another account; edit v_phone in Block 2', v_phone;
    END IF;
    PERFORM pg_temp.dev_record('seed', 'user', jsonb_build_object('id', c_seed, 'phone', v_phone));

    INSERT INTO auth.users (id, instance_id, aud, role, phone, phone_confirmed_at, raw_app_meta_data, raw_user_meta_data,
                            created_at, updated_at)
    VALUES (c_seed, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', v_phone, now(),
            '{"provider": "phone", "providers": ["phone"], "dev_seed": true}'::jsonb,
            '{"dev_seed": "two-sim test setup 2026-12-15"}'::jsonb,
            now() - interval '40 days', now());
    INSERT INTO public.users (id, phone, display_name, path, path_chosen_at, created_at, eula_accepted_at, eula_version)
    VALUES (c_seed, '+' || v_phone, 'Test Match (dev)', 'dating', now() - interval '40 days', now() - interval '40 days', now(), '2')
    ON CONFLICT (id) DO UPDATE SET phone = EXCLUDED.phone, display_name = EXCLUDED.display_name, path = 'dating',
      path_chosen_at = EXCLUDED.path_chosen_at, created_at = EXCLUDED.created_at,
      eula_accepted_at = EXCLUDED.eula_accepted_at, eula_version = '2';
    INSERT INTO public.account_birthdates (user_id, birth_date)
    VALUES (c_seed, (current_date - make_interval(years => v_age) - interval '10 days')::date);
    INSERT INTO public.dating_enrollments (user_id, state, opted_in_at, activated_at) VALUES (c_seed, 'active', now(), now());
    INSERT INTO public.dating_profiles (user_id, display_name, profile_state, moderation_state, verification_state,
      verification_method, verified_at, country_code, region_code, side_code, intention, marriage_timeline,
      timeline_visible, not_married_attested_at, attestation_version, children_have, children_want, faith_visible)
    VALUES (c_seed, 'Test Match (dev)', 'active', 'approved', 'verified', NULL, now(), t.country, t.region, t.side,
      t.intention, CASE WHEN t.intention = 'marriage' THEN 'no_set_time' END, true, now(), '2026-10-v1',
      false, coalesce(t.children_want, 'open'), false);
    INSERT INTO public.dating_preferences (user_id, min_age, max_age, region_scope, open_abroad, want_must_match,
      exclude_parents, intention_open)
    VALUES (c_seed, greatest(18, least(99, coalesce(t.age, v_age))), greatest(18, least(99, coalesce(t.age, v_age))),
      'region', '{}', false, false, NULL);
    INSERT INTO public.dating_profile_sensitive (user_id, identity_enc, seeking_enc, faith_enc)
    VALUES (c_seed,
      private.dating_field_encrypt(jsonb_build_object('identity', v_identity, 'pools', jsonb_build_array(v_identity))),
      private.dating_field_encrypt(jsonb_build_object('seeking', to_jsonb(t.pools))),
      CASE WHEN t.importance = 'must_share' AND t.faith IS NOT NULL
           THEN private.dating_field_encrypt(jsonb_build_object('faith', t.faith, 'denomination', NULL, 'importance', NULL)) END);
    INSERT INTO public.dating_prompts (user_id, position, prompt_id, answer, moderation_state) VALUES
      (c_seed, 1, 'perfect_sunday', 'This is a dev test profile. A slow breakfast and a long walk.', 'approved'),
      (c_seed, 2, 'ask_me_about', 'Anything: I am the dev seed for testing matches and chat.', 'approved');
    INSERT INTO public.dating_profile_photos (user_id, storage_key, position, moderation_state, csam_state)
    SELECT c_seed, 'dating-photos/dev-test-match-' || n || '.jpg', n, 'approved', 'clear' FROM generate_series(1, 2) AS n;
    INSERT INTO public.dating_age_verifications (user_id, age_method, age_result, age_vendor, age_decided_at,
      identity_method, identity_result, identity_vendor, identity_decided_at)
    VALUES (c_seed, 'id', 'pass', 'dev_seed', now(), 'liveness_compare', 'pass', 'dev_seed', now());
    INSERT INTO public.dating_consent_events (user_id, idempotency_key, purpose, action, policy_version, occurred_at)
    SELECT c_seed, 'dev-two-sim-consent-' || p, p, 'granted', 'dating-2.0', clock_timestamp()
      FROM unnest(ARRAY['dating_terms', 'dating_opt_in', 'special_category_profile']) AS p;
    RAISE NOTICE 'two_sim block 2: seed "Test Match (dev)" % created (% %, %/%, age %, phone +%)',
      c_seed, v_identity, t.intention, t.country, t.region, v_age, v_phone;
  END IF;

  -- Fresh "last seen" through the app's own writer, at most once a day.
  SELECT * INTO v_ctx FROM public.dating_session_context WHERE user_id = c_seed;
  IF v_ctx.user_id IS NULL OR v_ctx.checked_at < now() - interval '1 day' THEN
    SELECT p.country_code::text INTO v_why FROM public.dating_profiles AS p WHERE p.user_id = c_seed;
    v := public.record_dating_session_context(c_seed, v_why, v_why);
    IF (v ->> 'ok')::boolean IS NOT TRUE OR (v ->> 'dating_allowed_here')::boolean IS NOT TRUE THEN
      RAISE EXCEPTION 'two_sim: the seed''s session context was refused or not allowed: %', v;
    END IF;
  END IF;

  IF coalesce(public.dating_candidate_is_current(c_seed), false) IS NOT TRUE THEN
    RAISE EXCEPTION 'two_sim: the seed is not introducible: eligibility %, profile ready %, age check %, last seen %',
      public.dating_eligibility(c_seed, 'candidate'), public.dating_profile_ready(c_seed),
      public.dating_age_gate_holds(c_seed), private.dating_last_seen_at(c_seed);
  END IF;

  SELECT * INTO v_intro FROM public.dating_introductions WHERE pair_key = public.dating_pair_key(v_test, c_seed);
  IF v_intro.id IS NULL THEN
    -- Every filter, as generation would apply it (cool-off and drop time aside).
    s := private.dating_person(c_seed, now(), v_cfg);
    t := private.dating_person(v_test, now(), v_cfg);
    IF private.dating_admits(t, s, v_cfg) IS NOT TRUE THEN
      RAISE EXCEPTION 'two_sim: the seed fails the hard filters with the Dating account (Dating account: % seeking %, age % in %-%, %/%/% scope %, intention %; seed: % seeking %, age % in %-%, same-gender ok %/%). Run the undo, change the test profile (woman/man in GH or GB is simplest) and run this again.',
        t.pools, t.seeking, t.age, t.min_age, t.max_age, t.country, t.region, t.side, t.scope, t.intention,
        s.pools, s.seeking, s.age, s.min_age, s.max_age, t.same_gender_ok, s.same_gender_ok;
    END IF;
    IF private.dating_pair_safe(v_test, c_seed, t.hmac, s.hmac) IS NOT TRUE THEN
      RAISE EXCEPTION 'two_sim: the pair is not safe to introduce (a block, never-introduce or former-partner record)';
    END IF;
    IF private.dating_pair_new(v_test, c_seed, t.hmac, s.hmac) IS NOT TRUE THEN
      RAISE EXCEPTION 'two_sim: this pair was introduced before and passed (pair marker); run the undo first, which clears it';
    END IF;
    INSERT INTO public.dating_introductions (pair_key, user_low_id, user_high_id, state, algorithm_version,
                                             partition_key, visible_from_low, visible_from_high, expires_at)
    VALUES (public.dating_pair_key(v_test, c_seed), least(v_test, c_seed), greatest(v_test, c_seed), 'presented',
            (private.dating_intro_config()).o_version, t.country, now(), now(),
            now() + make_interval(days => coalesce((v_cfg ->> 'lifetime_days')::int, 7)))
    RETURNING * INTO v_intro;
    PERFORM pg_temp.dev_record('seed', 'introduction', jsonb_build_object('id', v_intro.id));
    RAISE NOTICE 'two_sim block 2: introduction % placed (presented, visible now)', v_intro.id;
  END IF;

  v_seed_action := CASE WHEN v_intro.user_low_id = c_seed THEN v_intro.low_action ELSE v_intro.high_action END;
  IF v_seed_action IS NULL AND v_intro.state IN ('generated', 'presented', 'interested') THEN
    PERFORM pg_temp.dev_as(c_seed);
    v := public.act_on_dating_introduction('dev-two-sim-seed-like-0001', v_intro.id, 'interested');
    PERFORM pg_temp.dev_as_db();
    IF (v ->> 'ok')::boolean IS NOT TRUE THEN
      RAISE EXCEPTION 'two_sim: the seed''s like was refused: %', v;
    END IF;
    RAISE NOTICE 'two_sim block 2: the seed liked the Dating account: %', v;
  ELSIF v_intro.state IN ('passed', 'expired', 'invalidated') THEN
    RAISE WARNING 'two_sim block 2: the introduction is % (no match possible); run the undo, then this script, to start again', v_intro.state;
  END IF;

  -- After the owner's Interested: one hello from the seed.
  SELECT m.id INTO v_match FROM public.dating_matches AS m
   WHERE m.state = 'active' AND m.user_low_id = least(v_test, c_seed) AND m.user_high_id = greatest(v_test, c_seed);
  IF v_match IS NOT NULL THEN
    IF NOT EXISTS (SELECT 1 FROM public.dating_messages AS d WHERE d.match_id = v_match
                    AND d.idempotency_key = 'dev-two-sim-seed-hello-0001') THEN
      PERFORM pg_temp.dev_as(c_seed);
      v := public.send_dating_message('dev-two-sim-seed-hello-0001', v_match,
             'Hi! I am the dev test match. This hello was sent by the setup script.');
      PERFORM pg_temp.dev_as_db();
      IF (v ->> 'ok')::boolean IS NOT TRUE THEN
        RAISE WARNING 'two_sim block 2: the seed''s hello was refused (%); the chat still works from Simulator A', v;
      ELSE
        RAISE NOTICE 'two_sim block 2: the seed sent its hello in match %', v_match;
      END IF;
    END IF;
    PERFORM set_config('dev_two_sim.seed_status', 'matched', true);
  ELSE
    PERFORM set_config('dev_two_sim.seed_status', 'liked_waiting_for_owner', true);
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- Block 3. AI agreement for both partners.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  v_rel constant uuid := current_setting('dev_two_sim.rel_id')::uuid;
  v_user uuid;
  v_granted boolean;
  v_event uuid;
  v_key uuid;
BEGIN
  FOREACH v_user IN ARRAY ARRAY[current_setting('dev_two_sim.couple_a_id')::uuid, current_setting('dev_two_sim.couple_b_id')::uuid] LOOP
    PERFORM pg_temp.dev_as(v_user);
    SELECT caller_granted INTO v_granted FROM public.get_ai_processing_consent_status(v_rel);
    PERFORM pg_temp.dev_as_db();
    IF v_granted IS NOT TRUE THEN
      v_key := md5('dev-two-sim-ai-consent:' || v_user::text || ':' || public.ai_current_consent_policy_version())::uuid;
      PERFORM pg_temp.dev_as(v_user);
      PERFORM public.record_ai_processing_consent(v_rel, 'granted', v_key);
      PERFORM pg_temp.dev_as_db();
      SELECT e.id INTO v_event FROM public.ai_processing_consent_events AS e
       WHERE e.user_id = v_user AND e.idempotency_key = v_key;
      IF v_event IS NULL THEN
        RAISE EXCEPTION 'two_sim: the AI agreement for % was not recorded', v_user;
      END IF;
      PERFORM pg_temp.dev_record('ai_consent_event', v_event::text, jsonb_build_object('user_id', v_user, 'relationship_id', v_rel));
      RAISE NOTICE 'two_sim block 3: AI agreement recorded for %', v_user;
    END IF;
  END LOOP;
END $$;

-- ---------------------------------------------------------------------
-- Block 4. Plan access (Couples covers Ask Attune and Solo's journal AI).
-- ---------------------------------------------------------------------
DO $$
DECLARE
  v_a constant uuid := current_setting('dev_two_sim.couple_a_id')::uuid;
  v_b constant uuid := current_setting('dev_two_sim.couple_b_id')::uuid;
  v_prior public.subscription_entitlements;
BEGIN
  IF NOT public.feature_flag_on('subscriptions_enabled') THEN
    RAISE NOTICE 'two_sim block 4: subscriptions_enabled is off, so every account is treated as Couples; nothing written';
  ELSIF public.premium_tier(v_a) <> 'couples' THEN
    SELECT * INTO v_prior FROM public.subscription_entitlements WHERE user_id = v_a AND entitlement = 'couples';
    PERFORM pg_temp.dev_record('entitlement', v_a::text || ':couples',
      jsonb_build_object('row', CASE WHEN v_prior.user_id IS NULL THEN NULL ELSE to_jsonb(v_prior) END));
    INSERT INTO public.subscription_entitlements AS e (user_id, entitlement, product_id, store, is_sandbox, period_type,
      purchased_at, expires_at, will_renew)
    VALUES (v_a, 'couples', 'dev_two_sim_comp', 'dev_comp', false, 'normal', now(), now() + interval '14 days', false)
    ON CONFLICT (user_id, entitlement) DO UPDATE SET product_id = EXCLUDED.product_id, store = EXCLUDED.store,
      is_sandbox = false, period_type = EXCLUDED.period_type, purchased_at = EXCLUDED.purchased_at,
      expires_at = EXCLUDED.expires_at, grace_expires_at = NULL, will_renew = false, billing_issue_at = NULL, synced_at = now();
    RAISE WARNING 'two_sim block 4: subscriptions_enabled is ON: wrote a 14-day dev_comp Couples entitlement for partner A. A RevenueCat refresh for partner A replaces it; use a RevenueCat promotional grant for anything longer.';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- Block 5. Couple AI switches ON, journal_ai_insights included.
-- journal_ai_insights is W9c-gated (clinician + suicide-prevention
-- reviewer sign-off NOT given). Switched on here only through the
-- sanctioned dev path (dev_enable_spec1_flags.sql does the same under the
-- same guard). It applies to EVERY account on this project. Undo before
-- any real user arrives.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  v_on text[];
BEGIN
  PERFORM private.assert_development_project();
  v_on := pg_temp.dev_flags_on(ARRAY['journal_ai_insights', 'ai_assist_enabled', 'ai_understand_enabled',
    'ai_sessions_private_enabled', 'ai_sessions_shared_enabled', 'ai_sessions_recent_window_enabled',
    'ai_sessions_nearby_enabled', 'ai_together_enabled']);
  RAISE NOTICE 'two_sim block 5: couple AI flags turned on now: %', v_on;
  IF 'journal_ai_insights' = ANY (v_on) THEN
    RAISE WARNING 'two_sim block 5: journal_ai_insights is ON without its W9c sign-off: every account on this project now gets journal AI. Undo before real users.';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- Block 6. Check everything, then the summary.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  v_a constant uuid := current_setting('dev_two_sim.couple_a_id')::uuid;
  v_b constant uuid := current_setting('dev_two_sim.couple_b_id')::uuid;
  v_rel constant uuid := current_setting('dev_two_sim.rel_id')::uuid;
  v_off text[];
  v_both boolean;
BEGIN
  SELECT array_agg(key ORDER BY key) INTO v_off FROM public.feature_flags
   WHERE key = ANY (ARRAY['dating_mode_enabled', 'dating_candidate_generation', 'dating_match_messaging',
     'dating_profile_photos', 'dating_same_gender_matching', 'dating_age_assurance', 'dating_traveller_detection',
     'dating_couple_link', 'support_resources_v2', 'flow_signin_v2', 'flow_paths_v2', 'journal_ai_insights',
     'ai_assist_enabled', 'ai_understand_enabled', 'ai_sessions_private_enabled', 'ai_sessions_shared_enabled',
     'ai_sessions_recent_window_enabled', 'ai_sessions_nearby_enabled', 'ai_together_enabled'])
     AND NOT enabled;
  IF v_off IS NOT NULL THEN
    RAISE EXCEPTION 'two_sim check: still off: %', v_off;
  END IF;
  PERFORM pg_temp.dev_as(v_a);
  SELECT both_granted INTO v_both FROM public.get_ai_processing_consent_status(v_rel);
  PERFORM pg_temp.dev_as_db();
  IF v_both IS NOT TRUE THEN
    RAISE EXCEPTION 'two_sim check: AI agreement does not read both_granted';
  END IF;
  IF NOT (public.premium_allows(v_a, 'couples') AND public.premium_allows(v_b, 'couples')
          AND public.premium_allows(v_a, 'solo') AND public.premium_allows(v_b, 'solo')) THEN
    RAISE EXCEPTION 'two_sim check: plan access missing (tiers %, %)', public.premium_tier(v_a), public.premium_tier(v_b);
  END IF;
  IF current_setting('dev_two_sim.seed_status') IN ('liked_waiting_for_owner', 'matched')
     AND NOT EXISTS (SELECT 1 FROM public.dating_introductions AS i
                      WHERE i.pair_key = public.dating_pair_key(current_setting('dev_two_sim.dating_id')::uuid,
                                                                'de7e5700-5eed-4000-8000-000000000001')
                        AND i.state IN ('interested', 'matched')) THEN
    RAISE EXCEPTION 'two_sim check: the seed''s introduction is not interested/matched';
  END IF;
END $$;

SELECT item, state FROM (VALUES
  (1, 'environment', private.attune_environment()),
  (2, 'Dating flags on', (SELECT count(*) FILTER (WHERE enabled) || '/' || count(*) FROM public.feature_flags
     WHERE key IN ('dating_mode_enabled', 'dating_candidate_generation', 'dating_match_messaging', 'dating_profile_photos',
       'dating_same_gender_matching', 'dating_age_assurance', 'dating_traveller_detection', 'dating_couple_link',
       'support_resources_v2', 'flow_signin_v2', 'flow_paths_v2'))),
  (3, 'couple AI flags on', (SELECT count(*) FILTER (WHERE enabled) || '/' || count(*) FROM public.feature_flags
     WHERE key IN ('journal_ai_insights', 'ai_assist_enabled', 'ai_understand_enabled', 'ai_sessions_private_enabled',
       'ai_sessions_shared_enabled', 'ai_sessions_recent_window_enabled', 'ai_sessions_nearby_enabled', 'ai_together_enabled'))),
  (4, 'verification mode', private.dating_verification_mode()),
  (5, 'Dating open countries', (private.dating_open_countries())::text),
  (6, 'Dating seed', current_setting('dev_two_sim.seed_status')),
  (7, 'plan tier A / B', public.premium_tier(current_setting('dev_two_sim.couple_a_id')::uuid) || ' / '
                         || public.premium_tier(current_setting('dev_two_sim.couple_b_id')::uuid)),
  (8, 'recorded changes (for undo)', (SELECT count(*)::text FROM private.dev_two_sim_test_state))
) AS v(n, item, state) ORDER BY n;

COMMIT;
