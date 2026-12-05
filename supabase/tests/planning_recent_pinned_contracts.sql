-- supabase/tests/planning_recent_pinned_contracts.sql
-- Recent keeps pinned plans on top (20261204300000_planning_recent_pinned):
-- list_planning_recent returns `pinned` on the first page only, newest pin
-- first, with the entries' shape (category included), and leaves pinned
-- plans out of the paged `entries`. Exclusions (archived, deleted, deleted
-- or hidden category, another couple), paging over the rest, refusals,
-- grants. One BEGIN ... ROLLBACK. Run only on attune_spec3a (or a clone),
-- after 20261204300010.
\set ON_ERROR_STOP on
BEGIN;

CREATE FUNCTION pg_temp.id(p text) RETURNS uuid LANGUAGE sql IMMUTABLE AS $$
  SELECT ('d0e6' || substr(md5(p), 5))::uuid;   -- deterministic per label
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
-- A couple 'lbl': users lbl-a / lbl-b, relationship lbl.
CREATE FUNCTION pg_temp.couple(p text) RETURNS uuid LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO auth.users (id) VALUES (pg_temp.id(p || '-a')), (pg_temp.id(p || '-b'));
  INSERT INTO public.users (id, phone, display_name) VALUES
    (pg_temp.id(p || '-a'), '+1559' || lpad((abs(hashtext(p || 'a')) % 10000000)::text, 7, '0'), 'Ama Mensah'),
    (pg_temp.id(p || '-b'), '+1559' || lpad((abs(hashtext(p || 'b')) % 10000000)::text, 7, '0'), 'Kofi');
  INSERT INTO public.relationships (id, user_a, user_b, status, started_at, created_at)
  VALUES (pg_temp.id(p), pg_temp.id(p || '-a'), pg_temp.id(p || '-b'), 'active', now(), now());
  RETURN pg_temp.id(p);
