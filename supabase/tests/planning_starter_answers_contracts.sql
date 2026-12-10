-- One question when a plan starts from a template (20261214101100, owner
-- 2026-12-06): create_planning_entry takes the answer and fills the new plan
-- in the same call. Run on attune_spec3a.
BEGIN;
INSERT INTO auth.users (id) VALUES ('7c6a0000-0000-0000-0000-0000000000a1'), ('7c6a0000-0000-0000-0000-0000000000b2')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name) VALUES
  ('7c6a0000-0000-0000-0000-0000000000a1', '+233279991001', 'Ama'),
  ('7c6a0000-0000-0000-0000-0000000000b2', '+233279991002', 'Kofi')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships (id, user_a, user_b, status, started_at, created_at) VALUES
  ('7c6b0000-0000-0000-0000-000000000001', '7c6a0000-0000-0000-0000-0000000000a1',
   '7c6a0000-0000-0000-0000-0000000000b2', 'active', now(), now())
ON CONFLICT (id) DO NOTHING;

CREATE FUNCTION pg_temp.cat(p_seed text) RETURNS uuid LANGUAGE sql AS $$
  SELECT id FROM public.planning_categories
  WHERE relationship_id = '7c6b0000-0000-0000-0000-000000000001' AND deleted_at IS NULL
    AND coalesce(seed_key, gallery_key) = p_seed
  ORDER BY seed_key NULLS LAST LIMIT 1 $$;
CREATE FUNCTION pg_temp.blk(p_entry uuid, p_type text) RETURNS public.planning_blocks LANGUAGE sql AS $$
  SELECT * FROM public.planning_blocks
  WHERE entry_id = p_entry AND block_type = p_type AND deleted_at IS NULL
  ORDER BY sort_key, id LIMIT 1 $$;
CREATE FUNCTION pg_temp.as_ama() RETURNS void LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims', json_build_object('sub', '7c6a0000-0000-0000-0000-0000000000a1',
                    'role', 'authenticated')::text, true) $$;

-- Goals, saving money: the goal holds money with its target; the target
-- date is three months out, so the countdown counts; three starter steps.
DO $$
DECLARE
  v_e  uuid := '7c6d0000-0000-0000-0000-000000000001';
  v_p  public.planning_blocks;
  v_d  public.planning_blocks;
  v_n  int;
  v_today date;
