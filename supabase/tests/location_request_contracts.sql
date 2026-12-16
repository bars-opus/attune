-- Send location, phase 3 (20270110101500/101510): request location.
--
-- "Request location" sends a soft ask: a card in the chat, written by the
-- server only. One per sender per couple per hour (the server says when the
-- next is allowed). Never in a Dating chat, never into a paused or ended
-- couple, never by someone outside it. No seen tick on a request: the
-- server never writes its read receipt, so not answering looks the same as
-- not seeing it. The card's words never change (no edit); it can be
-- deleted like any message, and deleting it does not reset the hour.
-- When someone has received 3 or more requests in 24 hours, they alone get
-- a private note: the check answers only for the caller as the one asked,
-- so the person asking can never learn it was shown. The ledger behind the
-- limit and the check is readable by no client. Set aside from the AI
-- analysis; Download my data shows a line with its time.
--
-- Run: psql -d attune_spec3a -v ON_ERROR_STOP=1 -f supabase/tests/location_request_contracts.sql

BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-00000000f301'),
  ('00000000-0000-0000-0000-00000000f302'),
  ('00000000-0000-0000-0000-00000000f303') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-00000000f301', '+15559993301', 'Kofi'),
  ('00000000-0000-0000-0000-00000000f302', '+15559993302', 'Ama'),
  ('00000000-0000-0000-0000-00000000f303', '+15559993303', 'Outsider')
  ON CONFLICT (id) DO NOTHING;
UPDATE public.users SET eula_version = '2', eula_accepted_at = now()
 WHERE id IN ('00000000-0000-0000-0000-00000000f301',
              '00000000-0000-0000-0000-00000000f302',
              '00000000-0000-0000-0000-00000000f303');
INSERT INTO public.account_birthdates (user_id, birth_date) VALUES
  ('00000000-0000-0000-0000-00000000f301', DATE '1990-01-01'),
  ('00000000-0000-0000-0000-00000000f302', DATE '1990-01-01'),
  ('00000000-0000-0000-0000-00000000f303', DATE '1990-01-01')
ON CONFLICT (user_id) DO NOTHING;

-- a asks, b is asked, c is outside the couple.
CREATE FUNCTION pg_temp.a() RETURNS uuid LANGUAGE sql AS $$ SELECT '00000000-0000-0000-0000-00000000f301'::uuid $$;
CREATE FUNCTION pg_temp.b() RETURNS uuid LANGUAGE sql AS $$ SELECT '00000000-0000-0000-0000-00000000f302'::uuid $$;
CREATE FUNCTION pg_temp.c() RETURNS uuid LANGUAGE sql AS $$ SELECT '00000000-0000-0000-0000-00000000f303'::uuid $$;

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

-- Seen receipts on for both, so a read would tick any ordinary message.
INSERT INTO public.seen_receipt_prefs (relationship_id, user_id, seen_on)
VALUES (pg_temp.rel(), pg_temp.a(), true), (pg_temp.rel(), pg_temp.b(), true);

-- Moves every ledger row of the couple back by [d] (the clock, faked).
CREATE FUNCTION pg_temp.age_requests(d interval) RETURNS void LANGUAGE sql AS $$
  UPDATE public.location_requests SET created_at = created_at - d
   WHERE relationship_id = pg_temp.rel();
$$;

-- 1. Sending: a server-written card, set aside from the AI, with fixed
--    words and no place; no client writes one itself.
DO $$
DECLARE
  v jsonb;
  m record;
  v_refused boolean;
