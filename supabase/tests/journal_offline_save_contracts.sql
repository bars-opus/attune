-- Journal offline-safe saving contracts (plan 2026-12-05-journal-offline-search, Task 1).
-- Every check RAISEs on violation.
BEGIN;
INSERT INTO auth.users (id) VALUES ('8a300000-0000-0000-0000-0000000000a1'), ('8a300000-0000-0000-0000-0000000000b2') ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name) VALUES
  ('8a300000-0000-0000-0000-0000000000a1', '+233350000011', 'Ama'),
  ('8a300000-0000-0000-0000-0000000000b2', '+233350000012', 'Kofi') ON CONFLICT (id) DO NOTHING;
CREATE FUNCTION pg_temp.as_user(p uuid) RETURNS void LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true) $$;
CREATE FUNCTION pg_temp.expect_fail(p_sql text, p_code text) RETURNS void LANGUAGE plpgsql AS $$
DECLARE v_ok boolean := false;
BEGIN
  BEGIN
    EXECUTE p_sql;
  EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE '%' || p_code || '%' THEN v_ok := true;
    ELSE RAISE EXCEPTION 'CONTRACT VIOLATED: % raised "%" (wanted %)', p_sql, SQLERRM, p_code; END IF;
  END;
  IF NOT v_ok THEN RAISE EXCEPTION 'CONTRACT VIOLATED: % did not fail with %', p_sql, p_code; END IF;
END $$;

DO $$
DECLARE
  a uuid := '8a300000-0000-0000-0000-0000000000a1';
  k uuid := '8a300000-0000-0000-0000-0000000000b2';
  e uuid := '8a400000-0000-0000-0000-000000000001';
  b uuid := '8a400000-0000-0000-0000-000000000002';
  e2 uuid := '8a400000-0000-0000-0000-000000000003';
  b2 uuid := '8a400000-0000-0000-0000-000000000004';
  mid uuid := '8a400000-0000-0000-0000-000000000005';
  aft uuid := '8a400000-0000-0000-0000-000000000006';
  d jsonb; r jsonb; n int; v_at timestamptz; v_content text;
