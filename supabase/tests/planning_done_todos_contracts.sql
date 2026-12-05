-- supabase/tests/planning_done_todos_contracts.sql
-- The To-dos "Done" tab (plan 2026-12-04-todos-done-tab-tick-sequence,
-- Phase 1): list_planning_done_todos. The selection matrix (to-do rule,
-- ticked only, checklist only, liveness, the 30-day window), both
-- partners' ticks, order, cap 100 + truncated, assigned_to / checked_by
-- normalisation, shape, refusals, grants. One BEGIN ... ROLLBACK.
-- NOTE: now() is fixed for the whole transaction, so every time below is
-- relative to it. Run only on attune_spec3a (or a clone), after
-- 20261204200010.
\set ON_ERROR_STOP on
BEGIN;

CREATE FUNCTION pg_temp.id(p text) RETURNS uuid LANGUAGE sql IMMUTABLE AS $$
  SELECT ('d0e5' || substr(md5(p), 5))::uuid;   -- deterministic per label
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
-- The error a statement raises ('' when it succeeds).
CREATE FUNCTION pg_temp.err(p_sql text) RETURNS text LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE p_sql;
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  RETURN SQLERRM;
END $$;
-- A couple 'lbl': users lbl-a ("Ama Mensah") / lbl-b ("Kofi"), relationship lbl.
CREATE FUNCTION pg_temp.couple(p text) RETURNS uuid LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO auth.users (id) VALUES (pg_temp.id(p || '-a')), (pg_temp.id(p || '-b'));
  INSERT INTO public.users (id, phone, display_name) VALUES
    (pg_temp.id(p || '-a'), '+1558' || lpad((abs(hashtext(p || 'a')) % 10000000)::text, 7, '0'), 'Ama Mensah'),
    (pg_temp.id(p || '-b'), '+1558' || lpad((abs(hashtext(p || 'b')) % 10000000)::text, 7, '0'), 'Kofi');
  INSERT INTO public.relationships (id, user_a, user_b, status, started_at, created_at)
  VALUES (pg_temp.id(p), pg_temp.id(p || '-a'), pg_temp.id(p || '-b'), 'active', now(), now());
  RETURN pg_temp.id(p);
