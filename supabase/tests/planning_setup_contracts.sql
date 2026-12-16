-- supabase/tests/planning_setup_contracts.sql
-- Couples journal setup (plan 2026-12-03-journal-onboarding, Spec 2):
-- planning_setups + get_planning_setup / complete_planning_setup /
-- skip_planning_setup. needs_setup matrix; nothing seeded before complete;
-- complete seeds with the About us profile, then makes each plan through
-- the existing helpers (templates apply); every step-2 answer and step-3
-- pick; already; skip; refusals; grants. The race is in
-- planning_setup_concurrency.sh. One BEGIN ... ROLLBACK.
-- Run only on attune_spec3a (or a clone), after 20261203500110.
\set ON_ERROR_STOP on
BEGIN;

CREATE FUNCTION pg_temp.id(p text) RETURNS uuid LANGUAGE sql IMMUTABLE AS $$
  SELECT ('c0f3' || substr(md5(p), 5))::uuid;   -- deterministic per label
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
-- The planning error code a statement raises ('' when it succeeds).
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
    (pg_temp.id(p || '-a'), '+1556' || lpad((abs(hashtext(p || 'a')) % 10000000)::text, 7, '0'), 'Ama Mensah'),
    (pg_temp.id(p || '-b'), '+1556' || lpad((abs(hashtext(p || 'b')) % 10000000)::text, 7, '0'), 'Kofi');
  INSERT INTO public.relationships (id, user_a, user_b, status, started_at, created_at)
  VALUES (pg_temp.id(p), pg_temp.id(p || '-a'), pg_temp.id(p || '-b'), 'active', now(), now());
  RETURN pg_temp.id(p);