BEGIN
  PERFORM pg_temp.as_user(a);

  -- create_is_idempotent
  d := public.create_journal_entry_v2('Prompt', e, b, now() - interval '3 hours');
  r := public.create_journal_entry_v2('Prompt', e, b, now() - interval '3 hours');
  IF (SELECT count(*) FROM public.reflection_journal_entries WHERE id = e) <> 1
     OR (SELECT count(*) FROM public.reflection_journal_blocks WHERE entry_id = e) <> 1
     OR d->'entry'->>'id' <> e::text OR d->'blocks'->0->>'id' <> b::text OR r->'blocks'->0->>'id' <> b::text THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: create twice made % / %', d, r; END IF;
  SELECT created_at INTO v_at FROM public.reflection_journal_entries WHERE id = e;
  IF abs(extract(epoch FROM (v_at - (now() - interval '3 hours')))) > 5 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: written-at time not kept: %', v_at; END IF;
  IF (d->'entry'->>'title_version')::int <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: entry has no title_version: %', d->'entry'; END IF;
  d := public.create_journal_entry_v2(NULL, e2, b2, now() - interval '60 days');
  SELECT created_at INTO v_at FROM public.reflection_journal_entries WHERE id = e2;
  IF v_at < now() - interval '30 days' - interval '5 seconds' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: 60-day-old time not clamped: %', v_at; END IF;
  DELETE FROM public.reflection_journal_entries WHERE id = e2;
  d := public.create_journal_entry_v2(NULL, e2, b2, now() + interval '2 days');
  SELECT created_at INTO v_at FROM public.reflection_journal_entries WHERE id = e2;
  IF v_at > now() + interval '1 second' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: future time not clamped: %', v_at; END IF;
  d := public.create_journal_entry_v2('Positional');
  IF d->'entry'->>'prompt_used' <> 'Positional' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: positional create %', d; END IF;
  -- A block id already used elsewhere is refused.
  PERFORM pg_temp.expect_fail(format('SELECT public.create_journal_entry_v2(NULL, gen_random_uuid(), %L)', b), 'journal:invalid_input');
  -- Someone else's entry id is not theirs to create.
  PERFORM pg_temp.as_user(k);
  PERFORM pg_temp.expect_fail(format('SELECT public.create_journal_entry_v2(NULL, %L, gen_random_uuid())', e), 'journal:not_found');
  PERFORM pg_temp.as_user(a);
  -- A soft-deleted entry is not brought back by a replayed create.
  PERFORM public.delete_journal_entry(e2);
  PERFORM pg_temp.expect_fail(format('SELECT public.create_journal_entry_v2(NULL, %L, %L)', e2, b2), 'journal:not_found');

  -- own_text_is_not_a_conflict
  r := public.save_journal_text(b, 1, '[{"insert":"Walk\n"}]'::jsonb);
  IF r->>'status' <> 'saved' OR (r->'block'->>'version')::int <> 2 THEN RAISE EXCEPTION 'CONTRACT VIOLATED: save %', r; END IF;
  r := public.save_journal_text(b, 1, '[{"insert":"Walk\n"}]'::jsonb);
  IF r->>'status' <> 'saved' OR (r->'block'->>'version')::int <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: own replay was not saved as-is: %', r; END IF;
  r := public.save_journal_text(b, 1, '[{"insert":"Different\n"}]'::jsonb);
  IF r->>'status' <> 'conflict' THEN RAISE EXCEPTION 'CONTRACT VIOLATED: stale different text not a conflict: %', r; END IF;

  -- title_versions
  r := public.save_journal_title(e, 1, 'Mine');
  IF r->>'status' <> 'saved' OR (r->'entry'->>'title_version')::int <> 2 OR r->'entry'->>'title' <> 'Mine' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: title save %', r; END IF;
  r := public.save_journal_title(e, 1, 'Mine');
  IF r->>'status' <> 'saved' OR (r->'entry'->>'title_version')::int <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: own title replay %', r; END IF;
  r := public.save_journal_title(e, 1, 'Other');
  IF r->>'status' <> 'conflict' OR r->'entry'->>'title' <> 'Mine' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: stale title not a conflict %', r; END IF;
  r := public.save_journal_title(e, 2, NULL, true);
  IF r->>'status' <> 'kept' OR r->'entry'->>'title' <> 'Mine' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: auto-title over a title %', r; END IF;
  d := public.create_journal_entry_v2(NULL);
  r := public.save_journal_title((d->'entry'->>'id')::uuid, 7, 'Auto', true);
  IF r->>'status' <> 'saved' OR r->'entry'->>'title' <> 'Auto' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: auto-title on an untitled entry %', r; END IF;
  PERFORM pg_temp.expect_fail(format('SELECT public.save_journal_title(%L, 2, %L)', e, repeat('x', 121)), 'journal:too_long');
  PERFORM public.rename_journal_entry(e, 'Renamed');
  IF (SELECT title_version FROM public.reflection_journal_entries WHERE id = e) <> 3 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: rename did not bump title_version'; END IF;
  PERFORM public.rename_journal_entry(e, 'Renamed');
  IF (SELECT title_version FROM public.reflection_journal_entries WHERE id = e) <> 3 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an unchanged rename bumped title_version'; END IF;

  -- split_is_one_step (block b is at version 2 with "Walk")
  r := public.split_journal_block(b, 2, '[{"insert":"A\n"}]'::jsonb, '[{"insert":"C\n"}]'::jsonb, aft,
                                  'text', '{"delta":[{"insert":"B\n"}]}'::jsonb, mid);
  IF r->>'status' <> 'saved' OR jsonb_array_length(r->'detail'->'blocks') <> 3
     OR r->'detail'->'blocks'->0->>'id' <> b::text OR r->'detail'->'blocks'->1->>'id' <> mid::text
     OR r->'detail'->'blocks'->2->>'id' <> aft::text OR (r->'detail'->'blocks'->0->>'version')::int <> 3 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: split %', r; END IF;
  SELECT content INTO v_content FROM public.reflection_journal_entries WHERE id = e;
  IF v_content <> E'A\n\nB\n\nC' THEN RAISE EXCEPTION 'CONTRACT VIOLATED: split content %', v_content; END IF;
  r := public.split_journal_block(b, 2, '[{"insert":"A\n"}]'::jsonb, '[{"insert":"C\n"}]'::jsonb, aft,
                                  'text', '{"delta":[{"insert":"B\n"}]}'::jsonb, mid);
  IF r->>'status' <> 'saved' OR (SELECT count(*) FROM public.reflection_journal_blocks WHERE entry_id = e) <> 3 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: replayed split %', r; END IF;
  r := public.split_journal_block(b, 1, '[{"insert":"X\n"}]'::jsonb, '[{"insert":"Y\n"}]'::jsonb, gen_random_uuid());
  IF r->>'status' <> 'conflict' OR (SELECT count(*) FROM public.reflection_journal_blocks WHERE entry_id = e) <> 3 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: stale split %', r; END IF;
  PERFORM pg_temp.expect_fail(format($q$SELECT public.split_journal_block(%L, 3, '[{"insert":"A\n"}]'::jsonb, '[{"insert":"D\n"}]'::jsonb, gen_random_uuid(), 'photo', '{"path":"elsewhere/x.jpg"}'::jsonb, gen_random_uuid())$q$, b), 'journal:invalid_input');
  IF (SELECT count(*) FROM public.reflection_journal_blocks WHERE entry_id = e) <> 3 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a refused split changed the entry'; END IF;
  -- An id used by another block is refused.
  PERFORM pg_temp.expect_fail(format($q$SELECT public.split_journal_block(%L, 1, '[{"insert":"A\n"}]'::jsonb, '[{"insert":"D\n"}]'::jsonb, %L)$q$, mid, b2), 'journal:invalid_input');
  -- 50 parts is the limit.
  FOR n IN 1..47 LOOP
    PERFORM public.insert_journal_block(e, NULL, 'text', '{"delta":[{"insert":"more\n"}]}'::jsonb);
  END LOOP;
  PERFORM pg_temp.expect_fail(format($q$SELECT public.split_journal_block(%L, 3, '[{"insert":"A\n"}]'::jsonb, '[{"insert":"D\n"}]'::jsonb, gen_random_uuid())$q$, b), 'journal:limit');

  PERFORM pg_temp.as_user(k);
  PERFORM pg_temp.expect_fail(format($q$SELECT public.split_journal_block(%L, 3, '[{"insert":"A\n"}]'::jsonb, '[{"insert":"D\n"}]'::jsonb, gen_random_uuid())$q$, b), 'journal:not_found');
  PERFORM pg_temp.expect_fail(format('SELECT public.save_journal_title(%L, 3, %L)', e, 'x'), 'journal:not_found');
