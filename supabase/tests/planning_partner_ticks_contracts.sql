-- supabase/tests/planning_partner_ticks_contracts.sql
-- "Ama ticked off …" (plan 2026-12-04-planning-partner-ticks, Phase 1):
-- planning_tick_seen + list_planning_partner_ticks /
-- mark_planning_partner_ticks_seen. The tick-selection matrix (to-do rule,
-- liveness, own ticks, unticked, the 14-day window), the seen marker
-- (forward only, never future, null no-op), backfill, cap + true count,
-- until, partner_name, refusals, grants. One BEGIN ... ROLLBACK.
-- NOTE: now() is fixed for the whole transaction, so every time below is
-- relative to it. Run only on attune_spec3a (or a clone), after
-- 20261204100010.
\set ON_ERROR_STOP on
BEGIN;

CREATE FUNCTION pg_temp.id(p text) RETURNS uuid LANGUAGE sql IMMUTABLE AS $$
  SELECT ('c0f5' || substr(md5(p), 5))::uuid;   -- deterministic per label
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
    (pg_temp.id(p || '-a'), '+1557' || lpad((abs(hashtext(p || 'a')) % 10000000)::text, 7, '0'), 'Ama Mensah'),
    (pg_temp.id(p || '-b'), '+1557' || lpad((abs(hashtext(p || 'b')) % 10000000)::text, 7, '0'), 'Kofi');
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
CREATE FUNCTION pg_temp.ticks(p_rel uuid, p_user uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.list_planning_partner_ticks(p_rel);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
-- The returned tick texts, in the order returned, ','-joined.
CREATE FUNCTION pg_temp.texts(p jsonb) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(string_agg(t ->> 'text', ',' ORDER BY o), '')
  FROM jsonb_array_elements(p -> 'ticks') WITH ORDINALITY AS x(t, o) $$;
CREATE FUNCTION pg_temp.mark(p_rel uuid, p_user uuid, p_until timestamptz) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.as_user(p_user);
  PERFORM public.mark_planning_partner_ticks_seen(p_rel, p_until);
  PERFORM pg_temp.no_user();
END $$;
CREATE FUNCTION pg_temp.seen(p_rel uuid, p_user uuid) RETURNS timestamptz LANGUAGE sql AS $$
  SELECT seen_at FROM public.planning_tick_seen WHERE relationship_id = p_rel AND user_id = p_user $$;

-- ---------------------------------------------------------------------------
-- T0 backfill: every member of every relationship that existed when the
-- migration ran has a row (test couples are made inside this transaction
-- and have none). Assumes no couple was added to attune_spec3a after the
-- migration was applied.
DO $$
BEGIN
  PERFORM pg_temp.want('T0 backfill has rows',
    ((SELECT count(*) FROM public.planning_tick_seen) > 0)::text, 'true');
  PERFORM pg_temp.want('T0 backfill: no member of an existing relationship without a row',
    (SELECT count(*) FROM public.relationships r
       CROSS JOIN LATERAL (VALUES (r.user_a), (r.user_b)) m(u)
      WHERE m.u IS NOT NULL
        AND EXISTS (SELECT 1 FROM auth.users au WHERE au.id = m.u)
        AND NOT EXISTS (SELECT 1 FROM public.planning_tick_seen s
                         WHERE s.relationship_id = r.id AND s.user_id = m.u))::text, '0');
  PERFORM pg_temp.want('T0 backfill writes no null seat',
    (SELECT count(*) FROM public.planning_tick_seen WHERE user_id IS NULL)::text, '0');
END $$;

-- ---------------------------------------------------------------------------
-- T1 the selection matrix. Couple t1; A ticks (unless noted), B reads.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('t1');
  v_a uuid; v_b uuid; v_x uuid := pg_temp.id('t1-stranger');
  v_cat uuid; v_todos uuid; v_bills uuid; v_del_cat uuid; v_hid_cat uuid;
  v_plan uuid; v_blk uuid; v_bill_blk uuid; v_e uuid; v_k uuid;
  v jsonb; t timestamptz := now() - interval '1 hour';
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  INSERT INTO auth.users (id) VALUES (v_x);
  INSERT INTO public.users (id, phone, display_name) VALUES (v_x, '+15579999991', 'Stranger');

  v_cat   := pg_temp.cat(v_rel, 't1 Ours');
  v_todos := pg_temp.cat(v_rel, 't1 To-dos', 'todos');
  v_bills := pg_temp.cat(v_rel, 't1 Home', 'home_bills');
  v_plan  := pg_temp.entry(v_rel, v_cat, 't1 This month');
  v_blk   := pg_temp.block(v_rel, v_plan, 't1 list');

  -- Returned: the three to-do kinds.
  PERFORM pg_temp.item(v_rel, v_blk, 'owner-a', v_a, t - interval '1 min', v_a);
  PERFORM pg_temp.item(v_rel, v_blk, 'owner-b', v_a, t - interval '2 min', v_b);
  PERFORM pg_temp.item(v_rel, v_blk, 'dated', v_a, t - interval '3 min', NULL, current_date);
  v_e := pg_temp.entry(v_rel, v_todos, 't1 This week');
  v_k := pg_temp.block(v_rel, v_e, 't1 todos list');
  PERFORM pg_temp.item(v_rel, v_k, 'todos-cat', v_a, t - interval '4 min');

  -- Not returned.
  PERFORM pg_temp.item(v_rel, v_blk, 'plain', v_a, t);                          -- no owner/date/To-dos
  PERFORM pg_temp.item(v_rel, v_blk, 'owner-stranger', v_a, t, v_x);            -- owner not a member
  PERFORM pg_temp.item(v_rel, v_blk, 'own-tick', v_b, t, v_b);                  -- the viewer's own tick
  PERFORM pg_temp.item(v_rel, v_blk, 'stranger-tick', v_x, t, v_a);             -- ticked by a non-member
  PERFORM pg_temp.item(v_rel, v_blk, 'unticked', NULL, NULL, v_a);              -- never ticked
  PERFORM pg_temp.item(v_rel, v_blk, 'unticked-since', v_a, t, v_a);
  UPDATE public.planning_block_items SET checked_at = NULL, checked_by = NULL WHERE id = pg_temp.id('unticked-since');
  PERFORM pg_temp.item(v_rel, v_blk, 'deleted-item', v_a, t, v_a);
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = pg_temp.id('deleted-item');
  PERFORM pg_temp.item(v_rel, v_blk, 'old-15d', v_a, now() - interval '15 days', v_a);

  -- A bill: an Expenses line with a due date in Home & bills.
  v_e := pg_temp.entry(v_rel, v_bills, 't1 Bills');
  v_bill_blk := pg_temp.block(v_rel, v_e, 't1 bills block', 'expenses');
  PERFORM pg_temp.item(v_rel, v_bill_blk, 'bill', v_a, t, v_a, current_date);
  -- An expenses block in the To-dos category is still not a checklist.
  v_k := pg_temp.block(v_rel, pg_temp.id('t1 This week'), 't1 todos expenses', 'expenses');
  PERFORM pg_temp.item(v_rel, v_k, 'todos-expenses', v_a, t);

  -- Deleted block.
  v_k := pg_temp.block(v_rel, v_plan, 't1 deleted block');
  PERFORM pg_temp.item(v_rel, v_k, 'deleted-block', v_a, t, v_a);
  UPDATE public.planning_blocks SET deleted_at = now() WHERE id = v_k;
  -- Deleted plan.
  v_e := pg_temp.entry(v_rel, v_cat, 't1 deleted plan');
  v_k := pg_temp.block(v_rel, v_e, 't1 deleted plan list');
  PERFORM pg_temp.item(v_rel, v_k, 'deleted-plan', v_a, t, v_a);
  UPDATE public.planning_entries SET deleted_at = now() WHERE id = v_e;
  -- Archived plan, done plan.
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

  -- t1 has no seen row: the 14-day window applies.
  PERFORM pg_temp.want('T1 no seen row before', (pg_temp.seen(v_rel, v_b) IS NULL)::text, 'true');
  v := pg_temp.ticks(v_rel, v_b);
  PERFORM pg_temp.want('T1 only the partner''s to-do ticks, newest first', pg_temp.texts(v),
    'owner-a,owner-b,dated,todos-cat');
  PERFORM pg_temp.want('T1 count', v ->> 'count', '4');
  PERFORM pg_temp.want('T1 until = newest matching tick',
    ((v ->> 'until')::timestamptz = t - interval '1 min')::text, 'true');
  PERFORM pg_temp.want('T1 partner_name = partner display name', v ->> 'partner_name', 'Ama Mensah');
  PERFORM pg_temp.want('T1 tick shape', (v -> 'ticks' -> 0)::text,
    jsonb_build_object('id', pg_temp.id('owner-a'), 'text', 'owner-a', 'entry_id', v_plan,
                       'entry_title', 't1 This month', 'checked_at', t - interval '1 min')::text);
  PERFORM pg_temp.want('T1 top-level keys', (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v) k),
    'count,partner_name,ticks,until');
  PERFORM pg_temp.want('T1 list never writes a seen row', (pg_temp.seen(v_rel, v_b) IS NULL)::text, 'true');

  -- From A's side: only B's own-tick (owner b) shows; A's own ticks don't.
  v := pg_temp.ticks(v_rel, v_a);
  PERFORM pg_temp.want('T1 A sees only B''s tick', pg_temp.texts(v), 'own-tick');
  PERFORM pg_temp.want('T1 A sees Kofi', v ->> 'partner_name', 'Kofi');
