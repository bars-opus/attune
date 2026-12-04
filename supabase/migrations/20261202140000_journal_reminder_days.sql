-- Remind me to write, on several days a week (owner 2026-12-02). Until now
-- one weekday; now any set of them, at one time.
--   * journal_reminder_settings.iso_weekdays: the days (ISO, Monday 1),
--     sorted, no repeats, 1 to 7 of them. iso_weekday stays, set to the
--     first, so the existing checks and an older app still read a day.
--   * set_my_journal_reminder gains p_iso_weekdays; an older app's call
--     (p_iso_weekday alone) still works and sets that one day.
--   * get_my_journal_reminder also answers iso_weekdays.
--   * enqueue_journal_reminders sends on any of the days: still one push a
--     local day (the source key is per day), the same quiet-hours rule.
-- Grants in 20261202140010_journal_reminder_days_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE public.journal_reminder_settings ADD COLUMN IF NOT EXISTS iso_weekdays smallint[];
UPDATE public.journal_reminder_settings
   SET iso_weekdays = ARRAY[iso_weekday]
 WHERE iso_weekdays IS NULL AND iso_weekday IS NOT NULL;
ALTER TABLE public.journal_reminder_settings
  DROP CONSTRAINT IF EXISTS journal_reminder_settings_weekdays_check;
ALTER TABLE public.journal_reminder_settings
  ADD CONSTRAINT journal_reminder_settings_weekdays_check CHECK (
    iso_weekdays IS NULL
    OR (cardinality(iso_weekdays) BETWEEN 1 AND 7
        AND iso_weekdays <@ ARRAY[1, 2, 3, 4, 5, 6, 7]::smallint[]));

DROP FUNCTION IF EXISTS public.set_my_journal_reminder(boolean, smallint, time);
CREATE OR REPLACE FUNCTION public.set_my_journal_reminder(
  p_enabled boolean,
  p_iso_weekday smallint DEFAULT NULL,
  p_local_time time DEFAULT NULL,
  p_iso_weekdays smallint[] DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid constant uuid := auth.uid();
  v_cancelled integer;
  v_days smallint[];
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'journal_reminder:not_signed_in';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.users AS u WHERE u.id = v_uid) THEN
    RAISE EXCEPTION 'journal_reminder:no_account';
  END IF;
  -- The days: the list when given (sorted, no repeats), else the one day.
  IF p_iso_weekdays IS NOT NULL THEN
    IF cardinality(p_iso_weekdays) = 0
       OR EXISTS (SELECT 1 FROM unnest(p_iso_weekdays) AS d WHERE d IS NULL OR d NOT BETWEEN 1 AND 7) THEN
      RAISE EXCEPTION 'journal_reminder:invalid';
    END IF;
    SELECT array_agg(DISTINCT d ORDER BY d) INTO v_days FROM unnest(p_iso_weekdays) AS d;
  ELSIF p_iso_weekday IS NOT NULL THEN
    IF p_iso_weekday NOT BETWEEN 1 AND 7 THEN
      RAISE EXCEPTION 'journal_reminder:invalid';
    END IF;
    v_days := ARRAY[p_iso_weekday];
  END IF;
  IF p_enabled IS NULL OR (p_enabled AND (v_days IS NULL OR p_local_time IS NULL)) THEN
    RAISE EXCEPTION 'journal_reminder:invalid';
  END IF;
  IF p_local_time IS NOT NULL
     AND (p_local_time < time '08:00' OR p_local_time >= time '22:00') THEN
    RAISE EXCEPTION 'journal_reminder:quiet_hours';
  END IF;

  UPDATE public.scheduled_notifications AS n
     SET status = 'cancelled',
         source_key = NULL,
         last_error = 'journal_reminder_changed',
         updated_at = now()
   WHERE n.user_id = v_uid
     AND n.status = 'pending'
     AND n.source_key LIKE 'journal_reminder:' || v_uid::text || ':%';
  GET DIAGNOSTICS v_cancelled = ROW_COUNT;

  INSERT INTO public.journal_reminder_settings AS s
    (user_id, enabled, iso_weekday, iso_weekdays, local_time, updated_at)
  VALUES (v_uid, p_enabled, v_days[1], v_days, date_trunc('minute', p_local_time)::time, now())
  ON CONFLICT (user_id) DO UPDATE
    SET enabled = EXCLUDED.enabled,
        iso_weekday = coalesce(EXCLUDED.iso_weekday, s.iso_weekday),
        iso_weekdays = coalesce(EXCLUDED.iso_weekdays, s.iso_weekdays),
        local_time = coalesce(EXCLUDED.local_time, s.local_time),
        last_enqueued_for = CASE WHEN v_cancelled > 0 THEN NULL ELSE s.last_enqueued_for END,
        updated_at = now();
