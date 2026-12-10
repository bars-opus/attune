-- supabase/tests/subscription_notes_contracts.sql
-- Subscriptions phase 4 (design §6): quiet in-app notes in
-- my_subscription_state.notes. The free month's stage, a lapsed plan, and,
-- stored when it happens, a Couples cover ending with the relationship
-- (ending, unlinking or the payer deleting their account). Dismissible;
-- empty with the flag off; the Phase 2 keys unchanged.
BEGIN;
INSERT INTO public.feature_flags (key, enabled) VALUES ('subscriptions_enabled', true), ('subscriptions_accept_sandbox', false)
ON CONFLICT (key) DO UPDATE SET enabled = EXCLUDED.enabled;
INSERT INTO auth.users (id) VALUES
  ('5b430000-0000-0000-0000-0000000000a1'), ('5b430000-0000-0000-0000-0000000000b2'),
  ('5b430000-0000-0000-0000-0000000000c3'), ('5b430000-0000-0000-0000-0000000000d4')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name, timezone) VALUES
  ('5b430000-0000-0000-0000-0000000000a1', '+15554430001', 'Ama', 'UTC'),
  ('5b430000-0000-0000-0000-0000000000b2', '+15554430002', 'Kofi', 'UTC'),
  ('5b430000-0000-0000-0000-0000000000c3', '+15554430003', 'C', 'UTC'),
  ('5b430000-0000-0000-0000-0000000000d4', '+15554430004', 'D', 'UTC')
ON CONFLICT (id) DO UPDATE SET timezone = EXCLUDED.timezone;
INSERT INTO public.relationships (id, user_a, user_b, status) VALUES
  ('5b430000-0000-0000-0000-00000000aaaa', '5b430000-0000-0000-0000-0000000000a1', '5b430000-0000-0000-0000-0000000000b2', 'active'),
  ('5b430000-0000-0000-0000-00000000cccc', '5b430000-0000-0000-0000-0000000000c3', '5b430000-0000-0000-0000-0000000000d4', 'active');
DELETE FROM public.relationship_trials WHERE relationship_id IN
  ('5b430000-0000-0000-0000-00000000aaaa', '5b430000-0000-0000-0000-00000000cccc');

