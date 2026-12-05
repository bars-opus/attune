-- supabase/tests/planning_pick_list_contracts.sql
-- Round 6 Task 4 (docs/superpowers/plans/2026-12-05-planning-workspace-round6.md):
-- the private-like model, built once. A pick_list block (kind names|ideas)
-- holds shared items; each person's hearts live in planning_item_likes and
-- are never shown to the other. Only a match (both hearted) shows, with
-- matched_at = the later heart. An un-matched heart touches nothing anyone
-- else can read. Names-kind items never expose who added them (owner
-- ruling 2026-12-05).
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
CREATE FUNCTION pg_temp.pick(p_user uuid, p_id uuid, p_blk uuid, p_fields jsonb) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb; v_ver int;
BEGIN
  SELECT version INTO v_ver FROM public.planning_block_items WHERE id = p_id;
  PERFORM pg_temp.as_user(p_user);
  v := public.save_planning_rich_item(p_id, p_blk, v_ver, p_fields, NULL);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.like_(p_user uuid, p_id uuid, p_on boolean) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.set_planning_item_like(p_id, p_on);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.view(p_user uuid, p_id uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.planning_v2_item_object(p_id);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.state(p_user uuid, p_id uuid) RETURNS text LANGUAGE sql AS $$
  SELECT (v ->> 'liked_by_me') || '/' || (v ->> 'matched') FROM (SELECT pg_temp.view(p_user, p_id) v) x $$;
CREATE FUNCTION pg_temp.sig(p_rel uuid) RETURNS text LANGUAGE sql AS $$
  SELECT to_jsonb(s)::text FROM public.planning_change_signals s WHERE s.relationship_id = p_rel $$;
-- Everything a like must not touch, as one text.
CREATE FUNCTION pg_temp.untouched(p_rel uuid, p_item uuid) RETURNS text LANGUAGE sql AS $$
  SELECT concat_ws('|',
    (SELECT version || '@' || updated_at FROM public.planning_block_items WHERE id = p_item),
    (SELECT b.version || '@' || b.updated_at FROM public.planning_blocks b JOIN public.planning_block_items i ON i.block_id = b.id WHERE i.id = p_item),
    (SELECT e.last_activity_at || '@' || e.updated_at || '@' || coalesce(e.last_activity_by::text, '') FROM public.planning_entries e
       JOIN public.planning_blocks b ON b.entry_id = e.id JOIN public.planning_block_items i ON i.block_id = b.id WHERE i.id = p_item),
    (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = p_rel),
    (SELECT count(*) FROM public.scheduled_notifications n JOIN public.relationships r ON n.user_id IN (r.user_a, r.user_b) WHERE r.id = p_rel),
    (SELECT count(*) FROM public.planning_expense_events WHERE relationship_id = p_rel)) $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('pk1'); v_a uuid; v_b uuid; v_e uuid; v_blk uuid := pg_temp.id('pk1 names');
        v_ideas uuid := pg_temp.id('pk1 ideas'); v_esi uuid := pg_temp.id('pk1 esi'); v_o jsonb; v_r text; v_u text;
        v_s text; v_ev int; v_new uuid; v_idea uuid := pg_temp.id('pk1 idea');
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'pk1 baby', 'baby'), 'pk1 plan');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(v_blk, v_e, 'pick_list', '{"title":"Names we like","kind":"names"}', NULL, NULL, NULL);
  PERFORM public.add_planning_block(v_ideas, v_e, 'pick_list', '{"title":"Ideas","kind":"ideas"}', NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('no kind', (pg_temp.try(v_a, format('SELECT public.add_planning_block(%L,%L,%L,%L::jsonb,NULL,NULL,NULL)',
    gen_random_uuid(), v_e, 'pick_list', '{"title":"x"}')) LIKE '%invalid_input%')::text, 'true');
  PERFORM pg_temp.want('bad kind', (pg_temp.try(v_a, format('SELECT public.add_planning_block(%L,%L,%L,%L::jsonb,NULL,NULL,NULL)',
    gen_random_uuid(), v_e, 'pick_list', '{"kind":"votes"}')) LIKE '%invalid_input%')::text, 'true');
  -- Names.
  v_ev := (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel);
  v_o := pg_temp.pick(v_a, v_esi, v_blk, '{"label":"Esi"}');
  PERFORM pg_temp.want('text', v_o ->> 'text', 'Esi');
  PERFORM pg_temp.want('names hide the adder', v_o ->> 'created_by', NULL);
  PERFORM pg_temp.want('stored adder', (SELECT created_by::text FROM public.planning_block_items WHERE id = v_esi), v_a::text);
  PERFORM pg_temp.want('fresh state', (v_o ->> 'liked_by_me') || '/' || (v_o ->> 'matched') || '/' || coalesce(v_o ->> 'matched_at', '-'),
    'false/false/-');
  PERFORM pg_temp.want('names add records no activity',
    (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel)::text, v_ev::text);
  v_r := pg_temp.try(v_b, format('SELECT public.save_planning_rich_item(%L,%L,NULL,%L::jsonb,NULL)',
    gen_random_uuid(), v_blk, '{"label":" esi "}'));
  PERFORM pg_temp.want('duplicate', (v_r LIKE '%duplicate%')::text, 'true');
  v_o := pg_temp.pick(v_b, v_esi, v_blk, '{"label":"Esi","note":"Born on Sunday"}');
  PERFORM pg_temp.want('note', v_o ->> 'notes', 'Born on Sunday');
  v_o := pg_temp.pick(v_b, v_esi, v_blk, '{"label":"Esi","note":"  "}');
  PERFORM pg_temp.want('blank note clears', v_o ->> 'notes', NULL);
  PERFORM pg_temp.want('long label', (pg_temp.try(v_a, format('SELECT public.save_planning_rich_item(%L,%L,NULL,%L::jsonb,NULL)',
    gen_random_uuid(), v_blk, jsonb_build_object('label', repeat('x', 121)))) LIKE '%invalid_input%')::text, 'true');
  -- Ideas keep the adder.
  v_o := pg_temp.pick(v_a, v_idea, v_ideas, '{"label":"Picnic"}');
  PERFORM pg_temp.want('ideas keep the adder', v_o ->> 'created_by', v_a::text);
  PERFORM pg_temp.want('ideas add records activity',
    ((SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel) > v_ev)::text, 'true');

  -- The match state machine.
  v_s := pg_temp.sig(v_rel); v_u := pg_temp.untouched(v_rel, v_esi);
  v_o := pg_temp.like_(v_a, v_esi, true);
  PERFORM pg_temp.want('reply keys', (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v_o) k),
    'item_id,liked_by_me,matched,matched_at');
  PERFORM pg_temp.want('A likes: A', pg_temp.state(v_a, v_esi), 'true/false');
  PERFORM pg_temp.want('A likes: B', pg_temp.state(v_b, v_esi), 'false/false');
  PERFORM pg_temp.want('no match: no signal', pg_temp.sig(v_rel), v_s);
  PERFORM pg_temp.want('no match: untouched', pg_temp.untouched(v_rel, v_esi), v_u);
  PERFORM pg_temp.like_(v_a, v_esi, true);   -- twice is harmless
  PERFORM pg_temp.want('twice', (SELECT count(*)::text FROM public.planning_item_likes WHERE item_id = v_esi), '1');
  v_o := pg_temp.like_(v_b, v_esi, true);
  PERFORM pg_temp.want('B likes: match', v_o ->> 'matched', 'true');
  PERFORM pg_temp.want('A sees match', pg_temp.state(v_a, v_esi), 'true/true');
  PERFORM pg_temp.want('matched_at = B''s', (pg_temp.view(v_a, v_esi) ->> 'matched_at')::timestamptz::text,
    (SELECT liked_at::text FROM public.planning_item_likes WHERE item_id = v_esi AND user_id = v_b));
  PERFORM pg_temp.want('match: signal bumped', (pg_temp.sig(v_rel) IS DISTINCT FROM v_s)::text, 'true');
  PERFORM pg_temp.want('match: untouched', pg_temp.untouched(v_rel, v_esi), v_u);
  v_s := pg_temp.sig(v_rel);
  v_o := pg_temp.like_(v_a, v_esi, false);
  PERFORM pg_temp.want('break: A', pg_temp.state(v_a, v_esi), 'false/false');
  PERFORM pg_temp.want('break: B', pg_temp.state(v_b, v_esi), 'true/false');
  PERFORM pg_temp.want('break: matched_at null', pg_temp.view(v_b, v_esi) ->> 'matched_at', NULL);
  PERFORM pg_temp.want('break: signal bumped', (pg_temp.sig(v_rel) IS DISTINCT FROM v_s)::text, 'true');
  v_s := pg_temp.sig(v_rel);
  PERFORM pg_temp.like_(v_a, v_esi, false);   -- unlike again: nothing
  PERFORM pg_temp.want('unlike again: no signal', pg_temp.sig(v_rel), v_s);
  -- matched_at_is_the_later_heart.
  PERFORM pg_temp.like_(v_a, v_esi, true);
  UPDATE public.planning_item_likes SET liked_at = '2026-11-30 10:00Z' WHERE item_id = v_esi AND user_id = v_a;
  UPDATE public.planning_item_likes SET liked_at = '2026-12-04 10:00Z' WHERE item_id = v_esi AND user_id = v_b;
  PERFORM pg_temp.want('later heart', (pg_temp.view(v_a, v_esi) ->> 'matched_at')::timestamptz::text, '2026-12-04 10:00:00+00');
  UPDATE public.planning_item_likes SET liked_at = '2026-11-30 10:00Z' WHERE item_id = v_esi AND user_id = v_b;
  UPDATE public.planning_item_likes SET liked_at = '2026-12-04 10:00Z' WHERE item_id = v_esi AND user_id = v_a;
  PERFORM pg_temp.want('later heart either way', (pg_temp.view(v_b, v_esi) ->> 'matched_at')::timestamptz::text, '2026-12-04 10:00:00+00');
  PERFORM pg_temp.like_(v_b, v_esi, false);
  PERFORM pg_temp.like_(v_b, v_esi, true);
  PERFORM pg_temp.want('re-like is newest', (pg_temp.view(v_a, v_esi) ->> 'matched_at')::timestamptz::text,
    (SELECT liked_at::text FROM public.planning_item_likes WHERE item_id = v_esi AND user_id = v_b));

  -- The guard: names are never ticked, assigned, dated or cheered.
  PERFORM pg_temp.want('direct tick', (pg_temp.try(v_a, format(
    'UPDATE public.planning_block_items SET checked_at = now(), checked_by = %L WHERE id = %L', v_a, v_esi)) LIKE '%"pick"%')::text, 'true');
  PERFORM pg_temp.want('tick rpc', (pg_temp.try(v_a, format(
    'SELECT public.set_planning_block_item_checked(%L, true, %L, NULL)', v_esi, gen_random_uuid())) LIKE '%invalid_input%')::text, 'true');
  PERFORM pg_temp.want('cheer', (pg_temp.try(v_b, format(
    'SELECT public.set_planning_item_cheer(%L, true)', v_esi)) LIKE '%invalid_input%')::text, 'true');
  PERFORM pg_temp.want('update rpc', (pg_temp.try(v_a, format(
    'SELECT public.update_planning_block_item(%L, %s, %L, NULL, NULL, NULL, NULL)', v_esi, pg_temp.ver(v_esi), 'Esi')) LIKE '%block_type%')::text, 'true');
  -- A like on a non-pick item, and by an outsider.
  PERFORM pg_temp.want('like a checklist item', (pg_temp.try(v_a, format('SELECT public.set_planning_item_like(%L, true)',
    pg_temp.item(v_rel, pg_temp.block(v_rel, v_e, 'pk1 cl'), 'pk1 cl item'))) LIKE '%"pick"%')::text, 'true');
  PERFORM pg_temp.couple('pk1x');
  PERFORM pg_temp.want('outsider', (pg_temp.try(pg_temp.id('pk1x-a'), format('SELECT public.set_planning_item_like(%L, true)', v_esi))
    LIKE '%not_found%')::text, 'true');
  -- Delete and restore keep the hearts.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.delete_planning_block_item(v_esi);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('deleted like refused', (pg_temp.try(v_a, format('SELECT public.set_planning_item_like(%L, false)', v_esi))
    LIKE '%not_found%')::text, 'true');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.restore_planning_block_item(v_esi);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('restored match', pg_temp.state(v_b, v_esi), 'true/true');
  -- The copy has names and notes, no hearts.
  PERFORM pg_temp.pick(v_a, v_esi, v_blk, '{"label":"Esi","note":"Sunday"}');
  v_new := gen_random_uuid();
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.duplicate_planning_entry(v_e, v_new, 'pk1 copy');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('copy names', (SELECT string_agg(i.text || ':' || coalesce(i.notes, '-'), ',' ORDER BY i.text)
    FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
    WHERE b.entry_id = v_new AND b.block_type = 'pick_list' AND b.payload ->> 'kind' = 'names' AND i.deleted_at IS NULL), 'Esi:Sunday');
  PERFORM pg_temp.want('copy no hearts', (SELECT count(*)::text FROM public.planning_item_likes l
    JOIN public.planning_block_items i ON i.id = l.item_id JOIN public.planning_blocks b ON b.id = i.block_id
    WHERE b.entry_id = v_new), '0');
  -- Export: own likes only.
  PERFORM pg_temp.want('export A', (SELECT string_agg(x ->> 'text', ',') FROM jsonb_array_elements(
    public.export_bundle(v_a, ARRAY[v_rel]) -> 'personal' -> 'planning_likes') x), 'Esi');
  PERFORM pg_temp.like_(v_a, v_idea, true);
  PERFORM pg_temp.want('export B no idea', (SELECT string_agg(x ->> 'text', ',') FROM jsonb_array_elements(
    public.export_bundle(v_b, ARRAY[v_rel]) -> 'personal' -> 'planning_likes') x), 'Esi');
  PERFORM pg_temp.want('export A both', (SELECT string_agg(x ->> 'text', ',' ORDER BY x ->> 'text') FROM jsonb_array_elements(
    public.export_bundle(v_a, ARRAY[v_rel]) -> 'personal' -> 'planning_likes') x), 'Esi,Picnic');