BEGIN
  PERFORM pg_temp.as_ama();
  PERFORM public.planning_v2_ensure_starters('7c6b0000-0000-0000-0000-000000000001');
  v_today := public.planning_v2_local_today('7c6a0000-0000-0000-0000-0000000000a1');
  PERFORM public.create_planning_entry(v_e, pg_temp.cat('goals'), 'New sofa', true, 'GHS',
                                       '{"kind":"money","target":50000}');
  v_p := pg_temp.blk(v_e, 'progress');
  IF v_p.payload ->> 'mode' <> 'numeric' OR v_p.payload ->> 'unit' <> 'money'
     OR v_p.target_minor IS DISTINCT FROM 50000 OR v_p.target_currency IS DISTINCT FROM 'GHS'
     OR v_p.payload ? 'checklist_block_id' OR v_p.payload ? 'date_block_id' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: money goal not set: % % %', v_p.payload, v_p.target_minor, v_p.target_currency;
  END IF;
  -- No Date block (20261214101300): the countdown holds the date, and the
  -- goal's pace runs to it.
  IF EXISTS (SELECT 1 FROM public.planning_blocks WHERE entry_id = v_e AND block_type = 'date' AND deleted_at IS NULL) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the goal still has a Date block';
  END IF;
  v_d := pg_temp.blk(v_e, 'countdown');
  IF v_d.date_start IS DISTINCT FROM (v_today + interval '3 months')::date OR v_d.payload ? 'date_block_id' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: target date not three months out: % %', v_d.date_start, v_d.payload;
  END IF;
  IF public.planning_v2_countdown_target(v_d) IS DISTINCT FROM v_d.date_start THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the countdown does not count to the target date';
  END IF;
  IF (public.planning_v2_progress_pace(pg_temp.blk(v_e, 'progress')) ->> 'target_date')::date IS DISTINCT FROM v_d.date_start THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the pace does not run to the countdown date: %',
      public.planning_v2_progress_pace(pg_temp.blk(v_e, 'progress'));
  END IF;
  SELECT count(*) INTO v_n FROM public.planning_block_items
  WHERE block_id = (pg_temp.blk(v_e, 'checklist')).id AND deleted_at IS NULL;
  IF v_n <> 3 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: % starter steps for money, not 3', v_n; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.planning_block_items
                 WHERE block_id = (pg_temp.blk(v_e, 'checklist')).id AND text = 'Agree on the amount') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: money starter steps missing';
  END IF;

  -- Review focus 4: the fill-in adds no activity line of its own: the same
  -- lines as a plan copied with no answer.
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000009', pg_temp.cat('goals'), 'Plain', true, 'GHS');
  IF (SELECT jsonb_agg(x ORDER BY x) FROM (
        SELECT e.kind || ':' || coalesce(b.block_type, 'item') AS x FROM public.planning_activity_events e
        LEFT JOIN public.planning_blocks b ON b.id = e.subject_id WHERE e.entry_id = v_e) q)
     IS DISTINCT FROM
     (SELECT jsonb_agg(x ORDER BY x) FROM (
        SELECT e.kind || ':' || coalesce(b.block_type, 'item') AS x FROM public.planning_activity_events e
        LEFT JOIN public.planning_blocks b ON b.id = e.subject_id
        WHERE e.entry_id = '7c6d0000-0000-0000-0000-000000000009') q) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the fill-in recorded activity: %',
      (SELECT jsonb_agg(kind) FROM public.planning_activity_events WHERE entry_id = v_e);
  END IF;

  -- Review focus 2: a retried create (same id, same title) fills nothing twice.
  PERFORM public.create_planning_entry(v_e, pg_temp.cat('goals'), 'New sofa', true, 'GHS',
                                       '{"kind":"money","target":50000}');
  SELECT count(*) INTO v_n FROM public.planning_block_items
  WHERE block_id = (pg_temp.blk(v_e, 'checklist')).id AND deleted_at IS NULL;
  IF v_n <> 3 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: a retry filled the plan twice (% steps)', v_n; END IF;
END $$;

-- Goals, a habit: times a week; no target date (owner 2026-12-06).
-- Reaching a number and finishing steps.
DO $$
DECLARE
  v_p public.planning_blocks;
  v_today date := public.planning_v2_local_today('7c6a0000-0000-0000-0000-0000000000a1');
BEGIN
  PERFORM pg_temp.as_ama();
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000002', pg_temp.cat('goals'), 'Walk', true, 'GHS',
                                       '{"kind":"habit","target":4}');
  v_p := pg_temp.blk('7c6d0000-0000-0000-0000-000000000002', 'progress');
  IF v_p.payload ->> 'mode' <> 'habit' OR v_p.target_minor IS DISTINCT FROM 4 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: habit goal not set: % %', v_p.payload, v_p.target_minor;
  END IF;
  IF (pg_temp.blk('7c6d0000-0000-0000-0000-000000000002', 'countdown')).date_start IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a habit got a target date';
  END IF;

  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000003', pg_temp.cat('goals'), 'Read', true, 'GHS',
                                       '{"kind":"count","target":12}');
  v_p := pg_temp.blk('7c6d0000-0000-0000-0000-000000000003', 'progress');
  IF v_p.payload ->> 'mode' <> 'numeric' OR v_p.payload ->> 'unit' <> 'count' OR v_p.target_minor IS DISTINCT FROM 12
     OR v_p.target_currency IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: count goal not set: % % %', v_p.payload, v_p.target_minor, v_p.target_currency;
  END IF;

  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000004', pg_temp.cat('goals'), 'Paint', true, 'GHS',
                                       '{"kind":"steps","target":null}');
  v_p := pg_temp.blk('7c6d0000-0000-0000-0000-000000000004', 'progress');
  IF v_p.payload ->> 'mode' <> 'checklist' OR v_p.target_minor IS NOT NULL
     OR (pg_temp.blk('7c6d0000-0000-0000-0000-000000000004', 'countdown')).date_start IS DISTINCT FROM (v_today + interval '3 months')::date THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: steps goal not set: %', v_p.payload;
  END IF;

  -- A money goal with no amount yet: the kind and date, no target.
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000005', pg_temp.cat('goals'), 'Car', true, 'GHS',
                                       '{"kind":"money","target":null}');
  v_p := pg_temp.blk('7c6d0000-0000-0000-0000-000000000005', 'progress');
  IF v_p.payload ->> 'unit' <> 'money' OR v_p.target_minor IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: money goal without an amount: % %', v_p.payload, v_p.target_minor;
  END IF;