END $$;

-- ---------------------------------------------------------------------------
-- T2 the 14-day window with no seen row; the seen marker.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('t2');
  v_a uuid; v_b uuid; v_blk uuid; v jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_blk := pg_temp.block(v_rel, pg_temp.entry(v_rel, pg_temp.cat(v_rel, 't2 Ours'), 't2 plan'), 't2 list');
  PERFORM pg_temp.item(v_rel, v_blk, 't2-13d', v_a, now() - interval '13 days', v_a);
  PERFORM pg_temp.item(v_rel, v_blk, 't2-15d', v_a, now() - interval '15 days', v_a);
  PERFORM pg_temp.item(v_rel, v_blk, 't2-2h', v_a, now() - interval '2 hours', v_a);

  v := pg_temp.ticks(v_rel, v_b);
  PERFORM pg_temp.want('T2a missing row = 14 days', pg_temp.texts(v), 't2-2h,t2-13d');

  -- Null until: no-op, no row made.
  PERFORM pg_temp.mark(v_rel, v_b, NULL);
  PERFORM pg_temp.want('T2b null until makes no row', (pg_temp.seen(v_rel, v_b) IS NULL)::text, 'true');

  -- Mark at 3h ago: the 13-day tick goes, the 2h one stays.
  PERFORM pg_temp.mark(v_rel, v_b, now() - interval '3 hours');
  PERFORM pg_temp.want('T2c mark creates the row', (pg_temp.seen(v_rel, v_b) = now() - interval '3 hours')::text, 'true');
  PERFORM pg_temp.want('T2c marked ticks gone', pg_temp.texts(pg_temp.ticks(v_rel, v_b)), 't2-2h');
  PERFORM pg_temp.want('T2c A''s marker untouched', (pg_temp.seen(v_rel, v_a) IS NULL)::text, 'true');

  -- Mark exactly at until: the tick at until goes (strictly after).
  v := pg_temp.ticks(v_rel, v_b);
  PERFORM pg_temp.mark(v_rel, v_b, (v ->> 'until')::timestamptz);
  v := pg_temp.ticks(v_rel, v_b);
  PERFORM pg_temp.want('T2d after mark(until): none', v::text,
    '{"count": 0, "ticks": [], "until": null, "partner_name": "Ama Mensah"}');

  -- A newer tick after the mark shows.
  PERFORM pg_temp.item(v_rel, v_blk, 't2-1h', v_a, now() - interval '1 hour', v_a);
  PERFORM pg_temp.want('T2e newer tick after mark shows', pg_temp.texts(pg_temp.ticks(v_rel, v_b)), 't2-1h');

  -- Never moves back.
  PERFORM pg_temp.mark(v_rel, v_b, now() - interval '5 days');
  PERFORM pg_temp.want('T2f never back', (pg_temp.seen(v_rel, v_b) = now() - interval '2 hours')::text, 'true');
  -- Null on an existing row: no change.
  PERFORM pg_temp.mark(v_rel, v_b, NULL);
  PERFORM pg_temp.want('T2g null no-op on a row', (pg_temp.seen(v_rel, v_b) = now() - interval '2 hours')::text, 'true');
  -- Never into the future.
  PERFORM pg_temp.mark(v_rel, v_b, now() + interval '1 day');
  PERFORM pg_temp.want('T2h never future (capped at now)', (pg_temp.seen(v_rel, v_b) = now())::text, 'true');
  PERFORM pg_temp.want('T2h one row per person', (SELECT count(*) FROM public.planning_tick_seen
    WHERE relationship_id = v_rel)::text, '1');

  -- An old marker (older than 14 days) still leaves the window at 14 days.
  UPDATE public.planning_tick_seen SET seen_at = now() - interval '30 days'
  WHERE relationship_id = v_rel AND user_id = v_b;
  PERFORM pg_temp.want('T2i old marker: 14-day floor', pg_temp.texts(pg_temp.ticks(v_rel, v_b)),
    't2-1h,t2-2h,t2-13d');
