-- supabase/tests/planning_r6_fixes_contracts.sql
-- Round 6 final-review fixes (.superpowers/sdd/2026-12-05-planning-workspace-round6/final-review.md):
-- I1 a settled split stays settled when a line's repeat turns on or off (and
--    when the bills move turns lines monthly);
-- I2 the bills move converts only OPEN dated Home & bills lines; ticked
--    lines stay one-off; moved lines roll to the first month on/after today
--    with no paid months and no money;
-- M1 a pick list's kind never changes after it is made;
-- M3 renaming a choice option carries the rows' answers to the new name;
-- M4 duplicate names never block editing; the Baby move merges duplicates.
-- (No push for moved lines on day one is C5c in planning_reminders_job_contracts.sql.)
-- One BEGIN ... ROLLBACK. attune_spec3a only.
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
CREATE FUNCTION pg_temp.save_try(p_user uuid, p_id uuid, p_blk uuid, p_fields jsonb) RETURNS text LANGUAGE sql AS $$
  SELECT pg_temp.try(p_user, format('SELECT public.save_planning_rich_item(%L, %L, %s, %L::jsonb, NULL)',
    p_id, p_blk, coalesce((SELECT version::text FROM public.planning_block_items WHERE id = p_id), 'NULL'), p_fields)) $$;
CREATE FUNCTION pg_temp.blk_try(p_user uuid, p_blk uuid, p_payload jsonb) RETURNS text LANGUAGE sql AS $$
  SELECT pg_temp.try(p_user, format('SELECT public.update_planning_block(%L, %s, %L::jsonb, NULL, NULL)',
    p_blk, (SELECT version FROM public.planning_blocks WHERE id = p_blk), p_payload)) $$;
CREATE FUNCTION pg_temp.tick(p_user uuid, p_id uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.set_planning_block_item_checked(p_id, true, gen_random_uuid(), NULL);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.settle(p_user uuid, p_entry uuid) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.as_user(p_user);
  PERFORM public.settle_planning_split(p_entry);
  PERFORM pg_temp.no_user();
END $$;
CREATE FUNCTION pg_temp.bal(p_entry uuid) RETURNS text LANGUAGE sql AS $$
  SELECT public.planning_v2_split_balances(p_entry)::text $$;
CREATE FUNCTION pg_temp.view(p_user uuid, p_id uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.planning_v2_item_object(p_id);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;

-- I1: paid by A, settled to zero; repeat on -> still zero; repeat off -> still zero.
DO $$
DECLARE v_rel uuid := pg_temp.couple('fx1'); v_a uuid; v_b uuid; v_e uuid; v_blk uuid;
        v_pow uuid := pg_temp.id('fx1 power'); v_net uuid := pg_temp.id('fx1 net'); v_sofa uuid := pg_temp.id('fx1 sofa');
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (v_a, v_b);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'fx1 bills', 'home_bills'), 'fx1 plan');
  UPDATE public.planning_entries SET currency = 'GHS' WHERE id = v_e;
  v_blk := pg_temp.block(v_rel, v_e, 'fx1 exp', 'expenses');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.set_planning_entry_split(v_e, true);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.save(v_a, v_pow, v_blk, jsonb_build_object('label', 'Power', 'amount_minor', 1000, 'paid_by', v_a,
    'due_date', public.planning_v2_local_today(v_a) + 3));
  PERFORM pg_temp.save(v_a, v_sofa, v_blk, jsonb_build_object('label', 'Sofa', 'amount_minor', 400, 'paid_by', v_b));
  PERFORM pg_temp.want('owed before settling', (pg_temp.bal(v_e) <> '[]')::text, 'true');
  PERFORM pg_temp.settle(v_a, v_e);
  PERFORM pg_temp.want('settled', pg_temp.bal(v_e), '[]');
  PERFORM pg_temp.save(v_a, v_pow, v_blk, jsonb_build_object('label', 'Power', 'amount_minor', 1000, 'paid_by', v_a,
    'repeat', '{"freq":"monthly"}'::jsonb));
  PERFORM pg_temp.want('I1 repeat on keeps it settled', pg_temp.bal(v_e), '[]');
  PERFORM pg_temp.save(v_a, v_pow, v_blk, jsonb_build_object('label', 'Power', 'amount_minor', 1000, 'paid_by', v_a,
    'repeat', NULL));
  PERFORM pg_temp.want('I1 repeat off keeps it settled', pg_temp.bal(v_e), '[]');
  -- A paid line turned monthly: the month is recorded and still counts.
  PERFORM pg_temp.tick(v_a, v_pow);
  PERFORM pg_temp.want('a tick is not a balance change', pg_temp.bal(v_e), '[]');
  PERFORM pg_temp.save(v_a, v_pow, v_blk, jsonb_build_object('label', 'Power', 'amount_minor', 1000, 'paid_by', v_a,
    'repeat', '{"freq":"monthly"}'::jsonb));
  PERFORM pg_temp.want('I1 paid line on keeps it settled', pg_temp.bal(v_e), '[]');
  PERFORM pg_temp.want('I1 paid month recorded', (SELECT count(*)::text FROM public.planning_item_occurrences WHERE item_id = v_pow), '1');
  -- New money after the toggle still moves the balance (only the toggle is neutral).
  PERFORM pg_temp.save(v_a, v_net, v_blk, jsonb_build_object('label', 'Net', 'amount_minor', 600, 'paid_by', v_a));
  PERFORM pg_temp.want('I1 new money still counts', (pg_temp.bal(v_e)::jsonb -> 0 ->> 'minor'), '300');
  -- Never settled: the toggle is the plain rule (the open line leaves the split).
  UPDATE public.planning_entries SET split_settled_net = NULL WHERE id = v_e;
  PERFORM pg_temp.save(v_a, v_net, v_blk, jsonb_build_object('label', 'Net', 'amount_minor', 600, 'paid_by', v_a,
    'due_date', public.planning_v2_local_today(v_a) + 3, 'repeat', '{"freq":"monthly"}'::jsonb));
  PERFORM pg_temp.want('I1 no baseline stays null', (SELECT split_settled_net::text FROM public.planning_entries WHERE id = v_e), NULL);
