-- Shared fixtures for the Planning workspace Round 1 contract tests
-- (docs/superpowers/plans/2026-12-04-planning-workspace-round1.md).
-- Include with \ir support/planning_r1_fixtures.sql inside a BEGIN.
-- Everything is pg_temp, so it goes with the test's ROLLBACK.

CREATE FUNCTION pg_temp.id(p text) RETURNS uuid LANGUAGE sql IMMUTABLE AS $$
  SELECT ('d1e7' || substr(md5(p), 5))::uuid;   -- deterministic per label
$$;
-- Round 2 final M1: a new request. The wish RPCs switch on a transaction-
-- local bypass (planning.wish_rpc); in production every request is its own
-- transaction, so here each as_user()/newreq() clears it, and guard checks
-- after a wish RPC really test the guard.
CREATE FUNCTION pg_temp.newreq() RETURNS void LANGUAGE sql AS $$
  SELECT set_config('planning.wish_rpc', '', true) $$;
CREATE FUNCTION pg_temp.as_user(p uuid) RETURNS void LANGUAGE sql AS $$
  SELECT set_config('planning.wish_rpc', '', true);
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
-- A category (p_seed: a starter seed_key, or NULL for one the couple made).
CREATE FUNCTION pg_temp.cat(p_rel uuid, p_label text, p_seed text DEFAULT NULL) RETURNS uuid LANGUAGE sql AS $$
  INSERT INTO public.planning_categories (id, relationship_id, name, icon, color, sort_key, seed_key)
  VALUES (pg_temp.id(p_label), p_rel, left(p_label, 40), 'star', 'teal', 'm', p_seed)
  RETURNING id $$;
CREATE FUNCTION pg_temp.entry(p_rel uuid, p_cat uuid, p_label text) RETURNS uuid LANGUAGE sql AS $$
  INSERT INTO public.planning_entries (id, relationship_id, category_id, title, last_activity_at)
  VALUES (pg_temp.id(p_label), p_rel, p_cat, p_label, now())
  RETURNING id $$;
CREATE FUNCTION pg_temp.block(p_rel uuid, p_entry uuid, p_label text, p_type text DEFAULT 'checklist',
                              p_payload jsonb DEFAULT '{}') RETURNS uuid LANGUAGE sql AS $$
  INSERT INTO public.planning_blocks (id, relationship_id, entry_id, block_type, sort_key, payload)
  VALUES (pg_temp.id(p_label), p_rel, p_entry, p_type, 'm', p_payload)
  RETURNING id $$;
-- An item written directly (its RPC rules are not under test here).
CREATE FUNCTION pg_temp.item(p_rel uuid, p_block uuid, p_label text, p_by uuid DEFAULT NULL,
                             p_due date DEFAULT NULL, p_assigned uuid DEFAULT NULL) RETURNS uuid LANGUAGE sql AS $$
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text, created_by, due_date, assigned_to)
  VALUES (pg_temp.id(p_label), p_rel, p_block, 'm' || p_label, p_label, p_by, p_due, p_assigned)
  RETURNING id $$;
CREATE FUNCTION pg_temp.ver(p_item uuid) RETURNS int LANGUAGE sql AS $$
  SELECT version FROM public.planning_block_items WHERE id = p_item $$;
-- update_planning_block_item as p_user (current text/section/assignee/due kept).
CREATE FUNCTION pg_temp.upd(p_user uuid, p_item uuid, p_details jsonb,
                            p_assigned uuid DEFAULT NULL, p_keep_assignee boolean DEFAULT true) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v jsonb; r public.planning_block_items;
BEGIN
  SELECT * INTO r FROM public.planning_block_items WHERE id = p_item;
  PERFORM pg_temp.as_user(p_user);
  v := public.update_planning_block_item(p_item, r.version, r.text, r.section,
         CASE WHEN p_keep_assignee THEN r.assigned_to ELSE p_assigned END, r.due_date, p_details);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
