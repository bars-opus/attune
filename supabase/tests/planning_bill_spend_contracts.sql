-- supabase/tests/planning_bill_spend_contracts.sql
-- Home & bills v2 Task 5 (docs/superpowers/plans/2026-12-08-home-bills.md):
-- what went on bills in a period. Paid bill periods and top-ups by the day
-- they were for; one-off lines once paid, by the day they were ticked
-- (the caller's time zone); unpaid never; a deleted bill's past payments
-- still count. Members only; Expenses blocks only.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 102110.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.try(p_user uuid, p_sql text) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_m text;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  EXECUTE p_sql;
  PERFORM pg_temp.no_user();
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_m = MESSAGE_TEXT;
  PERFORM pg_temp.no_user();
  RETURN v_m;
END $$;
CREATE FUNCTION pg_temp.spend(p_user uuid, p_blk uuid, p_from date, p_to date) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.get_planning_bill_spend(p_blk, p_from, p_to);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
-- One line of the answer, by its text and currency, as "minor".
CREATE FUNCTION pg_temp.line(p jsonb, p_text text, p_cur text DEFAULT 'GHS') RETURNS text LANGUAGE sql AS $$
  SELECT l ->> 'minor' FROM jsonb_array_elements(p -> 'lines') l
  WHERE l ->> 'text' = p_text AND l ->> 'currency' = p_cur $$;
CREATE FUNCTION pg_temp.expense(p_rel uuid, p_blk uuid, p_label text, p_minor bigint, p_by uuid,
                                p_repeat jsonb DEFAULT NULL, p_topup boolean DEFAULT false,
                                p_checked timestamptz DEFAULT NULL, p_cur text DEFAULT 'GHS') RETURNS uuid LANGUAGE sql AS $$
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text, amount_minor, currency,
                                           paid_by, repeat_rule, topup, checked_at, checked_by)
  VALUES (pg_temp.id(p_label), p_rel, p_blk, 'm' || p_label, p_label, p_minor, p_cur, p_by, p_repeat, p_topup,
          p_checked, CASE WHEN p_checked IS NULL THEN NULL ELSE p_by END)
  RETURNING id $$;