END $$;

-- ---------------------------------------------------------------------------
-- T3 cap 20 with the true count; order checked_at DESC, id; until = max.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('t3');
  v_a uuid; v_b uuid; v_blk uuid; v jsonb; i int; v_lo uuid; v_hi uuid;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_blk := pg_temp.block(v_rel, pg_temp.entry(v_rel, pg_temp.cat(v_rel, 't3 Ours'), 't3 plan'), 't3 list');
  FOR i IN 1..25 LOOP
    PERFORM pg_temp.item(v_rel, v_blk, 't3-' || lpad(i::text, 2, '0'), v_a, now() - make_interval(mins => i), v_a);
  END LOOP;
  -- Two ticks at the same moment, newest of all: ordered by id.
  PERFORM pg_temp.item(v_rel, v_blk, 't3-tie-x', v_a, now() - interval '10 seconds', v_a);
  PERFORM pg_temp.item(v_rel, v_blk, 't3-tie-y', v_a, now() - interval '10 seconds', v_a);
  v_lo := least(pg_temp.id('t3-tie-x'), pg_temp.id('t3-tie-y'));
  v_hi := greatest(pg_temp.id('t3-tie-x'), pg_temp.id('t3-tie-y'));

  v := pg_temp.ticks(v_rel, v_b);
  PERFORM pg_temp.want('T3 ticks capped at 20', jsonb_array_length(v -> 'ticks')::text, '20');
  PERFORM pg_temp.want('T3 count is all matching', v ->> 'count', '27');
  PERFORM pg_temp.want('T3 tie broken by id', (v -> 'ticks' -> 0 ->> 'id') || ',' || (v -> 'ticks' -> 1 ->> 'id'),
    v_lo::text || ',' || v_hi::text);
  PERFORM pg_temp.want('T3 then newest first', v -> 'ticks' -> 2 ->> 'text', 't3-01');
  PERFORM pg_temp.want('T3 last shown is the 18th by time', v -> 'ticks' -> 19 ->> 'text', 't3-18');
  PERFORM pg_temp.want('T3 until = max', ((v ->> 'until')::timestamptz = now() - interval '10 seconds')::text, 'true');

  -- Marking with until clears all 27 (beyond the cap too).
  PERFORM pg_temp.mark(v_rel, v_b, (v ->> 'until')::timestamptz);
  PERFORM pg_temp.want('T3 mark(until) clears beyond the cap', pg_temp.ticks(v_rel, v_b) ->> 'count', '0');
