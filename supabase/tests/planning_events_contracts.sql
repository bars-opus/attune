-- supabase/tests/planning_events_contracts.sql
-- Planning Events (20261214103000 + grants 20261214103010): the Wedding
-- category became Events, every couple's starter; each plan in it is a kind
-- of day (event_type) whose "To book" pack replaces the template's general
-- list; a wedding for an engaged couple adds the customary rites; an
-- anniversary has no Guests table; the date answer sets "The day".
-- One BEGIN ... ROLLBACK. Run only on attune_spec3a (or a clone).
\set ON_ERROR_STOP on
BEGIN;

CREATE FUNCTION pg_temp.id(p text) RETURNS uuid LANGUAGE sql IMMUTABLE AS $$
  SELECT ('e7e1' || substr(md5(p), 5))::uuid;   -- deterministic per label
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
-- A couple 'lbl': users lbl-a / lbl-b, relationship lbl. Optional profile.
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
CREATE FUNCTION pg_temp.profile(p_rel uuid, p_stage text, p_living text, p_children text) RETURNS void LANGUAGE sql AS $$
  INSERT INTO public.couple_profiles (relationship_id, stage, living, children)
  VALUES (p_rel, p_stage, p_living, p_children)
  ON CONFLICT (relationship_id) DO UPDATE
    SET stage = EXCLUDED.stage, living = EXCLUDED.living, children = EXCLUDED.children $$;
