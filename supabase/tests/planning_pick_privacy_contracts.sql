-- supabase/tests/planning_pick_privacy_contracts.sql
-- Round 6 Task 6 (docs/superpowers/plans/2026-12-05-planning-workspace-round6.md):
-- the privacy proof. Ama must not be able to tell, from anything she can
-- call or receive, whether Kofi has hearted a name she hasn't hearted, or
-- when: every Planning read, both exports, the change signal, activity,
-- the queue, the audit, the reminder log, versions and timestamps stay
-- byte-identical. A match changes only that item's liked_by_me / matched /
-- matched_at (the later heart) plus one signal bump. A names list never
-- shows who added a name (owner ruling 2026-12-05).
-- One BEGIN ... ROLLBACK. attune_spec3a only.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

-- Every read Ama can make, one text each.
CREATE FUNCTION pg_temp.capture(p_user uuid, p_rel uuid, p_entry uuid, p_cat uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE r jsonb := '{}'; v text; v_dn uuid;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  r := r || jsonb_build_object('entry', public.get_planning_entry(p_entry)::text);
  r := r || jsonb_build_object('home', public.get_planning_home(p_rel)::text);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.list_planning_entries(p_cat, 'open', NULL, NULL, 50) x;
  r := r || jsonb_build_object('entries', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.list_planning_recent(p_rel, NULL, NULL, 50) x;
  r := r || jsonb_build_object('recent', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.get_planning_summary(p_rel, current_date) x;
  r := r || jsonb_build_object('summary', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.list_planning_todos(p_rel) x;
  r := r || jsonb_build_object('todos', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.list_planning_done_todos(p_rel) x;
  r := r || jsonb_build_object('done', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.list_planning_partner_ticks(p_rel) x;
  r := r || jsonb_build_object('ticks', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v
    FROM public.list_planning_calendar_entries(p_rel, current_date - 10, current_date + 30) x;
  r := r || jsonb_build_object('calendar', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.get_planning_setup(p_rel) x;
  r := r || jsonb_build_object('setup', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.list_planning_gallery() x;
  r := r || jsonb_build_object('gallery0', v);
  SELECT coalesce(jsonb_agg(to_jsonb(x))::text, '') INTO v FROM public.list_planning_gallery(p_rel) x;
  r := r || jsonb_build_object('gallery', v);
  -- Round 7: the Date nights reads (bank, log, a seeded Surprise sequence).
  IF EXISTS (SELECT 1 FROM public.planning_categories WHERE relationship_id = p_rel AND seed_key = 'date_nights') THEN
    v_dn := (SELECT id FROM public.planning_categories WHERE relationship_id = p_rel AND seed_key = 'date_nights');
    r := r || jsonb_build_object('date_nights', public.get_planning_date_nights(v_dn)::text,
                                 'date_log', public.list_planning_date_log(v_dn, NULL, NULL, 100)::text);
    PERFORM setseed(0.42);
    SELECT jsonb_agg(public.surprise_planning_date(v_dn, NULL) ORDER BY g)::text INTO v FROM generate_series(1, 20) g;
    r := r || jsonb_build_object('surprise', v);
  END IF;
  PERFORM pg_temp.no_user();
  r := r || jsonb_build_object(
    'export_bundle', (public.export_bundle(p_user, ARRAY[p_rel]) - 'generated_at')::text,
    'export_relationship', public.export_relationship(p_user, p_rel)::text,
    'signal', coalesce((SELECT to_jsonb(s)::text FROM public.planning_change_signals s WHERE s.relationship_id = p_rel), ''),
    'events', (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = p_rel)::text,
    'pushes', (SELECT count(*) FROM public.scheduled_notifications)::text,
    'audit', (SELECT count(*) FROM public.planning_expense_events WHERE relationship_id = p_rel)::text,
    'reminder_log', (SELECT count(*) FROM public.planning_reminder_log)::text,
    'item_rows', (SELECT jsonb_agg(to_jsonb(i) ORDER BY i.id)::text FROM public.planning_block_items i WHERE i.relationship_id = p_rel),
    'block_rows', (SELECT jsonb_agg(to_jsonb(b) ORDER BY b.id)::text FROM public.planning_blocks b WHERE b.relationship_id = p_rel),
    'entry_rows', (SELECT jsonb_agg(to_jsonb(e) ORDER BY e.id)::text FROM public.planning_entries e WHERE e.relationship_id = p_rel));
  RETURN r;
END $$;
CREATE FUNCTION pg_temp.like_(p_user uuid, p_id uuid, p_on boolean) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.set_planning_item_like(p_id, p_on);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
-- The paths at which two JSON values differ.
CREATE FUNCTION pg_temp.jdiff(a jsonb, b jsonb, p text DEFAULT '$') RETURNS SETOF text LANGUAGE plpgsql AS $$
DECLARE k text; i int;
BEGIN
  IF a IS NOT DISTINCT FROM b THEN RETURN; END IF;
  IF jsonb_typeof(a) = 'object' AND jsonb_typeof(b) = 'object' THEN
    FOR k IN SELECT x FROM jsonb_object_keys(a) x UNION SELECT x FROM jsonb_object_keys(b) x LOOP
      RETURN QUERY SELECT * FROM pg_temp.jdiff(a -> k, b -> k, p || '.' || k);
    END LOOP;
  ELSIF jsonb_typeof(a) = 'array' AND jsonb_typeof(b) = 'array' AND jsonb_array_length(a) = jsonb_array_length(b) THEN
    FOR i IN 0 .. jsonb_array_length(a) - 1 LOOP
      RETURN QUERY SELECT * FROM pg_temp.jdiff(a -> i, b -> i, p || '[' || i || ']');
    END LOOP;
  ELSE
    RETURN NEXT p;
  END IF;
END $$;
-- Keys that would carry someone else's heart, at any depth.
CREATE FUNCTION pg_temp.bad_keys(v jsonb) RETURNS text LANGUAGE sql AS $$
  SELECT string_agg(DISTINCT k, ',') FROM (
    SELECT jsonb_path_query(v, 'strict $.** ? (@.type() == "object").keyvalue().key') #>> '{}' AS k) x
  WHERE k IN ('liked_by', 'likes', 'hearts', 'like_count', 'partner_liked', 'liked_at') $$;

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('pp'); v_out uuid := pg_temp.couple('ppo');
  v_a uuid; v_b uuid; v_cat uuid; v_e uuid; v_blk uuid := pg_temp.id('pp names'); v_n uuid[] := '{}';
  v_before jsonb; v_after jsonb; k text; v_o jsonb; v_e2 uuid; v_cl uuid; i int; v_kind text; v_paths text;
  v_sig text; v_my_at text; v_r jsonb; v_r2 jsonb; v_dncat uuid; v_dnblk uuid; v_dnpast uuid;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);   -- Ama = A (the reader), Kofi = B
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (v_a, v_b);
  v_cat := pg_temp.cat(v_rel, 'pp baby', 'baby');
  v_e := pg_temp.entry(v_rel, v_cat, 'pp plan');
  -- Other plans with content, so every read has something in it.
  v_e2 := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'pp trips'), 'pp trip');
  v_cl := pg_temp.block(v_rel, v_e2, 'pp cl');
  PERFORM pg_temp.item(v_rel, v_cl, 'pp due', v_a, current_date);
  PERFORM pg_temp.item(v_rel, v_cl, 'pp later', v_b, current_date + 3, v_a);
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(v_blk, v_e, 'pick_list', '{"title":"Names we like","kind":"names"}', NULL, NULL, NULL);
  FOR i IN 1..6 LOOP
    v_n := v_n || pg_temp.id('pp n' || i);
    PERFORM public.save_planning_rich_item(pg_temp.id('pp n' || i), v_blk, NULL, jsonb_build_object('label', 'Name ' || i), NULL);
  END LOOP;
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.save_planning_rich_item(pg_temp.id('pp n7'), v_blk, NULL, '{"label":"Kofi''s pick"}', NULL);
  PERFORM pg_temp.no_user();
  -- Round 7: a Date nights category with its bank, one matched idea and a
  -- past date night, so the captures include the bank, the log and Surprise.
  v_dncat := pg_temp.cat(v_rel, 'pp dates', 'date_nights');
  PERFORM pg_temp.as_user(v_a);
  v_dnblk := (public.get_planning_date_nights(v_dncat) ->> 'ideas_block_id')::uuid;
  PERFORM public.set_planning_item_like((SELECT id FROM public.planning_block_items WHERE block_id = v_dnblk ORDER BY sort_key LIMIT 1), true);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.set_planning_item_like((SELECT id FROM public.planning_block_items WHERE block_id = v_dnblk ORDER BY sort_key LIMIT 1), true);
  PERFORM pg_temp.no_user();
  v_dnpast := pg_temp.entry(v_rel, v_dncat, 'pp past date');
  v_dnblk := pg_temp.block(v_rel, v_dnpast, 'pp past when', 'date', '{}');
  UPDATE public.planning_blocks SET date_start = current_date - 7 WHERE id = v_dnblk;

  -- reads_identical_after_unmatched_heart.
  FOREACH v_kind IN ARRAY ARRAY['names', 'ideas'] LOOP
    UPDATE public.planning_blocks SET payload = jsonb_set(payload, '{kind}', to_jsonb(v_kind)) WHERE id = v_blk;
    v_before := pg_temp.capture(v_a, v_rel, v_e, v_cat);
    PERFORM pg_temp.like_(v_b, v_n[1], true);
    PERFORM pg_temp.like_(v_b, v_n[2], true);
    PERFORM pg_temp.like_(v_b, v_n[3], true);
    PERFORM pg_temp.like_(v_b, v_n[3], false);
    PERFORM pg_temp.like_(v_b, v_n[3], true);
    PERFORM pg_temp.like_(v_b, v_n[4], true);
    PERFORM pg_temp.like_(v_b, v_n[4], false);
    v_after := pg_temp.capture(v_a, v_rel, v_e, v_cat);
    FOR k IN SELECT jsonb_object_keys(v_before) LOOP
      PERFORM pg_temp.want(v_kind || ': ' || k || ' identical after Kofi''s hearts', v_after ->> k, v_before ->> k);
    END LOOP;
    PERFORM pg_temp.want(v_kind || ': no heart keys', pg_temp.bad_keys(
      (SELECT jsonb_agg(CASE WHEN left(value #>> '{}', 1) IN ('{', '[') THEN (value #>> '{}')::jsonb ELSE value END)
       FROM jsonb_each(v_after) WHERE key <> 'export_bundle')), NULL);
    -- Round 7: Ama's own bank like is in her own export (with its liked_at);
    -- nothing of Kofi's is.
    PERFORM pg_temp.want(v_kind || ': export lists only Ama''s likes',
      (SELECT count(*)::text FROM jsonb_path_query((v_after ->> 'export_bundle')::jsonb, 'strict $.**.planning_likes[*]')),
      (SELECT count(*)::text FROM public.planning_item_likes WHERE user_id = v_a));
    -- Reset Kofi's hearts for the next kind.
    DELETE FROM public.planning_item_likes WHERE user_id = v_b;
  END LOOP;
  UPDATE public.planning_blocks SET payload = jsonb_set(payload, '{kind}', '"names"') WHERE id = v_blk;

  -- Names never show who added them, in any read; ideas do.
  PERFORM pg_temp.as_user(v_a);
  v_o := public.get_planning_entry(v_e);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('names: no adder', (SELECT string_agg(DISTINCT coalesce(i2 ->> 'created_by', 'null'), ',')
    FROM jsonb_array_elements(v_o -> 'blocks') b, jsonb_array_elements(b -> 'items') i2
    WHERE b ->> 'block_type' = 'pick_list'), 'null');
  PERFORM pg_temp.want('names: no member id in the list', (SELECT bool_or(position(v_a::text IN b::text) > 0 OR position(v_b::text IN b::text) > 0)::text
    FROM jsonb_array_elements(v_o -> 'blocks') b WHERE b ->> 'block_type' = 'pick_list'), 'false');
  PERFORM pg_temp.want('names: adder kept on the row', (SELECT created_by::text FROM public.planning_block_items WHERE id = pg_temp.id('pp n7')), v_b::text);
  PERFORM pg_temp.want('names: no activity for adds', (SELECT count(*)::text FROM public.planning_activity_events
    WHERE relationship_id = v_rel AND subject_id = ANY (v_n || pg_temp.id('pp n7'))), '0');

  -- Ideas lists keep "added by".
  UPDATE public.planning_blocks SET payload = jsonb_set(payload, '{kind}', '"ideas"') WHERE id = v_blk;
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('ideas: adder shown', public.planning_v2_item_object(pg_temp.id('pp n7')) ->> 'created_by', v_b::text);
  PERFORM pg_temp.no_user();
  UPDATE public.planning_blocks SET payload = jsonb_set(payload, '{kind}', '"names"') WHERE id = v_blk;

  -- match_reveals_only_the_match: Kofi hearted name 1 earlier; Ama hearts it now.
  PERFORM pg_temp.like_(v_b, v_n[1], true);
  UPDATE public.planning_item_likes SET liked_at = clock_timestamp() - interval '3 days' WHERE user_id = v_b AND item_id = v_n[1];
  PERFORM pg_temp.like_(v_b, v_n[2], true);
  v_before := pg_temp.capture(v_a, v_rel, v_e, v_cat);
  v_sig := v_before ->> 'signal';
  v_r := pg_temp.like_(v_a, v_n[1], true);
  v_after := pg_temp.capture(v_a, v_rel, v_e, v_cat);
  SELECT string_agg(regexp_replace(x, '\[\d+\]', '[]', 'g'), ',' ORDER BY x) INTO v_paths
    FROM pg_temp.jdiff((v_before ->> 'entry')::jsonb, (v_after ->> 'entry')::jsonb) x;
  PERFORM pg_temp.want('match changes only the heart keys', v_paths,
    '$.blocks[].items[].liked_by_me,$.blocks[].items[].matched,$.blocks[].items[].matched_at');
  SELECT liked_at::text INTO v_my_at FROM public.planning_item_likes WHERE user_id = v_a AND item_id = v_n[1];
  PERFORM pg_temp.want('matched_at is Ama''s own (the later)', (v_r ->> 'matched_at')::timestamptz::text, v_my_at);
  PERFORM pg_temp.want('one signal bump', (v_after ->> 'signal' IS DISTINCT FROM v_sig)::text, 'true');
  FOR k IN SELECT jsonb_object_keys(v_before) LOOP
    CONTINUE WHEN k IN ('entry', 'signal', 'export_bundle');
    PERFORM pg_temp.want('match: ' || k || ' unchanged', v_after ->> k, v_before ->> k);
  END LOOP;
  PERFORM pg_temp.want('matched_at only on matched items', (SELECT count(*)::text
    FROM jsonb_array_elements((v_after ->> 'entry')::jsonb -> 'blocks') b, jsonb_array_elements(b -> 'items') i2
    WHERE i2 ->> 'matched_at' IS NOT NULL AND (i2 ->> 'matched')::boolean IS NOT TRUE), '0');

  -- Error-shape oracle: Ama hearting name 2 (Kofi hearted) and name 5 (he didn't) gives the same keys and
  -- the same liked_by_me; only matched differs, which is the match itself.
  v_r := pg_temp.like_(v_a, v_n[2], true);
  v_r2 := pg_temp.like_(v_a, v_n[5], true);
  PERFORM pg_temp.want('same keys', (SELECT string_agg(x, ',' ORDER BY x) FROM jsonb_object_keys(v_r) x),
    (SELECT string_agg(x, ',' ORDER BY x) FROM jsonb_object_keys(v_r2) x));
  PERFORM pg_temp.want('same liked_by_me', v_r ->> 'liked_by_me', v_r2 ->> 'liked_by_me');
  PERFORM pg_temp.want('no matched_at without a match', v_r2 ->> 'matched_at', NULL);

  -- Direct table access is denied.
  SET LOCAL ROLE authenticated;
  BEGIN
    PERFORM count(*) FROM public.planning_item_likes;
    RAISE EXCEPTION 'CONTRACT VIOLATED: authenticated can read planning_item_likes';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  RESET ROLE;
  SET LOCAL ROLE anon;
  BEGIN
    PERFORM count(*) FROM public.planning_item_likes;
    RAISE EXCEPTION 'CONTRACT VIOLATED: anon can read planning_item_likes';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  RESET ROLE;

  -- No push of any kind for either person, across the whole test.
  PERFORM pg_temp.want('no pushes', (SELECT count(*)::text FROM public.scheduled_notifications WHERE user_id IN (v_a, v_b)), '0');

  -- Outsider.
  PERFORM pg_temp.as_user(pg_temp.a(v_out));
  BEGIN
    PERFORM public.get_planning_entry(v_e);
    RAISE EXCEPTION 'CONTRACT VIOLATED: outsider read the plan';
  EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE 'CONTRACT%' THEN RAISE; END IF;
    PERFORM pg_temp.want('outsider entry', (SQLERRM LIKE '%not_found%')::text, 'true');
  END;
  BEGIN
    PERFORM public.set_planning_item_like(v_n[1], true);
    RAISE EXCEPTION 'CONTRACT VIOLATED: outsider hearted';
  EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE 'CONTRACT%' THEN RAISE; END IF;
    PERFORM pg_temp.want('outsider like', (SQLERRM LIKE '%not_found%')::text, 'true');
  END;
  PERFORM pg_temp.no_user();

  -- Grants.
  PERFORM pg_temp.want('anon like', has_function_privilege('anon', 'public.set_planning_item_like(uuid, boolean)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('anon state', has_function_privilege('anon', 'public.planning_v2_like_state(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('anon baby move', has_function_privilege('anon', 'public.planning_v2_move_baby_names()', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('anon wedding move', has_function_privilege('anon', 'public.planning_v2_move_wedding_guests()', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('anon bills move', has_function_privilege('anon', 'public.planning_v2_migrate_bill_repeats()', 'EXECUTE')::text, 'false');
END $$;

-- Template names have no hearts and can't be hearted.
DO $$
DECLARE v_rel uuid := pg_temp.couple('ppt'); v_e uuid; v_blk uuid; v_t uuid;
BEGIN
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'ppt baby', 'baby'), 'ppt tpl');
  UPDATE public.planning_entries SET is_template = true WHERE id = v_e;
  v_blk := pg_temp.block(v_rel, v_e, 'ppt names', 'pick_list', '{"title":"Names","kind":"names"}');
  v_t := pg_temp.item(v_rel, v_blk, 'ppt yaa');
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  BEGIN
    PERFORM public.set_planning_item_like(v_t, true);
    RAISE EXCEPTION 'CONTRACT VIOLATED: template hearted';
  EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE 'CONTRACT%' THEN RAISE; END IF;
  END;
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('template no hearts', (SELECT count(*)::text FROM public.planning_item_likes WHERE item_id = v_t), '0');
END $$;

ROLLBACK;