END $$;
CREATE FUNCTION pg_temp.a(p_rel uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT user_a FROM public.relationships WHERE id = p_rel $$;
CREATE FUNCTION pg_temp.b(p_rel uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT user_b FROM public.relationships WHERE id = p_rel $$;
CREATE FUNCTION pg_temp.profile(p_rel uuid, p_stage text, p_living text, p_children text) RETURNS void LANGUAGE sql AS $$
  INSERT INTO public.couple_profiles (relationship_id, stage, living, children)
  VALUES (p_rel, p_stage, p_living, p_children)
  ON CONFLICT (relationship_id) DO UPDATE
    SET stage = EXCLUDED.stage, living = EXCLUDED.living, children = EXCLUDED.children $$;
CREATE FUNCTION pg_temp.get(p_rel uuid, p_user uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.get_planning_setup(p_rel);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.complete(p_rel uuid, p_user uuid, p_answer jsonb, p_picks text[]) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.complete_planning_setup(p_rel, p_answer, p_picks, 'GHS');
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
-- '<category key>:<plan title>' of every live plan, in Recent order (newest first).
CREATE FUNCTION pg_temp.plans(p_rel uuid) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(string_agg(coalesce(c.seed_key, c.gallery_key, '?') || ':' || e.title, ',' ORDER BY e.last_activity_at DESC, e.id DESC), '')
  FROM public.planning_entries e JOIN public.planning_categories c ON c.id = e.category_id
  WHERE e.relationship_id = p_rel AND NOT e.is_template AND e.deleted_at IS NULL $$;
CREATE FUNCTION pg_temp.plan(p_rel uuid, p_title text) RETURNS uuid LANGUAGE sql AS $$
  SELECT id FROM public.planning_entries
  WHERE relationship_id = p_rel AND title = p_title AND NOT is_template AND deleted_at IS NULL $$;
-- A plan's blocks: 'type[:title][@date]' in order.
CREATE FUNCTION pg_temp.blocks(p_entry uuid) RETURNS text LANGUAGE sql AS $$
  SELECT string_agg(b.block_type || coalesce(':' || coalesce(b.payload ->> 'title', b.payload ->> 'label'), '')
                    || coalesce('@' || b.date_start::text, ''), ',' ORDER BY b.sort_key, b.id)
  FROM public.planning_blocks b WHERE b.entry_id = p_entry AND b.deleted_at IS NULL $$;
-- Live items of a plan's first block of a type, '|'-joined.
CREATE FUNCTION pg_temp.items(p_entry uuid, p_type text, p_title text DEFAULT NULL) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(string_agg(i.text, '|' ORDER BY i.sort_key), '')
  FROM public.planning_block_items i
  WHERE i.deleted_at IS NULL AND i.block_id = (
    SELECT b.id FROM public.planning_blocks b
    WHERE b.entry_id = p_entry AND b.block_type = p_type AND b.deleted_at IS NULL
      AND (p_title IS NULL OR b.payload ->> 'title' = p_title)
    ORDER BY b.sort_key, b.id LIMIT 1) $$;
CREATE FUNCTION pg_temp.cats(p_rel uuid) RETURNS int LANGUAGE sql AS $$
  SELECT count(*)::int FROM public.planning_categories WHERE relationship_id = p_rel $$;

-- ---------------------------------------------------------------------------
-- T1 needs_setup matrix + get never seeds.
DO $$
DECLARE v_rel uuid; v jsonb;
BEGIN
  -- T1a a new couple: needs setup, nothing known, nothing seeded by asking.
  v_rel := pg_temp.couple('t1a');
  v := pg_temp.get(v_rel, pg_temp.a(v_rel));
  PERFORM pg_temp.want('T1a new couple needs setup', v::text,
    '{"by_me": false, "state": null, "by_name": null, "needs_setup": true}');
  PERFORM pg_temp.get(v_rel, pg_temp.b(v_rel));
  PERFORM pg_temp.want('T1a get never seeds', pg_temp.cats(v_rel)::text, '0');
  PERFORM pg_temp.want('T1a get writes no row',
    (SELECT count(*) FROM public.planning_setups WHERE relationship_id = v_rel)::text, '0');

  -- T1b an existing couple (home read before setup existed): never asked.
  v_rel := pg_temp.couple('t1b');
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM public.get_planning_home(v_rel);
  PERFORM pg_temp.no_user();
  v := pg_temp.get(v_rel, pg_temp.b(v_rel));
  PERFORM pg_temp.want('T1b existing couple never needs setup', v ->> 'needs_setup', 'false');
  PERFORM pg_temp.want('T1b existing couple has no state', coalesce(v ->> 'state', 'null'), 'null');

  -- T1c a couple whose only category was deleted still has rows: no setup.
  v_rel := pg_temp.couple('t1c');
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM public.create_planning_category(pg_temp.id('t1c-cat'), v_rel, 'Ours', 'star', 'teal');
  PERFORM public.delete_planning_category(pg_temp.id('t1c-cat'));
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('T1c any category row (deleted too) = no setup',
    pg_temp.get(v_rel, pg_temp.a(v_rel)) ->> 'needs_setup', 'false');

  -- T1d completed by A: A sees by_me, B sees A's first name.
  v_rel := pg_temp.couple('t1d');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{}', '{}');
  v := pg_temp.get(v_rel, pg_temp.a(v_rel));
  PERFORM pg_temp.want('T1d completer', v::text,
    '{"by_me": true, "state": "completed", "by_name": "Ama", "needs_setup": false}');
  v := pg_temp.get(v_rel, pg_temp.b(v_rel));
  PERFORM pg_temp.want('T1d partner', v::text,
    '{"by_me": false, "state": "completed", "by_name": "Ama", "needs_setup": false}');

  -- T1e skipped by B (B's name has no surname).
  v_rel := pg_temp.couple('t1e');
  PERFORM pg_temp.as_user(pg_temp.b(v_rel));
  v := public.skip_planning_setup(v_rel);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('T1e skip returns like get', v::text,
    '{"by_me": true, "state": "skipped", "by_name": "Kofi", "needs_setup": false}');
  PERFORM pg_temp.want('T1e skip seeds nothing', pg_temp.cats(v_rel)::text, '0');
  PERFORM pg_temp.want('T1e partner after skip', (pg_temp.get(v_rel, pg_temp.a(v_rel)) - 'by_name')::text,
    '{"by_me": false, "state": "skipped", "needs_setup": false}');
  -- T1f skip twice keeps the first row (who and when).
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  v := public.skip_planning_setup(v_rel);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('T1f second skip keeps the first', (v ->> 'by_me') || '/' || (v ->> 'by_name'), 'false/Kofi');
  -- T1g after a skip, the home seeds as today.
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM public.get_planning_home(v_rel);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('T1g home seeds after skip', (pg_temp.cats(v_rel) > 0)::text, 'true');
  -- T1h a phone-number display name is never shown as a name.
  v_rel := pg_temp.couple('t1h');
  UPDATE public.users SET display_name = '+15550001111' WHERE id = pg_temp.a(v_rel);
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{}', '{}');
  PERFORM pg_temp.want('T1h phone display name -> no name',
    coalesce(pg_temp.get(v_rel, pg_temp.b(v_rel)) ->> 'by_name', 'null'), 'null');
END $$;

-- ---------------------------------------------------------------------------
-- T2 complete seeds with the profile first, then makes the plans; the
-- step-2 plan is first in Recent, the picks follow in the order given.
DO $$
DECLARE v_rel uuid; v jsonb; v_e uuid;
BEGIN
  v_rel := pg_temp.couple('t2');
  PERFORM pg_temp.profile(v_rel, 'engaged', 'long_distance', 'expecting');
  v := pg_temp.complete(v_rel, pg_temp.a(v_rel), '{"wedding_date": "2027-06-12"}',
                        ARRAY['baby', 'trip', 'todos']);
  PERFORM pg_temp.want('T2 result', (v - 'entry_ids')::text,
    '{"by_me": true, "state": "completed", "already": false, "by_name": "Ama", "needs_setup": false}');
  PERFORM pg_temp.want('T2 seeded with the profile (no Home & bills for long distance; Events, Baby, Next visit)',
    (SELECT string_agg(seed_key, ',' ORDER BY sort_key) FROM public.planning_categories
     WHERE relationship_id = v_rel AND seed_key IS NOT NULL),
    'notes,goals,todos,trips,date_nights,wishlist,events,baby,next_visit,everyday');
  PERFORM pg_temp.want('T2 plans, Recent order', pg_temp.plans(v_rel),
    'events:Our wedding,baby:Our baby,trips:Our next trip,todos:This week');
  PERFORM pg_temp.want('T2 entry_ids in Recent order',
    (SELECT string_agg(e.title, ',' ORDER BY x.n) FROM jsonb_array_elements_text(v -> 'entry_ids') WITH ORDINALITY x(id, n)
     JOIN public.planning_entries e ON e.id = x.id::uuid),
    'Our wedding,Our baby,Our next trip,This week');
  -- Templates applied: each plan carries its category template's blocks.
  v_e := pg_temp.plan(v_rel, 'Our wedding');
  PERFORM pg_temp.want('T2 wedding: template blocks, the day set',
    -- Suppliers after To book (20270110101100).
    pg_temp.blocks(v_e), 'countdown,date:The day@2027-06-12,budget,expenses,checklist:To book,contacts:Suppliers,table:Guests,link:Inspiration');
  PERFORM pg_temp.want('T2 wedding countdown counts to the day',
    (SELECT public.planning_v2_countdown_target(b)::text FROM public.planning_blocks b
     WHERE b.entry_id = v_e AND b.block_type = 'countdown'), '2027-06-12');
  PERFORM pg_temp.want('T2 Our wedding is an Events plan of the wedding kind',
    (SELECT event_type FROM public.planning_entries WHERE id = v_e), 'wedding');
  PERFORM pg_temp.want('T2 wedding pack (engaged: customary rites last)',
    pg_temp.items(v_e, 'checklist', 'To book'),
    'Venue|Photographer|Catering|Music|Flowers|Rings|Knocking ceremony|The list from the family|Customary rites venue');
  PERFORM pg_temp.want('T2 customary rites read as a section',
    (SELECT string_agg(coalesce(i.section, '-'), '|' ORDER BY i.sort_key) FROM public.planning_block_items i
     JOIN public.planning_blocks b ON b.id = i.block_id
     WHERE b.entry_id = v_e AND b.block_type = 'checklist' AND b.deleted_at IS NULL AND i.deleted_at IS NULL),
    '-|-|-|-|-|-|Customary rites|Customary rites|Customary rites');
  PERFORM pg_temp.want('T2 the Events template keeps its general items',
    pg_temp.items((SELECT e.id FROM public.planning_entries e JOIN public.planning_categories c ON c.id = e.category_id
                   WHERE c.relationship_id = v_rel AND c.seed_key = 'events' AND e.is_template), 'checklist'),
    'Venue|Food and drinks|Invites');
  PERFORM pg_temp.want('T2 todos plan = the personalised To-dos template',
    pg_temp.items(pg_temp.plan(v_rel, 'This week'), 'checklist', 'To do'),
    'Agree a wedding budget|Meet both families|Book the next visit|Set our call times|Book the next scan');
  PERFORM pg_temp.want('T2 trip plan = Trips template',
    (SELECT count(*) FROM public.planning_blocks WHERE entry_id = pg_temp.plan(v_rel, 'Our next trip') AND deleted_at IS NULL)::text,
    (SELECT jsonb_array_length(blocks)::text FROM public.planning_starter_templates WHERE seed_key = 'trips'));
  PERFORM pg_temp.want('T2 plans are made by the caller, in the given currency',
    (SELECT string_agg(DISTINCT created_by::text || '/' || currency, ',') FROM public.planning_entries
     WHERE relationship_id = v_rel AND NOT is_template),
    pg_temp.a(v_rel)::text || '/GHS');
  PERFORM pg_temp.want('T2 the partner sees the plans as new',
    (SELECT bool_and(last_activity_by = pg_temp.a(v_rel)) FROM public.planning_entries
     WHERE relationship_id = v_rel AND NOT is_template)::text, 'true');
  -- Recent (the RPC) shows the same order.
  PERFORM pg_temp.as_user(pg_temp.b(v_rel));
  PERFORM pg_temp.want('T2 list_planning_recent order',
    (SELECT string_agg(x ->> 'title', ',' ORDER BY n)
     FROM jsonb_array_elements(public.list_planning_recent(v_rel, NULL, NULL, 10) -> 'entries') WITH ORDINALITY t(x, n)),
    'Our wedding,Our baby,Our next trip,This week');
  PERFORM pg_temp.no_user();
END $$;

-- ---------------------------------------------------------------------------
-- T3 each step-2 answer.
DO $$
DECLARE v_rel uuid; v_e uuid; v jsonb;
BEGIN
  -- T3a wedding, "Not sure yet": the plan, no date.
  v_rel := pg_temp.couple('t3a');
  PERFORM pg_temp.profile(v_rel, 'engaged', 'together', 'none');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{"wedding_date": null}', '{}');
  PERFORM pg_temp.want('T3a wedding not sure', pg_temp.plans(v_rel), 'events:Our wedding');
  PERFORM pg_temp.want('T3a no date', (SELECT count(*) FROM public.planning_blocks
    WHERE entry_id = pg_temp.plan(v_rel, 'Our wedding') AND date_start IS NOT NULL)::text, '0');
  PERFORM pg_temp.want('T3a wedding kind', (SELECT event_type FROM public.planning_entries
    WHERE id = pg_temp.plan(v_rel, 'Our wedding')), 'wedding');
  PERFORM pg_temp.want('T3a engaged: customary rites', pg_temp.items(pg_temp.plan(v_rel, 'Our wedding'), 'checklist', 'To book'),
    'Venue|Photographer|Catering|Music|Flowers|Rings|Knocking ceremony|The list from the family|Customary rites venue');

  -- T3b next visit with a date: a "When" date block first, the countdown follows it.
  v_rel := pg_temp.couple('t3b');
  PERFORM pg_temp.profile(v_rel, 'dating', 'long_distance', 'none');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{"next_visit": "2027-01-20"}', '{}');
  v_e := pg_temp.plan(v_rel, 'Our next visit');
  PERFORM pg_temp.want('T3b next visit plan', pg_temp.plans(v_rel), 'next_visit:Our next visit');
  PERFORM pg_temp.want('T3b next visit blocks',
    pg_temp.blocks(v_e),
    'countdown:Until we''re together,date:When@2027-01-20,date_poll:When works?,dual_clock:Our time,expenses:Travel costs,checklist:Things to do together,checklist:Packing');
  PERFORM pg_temp.want('T3b countdown linked to the date',
    (SELECT public.planning_v2_countdown_target(b)::text FROM public.planning_blocks b
     WHERE b.entry_id = v_e AND b.block_type = 'countdown'), '2027-01-20');
  -- T3c next visit not sure: the template only.
  v_rel := pg_temp.couple('t3c');
  PERFORM pg_temp.profile(v_rel, 'dating', 'long_distance', 'none');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{"next_visit": null}', '{}');
  PERFORM pg_temp.want('T3c no date block',
    (SELECT count(*) FROM public.planning_blocks WHERE entry_id = pg_temp.plan(v_rel, 'Our next visit')
     AND block_type = 'date')::text, '0');

  -- T3d living together, bills: only the picked lines, in template order.
  v_rel := pg_temp.couple('t3d');
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'none');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{"bills": ["internet", "rent", "rent", "tv"]}', '{}');
  v_e := pg_temp.plan(v_rel, 'This month');
  PERFORM pg_temp.want('T3d bills plan', pg_temp.plans(v_rel), 'home_bills:This month');
  PERFORM pg_temp.want('T3d picked bills, template order', pg_temp.items(v_e, 'expenses', 'Bills'), 'Rent|Internet|TV');
  PERFORM pg_temp.want('T3d the rest of the template stays',
    pg_temp.blocks(v_e), 'expenses:Bills,budget:Monthly budget,contacts:Useful numbers,text');
  PERFORM pg_temp.want('T3d the category template is untouched',
    pg_temp.items((SELECT e.id FROM public.planning_entries e JOIN public.planning_categories c ON c.id = e.category_id
                   WHERE c.relationship_id = v_rel AND c.seed_key = 'home_bills' AND e.is_template), 'expenses'),
    'Rent|Electricity|Water|Internet|TV');
  -- T3e "Something else" only: the Bills block is empty (nothing to name).
  v_rel := pg_temp.couple('t3e');
  PERFORM pg_temp.profile(v_rel, 'dating', 'together', 'none');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{"bills": ["other"]}', '{}');
  PERFORM pg_temp.want('T3e other only', pg_temp.items(pg_temp.plan(v_rel, 'This month'), 'expenses', 'Bills'), '');
  -- T3f no bills picked: no plan.
  v_rel := pg_temp.couple('t3f');
  PERFORM pg_temp.profile(v_rel, 'dating', 'together', 'none');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{"bills": []}', '{}');
  PERFORM pg_temp.want('T3f no bills picked -> no plan', pg_temp.plans(v_rel), '');
  -- T3g bills, but no Home & bills category (living apart): nothing, no error.
  v_rel := pg_temp.couple('t3g');
  PERFORM pg_temp.profile(v_rel, 'dating', 'apart_nearby', 'none');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{"bills": ["rent"]}', '{}');
  PERFORM pg_temp.want('T3g bills without Home & bills', pg_temp.plans(v_rel), '');

  -- T3h dating, date ideas (Round 7 final review I4): the picks go into
  -- the Date nights ideas bank's list — one "date ideas" concept, no
  -- checklist plan — in fixed order after the bank's own ideas, with no
  -- adder and no activity. The bank is not a setup plan (entry_ids).
  v_rel := pg_temp.couple('t3h');
  PERFORM pg_temp.profile(v_rel, 'dating', 'apart_nearby', 'none');
  v := pg_temp.complete(v_rel, pg_temp.a(v_rel), '{"date_ideas": ["walks", "dinner_out", "new_food", "walks"]}', '{}');
  v_e := pg_temp.plan(v_rel, 'Date ideas');
  PERFORM pg_temp.want('T3h the bank', (SELECT purpose FROM public.planning_entries WHERE id = v_e), 'date_ideas');
  PERFORM pg_temp.want('T3h no other plan', pg_temp.plans(v_rel), 'date_nights:Date ideas');
  PERFORM pg_temp.want('T3h one ideas list', pg_temp.blocks(v_e), 'pick_list:Date ideas');
  PERFORM pg_temp.want('T3h picks after the bank''s ideas', pg_temp.items(v_e, 'pick_list'),
    'Picnic in the park|Cook something new together|Sunset walk|Movie night at home|Try a new restaurant|Dance class|Stargazing|Game night|Dinner out|Walks|Trying new food');
  PERFORM pg_temp.want('T3h no adder', (SELECT count(*) FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
    WHERE b.entry_id = v_e AND i.created_by IS NOT NULL)::text, '0');
  PERFORM pg_temp.want('T3h no activity for the bank', (SELECT count(*) FROM public.planning_activity_events a
    WHERE a.relationship_id = v_rel AND (a.subject_id = v_e OR a.subject_id IN (SELECT b.id FROM public.planning_blocks b WHERE b.entry_id = v_e)
      OR a.subject_id IN (SELECT i.id FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id WHERE b.entry_id = v_e)))::text, '0');
  PERFORM pg_temp.want('T3h bank not in entry_ids', (v -> 'entry_ids')::text, '[]');
  -- T3i every idea key maps to its words.
  v_rel := pg_temp.couple('t3i');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel),
    '{"date_ideas": ["new_food", "games_night", "live_music", "walks", "cooking", "movies", "dinner_out"]}', '{}');
  PERFORM pg_temp.want('T3i every idea', pg_temp.items(pg_temp.plan(v_rel, 'Date ideas'), 'pick_list'),
    'Picnic in the park|Cook something new together|Sunset walk|Movie night at home|Try a new restaurant|Dance class|Stargazing|Game night|Dinner out|Movies|Cooking together|Walks|Live music|Games night|Trying new food');
  -- T3k an idea already in the bank (any case) is not added twice.
  v_rel := pg_temp.couple('t3k');
  PERFORM pg_temp.profile(v_rel, 'dating', 'apart_nearby', 'none');
  PERFORM public.planning_v2_ensure_starters(v_rel);
  v_e := public.planning_v2_date_bank((SELECT id FROM public.planning_categories WHERE relationship_id = v_rel AND seed_key = 'date_nights' AND deleted_at IS NULL));
  INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text)
  SELECT gen_random_uuid(), v_rel, b.id, 'zz', 'WALKS' FROM public.planning_blocks b WHERE b.entry_id = v_e AND b.block_type = 'pick_list';
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{"date_ideas": ["walks", "movies"]}', '{}');
  PERFORM pg_temp.want('T3k no duplicate', (SELECT string_agg(i.text, '|' ORDER BY i.sort_key) FROM public.planning_block_items i
    JOIN public.planning_blocks b ON b.id = i.block_id WHERE b.entry_id = v_e AND i.text ILIKE ANY (ARRAY['walks', 'movies'])), 'WALKS|Movies');
  PERFORM pg_temp.want('T3k one bank', (SELECT count(*) FROM public.planning_entries WHERE relationship_id = v_rel AND purpose = 'date_ideas')::text, '1');
  -- T3j no ideas picked: no plan, no bank.
  v_rel := pg_temp.couple('t3j');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{"date_ideas": []}', '{}');
  PERFORM pg_temp.want('T3j no ideas -> no plan', pg_temp.plans(v_rel), '');
