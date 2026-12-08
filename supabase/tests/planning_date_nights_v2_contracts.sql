-- supabase/tests/planning_date_nights_v2_contracts.sql
-- Date nights v2 (docs/superpowers/plans/2026-12-07-date-nights-v2.md).
-- Task 1: the template counts its spend and keeps photos; "When's the
-- date?" fills When. One BEGIN ... ROLLBACK. attune_spec3a only.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.try(p_user uuid, p_sql text) RETURNS text LANGUAGE plpgsql AS $$
DECLARE v_m text;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  EXECUTE p_sql;
  PERFORM pg_temp.no_user();
  RETURN '';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_m = MESSAGE_TEXT;
  PERFORM pg_temp.no_user();
  RETURN v_m;
END $$;
CREATE FUNCTION pg_temp.create(p_user uuid, p_id uuid, p_cat uuid, p_answers jsonb) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.create_planning_entry(p_id, p_cat, 'Dinner', true, 'GHS', p_answers);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
-- The plan's block types, in order.
CREATE FUNCTION pg_temp.types(p_entry uuid) RETURNS text LANGUAGE sql AS $$
  SELECT string_agg(block_type, ',' ORDER BY sort_key, id) FROM public.planning_blocks
   WHERE entry_id = p_entry AND deleted_at IS NULL $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('dn2'); v_a uuid; v_cat uuid; v_e uuid := pg_temp.id('dn2 plan');
        v_e2 uuid := pg_temp.id('dn2 plan2'); v_r text;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_cat := pg_temp.cat(v_rel, 'dn2 dates', 'date_nights');
  -- The couple's template copy, older than the starter: reseeded.
  INSERT INTO public.planning_entries (id, relationship_id, category_id, is_template, seed_version, title)
  VALUES (pg_temp.id('dn2 tpl'), v_rel, v_cat, true, 1, 'Date night');
  PERFORM public.planning_v2_ensure_starters(v_rel);

  -- Task 1: the template.
  PERFORM pg_temp.want('template blocks',
    (SELECT string_agg(b ->> 'type', ',' ORDER BY o) FROM public.planning_starter_templates t,
       jsonb_array_elements(t.blocks) WITH ORDINALITY x(b, o) WHERE t.seed_key = 'date_nights'),
    'date,countdown,place,text,link,budget,expenses,text,photo');
  -- The photos are the night's memories (owner 2026-12-07).
  PERFORM pg_temp.want('photos titled',
    (SELECT b -> 'payload' ->> 'title' FROM public.planning_starter_templates t, jsonb_array_elements(t.blocks) b
      WHERE t.seed_key = 'date_nights' AND b ->> 'type' = 'photo'), 'Memories');
  -- An empty idea link waits under "The plan".
  PERFORM pg_temp.want('idea link labelled',
    (SELECT (b -> 'payload')::text FROM public.planning_starter_templates t, jsonb_array_elements(t.blocks) b
      WHERE t.seed_key = 'date_nights' AND b ->> 'type' = 'link'), '{"label": "Idea link"}');

  -- "When's the date?" fills When.
  PERFORM pg_temp.create(v_a, v_e, v_cat, '{"date":"2026-12-20"}');
  PERFORM pg_temp.want('plan blocks', pg_temp.types(v_e), 'countdown,date,place,text,link,budget,expenses,text,photo');
  PERFORM pg_temp.want('when filled', (SELECT date_start::text FROM public.planning_blocks
    WHERE entry_id = v_e AND block_type = 'date'), '2026-12-20');
  -- 102900: the countdown follows When; Expenses start with three lines.
  PERFORM pg_temp.want('expense lines', (SELECT string_agg(i.text, ',' ORDER BY i.sort_key, i.id)
    FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
    WHERE b.entry_id = v_e AND b.block_type = 'expenses' AND i.deleted_at IS NULL), 'Food,Drinks,Transport');
  PERFORM pg_temp.want('one countdown', (SELECT count(*)::text FROM public.planning_blocks
    WHERE entry_id = v_e AND block_type = 'countdown' AND deleted_at IS NULL), '1');
  -- A bad or extra answer is refused.
  v_r := pg_temp.try(v_a, format('SELECT public.create_planning_entry(%L, %L, %L, true, %L, %L::jsonb)',
    v_e2, v_cat, 'x', 'GHS', '{"date":"soon"}'));
  PERFORM pg_temp.want('bad date refused', (v_r LIKE '%invalid_input%')::text, 'true');
  v_r := pg_temp.try(v_a, format('SELECT public.create_planning_entry(%L, %L, %L, true, %L, %L::jsonb)',
    v_e2, v_cat, 'x', 'GHS', '{"date":"2026-12-20","budget":5}'));
  PERFORM pg_temp.want('extra key refused', (v_r LIKE '%invalid_input%')::text, 'true');
