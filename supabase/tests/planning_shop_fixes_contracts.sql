-- supabase/tests/planning_shop_fixes_contracts.sql
-- Round 3 final review fixes (20261207100300_planning_shop_fixes):
--   C1 a total logs with no open trip, once per id; answers say what was logged;
--   I1 the shop push is dropped in the partner's quiet hours (enqueue and the
--      shared guard), and every other push is still deferred exactly as before;
--   I2 the shopper is the payer, whoever taps Done.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 100310.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

-- A fixed-offset zone where it is now mid-day (11:00-19:59) or night (23:00-05:59).
CREATE FUNCTION pg_temp.zone(p_night boolean) RETURNS text LANGUAGE sql AS $$
  SELECT z FROM (SELECT 'Etc/GMT' || CASE WHEN n > 0 THEN '+' || n WHEN n < 0 THEN n::text ELSE '' END AS z
                   FROM generate_series(-12, 12) n) zs
  WHERE CASE WHEN p_night THEN extract(hour FROM now() AT TIME ZONE z) IN (23, 0, 1, 2, 3, 4, 5)
             ELSE extract(hour FROM now() AT TIME ZONE z) BETWEEN 11 AND 19 END
  LIMIT 1 $$;

CREATE FUNCTION pg_temp.shop_rows(p_user uuid) RETURNS int LANGUAGE sql AS $$
  SELECT count(*)::int FROM public.scheduled_notifications
  WHERE user_id = p_user AND source_key LIKE 'planning_shop:%' $$;