END $$;
CREATE FUNCTION pg_temp.a(p_rel uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT user_a FROM public.relationships WHERE id = p_rel $$;
CREATE FUNCTION pg_temp.b(p_rel uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT user_b FROM public.relationships WHERE id = p_rel $$;
-- Fixture rows, written directly (the RPCs' own rules are not under test).
CREATE FUNCTION pg_temp.cat(p_rel uuid, p_label text, p_seed text DEFAULT NULL) RETURNS uuid LANGUAGE sql AS $$
  INSERT INTO public.planning_categories (id, relationship_id, seed_key, name, icon, color, sort_key)
  VALUES (pg_temp.id(p_label), p_rel, p_seed, left(p_label, 40), 'star', 'teal', 'm')
  RETURNING id $$;
CREATE FUNCTION pg_temp.entry(p_rel uuid, p_cat uuid, p_label text) RETURNS uuid LANGUAGE sql AS $$
  INSERT INTO public.planning_entries (id, relationship_id, category_id, title)
  VALUES (pg_temp.id(p_label), p_rel, p_cat, p_label)
  RETURNING id $$;
CREATE FUNCTION pg_temp.block(p_rel uuid, p_entry uuid, p_label text, p_type text DEFAULT 'checklist') RETURNS uuid LANGUAGE sql AS $$
  INSERT INTO public.planning_blocks (id, relationship_id, entry_id, block_type, sort_key)
  VALUES (pg_temp.id(p_label), p_rel, p_entry, p_type, 'm')
  RETURNING id $$;
-- An item whose text is its label, ticked by p_by at p_at.
CREATE FUNCTION pg_temp.item(p_rel uuid, p_block uuid, p_label text, p_by uuid, p_at timestamptz,
                             p_owner uuid DEFAULT NULL, p_due date DEFAULT NULL) RETURNS uuid LANGUAGE sql AS $$
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text,
                                           checked_by, checked_at, assigned_to, due_date)
  VALUES (pg_temp.id(p_label), p_rel, p_block, 'm', p_label, p_by, p_at, p_owner, p_due)
  RETURNING id $$;
CREATE FUNCTION pg_temp.done(p_rel uuid, p_user uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.list_planning_done_todos(p_rel);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
-- The returned to-do texts, in the order returned, ','-joined.
CREATE FUNCTION pg_temp.texts(p jsonb) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(string_agg(t ->> 'text', ',' ORDER BY o), '')
  FROM jsonb_array_elements(p -> 'todos') WITH ORDINALITY AS x(t, o) $$;
-- The returned row with text p_text.
CREATE FUNCTION pg_temp.row_of(p jsonb, p_text text) RETURNS jsonb LANGUAGE sql AS $$
  SELECT t FROM jsonb_array_elements(p -> 'todos') t WHERE t ->> 'text' = p_text $$;

-- ---------------------------------------------------------------------------
-- T1 the selection matrix. Couple t1; times are minutes before t.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('t1');
  v_other uuid := pg_temp.couple('t1-other');
  v_a uuid; v_b uuid; v_x uuid := pg_temp.id('t1-stranger');
  v_cat uuid; v_todos uuid; v_bills uuid; v_del_cat uuid; v_hid_cat uuid;
  v_plan uuid; v_blk uuid; v_bill_blk uuid; v_e uuid; v_k uuid; v_todos_plan uuid; v_todos_blk uuid;
  v jsonb; t timestamptz := now() - interval '1 hour';
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  INSERT INTO auth.users (id) VALUES (v_x);
  INSERT INTO public.users (id, phone, display_name) VALUES (v_x, '+15589999991', 'Stranger');

  v_cat   := pg_temp.cat(v_rel, 't1 Ours');
  v_todos := pg_temp.cat(v_rel, 't1 To-dos', 'todos');
  v_bills := pg_temp.cat(v_rel, 't1 Home', 'home_bills');
  v_plan  := pg_temp.entry(v_rel, v_cat, 't1 This month');
  v_blk   := pg_temp.block(v_rel, v_plan, 't1 list');

  -- Returned: the three to-do kinds, both partners' ticks.
  PERFORM pg_temp.item(v_rel, v_blk, 'owner-a', v_a, t - interval '1 min', v_a);
  PERFORM pg_temp.item(v_rel, v_blk, 'owner-b', v_b, t - interval '2 min', v_b);
  PERFORM pg_temp.item(v_rel, v_blk, 'dated', v_a, t - interval '3 min', NULL, current_date);
  v_todos_plan := pg_temp.entry(v_rel, v_todos, 't1 This week');
  v_todos_blk  := pg_temp.block(v_rel, v_todos_plan, 't1 todos list');
  PERFORM pg_temp.item(v_rel, v_todos_blk, 'todos-cat', v_b, t - interval '4 min');
  -- In the To-dos category with a non-member owner: listed, owner normalised to null.
  PERFORM pg_temp.item(v_rel, v_todos_blk, 'todos-stranger-owner', v_a, t - interval '5 min', v_x);
  -- Ticked by a non-member (owner a member): listed, checked_by null.
  PERFORM pg_temp.item(v_rel, v_blk, 'stranger-tick', v_x, t - interval '6 min', v_a);
  -- Window edges: 29 days 23 hours in, exactly 30 days out.
  PERFORM pg_temp.item(v_rel, v_blk, 'in-29d', v_a, now() - interval '29 days 23 hours', v_a);
  PERFORM pg_temp.item(v_rel, v_blk, 'edge-30d', v_a, now() - interval '30 days', v_a);
  PERFORM pg_temp.item(v_rel, v_blk, 'old-31d', v_a, now() - interval '31 days', v_a);

  -- Not returned: open items.
  PERFORM pg_temp.item(v_rel, v_blk, 'open-owner', NULL, NULL, v_a);
  PERFORM pg_temp.item(v_rel, v_blk, 'open-dated', NULL, NULL, NULL, current_date);
  PERFORM pg_temp.item(v_rel, v_todos_blk, 'open-todos-cat', NULL, NULL);
  PERFORM pg_temp.item(v_rel, v_blk, 'unticked-since', v_a, t, v_a);
  UPDATE public.planning_block_items SET checked_at = NULL, checked_by = NULL WHERE id = pg_temp.id('unticked-since');
  -- Not to-dos.
  PERFORM pg_temp.item(v_rel, v_blk, 'plain', v_a, t);                          -- no owner/date/To-dos
  PERFORM pg_temp.item(v_rel, v_blk, 'owner-stranger', v_a, t, v_x);            -- owner not a member
  -- Deleted item.
  PERFORM pg_temp.item(v_rel, v_blk, 'deleted-item', v_a, t, v_a);
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = pg_temp.id('deleted-item');
  -- A bill: an Expenses line with a due date in Home & bills.
  v_e := pg_temp.entry(v_rel, v_bills, 't1 Bills');
  v_bill_blk := pg_temp.block(v_rel, v_e, 't1 bills block', 'expenses');
  PERFORM pg_temp.item(v_rel, v_bill_blk, 'bill', v_a, t, v_a, current_date);
  -- An expenses block in the To-dos category is still not a checklist.
  v_k := pg_temp.block(v_rel, v_todos_plan, 't1 todos expenses', 'expenses');
  PERFORM pg_temp.item(v_rel, v_k, 'todos-expenses', v_a, t, v_a, current_date);
  -- Deleted block.
  v_k := pg_temp.block(v_rel, v_plan, 't1 deleted block');
  PERFORM pg_temp.item(v_rel, v_k, 'deleted-block', v_a, t, v_a);
  UPDATE public.planning_blocks SET deleted_at = now() WHERE id = v_k;
  -- Deleted plan.
  v_e := pg_temp.entry(v_rel, v_cat, 't1 deleted plan');
  v_k := pg_temp.block(v_rel, v_e, 't1 deleted plan list');
  PERFORM pg_temp.item(v_rel, v_k, 'deleted-plan', v_a, t, v_a);
  UPDATE public.planning_entries SET deleted_at = now() WHERE id = v_e;
  -- Archived plan, done plan (non-active).
  v_e := pg_temp.entry(v_rel, v_cat, 't1 archived plan');
  v_k := pg_temp.block(v_rel, v_e, 't1 archived list');
  PERFORM pg_temp.item(v_rel, v_k, 'archived-plan', v_a, t, v_a);
  UPDATE public.planning_entries SET status = 'archived' WHERE id = v_e;
  v_e := pg_temp.entry(v_rel, v_cat, 't1 done plan');
  v_k := pg_temp.block(v_rel, v_e, 't1 done list');
  PERFORM pg_temp.item(v_rel, v_k, 'done-plan', v_a, t, v_a);
  UPDATE public.planning_entries SET status = 'done' WHERE id = v_e;
  -- Template (in the To-dos category, so only the template rule hides it).
  INSERT INTO public.planning_entries (id, relationship_id, category_id, title, is_template)
  VALUES (pg_temp.id('t1 template'), v_rel, v_todos, 't1 template', true);
  v_k := pg_temp.block(v_rel, pg_temp.id('t1 template'), 't1 template list');
  PERFORM pg_temp.item(v_rel, v_k, 'template', v_a, t, v_a);
  -- Deleted category, hidden category.
  v_del_cat := pg_temp.cat(v_rel, 't1 Gone');
  v_e := pg_temp.entry(v_rel, v_del_cat, 't1 gone plan');
  v_k := pg_temp.block(v_rel, v_e, 't1 gone list');
  PERFORM pg_temp.item(v_rel, v_k, 'deleted-cat', v_a, t, v_a);
  UPDATE public.planning_categories SET deleted_at = now() WHERE id = v_del_cat;
  v_hid_cat := pg_temp.cat(v_rel, 't1 Hidden');
  v_e := pg_temp.entry(v_rel, v_hid_cat, 't1 hidden plan');
  v_k := pg_temp.block(v_rel, v_e, 't1 hidden list');
  PERFORM pg_temp.item(v_rel, v_k, 'hidden-cat', v_a, t, v_a);
  UPDATE public.planning_categories SET hidden_at = now() WHERE id = v_hid_cat;
  -- Another couple's ticked to-do.
  v_k := pg_temp.block(v_other, pg_temp.entry(v_other, pg_temp.cat(v_other, 't1o Ours'), 't1o plan'), 't1o list');
  PERFORM pg_temp.item(v_other, v_k, 'other-couple', pg_temp.a(v_other), t, pg_temp.a(v_other));

  v := pg_temp.done(v_rel, v_b);
  PERFORM pg_temp.want('T1 ticked to-dos only, newest first', pg_temp.texts(v),
    'owner-a,owner-b,dated,todos-cat,todos-stranger-owner,stranger-tick,in-29d');
  PERFORM pg_temp.want('T1 shared view: A sees the same list', pg_temp.texts(pg_temp.done(v_rel, v_a)),
    pg_temp.texts(v));
  PERFORM pg_temp.want('T1 not truncated', v ->> 'truncated', 'false');
  PERFORM pg_temp.want('T1 top-level keys', (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v) k),
    'members,todos,truncated');
  PERFORM pg_temp.want('T1 row shape (owner-a)', pg_temp.row_of(v, 'owner-a')::text,
    jsonb_build_object('id', pg_temp.id('owner-a'), 'kind', 'todo', 'text', 'owner-a',
      'assigned_to', v_a, 'due_date', NULL, 'version',
      (SELECT version FROM public.planning_block_items WHERE id = pg_temp.id('owner-a')),
      'block_id', v_blk, 'entry_id', v_plan, 'entry_title', 't1 This month',
      'in_todos_category', false, 'checked_at', t - interval '1 min', 'checked_by', v_a,
      'category', jsonb_build_object('id', v_cat, 'name', 't1 Ours', 'icon', 'star',
                                     'color', 'teal', 'seed_key', NULL))::text);
  PERFORM pg_temp.want('T1 every row is kind todo',
    (SELECT string_agg(DISTINCT x ->> 'kind', ',') FROM jsonb_array_elements(v -> 'todos') x), 'todo');
  PERFORM pg_temp.want('T1 B''s tick says checked_by B', pg_temp.row_of(v, 'owner-b') ->> 'checked_by', v_b::text);
  PERFORM pg_temp.want('T1 dated: assigned_to null', coalesce(pg_temp.row_of(v, 'dated') ->> 'assigned_to', 'null'), 'null');
  PERFORM pg_temp.want('T1 dated: due_date', pg_temp.row_of(v, 'dated') ->> 'due_date', current_date::text);
  PERFORM pg_temp.want('T1 To-dos category flag + category',
    (pg_temp.row_of(v, 'todos-cat') ->> 'in_todos_category') || '|'
    || (pg_temp.row_of(v, 'todos-cat') -> 'category' ->> 'seed_key') || '|'
    || (pg_temp.row_of(v, 'todos-cat') ->> 'entry_id'), 'true|todos|' || v_todos_plan::text);
  PERFORM pg_temp.want('T1 non-member owner normalised to null',
    coalesce(pg_temp.row_of(v, 'todos-stranger-owner') ->> 'assigned_to', 'null'), 'null');
  PERFORM pg_temp.want('T1 non-member ticker normalised to null',
    coalesce(pg_temp.row_of(v, 'stranger-tick') ->> 'checked_by', 'null'), 'null');
  PERFORM pg_temp.want('T1 members (sorted by id, display names)', (v -> 'members')::text,
    (SELECT jsonb_agg(jsonb_build_object('id', u.id, 'display_name', u.display_name) ORDER BY u.id)
       FROM public.users u WHERE u.id IN (v_a, v_b))::text);
END $$;

-- ---------------------------------------------------------------------------
-- T2 cap 100 + truncated; order checked_at DESC, id.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('t2');
  v_a uuid; v_b uuid; v_blk uuid; v jsonb; i int; v_lo uuid; v_hi uuid;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_blk := pg_temp.block(v_rel, pg_temp.entry(v_rel, pg_temp.cat(v_rel, 't2 Ours'), 't2 plan'), 't2 list');

  v := pg_temp.done(v_rel, v_a);
  PERFORM pg_temp.want('T2 empty', v::text,
    jsonb_build_object('members', v -> 'members', 'todos', '[]'::jsonb, 'truncated', false)::text);

  FOR i IN 1..98 LOOP
    PERFORM pg_temp.item(v_rel, v_blk, 't2-' || lpad(i::text, 3, '0'), v_a, now() - make_interval(mins => i), v_a);
  END LOOP;
  -- Two ticks at the same moment, newest of all: ordered by id.
  PERFORM pg_temp.item(v_rel, v_blk, 't2-tie-x', v_b, now() - interval '10 seconds', v_b);
  PERFORM pg_temp.item(v_rel, v_blk, 't2-tie-y', v_b, now() - interval '10 seconds', v_b);
  v_lo := least(pg_temp.id('t2-tie-x'), pg_temp.id('t2-tie-y'));
  v_hi := greatest(pg_temp.id('t2-tie-x'), pg_temp.id('t2-tie-y'));

  v := pg_temp.done(v_rel, v_a);
  PERFORM pg_temp.want('T2 exactly 100: all listed', jsonb_array_length(v -> 'todos')::text, '100');
  PERFORM pg_temp.want('T2 exactly 100: not truncated', v ->> 'truncated', 'false');
  PERFORM pg_temp.want('T2 tie broken by id', (v -> 'todos' -> 0 ->> 'id') || ',' || (v -> 'todos' -> 1 ->> 'id'),
    v_lo::text || ',' || v_hi::text);
  PERFORM pg_temp.want('T2 then newest first', v -> 'todos' -> 2 ->> 'text', 't2-001');

  PERFORM pg_temp.item(v_rel, v_blk, 't2-099', v_a, now() - make_interval(mins => 99), v_a);
  v := pg_temp.done(v_rel, v_a);
  PERFORM pg_temp.want('T2 101: capped at 100', jsonb_array_length(v -> 'todos')::text, '100');
  PERFORM pg_temp.want('T2 101: truncated', v ->> 'truncated', 'true');
  PERFORM pg_temp.want('T2 101: the oldest is the one left out', v -> 'todos' -> 99 ->> 'text', 't2-098');
  PERFORM pg_temp.want('T2 strictly descending',
    (SELECT bool_and((a ->> 'checked_at')::timestamptz >= (b ->> 'checked_at')::timestamptz)::text
       FROM jsonb_array_elements(v -> 'todos') WITH ORDINALITY x(a, o)
       JOIN jsonb_array_elements(v -> 'todos') WITH ORDINALITY y(b, p) ON p = o + 1), 'true');
END $$;

-- ---------------------------------------------------------------------------
-- T3 refusals: non-member, signed out, inactive couple, archived chat.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('t3');
  v_other uuid := pg_temp.couple('t3-other');
BEGIN
  PERFORM pg_temp.as_user(pg_temp.a(v_other));
  PERFORM pg_temp.want('T3 non-member refused',
    pg_temp.err(format('SELECT public.list_planning_done_todos(%L)', v_rel)), 'planning:not_found');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('T3 signed out refused',
    pg_temp.err(format('SELECT public.list_planning_done_todos(%L)', v_rel)), 'planning:unauthenticated');
  UPDATE public.relationships SET status = 'paused' WHERE id = v_rel;
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM pg_temp.want('T3 inactive couple refused',
    pg_temp.err(format('SELECT public.list_planning_done_todos(%L)', v_rel)), 'planning:inactive');
  PERFORM pg_temp.no_user();
END $$;

-- ---------------------------------------------------------------------------
-- T4 shape + grants. STABLE also means it can never write (Postgres refuses
-- INSERT/UPDATE/DELETE inside a non-volatile function).
DO $$
DECLARE v_fn text := 'public.list_planning_done_todos(uuid)';
BEGIN
  PERFORM pg_temp.want('T4 STABLE SECURITY DEFINER returning jsonb',
    (SELECT provolatile::text || prosecdef::text || prorettype::regtype::text FROM pg_proc
      WHERE oid = v_fn::regprocedure), 'struejsonb');
  PERFORM pg_temp.want('T4 search_path pinned',
    (SELECT array_to_string(proconfig, ',') FROM pg_proc WHERE oid = v_fn::regprocedure), 'search_path=public');
  PERFORM pg_temp.want('T4 authenticated executes',
    has_function_privilege('authenticated', v_fn, 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('T4 anon cannot execute',
    has_function_privilege('anon', v_fn, 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('T4 no PUBLIC execute',
    coalesce((SELECT bool_or(a.grantee = 0) FROM pg_proc p, aclexplode(p.proacl) a
     WHERE p.oid = v_fn::regprocedure), false)::text, 'false');
  PERFORM pg_temp.want('T4 the ticked-items index exists',
    (SELECT count(*) FROM pg_indexes WHERE schemaname = 'public'
      AND indexname = 'planning_block_items_checked_idx')::text, '1');
END $$;

-- A real call as anon is refused by the grant, before the function runs.
SET LOCAL ROLE anon;
DO $$
BEGIN
  PERFORM public.list_planning_done_todos('d0e50000-0000-0000-0000-000000000000'::uuid);
  RAISE EXCEPTION 'CONTRACT VIOLATED: T4 anon executed list_planning_done_todos';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END $$;
RESET ROLE;

DO $$ BEGIN RAISE NOTICE 'planning_done_todos_contracts: PASS'; END $$;
ROLLBACK;
