-- supabase/tests/subscription_trial_uses_contracts.sql
-- Subscriptions phase 4: during the couple's free month the server notes
-- which premium features were used (names only, for the reminders). Only a
-- trial with no paid cover is noted; flag off notes nothing; noting never
-- breaks the thing being started.
BEGIN;
INSERT INTO public.feature_flags (key, enabled) VALUES ('subscriptions_enabled', true), ('subscriptions_accept_sandbox', false)
ON CONFLICT (key) DO UPDATE SET enabled = EXCLUDED.enabled;
INSERT INTO auth.users (id) VALUES
  ('5b410000-0000-0000-0000-0000000000a1'), ('5b410000-0000-0000-0000-0000000000b2')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name) VALUES
  ('5b410000-0000-0000-0000-0000000000a1', '+15554410001', 'A'),
  ('5b410000-0000-0000-0000-0000000000b2', '+15554410002', 'B')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships (id, user_a, user_b, status)
VALUES ('5b410000-0000-0000-0000-00000000aaaa', '5b410000-0000-0000-0000-0000000000a1',
        '5b410000-0000-0000-0000-0000000000b2', 'active');
-- The trial, set explicitly (the link trigger may or may not have made it).
INSERT INTO public.relationship_trials (relationship_id, started_at, ends_at)
VALUES ('5b410000-0000-0000-0000-00000000aaaa', now() - interval '3 days', now() + interval '27 days')
ON CONFLICT (relationship_id) DO UPDATE SET started_at = EXCLUDED.started_at, ends_at = EXCLUDED.ends_at;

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
GRANT EXECUTE ON FUNCTION pg_temp.as_user(uuid, text) TO authenticated;
CREATE FUNCTION pg_temp.ok(p_name text, p_got text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF p_got <> 'ok' THEN RAISE EXCEPTION 'CONTRACT VIOLATED: % (refused: %)', p_name, p_got; END IF;
END $$;
CREATE FUNCTION pg_temp.uses(p_user uuid, p_feature text) RETURNS integer LANGUAGE sql AS $$
  SELECT count(*)::integer FROM public.subscription_trial_uses
  WHERE relationship_id = '5b410000-0000-0000-0000-00000000aaaa' AND user_id = p_user AND feature = p_feature;
$$;

DO $$
DECLARE
  A   constant uuid := '5b410000-0000-0000-0000-0000000000a1';
  B   constant uuid := '5b410000-0000-0000-0000-0000000000b2';
  REL constant text := '5b410000-0000-0000-0000-00000000aaaa';
  v_cat   uuid;
  v_notes uuid;
BEGIN
  -- uses_recorded_in_trial: a Spicy game started by A.
  PERFORM pg_temp.ok('spicy start in trial', pg_temp.as_user(A, format(
    'INSERT INTO public.game_sessions (relationship_id, initiator_id, game_type, tone, total_rounds, current_round) VALUES (%L, %L, ''truth_or_dare'', ''spicy'', 10, 1)', REL, A)));
  IF pg_temp.uses(A, 'game_tones') <> 1 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: uses_recorded_in_trial'; END IF;
  -- A second start keeps one row (first use only).
  DELETE FROM public.game_sessions WHERE relationship_id = REL::uuid;
  PERFORM pg_temp.ok('second spicy start', pg_temp.as_user(A, format(
    'INSERT INTO public.game_sessions (relationship_id, initiator_id, game_type, tone, total_rounds, current_round) VALUES (%L, %L, ''truth_or_dare'', ''intimate'', 10, 1)', REL, A)));
  IF pg_temp.uses(A, 'game_tones') <> 1 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: uses_one_row_per_feature'; END IF;
  -- A light tone is not premium: nothing noted for B.
  DELETE FROM public.game_sessions WHERE relationship_id = REL::uuid;
  PERFORM pg_temp.ok('playful start', pg_temp.as_user(B, format(
    'INSERT INTO public.game_sessions (relationship_id, initiator_id, game_type, tone, total_rounds, current_round) VALUES (%L, %L, ''truth_or_dare'', ''playful'', 10, 1)', REL, B)));
  IF pg_temp.uses(B, 'game_tones') <> 0 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: light_tone_not_noted'; END IF;

  -- journey_use_recorded
  PERFORM pg_temp.ok('journey start', pg_temp.as_user(B, format(
    'INSERT INTO public.thirty_six_question_journeys (relationship_id) VALUES (%L)', REL)));
  IF pg_temp.uses(B, 'thirty_six') <> 1 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: journey_use_recorded'; END IF;

  -- template_use_recorded_notes_exempt
  PERFORM set_config('request.jwt.claim.sub', A::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', A, 'role', 'authenticated')::text, true);
  PERFORM public.planning_v2_ensure_starters(REL::uuid);
  PERFORM set_config('request.jwt.claim.sub', '', true);
  PERFORM set_config('request.jwt.claims', '', true);
  SELECT id INTO v_cat FROM public.planning_categories WHERE relationship_id = REL::uuid AND seed_key = 'trips';
  SELECT id INTO v_notes FROM public.planning_categories WHERE relationship_id = REL::uuid AND seed_key = 'notes';
  PERFORM pg_temp.ok('note from template', pg_temp.as_user(B, format(
    'SELECT public.create_planning_entry(%L, %L, ''Note'', true, ''GBP'')', gen_random_uuid(), v_notes)));
  IF pg_temp.uses(B, 'planning_templates') <> 0 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: notes_template_not_noted'; END IF;
  PERFORM pg_temp.ok('blank plan', pg_temp.as_user(B, format(
    'SELECT public.create_planning_entry(%L, %L, ''Blank'', false, ''GBP'')', gen_random_uuid(), v_cat)));
  IF pg_temp.uses(B, 'planning_templates') <> 0 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: blank_plan_not_noted'; END IF;
  PERFORM pg_temp.ok('trip from template', pg_temp.as_user(B, format(
    'SELECT public.create_planning_entry(%L, %L, ''Lisbon'', true, ''GBP'')', gen_random_uuid(), v_cat)));
  IF pg_temp.uses(B, 'planning_templates') <> 1 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: template_use_recorded'; END IF;
  PERFORM pg_temp.ok('gallery category', pg_temp.as_user(A, format(
    'SELECT public.create_planning_category_from_gallery(%L, %L, %L)',
    gen_random_uuid(), REL, (SELECT key FROM public.planning_gallery_templates ORDER BY rank LIMIT 1))));
  IF pg_temp.uses(A, 'planning_templates') <> 1 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: gallery_use_recorded'; END IF;

  -- client_note_allowlist
  PERFORM pg_temp.ok('client pulse_history', pg_temp.as_user(A, 'SELECT public.note_my_trial_use(''pulse_history'')'));
  PERFORM pg_temp.ok('client insights', pg_temp.as_user(A, 'SELECT public.note_my_trial_use(''insights'')'));
  PERFORM pg_temp.ok('client ask_attune ignored', pg_temp.as_user(A, 'SELECT public.note_my_trial_use(''ask_attune'')'));
  IF pg_temp.uses(A, 'pulse_history') <> 1 OR pg_temp.uses(A, 'insights') <> 1 OR pg_temp.uses(A, 'ask_attune') <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: client_note_allowlist';
  END IF;
  -- The internal noter and the noting check are not callable by clients.
  IF pg_temp.as_user(A, format('SELECT public.note_trial_use(%L, ''ai_sessions'')', A)) = 'ok' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: note_trial_use_client_callable';
  END IF;
  IF pg_temp.as_user(A, format('SELECT public.premium_allows_noting(%L, ''couples'', ''ai_sessions'')', A)) = 'ok' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: premium_allows_noting_client_callable';
  END IF;

  -- allows_noting_matches_allows (in trial: couples), and it notes.
  IF public.premium_allows_noting(A, 'couples', 'ai_sessions') IS DISTINCT FROM public.premium_allows(A, 'couples') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: allows_noting_matches_allows (trial)';
  END IF;
  IF pg_temp.uses(A, 'ai_sessions') <> 1 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: allows_noting_records'; END IF;

  -- The private-session key is accepted (own use, review C1).
  PERFORM public.note_trial_use(A, 'ai_sessions_private');
  IF pg_temp.uses(A, 'ai_sessions_private') <> 1 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: private session noted'; END IF;

  -- note_never_raises: an unknown feature is a warning, no row, no error.
  PERFORM public.note_trial_use(A, 'not_a_feature');
  IF EXISTS (SELECT 1 FROM public.subscription_trial_uses WHERE feature = 'not_a_feature') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: note_never_raises';
  END IF;

  -- uses_not_recorded_when_paid: a Couples plan covers the couple.
  INSERT INTO public.subscription_entitlements (user_id, entitlement, product_id, store, is_sandbox, purchased_at, expires_at)
  VALUES (B, 'couples', 'attune_couples_annual', 'APP_STORE', false, now() - interval '1 day', now() + interval '1 year');
  PERFORM public.note_trial_use(A, 'ask_attune');
  IF pg_temp.uses(A, 'ask_attune') <> 0 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: uses_not_recorded_when_paid'; END IF;
  DELETE FROM public.subscription_entitlements WHERE user_id = B;

  -- No trial (ended): nothing noted; allows_noting still answers like allows.
  UPDATE public.relationship_trials SET ends_at = now() - interval '1 minute' WHERE relationship_id = REL::uuid;
  PERFORM public.note_trial_use(A, 'ai_ideas');
  IF pg_temp.uses(A, 'ai_ideas') <> 0 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: no_trial_not_noted'; END IF;
  IF public.premium_allows_noting(A, 'couples', 'ai_ideas') IS DISTINCT FROM public.premium_allows(A, 'couples') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: allows_noting_matches_allows (none)';
  END IF;
  UPDATE public.relationship_trials SET ends_at = now() + interval '27 days' WHERE relationship_id = REL::uuid;

  -- uses_not_recorded_flag_off
  UPDATE public.feature_flags SET enabled = false WHERE key = 'subscriptions_enabled';
  PERFORM public.note_trial_use(A, 'ai_ideas');
  PERFORM pg_temp.ok('client note flag off', pg_temp.as_user(B, 'SELECT public.note_my_trial_use(''pulse_history'')'));
  IF pg_temp.uses(A, 'ai_ideas') <> 0 OR pg_temp.uses(B, 'pulse_history') <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: uses_not_recorded_flag_off';
  END IF;
END $$;
DO $$ BEGIN RAISE NOTICE 'subscription_trial_uses_contracts: all held'; END $$;
ROLLBACK;