-- Home read as partner A (seeds the starters).
CREATE FUNCTION pg_temp.home(p_rel uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user((SELECT user_a FROM public.relationships WHERE id = p_rel));
  v := public.get_planning_home(p_rel);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.cat(p_rel uuid, p_seed text) RETURNS uuid LANGUAGE sql AS $$
  SELECT id FROM public.planning_categories WHERE relationship_id = p_rel AND seed_key = p_seed AND deleted_at IS NULL $$;
-- An Events plan made by partner A from the template with the given answers.
CREATE FUNCTION pg_temp.plan(p_rel uuid, p_label text, p_answers jsonb) RETURNS uuid LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.as_user((SELECT user_a FROM public.relationships WHERE id = p_rel));
  PERFORM public.create_planning_entry(pg_temp.id(p_label), pg_temp.cat(p_rel, 'events'), p_label, true, 'GHS', p_answers);
  PERFORM pg_temp.no_user();
  RETURN pg_temp.id(p_label);
END $$;
-- A plan's live checklist items: 'text' or 'text/section', in order.
CREATE FUNCTION pg_temp.book(p_entry uuid) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(string_agg(i.text || coalesce('/' || i.section, ''), '|' ORDER BY b.sort_key, i.sort_key), '')
  FROM public.planning_blocks b
  JOIN public.planning_block_items i ON i.block_id = b.id AND i.deleted_at IS NULL
  WHERE b.entry_id = p_entry AND b.block_type = 'checklist' AND b.deleted_at IS NULL $$;
-- A plan's live blocks: 'type[:title][@date]' in order.
CREATE FUNCTION pg_temp.blocks(p_entry uuid) RETURNS text LANGUAGE sql AS $$
  SELECT string_agg(b.block_type || coalesce(':' || coalesce(b.payload ->> 'title', b.payload ->> 'label'), '')
                    || coalesce('@' || b.date_start::text, ''), ',' ORDER BY b.sort_key, b.id)
  FROM public.planning_blocks b WHERE b.entry_id = p_entry AND b.deleted_at IS NULL $$;
-- A plan's live cost lines (Expenses), in order; none with an amount.
CREATE FUNCTION pg_temp.costs(p_entry uuid) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(string_agg(i.text || CASE WHEN i.amount_minor IS NOT NULL THEN '=' || i.amount_minor ELSE '' END,
                             '|' ORDER BY b.sort_key, i.sort_key), '')
  FROM public.planning_blocks b
  JOIN public.planning_block_items i ON i.block_id = b.id AND i.deleted_at IS NULL
  WHERE b.entry_id = p_entry AND b.block_type = 'expenses' AND b.deleted_at IS NULL $$;
CREATE FUNCTION pg_temp.has_guests(p_entry uuid) RETURNS text LANGUAGE sql AS $$
  SELECT EXISTS (SELECT 1 FROM public.planning_blocks b WHERE b.entry_id = p_entry AND b.block_type = 'table'
                 AND b.deleted_at IS NULL AND b.payload ->> 'title' = 'Guests')::text $$;

-- ---------------------------------------------------------------------------
-- E1: every couple gets Events (no About us at all; and a profile that fits
-- nothing conditional); deletable; party/violet; the template's general list.
DO $$
DECLARE v_rel uuid; v_home jsonb; v_tpl uuid;
BEGIN
  v_rel := pg_temp.couple('e1');
  v_home := pg_temp.home(v_rel);
  PERFORM pg_temp.want('E1 Events seeded with no About us', (pg_temp.cat(v_rel, 'events') IS NOT NULL)::text, 'true');
  PERFORM pg_temp.want('E1 Events style',
    (SELECT name || '/' || icon || '/' || color FROM public.planning_categories WHERE id = pg_temp.cat(v_rel, 'events')),
    'Events/party/violet');
  PERFORM pg_temp.want('E1 Events visible and deletable on the home',
    (SELECT (c ->> 'hidden') || '/' || (c ->> 'deletable') FROM jsonb_array_elements(v_home -> 'categories') c
     WHERE c ->> 'seed_key' = 'events'), 'false/true');
  PERFORM pg_temp.want('E1 Events sits after Diet',
    (SELECT string_agg(c ->> 'seed_key', ',' ORDER BY n) FROM jsonb_array_elements(v_home -> 'categories') WITH ORDINALITY t(c, n)
     WHERE c ->> 'seed_key' IN ('diet', 'events')), 'diet,events');
  SELECT id INTO v_tpl FROM public.planning_entries WHERE category_id = pg_temp.cat(v_rel, 'events') AND is_template;
  PERFORM pg_temp.want('E1 template title', (SELECT title FROM public.planning_entries WHERE id = v_tpl), 'Event');
  PERFORM pg_temp.want('E1 template has no kind', (SELECT event_type FROM public.planning_entries WHERE id = v_tpl), NULL);
  PERFORM pg_temp.want('E1 template blocks', pg_temp.blocks(v_tpl),
    -- Suppliers after To book (20270110101100).
    'countdown,date:The day,budget,expenses,checklist:To book,contacts:Suppliers,table:Guests,link:Inspiration');
  PERFORM pg_temp.want('E1 template general list', pg_temp.book(v_tpl), 'Venue|Food and drinks|Invites');
  PERFORM pg_temp.want('E1 template general costs, no amounts', pg_temp.costs(v_tpl),
    'Venue|Food and drinks|Decorations|Photography|Music or DJ|Outfits');
  -- v4: Suppliers (20270110101100).
  PERFORM pg_temp.want('E1 starter row: no fit, deletable, v4, rank 10',
    (SELECT coalesce(fit::text, '-') || '/' || deletable || '/' || version || '/' || rank
     FROM public.planning_starter_templates WHERE seed_key = 'events'), '-/true/4/10');
  PERFORM pg_temp.want('E1 gallery row: no fit, v5, rank 5',
    (SELECT coalesce(fit::text, '-') || '/' || version || '/' || rank FROM public.planning_gallery_templates WHERE key = 'events'),
    '-/5/5');
  PERFORM pg_temp.want('E1 starter and gallery blocks identical',
    ((SELECT blocks FROM public.planning_starter_templates WHERE seed_key = 'events')
      = (SELECT blocks FROM public.planning_gallery_templates WHERE key = 'events'))::text, 'true');
  PERFORM pg_temp.want('E1 no wedding template left',
    ((SELECT count(*) FROM public.planning_starter_templates WHERE seed_key = 'wedding')
     + (SELECT count(*) FROM public.planning_gallery_templates WHERE key = 'wedding'))::text, '0');

  v_rel := pg_temp.couple('e1b');
  PERFORM pg_temp.profile(v_rel, 'dating', 'long_distance', 'none');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('E1b Events for a dating long-distance couple', (pg_temp.cat(v_rel, 'events') IS NOT NULL)::text, 'true');
  -- Deletable, and never re-seeded once deleted.
  PERFORM pg_temp.as_user(pg_temp.id('e1b-a'));
  PERFORM public.delete_planning_category(pg_temp.cat(v_rel, 'events'));
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.home(v_rel); PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('E1b deleted Events stays deleted',
    (SELECT count(*) FROM public.planning_categories WHERE relationship_id = v_rel AND seed_key = 'events' AND deleted_at IS NULL)::text, '0');
END $$;

-- ---------------------------------------------------------------------------
-- E2: each kind's To book pack; anniversary drops the Guests table; the kind
-- is stored; the template is never touched.
DO $$
DECLARE v_rel uuid; v_case record; v_e uuid;
BEGIN
  v_rel := pg_temp.couple('e2');
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'none');
  PERFORM pg_temp.home(v_rel);
  FOR v_case IN SELECT * FROM (VALUES
      ('wedding',     'Venue|Photographer|Catering|Music|Flowers|Rings', 'true',
                      'Venue|Catering|Drinks|Photography|Music or DJ|Decorations|Outfits|Rings'),
      ('birthday',    'Cake|Gift|Venue|Invites', 'true', 'Venue|Cake|Food and drinks|Decorations|Gift'),
      ('anniversary', 'Book dinner or a stay|Gift|Write a letter', 'false', 'Dinner or a stay|Gift'),
      ('engagement',  'Ring|Venue|Photographer|Invites', 'true', 'Ring|Venue|Food and drinks|Photography'),
      ('baby_shower', 'Venue|Food and drinks|Games|Invites', 'true',
                      'Venue|Food and drinks|Decorations|Games and favours'),
      ('graduation',  'Venue|Gift|Photos|Invites', 'true', 'Venue|Food and drinks|Gift|Photography'),
      ('party',       'Venue|Food and drinks|Music|Invites', 'true',
                      'Venue|Food and drinks|Decorations|Photography|Music or DJ|Outfits'),
      ('other',       'Venue|Food and drinks|Invites', 'true',
                      'Venue|Food and drinks|Decorations|Photography|Music or DJ|Outfits')) t(k, pack, guests, costs)
  LOOP
    v_e := pg_temp.plan(v_rel, 'e2 ' || v_case.k, jsonb_build_object('event_type', v_case.k));
    PERFORM pg_temp.want('E2 ' || v_case.k || ' kind', (SELECT event_type FROM public.planning_entries WHERE id = v_e), v_case.k);
    PERFORM pg_temp.want('E2 ' || v_case.k || ' pack', pg_temp.book(v_e), v_case.pack);
    PERFORM pg_temp.want('E2 ' || v_case.k || ' guests table', pg_temp.has_guests(v_e), v_case.guests);
    PERFORM pg_temp.want('E2 ' || v_case.k || ' costs, no amounts', pg_temp.costs(v_e), v_case.costs);
    PERFORM pg_temp.want('E2 ' || v_case.k || ' no date given: The day empty',
      (SELECT count(*) FROM public.planning_blocks WHERE entry_id = v_e AND date_start IS NOT NULL AND deleted_at IS NULL)::text, '0');
  END LOOP;
  PERFORM pg_temp.want('E2 every kind covered',
    (SELECT count(*) FROM public.planning_entries WHERE relationship_id = v_rel AND NOT is_template
     AND category_id = pg_temp.cat(v_rel, 'events'))::text,
    cardinality(public.planning_v2_event_types())::text);
  PERFORM pg_temp.want('E2 the pack items belong to the couple',
    (SELECT count(*) FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
     JOIN public.planning_entries e ON e.id = b.entry_id
     WHERE e.relationship_id = v_rel AND NOT e.is_template AND i.relationship_id <> v_rel)::text, '0');
  PERFORM pg_temp.want('E2 the template list is untouched',
    pg_temp.book((SELECT id FROM public.planning_entries WHERE category_id = pg_temp.cat(v_rel, 'events') AND is_template)),
    'Venue|Food and drinks|Invites');
  -- No answer at all ("Skip"): the template as it is, no kind.
  v_e := pg_temp.plan(v_rel, 'e2 skip', NULL);
  PERFORM pg_temp.want('E2 skip: no kind', (SELECT event_type FROM public.planning_entries WHERE id = v_e), NULL);
  PERFORM pg_temp.want('E2 skip: the general list', pg_temp.book(v_e), 'Venue|Food and drinks|Invites');
  PERFORM pg_temp.want('E2 skip: guests kept', pg_temp.has_guests(v_e), 'true');