END $$;

-- Goals with a target date and how far along they are (20261214101200):
-- the date they picked; "so far" is the goal's first contribution.
DO $$
DECLARE v_p public.planning_blocks; v_item public.planning_block_items;
BEGIN
  PERFORM pg_temp.as_ama();
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000041', pg_temp.cat('goals'), 'Car', true, 'GHS',
    '{"kind":"money","target":500000,"current":120000,"date":"2027-06-30"}');
  v_p := pg_temp.blk('7c6d0000-0000-0000-0000-000000000041', 'progress');
  IF (pg_temp.blk('7c6d0000-0000-0000-0000-000000000041', 'countdown')).date_start IS DISTINCT FROM '2027-06-30'::date THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the picked target date not set';
  END IF;
  IF (public.planning_v2_block_computed(v_p) ->> 'current')::bigint IS DISTINCT FROM 120000 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: saved so far not counted: %', public.planning_v2_block_computed(v_p);
  END IF;
  SELECT * INTO v_item FROM public.planning_block_items WHERE block_id = v_p.id AND deleted_at IS NULL;
  IF v_item.text IS DISTINCT FROM 'Already saved' OR v_item.amount_minor IS DISTINCT FROM 120000 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the first contribution is wrong: % %', v_item.text, v_item.amount_minor;
  END IF;

  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000042', pg_temp.cat('goals'), 'Books', true, 'GHS',
    '{"kind":"count","target":24,"current":3,"date":null}');
  v_p := pg_temp.blk('7c6d0000-0000-0000-0000-000000000042', 'progress');
  IF NOT EXISTS (SELECT 1 FROM public.planning_block_items WHERE block_id = v_p.id AND text = 'Done so far' AND amount_minor = 3)
     OR (pg_temp.blk('7c6d0000-0000-0000-0000-000000000042', 'countdown')).date_start IS DISTINCT FROM
        (public.planning_v2_local_today('7c6a0000-0000-0000-0000-0000000000a1') + interval '3 months')::date THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: count so far / default date';
  END IF;

  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000043', pg_temp.cat('goals'), 'Kitchen', true, 'GHS',
    '{"kind":"steps","target":null,"date":"2027-02-01"}');
  IF (pg_temp.blk('7c6d0000-0000-0000-0000-000000000043', 'countdown')).date_start IS DISTINCT FROM '2027-02-01'::date THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: steps target date not set';
  END IF;
END $$;

-- Refused: a habit with a date, so far on steps, zero so far, a day that
-- doesn't exist, a date past the window.
DO $$
DECLARE v_case text; v_n int := 0;
BEGIN
  PERFORM pg_temp.as_ama();
  FOREACH v_case IN ARRAY ARRAY[
      '{"kind":"habit","target":3,"date":"2027-02-01"}',
      '{"kind":"steps","target":null,"current":2}',
      '{"kind":"money","target":100,"current":0}',
      '{"kind":"money","target":100,"date":"2027-02-30"}',
      '{"kind":"money","target":100,"date":"2050-01-01"}',
      '{"kind":"money","target":100,"date":20270101}'] LOOP
    v_n := v_n + 1;
    BEGIN
      PERFORM public.create_planning_entry(('7c6d0000-0000-0000-0000-0000000002' || lpad(v_n::text, 2, '0'))::uuid,
        pg_temp.cat('goals'), 'Bad', true, 'GHS', v_case::jsonb);
      RAISE EXCEPTION 'CONTRACT VIOLATED: accepted %', v_case;
    EXCEPTION WHEN others THEN
      IF SQLERRM LIKE 'CONTRACT VIOLATED%' THEN RAISE; END IF;
      IF SQLERRM <> 'planning:invalid_input' THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED: % failed with %', v_case, SQLERRM;
      END IF;
    END;
  END LOOP;