BEGIN
  PERFORM pg_temp.as_user(pg_temp.a());
  v := public.send_location_request(pg_temp.rel());
  IF v->>'status' IS DISTINCT FROM 'sent' OR (v->>'message_id') IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the first request returned %', v;
  END IF;
  PERFORM pg_temp.as_admin();
  SELECT * INTO m FROM public.messages WHERE id = (v->>'message_id')::uuid;
  IF m.media_type IS DISTINCT FROM 'location_request' OR m.sender_id <> pg_temp.a()
     OR m.relationship_id <> pg_temp.rel() THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the request card is not the sender''s location_request message';
  END IF;
  IF m.message_analysis_skipped IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a request was left for the AI analysis';
  END IF;
  IF m.content ~ '[0-9]' OR coalesce(m.content, '') = '' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the request card''s text is %', m.content;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.location_requests
                  WHERE message_id = m.id AND sender_id = pg_temp.a()
                    AND recipient_id = pg_temp.b()) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the request is not in the ledger';
  END IF;

  PERFORM pg_temp.as_user(pg_temp.a());
  v_refused := false;
  BEGIN
    INSERT INTO public.messages (relationship_id, sender_id, client_message_id, content, media_type)
    VALUES (pg_temp.rel(), pg_temp.a(), gen_random_uuid(), 'Location request', 'location_request');
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a client wrote a request card directly';
  END IF;
  -- Nor turns an ordinary message into one.
  PERFORM pg_temp.as_admin();
  INSERT INTO public.messages (relationship_id, sender_id, client_message_id, content)
  VALUES (pg_temp.rel(), pg_temp.a(), gen_random_uuid(), 'hello');
  v_refused := false;
  BEGIN
    UPDATE public.messages SET media_type = 'location_request'
     WHERE relationship_id = pg_temp.rel() AND content = 'hello';
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a message was turned into a request card';
  END IF;
  -- The ledger is readable by no client.
  PERFORM pg_temp.as_user(pg_temp.a());
  v_refused := false;
  BEGIN
    PERFORM 1 FROM public.location_requests;
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a client read the request ledger';
  END IF;
  PERFORM pg_temp.as_admin();
END $$;

-- 2. The hour: a second request within an hour is refused, with when the
--    next is allowed; after the hour it goes. Deleting the card does not
--    reset it. The partner's own hour is theirs.
DO $$
DECLARE
  v jsonb;
  v_first timestamptz;
  v_count int;
BEGIN
  SELECT created_at INTO v_first FROM public.location_requests
   WHERE relationship_id = pg_temp.rel() AND sender_id = pg_temp.a();

  PERFORM pg_temp.as_user(pg_temp.a());
  v := public.send_location_request(pg_temp.rel());
  IF v->>'status' IS DISTINCT FROM 'too_soon' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a second request within the hour was %', v;
  END IF;
  IF (v->>'next_at')::timestamptz IS DISTINCT FROM v_first + interval '1 hour' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: next allowed at % (first at %)', v->>'next_at', v_first;
  END IF;
  PERFORM pg_temp.as_admin();
  SELECT count(*) INTO v_count FROM public.messages
   WHERE relationship_id = pg_temp.rel() AND media_type = 'location_request';
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a refused request still wrote a card (% cards)', v_count;
  END IF;

  -- Deleting the card keeps the hour.
  PERFORM pg_temp.as_user(pg_temp.a());
  PERFORM public.delete_message((SELECT id FROM public.messages
                                  WHERE relationship_id = pg_temp.rel()
                                    AND media_type = 'location_request' LIMIT 1));
  v := public.send_location_request(pg_temp.rel());
  IF v->>'status' IS DISTINCT FROM 'too_soon' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: deleting the request reset the hour (%)', v;
  END IF;

  -- The partner may ask in the same hour.
  PERFORM pg_temp.as_user(pg_temp.b());
  v := public.send_location_request(pg_temp.rel());
  IF v->>'status' IS DISTINCT FROM 'sent' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the partner''s own request was %', v;
  END IF;

  -- An hour later, a can ask again.
  PERFORM pg_temp.as_admin();
  PERFORM pg_temp.age_requests(interval '61 minutes');
  PERFORM pg_temp.as_user(pg_temp.a());
  v := public.send_location_request(pg_temp.rel());
  IF v->>'status' IS DISTINCT FROM 'sent' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a request after the hour was %', v;
  END IF;
  PERFORM pg_temp.as_admin();
