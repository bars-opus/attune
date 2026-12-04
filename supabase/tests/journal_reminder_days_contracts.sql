-- supabase/tests/journal_reminder_days_contracts.sql
-- 20261202140000 (owner 2026-12-02): Remind me to write on several days.
-- The list is kept sorted without repeats; an empty or out-of-range list
-- is refused; an older app's one day still works; the enqueue sends on
-- each chosen day and no other, once a local day. One BEGIN ... ROLLBACK.
-- Run only on attune_spec3a (or a clone), after 20261202140000.
BEGIN;

CREATE FUNCTION pg_temp.id(p_n text) RETURNS uuid LANGUAGE sql AS $$
  SELECT ('3e3d0000-0000-0000-0000-0000000000' || p_n)::uuid;
$$;
CREATE FUNCTION pg_temp.as_user(p uuid) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM set_config('request.jwt.claim.sub', p::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true);
END $$;
CREATE FUNCTION pg_temp.set(p uuid, p_days smallint[], p_day smallint DEFAULT NULL) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE
  v text;
BEGIN
  PERFORM pg_temp.as_user(p);
  BEGIN
    PERFORM public.set_my_journal_reminder(
      p_enabled => true, p_iso_weekday => p_day, p_local_time => time '20:00', p_iso_weekdays => p_days);
  EXCEPTION WHEN OTHERS THEN
    v := SQLERRM;
  END;
  RESET ROLE;
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.want(p_what text, p_got text, p_want text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF p_got IS DISTINCT FROM p_want THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % (got %, want %)', p_what, p_got, p_want;
  END IF;
END $$;

INSERT INTO auth.users (id, phone, phone_confirmed_at) VALUES
  (pg_temp.id('01'), '+15558810001', now()), (pg_temp.id('02'), '+15558810002', now());
INSERT INTO public.users (id, phone, display_name, timezone) VALUES
  (pg_temp.id('01'), '+15558810001', 'Ama', 'Africa/Accra'),
  (pg_temp.id('02'), '+15558810002', 'Kofi', 'Africa/Accra');

DO $$
DECLARE
  a constant uuid := pg_temp.id('01');
  b constant uuid := pg_temp.id('02');
  v jsonb;
  n int;
BEGIN
  PERFORM pg_temp.want('three days', pg_temp.set(a, ARRAY[5, 1, 3, 3]::smallint[]), NULL);
  PERFORM pg_temp.as_user(a);
  v := public.get_my_journal_reminder();
  RESET ROLE;
  PERFORM pg_temp.want('sorted, no repeats', v->>'iso_weekdays', '[1, 3, 5]');
  PERFORM pg_temp.want('the first as the one day', v->>'iso_weekday', '1');
  PERFORM pg_temp.want('every day', pg_temp.set(b, ARRAY[1,2,3,4,5,6,7]::smallint[]), NULL);
  PERFORM pg_temp.want('an empty list', pg_temp.set(b, ARRAY[]::smallint[]), 'journal_reminder:invalid');
  PERFORM pg_temp.want('a day 8', pg_temp.set(b, ARRAY[1, 8]::smallint[]), 'journal_reminder:invalid');
  PERFORM pg_temp.want('a null day', pg_temp.set(b, ARRAY[1, NULL]::smallint[]), 'journal_reminder:invalid');
  PERFORM pg_temp.want('an older app: one day', pg_temp.set(b, NULL, 4::smallint), NULL);
  PERFORM pg_temp.as_user(b);
  v := public.get_my_journal_reminder();
  RESET ROLE;
  PERFORM pg_temp.want('the one day as a list', v->>'iso_weekdays', '[4]');

  -- The enqueue: a sends on Mon, Wed, Fri at 20:00 Accra (UTC), and not Tue.
  UPDATE public.journal_reminder_settings SET updated_at = TIMESTAMPTZ '2026-11-01 00:00Z';
  -- 2026-12-07 is a Monday.
  PERFORM public.enqueue_journal_reminders(TIMESTAMPTZ '2026-12-07 19:50Z');
  SELECT count(*) INTO n FROM public.scheduled_notifications
   WHERE user_id = a AND metadata->>'type' = 'journal_reminder';
  PERFORM pg_temp.want('Monday: queued', n::text, '1');
  PERFORM public.enqueue_journal_reminders(TIMESTAMPTZ '2026-12-08 19:50Z');
  SELECT count(*) INTO n FROM public.scheduled_notifications
   WHERE user_id = a AND metadata->>'type' = 'journal_reminder';
  PERFORM pg_temp.want('Tuesday: nothing more', n::text, '1');
  PERFORM public.enqueue_journal_reminders(TIMESTAMPTZ '2026-12-09 19:50Z');
  PERFORM public.enqueue_journal_reminders(TIMESTAMPTZ '2026-12-09 19:55Z');
  SELECT count(*) INTO n FROM public.scheduled_notifications
   WHERE user_id = a AND metadata->>'type' = 'journal_reminder';
  PERFORM pg_temp.want('Wednesday: one more, once', n::text, '2');

  PERFORM pg_temp.want('the new signature for signed-in people',
    has_function_privilege('authenticated', 'public.set_my_journal_reminder(boolean,smallint,time,smallint[])', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('not for anon',
    has_function_privilege('anon', 'public.set_my_journal_reminder(boolean,smallint,time,smallint[])', 'EXECUTE')::text, 'false');
END $$;

ROLLBACK;
\echo 'journal reminder days contracts: PASS'
