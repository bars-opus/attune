-- supabase/tests/subscription_trial_reminders_contracts.sql
-- Subscriptions phase 4 (design §7): one push per partner at day 25 and on
-- the last day of the free month, naming what the couple used (names only,
-- a partner's own use never named to the other), warm, no urgency; never
-- for a couple already paying, a paused couple, a held account, or with
-- the flag off; quiet hours respected and still before the trial ends.
BEGIN;
INSERT INTO public.feature_flags (key, enabled) VALUES ('subscriptions_enabled', true), ('subscriptions_accept_sandbox', false)
ON CONFLICT (key) DO UPDATE SET enabled = EXCLUDED.enabled;
INSERT INTO auth.users (id) VALUES
  ('5b420000-0000-0000-0000-0000000000a1'), ('5b420000-0000-0000-0000-0000000000b2')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name, timezone) VALUES
  ('5b420000-0000-0000-0000-0000000000a1', '+15554420001', 'A', 'Europe/London'),
  ('5b420000-0000-0000-0000-0000000000b2', '+15554420002', 'B', 'Europe/London')
ON CONFLICT (id) DO UPDATE SET timezone = EXCLUDED.timezone;
INSERT INTO public.relationships (id, user_a, user_b, status)
VALUES ('5b420000-0000-0000-0000-00000000aaaa', '5b420000-0000-0000-0000-0000000000a1',
        '5b420000-0000-0000-0000-0000000000b2', 'active');
-- Ends 2027-01-20 10:30 London (winter: London = UTC).
INSERT INTO public.relationship_trials (relationship_id, started_at, ends_at)
VALUES ('5b420000-0000-0000-0000-00000000aaaa', '2026-12-21 10:30+00', '2027-01-20 10:30+00')
ON CONFLICT (relationship_id) DO UPDATE SET started_at = EXCLUDED.started_at, ends_at = EXCLUDED.ends_at;

CREATE FUNCTION pg_temp.queued(p_user uuid) RETURNS SETOF public.scheduled_notifications LANGUAGE sql AS $$
  SELECT * FROM public.scheduled_notifications
  WHERE user_id = p_user AND source_key LIKE 'trial_reminder:5b420000-0000-0000-0000-00000000aaaa:%';
$$;

DO $$
DECLARE
  A   constant uuid := '5b420000-0000-0000-0000-0000000000a1';
  B   constant uuid := '5b420000-0000-0000-0000-0000000000b2';
  REL constant uuid := '5b420000-0000-0000-0000-00000000aaaa';
  S   constant timestamptz := '2026-12-21 10:30+00';
  E   constant timestamptz := '2027-01-20 10:30+00';
  v_body text;
  v_row  public.scheduled_notifications;
  v_n    integer;