END $$;

-- ---------------------------------------------------------------------------
-- T4 partner_name: a phone number or blank name is never sent.
DO $$
DECLARE v_rel uuid := pg_temp.couple('t4');
BEGIN
  UPDATE public.users SET display_name = '+233 24 123 4567' WHERE id = pg_temp.a(v_rel);
  PERFORM pg_temp.want('T4 phone-number name -> null',
    coalesce(pg_temp.ticks(v_rel, pg_temp.b(v_rel)) ->> 'partner_name', 'null'), 'null');
  UPDATE public.users SET display_name = '   ' WHERE id = pg_temp.a(v_rel);
  PERFORM pg_temp.want('T4 blank name -> null',
    coalesce(pg_temp.ticks(v_rel, pg_temp.b(v_rel)) ->> 'partner_name', 'null'), 'null');
  UPDATE public.users SET display_name = '  Ama   Mensah ' WHERE id = pg_temp.a(v_rel);
  PERFORM pg_temp.want('T4 name normalised', pg_temp.ticks(v_rel, pg_temp.b(v_rel)) ->> 'partner_name', 'Ama Mensah');
END $$;

-- ---------------------------------------------------------------------------
-- T5 refusals: non-member, signed out, inactive couple; nothing written.
DO $$
DECLARE
  v_rel uuid := pg_temp.couple('t5');
  v_other uuid := pg_temp.couple('t5-other');
  v_x uuid := pg_temp.a(v_other);