END $$;

-- I2: the bills move.
DO $$
DECLARE v_rel uuid := pg_temp.couple('fx2'); v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_today date;
        v_fridge uuid; v_rent uuid; v_soon uuid; v_undated uuid; v_trip uuid; v_d date;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  UPDATE public.users SET timezone = 'Pacific/Auckland' WHERE id IN (v_a, v_b);
  v_today := public.planning_v2_local_today(v_a);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'fx2 bills', 'home_bills'), 'fx2 plan');
  UPDATE public.planning_entries SET currency = 'GHS', split_enabled = true WHERE id = v_e;
  v_blk := pg_temp.block(v_rel, v_e, 'fx2 exp', 'expenses');
  v_fridge := pg_temp.item(v_rel, v_blk, 'Fridge repair', v_a, '2026-03-14');
  UPDATE public.planning_block_items SET checked_at = '2026-03-14 10:00Z', checked_by = v_a,
         amount_minor = 5000, currency = 'GHS', paid_by = v_a WHERE id = v_fridge;
  v_rent := pg_temp.item(v_rel, v_blk, 'fx2 rent', v_a, (v_today - interval '3 months')::date);
  UPDATE public.planning_block_items SET amount_minor = 150000, currency = 'GHS', paid_by = v_a WHERE id = v_rent;
  v_soon := pg_temp.item(v_rel, v_blk, 'fx2 soon', v_a, v_today + 5);
  UPDATE public.planning_block_items SET amount_minor = 800, currency = 'GHS', paid_by = v_b WHERE id = v_soon;
  v_undated := pg_temp.item(v_rel, v_blk, 'fx2 undated', v_a);
  v_trip := pg_temp.item(v_rel, pg_temp.block(v_rel, pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'fx2 trips'), 'fx2 trip'),
    'fx2 trip exp', 'expenses'), 'fx2 trip line', v_a, v_today - 40);
  PERFORM pg_temp.settle(v_a, v_e);
  PERFORM pg_temp.want('fx2 settled', pg_temp.bal(v_e), '[]');
  PERFORM pg_temp.want('migrated two', public.planning_v2_migrate_bill_repeats()::text, '2');
  -- Paid "Fridge repair" 14 Mar stays one-off and untouched.
  PERFORM pg_temp.want('I2 fridge one-off', (SELECT coalesce(repeat_rule::text, 'none') || '|' || due_date || '|' || (checked_at IS NOT NULL)
    FROM public.planning_block_items WHERE id = v_fridge), 'none|2026-03-14|true');
  PERFORM pg_temp.want('I2 fridge no months', (SELECT count(*)::text FROM public.planning_item_occurrences WHERE item_id = v_fridge), '0');
  -- Open rent due 3 months ago: the next month on/after today, no paid months.
  v_d := (SELECT due_date FROM public.planning_block_items WHERE id = v_rent);
  PERFORM pg_temp.want('I2 rent monthly', (SELECT repeat_rule ->> 'freq' FROM public.planning_block_items WHERE id = v_rent), 'monthly');
  PERFORM pg_temp.want('I2 rent on/after today', (v_d >= v_today AND v_d < v_today + 32)::text, 'true');
  PERFORM pg_temp.want('I2 rent is the first such month', v_d::text,
    public.planning_next_due((SELECT repeat_rule FROM public.planning_block_items WHERE id = v_rent),
                             (v_today - interval '3 months')::date, v_today)::text);
  PERFORM pg_temp.want('I2 rent open', (SELECT (checked_at IS NULL)::text FROM public.planning_block_items WHERE id = v_rent), 'true');
  PERFORM pg_temp.want('I2 rent no paid months', (SELECT count(*)::text FROM public.planning_item_occurrences WHERE item_id = v_rent), '0');
  PERFORM pg_temp.want('I2 soon keeps its date', (SELECT due_date::text || '|' || (repeat_rule ->> 'freq') FROM public.planning_block_items WHERE id = v_soon),
    (v_today + 5)::text || '|monthly');
  PERFORM pg_temp.want('I2 no money added: still settled', pg_temp.bal(v_e), '[]');
  PERFORM pg_temp.want('undated untouched', (SELECT repeat_rule::text FROM public.planning_block_items WHERE id = v_undated), NULL);
  PERFORM pg_temp.want('other category untouched', (SELECT repeat_rule::text FROM public.planning_block_items WHERE id = v_trip), NULL);
  PERFORM pg_temp.want('second run', public.planning_v2_migrate_bill_repeats()::text, '0');