END $$;

-- ---------------------------------------------------------------------------
-- E3: customary rites. A wedding for an engaged couple gets the three items
-- in the 'Customary rites' section, after the bookings; not for a married,
-- dating or unanswered couple; never for another kind.
DO $$
DECLARE v_rel uuid; v_e uuid;
BEGIN
  v_rel := pg_temp.couple('e3e');
  PERFORM pg_temp.profile(v_rel, 'engaged', 'together', NULL);
  PERFORM pg_temp.home(v_rel);
  v_e := pg_temp.plan(v_rel, 'e3e wedding', '{"event_type":"wedding"}');
  PERFORM pg_temp.want('E3 engaged wedding: customary rites last, in their section', pg_temp.book(v_e),
    'Venue|Photographer|Catering|Music|Flowers|Rings|Knocking ceremony/Customary rites|'
    || 'The list from the family/Customary rites|Customary rites venue/Customary rites');
  v_e := pg_temp.plan(v_rel, 'e3e engagement', '{"event_type":"engagement"}');
  PERFORM pg_temp.want('E3 engaged, engagement party: no rites', pg_temp.book(v_e), 'Ring|Venue|Photographer|Invites');

  v_rel := pg_temp.couple('e3m');
  PERFORM pg_temp.profile(v_rel, 'married', 'together', NULL);
  PERFORM pg_temp.home(v_rel);
  v_e := pg_temp.plan(v_rel, 'e3m wedding', '{"event_type":"wedding"}');
  PERFORM pg_temp.want('E3 married wedding: no rites', pg_temp.book(v_e), 'Venue|Photographer|Catering|Music|Flowers|Rings');

  v_rel := pg_temp.couple('e3d');
  PERFORM pg_temp.profile(v_rel, 'dating', 'together', NULL);
  PERFORM pg_temp.home(v_rel);
  v_e := pg_temp.plan(v_rel, 'e3d wedding', '{"event_type":"wedding"}');
  PERFORM pg_temp.want('E3 dating wedding: no rites', pg_temp.book(v_e), 'Venue|Photographer|Catering|Music|Flowers|Rings');

  v_rel := pg_temp.couple('e3n');
  PERFORM pg_temp.home(v_rel);
  v_e := pg_temp.plan(v_rel, 'e3n wedding', '{"event_type":"wedding"}');
  PERFORM pg_temp.want('E3 no About us wedding: no rites', pg_temp.book(v_e), 'Venue|Photographer|Catering|Music|Flowers|Rings');