CREATE FUNCTION pg_temp.paid(p_item uuid, p_due date, p_minor bigint, p_by uuid, p_cur text DEFAULT 'GHS')
RETURNS void LANGUAGE sql AS $$
  INSERT INTO public.planning_item_occurrences (item_id, due_date, done_by, amount_minor, currency, paid_by)
  VALUES (p_item, p_due, p_by, p_minor, p_cur, p_by) $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('bsp'); v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_o jsonb; v_r text;
        v_power uuid; v_water uuid; v_data uuid; v_tv uuid; v_list uuid;
        v_other uuid := pg_temp.couple('bsp2'); v_ob uuid;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (v_a, v_b);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'bsp bills', 'home_bills'), 'bsp plan');
  v_blk := pg_temp.block(v_rel, v_e, 'bsp exp', 'expenses');
  v_list := pg_temp.block(v_rel, v_e, 'bsp list', 'checklist');

  v_power := pg_temp.expense(v_rel, v_blk, 'Power', 30000, v_a, '{"freq":"monthly","anchor_day":15}');
  PERFORM pg_temp.paid(v_power, '2026-10-15', 30000, v_a);
  PERFORM pg_temp.paid(v_power, '2026-11-15', 32000, v_b);
  PERFORM pg_temp.paid(v_power, '2026-12-15', 34500, v_a);
  v_water := pg_temp.expense(v_rel, v_blk, 'Water', 8000, v_b, '{"freq":"quarterly","anchor_day":1}');
  PERFORM pg_temp.paid(v_water, '2026-10-01', 8000, v_b);
  v_data := pg_temp.expense(v_rel, v_blk, 'Data', 5000, v_a, NULL, true);
  PERFORM pg_temp.paid(v_data, '2026-12-03', 5000, v_a);
  PERFORM pg_temp.paid(v_data, '2026-12-09', 7000, v_b);
  -- One-offs: paid late on 30 Nov in Accra (still 30 Nov there); unpaid.
  PERFORM pg_temp.expense(v_rel, v_blk, 'Plumber', 12000, v_b, NULL, false, '2026-11-30T23:30:00Z');
  PERFORM pg_temp.expense(v_rel, v_blk, 'Bulbs', 900, v_a);
  -- Another currency, its own line.
  v_tv := pg_temp.expense(v_rel, v_blk, 'TV', 2000, v_a, '{"freq":"monthly","anchor_day":1}', false, NULL, 'USD');
  PERFORM pg_temp.paid(v_tv, '2026-12-01', 2000, v_a, 'USD');

  -- December.
  v_o := pg_temp.spend(v_a, v_blk, '2026-12-01', '2026-12-31');
  PERFORM pg_temp.want('dec power', pg_temp.line(v_o, 'Power'), '34500');
  PERFORM pg_temp.want('dec data (2 top-ups)', pg_temp.line(v_o, 'Data'), '12000');
  PERFORM pg_temp.want('dec water none', pg_temp.line(v_o, 'Water'), NULL);
  PERFORM pg_temp.want('dec plumber none', pg_temp.line(v_o, 'Plumber'), NULL);
  PERFORM pg_temp.want('dec tv usd', pg_temp.line(v_o, 'TV', 'USD'), '2000');
  PERFORM pg_temp.want('unpaid never', pg_temp.line(v_o, 'Bulbs'), NULL);
  PERFORM pg_temp.want('data by payer',
    (SELECT l -> 'by' FROM jsonb_array_elements(v_o -> 'lines') l WHERE l ->> 'text' = 'Data')::text,
    jsonb_build_object(v_a::text, 5000, v_b::text, 7000)::text);
  PERFORM pg_temp.want('highest first', v_o -> 'lines' -> 0 ->> 'text', 'Power');
  PERFORM pg_temp.want('item id', (SELECT l ->> 'item_id' FROM jsonb_array_elements(v_o -> 'lines') l
    WHERE l ->> 'text' = 'Power'), v_power::text);

  -- November: the one-off counts by its Accra day.
  v_o := pg_temp.spend(v_b, v_blk, '2026-11-01', '2026-11-30');
  PERFORM pg_temp.want('nov power', pg_temp.line(v_o, 'Power'), '32000');
  PERFORM pg_temp.want('nov plumber', pg_temp.line(v_o, 'Plumber'), '12000');

  -- The quarter Oct–Dec.
  v_o := pg_temp.spend(v_a, v_blk, '2026-10-01', '2026-12-31');
  PERFORM pg_temp.want('q4 power', pg_temp.line(v_o, 'Power'), '96500');
  PERFORM pg_temp.want('q4 water', pg_temp.line(v_o, 'Water'), '8000');
  PERFORM pg_temp.want('q4 power by', (SELECT l -> 'by' FROM jsonb_array_elements(v_o -> 'lines') l
    WHERE l ->> 'text' = 'Power')::text, jsonb_build_object(v_a::text, 64500, v_b::text, 32000)::text);

  -- A deleted bill's past payments still count.
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = v_power;
  v_o := pg_temp.spend(v_a, v_blk, '2026-12-01', '2026-12-31');
  PERFORM pg_temp.want('deleted still counts', pg_temp.line(v_o, 'Power'), '34500');

  -- Nothing in range: an empty list.
  v_o := pg_temp.spend(v_a, v_blk, '2025-01-01', '2025-01-31');
  PERFORM pg_temp.want('empty', (v_o -> 'lines')::text, '[]');

  -- Refusals: another couple, a checklist, a bad range.
  v_ob := pg_temp.block(v_other, pg_temp.entry(v_other, pg_temp.cat(v_other, 'bsp2 c'), 'bsp2 e'), 'bsp2 exp', 'expenses');
  v_r := pg_temp.try(pg_temp.a(v_other), format('SELECT public.get_planning_bill_spend(%L, %L, %L)',
    v_blk, '2026-12-01', '2026-12-31'));
  PERFORM pg_temp.want('other couple refused', (v_r LIKE '%not_found%')::text, 'true');
  v_r := pg_temp.try(v_a, format('SELECT public.get_planning_bill_spend(%L, %L, %L)',
    v_list, '2026-12-01', '2026-12-31'));
  PERFORM pg_temp.want('checklist refused', (v_r LIKE '%not_found%')::text, 'true');
  v_r := pg_temp.try(v_a, format('SELECT public.get_planning_bill_spend(%L, %L, %L)',
    v_blk, '2026-12-31', '2026-12-01'));
  PERFORM pg_temp.want('backwards range refused', (v_r LIKE '%invalid_input%')::text, 'true');
  v_r := pg_temp.try(v_a, format('SELECT public.get_planning_bill_spend(%L, %L, %L)',
    v_blk, '2020-01-01', '2026-12-31'));
  PERFORM pg_temp.want('over a year refused', (v_r LIKE '%invalid_input%')::text, 'true');
  v_r := pg_temp.try(NULL, format('SELECT public.get_planning_bill_spend(%L, %L, %L)',
    v_blk, '2026-12-01', '2026-12-31'));
  PERFORM pg_temp.want('signed out refused', (v_r <> '')::text, 'true');
END $$;

-- Grants: signed-in callers only.
SELECT pg_temp.want('anon cannot call',
  has_function_privilege('anon', 'public.get_planning_bill_spend(uuid, date, date)', 'EXECUTE')::text, 'false');
SELECT pg_temp.want('authenticated can call',
  has_function_privilege('authenticated', 'public.get_planning_bill_spend(uuid, date, date)', 'EXECUTE')::text, 'true');

ROLLBACK;