END $$;

-- M1: a pick list's kind is fixed.
DO $$
DECLARE v_rel uuid := pg_temp.couple('fx3'); v_a uuid; v_b uuid; v_e uuid; v_blk uuid := pg_temp.id('fx3 names');
        v_esi uuid := pg_temp.id('fx3 esi'); v_r text;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'fx3 baby', 'baby'), 'fx3 plan');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(v_blk, v_e, 'pick_list', '{"title":"Names we like","kind":"names"}', NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.save(v_a, v_esi, v_blk, '{"label":"Esi"}');
  v_r := pg_temp.blk_try(v_b, v_blk, '{"title":"Names we like","kind":"ideas"}');
  PERFORM pg_temp.want('M1 names -> ideas refused', (v_r LIKE '%invalid_input%' AND v_r LIKE '%kind%')::text, 'true');
  PERFORM pg_temp.want('M1 kind kept', (SELECT payload ->> 'kind' FROM public.planning_blocks WHERE id = v_blk), 'names');
  PERFORM pg_temp.want('M1 adder still hidden', pg_temp.view(v_b, v_esi) ->> 'created_by', NULL);
  PERFORM pg_temp.want('M1 title still editable', pg_temp.blk_try(v_b, v_blk, '{"title":"Our names","kind":"names"}'), '');
END $$;

-- M3: renaming an option in use carries the answers.
DO $$
DECLARE v_rel uuid := pg_temp.couple('fx4'); v_a uuid; v_e uuid; v_blk uuid := pg_temp.id('fx4 tbl');
        v_r1 uuid := pg_temp.id('fx4 r1'); v_r2 uuid := pg_temp.id('fx4 r2'); v_r3 uuid := pg_temp.id('fx4 r3'); v_r text;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'fx4 cat'), 'fx4 plan');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(v_blk, v_e, 'table',
    '{"title":"Guests","columns":[{"key":"c0","label":"Name","type":"text"},{"key":"c1","label":"RSVP","type":"choice","options":["Coming","Invited","Maybe"]}]}'::jsonb,
    NULL, NULL, NULL);
  PERFORM public.save_planning_rich_item(v_r1, v_blk, NULL, '{"cells":{"c0":"Ama","c1":"Coming"}}', NULL);
  PERFORM public.save_planning_rich_item(v_r2, v_blk, NULL, '{"cells":{"c0":"Kofi","c1":"Invited"}}', NULL);
  PERFORM public.save_planning_rich_item(v_r3, v_blk, NULL, '{"cells":{"c0":"Esi","c1":"Maybe"}}', NULL);
  PERFORM pg_temp.no_user();
  -- Coming -> Attending, and Invited <-> Maybe swapped in one save.
  v_r := pg_temp.blk_try(v_a, v_blk,
    '{"title":"Guests","columns":[{"key":"c0","label":"Name","type":"text"},{"key":"c1","label":"RSVP","type":"choice","options":["Attending","Maybe","Invited"]}],"renames":{"c1":{"Coming":"Attending","Invited":"Maybe","Maybe":"Invited"}}}');
  PERFORM pg_temp.want('M3 rename saved', v_r, '');
  PERFORM pg_temp.want('M3 rows keep their answer', (SELECT string_agg(cells ->> 'c1', ',' ORDER BY cells ->> 'c0')
    FROM public.planning_block_items WHERE block_id = v_blk), 'Attending,Invited,Maybe');
  PERFORM pg_temp.want('M3 renames not stored', (SELECT (payload ? 'renames')::text FROM public.planning_blocks WHERE id = v_blk), 'false');
  PERFORM pg_temp.want('M3 rows bumped', (SELECT min(version)::text FROM public.planning_block_items WHERE block_id = v_blk), '2');
  -- A rename to a name that isn't an option is refused.
  v_r := pg_temp.blk_try(v_a, v_blk,
    '{"title":"Guests","columns":[{"key":"c0","label":"Name","type":"text"},{"key":"c1","label":"RSVP","type":"choice","options":["Attending","Maybe","Invited"]}],"renames":{"c1":{"Attending":"Yes"}}}');
  PERFORM pg_temp.want('M3 bad target refused', (v_r LIKE '%invalid_input%')::text, 'true');
  v_r := pg_temp.blk_try(v_a, v_blk, '{"title":"Guests","columns":[{"key":"c0","label":"Name","type":"text"}],"renames":"x"}');
  PERFORM pg_temp.want('M3 bad shape refused', (v_r LIKE '%invalid_input%')::text, 'true');
