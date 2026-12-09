-- supabase/tests/planning_date_surprise_log_contracts.sql
-- Round 7 Task 4 (docs/superpowers/plans/2026-12-05-planning-workspace-round7.md):
-- "Surprise us" returns one of the reader's matched ideas at random (never
-- a one-sided like), skips the one just shown when there is another, and
-- writes nothing. The date-night log lists the category's plans whose date
-- (or range end) is before the reader's local today, newest first, with the
-- place and "What we loved".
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
CREATE FUNCTION pg_temp.sur(p_user uuid, p_cat uuid, p_skip uuid DEFAULT NULL) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.surprise_planning_date(p_cat, p_skip);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.like_(p_user uuid, p_id uuid, p_on boolean) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.as_user(p_user);
  PERFORM public.set_planning_item_like(p_id, p_on);
  PERFORM pg_temp.no_user();
END $$;
CREATE FUNCTION pg_temp.log_(p_user uuid, p_cat uuid, p_date date DEFAULT NULL, p_id uuid DEFAULT NULL, p_limit int DEFAULT 30)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.list_planning_date_log(p_cat, p_date, p_id, p_limit);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.state(p_rel uuid) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce((SELECT jsonb_agg(to_jsonb(e) ORDER BY e.id) FROM public.planning_entries e WHERE e.relationship_id = p_rel)::text, '')
      || coalesce((SELECT jsonb_agg(to_jsonb(b) ORDER BY b.id) FROM public.planning_blocks b WHERE b.relationship_id = p_rel)::text, '')
      || coalesce((SELECT jsonb_agg(to_jsonb(i) ORDER BY i.id) FROM public.planning_block_items i WHERE i.relationship_id = p_rel)::text, '')
      || coalesce((SELECT jsonb_agg(to_jsonb(s) ORDER BY s.user_id) FROM public.planning_entry_seen s WHERE s.relationship_id = p_rel)::text, '')
      || coalesce((SELECT to_jsonb(s)::text FROM public.planning_change_signals s WHERE s.relationship_id = p_rel), '')
      || (SELECT count(*) FROM public.planning_activity_events WHERE relationship_id = p_rel)::text
      || (SELECT count(*) FROM public.scheduled_notifications)::text $$;