END $$;

-- Trips: known dates become the plan's Dates, as Lock it in makes them, and
-- the countdown counts to them (owner 2026-12-10: so the calendar and the
-- itinerary's days show them too); no poll left to pick them.
-- Diet: times a week. Groceries / Wishlist / Home & bills: the budget.
DO $$
DECLARE v_c public.planning_blocks; v_d public.planning_blocks;
BEGIN
  PERFORM pg_temp.as_ama();
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000011', pg_temp.cat('trips'), 'Lisbon', true, 'EUR',
                                       '{"start":"2027-03-01","end":"2027-03-08"}');
  v_d := pg_temp.blk('7c6d0000-0000-0000-0000-000000000011', 'date');
  IF v_d.date_start IS DISTINCT FROM '2027-03-01'::date OR v_d.date_end IS DISTINCT FROM '2027-03-08'::date THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: trip dates are not a Date block: % %', v_d.date_start, v_d.date_end;
  END IF;
  v_c := pg_temp.blk('7c6d0000-0000-0000-0000-000000000011', 'countdown');
  IF v_c.payload ->> 'date_block_id' IS DISTINCT FROM v_d.id::text OR v_c.date_start IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the countdown does not count to the Dates: %', v_c.payload;
  END IF;
  IF public.planning_v2_countdown_target(v_c) IS DISTINCT FROM '2027-03-01'::date THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the countdown target is not the trip start';
  END IF;
  IF (pg_temp.blk('7c6d0000-0000-0000-0000-000000000011', 'date_poll')).id IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: dates known, the poll stayed';
  END IF;
  -- Not yet: no answer, the poll stays to pick them together.
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000019', pg_temp.cat('trips'), 'Someday', true, 'EUR');
  IF (pg_temp.blk('7c6d0000-0000-0000-0000-000000000019', 'date_poll')).id IS NULL
     OR (pg_temp.blk('7c6d0000-0000-0000-0000-000000000019', 'date')).id IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: no dates, yet the poll went';
  END IF;
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000012', pg_temp.cat('trips'), 'Accra', true, 'EUR',
                                       '{"start":"2027-04-02","end":null}');
  v_d := pg_temp.blk('7c6d0000-0000-0000-0000-000000000012', 'date');
  IF v_d.date_start IS DISTINCT FROM '2027-04-02'::date OR v_d.date_end IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: one-day trip dates not set';
  END IF;

  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000013', pg_temp.cat('diet'), 'January', true, 'GHS',
                                       '{"per_week":5}');
  IF (pg_temp.blk('7c6d0000-0000-0000-0000-000000000013', 'progress')).target_minor IS DISTINCT FROM 5 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: Cook at home target not set';
  END IF;

  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000014', pg_temp.cat('groceries'), 'Week 1', true, 'GHS',
                                       '{"budget":20000}');
  v_c := pg_temp.blk('7c6d0000-0000-0000-0000-000000000014', 'budget');
  IF v_c.target_minor IS DISTINCT FROM 20000 OR v_c.target_currency IS DISTINCT FROM 'GHS' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: groceries budget not set: % %', v_c.target_minor, v_c.target_currency;
  END IF;
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000015', pg_temp.cat('wishlist'), 'Birthday', true, 'GHS',
                                       '{"budget":30000}');
  IF (pg_temp.blk('7c6d0000-0000-0000-0000-000000000015', 'budget')).target_minor IS DISTINCT FROM 30000 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: gift budget not set';
  END IF;
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000016', pg_temp.cat('home_bills'), 'December', true, 'GHS',
                                       '{"budget":400000}');
  IF (pg_temp.blk('7c6d0000-0000-0000-0000-000000000016', 'budget')).target_minor IS DISTINCT FROM 400000 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: monthly budget not set';
  END IF;

  -- Use template off, or no answers: the plan as it always was.
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000017', pg_temp.cat('groceries'), 'Blank', false, 'GHS',
                                       '{"budget":20000}');
  IF EXISTS (SELECT 1 FROM public.planning_blocks WHERE entry_id = '7c6d0000-0000-0000-0000-000000000017') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: Start blank got blocks';
  END IF;
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000018', pg_temp.cat('groceries'), 'Skip', true, 'GHS');
  IF (pg_temp.blk('7c6d0000-0000-0000-0000-000000000018', 'budget')).target_minor IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: Skip set a budget';
  END IF;