BEGIN
  PERFORM pg_temp.as_user(v_x);
  PERFORM pg_temp.want('T5 non-member list refused',
    pg_temp.err(format('SELECT public.list_planning_partner_ticks(%L)', v_rel)), 'planning:not_found');
  PERFORM pg_temp.want('T5 non-member mark refused',
    pg_temp.err(format('SELECT public.mark_planning_partner_ticks_seen(%L, now())', v_rel)), 'planning:not_found');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('T5 non-member mark wrote nothing',
    (SELECT count(*) FROM public.planning_tick_seen WHERE relationship_id = v_rel)::text, '0');
  PERFORM pg_temp.want('T5 signed out refused',
    pg_temp.err(format('SELECT public.list_planning_partner_ticks(%L)', v_rel)), 'planning:unauthenticated');
  UPDATE public.relationships SET status = 'paused' WHERE id = v_rel;
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM pg_temp.want('T5 inactive couple refused',
    pg_temp.err(format('SELECT public.list_planning_partner_ticks(%L)', v_rel)), 'planning:inactive');
  PERFORM pg_temp.no_user();
END $$;

-- ---------------------------------------------------------------------------
-- T6 shape + grants.
DO $$
DECLARE v_fn text;
BEGIN
  PERFORM pg_temp.want('T6 list is STABLE SECURITY DEFINER',
    (SELECT provolatile::text || prosecdef::text FROM pg_proc
      WHERE oid = 'public.list_planning_partner_ticks(uuid)'::regprocedure), 'strue');
  PERFORM pg_temp.want('T6 mark is SECURITY DEFINER returning void',
    (SELECT prosecdef::text || prorettype::regtype::text FROM pg_proc
      WHERE oid = 'public.mark_planning_partner_ticks_seen(uuid,timestamptz)'::regprocedure), 'truevoid');
  FOREACH v_fn IN ARRAY ARRAY['public.list_planning_partner_ticks(uuid)',
                              'public.mark_planning_partner_ticks_seen(uuid,timestamptz)'] LOOP
    PERFORM pg_temp.want('T6 authenticated executes ' || v_fn,
      has_function_privilege('authenticated', v_fn, 'EXECUTE')::text, 'true');
    PERFORM pg_temp.want('T6 anon cannot execute ' || v_fn,
      has_function_privilege('anon', v_fn, 'EXECUTE')::text, 'false');
    PERFORM pg_temp.want('T6 no PUBLIC execute ' || v_fn,
      coalesce((SELECT bool_or(a.grantee = 0) FROM pg_proc p, aclexplode(p.proacl) a
       WHERE p.oid = v_fn::regprocedure), false)::text, 'false');
  END LOOP;
  PERFORM pg_temp.want('T6 no client table grants',
    (has_table_privilege('authenticated', 'public.planning_tick_seen', 'SELECT')
     OR has_table_privilege('authenticated', 'public.planning_tick_seen', 'INSERT')
     OR has_table_privilege('authenticated', 'public.planning_tick_seen', 'UPDATE')
     OR has_table_privilege('authenticated', 'public.planning_tick_seen', 'DELETE')
     OR has_table_privilege('anon', 'public.planning_tick_seen', 'SELECT')
     OR has_table_privilege('anon', 'public.planning_tick_seen', 'INSERT'))::text, 'false');
  PERFORM pg_temp.want('T6 service_role full',
    (has_table_privilege('service_role', 'public.planning_tick_seen', 'SELECT')
     AND has_table_privilege('service_role', 'public.planning_tick_seen', 'INSERT')
     AND has_table_privilege('service_role', 'public.planning_tick_seen', 'UPDATE')
     AND has_table_privilege('service_role', 'public.planning_tick_seen', 'DELETE'))::text, 'true');
  PERFORM pg_temp.want('T6 RLS on, no policies',
    (SELECT relrowsecurity::text FROM pg_class WHERE oid = 'public.planning_tick_seen'::regclass)
    || (SELECT count(*) FROM pg_policies WHERE schemaname = 'public' AND tablename = 'planning_tick_seen')::text,
    'true0');
  PERFORM pg_temp.want('T6 relationship FK cascades',
    (SELECT confdeltype::text FROM pg_constraint
      WHERE conrelid = 'public.planning_tick_seen'::regclass AND confrelid = 'public.relationships'::regclass), 'c');
  PERFORM pg_temp.want('T6 user FK cascades to auth.users',
    (SELECT confdeltype::text FROM pg_constraint
      WHERE conrelid = 'public.planning_tick_seen'::regclass AND confrelid = 'auth.users'::regclass), 'c');