CREATE FUNCTION pg_temp.notify(p_user uuid, p_type text, p_key text) RETURNS uuid LANGUAGE sql AS $$
  INSERT INTO public.scheduled_notifications
    (user_id, notification_type, scheduled_for, status, metadata, source_key, created_at, updated_at)
  VALUES (p_user, 'immediate', now(), 'pending',
          jsonb_build_object('type', p_type, 'title', 'T', 'body', 'B'), p_key, now(), now())
  RETURNING id $$;

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('sf1');
  v_a uuid; v_b uuid; v_e uuid; v_e2 uuid; v_list uuid; v_list2 uuid; v_plain uuid; v_trip uuid;
  v jsonb; v_id uuid; v_n uuid; v_rel2 uuid; v_day text := pg_temp.zone(false); v_night text := pg_temp.zone(true);
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  PERFORM pg_temp.want('found a day zone', (v_day IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('found a night zone', (v_night IS NOT NULL)::text, 'true');
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'sf1 cat', 'groceries'), 'sf1 weekly shop');
  UPDATE public.planning_entries SET currency = 'GHS' WHERE id = v_e;
  v_list := pg_temp.block(v_rel, v_e, 'sf1 list', 'checklist', '{"title":"Shopping list","mode":"groceries"}');
  v_plain := pg_temp.block(v_rel, v_e, 'sf1 plain');
  v_e2 := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'sf1 cat2'), 'sf1 party');
  v_list2 := pg_temp.block(v_rel, v_e2, 'sf1 list2', 'checklist', '{"title":"Party shop","mode":"groceries"}');

  -- I1 at enqueue: Ama in her quiet hours gets no row at all.
  UPDATE public.users SET timezone = v_night WHERE id = v_a;
  UPDATE public.users SET timezone = v_day WHERE id = v_b;
  PERFORM pg_temp.as_user(v_b);
  v := public.start_planning_shop_trip(v_list);
  v_trip := (v ->> 'id')::uuid;
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('night: no shop push row', pg_temp.shop_rows(v_a)::text, '0');
  PERFORM pg_temp.want('night: trip not marked pushed',
    (SELECT pushed::text FROM public.planning_shop_trips WHERE id = v_trip), 'false');

  -- I2: Ama (at home) ends Kofi's trip with a log: Kofi paid.
  PERFORM pg_temp.as_user(v_a);
  v := public.end_planning_shop_trip(v_trip, 24000, true);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('logged', (v ->> 'expense_item_id' IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('the shopper paid',
    (SELECT paid_by::text FROM public.planning_block_items WHERE id = (v ->> 'expense_item_id')::uuid), v_b::text);
  PERFORM pg_temp.want('answer has the total', v ->> 'total_minor', '24000');
  PERFORM pg_temp.want('answer has the plan title', v ->> 'expense_title', 'sf1 weekly shop');
  -- C1: Kofi's late Done (with a log) gets the stored line, Ama's total.
  PERFORM pg_temp.as_user(v_b);
  v := public.end_planning_shop_trip(v_trip, 9900, true);
  PERFORM pg_temp.want('late Done: the stored line', v ->> 'total_minor', '24000');

  -- C1: a trip that ended without a log answers "nothing logged".
  v := public.start_planning_shop_trip(v_list);
  v_trip := (v ->> 'id')::uuid;
  PERFORM public.end_planning_shop_trip(v_trip, NULL, false);
  v := public.end_planning_shop_trip(v_trip, 5000, true);
  PERFORM pg_temp.want('ended unlogged: nothing logged', coalesce(v ->> 'expense_item_id', 'null'), 'null');

  -- C1: log_planning_shop_total, with no open trip, once per id.
  v_id := gen_random_uuid();
  v := public.log_planning_shop_total(v_list, 5000, v_id, NULL);
  PERFORM pg_temp.want('log: the line', v ->> 'expense_item_id', v_id::text);
  PERFORM pg_temp.want('log: total', v ->> 'total_minor', '5000');
  PERFORM pg_temp.want('log: entry', v ->> 'expense_entry_id', v_e::text);
  PERFORM pg_temp.want('log: caller pays by default',
    (SELECT paid_by::text FROM public.planning_block_items WHERE id = v_id), v_b::text);
  v := public.log_planning_shop_total(v_list, 7000, v_id, NULL);
  PERFORM pg_temp.want('log retried: same line, first total', v ->> 'total_minor', '5000');
  PERFORM pg_temp.want('log retried: one line',
    (SELECT count(*) FROM public.planning_block_items WHERE id = v_id)::text, '1');
  v_id := gen_random_uuid();
  v := public.log_planning_shop_total(v_list, 1200, v_id, v_a);
  PERFORM pg_temp.want('log: the given shopper pays',
    (SELECT paid_by::text FROM public.planning_block_items WHERE id = v_id), v_a::text);
  PERFORM pg_temp.want('log: no trip made',
    (SELECT count(*) FROM public.planning_shop_trips WHERE block_id = v_list AND ended_at IS NULL)::text, '0');
  PERFORM pg_temp.want('log: a plain list refused',
    pg_temp.err(format('SELECT public.log_planning_shop_total(%L, 100, %L, NULL)', v_plain, gen_random_uuid())),
    'planning:invalid_input');
  PERFORM pg_temp.want('log: zero refused',
    pg_temp.err(format('SELECT public.log_planning_shop_total(%L, 0, %L, NULL)', v_list, gen_random_uuid())),
    'planning:invalid_input');
  PERFORM pg_temp.want('log: no id refused',
    pg_temp.err(format('SELECT public.log_planning_shop_total(%L, 100, NULL, NULL)', v_list)),
    'planning:invalid_input');
  v_rel2 := pg_temp.couple('sf2');
  PERFORM pg_temp.want('log: a stranger cannot pay',
    pg_temp.err(format('SELECT public.log_planning_shop_total(%L, 100, %L, %L)', v_list, gen_random_uuid(), pg_temp.a(v_rel2))),
    'planning:invalid_input');
  PERFORM pg_temp.as_user(pg_temp.a(v_rel2));
  PERFORM pg_temp.want('log: a stranger cannot log',
    pg_temp.err(format('SELECT public.log_planning_shop_total(%L, 100, %L, NULL)', v_list, gen_random_uuid())),
    'planning:not_found');
  PERFORM pg_temp.no_user();

  -- I1 in daytime: Ama gets the push, still pending.
  UPDATE public.users SET timezone = v_day WHERE id = v_a;
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.start_planning_shop_trip(v_list2);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('day: one push', pg_temp.shop_rows(v_a)::text, '1');
  PERFORM pg_temp.want('day: pending, not deferred',
    (SELECT status || ':' || coalesce(metadata ->> 'quiet_deferred', 'no') FROM public.scheduled_notifications
      WHERE user_id = v_a AND source_key LIKE 'planning_shop:%'), 'pending:no');

  -- I1 in the shared guard, at the worker's claim: Ama's zone turns night
  -- before the row is claimed. The shop row is dropped ...
  UPDATE public.users SET timezone = v_night WHERE id = v_a;
  UPDATE public.scheduled_notifications SET status = 'processing'
   WHERE user_id = v_a AND source_key LIKE 'planning_shop:%';
  PERFORM pg_temp.want('claim at night: shop row cancelled',
    (SELECT status || ':' || last_error FROM public.scheduled_notifications
      WHERE user_id = v_a AND source_key LIKE 'planning_shop:%'), 'cancelled:quiet_hours_dropped');
  -- ... and inserted at night, too.
  v_n := pg_temp.notify(v_a, 'planning_entry', 'planning_shop:' || gen_random_uuid());
  PERFORM pg_temp.want('insert at night: shop row cancelled',
    (SELECT status FROM public.scheduled_notifications WHERE id = v_n), 'cancelled');

  -- Every other push is deferred exactly as before: pending, at the release
  -- time, quiet_deferred, its key kept.
  v_n := pg_temp.notify(v_a, 'planning_entry', 'planning_activity:sf1:' || gen_random_uuid());
  PERFORM pg_temp.want('other planning push deferred',
    (SELECT status || ':' || (metadata ->> 'quiet_deferred') || ':'
            || (scheduled_for = public.quiet_hours_release_at(now(), v_night))::text || ':'
            || (source_key LIKE 'planning_activity:sf1:%')::text
       FROM public.scheduled_notifications WHERE id = v_n), 'pending:true:true:true');
  v_n := pg_temp.notify(v_a, 'reminder_upcoming', 'sf1_reminder:' || gen_random_uuid());
  PERFORM pg_temp.want('reminder deferred',
    (SELECT status || ':' || (metadata ->> 'quiet_deferred') FROM public.scheduled_notifications WHERE id = v_n),
    'pending:true');
  -- A non-shop row claimed at night is bounced back to pending, as before.
  UPDATE public.users SET timezone = v_day WHERE id = v_a;
  v_n := pg_temp.notify(v_a, 'planning_entry', 'planning_activity:sf1b:' || gen_random_uuid());
  UPDATE public.users SET timezone = v_night WHERE id = v_a;
  UPDATE public.scheduled_notifications SET status = 'processing' WHERE id = v_n;
  PERFORM pg_temp.want('other claim at night bounced',
    (SELECT status || ':' || (metadata ->> 'quiet_deferred') FROM public.scheduled_notifications WHERE id = v_n),
    'pending:true');
  -- Safety resources still go straight out.
  v_n := pg_temp.notify(v_a, 'safety_resources', 'sf1_safety:' || gen_random_uuid());
  PERFORM pg_temp.want('safety not deferred',
    (SELECT status || ':' || coalesce(metadata ->> 'quiet_deferred', 'no') FROM public.scheduled_notifications WHERE id = v_n),
    'pending:no');
END $$;

ROLLBACK;