END $$;

-- M4: duplicates never block editing; the change that makes one is refused.
DO $$
DECLARE v_rel uuid := pg_temp.couple('fx5'); v_a uuid; v_e uuid; v_blk uuid := pg_temp.id('fx5 names');
        v_one uuid; v_two uuid; v_o jsonb; v_r text;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'fx5 baby', 'baby'), 'fx5 plan');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(v_blk, v_e, 'pick_list', '{"title":"Names we like","kind":"names"}', NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  v_one := pg_temp.item(v_rel, v_blk, 'fx5 one', v_a);
  v_two := pg_temp.item(v_rel, v_blk, 'fx5 two', v_a);
  UPDATE public.planning_block_items SET text = 'Esi' WHERE id = v_one;
  UPDATE public.planning_block_items SET text = 'esi ' WHERE id = v_two;
  v_r := pg_temp.save_try(v_a, v_one, v_blk, '{"label":"Esi","note":"Born on Sunday"}');
  PERFORM pg_temp.want('M4 note on a duplicate', v_r, '');
  v_r := pg_temp.save_try(v_a, v_two, v_blk, '{"label":"Esi"}');
  PERFORM pg_temp.want('M4 tidy a duplicate (same name)', v_r, '');
  v_o := pg_temp.save(v_a, v_two, v_blk, '{"label":"Kofi"}');
  PERFORM pg_temp.want('M4 rename a duplicate away', v_o ->> 'text', 'Kofi');
  v_r := pg_temp.save_try(v_a, v_two, v_blk, '{"label":" esi"}');
  PERFORM pg_temp.want('M4 a new collision refused', (v_r LIKE '%duplicate%')::text, 'true');
END $$;

-- M4: the Baby move merges exact duplicates (hearts unioned, notes kept).
DO $$
DECLARE v_rel uuid := pg_temp.couple('fx6'); v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_x uuid; v_y uuid; v_z uuid; v_live uuid;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'fx6 baby', 'baby'), 'fx6 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'fx6 names', 'table',
    '{"title":"Names we like","columns":[{"key":"c0","label":"Name","type":"text"},{"key":"c1","label":"We both love it","type":"check"},{"key":"c2","label":"Meaning","type":"text"}]}');
  v_x := pg_temp.item(v_rel, v_blk, 'fx6 x');
  UPDATE public.planning_block_items SET text = NULL, cells = '{"c0":"Esi","c1":false,"c2":"Born on Sunday"}' WHERE id = v_x;
  v_y := pg_temp.item(v_rel, v_blk, 'fx6 y');
  UPDATE public.planning_block_items SET text = NULL, cells = '{"c0":" esi ","c1":true}' WHERE id = v_y;
  v_z := pg_temp.item(v_rel, v_blk, 'fx6 z');
  UPDATE public.planning_block_items SET text = NULL, cells = '{"c0":"Kwame"}' WHERE id = v_z;
  PERFORM pg_temp.want('moved', (public.planning_v2_move_baby_names() >= 1)::text, 'true');
  PERFORM pg_temp.want('M4 one Esi', (SELECT count(*)::text FROM public.planning_block_items
    WHERE block_id = v_blk AND deleted_at IS NULL AND lower(btrim(text)) = 'esi'), '1');
  v_live := (SELECT id FROM public.planning_block_items WHERE block_id = v_blk AND deleted_at IS NULL AND lower(btrim(text)) = 'esi');
  PERFORM pg_temp.want('M4 merged keeps the meaning', (SELECT notes FROM public.planning_block_items WHERE id = v_live), 'Meaning: Born on Sunday');
  PERFORM pg_temp.want('M4 hearts unioned', pg_temp.view(v_a, v_live) ->> 'matched', 'true');
  PERFORM pg_temp.want('M4 no hearts on the merged-away row', (SELECT count(*)::text FROM public.planning_item_likes
    WHERE item_id IN (v_x, v_y) AND item_id <> v_live), '0');
  PERFORM pg_temp.want('M4 Kwame kept', (SELECT count(*)::text FROM public.planning_block_items
    WHERE block_id = v_blk AND deleted_at IS NULL), '2');
END $$;

-- M2: a paid month names who PAID it, not who ticked it.
DO $$
DECLARE v_rel uuid := pg_temp.couple('fx7'); v_a uuid; v_b uuid; v_e uuid; v_blk uuid; v_rent uuid := pg_temp.id('fx7 rent'); v_o jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'fx7 bills', 'home_bills'), 'fx7 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'fx7 exp', 'expenses');
  PERFORM pg_temp.save(v_a, v_rent, v_blk, jsonb_build_object('label', 'Rent', 'amount_minor', 1000, 'paid_by', v_a,
    'due_date', '2026-12-01', 'repeat', '{"freq":"monthly"}'::jsonb));
  v_o := pg_temp.tick(v_b, v_rent);
  PERFORM pg_temp.want('M2 ticked by B', v_o -> 'last_done' ->> 'by', v_b::text);
  PERFORM pg_temp.want('M2 paid by A', v_o -> 'last_done' ->> 'paid_by', v_a::text);
END $$;

ROLLBACK;
