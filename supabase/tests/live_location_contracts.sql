-- Send location, phase 2 (20270110101400/101410): live location.
--
-- One row per live share, holding only the latest point; the point goes the
-- moment the share ends (stop, time up, message deleted, the couple paused or
-- ended, a newer share). Only the sender moves the point, only while the
-- share is live, never faster than every 5 seconds. Members read the share;
-- no one else does, and no client reads a point straight from the table.
-- Durations are 15 minutes, 1 hour or 8 hours, never open-ended. Never in a
-- Dating chat (its ids are not a couple's space). Download my data shows the
-- start and end times only.
--
-- Run: psql -d attune_spec3a -v ON_ERROR_STOP=1 -f supabase/tests/live_location_contracts.sql

BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-00000000f201'),
  ('00000000-0000-0000-0000-00000000f202'),
  ('00000000-0000-0000-0000-00000000f203') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-00000000f201', '+15559992201', 'Ama'),
  ('00000000-0000-0000-0000-00000000f202', '+15559992202', 'Kofi'),
  ('00000000-0000-0000-0000-00000000f203', '+15559992203', 'Outsider')
  ON CONFLICT (id) DO NOTHING;
UPDATE public.users SET eula_version = '2', eula_accepted_at = now()
 WHERE id IN ('00000000-0000-0000-0000-00000000f201',
              '00000000-0000-0000-0000-00000000f202',
              '00000000-0000-0000-0000-00000000f203');
INSERT INTO public.account_birthdates (user_id, birth_date) VALUES
  ('00000000-0000-0000-0000-00000000f201', DATE '1990-01-01'),
  ('00000000-0000-0000-0000-00000000f202', DATE '1990-01-01'),
  ('00000000-0000-0000-0000-00000000f203', DATE '1990-01-01')
ON CONFLICT (user_id) DO NOTHING;

CREATE FUNCTION pg_temp.a() RETURNS uuid LANGUAGE sql AS $$ SELECT '00000000-0000-0000-0000-00000000f201'::uuid $$;
CREATE FUNCTION pg_temp.b() RETURNS uuid LANGUAGE sql AS $$ SELECT '00000000-0000-0000-0000-00000000f202'::uuid $$;
CREATE FUNCTION pg_temp.c() RETURNS uuid LANGUAGE sql AS $$ SELECT '00000000-0000-0000-0000-00000000f203'::uuid $$;

-- Acts as [p] through the authenticated role, as the app does.
CREATE FUNCTION pg_temp.as_user(p uuid) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM set_config('request.jwt.claim.sub', p::text, true);
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', p, 'role', 'authenticated')::text, true);
END $$;
CREATE FUNCTION pg_temp.as_admin() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE 'RESET ROLE';
  PERFORM set_config('request.jwt.claim.sub', '', true);
  PERFORM set_config('request.jwt.claims', '', true);
END $$;
GRANT EXECUTE ON FUNCTION pg_temp.as_user(uuid), pg_temp.as_admin() TO authenticated;

CREATE TEMP TABLE t_rel (id uuid);
GRANT ALL ON t_rel TO authenticated;
WITH x AS (
  INSERT INTO public.relationships(user_a, user_b, status)
  VALUES (pg_temp.a(), pg_temp.b(), 'active') RETURNING id
)
INSERT INTO t_rel SELECT id FROM x;
CREATE FUNCTION pg_temp.rel() RETURNS uuid LANGUAGE sql AS $$ SELECT id FROM t_rel LIMIT 1 $$;
GRANT EXECUTE ON FUNCTION pg_temp.rel(), pg_temp.a(), pg_temp.b(), pg_temp.c() TO authenticated;

-- 1. Starting: the three durations only, a point required, a message card
--    set aside from the AI analysis, one row with the point.
DO $$
DECLARE
  v jsonb;
  v_share uuid;
  v_msg uuid;
  v_refused boolean;
  v_minutes int;
  m record;
  s record;
BEGIN
  PERFORM pg_temp.as_user(pg_temp.a());

  FOREACH v_minutes IN ARRAY ARRAY[0, 5, 30, 120, 1440, -15] LOOP
    v_refused := false;
    BEGIN
      PERFORM public.start_live_location(pg_temp.rel(), v_minutes, 5.6037, -0.1870, 10);
    EXCEPTION WHEN OTHERS THEN v_refused := true;
    END;
    IF NOT v_refused THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: a live share of % minutes was started', v_minutes;
    END IF;
  END LOOP;

  v_refused := false;
  BEGIN
    PERFORM public.start_live_location(pg_temp.rel(), 15, NULL, -0.1870, 10);
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a live share started without a point';
  END IF;

  v := public.start_live_location(pg_temp.rel(), 60, 5.6037, -0.1870, 12);
  v_share := (v->>'share_id')::uuid;
  v_msg := (v->>'message_id')::uuid;
  IF v_share IS NULL OR v_msg IS NULL OR (v->>'ends_at') IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: start returned %', v;
  END IF;

  PERFORM pg_temp.as_admin();
  SELECT * INTO m FROM public.messages WHERE id = v_msg;
  IF m.media_type IS DISTINCT FROM 'live_location' OR m.sender_id <> pg_temp.a() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the live card is not the sender''s live_location message';
  END IF;
  IF m.message_analysis_skipped IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a live share was left for the AI analysis';
  END IF;
  IF m.content ~ '[0-9]' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the live card''s text carries numbers (%)', m.content;
  END IF;
  SELECT * INTO s FROM public.live_location_shares WHERE id = v_share;
  IF s.latitude IS DISTINCT FROM 5.6037 OR s.message_id <> v_msg OR s.ended_at IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the share row is wrong';
  END IF;
  IF s.ends_at - s.started_at <> interval '1 hour' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a 1 hour share ends after %', s.ends_at - s.started_at;
  END IF;

  -- No client writes the card itself: only start_live_location does.
  PERFORM pg_temp.as_user(pg_temp.a());
  v_refused := false;
  BEGIN
    INSERT INTO public.messages (relationship_id, sender_id, client_message_id, content, media_type)
    VALUES (pg_temp.rel(), pg_temp.a(), gen_random_uuid(), 'Live location', 'live_location');
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a client wrote a live card directly';
  END IF;
  PERFORM pg_temp.as_admin();
END $$;

-- 2. Updates: the sender only, at most every 5 seconds; no one else moves it.
DO $$
DECLARE
  v_share uuid;
  v_result text;
  v_refused boolean;
  v_lat numeric;
BEGIN
  SELECT id INTO v_share FROM public.live_location_shares
   WHERE relationship_id = pg_temp.rel() AND ended_at IS NULL;

  -- The partner cannot move it.
  PERFORM pg_temp.as_user(pg_temp.b());
  v_refused := false;
  BEGIN
    PERFORM public.update_live_location(v_share, 1.0, 1.0, 5);
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the partner moved the sender''s live point';
  END IF;
  -- Nor update or delete the row directly.
  v_refused := false;
  BEGIN
    UPDATE public.live_location_shares SET ends_at = ends_at + interval '1 day' WHERE id = v_share;
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a client updated a live share directly';
  END IF;

  -- An outsider cannot either.
  PERFORM pg_temp.as_user(pg_temp.c());
  v_refused := false;
  BEGIN
    PERFORM public.update_live_location(v_share, 1.0, 1.0, 5);
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an outsider moved a live point';
  END IF;

  -- The sender's first update inside 5 seconds of the last point is refused
  -- (coalesced), and changes nothing.
  PERFORM pg_temp.as_user(pg_temp.a());
  v_result := public.update_live_location(v_share, 5.7, -0.2, 8);
  IF v_result IS DISTINCT FROM 'too_soon' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an update within 5 s was %', v_result;
  END IF;
  PERFORM pg_temp.as_admin();
  SELECT latitude INTO v_lat FROM public.live_location_shares WHERE id = v_share;
  IF v_lat IS DISTINCT FROM 5.6037 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a too-soon update moved the point';
  END IF;

  -- After the gap the sender's update lands, replacing the one point.
  UPDATE public.live_location_shares SET point_at = now() - interval '10 seconds' WHERE id = v_share;
  PERFORM pg_temp.as_user(pg_temp.a());
  v_result := public.update_live_location(v_share, 5.7, -0.2, 8);
  IF v_result IS DISTINCT FROM 'ok' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the sender''s update was %', v_result;
  END IF;
  PERFORM pg_temp.as_admin();
  SELECT latitude INTO v_lat FROM public.live_location_shares WHERE id = v_share;
  IF v_lat IS DISTINCT FROM 5.7 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the update did not replace the point';
  END IF;
  IF (SELECT count(*) FROM public.live_location_shares WHERE relationship_id = pg_temp.rel()) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an update added a row (a trail)';
  END IF;
END $$;

-- 3. Reading: members only. No client reads a point from the table; the
--    point comes only through get_live_location, and only while live.
DO $$
DECLARE
  v_msg uuid;
  v_count int;
  v jsonb;
  v_refused boolean;
BEGIN
  SELECT message_id INTO v_msg FROM public.live_location_shares
   WHERE relationship_id = pg_temp.rel() AND ended_at IS NULL;

  IF has_column_privilege('authenticated', 'public.live_location_shares', 'latitude', 'SELECT')
     OR has_column_privilege('authenticated', 'public.live_location_shares', 'longitude', 'SELECT')
     OR has_column_privilege('authenticated', 'public.live_location_shares', 'accuracy_m', 'SELECT') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a client can select a live point from the table';
  END IF;
  IF has_table_privilege('anon', 'public.live_location_shares', 'SELECT')
     OR has_any_column_privilege('anon', 'public.live_location_shares', 'SELECT') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: anon can read live shares';
  END IF;
  IF has_table_privilege('authenticated', 'public.live_location_shares', 'INSERT')
     OR has_table_privilege('authenticated', 'public.live_location_shares', 'UPDATE')
     OR has_table_privilege('authenticated', 'public.live_location_shares', 'DELETE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a client can write live shares directly';
  END IF;

  PERFORM pg_temp.as_user(pg_temp.b());
  SELECT count(*) INTO v_count FROM (SELECT id, ends_at FROM public.live_location_shares
                                      WHERE relationship_id = pg_temp.rel()) x;
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the partner cannot see the live share';
  END IF;
  v := public.get_live_location(v_msg);
  IF (v->>'latitude')::numeric IS DISTINCT FROM 5.7 OR (v->>'ended_at') IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the partner''s read is %', v;
  END IF;
  v_refused := false;
  BEGIN
    PERFORM latitude FROM public.live_location_shares LIMIT 1;
  EXCEPTION WHEN insufficient_privilege THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the partner read a point straight from the table';
  END IF;

  PERFORM pg_temp.as_user(pg_temp.c());
  SELECT count(*) INTO v_count FROM (SELECT id FROM public.live_location_shares
                                      WHERE relationship_id = pg_temp.rel()) x;
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an outsider sees a live share';
  END IF;
  IF public.get_live_location(v_msg) IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an outsider read a live point';
  END IF;
  PERFORM pg_temp.as_admin();
END $$;

-- 4. One live share per sender per couple: a new one ends the old, and the
--    old one's point goes.
DO $$
DECLARE
  v_old uuid;
  v jsonb;
  s record;
BEGIN
  SELECT id INTO v_old FROM public.live_location_shares
   WHERE relationship_id = pg_temp.rel() AND ended_at IS NULL;
  PERFORM pg_temp.as_user(pg_temp.a());
  v := public.start_live_location(pg_temp.rel(), 15, 5.61, -0.18, 9);
  PERFORM pg_temp.as_admin();
  SELECT * INTO s FROM public.live_location_shares WHERE id = v_old;
  IF s.ended_at IS NULL OR s.latitude IS NOT NULL OR s.longitude IS NOT NULL OR s.point_at IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a newer share left the old one live or its point kept';
  END IF;
  IF (SELECT count(*) FROM public.live_location_shares
       WHERE relationship_id = pg_temp.rel() AND sender_id = pg_temp.a() AND ended_at IS NULL) <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: more than one live share for one sender';
  END IF;
  SELECT * INTO s FROM public.live_location_shares WHERE id = (v->>'share_id')::uuid;
  IF s.ends_at - s.started_at <> interval '15 minutes' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a 15 minute share ends after %', s.ends_at - s.started_at;
  END IF;
  -- The partner may share too, at the same time, in the same space.
  PERFORM pg_temp.as_user(pg_temp.b());
  PERFORM public.start_live_location(pg_temp.rel(), 480, 5.62, -0.17, 9);
  PERFORM pg_temp.as_admin();
  SELECT * INTO s FROM public.live_location_shares
   WHERE relationship_id = pg_temp.rel() AND sender_id = pg_temp.b() AND ended_at IS NULL;
  IF s.ends_at - s.started_at <> interval '8 hours' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an 8 hour share ends after %', s.ends_at - s.started_at;
  END IF;
END $$;

-- 5. Stop: the sender only; the point goes, the times stay.
DO $$
DECLARE
  v_share uuid;
  v_refused boolean;
  s record;
  v_result text;
BEGIN
  SELECT id INTO v_share FROM public.live_location_shares
   WHERE relationship_id = pg_temp.rel() AND sender_id = pg_temp.a() AND ended_at IS NULL;

  PERFORM pg_temp.as_user(pg_temp.b());
  v_refused := false;
  BEGIN
    PERFORM public.stop_live_location(v_share);
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the partner stopped the sender''s share';
  END IF;

  PERFORM pg_temp.as_user(pg_temp.a());
  IF NOT public.stop_live_location(v_share) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the sender''s stop did not end the share';
  END IF;
  PERFORM pg_temp.as_admin();
  SELECT * INTO s FROM public.live_location_shares WHERE id = v_share;
  IF s.ended_at IS NULL OR s.latitude IS NOT NULL OR s.longitude IS NOT NULL
     OR s.accuracy_m IS NOT NULL OR s.point_at IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a stopped share kept its point';
  END IF;
  IF s.started_at IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a stopped share lost its start time';
  END IF;

  -- A stopped share takes no more points.
  PERFORM pg_temp.as_user(pg_temp.a());
  v_result := public.update_live_location(v_share, 5.8, -0.2, 5);
  IF v_result IS DISTINCT FROM 'ended' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a stopped share took an update (%)', v_result;
  END IF;
  -- Stopping twice is harmless.
  IF public.stop_live_location(v_share) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a second stop reported a change';
  END IF;
  PERFORM pg_temp.as_admin();
  IF (SELECT latitude FROM public.live_location_shares WHERE id = v_share) IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an update after stop wrote a point';
  END IF;
END $$;

-- 6. Time up: the server ends it on its own (the expiry job), and an update
--    past the end is refused. A phone that went dark leaves no point.
DO $$
DECLARE
  v jsonb;
  v_share uuid;
  v_msg uuid;
  v_result text;
  s record;
  v_ended int;
BEGIN
  PERFORM pg_temp.as_user(pg_temp.a());
  v := public.start_live_location(pg_temp.rel(), 15, 5.63, -0.16, 7);
  v_share := (v->>'share_id')::uuid;
  v_msg := (v->>'message_id')::uuid;
  PERFORM pg_temp.as_admin();
  -- Twenty minutes later.
  UPDATE public.live_location_shares
     SET started_at = now() - interval '20 minutes',
         ends_at = now() - interval '5 minutes',
         point_at = now() - interval '6 minutes'
   WHERE id = v_share;

  PERFORM pg_temp.as_user(pg_temp.a());
  v_result := public.update_live_location(v_share, 5.64, -0.16, 7);
  IF v_result IS DISTINCT FROM 'ended' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an expired share took an update (%)', v_result;
  END IF;
  PERFORM pg_temp.as_admin();
  SELECT * INTO s FROM public.live_location_shares WHERE id = v_share;
  IF s.ended_at IS NULL OR s.latitude IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an update past the end left the share live or its point kept';
  END IF;

  -- The job, for a phone that never called again.
  PERFORM pg_temp.as_user(pg_temp.a());
  v := public.start_live_location(pg_temp.rel(), 15, 5.65, -0.15, 7);
  v_share := (v->>'share_id')::uuid;
  v_msg := (v->>'message_id')::uuid;
  PERFORM pg_temp.as_admin();
  UPDATE public.live_location_shares
     SET started_at = now() - interval '20 minutes',
         ends_at = now() - interval '5 minutes'
   WHERE id = v_share;
  v_ended := private.end_expired_live_locations();
  IF v_ended < 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the expiry job ended nothing';
  END IF;
  SELECT * INTO s FROM public.live_location_shares WHERE id = v_share;
  IF s.ended_at IS NULL OR s.latitude IS NOT NULL OR s.longitude IS NOT NULL OR s.point_at IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the expiry job left an expired point';
  END IF;
  IF s.ended_at IS DISTINCT FROM s.ends_at THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an expired share should read as ended at its end time';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM cron.job WHERE jobname = 'live-location-expiry' AND schedule = '* * * * *') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the expiry job is not scheduled every minute';
  END IF;

  -- Reading ends it too, before the job runs, and shows no point.
  PERFORM pg_temp.as_user(pg_temp.a());
  v := public.start_live_location(pg_temp.rel(), 15, 5.66, -0.14, 7);
  v_share := (v->>'share_id')::uuid;
  v_msg := (v->>'message_id')::uuid;
  PERFORM pg_temp.as_admin();
  UPDATE public.live_location_shares
     SET started_at = now() - interval '20 minutes',
         ends_at = now() - interval '5 minutes'
   WHERE id = v_share;
  PERFORM pg_temp.as_user(pg_temp.b());
  v := public.get_live_location(v_msg);
  IF (v->>'latitude') IS NOT NULL OR (v->>'ended_at') IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: reading an expired share showed a point: %', v;
  END IF;
  PERFORM pg_temp.as_admin();
  IF (SELECT latitude FROM public.live_location_shares WHERE id = v_share) IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: reading an expired share kept its point';
  END IF;
END $$;

-- 7. Deleting the card ends the share and takes the point: through the
--    app's delete_message (which also clears media_type), and a bare
--    tombstone update.
DO $$
DECLARE
  v jsonb;
  s record;
BEGIN
  PERFORM pg_temp.as_user(pg_temp.a());
  v := public.start_live_location(pg_temp.rel(), 60, 5.67, -0.13, 7);
  PERFORM public.delete_message((v->>'message_id')::uuid);
  PERFORM pg_temp.as_admin();
  SELECT * INTO s FROM public.live_location_shares WHERE id = (v->>'share_id')::uuid;
  IF s.ended_at IS NULL OR s.latitude IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: delete_message left a live share or its point';
  END IF;

  PERFORM pg_temp.as_user(pg_temp.a());
  v := public.start_live_location(pg_temp.rel(), 60, 5.67, -0.13, 7);
  PERFORM pg_temp.as_admin();
  UPDATE public.messages SET deleted_at = now(), content = NULL WHERE id = (v->>'message_id')::uuid;
  SELECT * INTO s FROM public.live_location_shares WHERE id = (v->>'share_id')::uuid;
  IF s.ended_at IS NULL OR s.latitude IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a deleted live card kept its share or point';
  END IF;
  -- The card's text cannot be rewritten while it stands.
  PERFORM pg_temp.as_user(pg_temp.a());
  v := public.start_live_location(pg_temp.rel(), 60, 5.67, -0.13, 7);
  PERFORM pg_temp.as_admin();
  BEGIN
    UPDATE public.messages SET content = 'Somewhere else' WHERE id = (v->>'message_id')::uuid;
    RAISE EXCEPTION 'CONTRACT VIOLATED: a live card''s text was rewritten';
  EXCEPTION WHEN OTHERS THEN
    IF SQLERRM LIKE 'CONTRACT VIOLATED%' THEN RAISE; END IF;
  END;
END $$;

-- 8. A paused or ended couple: every live share ends, points go, and a new
--    one is refused. Sign-out and quick exit end the caller's own.
DO $$
DECLARE
  v jsonb;
  v_refused boolean;
  v_count int;
  v_ended int;
BEGIN
  -- stop_my_live_locations (sign-out, quick exit, location turned off).
  PERFORM pg_temp.as_user(pg_temp.a());
  PERFORM public.start_live_location(pg_temp.rel(), 60, 5.68, -0.12, 7);
  v_ended := public.stop_my_live_locations();
  IF v_ended <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: stop_my_live_locations ended % shares', v_ended;
  END IF;
  PERFORM pg_temp.as_admin();
  IF EXISTS (SELECT 1 FROM public.live_location_shares
              WHERE sender_id = pg_temp.a() AND (ended_at IS NULL OR latitude IS NOT NULL)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: stop_my_live_locations left a share or a point';
  END IF;
  -- It never ends the partner's.
  IF NOT EXISTS (SELECT 1 FROM public.live_location_shares
                  WHERE sender_id = pg_temp.b() AND ended_at IS NULL) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: stop_my_live_locations ended the partner''s share';
  END IF;

  -- Pause.
  PERFORM pg_temp.as_user(pg_temp.a());
  PERFORM public.start_live_location(pg_temp.rel(), 60, 5.68, -0.12, 7);
  PERFORM pg_temp.as_admin();
  UPDATE public.relationships SET status = 'paused', paused_at = now(), paused_by = pg_temp.b()
   WHERE id = pg_temp.rel();
  SELECT count(*) INTO v_count FROM public.live_location_shares
   WHERE relationship_id = pg_temp.rel() AND (ended_at IS NULL OR latitude IS NOT NULL);
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % live shares or points survived a pause', v_count;
  END IF;
  PERFORM pg_temp.as_user(pg_temp.a());
  v_refused := false;
  BEGIN
    PERFORM public.start_live_location(pg_temp.rel(), 15, 5.68, -0.12, 7);
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a live share started in a paused space';
  END IF;
  PERFORM pg_temp.as_admin();

  -- End (also what account deletion does: relationship_end_internal).
  UPDATE public.relationships SET status = 'active', paused_at = NULL, paused_by = NULL
   WHERE id = pg_temp.rel();
  PERFORM pg_temp.as_user(pg_temp.b());
  v := public.start_live_location(pg_temp.rel(), 60, 5.69, -0.11, 7);
  PERFORM pg_temp.as_admin();
  PERFORM public.relationship_end_internal(pg_temp.rel(), pg_temp.a());
  SELECT count(*) INTO v_count FROM public.live_location_shares
   WHERE relationship_id = pg_temp.rel() AND (ended_at IS NULL OR latitude IS NOT NULL);
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % live shares or points survived the end', v_count;
  END IF;
END $$;

-- 9. Never in Dating: a Dating chat's id is not a couple's space, and the
--    start refuses anything that is not an active couple space of the caller.
DO $$
DECLARE
  v_refused boolean := false;
  v_src text;
BEGIN
  PERFORM pg_temp.as_user(pg_temp.a());
  BEGIN
    PERFORM public.start_live_location(gen_random_uuid(), 15, 5.6, -0.1, 5);
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  PERFORM pg_temp.as_admin();
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a live share started outside a couple space';
  END IF;
  SELECT p.prosrc INTO v_src FROM pg_proc p
   WHERE p.oid = 'public.start_live_location(uuid,integer,double precision,double precision,double precision)'::regprocedure;
  IF v_src NOT LIKE '%public.relationships%' OR v_src LIKE '%dating%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: start_live_location does not gate on the couple space alone';
  END IF;
  IF v_src NOT LIKE '%private.account_ready%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: start_live_location has no entry gate';
  END IF;
END $$;

-- 10. Download my data: times only, never a point.
DO $$
DECLARE
  v_rel2 uuid;
  v jsonb;
  c jsonb;
  x jsonb;
BEGIN
  INSERT INTO public.relationships(user_a, user_b, status)
  VALUES (pg_temp.c(), pg_temp.a(), 'active') RETURNING id INTO v_rel2;
  PERFORM pg_temp.as_user(pg_temp.c());
  v := public.start_live_location(v_rel2, 60, 7.123456, -1.654321, 7);
  PERFORM pg_temp.as_admin();
  SELECT p.rows INTO c FROM public.export_chat_page(pg_temp.c(), v_rel2, NULL, NULL, 100) p;
  IF c::text LIKE '%7.12%' OR c::text LIKE '%1.65%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a live point reached the export: %', c;
  END IF;
  SELECT e INTO x FROM jsonb_array_elements(c) e WHERE e->>'kind' = 'live_location';
  IF x IS NULL OR (x->'live'->>'started_at') IS NULL OR (x->'live') ? 'latitude' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the export''s live share is %', x;
  END IF;
  PERFORM pg_temp.as_user(pg_temp.c());
  PERFORM public.stop_live_location((v->>'share_id')::uuid);
  PERFORM pg_temp.as_admin();
  SELECT p.rows INTO c FROM public.export_chat_page(pg_temp.c(), v_rel2, NULL, NULL, 100) p;
  SELECT e INTO x FROM jsonb_array_elements(c) e WHERE e->>'kind' = 'live_location';
  IF (x->'live'->>'ended_at') IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the export does not say when the live share ended: %', x;
  END IF;
END $$;

-- 11. Grants: the RPCs are for signed-in people only; the job and triggers
--     are callable by no client.
DO $$
DECLARE
  f text;
BEGIN
  FOREACH f IN ARRAY ARRAY[
    'public.start_live_location(uuid,integer,double precision,double precision,double precision)',
    'public.update_live_location(uuid,double precision,double precision,double precision)',
    'public.stop_live_location(uuid)',
    'public.stop_my_live_locations()',
    'public.get_live_location(uuid)',
    'public.my_live_location(uuid)'] LOOP
    IF has_function_privilege('anon', f, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: anon can call %', f;
    END IF;
    IF NOT has_function_privilege('authenticated', f, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: a member cannot call %', f;
    END IF;
  END LOOP;
  FOREACH f IN ARRAY ARRAY[
    'private.end_expired_live_locations()',
    'public.messages_live_location_guard()',
    'public.messages_live_location_on_delete()',
    'public.end_live_locations_on_relationship_change()'] LOOP
    IF has_function_privilege('authenticated', f, 'EXECUTE')
       OR has_function_privilege('anon', f, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: a client can call %', f;
    END IF;
  END LOOP;
  IF NOT EXISTS (SELECT 1 FROM pg_publication_tables
                  WHERE pubname = 'supabase_realtime' AND schemaname = 'public'
                    AND tablename = 'live_location_shares') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: live shares are not published to realtime';
  END IF;
END $$;

-- 12. Fix pass (final review I-3): a stop that could not reach the server
--     (offline Stop, quick exit, sign-out) is retried later, maybe signed
--     out. The start hands the phone a one-time stop token; only its hash is
--     kept, no client reads it, and stop_live_location_with_token ends that
--     one share (anyone holding the token, signed in or not), idempotently.
CREATE FUNCTION pg_temp.as_anon() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE 'SET LOCAL ROLE anon';
  PERFORM set_config('request.jwt.claim.sub', '', true);
  PERFORM set_config('request.jwt.claims',
    json_build_object('role', 'anon')::text, true);
END $$;
GRANT EXECUTE ON FUNCTION pg_temp.as_anon() TO anon, authenticated;
GRANT EXECUTE ON FUNCTION pg_temp.as_admin() TO anon;

DO $$
DECLARE
  v_rel3 uuid;
  v jsonb;
  v_share uuid;
  v_token text;
  v_ok boolean;
  s record;
BEGIN
  INSERT INTO public.relationships(user_a, user_b, status)
  VALUES (pg_temp.b(), pg_temp.c(), 'active') RETURNING id INTO v_rel3;
  PERFORM pg_temp.as_user(pg_temp.b());
  v := public.start_live_location(v_rel3, 480, 6.1, -1.2, 9);
  v_share := (v->>'share_id')::uuid;
  v_token := v->>'stop_token';
  IF v_token IS NULL OR length(v_token) < 32 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the start gave no stop token: %', v;
  END IF;
  -- The token is never read back.
  IF public.my_live_location(v_rel3) ? 'stop_token' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: my_live_location returns the stop token';
  END IF;
  PERFORM pg_temp.as_user(pg_temp.c());
  IF public.get_live_location((v->>'message_id')::uuid) ? 'stop_token' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the partner reads the stop token';
  END IF;

  -- Signed out, a wrong token ends nothing.
  PERFORM pg_temp.as_anon();
  v_ok := public.stop_live_location_with_token(v_share, 'not-the-token');
  PERFORM pg_temp.as_admin();
  SELECT * INTO s FROM public.live_location_shares WHERE id = v_share;
  IF v_ok OR s.ended_at IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a wrong stop token ended a share';
  END IF;

  -- Signed out, the right token ends it and drops the point.
  PERFORM pg_temp.as_anon();
  v_ok := public.stop_live_location_with_token(v_share, v_token);
  PERFORM pg_temp.as_admin();
  SELECT * INTO s FROM public.live_location_shares WHERE id = v_share;
  IF NOT v_ok OR s.ended_at IS NULL OR s.latitude IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the stop token did not end the share';
  END IF;

  -- Again: nothing to do, no error (a retry is safe).
  PERFORM pg_temp.as_anon();
  v_ok := public.stop_live_location_with_token(v_share, v_token);
  PERFORM pg_temp.as_admin();
  IF v_ok THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a repeated token stop reported a stop';
  END IF;

  IF has_column_privilege('authenticated', 'public.live_location_shares', 'stop_token_hash', 'SELECT')
     OR has_column_privilege('anon', 'public.live_location_shares', 'stop_token_hash', 'SELECT') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a client can read the stop token hash';
  END IF;
  IF NOT has_function_privilege('anon', 'public.stop_live_location_with_token(uuid,text)', 'EXECUTE')
     OR NOT has_function_privilege('authenticated', 'public.stop_live_location_with_token(uuid,text)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a stop retry cannot call stop_live_location_with_token';
  END IF;
END $$;

ROLLBACK;
