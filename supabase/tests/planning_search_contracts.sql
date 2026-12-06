-- Search the couples journal (20261214100600): titles, text blocks and list
-- items with their notes; the couple's two current partners only; never the
-- secret side tables; deleted things and templates never found; %, _ and \
-- literal; keyset paged. Run on attune_spec3a only.
BEGIN;
SET LOCAL TIME ZONE 'UTC';
INSERT INTO auth.users (id) VALUES
  ('5e5a0000-0000-0000-0000-0000000000a1'), ('5e5a0000-0000-0000-0000-0000000000b2'),
  ('5e5a0000-0000-0000-0000-0000000000c3')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name) VALUES
  ('5e5a0000-0000-0000-0000-0000000000a1', '+233279950001', 'Ama'),
  ('5e5a0000-0000-0000-0000-0000000000b2', '+233279950002', 'Kofi'),
  ('5e5a0000-0000-0000-0000-0000000000c3', '+233279950003', 'Stranger')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships (id, user_a, user_b, status, started_at, created_at) VALUES
  ('5e5b0000-0000-0000-0000-000000000001', '5e5a0000-0000-0000-0000-0000000000a1',
   '5e5a0000-0000-0000-0000-0000000000b2', 'active', now(), now())
ON CONFLICT (id) DO NOTHING;
CREATE FUNCTION pg_temp.as_user(p uuid) RETURNS void LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true) $$;
CREATE FUNCTION pg_temp.s(p_q text, p_at timestamptz DEFAULT NULL, p_id uuid DEFAULT NULL, p_limit int DEFAULT 20) RETURNS jsonb
LANGUAGE sql AS $$ SELECT public.search_planning_entries('5e5b0000-0000-0000-0000-000000000001', p_q, p_at, p_id, p_limit) $$;
CREATE FUNCTION pg_temp.titles(p jsonb) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(string_agg(x->>'title', ',' ORDER BY ord), '') FROM jsonb_array_elements(p->'results') WITH ORDINALITY t(x, ord) $$;

-- Ama makes Trips with three plans; their text goes in as the editor saves it.
DO $$
DECLARE
  v_rel uuid := '5e5b0000-0000-0000-0000-000000000001';
  v_cat uuid := '5e5c0000-0000-0000-0000-000000000001';
BEGIN
  PERFORM pg_temp.as_user('5e5a0000-0000-0000-0000-0000000000a1');
  PERFORM public.create_planning_category(v_cat, v_rel, 'Trips', (public.planning_v2_icons())[1], (public.planning_v2_colors())[1]);
  PERFORM public.create_planning_entry('5e5d0000-0000-0000-0000-000000000001', v_cat, 'Lisbon', false, 'GHS');
  PERFORM public.create_planning_entry('5e5d0000-0000-0000-0000-000000000002', v_cat, 'Accra weekend', false, 'GHS');
  PERFORM public.create_planning_entry('5e5d0000-0000-0000-0000-000000000003', v_cat, 'Gone plan', false, 'GHS');
  PERFORM set_config('request.jwt.claims', '', true);
  UPDATE public.planning_entries SET last_activity_at = now() - interval '3 days' WHERE id = '5e5d0000-0000-0000-0000-000000000001';
  UPDATE public.planning_entries SET last_activity_at = now() - interval '1 day' WHERE id = '5e5d0000-0000-0000-0000-000000000002';
  INSERT INTO public.planning_blocks (id, relationship_id, entry_id, block_type, sort_key, plain_text) VALUES
    ('5e5e0000-0000-0000-0000-000000000001', v_rel, '5e5d0000-0000-0000-0000-000000000001', 'text', 'a',
     'Flight TP1502 leaves at 09:40. Pack the blue jacket.'),
    ('5e5e0000-0000-0000-0000-000000000002', v_rel, '5e5d0000-0000-0000-0000-000000000002', 'checklist', 'a', NULL),
    ('5e5e0000-0000-0000-0000-000000000003', v_rel, '5e5d0000-0000-0000-0000-000000000002', 'text', 'b',
     'A deleted note about rooftops'),
    ('5e5e0000-0000-0000-0000-000000000004', v_rel, '5e5d0000-0000-0000-0000-000000000002', 'wishlist', 'c', NULL),
    ('5e5e0000-0000-0000-0000-000000000005', v_rel, '5e5d0000-0000-0000-0000-000000000003', 'text', 'a',
     'Pack the blue jacket here too');
  UPDATE public.planning_blocks SET deleted_at = now() WHERE id = '5e5e0000-0000-0000-0000-000000000003';
  UPDATE public.planning_entries SET deleted_at = now() WHERE id = '5e5d0000-0000-0000-0000-000000000003';
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text, notes) VALUES
    ('5e5f0000-0000-0000-0000-000000000001', v_rel, '5e5e0000-0000-0000-0000-000000000002', 'a', 'Sunscreen', 'the 50% one_'),
    ('5e5f0000-0000-0000-0000-000000000002', v_rel, '5e5e0000-0000-0000-0000-000000000002', 'b', 'Removed thing', NULL),
    ('5e5f0000-0000-0000-0000-000000000003', v_rel, '5e5e0000-0000-0000-0000-000000000004', 'a', 'Kente scarf', NULL);
  UPDATE public.planning_block_items SET deleted_at = now() WHERE id = '5e5f0000-0000-0000-0000-000000000002';
  -- Secret: Kofi's private gift idea and his claim on the scarf.
  INSERT INTO public.planning_wish_ideas (id, relationship_id, block_id, author, text, notes) VALUES
    (gen_random_uuid(), v_rel, '5e5e0000-0000-0000-0000-000000000004', '5e5a0000-0000-0000-0000-0000000000b2',
     'Surprise watch', 'secretnote');
  INSERT INTO public.planning_wish_claims (item_id, claimer) VALUES
    ('5e5f0000-0000-0000-0000-000000000003', '5e5a0000-0000-0000-0000-0000000000b2');