END $$;

-- Templates, limits, cascade, grants.
DO $$
DECLARE v_rel uuid := pg_temp.couple('pk2'); v_a uuid; v_e uuid; v_blk uuid; v_t uuid; i int; v_r text;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'pk2 baby', 'baby'), 'pk2 tpl');
  UPDATE public.planning_entries SET is_template = true WHERE id = v_e;
  v_blk := pg_temp.block(v_rel, v_e, 'pk2 names', 'pick_list', '{"title":"Names","kind":"names"}');
  v_t := pg_temp.item(v_rel, v_blk, 'pk2 yaa');
  PERFORM pg_temp.want('template like', (pg_temp.try(v_a, format('SELECT public.set_planning_item_like(%L, true)', v_t))
    LIKE '%"pick"%')::text, 'true');
  UPDATE public.planning_entries SET is_template = false WHERE id = v_e;
  FOR i IN 2..500 LOOP
    INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text)
    VALUES (gen_random_uuid(), v_rel, v_blk, 'r' || lpad(i::text, 4, '0'), 'n' || i);
  END LOOP;
  v_r := pg_temp.try(v_a, format('SELECT public.save_planning_rich_item(%L,%L,NULL,%L::jsonb,NULL)',
    gen_random_uuid(), v_blk, '{"label":"Kofi"}'));
  PERFORM pg_temp.want('501st', (v_r LIKE '%limit_reached%')::text, 'true');
  PERFORM pg_temp.like_(v_a, v_t, true);
  PERFORM pg_temp.want('user cascade', (SELECT string_agg(confdeltype::text, ',' ORDER BY conname) FROM pg_constraint
    WHERE conrelid = 'public.planning_item_likes'::regclass AND contype = 'f'), 'c,c');
  PERFORM pg_temp.want('anon rpc', has_function_privilege('anon', 'public.set_planning_item_like(uuid, boolean)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('auth rpc', has_function_privilege('authenticated', 'public.set_planning_item_like(uuid, boolean)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('auth helper', has_function_privilege('authenticated', 'public.planning_v2_like_state(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('table select', has_table_privilege('authenticated', 'public.planning_item_likes', 'SELECT')::text, 'false');
  PERFORM pg_temp.want('table insert', has_table_privilege('authenticated', 'public.planning_item_likes', 'INSERT')::text, 'false');
  PERFORM pg_temp.want('table update', has_table_privilege('authenticated', 'public.planning_item_likes', 'UPDATE')::text, 'false');
  PERFORM pg_temp.want('table delete', has_table_privilege('authenticated', 'public.planning_item_likes', 'DELETE')::text, 'false');
  PERFORM pg_temp.want('rls', (SELECT relrowsecurity::text FROM pg_class WHERE oid = 'public.planning_item_likes'::regclass), 'true');
  PERFORM pg_temp.want('no triggers', (SELECT count(*)::text FROM pg_trigger WHERE tgrelid = 'public.planning_item_likes'::regclass AND NOT tgisinternal), '0');
  PERFORM pg_temp.want('not realtime', (SELECT count(*)::text FROM pg_publication_tables WHERE tablename = 'planning_item_likes'), '0');
END $$;

ROLLBACK;