-- Surprise us.
DO $$
DECLARE v_rel uuid := pg_temp.couple('su1'); v_a uuid; v_b uuid; v_cat uuid; v_blk uuid; v_r jsonb;
        v_ideas uuid[]; v_m uuid[]; v_k uuid; v_counts jsonb := '{}'; v_id text; i int; v_before text; v_out uuid;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_cat := pg_temp.cat(v_rel, 'su1 cat', 'date_nights');
  -- No bank yet: null, and none is made.
  PERFORM pg_temp.want('no bank', pg_temp.sur(v_a, v_cat)::text, '{"idea": null}');
  PERFORM pg_temp.want('no bank made', (SELECT count(*) FROM public.planning_entries WHERE category_id = v_cat)::text, '0');
  PERFORM pg_temp.as_user(v_a);
  v_blk := (public.get_planning_date_nights(v_cat) ->> 'ideas_block_id')::uuid;
  PERFORM pg_temp.no_user();
  SELECT array_agg(id ORDER BY sort_key) INTO v_ideas FROM public.planning_block_items WHERE block_id = v_blk;
  PERFORM pg_temp.want('no matches', pg_temp.sur(v_a, v_cat)::text, '{"idea": null}');
  -- One match: always it, even when skipped.
  PERFORM pg_temp.like_(v_a, v_ideas[1], true);
  PERFORM pg_temp.like_(v_b, v_ideas[1], true);
  PERFORM pg_temp.want('one match', pg_temp.sur(v_b, v_cat) -> 'idea' ->> 'id', v_ideas[1]::text);
  PERFORM pg_temp.want('one match skipped', pg_temp.sur(v_b, v_cat, v_ideas[1]) -> 'idea' ->> 'id', v_ideas[1]::text);
  PERFORM pg_temp.want('reply keys', (SELECT string_agg(k, ',') FROM jsonb_object_keys(pg_temp.sur(v_a, v_cat)) k), 'idea');
  PERFORM pg_temp.want('idea is the item object', (pg_temp.sur(v_a, v_cat) -> 'idea' ->> 'matched'), 'true');
  -- Three matches; Kofi alone likes idea 5, Ama alone idea 6.
  PERFORM pg_temp.like_(v_a, v_ideas[2], true); PERFORM pg_temp.like_(v_b, v_ideas[2], true);
  PERFORM pg_temp.like_(v_a, v_ideas[3], true); PERFORM pg_temp.like_(v_b, v_ideas[3], true);
  PERFORM pg_temp.like_(v_b, v_ideas[5], true);
  PERFORM pg_temp.like_(v_a, v_ideas[6], true);
  v_m := v_ideas[1:3];
  PERFORM setseed(0.42);
  FOR i IN 1..300 LOOP
    v_id := pg_temp.sur(v_a, v_cat) -> 'idea' ->> 'id';
    IF NOT (v_id::uuid = ANY (v_m)) THEN RAISE EXCEPTION 'CONTRACT VIOLATED: picked a non-match %', v_id; END IF;
    v_counts := v_counts || jsonb_build_object(v_id, coalesce((v_counts ->> v_id)::int, 0) + 1);
  END LOOP;
  RAISE NOTICE 'surprise counts under seed 0.42: %', v_counts;
  FOREACH v_k IN ARRAY v_m LOOP
    PERFORM pg_temp.want('each match picked >= 60 times', ((v_counts ->> v_k::text)::int >= 60)::text, 'true');
  END LOOP;
  -- Never the one just shown when there is another.
  FOR i IN 1..100 LOOP
    IF (pg_temp.sur(v_a, v_cat, v_ideas[1]) -> 'idea' ->> 'id') = v_ideas[1]::text THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: skipped idea returned';
    END IF;
  END LOOP;
  -- One-sided likes are never returned, to either person.
  FOR i IN 1..300 LOOP
    IF (pg_temp.sur(v_a, v_cat) -> 'idea' ->> 'id')::uuid IN (v_ideas[5], v_ideas[6])
       OR (pg_temp.sur(v_b, v_cat) -> 'idea' ->> 'id')::uuid IN (v_ideas[5], v_ideas[6]) THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: a one-sided like was picked';
    END IF;
  END LOOP;
  -- An unknown, unmatched or foreign skip is ignored: no error.
  PERFORM pg_temp.want('unknown skip', pg_temp.try(v_a, format('SELECT public.surprise_planning_date(%L, %L)', v_cat, gen_random_uuid())), '');
  PERFORM pg_temp.want('unmatched skip', pg_temp.try(v_a, format('SELECT public.surprise_planning_date(%L, %L)', v_cat, v_ideas[5])), '');
  -- Writes nothing.
  v_before := pg_temp.state(v_rel);
  FOR i IN 1..50 LOOP PERFORM pg_temp.sur(v_a, v_cat); PERFORM pg_temp.sur(v_b, v_cat); END LOOP;
  PERFORM pg_temp.want('surprise writes nothing', pg_temp.state(v_rel), v_before);
  -- A deleted idea is never picked.
  PERFORM pg_temp.as_user(v_a);
  PERFORM public.delete_planning_block_item(v_ideas[2]);
  PERFORM public.delete_planning_block_item(v_ideas[3]);
  PERFORM pg_temp.no_user();
  FOR i IN 1..30 LOOP
    PERFORM pg_temp.want('only the live match', pg_temp.sur(v_a, v_cat) -> 'idea' ->> 'id', v_ideas[1]::text);
  END LOOP;
  -- Refusals and grants.
  PERFORM pg_temp.want('not date nights', (pg_temp.try(v_a, format('SELECT public.surprise_planning_date(%L, NULL)',
    pg_temp.cat(v_rel, 'su1 trips', 'trips'))) LIKE '%category%')::text, 'true');
  v_out := pg_temp.a(pg_temp.couple('su1 out'));
  PERFORM pg_temp.want('outsider', (pg_temp.try(v_out, format('SELECT public.surprise_planning_date(%L, NULL)', v_cat)) LIKE '%not_found%')::text, 'true');
  PERFORM pg_temp.want('outsider log', (pg_temp.try(v_out, format('SELECT public.list_planning_date_log(%L, NULL, NULL, 30)', v_cat)) LIKE '%not_found%')::text, 'true');
  PERFORM pg_temp.want('anon surprise', has_function_privilege('anon', 'public.surprise_planning_date(uuid, uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('anon log', has_function_privilege('anon', 'public.list_planning_date_log(uuid, date, uuid, integer)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('auth surprise', has_function_privilege('authenticated', 'public.surprise_planning_date(uuid, uuid)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('auth log', has_function_privilege('authenticated', 'public.list_planning_date_log(uuid, date, uuid, integer)', 'EXECUTE')::text, 'true');
END $$;

-- The log.
DO $$
DECLARE v_rel uuid := pg_temp.couple('lg1'); v_a uuid; v_b uuid; v_cat uuid; v_la date; v_lb date; v_r jsonb; v_r2 jsonb;
        v_y uuid; v_ten uuid; v_tod uuid; v_tom uuid; v_und uuid; v_edge uuid; v_done uuid; v_del uuid; v_d uuid;
BEGIN
  v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  -- Ama is far east (UTC+14), Kofi far west (UTC-11): their todays differ.
  UPDATE public.users SET timezone = 'Pacific/Kiritimati' WHERE id = v_a;
  UPDATE public.users SET timezone = 'Pacific/Pago_Pago' WHERE id = v_b;
  v_la := public.planning_v2_local_today(v_a);
  v_lb := public.planning_v2_local_today(v_b);
  PERFORM pg_temp.want('todays differ', (v_la > v_lb)::text, 'true');
  v_cat := pg_temp.cat(v_rel, 'lg1 cat', 'date_nights');
  -- The bank is never in the log.
  PERFORM pg_temp.as_user(v_a); PERFORM public.get_planning_date_nights(v_cat); PERFORM pg_temp.no_user();
  -- Plans by Ama's calendar: yesterday (place + loved), a range ending
  -- yesterday that started 10 days ago, today, tomorrow, undated.
  v_y := pg_temp.entry(v_rel, v_cat, 'lg1 yesterday');
  v_d := pg_temp.block(v_rel, v_y, 'lg1 y date', 'date', '{"title":"When"}');
  UPDATE public.planning_blocks SET date_start = v_la - 1 WHERE id = v_d;
  PERFORM pg_temp.block(v_rel, v_y, 'lg1 y place', 'place', '{"title":"Where","name":"Osu Night Market"}');
  v_d := pg_temp.block(v_rel, v_y, 'lg1 y loved', 'text', '{}');
  UPDATE public.planning_blocks SET plain_text = E'What we loved\nThe jollof\nand the music' WHERE id = v_d;
  v_ten := pg_temp.entry(v_rel, v_cat, 'lg1 ten');
  v_d := pg_temp.block(v_rel, v_ten, 'lg1 ten date', 'date', '{}');
  UPDATE public.planning_blocks SET date_start = v_la - 10, date_end = v_la - 1 WHERE id = v_d;
  v_d := pg_temp.block(v_rel, v_ten, 'lg1 ten loved', 'text', '{}');
  UPDATE public.planning_blocks SET plain_text = E'Our favourites\nThe beach' WHERE id = v_d;
  v_tod := pg_temp.entry(v_rel, v_cat, 'lg1 today');
  v_d := pg_temp.block(v_rel, v_tod, 'lg1 tod date', 'date', '{}');
  UPDATE public.planning_blocks SET date_start = v_la WHERE id = v_d;
  v_tom := pg_temp.entry(v_rel, v_cat, 'lg1 tomorrow');
  v_d := pg_temp.block(v_rel, v_tom, 'lg1 tom date', 'date', '{}');
  UPDATE public.planning_blocks SET date_start = v_la + 1 WHERE id = v_d;
  -- A range that ends today is not past yet.
  v_edge := pg_temp.entry(v_rel, v_cat, 'lg1 edge');
  v_d := pg_temp.block(v_rel, v_edge, 'lg1 edge date', 'date', '{}');
  UPDATE public.planning_blocks SET date_start = v_la - 3, date_end = v_la WHERE id = v_d;
  v_und := pg_temp.entry(v_rel, v_cat, 'lg1 undated');
  PERFORM pg_temp.block(v_rel, v_und, 'lg1 und date', 'date', '{"title":"When"}');
  -- Done counts; deleted does not.
  v_done := pg_temp.entry(v_rel, v_cat, 'lg1 done');
  UPDATE public.planning_entries SET status = 'done' WHERE id = v_done;
  v_d := pg_temp.block(v_rel, v_done, 'lg1 done date', 'date', '{}');
  UPDATE public.planning_blocks SET date_start = v_la - 20 WHERE id = v_d;
  v_del := pg_temp.entry(v_rel, v_cat, 'lg1 deleted');
  v_d := pg_temp.block(v_rel, v_del, 'lg1 del date', 'date', '{}');
  UPDATE public.planning_blocks SET date_start = v_la - 2 WHERE id = v_d;
  UPDATE public.planning_entries SET deleted_at = now() WHERE id = v_del;

  v_r := pg_temp.log_(v_a, v_cat);
  PERFORM pg_temp.want('Ama log order', (SELECT string_agg(r ->> 'title', ',' ORDER BY o) FROM jsonb_array_elements(v_r -> 'rows') WITH ORDINALITY x(r, o)),
    'lg1 yesterday,lg1 ten,lg1 done');
  PERFORM pg_temp.want('row keys', (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v_r -> 'rows' -> 0) k),
    'date_end,date_start,entry_id,loved,photo_path,place_name,status,title');
  PERFORM pg_temp.want('yesterday row', (v_r -> 'rows' -> 0 ->> 'place_name') || '|' || (v_r -> 'rows' -> 0 ->> 'loved'),
    E'Osu Night Market|The jollof\nand the music');
  PERFORM pg_temp.want('renamed heading → no loved', v_r -> 'rows' -> 1 ->> 'loved', NULL);
  PERFORM pg_temp.want('range kept', (v_r -> 'rows' -> 1 ->> 'date_start') || ' ' || (v_r -> 'rows' -> 1 ->> 'date_end'),
    (v_la - 10)::text || ' ' || (v_la - 1)::text);
  PERFORM pg_temp.want('done status', v_r -> 'rows' -> 2 ->> 'status', 'done');
  PERFORM pg_temp.want('no cursor', (v_r -> 'next_cursor')::text, 'null');
  -- log_past_boundary: by Kofi's calendar (a day or two behind), "yesterday" by
  -- Ama's may still be today or later for him.
  v_r2 := pg_temp.log_(v_b, v_cat);
  PERFORM pg_temp.want('Kofi log is his calendar', (SELECT string_agg(r ->> 'title', ',' ORDER BY o) FROM jsonb_array_elements(v_r2 -> 'rows') WITH ORDINALITY x(r, o)),
    CASE WHEN v_la - v_lb >= 2 THEN 'lg1 yesterday,lg1 ten,lg1 done' ELSE 'lg1 done' END);
  RAISE NOTICE 'boundary: Ama today %, Kofi today %, Kofi log %', v_la, v_lb, v_r2 -> 'rows';
  -- Paging.
  v_r := pg_temp.log_(v_a, v_cat, NULL, NULL, 1);
  PERFORM pg_temp.want('page 1', v_r -> 'rows' -> 0 ->> 'title', 'lg1 yesterday');
  PERFORM pg_temp.want('cursor', v_r -> 'next_cursor' ->> 'id', v_y::text);
  v_r := pg_temp.log_(v_a, v_cat, (v_r -> 'next_cursor' ->> 'date')::date, (v_r -> 'next_cursor' ->> 'id')::uuid, 1);
  PERFORM pg_temp.want('page 2', v_r -> 'rows' -> 0 ->> 'title', 'lg1 ten');
  PERFORM pg_temp.want('half cursor', (pg_temp.try(v_a, format('SELECT public.list_planning_date_log(%L, %L, NULL, 30)', v_cat, v_la)) LIKE '%cursor%')::text, 'true');
  PERFORM pg_temp.want('limit clamp', jsonb_array_length(pg_temp.log_(v_a, v_cat, NULL, NULL, 0) -> 'rows')::text, '1');
  -- No likes in the log.
  PERFORM pg_temp.want('no like keys', (SELECT count(*) FROM jsonb_path_query(pg_temp.log_(v_a, v_cat), 'strict $.**.liked_by_me'))::text, '0');
END $$;

\echo 'planning date surprise log contracts: PASS'
ROLLBACK;