END $$;

-- 1. Titles, text blocks and items (with notes) are found, with an excerpt
--    and the category; newest activity first.
DO $$
DECLARE r jsonb;
BEGIN
  PERFORM pg_temp.as_user('5e5a0000-0000-0000-0000-0000000000b2');
  r := pg_temp.s('blue jacket');
  IF pg_temp.titles(r) <> 'Lisbon' THEN RAISE EXCEPTION 'CONTRACT VIOLATED (1): text block search got %', pg_temp.titles(r); END IF;
  IF r->'results'->0->>'excerpt' NOT LIKE '%blue jacket%' OR r->'results'->0->'category'->>'name' <> 'Trips' OR r->'results'->0->'category'->>'icon' IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): excerpt/category wrong: %', r->'results'->0;
  END IF;
  IF pg_temp.titles(pg_temp.s('ACCRA')) <> 'Accra weekend' THEN RAISE EXCEPTION 'CONTRACT VIOLATED (1): title search is not case-insensitive'; END IF;
  r := pg_temp.s('sunscreen');
  IF pg_temp.titles(r) <> 'Accra weekend' OR r->'results'->0->>'excerpt' NOT LIKE '%Sunscreen%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (1): item search got %', r;
  END IF;
  IF pg_temp.titles(pg_temp.s('kente')) <> 'Accra weekend' THEN RAISE EXCEPTION 'CONTRACT VIOLATED (1): a wish''s name (seen by both) not found'; END IF;
  -- Both plans match "a": newest activity first.
  IF pg_temp.titles(pg_temp.s('a')) <> 'Accra weekend,Lisbon' THEN RAISE EXCEPTION 'CONTRACT VIOLATED (1): order %', pg_temp.titles(pg_temp.s('a')); END IF;
  -- Ama sees the same.
  PERFORM pg_temp.as_user('5e5a0000-0000-0000-0000-0000000000a1');
  IF pg_temp.titles(pg_temp.s('blue jacket')) <> 'Lisbon' THEN RAISE EXCEPTION 'CONTRACT VIOLATED (1): the other partner sees different results'; END IF;
  PERFORM set_config('request.jwt.claims', '', true);
END $$;

-- 2. Never found: deleted plans, deleted blocks, deleted items, the secret
--    side tables (a private idea, a claim). Empty query: nothing.
DO $$
BEGIN
  PERFORM pg_temp.as_user('5e5a0000-0000-0000-0000-0000000000a1');
  IF pg_temp.titles(pg_temp.s('here too')) <> '' THEN RAISE EXCEPTION 'CONTRACT VIOLATED (2): a deleted plan was found'; END IF;
  IF pg_temp.titles(pg_temp.s('rooftops')) <> '' THEN RAISE EXCEPTION 'CONTRACT VIOLATED (2): a deleted block was found'; END IF;
  IF pg_temp.titles(pg_temp.s('Removed thing')) <> '' THEN RAISE EXCEPTION 'CONTRACT VIOLATED (2): a deleted item was found'; END IF;
  IF pg_temp.titles(pg_temp.s('Surprise watch')) <> '' OR pg_temp.titles(pg_temp.s('secretnote')) <> '' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (2): a private gift idea leaked into search';
  END IF;
  IF jsonb_array_length(pg_temp.s('   ')->'results') <> 0 THEN RAISE EXCEPTION 'CONTRACT VIOLATED (2): an empty query found something'; END IF;
  PERFORM set_config('request.jwt.claims', '', true);