END $$;

-- Review focus 5: a gallery-made Events and Baby ask and fill like a starter
-- (Events asks the kind of day and, optionally, its date: 20261214103000).
DO $$
BEGIN
  PERFORM pg_temp.as_ama();
  PERFORM public.create_planning_category_from_gallery('7c6c0000-0000-0000-0000-000000000001',
    '7c6b0000-0000-0000-0000-000000000001', 'events');
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000021', '7c6c0000-0000-0000-0000-000000000001',
    'Our wedding', true, 'GHS', '{"event_type":"wedding","date":"2027-08-14"}');
  IF (pg_temp.blk('7c6d0000-0000-0000-0000-000000000021', 'date')).date_start IS DISTINCT FROM '2027-08-14'::date THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the wedding day not set';
  END IF;
  IF public.planning_v2_countdown_target(pg_temp.blk('7c6d0000-0000-0000-0000-000000000021', 'countdown'))
     IS DISTINCT FROM '2027-08-14'::date THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the wedding countdown does not follow the day';
  END IF;
  IF (SELECT event_type FROM public.planning_entries WHERE id = '7c6d0000-0000-0000-0000-000000000021')
     IS DISTINCT FROM 'wedding' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the gallery Events plan has no kind';
  END IF;
  -- An Events plan without its kind is refused, gallery-made too.
  BEGIN
    PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000023', '7c6c0000-0000-0000-0000-000000000001',
      'No kind', true, 'GHS', '{"date":"2027-08-14"}');
    RAISE EXCEPTION 'CONTRACT VIOLATED: an Events plan without event_type was made';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM <> 'planning:invalid_input' THEN RAISE; END IF;
  END;

  PERFORM public.create_planning_category_from_gallery('7c6c0000-0000-0000-0000-000000000002',
    '7c6b0000-0000-0000-0000-000000000001', 'baby');
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000022', '7c6c0000-0000-0000-0000-000000000002',
    'Baby', true, 'GHS', '{"date":"2027-05-20"}');
  IF (pg_temp.blk('7c6d0000-0000-0000-0000-000000000022', 'date')).date_start IS DISTINCT FROM '2027-05-20'::date THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the due date not set';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM jsonb_array_elements(
                   public.get_planning_home('7c6b0000-0000-0000-0000-000000000001') -> 'categories') c
                 WHERE c ->> 'template_key' = 'events' AND c ->> 'seed_key' IS NULL)
     OR NOT EXISTS (SELECT 1 FROM jsonb_array_elements(
                   public.get_planning_home('7c6b0000-0000-0000-0000-000000000001') -> 'categories') c
                 WHERE c ->> 'template_key' = 'goals' AND c ->> 'seed_key' = 'goals') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: get_planning_home has no template_key';
  END IF;
END $$;

-- Review focus 1: the couple deleted the template's budget: the plan is made,
-- the answer ignored, nothing re-added.
DO $$
DECLARE v_tpl uuid;
BEGIN
  PERFORM pg_temp.as_ama();
  SELECT id INTO v_tpl FROM public.planning_entries WHERE category_id = pg_temp.cat('home_bills') AND is_template;
  UPDATE public.planning_blocks SET deleted_at = now() WHERE entry_id = v_tpl AND block_type = 'budget';
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000031', pg_temp.cat('home_bills'), 'January', true, 'GHS',
                                       '{"budget":400000}');
  IF NOT EXISTS (SELECT 1 FROM public.planning_entries WHERE id = '7c6d0000-0000-0000-0000-000000000031')
     OR EXISTS (SELECT 1 FROM public.planning_blocks
                WHERE entry_id = '7c6d0000-0000-0000-0000-000000000031' AND block_type = 'budget') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a missing budget block broke the create or came back';
  END IF;
