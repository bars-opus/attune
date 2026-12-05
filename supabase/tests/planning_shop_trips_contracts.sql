-- supabase/tests/planning_shop_trips_contracts.sql
-- Round 3 Task 3 (20261207100200_planning_shop_trips): "I'm at the shop"
-- (one trip, at most one calm push) and "Done shopping" (one expense line).
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 100210.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.shop_pushes(p_user uuid) RETURNS int LANGUAGE sql AS $$
  SELECT count(*)::int FROM public.scheduled_notifications
  WHERE user_id = p_user AND source_key LIKE 'planning_shop:%' $$;

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('st1');
  v_a uuid; v_b uuid; v_e uuid; v_list uuid; v_plain uuid; v_tpl uuid; v_tlist uuid;
  v_hb uuid; v_hbx uuid; v jsonb; v2 jsonb; v_trip uuid; v_act timestamptz; v_ev int; v_n int;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  -- A zone where it is now daytime, so the push is not dropped for quiet
  -- hours whenever this runs (review fix I1).
  UPDATE public.users SET timezone = (
    SELECT 'Etc/GMT' || CASE WHEN n > 0 THEN '+' || n WHEN n < 0 THEN n::text ELSE '' END
      FROM generate_series(-12, 12) n
     WHERE extract(hour FROM now() AT TIME ZONE ('Etc/GMT' || CASE WHEN n > 0 THEN '+' || n WHEN n < 0 THEN n::text ELSE '' END))
           BETWEEN 11 AND 19
     LIMIT 1) WHERE id IN (v_a, v_b);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'st1 cat', 'groceries'), 'st1 weekly shop');
  UPDATE public.planning_entries SET currency = 'GHS' WHERE id = v_e;
  v_list := pg_temp.block(v_rel, v_e, 'st1 list', 'checklist', '{"title":"Shopping list","mode":"groceries"}');
  v_plain := pg_temp.block(v_rel, v_e, 'st1 plain');
  PERFORM pg_temp.item(v_rel, v_list, 'Milk', v_a);

  -- Kofi starts: one trip, one push to Ama with the fixed copy.
  SELECT last_activity_at INTO v_act FROM public.planning_entries WHERE id = v_e;
  SELECT count(*) INTO v_ev FROM public.planning_activity_events WHERE entry_id = v_e;
  PERFORM pg_temp.as_user(v_b);
  v := public.start_planning_shop_trip(v_list);
  v_trip := (v ->> 'id')::uuid;
  PERFORM pg_temp.want('shopper', v ->> 'shopper', v_b::text);
  PERFORM pg_temp.want('trip block', v ->> 'block_id', v_list::text);
  PERFORM pg_temp.want('target: this plan (no Home & bills yet)', v -> 'expense_target' ->> 'home_bills', 'false');
  PERFORM pg_temp.want('target entry', v -> 'expense_target' ->> 'entry_id', v_e::text);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('one push to Ama', pg_temp.shop_pushes(v_a)::text, '1');
  PERFORM pg_temp.want('none to Kofi', pg_temp.shop_pushes(v_b)::text, '0');
  PERFORM pg_temp.want('push body',
    (SELECT metadata ->> 'body' FROM public.scheduled_notifications WHERE user_id = v_a AND source_key LIKE 'planning_shop:%'),
    'Kofi''s at the shop. Anything to add?');
  PERFORM pg_temp.want('push title',
    (SELECT metadata ->> 'title' FROM public.scheduled_notifications WHERE user_id = v_a AND source_key LIKE 'planning_shop:%'),
    'Groceries');
  PERFORM pg_temp.want('push type',
    (SELECT metadata ->> 'type' FROM public.scheduled_notifications WHERE user_id = v_a AND source_key LIKE 'planning_shop:%'),
    'planning_entry');
  PERFORM pg_temp.want('no item text in push',
    (SELECT (metadata::text LIKE '%Milk%')::text FROM public.scheduled_notifications WHERE user_id = v_a AND source_key LIKE 'planning_shop:%'),
    'false');
  PERFORM pg_temp.want('no typed title in push',
    (SELECT (metadata::text LIKE '%weekly shop%')::text FROM public.scheduled_notifications WHERE user_id = v_a AND source_key LIKE 'planning_shop:%'),
    'false');
  PERFORM pg_temp.want('start does not touch the plan',
    ((SELECT last_activity_at FROM public.planning_entries WHERE id = v_e) = v_act)::text, 'true');
  PERFORM pg_temp.want('start records no activity',
    (SELECT count(*) FROM public.planning_activity_events WHERE entry_id = v_e)::text, v_ev::text);

  -- one_trip_one_push: Kofi again, then Ama: same trip, still one push.
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('kofi again same trip', public.start_planning_shop_trip(v_list) ->> 'id', v_trip::text);
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('ama joins same trip', public.start_planning_shop_trip(v_list) ->> 'id', v_trip::text);
  PERFORM pg_temp.want('block object shows trip', public.planning_v2_block_object(v_list) -> 'shop_trip' ->> 'id', v_trip::text);
  PERFORM pg_temp.want('plain list has no shop_trip', (public.planning_v2_block_object(v_plain) ? 'shop_trip')::text, 'false');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('still one push', (pg_temp.shop_pushes(v_a) + pg_temp.shop_pushes(v_b))::text, '1');

  -- Done without logging; second_trip_within_3h_silent.
  PERFORM pg_temp.as_user(v_b);
  v := public.end_planning_shop_trip(v_trip, NULL, false);
  PERFORM pg_temp.want('ended', v ->> 'ended', 'true');
  PERFORM pg_temp.want('no expense', coalesce(v ->> 'expense_item_id', 'null'), 'null');
  PERFORM pg_temp.want('block object: no open trip', public.planning_v2_block_object(v_list) ->> 'shop_trip', NULL);
  v := public.start_planning_shop_trip(v_list);
  PERFORM pg_temp.want('a new trip', ((v ->> 'id')::uuid <> v_trip)::text, 'true');
  v_trip := (v ->> 'id')::uuid;
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('second trip within 3h silent', pg_temp.shop_pushes(v_a)::text, '1');

  -- A trip from 7 h ago counts as closed and is replaced.
  UPDATE public.planning_shop_trips SET started_at = now() - interval '7 hours' WHERE id = v_trip;
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('stale trip hidden', public.planning_v2_block_object(v_list) ->> 'shop_trip', NULL);
  v := public.start_planning_shop_trip(v_list);
  PERFORM pg_temp.want('stale trip replaced', ((v ->> 'id')::uuid <> v_trip)::text, 'true');
  PERFORM pg_temp.want('ama is the shopper now', v ->> 'shopper', v_a::text);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('ama''s trip pushes kofi', pg_temp.shop_pushes(v_b)::text, '1');
  PERFORM pg_temp.want('stale trip closed at +6h',
    (SELECT (ended_at = started_at + interval '6 hours')::text FROM public.planning_shop_trips WHERE id = v_trip), 'true');
  v_trip := (v ->> 'id')::uuid;

  -- Done with a log, no Home & bills: a "Shopping" Expenses block in this plan.
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('zero total refused',
    pg_temp.err(format('SELECT public.end_planning_shop_trip(%L, 0, true)', v_trip)), 'planning:invalid_input');
  PERFORM pg_temp.want('null total refused',
    pg_temp.err(format('SELECT public.end_planning_shop_trip(%L, NULL, true)', v_trip)), 'planning:invalid_input');
  v := public.end_planning_shop_trip(v_trip, 4210, true);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('logged into this plan', v ->> 'expense_entry_id', v_e::text);
  SELECT count(*) INTO v_n FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
   WHERE b.entry_id = v_e AND b.block_type = 'expenses' AND b.payload ->> 'title' = 'Shopping'
     AND i.amount_minor = 4210 AND i.paid_by = v_a AND i.currency = 'GHS' AND i.text = 'st1 weekly shop'
     AND i.id = (v ->> 'expense_item_id')::uuid;
  PERFORM pg_temp.want('line in a new Shopping block', v_n::text, '1');
  -- end_twice_one_expense
  PERFORM pg_temp.as_user(v_b);
  v2 := public.end_planning_shop_trip(v_trip, 9999, true);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('retry returns the same', v2::text, v::text);
  SELECT count(*) INTO v_n FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
   WHERE b.entry_id = v_e AND b.block_type = 'expenses' AND i.deleted_at IS NULL;
  PERFORM pg_temp.want('still one line', v_n::text, '1');
  PERFORM pg_temp.want('audited',
    (SELECT count(*)::text FROM public.planning_expense_events WHERE item_id = (v ->> 'expense_item_id')::uuid), '1');

  -- With a Home & bills plan holding an Expenses block, the line goes there.
  v_hb := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'st1 hb', 'home_bills'), 'st1 this month');
  v_hbx := pg_temp.block(v_rel, v_hb, 'st1 bills', 'expenses', '{"title":"Bills"}');
  -- Muted: no push, but the trip starts. (The 3 h window has passed.)
  UPDATE public.planning_shop_trips SET started_at = started_at - interval '4 hours' WHERE entry_id = v_e;
  INSERT INTO public.planning_activity_mutes (user_id, entry_id) VALUES (v_a, v_e);
  PERFORM pg_temp.as_user(v_b);
  v := public.start_planning_shop_trip(v_list);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('muted: no push', pg_temp.shop_pushes(v_a)::text, '1');
  PERFORM pg_temp.want('target is Home & bills', v -> 'expense_target' ->> 'home_bills', 'true');
  PERFORM pg_temp.want('target entry hb', v -> 'expense_target' ->> 'entry_id', v_hb::text);
  PERFORM pg_temp.want('target block hb', v -> 'expense_target' ->> 'block_id', v_hbx::text);
  PERFORM pg_temp.want('target title', v -> 'expense_target' ->> 'title', 'st1 this month');
  PERFORM pg_temp.as_user(v_b);
  v2 := public.end_planning_shop_trip((v ->> 'id')::uuid, 1500, true);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('logged in Home & bills', v2 ->> 'expense_entry_id', v_hb::text);
  PERFORM pg_temp.want('line in Bills',
    (SELECT count(*)::text FROM public.planning_block_items WHERE block_id = v_hbx AND amount_minor = 1500 AND paid_by = v_b), '1');

  -- Quiet state (Spec 7): no push, trip starts.
  DELETE FROM public.planning_activity_mutes WHERE user_id = v_a;
  UPDATE public.planning_shop_trips SET started_at = started_at - interval '4 hours' WHERE entry_id = v_e;
  INSERT INTO public.quiet_states (user_id, kind, until) VALUES (v_a, 'hard_time', now() + interval '1 day');
  PERFORM pg_temp.as_user(v_b);
  v := public.start_planning_shop_trip(v_list);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('quiet: trip started', (v ->> 'id' IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('quiet: no push', pg_temp.shop_pushes(v_a)::text, '1');

  -- Refusals: a plain list, a template, an outsider.
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('plain list refused',
    pg_temp.err(format('SELECT public.start_planning_shop_trip(%L)', v_plain)), 'planning:invalid_input');
  PERFORM pg_temp.no_user();
  v_tpl := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'st1 tcat'), 'st1 tpl');
  UPDATE public.planning_entries SET is_template = true WHERE id = v_tpl;
  v_tlist := pg_temp.block(v_rel, v_tpl, 'st1 tlist', 'checklist', '{"mode":"groceries"}');
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('template refused',
    pg_temp.err(format('SELECT public.start_planning_shop_trip(%L)', v_tlist)), 'planning:invalid_input');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.couple('st1x');
  PERFORM pg_temp.as_user(pg_temp.a(pg_temp.id('st1x')));
  PERFORM pg_temp.want('outsider start',
    pg_temp.err(format('SELECT public.start_planning_shop_trip(%L)', v_list)), 'planning:not_found');
  PERFORM pg_temp.want('outsider end',
    pg_temp.err(format('SELECT public.end_planning_shop_trip(%L, NULL, false)', (v ->> 'id'))), 'planning:not_found');
  PERFORM pg_temp.want('unknown trip',
    pg_temp.err(format('SELECT public.end_planning_shop_trip(%L, NULL, false)', gen_random_uuid())), 'planning:not_found');
  PERFORM pg_temp.no_user();

  -- Grants.
  PERFORM pg_temp.want('anon cannot start',
    has_function_privilege('anon', 'public.start_planning_shop_trip(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('authenticated can start',
    has_function_privilege('authenticated', 'public.start_planning_shop_trip(uuid)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('authenticated can end',
    has_function_privilege('authenticated', 'public.end_planning_shop_trip(uuid, bigint, boolean)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('helper internal',
    has_function_privilege('authenticated', 'public.planning_v2_shop_trip_object(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('target helper internal',
    has_function_privilege('authenticated', 'public.planning_v2_shop_expense_target(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('table closed',
    has_table_privilege('authenticated', 'public.planning_shop_trips', 'SELECT')::text, 'false');
  PERFORM pg_temp.want('rls on',
    (SELECT relrowsecurity::text FROM pg_class WHERE oid = 'public.planning_shop_trips'::regclass), 'true');
END $$;

ROLLBACK;
\echo 'planning_shop_trips_contracts: PASS'
