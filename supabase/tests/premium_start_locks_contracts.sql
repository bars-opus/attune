-- supabase/tests/premium_start_locks_contracts.sql
-- Subscriptions phase 3: starting a premium thing needs Couples; continuing,
-- accepting and finishing never do; the service role is never locked; with
-- the flag off nothing is locked.
BEGIN;
INSERT INTO auth.users (id) VALUES
  ('5b310000-0000-0000-0000-0000000000a1'), ('5b310000-0000-0000-0000-0000000000b2')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name) VALUES
  ('5b310000-0000-0000-0000-0000000000a1', '+15553310001', 'A'),
  ('5b310000-0000-0000-0000-0000000000b2', '+15553310002', 'B')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships (id, user_a, user_b, status)
VALUES ('5b310000-0000-0000-0000-00000000aaaa', '5b310000-0000-0000-0000-0000000000a1',
        '5b310000-0000-0000-0000-0000000000b2', 'active');
INSERT INTO public.feature_flags (key, enabled) VALUES ('subscriptions_enabled', true), ('subscriptions_accept_sandbox', false)
ON CONFLICT (key) DO UPDATE SET enabled = EXCLUDED.enabled;

-- Runs p_sql as p_user (authenticated); returns 'ok' or the error message.
CREATE FUNCTION pg_temp.as_user(p_user uuid, p_sql text) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v text := 'ok';
BEGIN
  PERFORM set_config('request.jwt.claim.sub', p_user::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
  EXECUTE 'SET LOCAL ROLE authenticated';
  BEGIN
    EXECUTE p_sql;
  EXCEPTION WHEN OTHERS THEN v := SQLERRM;
  END;
  EXECUTE 'RESET ROLE';
  PERFORM set_config('request.jwt.claim.sub', '', true);
  PERFORM set_config('request.jwt.claims', '', true);
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.expect(p_name text, p_got text, p_ok boolean) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF p_ok AND p_got <> 'ok' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % (refused: %)', p_name, p_got;
  ELSIF NOT p_ok AND p_got NOT LIKE '%subscriptions:premium_required:couples%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % (got: %)', p_name, p_got;
  END IF;
END $$;
GRANT EXECUTE ON FUNCTION pg_temp.as_user(uuid, text) TO authenticated;
-- As as_user, but under the owner role: for a write the phone can no
-- longer make directly (a Truth or Dare session, 20270113100100) whose
-- premium lock, keyed on auth.uid(), must still hold for the server's own
-- writes on the caller's behalf.
CREATE FUNCTION pg_temp.as_sub(p_user uuid, p_sql text) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v text := 'ok';
BEGIN
  PERFORM set_config('request.jwt.claim.sub', p_user::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
  BEGIN
    EXECUTE p_sql;
  EXCEPTION WHEN OTHERS THEN v := SQLERRM;
  END;
  PERFORM set_config('request.jwt.claim.sub', '', true);
  PERFORM set_config('request.jwt.claims', '', true);
  RETURN v;
END $$;

DO $$
DECLARE
  A   constant uuid := '5b310000-0000-0000-0000-0000000000a1';
  B   constant uuid := '5b310000-0000-0000-0000-0000000000b2';
  REL constant text := '5b310000-0000-0000-0000-00000000aaaa';
  v_journey uuid := gen_random_uuid();
  v_tot     jsonb;
  v_cat     uuid;
  v_notes   uuid;
  v_dn      uuid;
  v_idea    uuid;
BEGIN
  -- tod_spicy_refused_without_couples / tod_playful_allowed (direct insert)
  PERFORM pg_temp.expect('tod_spicy_refused_without_couples', pg_temp.as_user(A, format(
    'INSERT INTO public.game_sessions (relationship_id, initiator_id, game_type, tone, total_rounds, current_round) VALUES (%L, %L, ''truth_or_dare'', ''spicy'', 10, 1)', REL, A)), false);
  PERFORM pg_temp.expect('tod_intimate_refused', pg_temp.as_user(A, format(
    'INSERT INTO public.game_sessions (relationship_id, initiator_id, game_type, tone, total_rounds, current_round) VALUES (%L, %L, ''truth_or_dare'', ''intimate'', 10, 1)', REL, A)), false);
  PERFORM pg_temp.expect('tod_playful_allowed', pg_temp.as_user(A, format(
    'INSERT INTO public.game_sessions (relationship_id, initiator_id, game_type, tone, total_rounds, current_round) VALUES (%L, %L, ''truth_or_dare'', ''playful'', 10, 1)', REL, A)), true);

  -- tot_intimate_refused / tot_connecting_allowed (through the start RPC)
  PERFORM pg_temp.expect('tot_intimate_refused', pg_temp.as_user(A, format(
    'SELECT public.create_this_or_that_session(%L, ''intimate'', %L)', REL, gen_random_uuid())), false);
  PERFORM pg_temp.expect('tot_spicy_refused', pg_temp.as_user(A, format(
    'SELECT public.create_this_or_that_session(%L, ''spicy'', %L)', REL, gen_random_uuid())), false);
  PERFORM pg_temp.expect('tot_connecting_allowed', pg_temp.as_user(A, format(
    'SELECT public.create_this_or_that_session(%L, ''connecting'', %L)', REL, gen_random_uuid())), true);

  -- journey_insert_refused
  PERFORM pg_temp.expect('journey_insert_refused', pg_temp.as_user(A, format(
    'INSERT INTO public.thirty_six_question_journeys (relationship_id) VALUES (%L)', REL)), false);

  -- service_role_unaffected: the server (no caller) starts anything.
  DELETE FROM public.game_sessions WHERE relationship_id = REL::uuid;
  INSERT INTO public.thirty_six_question_journeys (id, relationship_id) VALUES (v_journey, REL::uuid);
  INSERT INTO public.game_sessions (relationship_id, initiator_id, game_type, tone)
  VALUES (REL::uuid, A, 'truth_or_dare', 'intimate');

  -- journey_continues_after_lapse: a chapter of a journey that exists starts.
  PERFORM pg_temp.expect('journey_continues_after_lapse', pg_temp.as_user(A, format(
    'INSERT INTO public.game_sessions (relationship_id, initiator_id, game_type, journey_id, chapter) VALUES (%L, %L, ''36_questions'', %L, 2)',
    REL, A, v_journey)), true);

  DELETE FROM public.game_sessions WHERE relationship_id = REL::uuid;
  -- accept_allowed_without_premium: B accepts an intimate This or That A
  -- started while A had Couples.
  INSERT INTO public.subscription_entitlements (user_id, entitlement, product_id, store, is_sandbox, purchased_at, expires_at)
  VALUES (A, 'couples', 'attune_couples_annual', 'APP_STORE', false, now() - interval '1 day', now() + interval '1 year');
  PERFORM set_config('request.jwt.claim.sub', A::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', A, 'role', 'authenticated')::text, true);
  v_tot := public.create_this_or_that_session(REL::uuid, 'intimate', gen_random_uuid()::text);
  DELETE FROM public.subscription_entitlements WHERE user_id = A;
  PERFORM pg_temp.expect('accept_allowed_without_premium', pg_temp.as_user(B, format(
    'SELECT public.accept_this_or_that_session(%L, true, NULL)', coalesce(v_tot ->> 'session_id', v_tot ->> 'id'))), true);

  -- Planning: template refused, blank allowed, notes and the gallery.
  PERFORM set_config('request.jwt.claim.sub', A::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', A, 'role', 'authenticated')::text, true);
  PERFORM public.planning_v2_ensure_starters(REL::uuid);
  SELECT id INTO v_cat FROM public.planning_categories WHERE relationship_id = REL::uuid AND seed_key = 'trips';
  SELECT id INTO v_notes FROM public.planning_categories WHERE relationship_id = REL::uuid AND seed_key = 'notes';
  PERFORM pg_temp.expect('template_refused', pg_temp.as_user(A, format(
    'SELECT public.create_planning_entry(%L, %L, ''Lisbon'', true, ''GBP'')', gen_random_uuid(), v_cat)), false);
  PERFORM pg_temp.expect('blank_plan_allowed', pg_temp.as_user(A, format(
    'SELECT public.create_planning_entry(%L, %L, ''Lisbon'', false, ''GBP'')', gen_random_uuid(), v_cat)), true);
  PERFORM pg_temp.expect('new_note_allowed', pg_temp.as_user(A, format(
    'SELECT public.create_planning_entry(%L, %L, ''Note'', true, ''GBP'')', gen_random_uuid(), v_notes)), true);
  PERFORM pg_temp.expect('gallery_refused', pg_temp.as_user(A, format(
    'SELECT public.create_planning_category_from_gallery(%L, %L, %L)',
    gen_random_uuid(), REL, (SELECT key FROM public.planning_gallery_templates ORDER BY rank LIMIT 1))), false);
  -- setup_completes_without_premium: couples journal setup makes plans from
  -- templates (trip) and a gallery category (moving); onboarding is free.
  PERFORM pg_temp.expect('setup_completes_without_premium', pg_temp.as_user(A, format(
    'SELECT public.complete_planning_setup(%L, ''{}''::jsonb, ARRAY[''trip'', ''moving''], ''GBP'')', REL)), true);
  IF NOT EXISTS (SELECT 1 FROM public.planning_categories WHERE relationship_id = REL::uuid AND gallery_key = 'moving_house') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: setup made no moving category';
  END IF;

  -- tone_update_refused / journey_reopen_refused: an UPDATE is not a way
  -- around the start locks; the intimate -> spicy fallback stays open.
  DELETE FROM public.game_sessions WHERE relationship_id = REL::uuid;
  PERFORM set_config('request.jwt.claim.sub', '', true);
  PERFORM set_config('request.jwt.claims', '', true);
  INSERT INTO public.game_sessions (id, relationship_id, initiator_id, game_type, tone)
  VALUES ('5b310000-0000-0000-0000-0000000000c1', REL::uuid, A, 'truth_or_dare', 'playful');
  PERFORM pg_temp.expect('tone_update_refused', pg_temp.as_sub(A,
    'UPDATE public.game_sessions SET tone = ''spicy'' WHERE id = ''5b310000-0000-0000-0000-0000000000c1'''), false);
  UPDATE public.game_sessions SET tone = 'intimate' WHERE id = '5b310000-0000-0000-0000-0000000000c1';
  PERFORM pg_temp.expect('intimate_to_spicy_fallback_allowed', pg_temp.as_sub(A,
    'UPDATE public.game_sessions SET tone = ''spicy'' WHERE id = ''5b310000-0000-0000-0000-0000000000c1'''), true);
  DELETE FROM public.game_sessions WHERE relationship_id = REL::uuid;
  UPDATE public.thirty_six_question_journeys SET status = 'completed' WHERE id = v_journey;
  PERFORM pg_temp.expect('journey_reopen_refused', pg_temp.as_user(A, format(
    'UPDATE public.thirty_six_question_journeys SET status = ''in_progress'' WHERE id = %L', v_journey)), false);
  PERFORM set_config('request.jwt.claim.sub', A::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', A, 'role', 'authenticated')::text, true);


  -- date_idea_plan_allowed: turning a date idea into a plan copies the Date
  -- nights template inside plan_planning_date_idea; that flow stays free.
  PERFORM set_config('request.jwt.claim.sub', A::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', A, 'role', 'authenticated')::text, true);
  SELECT id INTO v_dn FROM public.planning_categories WHERE relationship_id = REL::uuid AND seed_key = 'date_nights';
  v_idea := (public.get_planning_date_nights(v_dn) ->> 'ideas_block_id')::uuid;
  v_idea := (SELECT id FROM public.planning_block_items WHERE block_id = v_idea ORDER BY sort_key LIMIT 1);
  IF v_idea IS NULL THEN RAISE EXCEPTION 'fixture: no date idea'; END IF;
  PERFORM pg_temp.expect('date_idea_plan_allowed', pg_temp.as_user(A, format(
    'SELECT public.plan_planning_date_idea(%L, %L, NULL, ''GBP'')', gen_random_uuid(), v_idea)), true);
  PERFORM pg_temp.expect('date_nights_template_refused', pg_temp.as_user(A, format(
    'SELECT public.create_planning_entry(%L, %L, ''Picnic'', true, ''GBP'')', gen_random_uuid(), v_dn)), false);

  -- invite_journey_refused: a chat invite to 36 Questions starts a journey.
  DELETE FROM public.game_sessions WHERE relationship_id = REL::uuid;
  DELETE FROM public.thirty_six_question_journeys WHERE relationship_id = REL::uuid;
  PERFORM pg_temp.expect('invite_journey_refused', pg_temp.as_user(A, format(
    'DO $x$ BEGIN IF NOT public.game_invite_create(%L, ''36_questions'', %L, ''connecting'') ? ''session_id'' THEN RAISE EXCEPTION ''no session''; END IF; END $x$',
    REL, gen_random_uuid())), false);
  PERFORM pg_temp.expect('invite_tod_intimate_refused', pg_temp.as_user(A, format(
    'DO $x$ BEGIN IF NOT public.game_invite_create(%L, ''truth_or_dare'', %L, ''intimate'') ? ''session_id'' THEN RAISE EXCEPTION ''no session''; END IF; END $x$',
    REL, gen_random_uuid())), false);
  PERFORM pg_temp.expect('invite_tod_playful_allowed', pg_temp.as_user(A, format(
    'DO $x$ BEGIN IF NOT public.game_invite_create(%L, ''truth_or_dare'', %L, ''playful'') ? ''session_id'' THEN RAISE EXCEPTION ''no session''; END IF; END $x$',
    REL, gen_random_uuid())), true);

  -- flag_off_all_allowed
  DELETE FROM public.game_sessions WHERE relationship_id = REL::uuid;
  DELETE FROM public.thirty_six_question_journeys WHERE relationship_id = REL::uuid;
  UPDATE public.feature_flags SET enabled = false WHERE key = 'subscriptions_enabled';
  PERFORM pg_temp.expect('flag_off tod', pg_temp.as_user(A, format(
    'INSERT INTO public.game_sessions (relationship_id, initiator_id, game_type, tone, total_rounds, current_round) VALUES (%L, %L, ''truth_or_dare'', ''spicy'', 10, 1)', REL, A)), true);
  PERFORM pg_temp.expect('flag_off journey', pg_temp.as_user(A, format(
    'INSERT INTO public.thirty_six_question_journeys (relationship_id) VALUES (%L)', REL)), true);
  PERFORM pg_temp.expect('flag_off template', pg_temp.as_user(A, format(
    'SELECT public.create_planning_entry(%L, %L, ''Porto'', true, ''GBP'')', gen_random_uuid(), v_cat)), true);
END $$;
DO $$ BEGIN RAISE NOTICE 'premium_start_locks_contracts: all held'; END $$;
ROLLBACK;
