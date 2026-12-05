-- supabase/tests/planning_item_repeat_contracts.sql
-- Round 1 Task 4 (20261205100300_planning_item_repeat): a checklist item
-- can repeat (daily / weekly / monthly / chosen weekdays). Ticking it logs
-- an occurrence (who, when, for which date) and moves it to its next date,
-- unticked; a long-overdue item skips the missed dates. One BEGIN ...
-- ROLLBACK. attune_spec3a only, after 20261205100310.
\set ON_ERROR_STOP on
BEGIN;
\ir support/planning_r1_fixtures.sql

-- The pure next-date rule.
DO $$
BEGIN
  PERFORM pg_temp.want('daily',
    public.planning_next_due('{"freq":"daily"}', '2026-12-05', '2026-12-05')::text, '2026-12-06');
  PERFORM pg_temp.want('weekly',
    public.planning_next_due('{"freq":"weekly"}', '2026-12-01', '2026-12-03')::text, '2026-12-08');
  PERFORM pg_temp.want('test_repeat_skips_missed',
    public.planning_next_due('{"freq":"weekly"}', '2026-10-27', '2026-12-04')::text, '2026-12-08');
  PERFORM pg_temp.want('daily skips missed to today',
    public.planning_next_due('{"freq":"daily"}', '2026-11-01', '2026-12-04')::text, '2026-12-04');
  PERFORM pg_temp.want('weekdays Mon,Wed from Mon',
    public.planning_next_due('{"freq":"weekdays","days":[1,3]}', '2026-12-07', '2026-12-07')::text, '2026-12-09');
  PERFORM pg_temp.want('weekdays Mon,Wed from Wed',
    public.planning_next_due('{"freq":"weekdays","days":[1,3]}', '2026-12-09', '2026-12-09')::text, '2026-12-14');
  PERFORM pg_temp.want('weekdays Sun only',
    public.planning_next_due('{"freq":"weekdays","days":[7]}', '2026-12-07', '2026-12-07')::text, '2026-12-13');
  PERFORM pg_temp.want('monthly 31 -> Feb 28',
    public.planning_next_due('{"freq":"monthly","anchor_day":31}', '2027-01-31', '2027-01-31')::text, '2027-02-28');
  PERFORM pg_temp.want('monthly Feb 28 (anchor 31) -> Mar 31',
    public.planning_next_due('{"freq":"monthly","anchor_day":31}', '2027-02-28', '2027-02-28')::text, '2027-03-31');
  PERFORM pg_temp.want('monthly leap year',
    public.planning_next_due('{"freq":"monthly","anchor_day":31}', '2028-01-31', '2028-01-31')::text, '2028-02-29');
  PERFORM pg_temp.want('monthly 15 skips missed',
    public.planning_next_due('{"freq":"monthly","anchor_day":15}', '2026-08-15', '2026-12-04')::text, '2026-12-15');
END $$;

