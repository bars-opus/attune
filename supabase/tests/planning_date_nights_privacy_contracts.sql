-- supabase/tests/planning_date_nights_privacy_contracts.sql
-- Round 7 Task 5 (docs/superpowers/plans/2026-12-05-planning-workspace-round7.md):
-- the privacy proof for Date nights. Ama (the reader) must not be able to
-- tell whether Kofi has liked an idea she hasn't liked, or when: not from
-- what "Surprise us" returns or can't return, its empty reply, its skip
-- handling or its effects; not from the bank's read, creation or revival;
-- not from the log; not from her export. Only a match (Round 6) changes
-- what she sees. Round 6's planning_pick_privacy_contracts.sql also
-- captures these reads.
-- One BEGIN ... ROLLBACK. attune_spec3a only.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.like_(p_user uuid, p_id uuid, p_on boolean) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.as_user(p_user);
  PERFORM public.set_planning_item_like(p_id, p_on);
  PERFORM pg_temp.no_user();
END $$;
-- N Surprise replies under a fixed seed, as one text.
CREATE FUNCTION pg_temp.seq(p_user uuid, p_cat uuid, p_n int, p_skip uuid DEFAULT NULL) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v text;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  PERFORM setseed(0.42);
  SELECT jsonb_agg(public.surprise_planning_date(p_cat, p_skip) ORDER BY g)::text INTO v FROM generate_series(1, p_n) g;
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.reads(p_user uuid, p_cat uuid) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v text;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.get_planning_date_nights(p_cat)::text || '#' || public.list_planning_date_log(p_cat, NULL, NULL, 100)::text;
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
-- Everything stored that anyone could read about the relationship.
CREATE FUNCTION pg_temp.state(p_rel uuid) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce((SELECT jsonb_agg(to_jsonb(e) ORDER BY e.id) FROM public.planning_entries e WHERE e.relationship_id = p_rel)::text, '')
      || coalesce((SELECT jsonb_agg(to_jsonb(b) ORDER BY b.id) FROM public.planning_blocks b WHERE b.relationship_id = p_rel)::text, '')
      || coalesce((SELECT jsonb_agg(to_jsonb(i) ORDER BY i.id) FROM public.planning_block_items i WHERE i.relationship_id = p_rel)::text, '')
      || coalesce((SELECT jsonb_agg(to_jsonb(s) ORDER BY s.user_id, s.entry_id) FROM public.planning_entry_seen s WHERE s.relationship_id = p_rel)::text, '')
      || coalesce((SELECT to_jsonb(s)::text FROM public.planning_change_signals s WHERE s.relationship_id = p_rel), '')
      || (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = p_rel)::text
      || (SELECT count(*) FROM public.planning_expense_events WHERE relationship_id = p_rel)::text
      || (SELECT count(*) FROM public.planning_reminder_log)::text
      || (SELECT count(*) FROM public.scheduled_notifications)::text $$;