END $$;
CREATE FUNCTION pg_temp.a(p_rel uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT user_a FROM public.relationships WHERE id = p_rel $$;
CREATE FUNCTION pg_temp.b(p_rel uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT user_b FROM public.relationships WHERE id = p_rel $$;
-- Fixture rows, written directly (the RPCs' own rules are not under test).
CREATE FUNCTION pg_temp.cat(p_rel uuid, p_label text) RETURNS uuid LANGUAGE sql AS $$
  INSERT INTO public.planning_categories (id, relationship_id, name, icon, color, sort_key)
  VALUES (pg_temp.id(p_label), p_rel, left(p_label, 40), 'star', 'teal', 'm')
  RETURNING id $$;
-- A plan last active p_mins minutes ago, pinned p_pin_mins minutes ago (or not).
CREATE FUNCTION pg_temp.entry(p_rel uuid, p_cat uuid, p_label text, p_mins int,
                              p_pin_mins int DEFAULT NULL) RETURNS uuid LANGUAGE sql AS $$
  INSERT INTO public.planning_entries (id, relationship_id, category_id, title, last_activity_at, pinned_at)
  VALUES (pg_temp.id(p_label), p_rel, p_cat, p_label, now() - make_interval(mins => p_mins),
          CASE WHEN p_pin_mins IS NULL THEN NULL ELSE now() - make_interval(mins => p_pin_mins) END)
  RETURNING id $$;
CREATE FUNCTION pg_temp.recent(p_rel uuid, p_user uuid, p_cursor jsonb DEFAULT NULL, p_limit int DEFAULT 30)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.list_planning_recent(p_rel, (p_cursor ->> 'at')::timestamptz, (p_cursor ->> 'id')::uuid, p_limit);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
-- The titles of an array, in order, ','-joined.
CREATE FUNCTION pg_temp.titles(p jsonb) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(string_agg(t ->> 'title', ',' ORDER BY o), '')
  FROM jsonb_array_elements(p) WITH ORDINALITY AS x(t, o) $$;

-- ---------------------------------------------------------------------------
-- T1 first page: pinned split out, order, exclusions, shape.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('t1');
  v_other uuid := pg_temp.couple('t1-other');
  v_cat uuid; v_cat2 uuid; v_gone uuid; v_hid uuid; v_e uuid;
  v jsonb; v_row jsonb;
BEGIN
  v_cat  := pg_temp.cat(v_rel, 't1 Ours');
  v_cat2 := pg_temp.cat(v_rel, 't1 Trips');
  v_gone := pg_temp.cat(v_rel, 't1 Gone');
  v_hid  := pg_temp.cat(v_rel, 't1 Hidden');

  -- Unpinned, by activity: u1 newest.
  PERFORM pg_temp.entry(v_rel, v_cat, 'u1', 1);
  PERFORM pg_temp.entry(v_rel, v_cat2, 'u2', 2);
  PERFORM pg_temp.entry(v_rel, v_cat, 'u3', 3);
  -- Pinned (oldest activity, so activity order alone would put them last):
  -- p-new pinned 1 min ago, p-mid 5, p-old 10, across two categories.
  PERFORM pg_temp.entry(v_rel, v_cat, 'p-old', 100, 10);
  PERFORM pg_temp.entry(v_rel, v_cat2, 'p-new', 200, 1);
  PERFORM pg_temp.entry(v_rel, v_cat, 'p-mid', 300, 5);
  -- Pinned and done: still listed (Recent shows done plans).
  v_e := pg_temp.entry(v_rel, v_cat, 'p-done', 400, 7);
  UPDATE public.planning_entries SET status = 'done' WHERE id = v_e;
  -- Pinned but put away (archived): in neither list.
  v_e := pg_temp.entry(v_rel, v_cat, 'p-archived', 0, 0);
  UPDATE public.planning_entries SET status = 'archived' WHERE id = v_e;
  -- Pinned but deleted: in neither list.
  v_e := pg_temp.entry(v_rel, v_cat, 'p-deleted', 0, 0);
  UPDATE public.planning_entries SET deleted_at = now() WHERE id = v_e;
  -- Pinned in a deleted / hidden category: in neither list.
  PERFORM pg_temp.entry(v_rel, v_gone, 'p-gone-cat', 0, 0);
  UPDATE public.planning_categories SET deleted_at = now() WHERE id = v_gone;
  PERFORM pg_temp.entry(v_rel, v_hid, 'p-hidden-cat', 0, 0);
  UPDATE public.planning_categories SET hidden_at = now() WHERE id = v_hid;
  -- Template: never in either list (and a template can't be pinned at all).
  INSERT INTO public.planning_entries (id, relationship_id, category_id, title, is_template)
  VALUES (pg_temp.id('t1 template'), v_rel, v_cat, 't1 template', true);
  PERFORM pg_temp.want('T1 a template cannot be pinned',
    CASE WHEN pg_temp.err(format('UPDATE public.planning_entries SET pinned_at = now() WHERE id = %L',
      pg_temp.id('t1 template'))) = '' THEN 'allowed' ELSE 'refused' END, 'refused');
  -- Another couple's pinned plan.
  PERFORM pg_temp.entry(v_other, pg_temp.cat(v_other, 't1o Ours'), 'other-couple', 0, 0);

  v := pg_temp.recent(v_rel, pg_temp.b(v_rel));
  PERFORM pg_temp.want('T1 top-level keys', (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v) k),
    'entries,next_cursor,pinned');
  PERFORM pg_temp.want('T1 pinned: newest pin first, filters applied', pg_temp.titles(v -> 'pinned'),
    'p-new,p-mid,p-done,p-old');
  PERFORM pg_temp.want('T1 entries: unpinned only, by activity', pg_temp.titles(v -> 'entries'),
    'u1,u2,u3');
  PERFORM pg_temp.want('T1 no more pages', v ->> 'next_cursor', NULL);
  PERFORM pg_temp.want('T1 A sees the same', pg_temp.recent(v_rel, pg_temp.a(v_rel))::text, v::text);

  -- A pinned item has exactly an entries item's shape: summary + category.
  v_row := (SELECT t FROM jsonb_array_elements(v -> 'pinned') t WHERE t ->> 'title' = 'p-new');
  PERFORM pg_temp.want('T1 pinned row shape', v_row::text,
    (public.planning_v2_entry_summary(pg_temp.id('p-new')) || jsonb_build_object('category',
      jsonb_build_object('id', v_cat2, 'name', 't1 Trips', 'icon', 'star', 'color', 'teal')))::text);
  PERFORM pg_temp.want('T1 pinned row says pinned', v_row ->> 'pinned', 'true');
  PERFORM pg_temp.want('T1 same keys as an entries row',
    (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v_row) k),
    (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v -> 'entries' -> 0) k));

  -- Same pinned_at: tie broken by id DESC.
  UPDATE public.planning_entries SET pinned_at = now() - interval '1 min' WHERE id = pg_temp.id('p-mid');
  v := pg_temp.recent(v_rel, pg_temp.a(v_rel));
  PERFORM pg_temp.want('T1 pin tie broken by id DESC',
    (v -> 'pinned' -> 0 ->> 'id') || ',' || (v -> 'pinned' -> 1 ->> 'id'),
    greatest(pg_temp.id('p-mid'), pg_temp.id('p-new'))::text || ','
      || least(pg_temp.id('p-mid'), pg_temp.id('p-new'))::text);

  -- Unpin: back among the entries at its activity position.
  UPDATE public.planning_entries SET pinned_at = NULL WHERE id = pg_temp.id('p-old');
  v := pg_temp.recent(v_rel, pg_temp.a(v_rel));
  PERFORM pg_temp.want('T1 unpinned leaves pinned', (pg_temp.titles(v -> 'pinned') LIKE '%p-old%')::text, 'false');
  PERFORM pg_temp.want('T1 unpinned returns by activity', pg_temp.titles(v -> 'entries'), 'u1,u2,u3,p-old');

  -- A couple with no pins: pinned is [].
  v := pg_temp.recent(v_other, pg_temp.a(v_other));
  PERFORM pg_temp.want('T1 other couple sees only its own', pg_temp.titles(v -> 'pinned'), 'other-couple');
  PERFORM pg_temp.want('T1 other couple: entries empty', (v -> 'entries')::text, '[]');
END $$;

-- ---------------------------------------------------------------------------
-- T2 paging over the unpinned rows is unaffected; pinned only on page one.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('t2');
  v_cat uuid; v jsonb; v2 jsonb; v3 jsonb; i int; v_all text := '';
BEGIN
  v_cat := pg_temp.cat(v_rel, 't2 Ours');
  FOR i IN 1..5 LOOP
    PERFORM pg_temp.entry(v_rel, v_cat, 't2u' || i, i);
  END LOOP;
  -- Pinned rows interleaved by activity (between u2 and u3, after u5).
  PERFORM pg_temp.entry(v_rel, v_cat, 't2pa', 2, 3);
  PERFORM pg_temp.entry(v_rel, v_cat, 't2pb', 9, 2);

  v := pg_temp.recent(v_rel, pg_temp.a(v_rel), NULL, 2);
  PERFORM pg_temp.want('T2 page 1 entries', pg_temp.titles(v -> 'entries'), 't2u1,t2u2');
  PERFORM pg_temp.want('T2 page 1 pinned', pg_temp.titles(v -> 'pinned'), 't2pb,t2pa');
  PERFORM pg_temp.want('T2 page 1 cursor = last entry',
    v -> 'next_cursor' ->> 'id', pg_temp.id('t2u2')::text);
  v2 := pg_temp.recent(v_rel, pg_temp.a(v_rel), v -> 'next_cursor', 2);
  PERFORM pg_temp.want('T2 page 2 entries', pg_temp.titles(v2 -> 'entries'), 't2u3,t2u4');
  PERFORM pg_temp.want('T2 page 2 pinned empty', (v2 -> 'pinned')::text, '[]');
  v3 := pg_temp.recent(v_rel, pg_temp.a(v_rel), v2 -> 'next_cursor', 2);
  PERFORM pg_temp.want('T2 page 3 entries', pg_temp.titles(v3 -> 'entries'), 't2u5');
  PERFORM pg_temp.want('T2 page 3 pinned empty', (v3 -> 'pinned')::text, '[]');
  PERFORM pg_temp.want('T2 last page: no cursor', v3 ->> 'next_cursor', NULL);

  -- Cap 50 on the pinned read.
  FOR i IN 1..55 LOOP
    PERFORM pg_temp.entry(v_rel, v_cat, 't2cap' || i, 1000 + i, 100 + i);
  END LOOP;
  v := pg_temp.recent(v_rel, pg_temp.a(v_rel), NULL, 2);
  PERFORM pg_temp.want('T2 pinned capped at 50', jsonb_array_length(v -> 'pinned')::text, '50');
  PERFORM pg_temp.want('T2 the cap keeps the newest pins', (pg_temp.titles(v -> 'pinned') LIKE 't2pb,t2pa,t2cap1,%')::text, 'true');
  PERFORM pg_temp.want('T2 the cap does not leak pins into entries', pg_temp.titles(v -> 'entries'), 't2u1,t2u2');
END $$;

-- ---------------------------------------------------------------------------
-- T3 refusals: non-member, signed out, half a cursor.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('t3');
  v_other uuid := pg_temp.couple('t3-other');
BEGIN
  PERFORM pg_temp.as_user(pg_temp.a(v_other));
  PERFORM pg_temp.want('T3 non-member refused',
    pg_temp.err(format('SELECT public.list_planning_recent(%L, NULL, NULL, 10)', v_rel)), 'planning:not_found');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('T3 signed out refused',
    pg_temp.err(format('SELECT public.list_planning_recent(%L, NULL, NULL, 10)', v_rel)), 'planning:unauthenticated');
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM pg_temp.want('T3 half a cursor refused',
    (pg_temp.err(format('SELECT public.list_planning_recent(%L, now(), NULL, 10)', v_rel)) LIKE 'planning:invalid_input%')::text, 'true');
  PERFORM pg_temp.no_user();
END $$;

-- ---------------------------------------------------------------------------
-- T4 shape + grants.
DO $$
DECLARE v_fn text := 'public.list_planning_recent(uuid, timestamptz, uuid, int)';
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
  PERFORM pg_temp.want('T4 the pinned index exists',
    (SELECT count(*) FROM pg_indexes WHERE schemaname = 'public'
      AND indexname = 'planning_entries_recent_pinned_idx')::text, '1');
END $$;

-- A real call as anon is refused by the grant, before the function runs.
SET LOCAL ROLE anon;
DO $$
BEGIN
  PERFORM public.list_planning_recent('d0e60000-0000-0000-0000-000000000000'::uuid, NULL, NULL, 10);
  RAISE EXCEPTION 'CONTRACT VIOLATED: T4 anon executed list_planning_recent';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END $$;
RESET ROLE;

DO $$ BEGIN RAISE NOTICE 'planning_recent_pinned_contracts: PASS'; END $$;
ROLLBACK;