END $$;

-- ---------------------------------------------------------------------------
-- T4 each step-3 pick.
DO $$
DECLARE v_rel uuid; v_n int;
BEGIN
  -- T4a all six for a couple with nothing in About us: Moving house and
  -- Baby are made like the gallery makes them (gallery_key, ledger); the
  -- wedding pick is a wedding-kind plan in the Events starter (every couple).
  v_rel := pg_temp.couple('t4a');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), NULL,
    ARRAY['trip', 'saving', 'moving', 'wedding', 'baby', 'todos']);
  PERFORM pg_temp.want('T4a every pick', pg_temp.plans(v_rel),
    'trips:Our next trip,goals:Saving for something,moving_house:Our move,events:Our wedding,baby:Our baby,todos:This week');
  PERFORM pg_temp.want('T4a gallery categories (made once, by the caller)',
    (SELECT string_agg(gallery_key || '/' || name || '/' || (created_by = pg_temp.a(v_rel))::text, ',' ORDER BY gallery_key)
     FROM public.planning_categories WHERE relationship_id = v_rel AND gallery_key IS NOT NULL),
    'baby/Baby/true,moving_house/Moving house/true');
  PERFORM pg_temp.want('T4a offers ledger keeps the Events/Baby starters from seeding later',
    (SELECT string_agg(seed_key, ',' ORDER BY seed_key) FROM public.planning_starter_offers
     WHERE relationship_id = v_rel AND seed_key IN ('events', 'baby')), 'baby,events');
  PERFORM pg_temp.want('T4a no profile: wedding pack without customary rites',
    pg_temp.items(pg_temp.plan(v_rel, 'Our wedding'), 'checklist', 'To book'),
    'Venue|Photographer|Catering|Music|Flowers|Rings');
  PERFORM pg_temp.want('T4a wedding pick kind', (SELECT event_type FROM public.planning_entries
    WHERE id = pg_temp.plan(v_rel, 'Our wedding')), 'wedding');
  PERFORM pg_temp.want('T4a moving plan = gallery template',
    pg_temp.blocks(pg_temp.plan(v_rel, 'Our move')),
    'countdown,date:Moving day,place:New home,checklist:Before the move,table:Rooms,budget,expenses');
  PERFORM pg_temp.want('T4a saving plan = Goals template',
    pg_temp.blocks(pg_temp.plan(v_rel, 'Saving for something')),
    'countdown,progress,checklist:Steps,text');
  -- Becoming engaged later never adds a second Events or Baby.
  PERFORM pg_temp.profile(v_rel, 'engaged', NULL, 'expecting');
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM public.get_planning_home(v_rel);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('T4a no second Events/Baby',
    (SELECT count(*) FROM public.planning_categories WHERE relationship_id = v_rel
     AND (seed_key IN ('events', 'baby') OR gallery_key IN ('events', 'baby')))::text, '2');

  -- T4b wedding answered on step 2 and picked again: one Wedding plan.
  v_rel := pg_temp.couple('t4b');
  PERFORM pg_temp.profile(v_rel, 'engaged', 'together', 'none');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{"wedding_date": "2027-03-01"}', ARRAY['wedding', 'trip']);
  PERFORM pg_temp.want('T4b one wedding plan', pg_temp.plans(v_rel), 'events:Our wedding,trips:Our next trip');
  -- T4c an engaged couple's wedding pick uses the seeded Events starter.
  v_rel := pg_temp.couple('t4c');
  PERFORM pg_temp.profile(v_rel, 'engaged', 'together', 'none');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{}', ARRAY['wedding']);
  PERFORM pg_temp.want('T4c starter Events used',
    (SELECT c.seed_key || '/' || coalesce(c.gallery_key, '-') || '/' || e.event_type FROM public.planning_entries e
     JOIN public.planning_categories c ON c.id = e.category_id
     WHERE e.id = pg_temp.plan(v_rel, 'Our wedding')), 'events/-/wedding');
  SELECT count(*) INTO v_n FROM public.planning_categories WHERE relationship_id = v_rel AND name IN ('Events', 'Wedding');
  PERFORM pg_temp.want('T4c one Events category', v_n::text, '1');
  PERFORM pg_temp.want('T4c engaged: customary rites', pg_temp.items(pg_temp.plan(v_rel, 'Our wedding'), 'checklist', 'To book'),
    'Venue|Photographer|Catering|Music|Flowers|Rings|Knocking ceremony|The list from the family|Customary rites venue');
  -- T4d duplicate picks make one plan each; NULL picks = none.
  v_rel := pg_temp.couple('t4d');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{}', ARRAY['moving', 'moving', 'todos']);
  PERFORM pg_temp.want('T4d dedupe', pg_temp.plans(v_rel), 'moving_house:Our move,todos:This week');
  PERFORM pg_temp.want('T4d one Moving house',
    (SELECT count(*) FROM public.planning_categories WHERE relationship_id = v_rel AND gallery_key = 'moving_house')::text, '1');
  v_rel := pg_temp.couple('t4e');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{}', NULL);
  PERFORM pg_temp.want('T4e no picks: seeded, no plans', pg_temp.plans(v_rel) || '/' || (pg_temp.cats(v_rel) > 0)::text, '/true');
