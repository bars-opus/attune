-- supabase/tests/feedback_screenshots_contracts.sql
-- Write to us -> Something went wrong: one optional screenshot (owner
-- 2026-12-02). Own folder only, 10 uploads a day, on a problem only, never
-- reused, gone with the feedback, after 90 days, or a day after an upload
-- that was never sent. One BEGIN ... ROLLBACK.
-- Run only on attune_spec3a (or a clone of it), after the app_feedback and
-- feedback_screenshots migrations:
--   psql -X -q -v ON_ERROR_STOP=1 -d <db> -f supabase/tests/feedback_screenshots_contracts.sql
BEGIN;

CREATE FUNCTION pg_temp.id(p_n text) RETURNS uuid LANGUAGE sql AS $$
  SELECT ('5fc00000-0000-0000-0000-0000000000' || p_n)::uuid;
$$;
CREATE FUNCTION pg_temp.shot(p_user uuid, p_n text) RETURNS text LANGUAGE sql AS $$
  SELECT p_user::text || '/00000000-0000-0000-0000-0000000000' || p_n || '.jpg';
$$;

INSERT INTO auth.users (id, phone, phone_confirmed_at)
VALUES (pg_temp.id('01'), '15558499911', now()), (pg_temp.id('02'), '15558499912', now());