-- Saving and ticking.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('r1');
  v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_it uuid; v_plain uuid; v jsonb; v_op uuid := gen_random_uuid();
  v_today date := (now() AT TIME ZONE 'UTC')::date;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'r1 cat'), 'r1 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'r1 list');

  -- A repeat with no due date gets today (no zone known: UTC).
  v_it := pg_temp.item(v_rel, v_blk, 'Water the plants', v_a);
  v := pg_temp.upd(v_a, v_it, '{"repeat":{"freq":"weekly"}}');
  PERFORM pg_temp.want('repeat saved', v -> 'repeat_rule' ->> 'freq', 'weekly');
  PERFORM pg_temp.want('no date -> today', v ->> 'due_date', v_today::text);
  PERFORM pg_temp.want('no last_done yet', v ->> 'last_done', NULL);

  -- Monthly remembers its day.
  v := pg_temp.upd(v_a, v_it, '{"repeat":{"freq":"monthly"}}');
  PERFORM pg_temp.want('monthly anchor', v -> 'repeat_rule' ->> 'anchor_day', extract(day FROM v_today)::int::text);
  v := pg_temp.upd(v_a, v_it, '{"repeat":{"freq":"weekly"}}');

  -- Bad rules.
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('bad freq',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''x'', NULL, NULL, NULL, %L)',
      v_it, pg_temp.ver(v_it), '{"repeat":{"freq":"yearly"}}')), 'planning:invalid_input');
  PERFORM pg_temp.want('weekdays empty',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''x'', NULL, NULL, NULL, %L)',
      v_it, pg_temp.ver(v_it), '{"repeat":{"freq":"weekdays","days":[]}}')), 'planning:invalid_input');
  PERFORM pg_temp.want('weekdays 8',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''x'', NULL, NULL, NULL, %L)',
      v_it, pg_temp.ver(v_it), '{"repeat":{"freq":"weekdays","days":[1,8]}}')), 'planning:invalid_input');
  PERFORM pg_temp.want('weekdays duplicate',
    pg_temp.err(format('SELECT public.update_planning_block_item(%L, %s, ''x'', NULL, NULL, NULL, %L)',
      v_it, pg_temp.ver(v_it), '{"repeat":{"freq":"weekdays","days":[2,2]}}')), 'planning:invalid_input');
  PERFORM pg_temp.no_user();

  -- Kofi ticks it: an occurrence, the next week, still open.
  PERFORM pg_temp.as_user(v_b);
  v := public.set_planning_block_item_checked(v_it, true, v_op);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('stays open', v ->> 'checked_at', NULL);
  PERFORM pg_temp.want('next week', v ->> 'due_date', (v_today + 7)::text);
  PERFORM pg_temp.want('last_done by', v -> 'last_done' ->> 'by', v_b::text);
  PERFORM pg_temp.want('occurrence logged',
    (SELECT count(*)::text FROM public.planning_item_occurrences WHERE item_id = v_it AND due_date = v_today AND done_by = v_b), '1');

  -- The same op replayed (lost response): no second advance.
  PERFORM pg_temp.as_user(v_b);
  v := public.set_planning_block_item_checked(v_it, true, v_op);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('replay: still next week', v ->> 'due_date', (v_today + 7)::text);
  PERFORM pg_temp.want('replay: one occurrence',
    (SELECT count(*)::text FROM public.planning_item_occurrences WHERE item_id = v_it), '1');

  -- Long overdue: skips to the first date on or after today.
  UPDATE public.planning_block_items SET due_date = v_today - 35 WHERE id = v_it;
  PERFORM pg_temp.as_user(v_a);
  v := public.set_planning_block_item_checked(v_it, true, gen_random_uuid());
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('overdue skips missed', v ->> 'due_date', v_today::text);

  -- Repeat off: a tick is a plain tick again.
  v := pg_temp.upd(v_a, v_it, '{"repeat":null}');
  PERFORM pg_temp.want('repeat cleared', v ->> 'repeat_rule', NULL);
  PERFORM pg_temp.as_user(v_a);
  v := public.set_planning_block_item_checked(v_it, true, gen_random_uuid());
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('plain tick', (v ->> 'checked_at' IS NOT NULL)::text, 'true');

  -- A non-repeating item behaves as before.
  v_plain := pg_temp.item(v_rel, v_blk, 'Plain', v_a, v_today);
  PERFORM pg_temp.as_user(v_a);
  v := public.set_planning_block_item_checked(v_plain, true, gen_random_uuid());
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('plain item ticked', (v ->> 'checked_at' IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('plain item: no occurrence',
    (SELECT count(*)::text FROM public.planning_item_occurrences WHERE item_id = v_plain), '0');

  PERFORM pg_temp.want('occurrences closed to clients',
    has_table_privilege('authenticated', 'public.planning_item_occurrences', 'SELECT')::text, 'false');
END $$;

\echo 'planning_item_repeat_contracts: PASS'
ROLLBACK;