END $$;

-- 3. %, _ and \ are literal.
DO $$
BEGIN
  PERFORM pg_temp.as_user('5e5a0000-0000-0000-0000-0000000000a1');
  IF pg_temp.titles(pg_temp.s('50%')) <> 'Accra weekend' THEN RAISE EXCEPTION 'CONTRACT VIOLATED (3): a literal %% not found'; END IF;
  IF pg_temp.titles(pg_temp.s('%')) <> 'Accra weekend' THEN RAISE EXCEPTION 'CONTRACT VIOLATED (3): %% matched everything'; END IF;
  IF pg_temp.titles(pg_temp.s('_')) <> 'Accra weekend' THEN RAISE EXCEPTION 'CONTRACT VIOLATED (3): _ matched any character'; END IF;
  IF pg_temp.titles(pg_temp.s('\')) <> '' THEN RAISE EXCEPTION 'CONTRACT VIOLATED (3): \ matched something'; END IF;
  PERFORM set_config('request.jwt.claims', '', true);
END $$;

-- 4. Paged: one a page, the cursor carries on, the last page says no more.
DO $$
DECLARE r jsonb;
BEGIN
  PERFORM pg_temp.as_user('5e5a0000-0000-0000-0000-0000000000a1');
  r := pg_temp.s('a', NULL, NULL, 1);
  IF pg_temp.titles(r) <> 'Accra weekend' OR (r->>'has_more')::boolean IS NOT TRUE THEN RAISE EXCEPTION 'CONTRACT VIOLATED (4): page 1 %', r; END IF;
  r := pg_temp.s('a', (r->'next_cursor'->>'at')::timestamptz, (r->'next_cursor'->>'id')::uuid, 1);
  IF pg_temp.titles(r) <> 'Lisbon' OR (r->>'has_more')::boolean IS NOT FALSE THEN RAISE EXCEPTION 'CONTRACT VIOLATED (4): page 2 %', r; END IF;
  PERFORM set_config('request.jwt.claims', '', true);
END $$;

-- 5. Only the couple: a stranger, a signed-out caller, a paused couple.
DO $$
DECLARE v_ok boolean;
BEGIN
  PERFORM pg_temp.as_user('5e5a0000-0000-0000-0000-0000000000c3');
  BEGIN PERFORM pg_temp.s('Lisbon'); v_ok := true; EXCEPTION WHEN OTHERS THEN v_ok := false; END;
  IF v_ok THEN RAISE EXCEPTION 'EXPLOIT: a stranger searched a couple''s journal'; END IF;
  PERFORM set_config('request.jwt.claims', '', true);
  BEGIN PERFORM pg_temp.s('Lisbon'); v_ok := true; EXCEPTION WHEN OTHERS THEN v_ok := false; END;
  IF v_ok THEN RAISE EXCEPTION 'EXPLOIT: a signed-out caller searched'; END IF;
  UPDATE public.relationships SET status = 'paused' WHERE id = '5e5b0000-0000-0000-0000-000000000001';
  PERFORM pg_temp.as_user('5e5a0000-0000-0000-0000-0000000000a1');
  BEGIN PERFORM pg_temp.s('Lisbon'); v_ok := true; EXCEPTION WHEN OTHERS THEN v_ok := false; END;
  IF v_ok THEN RAISE EXCEPTION 'CONTRACT VIOLATED (5): a paused couple''s journal was searched'; END IF;
  PERFORM set_config('request.jwt.claims', '', true);
END $$;

-- 6. Grants: signed-in only.
DO $$
BEGIN
  IF has_function_privilege('anon', 'public.search_planning_entries(uuid, text, timestamptz, uuid, integer)', 'EXECUTE') THEN
    RAISE EXCEPTION 'EXPLOIT: anon can call search_planning_entries';
  END IF;
END $$;
ROLLBACK;
