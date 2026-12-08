-- supabase/tests/planning_topups_contracts.sql
-- Home & bills v2 Task 4 (docs/superpowers/plans/2026-12-08-home-bills.md):
-- prepaid top-ups. An expense line can be a top-up: no repeat, no due
-- date. Top up writes one dated payment (amount, who paid) into the line's
-- history and sets the line's amount; idempotent per op; the split counts
-- top-ups, never the line itself; a plan copy keeps it a top-up.
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 102010.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.try(p_user uuid, p_sql text) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_h text; v_m text;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  EXECUTE p_sql;
  PERFORM pg_temp.no_user();
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_h = PG_EXCEPTION_HINT, v_m = MESSAGE_TEXT;
  PERFORM pg_temp.no_user();
  RETURN v_m || ' ' || coalesce(v_h, '');
END $$;
CREATE FUNCTION pg_temp.save(p_user uuid, p_id uuid, p_blk uuid, p_fields jsonb) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb; v_ver int;
BEGIN
  SELECT version INTO v_ver FROM public.planning_block_items WHERE id = p_id;
  PERFORM pg_temp.as_user(p_user);
  v := public.save_planning_rich_item(p_id, p_blk, v_ver, p_fields, NULL);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.topup(p_user uuid, p_id uuid, p_amount bigint, p_by uuid, p_op uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.add_planning_topup(p_id, p_amount, p_by, p_op);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.net(p_entry uuid) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(public.planning_v2_split_net(p_entry) ->> 'GHS', '0') $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('tup'); v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_o jsonb; v_r text;
        v_t uuid := pg_temp.id('tup power'); v_op uuid := gen_random_uuid(); v_ev int; v_sig text;
        v_other uuid := pg_temp.couple('tup2'); v_ob uuid;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (v_a, v_b);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'tup bills', 'home_bills'), 'tup plan');
  UPDATE public.planning_entries SET currency = 'GHS' WHERE id = v_e;
  v_blk := pg_temp.block(v_rel, v_e, 'tup exp', 'expenses');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.set_planning_entry_split(v_e, true);
  PERFORM pg_temp.no_user();

  v_o := pg_temp.save(v_a, v_t, v_blk, jsonb_build_object('label', 'Prepaid power', 'amount_minor', 20000,
    'paid_by', v_a, 'topup', true));
  PERFORM pg_temp.want('is a top-up', v_o ->> 'topup', 'true');
  PERFORM pg_temp.want('no due', v_o ->> 'due_date', NULL);
  PERFORM pg_temp.want('line not in split', pg_temp.net(v_e), '0');
  -- A top-up has no repeat and no due date.
  v_r := pg_temp.try(v_a, format('SELECT public.save_planning_rich_item(%L, %L, NULL, %L::jsonb, NULL)',
    gen_random_uuid(), v_blk, '{"label":"x","amount_minor":1,"topup":true,"repeat":{"freq":"monthly"}}'));
  PERFORM pg_temp.want('top-up with repeat refused', (v_r LIKE '%invalid_input%')::text, 'true');
  v_r := pg_temp.try(v_a, format('SELECT public.save_planning_rich_item(%L, %L, NULL, %L::jsonb, NULL)',
    gen_random_uuid(), v_blk, '{"label":"x","amount_minor":1,"topup":true,"due_date":"2027-01-01"}'));
  PERFORM pg_temp.want('top-up with due refused', (v_r LIKE '%invalid_input%')::text, 'true');
  v_r := pg_temp.try(v_a, format('SELECT public.save_planning_rich_item(%L, %L, NULL, %L::jsonb, NULL)',
    gen_random_uuid(), v_blk, '{"label":"x","amount_minor":1,"topup":"yes"}'));
  PERFORM pg_temp.want('top-up not a boolean refused', (v_r LIKE '%invalid_input%')::text, 'true');

  -- Top up: one payment, dated today (Accra), amount and payer; the line
  -- takes the amount; no activity event; the signal bumps; retry is one.
  v_ev := (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel);
  v_sig := coalesce((SELECT to_jsonb(s)::text FROM public.planning_change_signals s WHERE s.relationship_id = v_rel), '');
  v_o := pg_temp.topup(v_b, v_t, 15000, v_b, v_op);
  PERFORM pg_temp.want('line amount', v_o ->> 'amount_minor', '15000');
  PERFORM pg_temp.want('last done amount', v_o -> 'last_done' ->> 'amount_minor', '15000');
  PERFORM pg_temp.want('last done payer', v_o -> 'last_done' ->> 'paid_by', v_b::text);
  PERFORM pg_temp.want('dated today', v_o -> 'last_done' ->> 'due_date', public.planning_v2_local_today(v_b)::text);
  PERFORM pg_temp.want('one payment', (SELECT count(*)::text FROM public.planning_item_occurrences WHERE item_id = v_t), '1');
  PERFORM pg_temp.topup(v_b, v_t, 15000, v_b, v_op);
  PERFORM pg_temp.want('retry is one', (SELECT count(*)::text FROM public.planning_item_occurrences WHERE item_id = v_t), '1');
  PERFORM pg_temp.want('no activity', (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel)::text, v_ev::text);
  PERFORM pg_temp.want('signal bumped', (coalesce((SELECT to_jsonb(s)::text FROM public.planning_change_signals s WHERE s.relationship_id = v_rel), '') <> v_sig)::text, 'true');
  -- The split counts the top-up (Kofi paid 150; half is Ama's).
  PERFORM pg_temp.want('split counts top-up', pg_temp.net(v_e), '-7500');
  -- A second top-up the same day is its own payment.
  PERFORM pg_temp.topup(v_a, v_t, 5000, v_a, gen_random_uuid());
  PERFORM pg_temp.want('two payments', (SELECT count(*)::text FROM public.planning_item_occurrences WHERE item_id = v_t), '2');

  -- Refused: not a top-up, negative, a payer outside the couple, signed out.
  v_r := pg_temp.try(v_a, format('SELECT public.add_planning_topup(%L, -1, %L, %L)', v_t, v_a, gen_random_uuid()));
  PERFORM pg_temp.want('negative refused', (v_r LIKE '%invalid_input%')::text, 'true');
  v_ob := pg_temp.a(v_other);
  v_r := pg_temp.try(v_a, format('SELECT public.add_planning_topup(%L, 1, %L, %L)', v_t, v_ob, gen_random_uuid()));
  PERFORM pg_temp.want('outside payer refused', (v_r LIKE '%invalid_input%')::text, 'true');
  v_r := pg_temp.try(v_ob, format('SELECT public.add_planning_topup(%L, 1, %L, %L)', v_t, v_ob, gen_random_uuid()));
  PERFORM pg_temp.want('other couple refused', (v_r <> '')::text, 'true');
  PERFORM pg_temp.save(v_a, pg_temp.id('tup sofa'), v_blk, jsonb_build_object('label', 'Sofa', 'amount_minor', 1, 'paid_by', v_a));
  v_r := pg_temp.try(v_a, format('SELECT public.add_planning_topup(%L, 1, %L, %L)', pg_temp.id('tup sofa'), v_a, gen_random_uuid()));
  PERFORM pg_temp.want('one-off refused', (v_r LIKE '%invalid_input%')::text, 'true');

  -- A paid one-off made a top-up keeps its payment, in the history (review I3).
  DECLARE v_g uuid := pg_temp.id('tup gas'); v_n0 text;
  BEGIN
    PERFORM pg_temp.save(v_a, v_g, v_blk, jsonb_build_object('label', 'Gas', 'amount_minor', 30000, 'paid_by', v_b));
    PERFORM pg_temp.as_user(v_b);
    PERFORM public.set_planning_block_item_checked(v_g, true, gen_random_uuid(), NULL, NULL);
    PERFORM pg_temp.no_user();
    v_n0 := pg_temp.net(v_e);
    v_o := pg_temp.save(v_b, v_g, v_blk, jsonb_build_object('label', 'Gas', 'amount_minor', 30000, 'currency', 'GHS', 'paid_by', v_b, 'due_date', NULL, 'topup', true));
    PERFORM pg_temp.want('now a top-up', v_o ->> 'topup', 'true');
    PERFORM pg_temp.want('no longer ticked', v_o ->> 'checked_at', NULL);
    PERFORM pg_temp.want('payment kept', (SELECT amount_minor || ' ' || paid_by FROM public.planning_item_occurrences
      WHERE item_id = v_g), '30000 ' || v_b);
    PERFORM pg_temp.want('last top-up shows it', v_o -> 'last_done' ->> 'amount_minor', '30000');
    PERFORM pg_temp.want('split unchanged', pg_temp.net(v_e), v_n0);
  END;

  -- The budget never counts a top-up line's last amount (review minor 4):
  -- only the one-off Sofa (1) here.
  DECLARE v_bud uuid := pg_temp.block(v_rel, v_e, 'tup budget', 'budget');
  BEGIN
    PERFORM pg_temp.want('budget skips top-ups',
      (SELECT public.planning_v2_block_computed(b) ->> 'spent_minor' FROM public.planning_blocks b WHERE b.id = v_bud), '1');
  END;

  -- A retry is answered from its op id first, even after the line stopped
  -- being a top-up; a top-up moves the plan up Recent; amounts are capped
  -- (review minor 6).
  DECLARE v_op2 uuid := gen_random_uuid(); v_at timestamptz;
  BEGIN
    UPDATE public.planning_entries SET last_activity_at = now() - interval '1 day' WHERE id = v_e;
    v_at := (SELECT last_activity_at FROM public.planning_entries WHERE id = v_e);
    PERFORM pg_temp.topup(v_a, v_t, 100, v_a, v_op2);
    PERFORM pg_temp.want('recent moved', ((SELECT last_activity_at FROM public.planning_entries WHERE id = v_e) > v_at)::text, 'true');
    UPDATE public.planning_block_items SET topup = false WHERE id = v_t;
    v_r := pg_temp.try(v_a, format('SELECT public.add_planning_topup(%L, 100, %L, %L)', v_t, v_a, v_op2));
    PERFORM pg_temp.want('retry answered', v_r, '');
    UPDATE public.planning_block_items SET topup = true WHERE id = v_t;
    v_r := pg_temp.try(v_a, format('SELECT public.add_planning_topup(%L, 1000000000001, %L, %L)', v_t, v_a, gen_random_uuid()));
    PERFORM pg_temp.want('over cap refused', (v_r LIKE '%invalid_input%')::text, 'true');
  END;
END $$;

SET LOCAL ROLE anon;
DO $$ BEGIN
  PERFORM public.add_planning_topup(gen_random_uuid(), 1, gen_random_uuid(), gen_random_uuid());
  RAISE EXCEPTION 'CONTRACT VIOLATED: anon could call add_planning_topup';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;
RESET ROLE;
ROLLBACK;