CREATE FUNCTION pg_temp.state_of(p_user uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM set_config('request.jwt.claim.sub', p_user::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
  v := public.my_subscription_state();
  PERFORM set_config('request.jwt.claim.sub', '', true);
  PERFORM set_config('request.jwt.claims', '', true);
  RETURN v;
END $$;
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
CREATE FUNCTION pg_temp.kinds(p_state jsonb) RETURNS text[] LANGUAGE sql AS $$
  SELECT coalesce(array_agg(n->>'kind' ORDER BY ord), '{}')
  FROM jsonb_array_elements(p_state->'notes') WITH ORDINALITY AS x(n, ord);
$$;

DO $$
DECLARE
  A    constant uuid := '5b430000-0000-0000-0000-0000000000a1';
  B    constant uuid := '5b430000-0000-0000-0000-0000000000b2';
  C    constant uuid := '5b430000-0000-0000-0000-0000000000c3';
  D    constant uuid := '5b430000-0000-0000-0000-0000000000d4';
  REL  constant uuid := '5b430000-0000-0000-0000-00000000aaaa';
  REL2 constant uuid := '5b430000-0000-0000-0000-00000000cccc';
  v    jsonb;
  v_note jsonb;
  v_key text;
BEGIN
  -- No trial, no plan: no notes.
  v := pg_temp.state_of(A);
  IF v->'notes' IS DISTINCT FROM '[]'::jsonb THEN RAISE EXCEPTION 'CONTRACT VIOLATED: no notes by default (%)', v->'notes'; END IF;
  -- state_keys_unchanged: every Phase 2 key is still there.
  IF NOT (v ?& ARRAY['enabled', 'relationship_id', 'coverer_name', 'tier', 'source', 'covered_by_partner',
                     'trial_ends_at', 'relationship_paused', 'redundant', 'upgrade_offer', 'mine']) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: state_keys_unchanged (%)', v;
  END IF;

  -- state_notes_trial_stage: day 26 of the free month.
  INSERT INTO public.relationship_trials (relationship_id, started_at, ends_at)
  VALUES (REL, now() - interval '25 days', now() + interval '5 days');
  v := pg_temp.state_of(A);
  v_note := v->'notes'->0;
  IF pg_temp.kinds(v) <> ARRAY['trial_d25']
     OR v_note->>'key' <> 'trial:' || REL || ':d25'
     OR v_note->>'body' <> public.trial_note_body(REL, A, 'd25', false)
     OR v_note->>'action' <> 'plans' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: state_notes_trial_stage (%)', v->'notes';
  END IF;
  -- dismiss_hides_note: Ama dismisses; Kofi still sees his.
  PERFORM pg_temp.as_user(A, format('SELECT public.dismiss_plan_note(%L)', v_note->>'key'));
  IF pg_temp.kinds(pg_temp.state_of(A)) <> '{}'::text[] THEN RAISE EXCEPTION 'CONTRACT VIOLATED: dismiss_hides_note'; END IF;
  IF pg_temp.kinds(pg_temp.state_of(B)) <> ARRAY['trial_d25'] THEN RAISE EXCEPTION 'CONTRACT VIOLATED: dismiss is per person'; END IF;
  -- A new stage is a new note.
  UPDATE public.relationship_trials SET ends_at = now() + interval '6 hours' WHERE relationship_id = REL;
  IF pg_temp.kinds(pg_temp.state_of(A)) <> ARRAY['trial_last'] THEN RAISE EXCEPTION 'CONTRACT VIOLATED: last stage is a new note'; END IF;
  UPDATE public.relationship_trials SET started_at = now() - interval '35 days', ends_at = now() - interval '5 days' WHERE relationship_id = REL;
  IF pg_temp.kinds(pg_temp.state_of(A)) <> ARRAY['trial_ended'] THEN RAISE EXCEPTION 'CONTRACT VIOLATED: ended note'; END IF;
  DELETE FROM public.relationship_trials WHERE relationship_id = REL;

  -- state_notes_plan_ended_window: Ama's Solo lapsed 29 days ago.
  INSERT INTO public.subscription_entitlements (user_id, entitlement, product_id, store, is_sandbox, purchased_at, expires_at, will_renew)
  VALUES (A, 'solo', 'attune_solo_monthly', 'APP_STORE', false, now() - interval '90 days', now() - interval '29 days', false);
  v := pg_temp.state_of(A);
  v_note := v->'notes'->0;
  IF pg_temp.kinds(v) <> ARRAY['plan_ended'] OR v_note->>'action' <> 'plans'
     OR v_note->>'body' <> 'Your Solo plan ended on ' || to_char((now() - interval '29 days') AT TIME ZONE 'UTC', 'FMDay, FMMonth FMDD, YYYY') || '. Everything you made stays.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: state_notes_plan_ended_window (%)', v->'notes';
  END IF;
  UPDATE public.subscription_entitlements SET expires_at = now() - interval '31 days' WHERE user_id = A;
  IF pg_temp.kinds(pg_temp.state_of(A)) <> '{}'::text[] THEN RAISE EXCEPTION 'CONTRACT VIOLATED: plan_ended after 30 days'; END IF;
  UPDATE public.subscription_entitlements SET expires_at = now() + interval '5 days' WHERE user_id = A;
  IF pg_temp.kinds(pg_temp.state_of(A)) <> '{}'::text[] THEN RAISE EXCEPTION 'CONTRACT VIOLATED: active plan has no ended note'; END IF;
  DELETE FROM public.subscription_entitlements WHERE user_id = A;

  -- end_without_cover_no_note: a trial-only couple ends.
  INSERT INTO public.relationship_trials (relationship_id, started_at, ends_at) VALUES (REL2, now() - interval '2 days', now() + interval '28 days');
  PERFORM public.relationship_end_internal(REL2, C);
  IF EXISTS (SELECT 1 FROM public.subscription_notes WHERE user_id IN (C, D)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: end_without_cover_no_note';
  END IF;

  -- end_notes_partner_and_payer: Kofi's Couples plan covers them; Ama ends it.
  INSERT INTO public.subscription_entitlements (user_id, entitlement, product_id, store, is_sandbox, purchased_at, expires_at)
  VALUES (B, 'couples', 'attune_couples_annual', 'APP_STORE', false, now() - interval '10 days', now() + interval '1 year');
  PERFORM public.relationship_end_internal(REL, A);
  v := pg_temp.state_of(A);
  v_note := v->'notes'->0;
  IF pg_temp.kinds(v) <> ARRAY['cover_ended'] OR v_note->>'action' <> 'solo'
     OR v_note->>'body' <> 'The Couples plan that covered you ended with the relationship. Everything you made stays. Solo is there if you''d like your own extras.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: end_notes partner (%)', v->'notes';
  END IF;
  v := pg_temp.state_of(B);
  IF pg_temp.kinds(v) <> ARRAY['payer_alone'] OR v->'notes'->0->>'action' <> 'manage'
     OR v->'notes'->0->>'body' <> 'Your Couples plan is for two. You can switch to Solo or cancel in your store settings.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: end_notes payer (%)', v->'notes';
  END IF;
  -- The payer's note goes once their Couples plan has gone.
  UPDATE public.subscription_entitlements SET expires_at = now() - interval '1 minute' WHERE user_id = B;
  IF 'payer_alone' = ANY (pg_temp.kinds(pg_temp.state_of(B))) THEN RAISE EXCEPTION 'CONTRACT VIOLATED: payer_alone after lapse'; END IF;

  -- dismiss_other_users_note_noop: Kofi cannot dismiss Ama's stored note.
  v_key := pg_temp.state_of(A)->'notes'->0->>'key';
  PERFORM pg_temp.as_user(B, format('SELECT public.dismiss_plan_note(%L)', v_key));
  IF pg_temp.kinds(pg_temp.state_of(A)) <> ARRAY['cover_ended'] THEN RAISE EXCEPTION 'CONTRACT VIOLATED: dismiss_other_users_note_noop'; END IF;
  IF (SELECT dismissed_at FROM public.subscription_notes WHERE user_id = A) IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: dismiss_other_users_note_noop (row)';
  END IF;
  PERFORM pg_temp.as_user(A, format('SELECT public.dismiss_plan_note(%L)', v_key));
  IF pg_temp.kinds(pg_temp.state_of(A)) <> '{}'::text[] THEN RAISE EXCEPTION 'CONTRACT VIOLATED: own stored note dismissed'; END IF;

  -- flag_off_notes_empty
  UPDATE public.subscription_notes SET dismissed_at = NULL WHERE user_id = A;
  UPDATE public.feature_flags SET enabled = false WHERE key = 'subscriptions_enabled';
  IF pg_temp.state_of(A)->'notes' IS DISTINCT FROM '[]'::jsonb THEN RAISE EXCEPTION 'CONTRACT VIOLATED: flag_off_notes_empty'; END IF;
  UPDATE public.feature_flags SET enabled = true WHERE key = 'subscriptions_enabled';

  -- No client reads or writes the tables directly.
  IF pg_temp.as_user(A, 'SELECT count(*) FROM public.subscription_notes') = 'ok'
     OR pg_temp.as_user(A, 'SELECT count(*) FROM public.subscription_note_dismissals') = 'ok' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: note tables client-readable';
  END IF;
END $$;

-- payer_deletion_notes_partner: the payer deletes their account. The ending
-- inside prepare_account_deletion leaves the partner the note; deleting the
-- payer takes their own rows with them.
DO $$
DECLARE
  P   constant uuid := '5b430000-0000-0000-0000-0000000000c3';
  Q   constant uuid := '5b430000-0000-0000-0000-0000000000d4';
  REL3 constant uuid := '5b430000-0000-0000-0000-00000000dddd';
BEGIN
  INSERT INTO public.relationships (id, user_a, user_b, status) VALUES (REL3, P, Q, 'active');
  INSERT INTO public.subscription_entitlements (user_id, entitlement, product_id, store, is_sandbox, purchased_at, expires_at)
  VALUES (P, 'couples', 'attune_couples_monthly', 'PLAY_STORE', false, now() - interval '3 days', now() + interval '27 days');
  PERFORM public.prepare_account_deletion(P);
  IF NOT EXISTS (SELECT 1 FROM public.subscription_notes WHERE user_id = Q AND kind = 'cover_ended' AND relationship_id = REL3) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: payer_deletion_notes_partner';
  END IF;
  DELETE FROM auth.users WHERE id = P;
  IF EXISTS (SELECT 1 FROM public.subscription_notes WHERE user_id = P)
     OR NOT EXISTS (SELECT 1 FROM public.subscription_notes WHERE user_id = Q) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: payer_deletion rows';
  END IF;
END $$;

-- trigger_never_blocks_end: a broken note step never stops an ending.
DO $$
DECLARE
  E1 constant uuid := '5b430000-0000-0000-0000-0000000000a1';
  E2 constant uuid := '5b430000-0000-0000-0000-0000000000b2';
  REL4 constant uuid := '5b430000-0000-0000-0000-00000000eeee';
BEGIN
  INSERT INTO public.relationships (id, user_a, user_b, status) VALUES (REL4, E1, E2, 'active');
  UPDATE public.subscription_entitlements SET expires_at = now() + interval '1 year' WHERE user_id = E2;
  ALTER TABLE public.subscription_notes ADD CONSTRAINT zz_break CHECK (false) NOT VALID;
  PERFORM public.relationship_end_internal(REL4, E1);
  IF (SELECT status FROM public.relationships WHERE id = REL4) <> 'ended' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: trigger_never_blocks_end';
  END IF;
  ALTER TABLE public.subscription_notes DROP CONSTRAINT zz_break;
END $$;
DO $$ BEGIN RAISE NOTICE 'subscription_notes_contracts: all held'; END $$;
ROLLBACK;