END $$;

-- ---------------------------------------------------------------------------
-- E4: the date answer sets "The day" and the countdown follows it; date
-- null or absent is fine; bad answers are refused with nothing written.
DO $$
DECLARE v_rel uuid; v_e uuid; v_today date; v_case record; v_n int; v_r text;
BEGIN
  v_rel := pg_temp.couple('e4');
  PERFORM pg_temp.home(v_rel);
  v_today := public.planning_v2_local_today(pg_temp.id('e4-a'));
  v_e := pg_temp.plan(v_rel, 'e4 dated', '{"event_type":"birthday","date":"2027-08-14"}');
  PERFORM pg_temp.want('E4 The day set', pg_temp.blocks(v_e),
    'countdown,date:The day@2027-08-14,budget,expenses,checklist:To book,contacts:Suppliers,table:Guests,link:Inspiration');
  PERFORM pg_temp.want('E4 countdown follows The day',
    (SELECT public.planning_v2_countdown_target(b)::text FROM public.planning_blocks b
     WHERE b.entry_id = v_e AND b.block_type = 'countdown' AND b.deleted_at IS NULL), '2027-08-14');
  v_e := pg_temp.plan(v_rel, 'e4 null date', '{"event_type":"party","date":null}');
  PERFORM pg_temp.want('E4 date null: made, no date',
    (SELECT event_type || '/' || (SELECT count(*) FROM public.planning_blocks WHERE entry_id = v_e AND date_start IS NOT NULL)
     FROM public.planning_entries WHERE id = v_e), 'party/0');
  v_e := pg_temp.plan(v_rel, 'e4 edge', jsonb_build_object('event_type', 'other', 'date', (v_today + interval '10 years')::date::text));
  PERFORM pg_temp.want('E4 ten years ahead is allowed',
    (SELECT date_start::text FROM public.planning_blocks WHERE entry_id = v_e AND block_type = 'date' AND deleted_at IS NULL),
    (v_today + interval '10 years')::date::text);

  SELECT count(*) INTO v_n FROM public.planning_entries WHERE relationship_id = v_rel;
  PERFORM pg_temp.as_user(pg_temp.id('e4-a'));
  FOR v_case IN SELECT * FROM (VALUES
      ('{"date":"2027-08-14"}'),                              -- kind missing
      ('{"event_type":null}'),
      ('{"event_type":"funeral"}'),                           -- unknown kind
      ('{"event_type":"Wedding"}'),                           -- case matters
      ('{"event_type":["wedding"]}'),
      ('{"event_type":"wedding","date":"2027-02-30"}'),       -- not a day
      ('{"event_type":"wedding","date":"14/08/2027"}'),
      ('{"event_type":"wedding","date":20270814}'),
      ('{"event_type":"wedding","date":"2099-01-01"}'),       -- too far ahead
      ('{"event_type":"wedding","date":"1999-01-01"}'),       -- too far back
      ('{"event_type":"wedding","place":"Accra"}'),           -- extra key
      ('{"event_type":"wedding","budget":100}'),              -- another category's answer
      ('[]'),
      ('"wedding"')) t(a)
  LOOP
    v_r := pg_temp.err(format('SELECT public.create_planning_entry(%L, %L, %L, true, %L, %L::jsonb)',
             pg_temp.id('e4 bad ' || v_case.a), pg_temp.cat(v_rel, 'events'), 'Bad', 'GHS', v_case.a));
    PERFORM pg_temp.want('E4 refused: ' || v_case.a, v_r, 'planning:invalid_input');
  END LOOP;
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('E4 nothing written by a refused answer',
    (SELECT count(*) FROM public.planning_entries WHERE relationship_id = v_rel)::text, v_n::text);
  PERFORM pg_temp.want('E4 no stray blocks',
    (SELECT count(*) FROM public.planning_blocks b WHERE b.relationship_id = v_rel
     AND NOT EXISTS (SELECT 1 FROM public.planning_entries e WHERE e.id = b.entry_id))::text, '0');