END $$;

-- Task 2: ideas carry over. An idea can hold a link (with the wish's
-- preview); Plan this date makes the plan with the note and the link and
-- remembers the idea; Surprise us skips ideas planned in the last 30 days
-- unless none would be left; "Last time" is the latest past When date.
CREATE FUNCTION pg_temp.save(p_user uuid, p_id uuid, p_blk uuid, p_fields jsonb) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb; v_ver int;
BEGIN
  SELECT version INTO v_ver FROM public.planning_block_items WHERE id = p_id;
  PERFORM pg_temp.as_user(p_user);
  v := public.save_planning_rich_item(p_id, p_blk, v_ver, p_fields, NULL);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.plan(p_user uuid, p_id uuid, p_idea uuid, p_date date) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.plan_planning_date_idea(p_id, p_idea, p_date, 'GHS');
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.like2(p_rel uuid, p_item uuid, p_on boolean) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.as_user(pg_temp.a(p_rel)); PERFORM public.set_planning_item_like(p_item, p_on);
  PERFORM pg_temp.as_user(pg_temp.b(p_rel)); PERFORM public.set_planning_item_like(p_item, p_on);
  PERFORM pg_temp.no_user();
END $$;

DO $$
DECLARE v_rel uuid := pg_temp.couple('dn3'); v_a uuid; v_cat uuid; v_nights jsonb; v_blk uuid; v_bank uuid;
        v_sushi uuid := pg_temp.id('dn3 sushi'); v_picnic uuid := pg_temp.id('dn3 picnic');
        v_p1 uuid := pg_temp.id('dn3 p1'); v_p2 uuid := pg_temp.id('dn3 p2'); v_o jsonb; v_r text; v_i int;
        v_names uuid; v_name uuid := pg_temp.id('dn3 name'); v_other uuid := pg_temp.couple('dn3o');