END;
$$;

CREATE OR REPLACE FUNCTION public.get_my_journal_reminder()
RETURNS jsonb
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT coalesce(
    (SELECT jsonb_build_object(
              'enabled', s.enabled,
              'iso_weekday', s.iso_weekday,
              'iso_weekdays', to_jsonb(coalesce(s.iso_weekdays,
                CASE WHEN s.iso_weekday IS NULL THEN NULL ELSE ARRAY[s.iso_weekday] END)),
              'local_time', to_char(s.local_time, 'HH24:MI'))
       FROM public.journal_reminder_settings AS s
      WHERE s.user_id = auth.uid()),
    jsonb_build_object('enabled', false, 'iso_weekday', NULL, 'iso_weekdays', NULL, 'local_time', NULL));
$$;

CREATE OR REPLACE FUNCTION public.enqueue_journal_reminders(p_now timestamptz DEFAULT now())
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_count integer;
BEGIN
  WITH due AS (
    SELECT s.user_id, d.day, z.tz, ((d.day + s.local_time) AT TIME ZONE z.tz) AS due_at
      FROM public.journal_reminder_settings AS s
      CROSS JOIN LATERAL (SELECT public.notification_recipient_tz(s.user_id) AS tz) AS z
      CROSS JOIN LATERAL (
        SELECT ((p_now AT TIME ZONE z.tz)::date + k) AS day FROM generate_series(-1, 1) AS k
      ) AS d
     WHERE s.enabled
       AND z.tz IS NOT NULL
       AND extract(isodow FROM d.day)::integer = ANY (
             coalesce(s.iso_weekdays, ARRAY[s.iso_weekday])::integer[])
       AND (s.last_enqueued_for IS NULL OR s.last_enqueued_for < d.day)
       AND NOT EXISTS (SELECT 1 FROM public.account_holds AS h
                        WHERE h.user_id = s.user_id AND h.resolved_at IS NULL)
  ), picked AS (
    SELECT due.* FROM due
      JOIN public.journal_reminder_settings AS s ON s.user_id = due.user_id
     WHERE due.due_at <= p_now + interval '15 minutes'
       AND due.due_at > s.updated_at
       AND (greatest(due.due_at, p_now) AT TIME ZONE due.tz)::date = due.day
       AND (greatest(due.due_at, p_now) AT TIME ZONE due.tz)::time < time '22:00'
  ), queued AS (
    INSERT INTO public.scheduled_notifications
      (user_id, notification_type, scheduled_for, status, metadata, source_key, created_at, updated_at)
    SELECT p.user_id, 'immediate', greatest(p.due_at, p_now), 'pending',
           jsonb_build_object(
             'type', 'journal_reminder',
             'title', 'Attune',
             'body', 'A few quiet minutes for you, if you''d like.'),
           'journal_reminder:' || p.user_id::text || ':' || p.day::text,
           p_now, p_now
      FROM picked AS p
    ON CONFLICT (source_key) WHERE source_key IS NOT NULL DO NOTHING
    RETURNING user_id, split_part(source_key, ':', 3)::date AS day
  )
  UPDATE public.journal_reminder_settings AS s
     SET last_enqueued_for = q.day
    FROM queued AS q
   WHERE s.user_id = q.user_id;
  GET DIAGNOSTICS v_count = ROW_COUNT;
  RETURN v_count;
END;
$$;
REVOKE ALL ON FUNCTION public.enqueue_journal_reminders(timestamptz) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.set_my_journal_reminder(boolean, smallint, time, smallint[]) FROM PUBLIC, anon;

COMMIT;