END $$;

-- Review focus 3: answers that don't fit are refused, and nothing is made.
DO $$
DECLARE
  v_case record;
  v_n int := 0;
BEGIN
  PERFORM pg_temp.as_ama();
  FOR v_case IN SELECT * FROM (VALUES
      ('groceries', '{"kind":"money","target":100}'),
      ('goals',     '{"kind":"x","target":null}'),
      ('goals',     '{"kind":"habit","target":9}'),
      ('goals',     '{"kind":"habit","target":null}'),
      ('goals',     '{"kind":"steps","target":5}'),
      ('goals',     '{"kind":"money","target":1.5}'),
      ('goals',     '{"kind":"money"}'),
      ('groceries', '{"budget":0}'),
      ('groceries', '{"budget":1000000000001}'),
      ('groceries', '{"budget":100,"extra":1}'),
      ('trips',     '{"start":"2027-13-40","end":null}'),
      ('trips',     '{"start":"2027-03-08","end":"2027-03-01"}'),
      ('trips',     '{"start":"2050-01-01","end":null}'),
      ('diet',      '{"per_week":0}'),
      ('notes',     '{"budget":100}'),
      ('groceries', '[1]')
    ) AS t(seed, answers) LOOP
    v_n := v_n + 1;
    BEGIN
      PERFORM public.create_planning_entry(('7c6d0000-0000-0000-0000-0000000001' || lpad(v_n::text, 2, '0'))::uuid,
        pg_temp.cat(v_case.seed), 'Bad', true, 'GHS', v_case.answers::jsonb);
      RAISE EXCEPTION 'CONTRACT VIOLATED: accepted % for %', v_case.answers, v_case.seed;
    EXCEPTION WHEN others THEN
      IF SQLERRM LIKE 'CONTRACT VIOLATED%' THEN RAISE; END IF;
      IF SQLERRM <> 'planning:invalid_input' THEN
        RAISE EXCEPTION 'CONTRACT VIOLATED: % for % failed with %', v_case.answers, v_case.seed, SQLERRM;
      END IF;
    END;
    IF EXISTS (SELECT 1 FROM public.planning_entries
               WHERE id = ('7c6d0000-0000-0000-0000-0000000001' || lpad(v_n::text, 2, '0'))::uuid) THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: a refused answer left a plan';
    END IF;
  END LOOP;
END $$;

DO $$
BEGIN
  IF has_function_privilege('authenticated', 'public.planning_v2_apply_starter_answers(uuid,text,jsonb,uuid)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.planning_v2_apply_starter_answers(uuid,text,jsonb,uuid)', 'EXECUTE')
     OR has_function_privilege('authenticated', 'public.planning_v2_check_starter_answers(text,jsonb,uuid)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.planning_v2_check_starter_answers(text,jsonb,uuid)', 'EXECUTE') THEN
    RAISE EXCEPTION 'EXPLOIT: the starter-answer helpers are callable by clients';
  END IF;
  IF NOT has_function_privilege('authenticated', 'public.create_planning_entry(uuid,uuid,text,boolean,text,jsonb)', 'EXECUTE')
     OR has_function_privilege('anon', 'public.create_planning_entry(uuid,uuid,text,boolean,text,jsonb)', 'EXECUTE') THEN
    RAISE EXCEPTION 'EXPLOIT: create_planning_entry grants wrong';
  END IF;
  IF to_regprocedure('public.create_planning_entry(uuid,uuid,text,boolean,text)') IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the old five-argument create_planning_entry is still there';
  END IF;