BEGIN
  v_a := pg_temp.a(v_rel);
  v_cat := pg_temp.cat(v_rel, 'dn3 dates', 'date_nights');
  INSERT INTO public.planning_entries (id, relationship_id, category_id, is_template, seed_version, title)
  VALUES (pg_temp.id('dn3 tpl'), v_rel, v_cat, true, 1, 'Date night');
  PERFORM public.planning_v2_ensure_starters(v_rel);
  PERFORM pg_temp.as_user(v_a);
  v_nights := public.get_planning_date_nights(v_cat);
  PERFORM pg_temp.no_user();
  v_blk := (v_nights ->> 'ideas_block_id')::uuid; v_bank := (v_nights ->> 'ideas_entry_id')::uuid;

  -- A link on an idea.
  v_o := pg_temp.save(v_a, v_sushi, v_blk, '{"label":"Sushi","note":"Try the omakase","url":"https://sushi.example/menu"}');
  PERFORM pg_temp.want('idea url', v_o ->> 'url', 'https://sushi.example/menu');
  v_r := pg_temp.try(v_a, format('SELECT public.save_planning_rich_item(%L, %L, NULL, %L::jsonb, NULL)',
    gen_random_uuid(), v_blk, '{"label":"x","url":"ftp://nope"}'));
  PERFORM pg_temp.want('bad url refused', (v_r LIKE '%invalid_input%')::text, 'true');
  v_names := pg_temp.block(v_rel, v_bank, 'dn3 names', 'pick_list', '{"kind":"names","title":"Names"}');
  v_r := pg_temp.try(v_a, format('SELECT public.save_planning_rich_item(%L, %L, NULL, %L::jsonb, NULL)',
    v_name, v_names, '{"label":"Ama","url":"https://x.example"}'));
  PERFORM pg_temp.want('names take no link', (v_r LIKE '%invalid_input%')::text, 'true');
  -- A new link drops the old preview; the wish preview path serves ideas.
  UPDATE public.planning_block_items SET link_preview = '{"title":"Old"}' WHERE id = v_sushi;
  v_o := pg_temp.save(v_a, v_sushi, v_blk, '{"label":"Sushi","note":"Try the omakase","url":"https://sushi.example/"}');
  PERFORM pg_temp.want('old preview dropped', v_o ->> 'link_preview', NULL);
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('preview target', public.planning_wish_preview_target(v_sushi) ->> 'item_id', v_sushi::text);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('preview set', public.set_planning_wish_preview(v_sushi, 'https://sushi.example/',
    '{"title":"Sushi bar"}')::text, 'true');

  -- Plan this date: the note under "The plan", the link after it, When,
  -- the idea remembered.
  v_o := pg_temp.plan(v_a, v_p1, v_sushi, '2026-12-20');
  PERFORM pg_temp.want('plan title', (SELECT title FROM public.planning_entries WHERE id = v_p1), 'Sushi');
  PERFORM pg_temp.want('from idea', (SELECT source_idea_id::text FROM public.planning_entries WHERE id = v_p1), v_sushi::text);
  PERFORM pg_temp.want('when', (SELECT date_start::text FROM public.planning_blocks WHERE entry_id = v_p1 AND block_type = 'date'), '2026-12-20');
  PERFORM pg_temp.want('blocks', pg_temp.types(v_p1), 'countdown,date,place,text,link,budget,expenses,text,photo');
  PERFORM pg_temp.want('note in the plan', (SELECT plain_text FROM public.planning_blocks WHERE entry_id = v_p1
    AND block_type = 'text' AND plain_text ILIKE 'The plan%'), E'The plan\nTry the omakase');
  PERFORM pg_temp.want('link', (SELECT payload ->> 'url' FROM public.planning_blocks WHERE entry_id = v_p1 AND block_type = 'link'),
    'https://sushi.example/');
  PERFORM pg_temp.want('link label kept', (SELECT payload ->> 'label' FROM public.planning_blocks WHERE entry_id = v_p1 AND block_type = 'link'), 'Idea link');
  PERFORM pg_temp.want('template link filled', (SELECT count(*)::text FROM public.planning_blocks WHERE entry_id = v_p1 AND block_type = 'link'), '1');
  PERFORM pg_temp.want('detail returned', v_o -> 'entry' ->> 'id', v_p1::text);
  -- A retry is the same plan, nothing doubled.
  PERFORM pg_temp.plan(v_a, v_p1, v_sushi, '2026-12-20');
  PERFORM pg_temp.want('one link', (SELECT count(*)::text FROM public.planning_blocks WHERE entry_id = v_p1 AND block_type = 'link'), '1');
  PERFORM pg_temp.want('note once', (SELECT plain_text FROM public.planning_blocks WHERE entry_id = v_p1
    AND block_type = 'text' AND plain_text ILIKE 'The plan%'), E'The plan\nTry the omakase');
  -- No date, no link: as the template.
  PERFORM pg_temp.save(v_a, v_picnic, v_blk, '{"label":"Picnic"}');
  PERFORM pg_temp.plan(v_a, v_p2, v_picnic, NULL);
  PERFORM pg_temp.want('empty idea link', (SELECT count(*)::text || ':' || coalesce(max(payload ->> 'url'), 'none')
    FROM public.planning_blocks WHERE entry_id = v_p2 AND block_type = 'link'), '1:none');
  PERFORM pg_temp.want('no date', (SELECT coalesce(date_start::text, 'none') FROM public.planning_blocks WHERE entry_id = v_p2 AND block_type = 'date'), 'none');
  -- Refused: another couple's idea, a name, not an item.
  v_r := pg_temp.try(pg_temp.a(v_other), format('SELECT public.plan_planning_date_idea(%L, %L, NULL, %L)', gen_random_uuid(), v_sushi, 'GHS'));
  PERFORM pg_temp.want('other couple refused', (v_r LIKE '%not_found%')::text, 'true');
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text) VALUES (v_name, v_rel, v_names, 'm', 'Ama');
  v_r := pg_temp.try(v_a, format('SELECT public.plan_planning_date_idea(%L, %L, NULL, %L)', gen_random_uuid(), v_name, 'GHS'));
  PERFORM pg_temp.want('a name refused', (v_r LIKE '%not_found%')::text, 'true');

  -- Surprise us: Sushi and Picnic both planned just now, Kebab not.
  PERFORM pg_temp.save(v_a, pg_temp.id('dn3 kebab'), v_blk, '{"label":"Kebab"}');
  PERFORM pg_temp.like2(v_rel, v_sushi, true);
  PERFORM pg_temp.like2(v_rel, v_picnic, true);
  PERFORM pg_temp.like2(v_rel, pg_temp.id('dn3 kebab'), true);
  FOR v_i IN 1..15 LOOP
    PERFORM pg_temp.as_user(v_a);
    PERFORM pg_temp.want('skips recent', public.surprise_planning_date(v_cat) -> 'idea' ->> 'text', 'Kebab');
    PERFORM pg_temp.no_user();
  END LOOP;
  -- Only recent ones left: still picks.
  PERFORM pg_temp.like2(v_rel, pg_temp.id('dn3 kebab'), false);
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('falls back', ((public.surprise_planning_date(v_cat) -> 'idea' ->> 'text') IN ('Sushi', 'Picnic'))::text, 'true');
  PERFORM pg_temp.no_user();
  -- A plan from a month and more ago no longer counts as recent.
  UPDATE public.planning_entries SET created_at = now() - interval '31 days' WHERE source_idea_id IN (v_sushi, v_picnic);
  PERFORM pg_temp.like2(v_rel, pg_temp.id('dn3 kebab'), true);
  PERFORM pg_temp.as_user(v_a);
  PERFORM pg_temp.want('old plans not recent', (SELECT count(DISTINCT public.surprise_planning_date(v_cat) -> 'idea' ->> 'text')::text
    FROM generate_series(1, 40)) , '3');
  PERFORM pg_temp.no_user();

  -- Last time: the latest When date before today; undated or future plans don't count.
  UPDATE public.planning_blocks SET date_start = '2026-11-02' WHERE entry_id = v_p1 AND block_type = 'date';
  PERFORM pg_temp.as_user(v_a);
  v_o := public.list_planning_idea_last_dates(v_blk);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('sushi last', v_o ->> v_sushi::text, '2026-11-02');
  PERFORM pg_temp.want('picnic none', v_o ->> v_picnic::text, NULL);
  v_r := pg_temp.try(pg_temp.a(v_other), format('SELECT public.list_planning_idea_last_dates(%L)', v_blk));
  PERFORM pg_temp.want('last dates other couple refused', (v_r LIKE '%not_found%')::text, 'true');
