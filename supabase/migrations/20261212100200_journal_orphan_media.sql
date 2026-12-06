-- Personal journal: orphaned private photos are swept (audit I-5; plan
-- docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 3).
-- A photo is uploaded before its block is made; a failed block insert (or a
-- Retry, which uploads to a new path) left the file stored for good.
-- * Deleting an entry (purge, the 10-minute sweep, the account-deletion
--   cascade) queues every file in its folder, block or not.
-- * A daily sweep queues files older than a day that no photo block uses.

BEGIN;

CREATE OR REPLACE FUNCTION public.journal_entry_queue_media()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
BEGIN
  PERFORM public.queue_media_deletion('journal-media', o.name)
     FROM storage.objects o
    WHERE o.bucket_id = 'journal-media'
      AND o.name LIKE OLD.user_id || '/' || OLD.id || '/%';
  RETURN OLD;
END $function$;

DROP TRIGGER IF EXISTS journal_entry_queue_media ON public.reflection_journal_entries;
CREATE TRIGGER journal_entry_queue_media
  BEFORE DELETE ON public.reflection_journal_entries
  FOR EACH ROW EXECUTE FUNCTION public.journal_entry_queue_media();

CREATE OR REPLACE FUNCTION public.journal_sweep_orphan_media()
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE v_n int := 0; r record;
BEGIN
  FOR r IN
    SELECT o.name FROM storage.objects o
     WHERE o.bucket_id = 'journal-media'
       AND o.created_at < now() - interval '24 hours'
       AND NOT EXISTS (SELECT 1 FROM public.reflection_journal_blocks b
                        WHERE b.kind = 'photo' AND b.payload->>'path' = o.name)
       AND NOT EXISTS (SELECT 1 FROM public.media_deletion_queue q
                        WHERE q.bucket_id = 'journal-media' AND q.object_name = o.name)
  LOOP
    PERFORM public.queue_media_deletion('journal-media', r.name);
    v_n := v_n + 1;
  END LOOP;
  RETURN v_n;
END $function$;

DO $$
BEGIN
  PERFORM cron.unschedule(jobid) FROM cron.job WHERE jobname = 'journal-orphan-media-sweep';
END;
$$;
SELECT cron.schedule(
  'journal-orphan-media-sweep',
  '17 3 * * *',
  $$ SELECT public.journal_sweep_orphan_media(); $$
);

COMMIT;