END $$;

-- ---------------------------------------------------------------------------
-- E5: the kind travels in the entry detail and the summary; null elsewhere.
DO $$
DECLARE v_rel uuid; v_e uuid; v_d jsonb; v_t uuid;
BEGIN
  v_rel := pg_temp.couple('e5');
  PERFORM pg_temp.home(v_rel);
  v_e := pg_temp.plan(v_rel, 'e5 grad', '{"event_type":"graduation","date":"2027-07-01"}');
  PERFORM pg_temp.as_user(pg_temp.id('e5-a'));
  v_d := public.get_planning_entry(v_e);
  PERFORM pg_temp.want('E5 detail event_type', v_d -> 'entry' ->> 'event_type', 'graduation');
  PERFORM pg_temp.want('E5 detail category', v_d -> 'entry' ->> 'category_seed_key', 'events');
  v_d := public.planning_v2_entry_summary(v_e);
  PERFORM pg_temp.want('E5 summary event_type + day', (v_d ->> 'event_type') || '@' || (v_d ->> 'date_start'), 'graduation@2027-07-01');
  PERFORM pg_temp.want('E5 summary checklist total', v_d ->> 'checklist_total', '4');
  PERFORM public.create_planning_entry(pg_temp.id('e5 trip'), pg_temp.cat(v_rel, 'trips'), 'Trip', true, 'GHS');
  v_t := pg_temp.id('e5 trip');
  PERFORM pg_temp.want('E5 detail key present, null for a trip',
    ((public.get_planning_entry(v_t) -> 'entry') ? 'event_type')::text || '/'
    || coalesce(public.get_planning_entry(v_t) -> 'entry' ->> 'event_type', 'null'), 'true/null');
  PERFORM pg_temp.want('E5 summary key present, null for a trip',
    (public.planning_v2_entry_summary(v_t) ? 'event_type')::text || '/'
    || coalesce(public.planning_v2_entry_summary(v_t) ->> 'event_type', 'null'), 'true/null');
  PERFORM pg_temp.no_user();
