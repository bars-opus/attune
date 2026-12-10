-- Subscriptions phase 4 (design §7, §8): the free month's two reminders, a
-- push and an in-app note at day 25 and on the last day, naming the premium
-- features the couple used (names only, never counts). Warm, no urgency, no
-- countdown. The note text and the push text come from trial_note_body
-- alone. Grants in 100330.
--
-- Privacy (§11): shared features (both partners see them by nature) are
-- named to both; own features (Ask Attune, AI ideas, insights, Pulse
-- history) only to the person who used them. Personal journal AI is never
-- noted (100300), so never named.
BEGIN;

-- The person's labels, in the plan's fixed order. The push label for the
-- Spicy and Intimate tones is neutral: a lock screen is not private.
CREATE OR REPLACE FUNCTION public.trial_feature_labels(p_rel uuid, p_user uuid, p_for_push boolean)
RETURNS text[] LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  WITH f(ord, key, shared, label, push_label) AS (VALUES
    (1, 'ai_sessions',         true,  'AI sessions',              'AI sessions'),
    (1, 'ai_sessions_private', false, 'AI sessions',              'AI sessions'),
    (2, 'thirty_six',          true,  '36 Questions',             '36 Questions'),
    (3, 'game_tones',          true,  'Spicy and Intimate games', 'more game tones'),
    (4, 'planning_templates',  true,  'Planning templates',       'Planning templates'),
    (5, 'ask_attune',          false, 'Ask Attune',               'Ask Attune'),
    (6, 'ai_ideas',            false, 'AI ideas',                 'AI ideas'),
    (7, 'insights',            false, 'AI insights',              'AI insights'),
    (8, 'pulse_history',       false, 'Pulse history',            'Pulse history')),
  used AS (
    SELECT DISTINCT f.ord, CASE WHEN p_for_push THEN f.push_label ELSE f.label END AS label
    FROM f
    WHERE EXISTS (SELECT 1 FROM public.subscription_trial_uses u
                  WHERE u.relationship_id = p_rel AND u.feature = f.key
                    AND (f.shared OR u.user_id = p_user)))
  SELECT coalesce(array_agg(used.label ORDER BY used.ord), '{}') FROM used;
$$;

-- Where the free month is at p_now: 'd25' from day 25, 'last' from twelve
-- hours before the end (so a push held by quiet hours, 22:00-08:00, still
-- lands before it ends), 'ended' for 14 days after, else null. Null with the
-- flag off or while a paid Couples plan covers the couple.
CREATE OR REPLACE FUNCTION public.trial_stage(p_rel uuid, p_now timestamptz)
RETURNS text LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_t public.relationship_trials;
BEGIN
  IF NOT public.feature_flag_on('subscriptions_enabled') THEN RETURN NULL; END IF;
  SELECT t.* INTO v_t FROM public.relationship_trials t WHERE t.relationship_id = p_rel;
  IF v_t.relationship_id IS NULL OR public.couples_coverer(p_rel) IS NOT NULL THEN RETURN NULL; END IF;
  RETURN CASE
    WHEN p_now < v_t.started_at + interval '24 days' THEN NULL
    WHEN p_now < v_t.ends_at - interval '12 hours' THEN 'd25'
    WHEN p_now < v_t.ends_at THEN 'last'
    WHEN p_now < v_t.ends_at + interval '14 days' THEN 'ended'
    ELSE NULL END;
END;
$$;

-- The one source of the reminder copy, for the push (p_for_push) and the
-- in-app note. The date is the recipient's, written as the app writes dates
-- (MyDateFormat.toDate: "Wednesday, January 20, 2027").
CREATE OR REPLACE FUNCTION public.trial_note_body(p_rel uuid, p_user uuid, p_stage text, p_for_push boolean)
RETURNS text LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_ends timestamptz;
  v_date text;
  v_labels text[];
  v_n integer;
  v_used text;
BEGIN
  SELECT t.ends_at INTO v_ends FROM public.relationship_trials t WHERE t.relationship_id = p_rel;
  IF v_ends IS NULL THEN RETURN NULL; END IF;
  v_date := to_char(v_ends AT TIME ZONE coalesce(public.notification_recipient_tz(p_user), 'UTC'),
                    'FMDay, FMMonth FMDD, YYYY');
  IF p_stage = 'ended' THEN
    RETURN 'Your free month ended on ' || v_date || '. Everything you made stays.';
  END IF;
  v_labels := public.trial_feature_labels(p_rel, p_user, p_for_push);
  v_n := coalesce(array_length(v_labels, 1), 0);
  v_used := CASE
    WHEN v_n = 0 THEN 'It includes AI sessions, 36 Questions, Pulse history and more.'
    WHEN v_n = 1 THEN 'You''ve been using ' || v_labels[1] || '.'
    ELSE 'You''ve been using ' || array_to_string(v_labels[1:v_n - 1], ', ') || ' and ' || v_labels[v_n] || '.'
  END;
  RETURN CASE p_stage
    WHEN 'd25' THEN 'Your free month of Couples runs until ' || v_date || '. ' || v_used
    WHEN 'last' THEN 'Your free month of Couples ends on ' || v_date || '. ' || v_used || ' Everything you made stays.'
    ELSE NULL END;