END $$;

-- ---------------------------------------------------------------------------
-- T5 already: a second complete (either partner) makes nothing.
DO $$
DECLARE v_rel uuid; v jsonb; v_before text;
BEGIN
  v_rel := pg_temp.couple('t5');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{}', ARRAY['trip']);
  v_before := pg_temp.plans(v_rel);
  v := pg_temp.complete(v_rel, pg_temp.b(v_rel), '{}', ARRAY['todos', 'saving']);
  PERFORM pg_temp.want('T5 already', v::text,
    '{"by_me": false, "state": "completed", "already": true, "by_name": "Ama", "entry_ids": [], "needs_setup": false}');
  PERFORM pg_temp.want('T5 nothing more made', pg_temp.plans(v_rel), v_before);
  -- The completer retrying (a lost reply) is "already", by_me.
  v := pg_temp.complete(v_rel, pg_temp.a(v_rel), '{}', ARRAY['trip']);
  PERFORM pg_temp.want('T5 retry by the completer', (v ->> 'already') || '/' || (v ->> 'by_me'), 'true/true');
  PERFORM pg_temp.want('T5 retry made nothing', pg_temp.plans(v_rel), v_before);
  -- Complete after a skip: already, state skipped, nothing made or seeded.
  v_rel := pg_temp.couple('t5b');
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM public.skip_planning_setup(v_rel);
  PERFORM pg_temp.no_user();
  v := pg_temp.complete(v_rel, pg_temp.b(v_rel), '{}', ARRAY['trip']);
  PERFORM pg_temp.want('T5b complete after skip', (v ->> 'already') || '/' || (v ->> 'state'), 'true/skipped');
  PERFORM pg_temp.want('T5b nothing seeded', pg_temp.cats(v_rel)::text, '0');
  -- Skip after complete keeps "completed".
  v_rel := pg_temp.couple('t5c');
  PERFORM pg_temp.complete(v_rel, pg_temp.a(v_rel), '{}', '{}');
  PERFORM pg_temp.as_user(pg_temp.b(v_rel));
  v := public.skip_planning_setup(v_rel);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('T5c skip after complete', v ->> 'state', 'completed');