END $$;

-- ---------------------------------------------------------------------------
-- E6: set_planning_event_type. A member changes the kind (the list stays
-- theirs); strangers, bad kinds, non-Events plans and templates refused.
DO $$
DECLARE v_rel uuid; v_e uuid; v_d jsonb; v_before text; v_tpl uuid; v_trip uuid;
BEGIN
  v_rel := pg_temp.couple('e6');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.couple('e6x');                       -- the stranger's couple
  v_e := pg_temp.plan(v_rel, 'e6 plan', '{"event_type":"birthday"}');
  v_before := pg_temp.book(v_e);
  PERFORM pg_temp.as_user(pg_temp.id('e6-b'));         -- the partner, not the creator
  v_d := public.set_planning_event_type(v_e, 'anniversary');
  PERFORM pg_temp.want('E6 returns the detail with the new kind', v_d -> 'entry' ->> 'event_type', 'anniversary');
  PERFORM pg_temp.want('E6 stored', (SELECT event_type FROM public.planning_entries WHERE id = v_e), 'anniversary');
  PERFORM pg_temp.want('E6 the list is not rewritten', pg_temp.book(v_e), v_before);
  PERFORM pg_temp.want('E6 the guests table is not removed', pg_temp.has_guests(v_e), 'true');
  v_d := public.set_planning_event_type(v_e, 'anniversary');   -- same again: fine
  PERFORM pg_temp.want('E6 same kind again', v_d -> 'entry' ->> 'event_type', 'anniversary');

  PERFORM pg_temp.want('E6 bad kind', pg_temp.err(format('SELECT public.set_planning_event_type(%L, %L)', v_e, 'funeral')),
    'planning:invalid_input');
  PERFORM pg_temp.want('E6 null kind', pg_temp.err(format('SELECT public.set_planning_event_type(%L, NULL)', v_e)),
    'planning:invalid_input');
  SELECT id INTO v_tpl FROM public.planning_entries WHERE category_id = pg_temp.cat(v_rel, 'events') AND is_template;
  PERFORM pg_temp.want('E6 template refused', pg_temp.err(format('SELECT public.set_planning_event_type(%L, %L)', v_tpl, 'party')),
    'planning:not_found');
  PERFORM public.create_planning_entry(pg_temp.id('e6 trip'), pg_temp.cat(v_rel, 'trips'), 'Trip', true, 'GHS');
  v_trip := pg_temp.id('e6 trip');
  PERFORM pg_temp.want('E6 non-Events plan refused', pg_temp.err(format('SELECT public.set_planning_event_type(%L, %L)', v_trip, 'party')),
    'planning:not_found');
  PERFORM pg_temp.want('E6 the trip keeps no kind', (SELECT event_type FROM public.planning_entries WHERE id = v_trip), NULL);
  PERFORM pg_temp.want('E6 unknown id refused', pg_temp.err(format('SELECT public.set_planning_event_type(%L, %L)', gen_random_uuid(), 'party')),
    'planning:not_found');
  PERFORM pg_temp.no_user();

  PERFORM pg_temp.as_user(pg_temp.id('e6x-a'));        -- a member of another couple
  PERFORM pg_temp.want('E6 stranger refused', pg_temp.err(format('SELECT public.set_planning_event_type(%L, %L)', v_e, 'party')),
    'planning:not_found');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('E6 signed out refused',
    pg_temp.err(format('SELECT public.set_planning_event_type(%L, %L)', v_e, 'party')), 'planning:unauthenticated');
  PERFORM pg_temp.want('E6 nothing changed by refusals', (SELECT event_type FROM public.planning_entries WHERE id = v_e), 'anniversary');
  -- The CHECK agrees with the list.
  BEGIN
    UPDATE public.planning_entries SET event_type = 'funeral' WHERE id = v_e;
    RAISE EXCEPTION 'CONTRACT VIOLATED: E6 CHECK allowed an unknown kind';
  EXCEPTION WHEN check_violation THEN NULL;
  END;