END $$;

-- legacy_revoked + grants
DO $$
BEGIN
  IF has_function_privilege('authenticated', 'public.create_journal_entry(text,text)', 'execute')
     OR has_function_privilege('authenticated', 'public.update_journal_entry(uuid,text)', 'execute') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: legacy journal RPCs still granted'; END IF;
  IF has_function_privilege('anon', 'public.save_journal_title(uuid,integer,text,boolean)', 'execute')
     OR has_function_privilege('anon', 'public.split_journal_block(uuid,integer,jsonb,jsonb,uuid,text,jsonb,uuid)', 'execute')
     OR has_function_privilege('anon', 'public.create_journal_entry_v2(text,uuid,uuid,timestamptz)', 'execute') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: anon can call the new journal RPCs'; END IF;
  IF NOT has_function_privilege('authenticated', 'public.save_journal_title(uuid,integer,text,boolean)', 'execute')
     OR NOT has_function_privilege('authenticated', 'public.split_journal_block(uuid,integer,jsonb,jsonb,uuid,text,jsonb,uuid)', 'execute')
     OR NOT has_function_privilege('authenticated', 'public.create_journal_entry_v2(text,uuid,uuid,timestamptz)', 'execute')
     OR NOT has_function_privilege('authenticated', 'public.save_journal_text(uuid,integer,jsonb)', 'execute')
     OR NOT has_function_privilege('authenticated', 'public.rename_journal_entry(uuid,text)', 'execute') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: authenticated lost a journal RPC'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.feature_flags WHERE key = 'journal_offline_search' AND enabled) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: journal_offline_search flag missing or off'; END IF;
END $$;
ROLLBACK;