END $$;

-- ---------------------------------------------------------------------------
-- T6 refusals: invalid input creates nothing (no row, no seeding);
-- strangers and signed-out callers are refused.
DO $$
DECLARE v_rel uuid; v_stranger uuid;
BEGIN
  v_rel := pg_temp.couple('t6');
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM pg_temp.want('T6 unknown pick',
    pg_temp.err(format('SELECT public.complete_planning_setup(%L, %L, %L, %L)', v_rel, '{}', '{trip,holiday}', 'GHS')),
    'planning:invalid_input');
  PERFORM pg_temp.want('T6 unknown answer key',
    pg_temp.err(format('SELECT public.complete_planning_setup(%L, %L, NULL, %L)', v_rel, '{"honeymoon": null}', 'GHS')),
    'planning:invalid_input');
  PERFORM pg_temp.want('T6 two answers',
    pg_temp.err(format('SELECT public.complete_planning_setup(%L, %L, NULL, %L)', v_rel,
                       '{"wedding_date": null, "next_visit": null}', 'GHS')), 'planning:invalid_input');
  PERFORM pg_temp.want('T6 bad date',
    pg_temp.err(format('SELECT public.complete_planning_setup(%L, %L, NULL, %L)', v_rel, '{"wedding_date": "2027-02-30"}', 'GHS')),
    'planning:invalid_input');
  PERFORM pg_temp.want('T6 date not a string',
    pg_temp.err(format('SELECT public.complete_planning_setup(%L, %L, NULL, %L)', v_rel, '{"next_visit": 20270101}', 'GHS')),
    'planning:invalid_input');
  PERFORM pg_temp.want('T6 unknown bill',
    pg_temp.err(format('SELECT public.complete_planning_setup(%L, %L, NULL, %L)', v_rel, '{"bills": ["rent", "gym"]}', 'GHS')),
    'planning:invalid_input');
  PERFORM pg_temp.want('T6 bills not a list',
    pg_temp.err(format('SELECT public.complete_planning_setup(%L, %L, NULL, %L)', v_rel, '{"bills": "rent"}', 'GHS')),
    'planning:invalid_input');
  PERFORM pg_temp.want('T6 unknown idea',
    pg_temp.err(format('SELECT public.complete_planning_setup(%L, %L, NULL, %L)', v_rel, '{"date_ideas": ["skydiving"]}', 'GHS')),
    'planning:invalid_input');
  PERFORM pg_temp.want('T6 answer not an object',
    pg_temp.err(format('SELECT public.complete_planning_setup(%L, %L, NULL, %L)', v_rel, '["rent"]', 'GHS')),
    'planning:invalid_input');
  PERFORM pg_temp.want('T6 bad currency',
    pg_temp.err(format('SELECT public.complete_planning_setup(%L, %L, %L, %L)', v_rel, '{}', '{trip}', 'cedi')),
    'planning:invalid_input');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('T6 refusals made nothing',
    pg_temp.cats(v_rel) || '/' || (SELECT count(*) FROM public.planning_setups WHERE relationship_id = v_rel),
    '0/0');
  PERFORM pg_temp.want('T6 still needs setup', pg_temp.get(v_rel, pg_temp.a(v_rel)) ->> 'needs_setup', 'true');

  -- Strangers.
  v_stranger := pg_temp.id('t6-stranger');
  INSERT INTO auth.users (id) VALUES (v_stranger);
  INSERT INTO public.users (id, phone, display_name) VALUES (v_stranger, '+15569990001', 'Stranger');
  PERFORM pg_temp.as_user(v_stranger);
  PERFORM pg_temp.want('T6 stranger get', pg_temp.err(format('SELECT public.get_planning_setup(%L)', v_rel)),
    'planning:not_found');
  PERFORM pg_temp.want('T6 stranger complete',
    pg_temp.err(format('SELECT public.complete_planning_setup(%L, %L, NULL, %L)', v_rel, '{}', 'GHS')), 'planning:not_found');
  PERFORM pg_temp.want('T6 stranger skip', pg_temp.err(format('SELECT public.skip_planning_setup(%L)', v_rel)),
    'planning:not_found');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('T6 signed out', pg_temp.err(format('SELECT public.get_planning_setup(%L)', v_rel)),
    'planning:unauthenticated');
  -- A paused couple (not active) is refused like every Planning RPC.
  UPDATE public.relationships SET status = 'paused' WHERE id = v_rel;
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM pg_temp.want('T6 inactive complete',
    pg_temp.err(format('SELECT public.complete_planning_setup(%L, %L, NULL, %L)', v_rel, '{}', 'GHS')), 'planning:inactive');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('T6 nothing written for a stranger or a paused couple',
    (SELECT count(*) FROM public.planning_setups WHERE relationship_id = v_rel)::text, '0');