END $$;

-- ---------------------------------------------------------------------------
-- E7: grants.
DO $$
BEGIN
  PERFORM pg_temp.want('E7 set_planning_event_type: authenticated yes, anon no',
    has_function_privilege('authenticated', 'public.set_planning_event_type(uuid,text)', 'EXECUTE')::text || '/'
    || has_function_privilege('anon', 'public.set_planning_event_type(uuid,text)', 'EXECUTE')::text, 'true/false');
  PERFORM pg_temp.want('E7 planning_v2_event_types server-only', (
    SELECT count(*) FROM unnest(ARRAY['anon', 'authenticated', 'public']) r
    WHERE has_function_privilege(r, 'public.planning_v2_event_types()', 'EXECUTE'))::text, '0');
END $$;
SET LOCAL ROLE anon;
DO $$
BEGIN
  PERFORM public.set_planning_event_type('e7e10000-0000-0000-0000-000000000000'::uuid, 'party');
  RAISE EXCEPTION 'CONTRACT VIOLATED: E7 anon executed set_planning_event_type';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END $$;
RESET ROLE;
SET LOCAL ROLE authenticated;
DO $$
BEGIN
  PERFORM public.planning_v2_event_types();
  RAISE EXCEPTION 'CONTRACT VIOLATED: E7 authenticated executed planning_v2_event_types';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END $$;
RESET ROLE;