CREATE FUNCTION pg_temp.as_user(p_user uuid) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM set_config('request.jwt.claims', json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
  PERFORM set_config('request.jwt.claim.sub', coalesce(p_user::text, ''), true);
END $$;

-- [p_user] sends a problem (or [p_kind]) with [p_path]: NULL, or the refusal.
CREATE FUNCTION pg_temp.send(p_user uuid, p_path text, p_kind text DEFAULT 'problem') RETURNS text LANGUAGE plpgsql AS $$
DECLARE
  v text;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  EXECUTE 'SET LOCAL ROLE authenticated';
  BEGIN
    PERFORM public.send_app_feedback(p_kind => p_kind, p_details => 'It froze', p_screenshot_path => p_path);
  EXCEPTION WHEN OTHERS THEN
    v := SQLERRM;
  END;
  RESET ROLE;
  RETURN v;
END $$;

-- [p_user] uploads [p_name] as the storage API would (the policy applies):
-- true if it was let in.
CREATE FUNCTION pg_temp.upload(p_user uuid, p_name text, p_bucket text DEFAULT 'feedback-screenshots')
RETURNS boolean LANGUAGE plpgsql AS $$
DECLARE
  v boolean := true;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  EXECUTE 'SET LOCAL ROLE authenticated';
  BEGIN
    INSERT INTO storage.objects (bucket_id, name) VALUES (p_bucket, p_name);
  EXCEPTION WHEN insufficient_privilege THEN
    v := false;
  END;
  RESET ROLE;
  RETURN v;
END $$;

CREATE FUNCTION pg_temp.want(p_what text, p_got text, p_want text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF p_got IS DISTINCT FROM p_want THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % (got %, want %)', p_what, p_got, p_want;
  END IF;
END $$;

CREATE FUNCTION pg_temp.queued(p_name text) RETURNS text LANGUAGE sql AS $$
  SELECT (count(*) = 1)::text FROM public.media_deletion_queue
   WHERE bucket_id = 'feedback-screenshots' AND object_name = p_name;
$$;

-- The local stand-in for Storage has no RLS of its own; give it what the
-- hosted one has, inside this transaction only.
ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;
GRANT INSERT ON storage.objects TO authenticated;

DO $$
DECLARE
  a constant uuid := pg_temp.id('01');
  b constant uuid := pg_temp.id('02');
  i integer;
BEGIN
  PERFORM pg_temp.want('the bucket is private',
    (SELECT public::text FROM storage.buckets WHERE id = 'feedback-screenshots'), 'false');

  -- Uploads: own folder, a uuid .jpg, 10 a day.
  PERFORM pg_temp.want('own folder', pg_temp.upload(a, pg_temp.shot(a, '01'))::text, 'true');
  PERFORM pg_temp.want('someone else''s folder', pg_temp.upload(a, pg_temp.shot(b, '02'))::text, 'false');
  PERFORM pg_temp.want('not a jpg', pg_temp.upload(a, a::text || '/00000000-0000-0000-0000-000000000003.png')::text, 'false');
  PERFORM pg_temp.want('not a uuid name', pg_temp.upload(a, a::text || '/shot.jpg')::text, 'false');
  PERFORM pg_temp.want('a folder deeper', pg_temp.upload(a, a::text || '/x/00000000-0000-0000-0000-000000000004.jpg')::text, 'false');
  PERFORM pg_temp.want('another bucket is not opened', pg_temp.upload(a, pg_temp.shot(a, '05'), 'story-media')::text, 'false');
  FOR i IN 10..18 LOOP
    PERFORM pg_temp.want('up to 10 a day', pg_temp.upload(a, pg_temp.shot(a, i::text))::text, 'true');
  END LOOP;
  PERFORM pg_temp.want('the 11th', pg_temp.upload(a, pg_temp.shot(a, '19'))::text, 'false');
  PERFORM pg_temp.want('the other person still can', pg_temp.upload(b, pg_temp.shot(b, '20'))::text, 'true');

  -- Sending.
  PERFORM pg_temp.want('a problem with its screenshot', pg_temp.send(a, pg_temp.shot(a, '01')), NULL);
  PERFORM pg_temp.want('kept', (SELECT screenshot_path FROM public.app_feedback WHERE user_id = a), pg_temp.shot(a, '01'));
  PERFORM pg_temp.want('without one', pg_temp.send(a, NULL), NULL);
  PERFORM pg_temp.want('the same one twice', pg_temp.send(a, pg_temp.shot(a, '01')), 'feedback:invalid');
  PERFORM pg_temp.want('someone else''s', pg_temp.send(a, pg_temp.shot(b, '20')), 'feedback:invalid');
  PERFORM pg_temp.want('one never uploaded', pg_temp.send(a, pg_temp.shot(a, '99')), 'feedback:invalid');
  PERFORM pg_temp.want('on a suggestion', pg_temp.send(a, pg_temp.shot(a, '10'), 'suggestion'), 'feedback:invalid');
  PERFORM pg_temp.want('a path of another shape', pg_temp.send(a, '../' || pg_temp.shot(a, '10')), 'feedback:invalid');
  PERFORM pg_temp.want('nothing refused was kept',
    (SELECT count(*)::text FROM public.app_feedback WHERE user_id = a), '2');

  -- 90 days after sending: queued, and the row forgets it.
  UPDATE public.app_feedback SET created_at = now() - interval '91 days' WHERE screenshot_path = pg_temp.shot(a, '01');
  UPDATE storage.objects SET created_at = now() - interval '91 days' WHERE name = pg_temp.shot(a, '01');
  -- A day-old upload never sent, and a fresh one.
  UPDATE storage.objects SET created_at = now() - interval '25 hours' WHERE name = pg_temp.shot(a, '10');
  PERFORM private.expire_feedback_screenshots();
  PERFORM pg_temp.want('after 90 days: queued', pg_temp.queued(pg_temp.shot(a, '01')), 'true');
  PERFORM pg_temp.want('after 90 days: forgotten',
    (SELECT count(*)::text FROM public.app_feedback WHERE screenshot_path IS NOT NULL AND user_id = a), '0');
  PERFORM pg_temp.want('never sent, a day on: queued', pg_temp.queued(pg_temp.shot(a, '10')), 'true');
  PERFORM pg_temp.want('never sent, fresh: kept', pg_temp.queued(pg_temp.shot(a, '11')), 'false');

  -- Gone with the account.
  PERFORM pg_temp.want('b sends one', pg_temp.send(b, pg_temp.shot(b, '20')), NULL);
  DELETE FROM auth.users WHERE id = b;
  PERFORM pg_temp.want('the account deleted: queued', pg_temp.queued(pg_temp.shot(b, '20')), 'true');

  -- Nobody but the service role reads the table or the bucket.
  PERFORM pg_temp.want('no select for a person',
    has_table_privilege('authenticated', 'public.app_feedback', 'SELECT')::text, 'false');
  PERFORM pg_temp.want('no read policy on the bucket',
    (SELECT count(*)::text FROM pg_policies WHERE schemaname = 'storage' AND tablename = 'objects'
       AND policyname LIKE 'feedback_screenshots%' AND cmd <> 'INSERT'), '0');
  PERFORM pg_temp.want('the clean-up is scheduled',
    (SELECT count(*)::text FROM cron.job WHERE jobname = 'expire-feedback-screenshots'), '1');
END $$;

ROLLBACK;
\echo 'feedback screenshots contracts: PASS'
