-- Journal search contracts (plan 2026-12-05-journal-offline-search, Task 2). Every check RAISEs on violation.
BEGIN;
INSERT INTO auth.users (id) VALUES ('8a500000-0000-0000-0000-0000000000a1'), ('8a500000-0000-0000-0000-0000000000b2') ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name) VALUES
  ('8a500000-0000-0000-0000-0000000000a1', '+233350000021', 'Ama'),
  ('8a500000-0000-0000-0000-0000000000b2', '+233350000022', 'Kofi') ON CONFLICT (id) DO NOTHING;
CREATE FUNCTION pg_temp.as_user(p uuid) RETURNS void LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true) $$;
-- An entry of the caller with [title] and [text], written [ago] back.
CREATE FUNCTION pg_temp.entry(p_title text, p_text text, p_ago interval) RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE d jsonb; e uuid;
BEGIN
  d := public.create_journal_entry_v2(NULL, gen_random_uuid(), gen_random_uuid(), now() - p_ago);
  e := (d->'entry'->>'id')::uuid;
  PERFORM public.save_journal_text((d->'blocks'->0->>'id')::uuid, 1, jsonb_build_array(jsonb_build_object('insert', p_text || E'\n')));
  IF p_title IS NOT NULL THEN PERFORM public.rename_journal_entry(e, p_title); END IF;
  RETURN e;
END $$;
CREATE FUNCTION pg_temp.ids(r jsonb) RETURNS text[] LANGUAGE sql AS $$
  SELECT coalesce(array_agg(x->>'id'), '{}') FROM jsonb_array_elements(r->'results') x $$;

DO $$
DECLARE
  a uuid := '8a500000-0000-0000-0000-0000000000a1';
  k uuid := '8a500000-0000-0000-0000-0000000000b2';
  walk uuid; pct uuid; five uuid; ab uuid; axb uuid; slash uuid; titled uuid; deep uuid; gone uuid;
  r jsonb; v_ex text; i int; v_at timestamptz;
BEGIN
  PERFORM pg_temp.as_user(a);
  walk := pg_temp.entry(NULL, 'Morning WALKS by the sea', '1 hour');
  pct := pg_temp.entry(NULL, 'Got 50% off shoes', '2 hours');
  five := pg_temp.entry(NULL, 'Paid 500 off rent', '3 hours');
  ab := pg_temp.entry(NULL, 'the a_b test', '4 hours');
  axb := pg_temp.entry(NULL, 'the axb test', '5 hours');
  slash := pg_temp.entry(NULL, 'path c:\temp here', '6 hours');
  titled := pg_temp.entry('Quiet lighthouse', 'Nothing about it in the text', '7 hours');
  deep := pg_temp.entry(NULL, repeat('filler words here ', 60) || 'the hidden needle sits here ' || repeat('more words after ', 60), '8 hours');
  gone := pg_temp.entry(NULL, 'walk that was deleted', '9 hours');
  PERFORM public.delete_journal_entry(gone);

  -- substring_and_case
  r := public.search_journal_entries('walk');
  IF NOT (walk::text = ANY (pg_temp.ids(r))) THEN RAISE EXCEPTION 'CONTRACT VIOLATED: walk not found %', r; END IF;
  IF gone::text = ANY (pg_temp.ids(r)) THEN RAISE EXCEPTION 'CONTRACT VIOLATED: a deleted entry was found'; END IF;
  IF r->'results'->0->>'excerpt' NOT LIKE '%WALKS%' OR r->'results'->0->>'snippet' IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: hit shape %', r->'results'->0; END IF;

  -- escapes
  r := public.search_journal_entries('50%');
  IF pg_temp.ids(r) <> ARRAY[pct::text] THEN RAISE EXCEPTION 'CONTRACT VIOLATED: 50%% matched %', pg_temp.ids(r); END IF;
  r := public.search_journal_entries('a_b');
  IF pg_temp.ids(r) <> ARRAY[ab::text] THEN RAISE EXCEPTION 'CONTRACT VIOLATED: a_b matched %', pg_temp.ids(r); END IF;
  r := public.search_journal_entries('c:\temp');
  IF pg_temp.ids(r) <> ARRAY[slash::text] THEN RAISE EXCEPTION 'CONTRACT VIOLATED: backslash matched %', pg_temp.ids(r); END IF;

  -- a title-only match: excerpt from the start of the text
  r := public.search_journal_entries('lighthouse');
  IF pg_temp.ids(r) <> ARRAY[titled::text] OR r->'results'->0->>'excerpt' <> 'Nothing about it in the text' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: title match %', r; END IF;

  -- excerpt_window
  r := public.search_journal_entries('NEEDLE');
  v_ex := r->'results'->0->>'excerpt';
  IF char_length(v_ex) > 123 OR v_ex NOT LIKE '…%' OR v_ex NOT LIKE '%…' OR v_ex NOT LIKE '%needle%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: excerpt % (%)', v_ex, char_length(v_ex); END IF;

  -- empty query
  r := public.search_journal_entries('   ');
  IF jsonb_array_length(r->'results') <> 0 OR (r->>'has_more')::boolean THEN RAISE EXCEPTION 'CONTRACT VIOLATED: empty %', r; END IF;

  -- paging (25 matches)
  FOR i IN 1..25 LOOP PERFORM pg_temp.entry(NULL, 'pagekey ' || i, (i || ' days')::interval); END LOOP;
  r := public.search_journal_entries('pagekey', NULL, 20);
  IF jsonb_array_length(r->'results') <> 20 OR NOT (r->>'has_more')::boolean THEN RAISE EXCEPTION 'CONTRACT VIOLATED: page 1 %', jsonb_array_length(r->'results'); END IF;
  v_at := (r->'results'->19->>'created_at')::timestamptz;
  r := public.search_journal_entries('pagekey', v_at, 20);
  IF jsonb_array_length(r->'results') <> 5 OR (r->>'has_more')::boolean THEN RAISE EXCEPTION 'CONTRACT VIOLATED: page 2 %', jsonb_array_length(r->'results'); END IF;

  -- owner_only
  PERFORM pg_temp.as_user(k);
  r := public.search_journal_entries('walk');
  IF jsonb_array_length(r->'results') <> 0 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: Kofi found Ama''s entry'; END IF;

  IF has_function_privilege('anon', 'public.search_journal_entries(text,timestamptz,integer)', 'execute')
     OR NOT has_function_privilege('authenticated', 'public.search_journal_entries(text,timestamptz,integer)', 'execute') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: search grants'; END IF;
END $$;
ROLLBACK;