END $$;

-- 3. No seen tick on a request, ever: the recipient reading the chat
--    ticks an ordinary message but never the request.
DO $$
DECLARE
  v_req uuid;
  v_text uuid;
  v_ctid tid;
  v_delivered timestamptz;
BEGIN
  SELECT id INTO v_req FROM public.messages
   WHERE relationship_id = pg_temp.rel() AND media_type = 'location_request'
     AND sender_id = pg_temp.a() AND deleted_at IS NULL
   ORDER BY created_at DESC LIMIT 1;
  INSERT INTO public.messages (relationship_id, sender_id, client_message_id, content)
  VALUES (pg_temp.rel(), pg_temp.a(), gen_random_uuid(), 'are you ok?')
  RETURNING id INTO v_text;
  -- Fix pass (final review M-5): reading must not touch the request row at
  -- all (no UPDATE, so no realtime event and no delivered_at at the moment
  -- of reading). An update always moves the row to a new ctid.
  SELECT ctid, delivered_at INTO v_ctid, v_delivered FROM public.messages WHERE id = v_req;

  PERFORM pg_temp.as_user(pg_temp.b());
  PERFORM public.mark_conversation_read(pg_temp.rel());
  PERFORM pg_temp.as_admin();
  IF (SELECT ctid FROM public.messages WHERE id = v_req) IS DISTINCT FROM v_ctid
     OR (SELECT delivered_at FROM public.messages WHERE id = v_req) IS DISTINCT FROM v_delivered THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: reading the chat wrote the request row';
  END IF;
  IF (SELECT read_receipt_at FROM public.messages WHERE id = v_text) IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the test could not tick an ordinary message';
  END IF;
  IF (SELECT read_receipt_at FROM public.messages WHERE id = v_req) IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a request carries a seen tick';
  END IF;
  -- Nor by a direct write.
  UPDATE public.messages SET read_receipt_at = now() WHERE id = v_req;
  IF (SELECT read_receipt_at FROM public.messages WHERE id = v_req) IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a request''s seen tick was written';
  END IF;
END $$;

-- 4. No edit: the card's words never change. Delete works like any other.
DO $$
DECLARE
  v_req uuid;
  v_refused boolean := false;
BEGIN
  SELECT id INTO v_req FROM public.messages
   WHERE relationship_id = pg_temp.rel() AND media_type = 'location_request'
     AND sender_id = pg_temp.a() AND deleted_at IS NULL
   ORDER BY created_at DESC LIMIT 1;
  PERFORM pg_temp.as_user(pg_temp.a());
  BEGIN
    PERFORM public.edit_message(v_req, 'Where are you right now??');
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a request card was edited';
  END IF;
  PERFORM public.delete_message(v_req);
  PERFORM pg_temp.as_admin();
  IF (SELECT deleted_at FROM public.messages WHERE id = v_req) IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the sender could not delete a request';
  END IF;
END $$;

-- 5. The private frequent-request check: true for the one asked 3 or more
--    times in 24 hours, never for the one asking, never for an outsider;
--    older requests do not count.
DO $$
DECLARE
  v jsonb;