END $$;
-- Trips: where it's going (101400) lands on the Destination, its title kept;
-- a typed name alone is fine. Refused: no name, a stray key, a bad pin, a
-- place on Next visit.
DO $$
DECLARE v_p public.planning_blocks; v_case text;
BEGIN
  PERFORM pg_temp.as_ama();
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000051', pg_temp.cat('trips'), 'Lisbon', true, 'EUR',
    '{"start":"2027-03-01","end":"2027-03-08","place":{"name":"Lisbon","address":"Lisbon, Portugal","lat":38.72,"lng":-9.14}}');
  v_p := pg_temp.blk('7c6d0000-0000-0000-0000-000000000051', 'place');
  IF v_p.payload IS DISTINCT FROM
     '{"title":"Destination","name":"Lisbon","address":"Lisbon, Portugal","lat":38.72,"lng":-9.14}'::jsonb THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: destination not saved: %', v_p.payload;
  END IF;
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000052', pg_temp.cat('trips'), 'Cape Coast', true, 'EUR',
    '{"start":"2027-05-01","end":null,"place":{"name":"Cape Coast"}}');
  IF (pg_temp.blk('7c6d0000-0000-0000-0000-000000000052', 'place')).payload IS DISTINCT FROM
     '{"title":"Destination","name":"Cape Coast"}'::jsonb THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: typed destination not saved';
  END IF;
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000053', pg_temp.cat('trips'), 'Kumasi', true, 'EUR',
    '{"start":"2027-05-01","end":null,"place":null}');
  IF (pg_temp.blk('7c6d0000-0000-0000-0000-000000000053', 'place')).payload IS DISTINCT FROM '{"title":"Destination"}'::jsonb THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a skipped destination changed the place';
  END IF;

  -- Dates not known yet, the place known: the poll stays, the place is set.
  PERFORM public.create_planning_entry('7c6d0000-0000-0000-0000-000000000054', pg_temp.cat('trips'), 'Zanzibar', true, 'EUR',
    '{"place":{"name":"Zanzibar"}}');
  IF (pg_temp.blk('7c6d0000-0000-0000-0000-000000000054', 'place')).payload IS DISTINCT FROM
     '{"title":"Destination","name":"Zanzibar"}'::jsonb
     OR (pg_temp.blk('7c6d0000-0000-0000-0000-000000000054', 'date_poll')).id IS NULL
     OR (pg_temp.blk('7c6d0000-0000-0000-0000-000000000054', 'countdown')).date_start IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a place without dates';
  END IF;

  FOREACH v_case IN ARRAY ARRAY[
      '{"place":null}',
      '{}',
      '{"end":null,"place":{"name":"A"}}',
      '{"start":"2027-05-01","end":null,"place":{"address":"x"}}',
      '{"start":"2027-05-01","end":null,"place":{"name":""}}',
      '{"start":"2027-05-01","end":null,"place":{"name":"A","title":"B"}}',
      '{"start":"2027-05-01","end":null,"place":{"name":"A","lat":91,"lng":0}}',
      '{"start":"2027-05-01","end":null,"place":"Lisbon"}'] LOOP
    BEGIN
      PERFORM public.planning_v2_check_starter_answers('trips', v_case::jsonb, '7c6a0000-0000-0000-0000-0000000000a1');
      RAISE EXCEPTION 'CONTRACT VIOLATED: accepted %', v_case;
    EXCEPTION WHEN others THEN
      IF SQLERRM LIKE 'CONTRACT VIOLATED%' THEN RAISE; END IF;
      IF SQLERRM <> 'planning:invalid_input' THEN RAISE EXCEPTION 'CONTRACT VIOLATED: % failed with %', v_case, SQLERRM; END IF;
    END;
  END LOOP;
  BEGIN
    PERFORM public.planning_v2_check_starter_answers('next_visit',
      '{"start":"2027-05-01","end":null,"place":{"name":"Accra"}}', '7c6a0000-0000-0000-0000-0000000000a1');
    RAISE EXCEPTION 'CONTRACT VIOLATED: Next visit took a place';
  EXCEPTION WHEN others THEN
    IF SQLERRM LIKE 'CONTRACT VIOLATED%' THEN RAISE; END IF;
  END;
END $$;

ROLLBACK;
