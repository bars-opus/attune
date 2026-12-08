-- supabase/tests/planning_date_ideas_contracts.sql
-- Round 7 Task 3 (docs/superpowers/plans/2026-12-05-planning-workspace-round7.md):
-- each Date nights category has one shared ideas bank (purpose
-- 'date_ideas'): a plan with one ideas pick list (Round 6's private likes),
-- seeded with 8 everyday ideas that name no adder and record no activity.
-- get_planning_date_nights ensures it (finds, revives a deleted one, or
-- creates it). The Date nights starter (v3) drops its "Ideas" link block.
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
CREATE FUNCTION pg_temp.dn(p_user uuid, p_cat uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.get_planning_date_nights(p_cat);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.rows_of(p_rel uuid) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce((SELECT jsonb_agg(to_jsonb(e) ORDER BY e.id) FROM public.planning_entries e WHERE e.relationship_id = p_rel)::text, '')
      || coalesce((SELECT jsonb_agg(to_jsonb(b) ORDER BY b.id) FROM public.planning_blocks b WHERE b.relationship_id = p_rel)::text, '')
      || coalesce((SELECT jsonb_agg(to_jsonb(i) ORDER BY i.id) FROM public.planning_block_items i WHERE i.relationship_id = p_rel)::text, '')
      || coalesce((SELECT to_jsonb(s)::text FROM public.planning_change_signals s WHERE s.relationship_id = p_rel), '')
      || (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = p_rel)::text
      || (SELECT count(*) FROM public.scheduled_notifications)::text $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('di1'); v_a uuid; v_b uuid; v_cat uuid; v_r jsonb; v_r2 jsonb; v_bank uuid; v_blk uuid;
        v_sig text; v_before text; v_q bigint := (SELECT count(*) FROM public.scheduled_notifications); v_idea uuid; v_copy uuid := gen_random_uuid(); v_e uuid; v_s jsonb;
        v_ev bigint; v_at timestamptz;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_cat := pg_temp.cat(v_rel, 'di1 cat', 'date_nights');
  -- A plan in the category sets the bank's currency.
  v_e := pg_temp.entry(v_rel, v_cat, 'di1 date');
  UPDATE public.planning_entries SET currency = 'GHS' WHERE id = v_e;
  v_sig := coalesce((SELECT to_jsonb(s)::text FROM public.planning_change_signals s WHERE s.relationship_id = v_rel), '');
  -- one_bank_ever
  v_r := pg_temp.dn(v_b, v_cat);
  v_bank := (v_r ->> 'ideas_entry_id')::uuid; v_blk := (v_r ->> 'ideas_block_id')::uuid;
  PERFORM pg_temp.want('keys', (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v_r) k), 'has_matches,ideas_block_id,ideas_entry_id');
  PERFORM pg_temp.want('no matches', v_r ->> 'has_matches', 'false');
  PERFORM pg_temp.want('bank row', (SELECT purpose || ' ' || title || ' ' || currency || ' ' || coalesce(created_by::text, '-') || ' '
    || coalesce(last_activity_by::text, '-') || ' ' || is_template FROM public.planning_entries WHERE id = v_bank),
    'date_ideas Date ideas GHS - - false');
  PERFORM pg_temp.want('one ideas list', (SELECT count(*)::text || ' ' || min(block_type) || ' ' || min(payload::text) FROM public.planning_blocks
    WHERE entry_id = v_bank AND deleted_at IS NULL), '1 pick_list {"kind": "ideas", "title": "Date ideas"}');
  PERFORM pg_temp.want('seeded ideas', (SELECT string_agg(text, '|' ORDER BY sort_key) FROM public.planning_block_items WHERE block_id = v_blk),
    'Picnic in the park|Cook something new together|Sunset walk|Movie night at home|Try a new restaurant|Dance class|Stargazing|Game night');
  PERFORM pg_temp.want('no adder', (SELECT count(*) FROM public.planning_block_items WHERE block_id = v_blk AND created_by IS NOT NULL)::text, '0');
  PERFORM pg_temp.want('no activity', (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel)::text, '0');
  PERFORM pg_temp.want('no push', (SELECT count(*) FROM public.scheduled_notifications)::text, v_q::text);
  PERFORM pg_temp.want('no signal bump', coalesce((SELECT to_jsonb(s)::text FROM public.planning_change_signals s WHERE s.relationship_id = v_rel), ''), v_sig);
  -- The second call (by the partner) finds it and changes nothing.
  v_before := pg_temp.rows_of(v_rel);
  v_r2 := pg_temp.dn(v_a, v_cat);
  PERFORM pg_temp.want('same bank', v_r2::text, v_r::text);
  PERFORM pg_temp.want('second call writes nothing', pg_temp.rows_of(v_rel), v_before);
  -- Final review I2: the bank is never counted as a plan (home, category delete).
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('home counts plans only', (SELECT c ->> 'entry_count' FROM jsonb_array_elements(
    public.get_planning_home(v_rel) -> 'categories') c WHERE (c ->> 'id')::uuid = v_cat), '1');
  PERFORM pg_temp.no_user();
  -- The bank in reads: purpose on the object and the summary; no "new" dot.
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('entry purpose', public.get_planning_entry(v_bank) -> 'entry' ->> 'purpose', 'date_ideas');
  PERFORM pg_temp.want('ordinary purpose', public.get_planning_entry(v_e) -> 'entry' ->> 'purpose', NULL);
  PERFORM pg_temp.want('entry has purpose key', (public.get_planning_entry(v_e) -> 'entry' ? 'purpose')::text, 'true');
  v_s := public.planning_v2_entry_summary(v_bank);
  PERFORM pg_temp.want('summary purpose', v_s ->> 'purpose', 'date_ideas');
  PERFORM pg_temp.want('summary has_new', v_s ->> 'has_new', 'false');
  -- A seeded idea's object: no adder, likes as Round 6.
  v_idea := (SELECT id FROM public.planning_block_items WHERE block_id = v_blk ORDER BY sort_key LIMIT 1);
  PERFORM pg_temp.want('idea object', (SELECT jsonb_build_object('c', o -> 'created_by', 'l', o -> 'liked_by_me', 'm', o -> 'matched')::text
    FROM (SELECT public.planning_v2_item_object(v_idea) o) x), '{"c": null, "l": false, "m": false}');
  -- Likes from each: a match, has_matches true.
  PERFORM public.set_planning_item_like(v_idea, true);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.set_planning_item_like(v_idea, true);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('has matches', pg_temp.dn(v_a, v_cat) ->> 'has_matches', 'true');
  -- revive_not_duplicate
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.delete_planning_entry(v_bank);
  PERFORM pg_temp.no_user();
  v_ev := (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel);
  v_at := (SELECT last_activity_at FROM public.planning_entries WHERE id = v_bank);
  v_r2 := pg_temp.dn(v_b, v_cat);
  -- Final review I1: opening the category revives it silently.
  PERFORM pg_temp.want('revive records no activity',
    (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel)::text, v_ev::text);
  PERFORM pg_temp.want('revive: nobody did it', (SELECT coalesce(last_activity_by::text, '-') || ' ' || (last_activity_at = v_at)::text
    FROM public.planning_entries WHERE id = v_bank), '- true');
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('revive: no new dot (deleter)', public.planning_v2_entry_summary(v_bank) ->> 'has_new', 'false');
  PERFORM pg_temp.as_user(v_b);
  PERFORM pg_temp.want('revive: no new dot (opener)', public.planning_v2_entry_summary(v_bank) ->> 'has_new', 'false');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('revived same id', v_r2 ->> 'ideas_entry_id', v_bank::text);
  PERFORM pg_temp.want('revived live', (SELECT (deleted_at IS NULL)::text FROM public.planning_entries WHERE id = v_bank), 'true');
  PERFORM pg_temp.want('ideas back', (SELECT count(*) FROM public.planning_block_items WHERE block_id = v_blk AND deleted_at IS NULL)::text, '8');
  PERFORM pg_temp.want('match back', v_r2 ->> 'has_matches', 'true');
  PERFORM pg_temp.want('one bank', (SELECT count(*) FROM public.planning_entries WHERE category_id = v_cat AND purpose = 'date_ideas')::text, '1');
  -- Final review M4: a bank marked done or put away is open again on the next read, silently.
  UPDATE public.planning_entries SET status = 'done' WHERE id = v_bank;
  v_ev := (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel);
  v_at := (SELECT last_activity_at FROM public.planning_entries WHERE id = v_bank);
  PERFORM pg_temp.dn(v_a, v_cat);
  PERFORM pg_temp.want('done bank reopened', (SELECT status FROM public.planning_entries WHERE id = v_bank), 'active');
  UPDATE public.planning_entries SET status = 'archived' WHERE id = v_bank;
  PERFORM pg_temp.dn(v_b, v_cat);
  PERFORM pg_temp.want('archived bank reopened', (SELECT status FROM public.planning_entries WHERE id = v_bank), 'active');
  PERFORM pg_temp.want('reopen records no activity',
    (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = v_rel)::text, v_ev::text);
  PERFORM pg_temp.want('reopen keeps the activity time', (SELECT (last_activity_at = v_at)::text FROM public.planning_entries WHERE id = v_bank), 'true');
  -- One live bank per category (index).
  PERFORM pg_temp.want('second live bank refused', (pg_temp.err(format(
    'INSERT INTO public.planning_entries (id, relationship_id, category_id, title, purpose) VALUES (%L, %L, %L, %L, %L)',
    gen_random_uuid(), v_rel, v_cat, 'x', 'date_ideas')) LIKE '%planning_entries_one_date_bank%')::text, 'true');
  PERFORM pg_temp.want('template bank refused', (pg_temp.err(format(
    'INSERT INTO public.planning_entries (id, relationship_id, category_id, title, purpose, is_template) VALUES (%L, %L, %L, %L, %L, true)',
    gen_random_uuid(), v_rel, pg_temp.cat(v_rel, 'di1 other', NULL), 'x', 'date_ideas')) LIKE '%planning_purpose_not_template%')::text, 'true');
  PERFORM pg_temp.want('bad purpose refused', (pg_temp.err(format(
    'UPDATE public.planning_entries SET purpose = %L WHERE id = %L', 'other', v_e)) LIKE '%purpose%')::text, 'true');
  -- Duplicating the bank: a plain copy (no purpose), its ideas, no likes.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.duplicate_planning_entry(v_bank, v_copy, 'Ideas copy');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('copy purpose', (SELECT coalesce(purpose, '-') FROM public.planning_entries WHERE id = v_copy), '-');
  PERFORM pg_temp.want('copy ideas', (SELECT count(*) FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
    WHERE b.entry_id = v_copy AND i.deleted_at IS NULL)::text, '8');
  PERFORM pg_temp.want('copy no likes', (SELECT count(*) FROM public.planning_item_likes l JOIN public.planning_block_items i ON i.id = l.item_id
    JOIN public.planning_blocks b ON b.id = i.block_id WHERE b.entry_id = v_copy)::text, '0');
END $$;

-- Final review M1: only ideas lists in the bank count; a names list there never surfaces.
DO $$
DECLARE v_rel uuid := pg_temp.couple('di4'); v_a uuid; v_b uuid; v_cat uuid; v_bank uuid; v_names uuid := gen_random_uuid();
        v_more uuid := gen_random_uuid(); v_esi uuid := gen_random_uuid(); v_hike uuid := gen_random_uuid(); v_s jsonb;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_cat := pg_temp.cat(v_rel, 'di4 cat', 'date_nights');
  v_bank := (pg_temp.dn(v_a, v_cat) ->> 'ideas_entry_id')::uuid;
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.add_planning_block(v_names, v_bank, 'pick_list', '{"title":"Names","kind":"names"}', NULL, NULL, NULL);
  PERFORM public.save_planning_rich_item(v_esi, v_names, NULL, '{"label":"Esi"}', NULL);
  PERFORM public.set_planning_item_like(v_esi, true);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.set_planning_item_like(v_esi, true);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('a names match is no date match', pg_temp.dn(v_a, v_cat) ->> 'has_matches', 'false');
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('surprise skips names', public.surprise_planning_date(v_cat)::text, '{"idea": null}');
  -- A second ideas list in the bank counts, for both.
  PERFORM public.add_planning_block(v_more, v_bank, 'pick_list', '{"title":"More","kind":"ideas"}', NULL, NULL, v_names);
  PERFORM public.save_planning_rich_item(v_hike, v_more, NULL, '{"label":"Hike"}', NULL);
  PERFORM public.set_planning_item_like(v_hike, true);
  PERFORM pg_temp.as_user(v_b);
  PERFORM public.set_planning_item_like(v_hike, true);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('second ideas list matches', pg_temp.dn(v_a, v_cat) ->> 'has_matches', 'true');
  PERFORM pg_temp.as_user(v_a);
  FOR i IN 1..10 LOOP
    v_s := public.surprise_planning_date(v_cat);
    PERFORM pg_temp.want('surprise is the idea', v_s -> 'idea' ->> 'id', v_hike::text);
  END LOOP;
  PERFORM pg_temp.no_user();
  -- I2: deleting a category counts its plans, not a bank (Date nights itself
  -- can't be deleted, so a bank row in an ordinary category stands in).
  v_bank := gen_random_uuid();
  v_cat := pg_temp.cat(v_rel, 'di4 other');
  INSERT INTO public.planning_entries (id, relationship_id, category_id, title, purpose) VALUES (v_bank, v_rel, v_cat, 'Date ideas', 'date_ideas');
  PERFORM pg_temp.entry(v_rel, v_cat, 'di4 date');
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('delete counts plans only', public.delete_planning_category(v_cat) ->> 'deleted_entries', '1');
  PERFORM pg_temp.no_user();
END $$;

-- Refusals and grants.
DO $$
DECLARE v_rel uuid := pg_temp.couple('di2'); v_a uuid; v_out uuid; v_cat uuid; v_trips uuid; v_bank uuid;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_cat := pg_temp.cat(v_rel, 'di2 cat', 'date_nights');
  v_trips := pg_temp.cat(v_rel, 'di2 trips', 'trips');
  PERFORM pg_temp.want('not date nights', (pg_temp.try(v_a, format('SELECT public.get_planning_date_nights(%L)', v_trips)) LIKE '%category%')::text, 'true');
  v_out := pg_temp.a(pg_temp.couple('di2 out'));
  PERFORM pg_temp.want('outsider', (pg_temp.try(v_out, format('SELECT public.get_planning_date_nights(%L)', v_cat)) LIKE '%not_found%')::text, 'true');
  PERFORM pg_temp.want('outsider made nothing', (SELECT count(*) FROM public.planning_entries WHERE category_id = v_cat)::text, '0');
  PERFORM pg_temp.want('deleted category', (pg_temp.try(v_a, format('SELECT public.get_planning_date_nights(%L)', gen_random_uuid())) LIKE '%not_found%')::text, 'true');
  v_bank := (pg_temp.dn(v_a, v_cat) ->> 'ideas_entry_id')::uuid;
  PERFORM pg_temp.want('no currency anywhere → USD', (SELECT currency::text FROM public.planning_entries WHERE id = v_bank), 'USD');
  PERFORM pg_temp.want('anon rpc', has_function_privilege('anon', 'public.get_planning_date_nights(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('auth rpc', has_function_privilege('authenticated', 'public.get_planning_date_nights(uuid)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('helper', has_function_privilege('authenticated', 'public.planning_v2_date_bank(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('seeds', has_function_privilege('authenticated', 'public.planning_v2_date_idea_seeds()', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('anon helper', has_function_privilege('anon', 'public.planning_v2_date_bank(uuid)', 'EXECUTE')::text, 'false');
END $$;

-- Date nights starter v3: the "Ideas" link block is gone, every other block kept;
-- an existing plan keeps its link. v5 (102600): one empty "Idea link" for
-- this plan's idea, never the old "Ideas" list link.
DO $$
DECLARE s public.planning_starter_templates; v_rel uuid := pg_temp.couple('di3'); v_a uuid; v_cat uuid;
        v_tpl uuid := pg_temp.id('di3 tpl'); v_new uuid := gen_random_uuid(); v_old uuid;
BEGIN
  SELECT * INTO s FROM public.planning_starter_templates WHERE seed_key = 'date_nights';
  PERFORM pg_temp.want('date nights v3', s.version::text, '6');  -- 102600: idea link + Memories; 102900: countdown + expense lines
  PERFORM pg_temp.want('types', (SELECT string_agg(b ->> 'type', ',' ORDER BY o) FROM jsonb_array_elements(s.blocks) WITH ORDINALITY x(b, o)),
    'date,countdown,place,text,link,budget,expenses,text,photo');
  PERFORM pg_temp.want('no Ideas link', (SELECT string_agg(b -> 'payload' ->> 'label', ',') FROM jsonb_array_elements(s.blocks) b WHERE b ->> 'type' = 'link'), 'Idea link');
  v_a := pg_temp.a(v_rel);
  v_cat := pg_temp.cat(v_rel, 'di3 cat', 'date_nights');
  -- An existing plan made from the old template keeps its link.
  v_old := pg_temp.entry(v_rel, v_cat, 'di3 old');
  PERFORM pg_temp.block(v_rel, v_old, 'di3 old link', 'link', '{"label":"Ideas"}');
  INSERT INTO public.planning_entries (id, relationship_id, category_id, is_template, seed_version, title)
  VALUES (v_tpl, v_rel, v_cat, true, 2, 'Date night');
  PERFORM public.planning_v2_ensure_starters(v_rel);
  PERFORM pg_temp.want('template reseeded', (SELECT seed_version::text FROM public.planning_entries WHERE id = v_tpl), '6');
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.create_planning_entry(v_new, v_cat, 'Saturday', true, 'GHS');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('new plan has the empty idea link', (SELECT count(*)::text || ':' || coalesce(max(payload ->> 'url'), 'none') FROM public.planning_blocks WHERE entry_id = v_new AND block_type = 'link' AND deleted_at IS NULL), '1:none');
  PERFORM pg_temp.want('new plan has When', (SELECT count(*) FROM public.planning_blocks WHERE entry_id = v_new AND block_type = 'date' AND deleted_at IS NULL)::text, '1');
  PERFORM pg_temp.want('old plan keeps link', (SELECT count(*) FROM public.planning_blocks WHERE entry_id = v_old AND block_type = 'link' AND deleted_at IS NULL)::text, '1');
END $$;

\echo 'planning date ideas contracts: PASS'
ROLLBACK;