BEGIN
  -- Start clean: every earlier request is now over a day old.
  PERFORM pg_temp.age_requests(interval '25 hours');

  PERFORM pg_temp.as_user(pg_temp.b());
  IF public.location_requests_note(pg_temp.rel()) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: requests over a day old counted';
  END IF;

  -- a asks twice (an hour apart): not yet.
  PERFORM pg_temp.as_user(pg_temp.a());
  v := public.send_location_request(pg_temp.rel());
  PERFORM pg_temp.as_admin();
  PERFORM pg_temp.age_requests(interval '2 hours');
  PERFORM pg_temp.as_user(pg_temp.a());
  v := public.send_location_request(pg_temp.rel());
  PERFORM pg_temp.as_user(pg_temp.b());
  IF public.location_requests_note(pg_temp.rel()) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the note showed after 2 requests';
  END IF;

  -- The third within 24 hours: b sees the note.
  PERFORM pg_temp.as_admin();
  PERFORM pg_temp.age_requests(interval '2 hours');
  PERFORM pg_temp.as_user(pg_temp.a());
  v := public.send_location_request(pg_temp.rel());
  IF v->>'status' IS DISTINCT FROM 'sent' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the third request was %', v;
  END IF;
  PERFORM pg_temp.as_user(pg_temp.b());
  IF NOT public.location_requests_note(pg_temp.rel()) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the note did not show after 3 requests in a day';
  END IF;

  -- a, who asked, never sees it, and has no way to ask about b.
  PERFORM pg_temp.as_user(pg_temp.a());
  IF public.location_requests_note(pg_temp.rel()) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the person asking saw the note';
  END IF;
  -- An outsider learns nothing.
  PERFORM pg_temp.as_user(pg_temp.c());
  IF public.location_requests_note(pg_temp.rel()) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an outsider saw the note';
  END IF;

  -- The check takes no person: only ever the caller as the one asked.
  PERFORM pg_temp.as_admin();
  IF EXISTS (SELECT 1 FROM pg_proc p
              WHERE p.proname = 'location_requests_note'
                AND p.pronamespace = 'public'::regnamespace
                AND p.pronargs <> 1) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the note check takes more than the couple';
  END IF;

  -- A day later it is gone.
  PERFORM pg_temp.age_requests(interval '24 hours');
  PERFORM pg_temp.as_user(pg_temp.b());
  IF public.location_requests_note(pg_temp.rel()) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the note outlived its day';
  END IF;
  PERFORM pg_temp.as_admin();
END $$;