CREATE FUNCTION pg_temp.bad_keys(v jsonb) RETURNS text LANGUAGE sql AS $$
  SELECT string_agg(DISTINCT k, ',') FROM (
    SELECT jsonb_path_query(v, 'strict $.** ? (@.type() == "object").keyvalue().key') #>> '{}' AS k) x
  WHERE k IN ('liked_by', 'likes', 'hearts', 'like_count', 'partner_liked', 'liked_at', 'liked_by_me', 'matched') $$;

DO $$
DECLARE
  v_rel uuid := pg_temp.couple('dp'); v_a uuid; v_b uuid; v_cat uuid; v_blk uuid; v_bank uuid; v_i uuid[];
  v_s1 text; v_s2 text; v_r0 text; v_r1 text; v_r2 text; v_before text; v_x1 text; v_x2 text; v_past uuid; v_d uuid;
  v_eb1 text; v_eb2 text; i int; v_q bigint := (SELECT count(*) FROM public.scheduled_notifications);
  v_fresh uuid; v_fblk uuid; v_fi uuid[];
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);   -- Ama = A (the reader), Kofi = B
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (v_a, v_b);
  v_cat := pg_temp.cat(v_rel, 'dp dates', 'date_nights');
  PERFORM pg_temp.as_user(v_a);
  v_bank := (public.get_planning_date_nights(v_cat) ->> 'ideas_entry_id')::uuid;
  v_blk := (SELECT id FROM public.planning_blocks WHERE entry_id = v_bank AND block_type = 'pick_list');
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.save_planning_rich_item(gen_random_uuid(), v_blk, NULL, '{"label":"Kayaking"}', NULL);
  PERFORM public.save_planning_rich_item(gen_random_uuid(), v_blk, NULL, '{"label":"Pottery class"}', NULL);
  PERFORM pg_temp.no_user();
  SELECT array_agg(id ORDER BY sort_key, id) INTO v_i FROM public.planning_block_items WHERE block_id = v_blk AND deleted_at IS NULL;
  -- A past date night (with place and "What we loved") and an upcoming one.
  v_past := pg_temp.entry(v_rel, v_cat, 'dp past');
  v_d := pg_temp.block(v_rel, v_past, 'dp past when', 'date', '{}');
  UPDATE public.planning_blocks SET date_start = current_date - 5 WHERE id = v_d;
  PERFORM pg_temp.block(v_rel, v_past, 'dp past where', 'place', '{"title":"Where","name":"Labadi Beach"}');
  v_d := pg_temp.block(v_rel, v_past, 'dp past loved', 'text', '{}');
  UPDATE public.planning_blocks SET plain_text = E'What we loved\nThe sunset' WHERE id = v_d;
  v_d := pg_temp.block(v_rel, pg_temp.entry(v_rel, v_cat, 'dp next'), 'dp next when', 'date', '{}');
  UPDATE public.planning_blocks SET date_start = current_date + 5 WHERE id = v_d;
  -- One match first, so Surprise has something to return.
  PERFORM pg_temp.like_(v_a, v_i[1], true);
  PERFORM pg_temp.like_(v_b, v_i[1], true);
  PERFORM pg_temp.like_(v_a, v_i[2], true);
  PERFORM pg_temp.like_(v_b, v_i[2], true);

  -- surprise_sequence_identical, bank_read_identical, log_identical, export.
  v_s1 := pg_temp.seq(v_a, v_cat, 50);
  v_x1 := pg_temp.reads(v_a, v_cat);
  v_eb1 := (public.export_bundle(v_a, ARRAY[v_rel]) - 'generated_at')::text;
  v_r1 := public.export_relationship(v_a, v_rel)::text;
  PERFORM pg_temp.like_(v_b, v_i[4], true);
  PERFORM pg_temp.like_(v_b, v_i[5], true);
  PERFORM pg_temp.like_(v_b, v_i[6], true);
  PERFORM pg_temp.like_(v_b, v_i[7], true);
  PERFORM pg_temp.like_(v_b, v_i[6], false);
  PERFORM pg_temp.like_(v_b, v_i[6], true);
  v_s2 := pg_temp.seq(v_a, v_cat, 50);
  PERFORM pg_temp.want('surprise_sequence_identical', v_s2, v_s1);
  PERFORM pg_temp.want('sequence is not empty', (v_s1 LIKE '%"id"%')::text, 'true');
  PERFORM pg_temp.want('bank read and log identical', pg_temp.reads(v_a, v_cat), v_x1);
  PERFORM pg_temp.want('Ama export identical', (public.export_bundle(v_a, ARRAY[v_rel]) - 'generated_at')::text, v_eb1);
  PERFORM pg_temp.want('relationship export identical', public.export_relationship(v_a, v_rel)::text, v_r1);
  PERFORM pg_temp.want('relationship export carries the ideas', (position('Kayaking' IN v_r1) > 0)::text, 'true');
  PERFORM pg_temp.want('no like data in relationship export', pg_temp.bad_keys(v_r1::jsonb), NULL);
  PERFORM pg_temp.want('Kofi exports his own likes', (SELECT count(*)::text FROM jsonb_path_query(
    public.export_bundle(v_b, ARRAY[v_rel]), 'strict $.**.planning_likes[*]')),
    (SELECT count(*)::text FROM public.planning_item_likes WHERE user_id = v_b));
  PERFORM pg_temp.want('log has no like keys', pg_temp.bad_keys(split_part(pg_temp.reads(v_a, v_cat), '#', 2)::jsonb), NULL);
  PERFORM pg_temp.want('log row', split_part(pg_temp.reads(v_a, v_cat), '#', 2)::jsonb -> 'rows' -> 0 ->> 'place_name', 'Labadi Beach');

  -- surprise_never_picks_unmatched (either person).
  FOR i IN 1..300 LOOP
    IF (SELECT (public.surprise_planning_date(v_cat, NULL) -> 'idea' ->> 'id')::uuid FROM (SELECT pg_temp.as_user(v_a)) x)
         <> ALL (v_i[1:2])
       OR (SELECT (public.surprise_planning_date(v_cat, NULL) -> 'idea' ->> 'id')::uuid FROM (SELECT pg_temp.as_user(v_b)) x)
         <> ALL (v_i[1:2]) THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: Surprise returned a one-sided like';
    END IF;
  END LOOP;
  PERFORM pg_temp.no_user();

  -- surprise_skip_oracle: skipping an idea Kofi liked (4) = skipping one nobody
  -- liked (3) = a foreign id = a random uuid; no error.
  v_r0 := pg_temp.seq(v_a, v_cat, 10, v_i[3]);
  PERFORM pg_temp.want('skip Kofi-liked = skip unliked', pg_temp.seq(v_a, v_cat, 10, v_i[4]), v_r0);
  PERFORM pg_temp.want('skip foreign = skip unliked', pg_temp.seq(v_a, v_cat, 10,
    (SELECT id FROM public.planning_block_items WHERE relationship_id <> v_rel LIMIT 1)), v_r0);
  PERFORM pg_temp.want('skip random = skip unliked', pg_temp.seq(v_a, v_cat, 10, gen_random_uuid()), v_r0);
  PERFORM pg_temp.want('no skip = skip unliked', pg_temp.seq(v_a, v_cat, 10, NULL), v_r0);

  -- surprise_writes_nothing.
  v_before := pg_temp.state(v_rel);
  FOR i IN 1..50 LOOP
    PERFORM pg_temp.seq(v_a, v_cat, 1);
    PERFORM pg_temp.seq(v_b, v_cat, 1, v_i[1]);
  END LOOP;
  PERFORM pg_temp.want('surprise_writes_nothing', pg_temp.state(v_rel), v_before);

  -- has_matches changes only with a match: Ama likes 4 (Kofi's) → a match.
  PERFORM pg_temp.like_(v_a, v_i[4], true);
  PERFORM pg_temp.want('a match joins the candidates', (pg_temp.seq(v_a, v_cat, 50) LIKE '%' || v_i[4] || '%')::text, 'true');

  -- surprise_empty_identical: a fresh relationship, bank with no likes.
  v_fresh := pg_temp.couple('dpf');
  v_cat := pg_temp.cat(v_fresh, 'dpf dates', 'date_nights');
  PERFORM pg_temp.as_user(pg_temp.a(v_fresh));
  v_fblk := (public.get_planning_date_nights(v_cat) ->> 'ideas_block_id')::uuid;
  PERFORM pg_temp.no_user();
  SELECT array_agg(id ORDER BY sort_key) INTO v_fi FROM public.planning_block_items WHERE block_id = v_fblk;
  v_r0 := pg_temp.seq(pg_temp.a(v_fresh), v_cat, 5) || pg_temp.reads(pg_temp.a(v_fresh), v_cat);
  FOR i IN 1..8 LOOP PERFORM pg_temp.like_(pg_temp.b(v_fresh), v_fi[i], true); END LOOP;   -- Kofi likes everything
  v_r1 := pg_temp.seq(pg_temp.a(v_fresh), v_cat, 5) || pg_temp.reads(pg_temp.a(v_fresh), v_cat);
  FOR i IN 1..8 LOOP PERFORM pg_temp.like_(pg_temp.b(v_fresh), v_fi[i], false); END LOOP;
  FOR i IN 1..3 LOOP PERFORM pg_temp.like_(pg_temp.a(v_fresh), v_fi[i], true); END LOOP;   -- Ama likes 3 alone
  v_r2 := pg_temp.seq(pg_temp.a(v_fresh), v_cat, 5) || pg_temp.reads(pg_temp.a(v_fresh), v_cat);
  PERFORM pg_temp.want('empty: Kofi liked everything', v_r1, v_r0);
  PERFORM pg_temp.want('empty: Ama liked alone', v_r2, v_r0);
  PERFORM pg_temp.want('empty reply', split_part(v_r0, '[', 2), '{"idea": null}, {"idea": null}, {"idea": null}, {"idea": null}, {"idea": null}]{"has_matches": false, "ideas_block_id": "' || v_fblk || '", "ideas_entry_id": "'
    || (SELECT entry_id FROM public.planning_blocks WHERE id = v_fblk) || '"}#{"rows": ');

  -- No push of any kind across the test.
  PERFORM pg_temp.want('no pushes', (SELECT count(*) FROM public.scheduled_notifications)::text, v_q::text);
END $$;

-- bank_creation_reveals_nothing: made by Kofi's call or by Ama's, the bank
-- rows are the same (apart from ids and times), name no one and record nothing.
DO $$
DECLARE v_r1 uuid := pg_temp.couple('dpk'); v_r2 uuid := pg_temp.couple('dpa'); v_c1 uuid; v_c2 uuid; v_s1 text; v_s2 text;
BEGIN
  v_c1 := pg_temp.cat(v_r1, 'dpk dates', 'date_nights');
  v_c2 := pg_temp.cat(v_r2, 'dpa dates', 'date_nights');
  PERFORM pg_temp.as_user(pg_temp.b(v_r1)); PERFORM public.get_planning_date_nights(v_c1);
  PERFORM pg_temp.as_user(pg_temp.a(v_r2)); PERFORM public.get_planning_date_nights(v_c2);
  PERFORM pg_temp.no_user();
  SELECT string_agg(x, '|' ORDER BY x) INTO v_s1 FROM (
    SELECT (to_jsonb(e) - ARRAY['id','relationship_id','category_id','created_at','updated_at','last_activity_at'])::text x
      FROM public.planning_entries e WHERE e.category_id = v_c1
    UNION ALL SELECT (to_jsonb(b) - ARRAY['id','relationship_id','entry_id','created_at','updated_at'])::text
      FROM public.planning_blocks b WHERE b.relationship_id = v_r1
    UNION ALL SELECT (to_jsonb(i) - ARRAY['id','relationship_id','block_id','created_at','updated_at'])::text
      FROM public.planning_block_items i WHERE i.relationship_id = v_r1) q;
  SELECT string_agg(x, '|' ORDER BY x) INTO v_s2 FROM (
    SELECT (to_jsonb(e) - ARRAY['id','relationship_id','category_id','created_at','updated_at','last_activity_at'])::text x
      FROM public.planning_entries e WHERE e.category_id = v_c2
    UNION ALL SELECT (to_jsonb(b) - ARRAY['id','relationship_id','entry_id','created_at','updated_at'])::text
      FROM public.planning_blocks b WHERE b.relationship_id = v_r2
    UNION ALL SELECT (to_jsonb(i) - ARRAY['id','relationship_id','block_id','created_at','updated_at'])::text
      FROM public.planning_block_items i WHERE i.relationship_id = v_r2) q;
  PERFORM pg_temp.want('same bank whoever made it', v_s1, v_s2);
  PERFORM pg_temp.want('names no one', (position(pg_temp.b(v_r1)::text IN v_s1) = 0 AND position(pg_temp.a(v_r1)::text IN v_s1) = 0)::text, 'true');
  PERFORM pg_temp.want('no events', (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id IN (v_r1, v_r2))::text, '0');
  -- Grants.
  PERFORM pg_temp.want('anon surprise', has_function_privilege('anon', 'public.surprise_planning_date(uuid, uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('anon log', has_function_privilege('anon', 'public.list_planning_date_log(uuid, date, uuid, integer)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('anon bank read', has_function_privilege('anon', 'public.get_planning_date_nights(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('auth bank helper', has_function_privilege('authenticated', 'public.planning_v2_date_bank(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('anon bank helper', has_function_privilege('anon', 'public.planning_v2_date_bank(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('auth seeds', has_function_privilege('authenticated', 'public.planning_v2_date_idea_seeds()', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('auth category helper', has_function_privilege('authenticated', 'public.planning_v2_date_category(uuid)', 'EXECUTE')::text, 'false');
END $$;

\echo 'planning date nights privacy contracts: PASS'
ROLLBACK;