BEGIN
  -- d25_stage_window
  IF public.trial_stage(REL, S + interval '23 days 23 hours') IS NOT NULL THEN RAISE EXCEPTION 'CONTRACT VIOLATED: before day 25 is null'; END IF;
  IF public.trial_stage(REL, S + interval '24 days') IS DISTINCT FROM 'd25' THEN RAISE EXCEPTION 'CONTRACT VIOLATED: day 25 is d25'; END IF;
  IF public.trial_stage(REL, E - interval '12 hours 1 minute') IS DISTINCT FROM 'd25' THEN RAISE EXCEPTION 'CONTRACT VIOLATED: d25 until last'; END IF;
  IF public.trial_stage(REL, E - interval '11 hours') IS DISTINCT FROM 'last' THEN RAISE EXCEPTION 'CONTRACT VIOLATED: last day is last'; END IF;
  IF public.trial_stage(REL, E + interval '1 day') IS DISTINCT FROM 'ended' THEN RAISE EXCEPTION 'CONTRACT VIOLATED: after end is ended'; END IF;
  IF public.trial_stage(REL, E + interval '15 days') IS NOT NULL THEN RAISE EXCEPTION 'CONTRACT VIOLATED: ended note lasts 14 days'; END IF;

  -- nothing_used_says_includes
  v_body := public.trial_note_body(REL, A, 'd25', false);
  IF v_body <> 'Your free month of Couples runs until Wednesday, January 20, 2027. It includes AI sessions, 36 Questions, Pulse history and more.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: nothing_used_says_includes (%)', v_body;
  END IF;

  -- labels_shared_and_own / partner_own_use_not_named
  INSERT INTO public.subscription_trial_uses (relationship_id, user_id, feature) VALUES
    (REL, A, 'ask_attune'), (REL, B, 'thirty_six'), (REL, A, 'pulse_history');
  IF public.trial_feature_labels(REL, A, false) <> ARRAY['36 Questions', 'Ask Attune', 'Pulse history'] THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: labels_shared_and_own A (%)', public.trial_feature_labels(REL, A, false);
  END IF;
  IF public.trial_feature_labels(REL, B, false) <> ARRAY['36 Questions'] THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: labels_shared_and_own B (%)', public.trial_feature_labels(REL, B, false);
  END IF;
  v_body := public.trial_note_body(REL, A, 'd25', false);
  IF v_body <> 'Your free month of Couples runs until Wednesday, January 20, 2027. You''ve been using 36 Questions, Ask Attune and Pulse history.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: d25 body A (%)', v_body;
  END IF;
  v_body := public.trial_note_body(REL, B, 'last', false);
  IF v_body <> 'Your free month of Couples ends on Wednesday, January 20, 2027. You''ve been using 36 Questions. Everything you made stays.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: last body B (%)', v_body;
  END IF;
  IF v_body ILIKE '%Ask Attune%' OR v_body ILIKE '%Pulse history%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: partner_own_use_not_named';
  END IF;
  IF public.trial_note_body(REL, A, 'ended', false) <> 'Your free month ended on Wednesday, January 20, 2027. Everything you made stays.' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: ended body (%)', public.trial_note_body(REL, A, 'ended', false);
  END IF;

  -- push_label_neutral_tones
  INSERT INTO public.subscription_trial_uses (relationship_id, user_id, feature) VALUES (REL, A, 'game_tones');
  v_body := public.trial_note_body(REL, B, 'd25', true);
  IF v_body NOT LIKE '%more game tones%' OR v_body ILIKE '%spicy%' OR v_body ILIKE '%intimate%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: push_label_neutral_tones (%)', v_body;
  END IF;
  IF public.trial_note_body(REL, B, 'd25', false) NOT LIKE '%Spicy and Intimate games%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: in-app names the tones';
  END IF;

  -- no_urgency_words
  FOR v_body IN
    SELECT public.trial_note_body(REL, u, st, fp)
    FROM unnest(ARRAY[A, B]) u, unnest(ARRAY['d25', 'last', 'ended']) st, unnest(ARRAY[true, false]) fp
  LOOP
    IF v_body ~* '(hurry|last chance|don''t miss|\monly\M|days? left|[0-9]+ days?)' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: no_urgency_words (%)', v_body;
    END IF;
  END LOOP;

  -- reminder_once_per_stage
  v_n := public.enqueue_trial_reminders(S + interval '24 days 1 hour');
  v_n := v_n + public.enqueue_trial_reminders(S + interval '24 days 2 hours');
  IF v_n <> 2 OR (SELECT count(*) FROM pg_temp.queued(A)) <> 1 OR (SELECT count(*) FROM pg_temp.queued(B)) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: reminder_once_per_stage (%)', v_n;
  END IF;
  SELECT * INTO v_row FROM pg_temp.queued(B);
  IF v_row.metadata->>'type' <> 'trial_reminder' OR v_row.metadata->>'title' <> 'Your free month'
     OR v_row.metadata->>'body' <> public.trial_note_body(REL, B, 'd25', true)
     OR v_row.source_key <> 'trial_reminder:' || REL || ':' || B || ':d25' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: reminder row shape (%)', row_to_json(v_row);
  END IF;
  -- Before day 25, nothing.
  DELETE FROM public.scheduled_notifications WHERE source_key LIKE 'trial_reminder:' || REL || ':%';
  IF public.enqueue_trial_reminders(S + interval '10 days') <> 0 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: nothing before day 25'; END IF;

  -- last_day_quiet_hours_before_end: queued at 22:31 London, released at
  -- 08:00, before the 10:30 end.
  v_n := public.enqueue_trial_reminders(E - interval '11 hours 59 minutes');
  SELECT * INTO v_row FROM pg_temp.queued(A);
  IF v_n <> 2 OR v_row.source_key NOT LIKE '%:last' OR v_row.scheduled_for <> '2027-01-20 08:00+00' OR v_row.scheduled_for >= E THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: last_day_quiet_hours_before_end (% at %)', v_n, v_row.scheduled_for;
  END IF;
  DELETE FROM public.scheduled_notifications WHERE source_key LIKE 'trial_reminder:' || REL || ':%';
  -- After the end: no push (the ended note is in-app only).
  IF public.enqueue_trial_reminders(E + interval '1 hour') <> 0 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: no push after end'; END IF;

  -- covered_no_reminder
  INSERT INTO public.subscription_entitlements (user_id, entitlement, product_id, store, is_sandbox, purchased_at, expires_at)
  VALUES (B, 'couples', 'attune_couples_annual', 'APP_STORE', false, now() - interval '1 day', now() + interval '1 year');
  IF public.enqueue_trial_reminders(S + interval '24 days 1 hour') <> 0 OR public.trial_stage(REL, S + interval '24 days 1 hour') IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: covered_no_reminder';
  END IF;
  DELETE FROM public.subscription_entitlements WHERE user_id = B;

  -- held_account_skipped: A held, B still reminded.
  INSERT INTO public.account_holds (user_id, kind) VALUES (A, 'safety_review');
  IF public.enqueue_trial_reminders(S + interval '24 days 1 hour') <> 1 OR (SELECT count(*) FROM pg_temp.queued(A)) <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: held_account_skipped';
  END IF;
  DELETE FROM public.account_holds WHERE user_id = A;
  DELETE FROM public.scheduled_notifications WHERE source_key LIKE 'trial_reminder:' || REL || ':%';

  -- paused_no_reminder
  UPDATE public.relationships SET status = 'paused' WHERE id = REL;
  IF public.enqueue_trial_reminders(S + interval '24 days 1 hour') <> 0 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: paused_no_reminder'; END IF;
  UPDATE public.relationships SET status = 'active' WHERE id = REL;

  -- flag_off_no_reminder
  UPDATE public.feature_flags SET enabled = false WHERE key = 'subscriptions_enabled';
  IF public.enqueue_trial_reminders(S + interval '24 days 1 hour') <> 0 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: flag_off_no_reminder'; END IF;
  UPDATE public.feature_flags SET enabled = true WHERE key = 'subscriptions_enabled';

  -- private_session_not_named_to_partner (review C1): a private AI session
  -- is its creator's own use; one label even with a shared one too.
  DELETE FROM public.subscription_trial_uses WHERE relationship_id = REL;
  INSERT INTO public.subscription_trial_uses (relationship_id, user_id, feature) VALUES (REL, A, 'ai_sessions_private');
  IF public.trial_feature_labels(REL, A, false) <> ARRAY['AI sessions'] THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: private session named to its creator (%)', public.trial_feature_labels(REL, A, false);
  END IF;
  IF public.trial_note_body(REL, B, 'd25', true) ILIKE '%AI sessions%' AND public.trial_note_body(REL, B, 'd25', true) NOT ILIKE '%It includes AI sessions%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: private_session_not_named_to_partner (%)', public.trial_note_body(REL, B, 'd25', true);
  END IF;
  IF array_length(public.trial_feature_labels(REL, B, false), 1) IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: private_session_not_named_to_partner labels (%)', public.trial_feature_labels(REL, B, false);
  END IF;
  INSERT INTO public.subscription_trial_uses (relationship_id, user_id, feature) VALUES (REL, B, 'ai_sessions');
  IF public.trial_feature_labels(REL, A, false) <> ARRAY['AI sessions'] THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: one AI sessions label (%)', public.trial_feature_labels(REL, A, false);
  END IF;

  -- push_off_skipped / quiet_state_skipped (review I1)
  INSERT INTO public.notification_settings (user_id, push_enabled) VALUES (A, false)
  ON CONFLICT (user_id) DO UPDATE SET push_enabled = false;
  INSERT INTO public.quiet_states (user_id, kind, until) VALUES (B, 'loss', now() + interval '30 days');
  IF public.enqueue_trial_reminders(S + interval '24 days 1 hour') <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: push_off_skipped / quiet_state_skipped';
  END IF;
  UPDATE public.notification_settings SET push_enabled = true WHERE user_id = A;
  DELETE FROM public.quiet_states WHERE user_id = B;

  -- held_reminder_cancelled_on_end (review I2): queued at 22:31, held to
  -- 08:00; the couple ends overnight; nothing goes out.
  v_n := public.enqueue_trial_reminders(E - interval '11 hours 59 minutes');
  IF v_n <> 2 THEN RAISE EXCEPTION 'fixture: two held reminders (%)', v_n; END IF;
  -- held_reminder_cancelled_on_purchase: B buys Couples overnight.
  INSERT INTO public.subscription_entitlements (user_id, entitlement, product_id, store, is_sandbox, purchased_at, expires_at)
  VALUES (B, 'couples', 'attune_couples_annual', 'APP_STORE', false, now() - interval '1 minute', now() + interval '1 year');
  IF EXISTS (SELECT 1 FROM public.scheduled_notifications
             WHERE source_key LIKE 'trial_reminder:' || REL || ':%' AND status = 'pending') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: held_reminder_cancelled_on_purchase';
  END IF;
  DELETE FROM public.subscription_entitlements WHERE user_id = B;
  DELETE FROM public.scheduled_notifications WHERE source_key LIKE 'trial_reminder:' || REL || ':%';
  v_n := public.enqueue_trial_reminders(E - interval '11 hours 59 minutes');
  PERFORM public.relationship_end_internal(REL, A);
  IF EXISTS (SELECT 1 FROM public.scheduled_notifications
             WHERE source_key LIKE 'trial_reminder:' || REL || ':%' AND status = 'pending') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: held_reminder_cancelled_on_end';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.scheduled_notifications
                 WHERE source_key LIKE 'trial_reminder:' || REL || ':%' AND status = 'cancelled') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: held reminder kept as cancelled';
  END IF;

  -- The cron job exists.
  IF NOT EXISTS (SELECT 1 FROM cron.job WHERE jobname = 'enqueue-trial-reminders' AND schedule = '*/15 * * * *') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: cron job';
  END IF;
  -- Not callable by clients.
  IF has_function_privilege('authenticated', 'public.enqueue_trial_reminders(timestamptz)', 'EXECUTE')
     OR has_function_privilege('authenticated', 'public.trial_note_body(uuid, uuid, text, boolean)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: reminder functions client-callable';
  END IF;
END $$;
DO $$ BEGIN RAISE NOTICE 'subscription_trial_reminders_contracts: all held'; END $$;
ROLLBACK;
