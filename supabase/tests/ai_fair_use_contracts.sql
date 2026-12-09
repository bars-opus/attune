-- supabase/tests/ai_fair_use_contracts.sql
-- Subscriptions phase 1 (design §9): a per-person, per-feature daily AI
-- allowance, counted by the server; limits live in a server-side table.
BEGIN;
INSERT INTO auth.users (id) VALUES ('5b100000-0000-0000-0000-0000000000a1'), ('5b100000-0000-0000-0000-0000000000b2')
ON CONFLICT (id) DO NOTHING;
DO $$
DECLARE
  A constant uuid := '5b100000-0000-0000-0000-0000000000a1';
  B constant uuid := '5b100000-0000-0000-0000-0000000000b2';
  v_n int := 0;
BEGIN
  IF has_function_privilege('anon', 'public.reserve_ai_use(uuid,text)', 'EXECUTE')
     OR has_function_privilege('authenticated', 'public.reserve_ai_use(uuid,text)', 'EXECUTE')
     OR NOT has_function_privilege('service_role', 'public.reserve_ai_use(uuid,text)', 'EXECUTE')
     OR has_table_privilege('authenticated', 'public.ai_daily_use', 'SELECT')
     OR has_table_privilege('authenticated', 'public.ai_fair_use_limits', 'SELECT')
     OR has_table_privilege('anon', 'public.ai_fair_use_limits', 'SELECT') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: fair-use grants';
  END IF;
  IF (SELECT count(*) FROM public.feature_flags
      WHERE key IN ('subscriptions_enabled', 'subscriptions_accept_sandbox')) <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: subscription flags not seeded';
  END IF;
  IF (SELECT count(*) FROM public.ai_fair_use_limits WHERE feature IN
      ('ask_attune','ai_session','ai_together','journal_reflection','thirty_six_reflection',
       'healing_portrait','healing_post_mortem')) <> 7 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: fair-use limits not seeded';
  END IF;

  UPDATE public.ai_fair_use_limits SET daily_limit = 3 WHERE feature = 'healing_portrait';
  FOR i IN 1..4 LOOP
    IF public.reserve_ai_use(A, 'healing_portrait') THEN v_n := v_n + 1; END IF;
  END LOOP;
  IF v_n <> 3 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: % uses allowed, not 3', v_n; END IF;
  IF NOT public.reserve_ai_use(B, 'healing_portrait') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: one person''s use counted against another';
  END IF;
  IF NOT public.reserve_ai_use(A, 'ask_attune') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: one feature''s use counted against another';
  END IF;
  IF public.reserve_ai_use(A, 'nope') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: unknown feature allowed';
  END IF;
  IF public.reserve_ai_use(NULL, 'ask_attune') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: null user allowed';
  END IF;
  UPDATE public.ai_daily_use SET day = day - 1 WHERE user_id = A;
  IF NOT public.reserve_ai_use(A, 'healing_portrait') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: yesterday''s uses counted today';
  END IF;
END $$;
DO $$ BEGIN RAISE NOTICE 'ai_fair_use_contracts: all held'; END $$;
ROLLBACK;
