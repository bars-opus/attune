-- Journal orphaned photo contracts (plan 2026-12-05-journal-offline-search, Task 3). Every check RAISEs on violation.
BEGIN;
INSERT INTO auth.users (id) VALUES ('8a600000-0000-0000-0000-0000000000a1') ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name) VALUES
  ('8a600000-0000-0000-0000-0000000000a1', '+233350000031', 'Ama') ON CONFLICT (id) DO NOTHING;
CREATE FUNCTION pg_temp.as_user(p uuid) RETURNS void LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true) $$;
CREATE FUNCTION pg_temp.queued(p_name text) RETURNS boolean LANGUAGE sql AS $$
  SELECT EXISTS (SELECT 1 FROM public.media_deletion_queue WHERE bucket_id = 'journal-media' AND object_name = p_name) $$;

DO $$
DECLARE
  a uuid := '8a600000-0000-0000-0000-0000000000a1';
  d jsonb; e uuid; e2 uuid; kept text; orphan text; fresh text; left_behind text; n int;
BEGIN
  PERFORM pg_temp.as_user(a);
  d := public.create_journal_entry_v2(NULL); e := (d->'entry'->>'id')::uuid;
  d := public.create_journal_entry_v2(NULL); e2 := (d->'entry'->>'id')::uuid;
  kept := a || '/' || e || '/kept.jpg';
  orphan := a || '/' || e || '/orphan.jpg';
  fresh := a || '/' || e || '/fresh.jpg';
  left_behind := a || '/' || e2 || '/left.jpg';
  PERFORM public.insert_journal_block(e, NULL, 'photo', jsonb_build_object('path', kept));
  INSERT INTO storage.objects (bucket_id, name, created_at) VALUES
    ('journal-media', kept, now() - interval '3 days'),
    ('journal-media', orphan, now() - interval '25 hours'),
    ('journal-media', fresh, now() - interval '1 hour'),
    ('journal-media', left_behind, now() - interval '1 hour');

  n := public.journal_sweep_orphan_media();
  IF n <> 1 OR NOT pg_temp.queued(orphan) OR pg_temp.queued(kept) OR pg_temp.queued(fresh) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: sweep queued % (orphan %, kept %, fresh %)', n, pg_temp.queued(orphan), pg_temp.queued(kept), pg_temp.queued(fresh); END IF;
  n := public.journal_sweep_orphan_media();
  IF (SELECT count(*) FROM public.media_deletion_queue WHERE bucket_id = 'journal-media' AND object_name = orphan) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a second sweep queued twice'; END IF;

  -- Purging an entry queues its whole folder (an upload with no block too).
  PERFORM public.purge_journal_entry(e2);
  IF NOT pg_temp.queued(left_behind) THEN RAISE EXCEPTION 'CONTRACT VIOLATED: purge left an unblocked photo'; END IF;

  -- Account deletion: the cascade queues what is left.
  DELETE FROM public.users WHERE id = a;
  IF NOT pg_temp.queued(fresh) OR NOT pg_temp.queued(kept) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: account deletion left photos (fresh %, kept %)', pg_temp.queued(fresh), pg_temp.queued(kept); END IF;

  IF has_function_privilege('authenticated', 'public.journal_sweep_orphan_media()', 'execute')
     OR has_function_privilege('authenticated', 'public.journal_entry_queue_media()', 'execute')
     OR has_function_privilege('anon', 'public.journal_sweep_orphan_media()', 'execute') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: sweep grants'; END IF;
  IF NOT EXISTS (SELECT 1 FROM cron.job WHERE jobname = 'journal-orphan-media-sweep') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: no sweep job'; END IF;
END $$;
ROLLBACK;
