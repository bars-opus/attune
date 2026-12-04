-- supabase/tests/planning_todos_read_contracts.sql
-- Planning to-dos, the read (plan 2026-12-03, Task 2): list_planning_todos
-- answers every open checklist item with an owner or a due date across the
-- couple's live plans (Decision 2), ordered by due date (none last), then
-- plan title, then the item's place; capped at 200 with "truncated"; with
-- the two members. Never another couple's, a stranger's, or an inactive
-- couple's. One BEGIN ... ROLLBACK.
-- Run only on attune_spec3a (or a clone), after 20261203100110.
BEGIN;
SET LOCAL TIME ZONE 'UTC';

CREATE FUNCTION pg_temp.id(p text) RETURNS uuid LANGUAGE sql IMMUTABLE AS $$
  SELECT ('3e3f' || substr(md5(p), 5))::uuid;   -- deterministic per label
$$;
CREATE FUNCTION pg_temp.as_user(p uuid) RETURNS void LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true) $$;
CREATE FUNCTION pg_temp.no_user() RETURNS void LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims', '', true) $$;
CREATE FUNCTION pg_temp.want(p_what text, p_got text, p_want text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF p_got IS DISTINCT FROM p_want THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % (got %, want %)', p_what, p_got, p_want;
  END IF;
END $$;
-- The todo ids, in order.
CREATE FUNCTION pg_temp.ids(p jsonb) RETURNS uuid[] LANGUAGE sql AS $$
  SELECT coalesce(array_agg((x->>'id')::uuid ORDER BY n), '{}')
  FROM jsonb_array_elements(p->'todos') WITH ORDINALITY AS t(x, n) $$;
CREATE FUNCTION pg_temp.list(p_user uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.list_planning_todos(pg_temp.id('ee01'));
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;

-- Users: Ama (a1) and Kofi (b2), a couple; Stranger (c3) and Dee (d4), another.
INSERT INTO auth.users (id) VALUES (pg_temp.id('a1')), (pg_temp.id('b2')), (pg_temp.id('c3')), (pg_temp.id('d4'));
INSERT INTO public.users (id, phone, display_name) VALUES
  (pg_temp.id('a1'), '+15558830001', 'Ama'),
  (pg_temp.id('b2'), '+15558830002', 'Kofi'),
  (pg_temp.id('c3'), '+15558830003', 'Stranger'),
  (pg_temp.id('d4'), '+15558830004', 'Dee');
INSERT INTO public.relationships (id, user_a, user_b, status, started_at, created_at) VALUES
  (pg_temp.id('ee01'), pg_temp.id('a1'), pg_temp.id('b2'), 'active', now(), now()),
  (pg_temp.id('ee02'), pg_temp.id('c3'), pg_temp.id('d4'), 'active', now(), now());

-- Fixtures. Plans: Lisbon, Accra (Trips); Paint the hall, Bills (Home);
-- a deleted, a done and an archived plan; one in a hidden category; a
-- template; another couple's plan.
DO $$
DECLARE
  a constant uuid := pg_temp.id('a1');
  b constant uuid := pg_temp.id('b2');
  v_rel constant uuid := pg_temp.id('ee01');
  v_icon text := (public.planning_v2_icons())[1];
  v_color text := (public.planning_v2_colors())[1];
BEGIN
  PERFORM pg_temp.as_user(a);
  PERFORM public.create_planning_category(pg_temp.id('ca01'), v_rel, 'Trips', v_icon, v_color);
  PERFORM public.create_planning_category(pg_temp.id('ca02'), v_rel, 'Home', v_icon, v_color);
  PERFORM public.create_planning_category(pg_temp.id('ca03'), v_rel, 'Secret', v_icon, v_color);
  PERFORM public.create_planning_entry(pg_temp.id('e1'), pg_temp.id('ca01'), 'Lisbon', false, 'GHS');
  PERFORM public.create_planning_entry(pg_temp.id('e8'), pg_temp.id('ca01'), 'Accra', false, 'GHS');
  PERFORM public.create_planning_entry(pg_temp.id('e2'), pg_temp.id('ca02'), 'Paint the hall', false, 'GHS');
  PERFORM public.create_planning_entry(pg_temp.id('e7'), pg_temp.id('ca02'), 'Bills', false, 'GHS');
  PERFORM public.create_planning_entry(pg_temp.id('e3'), pg_temp.id('ca01'), 'Deleted plan', false, 'GHS');
  PERFORM public.create_planning_entry(pg_temp.id('e4'), pg_temp.id('ca01'), 'Done plan', false, 'GHS');
  PERFORM public.create_planning_entry(pg_temp.id('e5'), pg_temp.id('ca01'), 'Archived plan', false, 'GHS');
  PERFORM public.create_planning_entry(pg_temp.id('e6'), pg_temp.id('ca03'), 'In hidden', false, 'GHS');
  PERFORM public.add_planning_block(pg_temp.id('b1'), pg_temp.id('e1'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b8'), pg_temp.id('e8'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b2'), pg_temp.id('e2'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b9'), pg_temp.id('e1'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b3'), pg_temp.id('e3'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b4'), pg_temp.id('e4'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b5'), pg_temp.id('e5'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b6'), pg_temp.id('e6'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('b7'), pg_temp.id('e7'), 'expenses', '{}'::jsonb, NULL, NULL, NULL);

  -- In: assigned with no date; dated with no owner; both.
  PERFORM public.add_planning_block_item(pg_temp.id('i1'), pg_temp.id('b1'), 'Book flights', NULL, a, NULL, NULL);
  PERFORM public.add_planning_block_item(pg_temp.id('i2'), pg_temp.id('b2'), 'Buy paint', NULL, NULL, DATE '2026-12-09', NULL);
  PERFORM public.add_planning_block_item(pg_temp.id('i3'), pg_temp.id('b1'), 'Pack bags', NULL, b, DATE '2026-12-05', NULL);
  -- Order: two in Accra on 12-09 (by place), before Paint the hall's.
  PERFORM public.add_planning_block_item(pg_temp.id('i4'), pg_temp.id('b8'), 'Exchange money', NULL, NULL, DATE '2026-12-09', NULL);
  PERFORM public.add_planning_block_item(pg_temp.id('i5'), pg_temp.id('b8'), 'Get a SIM', NULL, NULL, DATE '2026-12-09', NULL);

  -- Out.
  PERFORM public.add_planning_block_item(pg_temp.id('x1'), pg_temp.id('b1'), 'No owner no date', NULL, NULL, NULL, NULL);
  PERFORM public.add_planning_block_item(pg_temp.id('x2'), pg_temp.id('b1'), 'Checked', NULL, a, NULL, NULL);
  PERFORM public.add_planning_block_item(pg_temp.id('x3'), pg_temp.id('b1'), 'Deleted item', NULL, a, NULL, NULL);
  PERFORM public.add_planning_block_item(pg_temp.id('x4'), pg_temp.id('b9'), 'In a deleted block', NULL, a, NULL, NULL);
  PERFORM public.add_planning_block_item(pg_temp.id('x5'), pg_temp.id('b3'), 'In a deleted plan', NULL, a, NULL, NULL);
  PERFORM public.add_planning_block_item(pg_temp.id('x7'), pg_temp.id('b4'), 'In a done plan', NULL, a, NULL, NULL);
  PERFORM public.add_planning_block_item(pg_temp.id('x8'), pg_temp.id('b5'), 'In an archived plan', NULL, a, NULL, NULL);
  PERFORM public.add_planning_block_item(pg_temp.id('x9'), pg_temp.id('b6'), 'In a hidden category', NULL, a, NULL, NULL);
  PERFORM public.save_planning_rich_item(pg_temp.id('x10'), pg_temp.id('b7'), NULL,
    '{"label":"Rent","amount_minor":100,"due_date":"2026-12-10"}'::jsonb, NULL);
  PERFORM pg_temp.no_user();

  UPDATE public.planning_block_items SET sort_key = 'm' WHERE id = pg_temp.id('i4');
  UPDATE public.planning_block_items SET sort_key = 'n' WHERE id = pg_temp.id('i5');
  UPDATE public.planning_block_items SET checked_at = now(), checked_by = a WHERE id = pg_temp.id('x2');
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = pg_temp.id('x3');
  UPDATE public.planning_blocks SET deleted_at = now() WHERE id = pg_temp.id('b9');
  UPDATE public.planning_entries SET deleted_at = now() WHERE id = pg_temp.id('e3');
  UPDATE public.planning_entries SET status = 'done' WHERE id = pg_temp.id('e4');
  UPDATE public.planning_entries SET status = 'archived' WHERE id = pg_temp.id('e5');
  UPDATE public.planning_categories SET hidden_at = now() WHERE id = pg_temp.id('ca03');

  -- An item in the category's template (written directly).
  INSERT INTO public.planning_blocks (id, relationship_id, entry_id, block_type, sort_key)
  SELECT pg_temp.id('b10'), v_rel, e.id, 'checklist', 'zz'
    FROM public.planning_entries e
   WHERE e.category_id = pg_temp.id('ca02') AND e.is_template AND e.deleted_at IS NULL;
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text, assigned_to, due_date)
  VALUES (pg_temp.id('x6'), v_rel, pg_temp.id('b10'), 'a', 'In a template', a, DATE '2026-12-06');

  -- Another couple's item, dated and assigned.
  PERFORM pg_temp.as_user(pg_temp.id('c3'));
  PERFORM public.create_planning_category(pg_temp.id('ca04'), pg_temp.id('ee02'), 'Theirs', v_icon, v_color);
  PERFORM public.create_planning_entry(pg_temp.id('e9'), pg_temp.id('ca04'), 'Their plan', false, 'GHS');
  PERFORM public.add_planning_block(pg_temp.id('b11'), pg_temp.id('e9'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block_item(pg_temp.id('x11'), pg_temp.id('b11'), 'Theirs', NULL,
    pg_temp.id('c3'), DATE '2026-12-05', NULL);
  PERFORM pg_temp.no_user();
END $$;

-- R1 includes: assigned/no date, dated/no owner, both; across two
-- categories; with the category and the plan's title.
DO $$
DECLARE
  v jsonb := pg_temp.list(pg_temp.id('a1'));
  r jsonb;
BEGIN
  IF NOT pg_temp.ids(v) @> ARRAY[pg_temp.id('i1'), pg_temp.id('i2'), pg_temp.id('i3')] THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: R1 missing to-dos %', pg_temp.ids(v);
  END IF;
  SELECT x INTO r FROM jsonb_array_elements(v->'todos') x WHERE x->>'id' = pg_temp.id('i3')::text;
  PERFORM pg_temp.want('R1 text', r->>'text', 'Pack bags');
  PERFORM pg_temp.want('R1 assigned_to', r->>'assigned_to', pg_temp.id('b2')::text);
  PERFORM pg_temp.want('R1 due_date', r->>'due_date', '2026-12-05');
  PERFORM pg_temp.want('R1 entry_title', r->>'entry_title', 'Lisbon');
  PERFORM pg_temp.want('R1 entry_id', r->>'entry_id', pg_temp.id('e1')::text);
  PERFORM pg_temp.want('R1 block_id', r->>'block_id', pg_temp.id('b1')::text);
  PERFORM pg_temp.want('R1 version', (r->>'version' IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('R1 category.id', r->'category'->>'id', pg_temp.id('ca01')::text);
  PERFORM pg_temp.want('R1 category.name', r->'category'->>'name', 'Trips');
  PERFORM pg_temp.want('R1 category.icon', (r->'category'->>'icon' IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('R1 category.color', (r->'category'->>'color' IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('R1 category.seed_key present', (r->'category' ? 'seed_key')::text, 'true');
  SELECT x INTO r FROM jsonb_array_elements(v->'todos') x WHERE x->>'id' = pg_temp.id('i2')::text;
  PERFORM pg_temp.want('R1 second category', r->'category'->>'name', 'Home');
  PERFORM pg_temp.want('R1 no owner', r->>'assigned_to', NULL);
  SELECT x INTO r FROM jsonb_array_elements(v->'todos') x WHERE x->>'id' = pg_temp.id('i1')::text;
  PERFORM pg_temp.want('R1 no date', r->>'due_date', NULL);
END $$;

-- R2 excludes: no owner and no date; checked; deleted item; deleted
-- block; deleted plan; template; done plan; archived plan; hidden
-- category; an Expenses line with a due date; another couple's item.
DO $$
DECLARE
  v jsonb := pg_temp.list(pg_temp.id('b2'));
  v_out uuid[] := ARRAY[pg_temp.id('x1'), pg_temp.id('x2'), pg_temp.id('x3'), pg_temp.id('x4'),
    pg_temp.id('x5'), pg_temp.id('x6'), pg_temp.id('x7'), pg_temp.id('x8'), pg_temp.id('x9'),
    pg_temp.id('x10'), pg_temp.id('x11')];
BEGIN
  IF pg_temp.ids(v) && v_out THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: R2 excluded items present %',
      (SELECT array_agg(x) FROM unnest(pg_temp.ids(v)) x WHERE x = ANY(v_out));
  END IF;
  PERFORM pg_temp.want('R2 exactly the five', cardinality(pg_temp.ids(v))::text, '5');
  PERFORM pg_temp.want('R2 not truncated', v->>'truncated', 'false');
END $$;

-- R3 order: 12-05 < 12-09 < no date; ties by plan title, then place.
DO $$
DECLARE
  v jsonb := pg_temp.list(pg_temp.id('a1'));
BEGIN
  IF pg_temp.ids(v) <> ARRAY[pg_temp.id('i3'), pg_temp.id('i4'), pg_temp.id('i5'),
                             pg_temp.id('i2'), pg_temp.id('i1')] THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: R3 order %', pg_temp.ids(v);
  END IF;
END $$;

-- R5 members: both, with display names.
DO $$
DECLARE
  v jsonb := pg_temp.list(pg_temp.id('a1'));
BEGIN
  PERFORM pg_temp.want('R5 two members', jsonb_array_length(v->'members')::text, '2');
  PERFORM pg_temp.want('R5 names',
    (SELECT string_agg(m->>'display_name', ',' ORDER BY m->>'display_name')
       FROM jsonb_array_elements(v->'members') m), 'Ama,Kofi');
  PERFORM pg_temp.want('R5 ids present',
    (SELECT bool_and(m->>'id' IS NOT NULL) FROM jsonb_array_elements(v->'members') m)::text, 'true');
END $$;

-- R4 cap: 205 qualifying items -> 200 and truncated; 200 -> not truncated.
SAVEPOINT r4;
DO $$
DECLARE
  v jsonb;
BEGIN
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text, assigned_to)
  SELECT gen_random_uuid(), pg_temp.id('ee01'), pg_temp.id('b1'), 'z' || lpad(g::text, 4, '0'),
         'Cap ' || g, pg_temp.id('a1')
  FROM generate_series(1, 200) g;          -- with the five above: 205
  v := pg_temp.list(pg_temp.id('a1'));
  PERFORM pg_temp.want('R4 capped at 200', jsonb_array_length(v->'todos')::text, '200');
  PERFORM pg_temp.want('R4 truncated', v->>'truncated', 'true');
  UPDATE public.planning_block_items SET deleted_at = now()
   WHERE block_id = pg_temp.id('b1') AND text IN ('Cap 1', 'Cap 2', 'Cap 3', 'Cap 4', 'Cap 5');
  v := pg_temp.list(pg_temp.id('a1'));
  PERFORM pg_temp.want('R4 exactly 200', jsonb_array_length(v->'todos')::text, '200');
  PERFORM pg_temp.want('R4 200 not truncated', v->>'truncated', 'false');
END $$;
ROLLBACK TO SAVEPOINT r4;

-- R8 (final review I-1) bills: dated Home & bills Expenses lines are in
-- the list as kind 'bill' (the set the reminder job sends: same filters,
-- same recipient rule), checklist items as kind 'todo'. Never an undated,
-- paid, deleted line, one in a done, archived or put-away plan, in a
-- hidden Home & bills category, or another couple's. assigned_to is the
-- job's recipient: a member as is; anyone outside the couple reads as
-- unassigned (both partners, as rule 6 sends it).
SAVEPOINT r8;
DO $$
DECLARE
  a constant uuid := pg_temp.id('a1');
  b constant uuid := pg_temp.id('b2');
  v_rel constant uuid := pg_temp.id('ee01');
  v_bills uuid;
  v_their_bills uuid;
  v jsonb;
  r jsonb;
  v_out uuid[];
BEGIN
  PERFORM pg_temp.as_user(a);
  PERFORM public.get_planning_home(v_rel);
  SELECT id INTO v_bills FROM public.planning_categories
   WHERE relationship_id = v_rel AND seed_key = 'home_bills' AND deleted_at IS NULL;
  PERFORM public.create_planning_entry(pg_temp.id('h1'), v_bills, 'House', false, 'GHS');
  PERFORM public.create_planning_entry(pg_temp.id('h2'), v_bills, 'Old house', false, 'GHS');
  PERFORM public.create_planning_entry(pg_temp.id('h3'), v_bills, 'Archived house', false, 'GHS');
  PERFORM public.add_planning_block(pg_temp.id('hb1'), pg_temp.id('h1'), 'expenses', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('hb2'), pg_temp.id('h2'), 'expenses', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('hb3'), pg_temp.id('h3'), 'expenses', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.add_planning_block(pg_temp.id('hb4'), pg_temp.id('h1'), 'checklist', '{}'::jsonb, NULL, NULL, NULL);
  -- In: two dated lines (one later given to Kofi).
  PERFORM public.save_planning_rich_item(pg_temp.id('y1'), pg_temp.id('hb1'), NULL,
    '{"label":"Water","amount_minor":100,"due_date":"2026-12-11"}'::jsonb, NULL);
  PERFORM public.save_planning_rich_item(pg_temp.id('y8'), pg_temp.id('hb1'), NULL,
    '{"label":"Power","amount_minor":100,"due_date":"2026-12-12"}'::jsonb, NULL);
  -- Out: undated, paid, deleted; in a done plan; in an archived plan.
  PERFORM public.save_planning_rich_item(pg_temp.id('y2'), pg_temp.id('hb1'), NULL,
    '{"label":"No date","amount_minor":100}'::jsonb, NULL);
  PERFORM public.save_planning_rich_item(pg_temp.id('y3'), pg_temp.id('hb1'), NULL,
    '{"label":"Paid","amount_minor":100,"due_date":"2026-12-11"}'::jsonb, NULL);
  PERFORM public.save_planning_rich_item(pg_temp.id('y4'), pg_temp.id('hb1'), NULL,
    '{"label":"Deleted","amount_minor":100,"due_date":"2026-12-11"}'::jsonb, NULL);
  PERFORM public.save_planning_rich_item(pg_temp.id('y5'), pg_temp.id('hb2'), NULL,
    '{"label":"In a done plan","amount_minor":100,"due_date":"2026-12-11"}'::jsonb, NULL);
  PERFORM public.save_planning_rich_item(pg_temp.id('y7'), pg_temp.id('hb3'), NULL,
    '{"label":"In an archived plan","amount_minor":100,"due_date":"2026-12-11"}'::jsonb, NULL);
  -- A checklist item given to someone outside the couple.
  PERFORM public.add_planning_block_item(pg_temp.id('y9'), pg_temp.id('hb4'), 'Outsider task', NULL, NULL,
    DATE '2026-12-11', NULL);
  PERFORM pg_temp.no_user();
  UPDATE public.planning_block_items SET assigned_to = b WHERE id = pg_temp.id('y8');
  UPDATE public.planning_block_items SET assigned_to = pg_temp.id('c3') WHERE id = pg_temp.id('y9');
  UPDATE public.planning_block_items SET checked_at = now(), checked_by = a WHERE id = pg_temp.id('y3');
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = pg_temp.id('y4');
  UPDATE public.planning_entries SET status = 'done' WHERE id = pg_temp.id('h2');
  UPDATE public.planning_entries SET status = 'archived' WHERE id = pg_temp.id('h3');

  -- Another couple's Home & bills line, dated.
  PERFORM pg_temp.as_user(pg_temp.id('c3'));
  PERFORM public.get_planning_home(pg_temp.id('ee02'));
  SELECT id INTO v_their_bills FROM public.planning_categories
   WHERE relationship_id = pg_temp.id('ee02') AND seed_key = 'home_bills' AND deleted_at IS NULL;
  PERFORM public.create_planning_entry(pg_temp.id('h9'), v_their_bills, 'Their house', false, 'GHS');
  PERFORM public.add_planning_block(pg_temp.id('hb9'), pg_temp.id('h9'), 'expenses', '{}'::jsonb, NULL, NULL, NULL);
  PERFORM public.save_planning_rich_item(pg_temp.id('z1'), pg_temp.id('hb9'), NULL,
    '{"label":"Their rent","amount_minor":100,"due_date":"2026-12-11"}'::jsonb, NULL);
  PERFORM pg_temp.no_user();

  v_out := ARRAY[pg_temp.id('y2'), pg_temp.id('y3'), pg_temp.id('y4'), pg_temp.id('y5'),
                 pg_temp.id('y7'), pg_temp.id('z1'), pg_temp.id('x10')];
  FOREACH r IN ARRAY ARRAY[pg_temp.list(a), pg_temp.list(b)] LOOP
    v := r;
    IF NOT pg_temp.ids(v) @> ARRAY[pg_temp.id('y1'), pg_temp.id('y8'), pg_temp.id('y9')] THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: R8 dated bills missing %', pg_temp.ids(v);
    END IF;
    IF pg_temp.ids(v) && v_out THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: R8 excluded bills present %',
        (SELECT array_agg(x) FROM unnest(pg_temp.ids(v)) x WHERE x = ANY(v_out));
    END IF;
  END LOOP;

  v := pg_temp.list(a);
  SELECT x INTO r FROM jsonb_array_elements(v->'todos') x WHERE x->>'id' = pg_temp.id('y1')::text;
  PERFORM pg_temp.want('R8 bill kind', r->>'kind', 'bill');
  PERFORM pg_temp.want('R8 bill text', r->>'text', 'Water');
  PERFORM pg_temp.want('R8 bill due', r->>'due_date', '2026-12-11');
  PERFORM pg_temp.want('R8 bill unassigned (both)', r->>'assigned_to', NULL);
  PERFORM pg_temp.want('R8 bill plan', r->>'entry_id', pg_temp.id('h1')::text);
  PERFORM pg_temp.want('R8 bill block', r->>'block_id', pg_temp.id('hb1')::text);
  PERFORM pg_temp.want('R8 bill category', r->'category'->>'seed_key', 'home_bills');
  SELECT x INTO r FROM jsonb_array_elements(v->'todos') x WHERE x->>'id' = pg_temp.id('y8')::text;
  PERFORM pg_temp.want('R8 bill given to Kofi', r->>'assigned_to', b::text);
  SELECT x INTO r FROM jsonb_array_elements(v->'todos') x WHERE x->>'id' = pg_temp.id('y9')::text;
  PERFORM pg_temp.want('R8 outsider reads as unassigned', r->>'assigned_to', NULL);
  PERFORM pg_temp.want('R8 outsider item kind', r->>'kind', 'todo');
  SELECT x INTO r FROM jsonb_array_elements(v->'todos') x WHERE x->>'id' = pg_temp.id('i3')::text;
  PERFORM pg_temp.want('R8 checklist kind', r->>'kind', 'todo');
  -- Ordered with the to-dos by due date: 12-05 Pack bags, then 12-09s, then the bills.
  IF (SELECT array_position(pg_temp.ids(v), pg_temp.id('y1'))) < (SELECT array_position(pg_temp.ids(v), pg_temp.id('i2'))) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: R8 a 12-11 bill sorted before a 12-09 to-do %', pg_temp.ids(v);
  END IF;

  -- A hidden Home & bills category: no bills at all.
  UPDATE public.planning_categories SET hidden_at = now() WHERE id = v_bills;
  v := pg_temp.list(a);
  IF pg_temp.ids(v) && ARRAY[pg_temp.id('y1'), pg_temp.id('y8')] THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: R8 bills of a hidden category present';
  END IF;
  UPDATE public.planning_categories SET hidden_at = NULL WHERE id = v_bills;
  -- A put-away plan: its bills go.
  PERFORM pg_temp.as_user(a);
  PERFORM public.put_planning_entry_away(pg_temp.id('h1'));
  PERFORM pg_temp.no_user();
  v := pg_temp.list(a);
  IF pg_temp.ids(v) && ARRAY[pg_temp.id('y1'), pg_temp.id('y8')] THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: R8 bills of a put-away plan present';
  END IF;
END $$;
ROLLBACK TO SAVEPOINT r8;

-- R6 a stranger: not_found (never "exists"); signed-in members only.
DO $$
BEGIN
  BEGIN
    PERFORM pg_temp.list(pg_temp.id('c3'));
    RAISE EXCEPTION 'CONTRACT VIOLATED: R6 a stranger read the couple''s to-dos';
  EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE 'CONTRACT VIOLATED%' THEN RAISE; END IF;
    IF SQLERRM NOT LIKE '%not_found%' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: R6 stranger error was %', SQLERRM;
    END IF;
  END;
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('R6 anon',
    has_function_privilege('anon', 'public.list_planning_todos(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('R6 authenticated',
    has_function_privilege('authenticated', 'public.list_planning_todos(uuid)', 'EXECUTE')::text, 'true');
END $$;

-- R7 an inactive couple: inactive.
DO $$
BEGIN
  UPDATE public.relationships SET status = 'paused' WHERE id = pg_temp.id('ee01');
  BEGIN
    PERFORM pg_temp.list(pg_temp.id('a1'));
    RAISE EXCEPTION 'CONTRACT VIOLATED: R7 a paused couple read to-dos';
  EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE 'CONTRACT VIOLATED%' THEN RAISE; END IF;
    IF SQLERRM NOT LIKE '%inactive%' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: R7 paused error was %', SQLERRM;
    END IF;
  END;
  PERFORM pg_temp.no_user();
END $$;

ROLLBACK;
\echo 'planning todos read contracts: PASS'