-- 6. Never outside an active couple: a non-member, a Dating chat (its id is
--    not a couple's space), a paused or ended couple are all refused.
DO $$
DECLARE
  v_refused boolean;
  v_src text;
BEGIN
  -- Clear the hour for a and b.
  PERFORM pg_temp.age_requests(interval '2 days');

  PERFORM pg_temp.as_user(pg_temp.c());
  v_refused := false;
  BEGIN
    PERFORM public.send_location_request(pg_temp.rel());
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an outsider sent a request into the couple';
  END IF;

  PERFORM pg_temp.as_user(pg_temp.a());
  v_refused := false;
  BEGIN
    PERFORM public.send_location_request(gen_random_uuid());
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a request went outside a couple space';
  END IF;
  PERFORM pg_temp.as_admin();
  SELECT p.prosrc INTO v_src FROM pg_proc p
   WHERE p.oid = 'public.send_location_request(uuid)'::regprocedure;
  IF v_src NOT LIKE '%public.relationships%' OR v_src LIKE '%dating%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: send_location_request does not gate on the couple space alone';
  END IF;
  IF v_src NOT LIKE '%private.account_ready%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: send_location_request has no entry gate';
  END IF;

  UPDATE public.relationships SET status = 'paused', paused_at = now(), paused_by = pg_temp.b()
   WHERE id = pg_temp.rel();
  PERFORM pg_temp.as_user(pg_temp.a());
  v_refused := false;
  BEGIN
    PERFORM public.send_location_request(pg_temp.rel());
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a request went into a paused couple';
  END IF;
  PERFORM pg_temp.as_admin();

  UPDATE public.relationships SET status = 'active', paused_at = NULL, paused_by = NULL
   WHERE id = pg_temp.rel();
  PERFORM public.relationship_end_internal(pg_temp.rel(), pg_temp.a());
  PERFORM pg_temp.as_user(pg_temp.a());
  v_refused := false;
  BEGIN
    PERFORM public.send_location_request(pg_temp.rel());
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a request went into an ended couple';
  END IF;
  PERFORM pg_temp.as_admin();
END $$;

-- 7. Download my data: a line with its time, never anything more.
DO $$
DECLARE
  v_rel2 uuid;
  c jsonb;
  mine jsonb;
  theirs jsonb;
BEGIN
  INSERT INTO public.relationships(user_a, user_b, status)
  VALUES (pg_temp.c(), pg_temp.b(), 'active') RETURNING id INTO v_rel2;
  PERFORM pg_temp.as_user(pg_temp.c());
  PERFORM public.send_location_request(v_rel2);
  PERFORM pg_temp.as_user(pg_temp.b());
  PERFORM public.send_location_request(v_rel2);
  PERFORM pg_temp.as_admin();
  SELECT p.rows INTO c FROM public.export_chat_page(pg_temp.b(), v_rel2, NULL, NULL, 100) p;
  SELECT e INTO theirs FROM jsonb_array_elements(c) e
   WHERE e->>'kind' = 'location_request' AND e->>'from' <> 'me';
  SELECT e INTO mine FROM jsonb_array_elements(c) e
   WHERE e->>'kind' = 'location_request' AND e->>'from' = 'me';
  IF theirs IS NULL OR theirs->>'text' IS DISTINCT FROM 'Asked where you were'
     OR (theirs->>'at') IS NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the partner''s request exports as %', theirs;
  END IF;
  IF mine IS NULL OR mine->>'text' IS DISTINCT FROM 'Asked where they were' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: my own request exports as %', mine;
  END IF;
  IF EXISTS (SELECT 1 FROM jsonb_each(theirs) e
              WHERE e.key NOT IN ('ref', 'from', 'at', 'text', 'kind', 'source')
                AND e.value <> 'null'::jsonb) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an exported request carries more than a line: %', theirs;
  END IF;
END $$;

-- 8. Grants: the RPCs for signed-in people only; the triggers for no
--    client; the ledger for no client at all.
DO $$
DECLARE
  f text;
BEGIN
  FOREACH f IN ARRAY ARRAY[
    'public.send_location_request(uuid)',
    'public.location_requests_note(uuid)'] LOOP
    IF has_function_privilege('anon', f, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: anon can call %', f;
    END IF;
    IF NOT has_function_privilege('authenticated', f, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: a member cannot call %', f;
    END IF;
  END LOOP;
  FOREACH f IN ARRAY ARRAY[
    'public.messages_location_request_guard()'] LOOP
    IF has_function_privilege('authenticated', f, 'EXECUTE')
       OR has_function_privilege('anon', f, 'EXECUTE') THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED: a client can call %', f;
    END IF;
  END LOOP;
  IF has_table_privilege('authenticated', 'public.location_requests', 'SELECT')
     OR has_table_privilege('anon', 'public.location_requests', 'SELECT')
     OR has_table_privilege('authenticated', 'public.location_requests', 'INSERT') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a client holds a privilege on the request ledger';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_publication_tables
              WHERE pubname = 'supabase_realtime' AND schemaname = 'public'
                AND tablename = 'location_requests') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the request ledger is published to realtime';
  END IF;
END $$;

-- 9. Fix pass (final review M-9): the ledger is pruned by the minute job
--    too, not only when the next request is sent in that couple.
DO $$
DECLARE
  v_id uuid;
BEGIN
  INSERT INTO public.location_requests (relationship_id, sender_id, recipient_id, created_at)
  VALUES (pg_temp.rel(), pg_temp.b(), pg_temp.a(), now() - interval '3 days')
  RETURNING id INTO v_id;
  PERFORM private.end_expired_live_locations();
  IF EXISTS (SELECT 1 FROM public.location_requests WHERE id = v_id) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the minute job kept a request ledger row older than 2 days';
  END IF;
END $$;

ROLLBACK;