END $$;

SELECT pg_temp.want('anon plan', has_function_privilege('anon', 'public.plan_planning_date_idea(uuid, uuid, date, text)', 'EXECUTE')::text, 'false');
SELECT pg_temp.want('anon last', has_function_privilege('anon', 'public.list_planning_idea_last_dates(uuid)', 'EXECUTE')::text, 'false');

-- Task 3: Past date nights shows the first photo beside each date.
DO $$
DECLARE v_rel uuid := pg_temp.couple('dn4'); v_a uuid; v_cat uuid; v_e uuid := pg_temp.id('dn4 plan');
        v_e2 uuid := pg_temp.id('dn4 plan2'); v_rows jsonb;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_cat := pg_temp.cat(v_rel, 'dn4 dates', 'date_nights');
  INSERT INTO public.planning_entries (id, relationship_id, category_id, is_template, seed_version, title)
  VALUES (pg_temp.id('dn4 tpl'), v_rel, v_cat, true, 1, 'Date night');
  PERFORM public.planning_v2_ensure_starters(v_rel);
  PERFORM pg_temp.create(v_a, v_e, v_cat, '{"date":"2026-11-02"}');
  PERFORM pg_temp.create(v_a, v_e2, v_cat, '{"date":"2026-10-02"}');
  UPDATE public.planning_blocks SET payload = payload || jsonb_build_object('paths',
         jsonb_build_array(v_rel || '/' || v_e || '/a.jpg', v_rel || '/' || v_e || '/b.jpg'))
   WHERE entry_id = v_e AND block_type = 'photo';
  PERFORM pg_temp.as_user(v_a);
  v_rows := public.list_planning_date_log(v_cat, NULL, NULL, 10) -> 'rows';
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('first photo', v_rows -> 0 ->> 'photo_path', v_rel || '/' || v_e || '/a.jpg');
  PERFORM pg_temp.want('no photo', v_rows -> 1 ->> 'photo_path', NULL);
  PERFORM pg_temp.want('key present', (v_rows -> 1 ? 'photo_path')::text, 'true');
END $$;

ROLLBACK;
