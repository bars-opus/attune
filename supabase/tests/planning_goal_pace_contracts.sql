-- supabase/tests/planning_goal_pace_contracts.sql
-- The goal pace rule in SQL (plan 2026-12-03, Task 3):
-- planning_goal_behind_pace agrees with goal_pace.dart's PaceBehind on
-- every row of the seeded grid that
-- test/features/planning/planning_goal_pace_grid_test.dart writes, and is
-- closed to clients. One BEGIN ... ROLLBACK.
-- Run from the repo root (the \copy path is relative), only on
-- attune_spec3a (or a clone), after 20261203100200.
BEGIN;
CREATE TEMP TABLE pace_grid (done bigint, total bigint, started_on date, target_date date, today date, behind boolean);
\copy pace_grid FROM 'supabase/tests/fixtures/planning_goal_pace_grid.csv' WITH (FORMAT csv, HEADER true, NULL '')
DO $$
DECLARE n int; bad int;
BEGIN
  SELECT count(*) INTO n FROM pace_grid;
  IF n < 1500 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: grid has % rows', n; END IF;
  SELECT count(*) INTO bad FROM pace_grid g
   WHERE public.planning_goal_behind_pace(g.done, g.total, g.started_on, g.target_date, g.today) IS DISTINCT FROM g.behind;
  IF bad > 0 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: % rows differ from goal_pace.dart', bad; END IF;
  IF has_function_privilege('authenticated', 'public.planning_goal_behind_pace(bigint,bigint,date,date,date)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: pace helper open to clients';
  END IF;
  IF has_function_privilege('anon', 'public.planning_goal_behind_pace(bigint,bigint,date,date,date)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: pace helper open to anon';
  END IF;
END $$;
ROLLBACK;
\echo 'planning goal pace contracts: PASS'
