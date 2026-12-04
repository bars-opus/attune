-- supabase/tests/planning_todos_reminders_schema_contracts.sql
-- Planning to-dos and reminders, schema (plan 2026-12-03, Task 1): the two
-- opt-in columns on notification_settings (defaults, own row only), the
-- private reminder ledger (closed to clients), the planning_reminders flag
-- and the three partial indexes. One BEGIN ... ROLLBACK.
-- Run only on attune_spec3a (or a clone), after 20261203100010.
BEGIN;

CREATE FUNCTION pg_temp.id(p_n text) RETURNS uuid LANGUAGE sql AS $$
  SELECT ('3e3e0000-0000-0000-0000-0000000000' || p_n)::uuid;
$$;
CREATE FUNCTION pg_temp.as_user(p uuid) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM set_config('request.jwt.claim.sub', p::text, true);
  PERFORM set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true);
END $$;
CREATE FUNCTION pg_temp.want(p_what text, p_got text, p_want text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF p_got IS DISTINCT FROM p_want THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % (got %, want %)', p_what, p_got, p_want;
  END IF;
END $$;

-- The on_auth_user_created_notification_settings trigger makes the rows.
INSERT INTO auth.users (id, phone, phone_confirmed_at) VALUES
  (pg_temp.id('01'), '+15558820001', now()), (pg_temp.id('02'), '+15558820002', now());

-- S1 defaults: reminders on, goal nudges off.
DO $$
DECLARE
  v_todo text;
  v_goal text;
BEGIN
  SELECT planning_todo_reminders::text, planning_goal_nudges::text INTO v_todo, v_goal
    FROM public.notification_settings WHERE user_id = pg_temp.id('01');
  PERFORM pg_temp.want('S1 to-do reminders default on', v_todo, 'true');
  PERFORM pg_temp.want('S1 goal nudges default off', v_goal, 'false');
END $$;

-- S2 own row writable, the partner's not (RLS users_own_settings).
DO $$
DECLARE
  n int;
BEGIN
  PERFORM pg_temp.as_user(pg_temp.id('01'));
  UPDATE public.notification_settings SET planning_goal_nudges = true WHERE user_id = pg_temp.id('01');
  GET DIAGNOSTICS n = ROW_COUNT;
  PERFORM pg_temp.want('S2 own row', n::text, '1');
  UPDATE public.notification_settings SET planning_goal_nudges = true WHERE user_id = pg_temp.id('02');
  GET DIAGNOSTICS n = ROW_COUNT;
  PERFORM pg_temp.want('S2 partner row', n::text, '0');
  RESET ROLE;
END $$;

-- S3 the ledger is closed to clients; the service role writes it.
DO $$
DECLARE
  v_role text;
  v_priv text;
BEGIN
  -- Every client role x privilege pair (review M-9).
  FOR v_role, v_priv IN
    SELECT r, p FROM unnest(ARRAY['anon', 'authenticated']) r,
                     unnest(ARRAY['SELECT', 'INSERT', 'UPDATE', 'DELETE']) p LOOP
    PERFORM pg_temp.want('S3 ' || v_role || ' ' || v_priv,
      has_table_privilege(v_role, 'public.planning_reminder_log', v_priv)::text, 'false');
  END LOOP;
  PERFORM pg_temp.want('S3 service_role INSERT',
    has_table_privilege('service_role', 'public.planning_reminder_log', 'INSERT')::text, 'true');
  PERFORM pg_temp.want('S3 RLS on',
    (SELECT relrowsecurity FROM pg_class WHERE oid = 'public.planning_reminder_log'::regclass)::text, 'true');
END $$;

-- S4 the rollback switch is seeded on.
DO $$
BEGIN
  PERFORM pg_temp.want('S4 flag seeded on', public.feature_flag_on('planning_reminders')::text, 'true');
END $$;

-- S5 the partial indexes exist.
DO $$
BEGIN
  PERFORM pg_temp.want('S5 todo index',
    (to_regclass('public.planning_block_items_todo_idx') IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('S5 due index',
    (to_regclass('public.planning_block_items_due_open_idx') IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('S5 goal nudges index',
    (to_regclass('public.notification_settings_goal_nudges_idx') IS NOT NULL)::text, 'true');
END $$;

ROLLBACK;
\echo 'planning todos reminders schema contracts: PASS'