END;
$$;

-- Every 15 minutes: one push per partner per stage (source_key), through the
-- notification engine, so quiet hours (scheduled_notifications_quiet_guard)
-- and push opt-out (delivery) apply. Not while the couple is paused (a pause
-- is space, Spec 3a; the in-app note still shows) and not to a held account.
CREATE OR REPLACE FUNCTION public.enqueue_trial_reminders(p_now timestamptz DEFAULT now())
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_rel public.relationships;
  v_stage text;
  v_user uuid;
  v_count integer := 0;
  v_n integer;
BEGIN
  IF NOT public.feature_flag_on('subscriptions_enabled') THEN RETURN 0; END IF;
  FOR v_rel IN
    SELECT r.* FROM public.relationship_trials t
    JOIN public.relationships r ON r.id = t.relationship_id
    WHERE r.status = 'active'
      AND p_now >= t.started_at + interval '24 days' AND p_now < t.ends_at
  LOOP
    v_stage := public.trial_stage(v_rel.id, p_now);
    CONTINUE WHEN v_stage IS NULL OR v_stage NOT IN ('d25', 'last');
    FOREACH v_user IN ARRAY ARRAY[v_rel.user_a, v_rel.user_b] LOOP
      CONTINUE WHEN EXISTS (SELECT 1 FROM public.account_holds h
                            WHERE h.user_id = v_user AND h.resolved_at IS NULL);
      -- Push switched off, or a quiet state (a hard time, a loss): no
      -- reminder. Nothing downstream checks either (review I1; as
      -- notify_game_invite, 20261214100100).
      CONTINUE WHEN public.user_is_quiet(v_user)
                 OR EXISTS (SELECT 1 FROM public.notification_settings ns
                            WHERE ns.user_id = v_user AND ns.push_enabled = false);
      INSERT INTO public.scheduled_notifications
        (user_id, notification_type, scheduled_for, status, metadata, source_key, created_at, updated_at)
      VALUES (v_user, 'immediate', p_now, 'pending',
              jsonb_build_object(
                'type', 'trial_reminder',
                'title', 'Your free month',
                'body', public.trial_note_body(v_rel.id, v_user, v_stage, true)),
              'trial_reminder:' || v_rel.id::text || ':' || v_user::text || ':' || v_stage,
              p_now, p_now)
      ON CONFLICT (source_key) WHERE source_key IS NOT NULL DO NOTHING;
      GET DIAGNOSTICS v_n = ROW_COUNT;
      v_count := v_count + v_n;
    END LOOP;
  END LOOP;
  RETURN v_count;
END;
$$;

-- A reminder held by quiet hours (22:00-08:00) is still pending when the
-- couple ends, pauses or starts paying overnight; it must not go out then
-- (review I2: no push about the couple after an ending; nothing to remind a
-- paying couple of). Never blocks the ending or the purchase.
CREATE OR REPLACE FUNCTION public.cancel_trial_reminders(p_rel uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF p_rel IS NULL THEN RETURN; END IF;
  UPDATE public.scheduled_notifications
     SET status = 'cancelled', last_error = 'trial_reminder_moot', updated_at = now()
   WHERE source_key LIKE 'trial_reminder:' || p_rel::text || ':%' AND status = 'pending';
EXCEPTION WHEN OTHERS THEN
  RAISE WARNING 'trial_reminder_cancel_failed %', SQLSTATE;
END;
$$;

CREATE OR REPLACE FUNCTION public.trial_reminders_relationship_trg()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  PERFORM public.cancel_trial_reminders(NEW.id);
  RETURN NULL;
END;
$$;
DROP TRIGGER IF EXISTS trial_reminders_moot ON public.relationships;
CREATE TRIGGER trial_reminders_moot
  AFTER UPDATE OF status ON public.relationships
  FOR EACH ROW
  WHEN (OLD.status = 'active' AND NEW.status IS DISTINCT FROM 'active')
  EXECUTE FUNCTION public.trial_reminders_relationship_trg();

CREATE OR REPLACE FUNCTION public.trial_reminders_entitlement_trg()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF NEW.entitlement = 'couples' AND public.entitlement_active(NEW) THEN
    PERFORM public.cancel_trial_reminders((public.current_relationship_of(NEW.user_id)).id);
  END IF;
  RETURN NULL;
EXCEPTION WHEN OTHERS THEN
  RAISE WARNING 'trial_reminder_cancel_failed %', SQLSTATE;
  RETURN NULL;
END;
$$;
DROP TRIGGER IF EXISTS trial_reminders_moot ON public.subscription_entitlements;
CREATE TRIGGER trial_reminders_moot
  AFTER INSERT OR UPDATE ON public.subscription_entitlements
  FOR EACH ROW EXECUTE FUNCTION public.trial_reminders_entitlement_trg();

DO $$
BEGIN
  PERFORM cron.unschedule(jobid) FROM cron.job WHERE jobname = 'enqueue-trial-reminders';
END;
$$;
SELECT cron.schedule(
  'enqueue-trial-reminders',
  '*/15 * * * *',
  $$ SELECT public.enqueue_trial_reminders(); $$
);

COMMIT;