-- ---------------------------------------------------------------------------
-- E8: setup's wedding answer makes "Our wedding", an Events plan of the
-- wedding kind, its day set; customary rites only for an engaged couple.
DO $$
DECLARE v_rel uuid; v_e uuid;
BEGIN
  v_rel := pg_temp.couple('e8');
  PERFORM pg_temp.as_user(pg_temp.id('e8-a'));
  PERFORM public.complete_planning_setup(v_rel, '{"wedding_date": "2027-06-12"}', ARRAY['wedding'], 'GHS');
  PERFORM pg_temp.no_user();
  SELECT id INTO v_e FROM public.planning_entries WHERE relationship_id = v_rel AND title = 'Our wedding' AND NOT is_template;
  PERFORM pg_temp.want('E8 one Our wedding (answer + pick)',
    (SELECT count(*) FROM public.planning_entries WHERE relationship_id = v_rel AND title = 'Our wedding' AND NOT is_template)::text, '1');
  PERFORM pg_temp.want('E8 in Events, wedding kind',
    (SELECT c.seed_key || '/' || e.event_type FROM public.planning_entries e JOIN public.planning_categories c ON c.id = e.category_id
     WHERE e.id = v_e), 'events/wedding');
  PERFORM pg_temp.want('E8 the day set, countdown follows',
    (SELECT date_start::text FROM public.planning_blocks WHERE entry_id = v_e AND block_type = 'date' AND deleted_at IS NULL)
    || '/' || (SELECT public.planning_v2_countdown_target(b)::text FROM public.planning_blocks b
               WHERE b.entry_id = v_e AND b.block_type = 'countdown' AND b.deleted_at IS NULL), '2027-06-12/2027-06-12');
  PERFORM pg_temp.want('E8 no About us: wedding pack, no rites', pg_temp.book(v_e), 'Venue|Photographer|Catering|Music|Flowers|Rings');

  v_rel := pg_temp.couple('e8e');
  PERFORM pg_temp.profile(v_rel, 'engaged', 'apart_nearby', 'none');
  PERFORM pg_temp.as_user(pg_temp.id('e8e-a'));
  PERFORM public.complete_planning_setup(v_rel, '{}', ARRAY['wedding'], 'GHS');
  PERFORM pg_temp.no_user();
  SELECT id INTO v_e FROM public.planning_entries WHERE relationship_id = v_rel AND title = 'Our wedding' AND NOT is_template;
  PERFORM pg_temp.want('E8 engaged pick: wedding kind with rites',
    (SELECT event_type FROM public.planning_entries WHERE id = v_e) || ':' || pg_temp.book(v_e),
    'wedding:Venue|Photographer|Catering|Music|Flowers|Rings|Knocking ceremony/Customary rites|'
    || 'The list from the family/Customary rites|Customary rites venue/Customary rites');
END $$;

-- ---------------------------------------------------------------------------
-- E9: the old key is gone for good: the CHECKs refuse seed_key 'wedding';
-- Events is deletable by the CHECK; icons party and cake.
DO $$
DECLARE v_rel uuid;
BEGIN
  v_rel := pg_temp.couple('e9');
  PERFORM pg_temp.home(v_rel);
  BEGIN
    INSERT INTO public.planning_categories (id, relationship_id, name, icon, color, sort_key, seed_key)
    VALUES (pg_temp.id('e9 old'), v_rel, 'Wedding', 'ring', 'violet', 'z', 'wedding');
    RAISE EXCEPTION 'CONTRACT VIOLATED: E9 seed_key wedding inserted';
  EXCEPTION WHEN check_violation THEN NULL;
  END;
  BEGIN
    UPDATE public.planning_categories SET seed_key = 'wedding' WHERE id = pg_temp.cat(v_rel, 'events');
    RAISE EXCEPTION 'CONTRACT VIOLATED: E9 seed_key renamed back to wedding';
  EXCEPTION WHEN check_violation THEN NULL;
  END;
  UPDATE public.planning_categories SET deleted_at = now() WHERE id = pg_temp.cat(v_rel, 'events');   -- allowed by the CHECK
  PERFORM pg_temp.want('E9 no wedding category anywhere',
    (SELECT count(*) FROM public.planning_categories WHERE seed_key = 'wedding' OR gallery_key = 'wedding')::text, '0');
  PERFORM pg_temp.want('E9 no wedding offers left',
    (SELECT count(*) FROM public.planning_starter_offers WHERE seed_key = 'wedding')::text, '0');
  PERFORM pg_temp.want('E9 party and cake icons',
    ('party' = ANY (public.planning_v2_icons()) AND 'cake' = ANY (public.planning_v2_icons()))::text, 'true');
  PERFORM pg_temp.as_user(pg_temp.id('e9-a'));
  PERFORM public.create_planning_category(pg_temp.id('e9 cake'), v_rel, 'Birthdays', 'cake', 'rose');
  PERFORM public.update_planning_category(pg_temp.id('e9 cake'), 'Birthdays', 'party', 'violet');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('E9 the kinds', array_to_string(public.planning_v2_event_types(), ','),
    'wedding,birthday,anniversary,engagement,baby_shower,graduation,party,other');
END $$;

DO $$ BEGIN RAISE NOTICE 'planning_events_contracts: PASS'; END $$;
ROLLBACK;