END $$;

-- A real call as anon is refused by the grant, before the function runs.
SET LOCAL ROLE anon;
DO $$
BEGIN
  PERFORM public.list_planning_partner_ticks('c0f50000-0000-0000-0000-000000000000'::uuid);
  RAISE EXCEPTION 'CONTRACT VIOLATED: T6 anon executed list_planning_partner_ticks';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END $$;
DO $$
BEGIN
  PERFORM public.mark_planning_partner_ticks_seen('c0f50000-0000-0000-0000-000000000000'::uuid, now());
  RAISE EXCEPTION 'CONTRACT VIOLATED: T6 anon executed mark_planning_partner_ticks_seen';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END $$;
RESET ROLE;
-- And authenticated can't read or write the table directly.
SET LOCAL ROLE authenticated;
DO $$
BEGIN
  PERFORM 1 FROM public.planning_tick_seen;
  RAISE EXCEPTION 'CONTRACT VIOLATED: T6 authenticated read planning_tick_seen';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END $$;
DO $$
BEGIN
  INSERT INTO public.planning_tick_seen VALUES (gen_random_uuid(), gen_random_uuid(), now());
  RAISE EXCEPTION 'CONTRACT VIOLATED: T6 authenticated wrote planning_tick_seen';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END $$;
RESET ROLE;

-- T7 cascade: ending the relationship row removes its markers.
DO $$
DECLARE v_rel uuid := pg_temp.couple('t7');
BEGIN
  PERFORM pg_temp.mark(v_rel, pg_temp.a(v_rel), now());
  DELETE FROM public.relationships WHERE id = v_rel;
  PERFORM pg_temp.want('T7 relationship delete cascades',
    (SELECT count(*) FROM public.planning_tick_seen WHERE relationship_id = v_rel)::text, '0');
END $$;

DO $$ BEGIN RAISE NOTICE 'planning_partner_ticks_contracts: PASS'; END $$;
ROLLBACK;