END $$;

-- ---------------------------------------------------------------------------
-- T7 the row goes with the relationship (FK cascade), and the by_user
-- reference is cleared when the account goes.
DO $$
DECLARE v_rel uuid; v_rel2 uuid;
BEGIN
  v_rel := pg_temp.couple('t7');
  PERFORM pg_temp.as_user(pg_temp.a(v_rel));
  PERFORM public.skip_planning_setup(v_rel);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('T7 relationship_id cascades',
    (SELECT confdeltype::text FROM pg_constraint WHERE conrelid = 'public.planning_setups'::regclass
     AND contype = 'f' AND confrelid = 'public.relationships'::regclass), 'c');
  PERFORM pg_temp.want('T7 by_user set null',
    (SELECT confdeltype::text FROM pg_constraint WHERE conrelid = 'public.planning_setups'::regclass
     AND contype = 'f' AND confrelid = 'auth.users'::regclass), 'n');
  PERFORM pg_temp.want('T7 state check',
    (pg_temp.err(format('INSERT INTO public.planning_setups (relationship_id, state) VALUES (%L, %L)',
                        pg_temp.couple('t7b'), 'maybe')) LIKE '%check%')::text, 'true');
END $$;

-- ---------------------------------------------------------------------------
-- T8 grants: three RPCs for authenticated only; helpers and the table
-- server-only; RLS on.
DO $$
DECLARE v_fn text;
BEGIN
  FOREACH v_fn IN ARRAY ARRAY['public.get_planning_setup(uuid)', 'public.skip_planning_setup(uuid)',
                              'public.complete_planning_setup(uuid,jsonb,text[],text)'] LOOP
    PERFORM pg_temp.want('T8 authenticated may run ' || v_fn,
      has_function_privilege('authenticated', v_fn, 'EXECUTE')::text, 'true');
    PERFORM pg_temp.want('T8 anon may not run ' || v_fn,
      has_function_privilege('anon', v_fn, 'EXECUTE')::text, 'false');
    PERFORM pg_temp.want('T8 PUBLIC may not run ' || v_fn,
      (SELECT bool_or(a.grantee = 0) FROM pg_proc p, aclexplode(p.proacl) a
       WHERE p.oid = v_fn::regprocedure)::text, 'false');
  END LOOP;
  FOREACH v_fn IN ARRAY ARRAY['public.planning_setup_category(uuid,text)', 'public.planning_setup_state(uuid,uuid)',
                              'public.planning_setup_plan(uuid,text,text,text)'] LOOP
    PERFORM pg_temp.want('T8 helper server-only ' || v_fn,
      (has_function_privilege('authenticated', v_fn, 'EXECUTE') OR has_function_privilege('anon', v_fn, 'EXECUTE'))::text,
      'false');
  END LOOP;
  PERFORM pg_temp.want('T8 no table grants',
    (has_table_privilege('authenticated', 'public.planning_setups', 'SELECT')
     OR has_table_privilege('authenticated', 'public.planning_setups', 'INSERT')
     OR has_table_privilege('authenticated', 'public.planning_setups', 'UPDATE')
     OR has_table_privilege('authenticated', 'public.planning_setups', 'DELETE')
     OR has_table_privilege('anon', 'public.planning_setups', 'SELECT'))::text, 'false');
  PERFORM pg_temp.want('T8 RLS on',
    (SELECT relrowsecurity FROM pg_class WHERE oid = 'public.planning_setups'::regclass)::text, 'true');
END $$;

-- A real call as anon is refused by the grant, before the function runs.
SET LOCAL ROLE anon;
DO $$
BEGIN
  PERFORM public.get_planning_setup('c0f30000-0000-0000-0000-000000000000'::uuid);
  RAISE EXCEPTION 'CONTRACT VIOLATED: T8 anon executed get_planning_setup';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END $$;
RESET ROLE;
-- And authenticated can't read the table directly.
SET LOCAL ROLE authenticated;
DO $$
BEGIN
  PERFORM 1 FROM public.planning_setups;
  RAISE EXCEPTION 'CONTRACT VIOLATED: T8 authenticated read planning_setups';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END $$;
RESET ROLE;

DO $$ BEGIN RAISE NOTICE 'planning_setup_contracts: PASS'; END $$;
ROLLBACK;
