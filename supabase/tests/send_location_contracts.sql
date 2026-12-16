-- Send location, phase 1 (20270110101300): the picker sends through
-- post_place_update. A place is set aside from the AI analysis, a deleted
-- place message keeps no point, and a paused space refuses a place like any
-- other send.

BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-00000000f101'),
  ('00000000-0000-0000-0000-00000000f102') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name) VALUES
  ('00000000-0000-0000-0000-00000000f101', '+15559991101', 'F1'),
  ('00000000-0000-0000-0000-00000000f102', '+15559991102', 'F2')
  ON CONFLICT (id) DO NOTHING;
UPDATE public.users SET eula_version = '2', eula_accepted_at = now()
 WHERE id IN ('00000000-0000-0000-0000-00000000f101', '00000000-0000-0000-0000-00000000f102');
INSERT INTO public.account_birthdates (user_id, birth_date) VALUES
  ('00000000-0000-0000-0000-00000000f101', DATE '1990-01-01'),
  ('00000000-0000-0000-0000-00000000f102', DATE '1990-01-01')
ON CONFLICT (user_id) DO NOTHING;

DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000000f101';
  b uuid := '00000000-0000-0000-0000-00000000f102';
  v_rel uuid;
  v_msg uuid;
  v_skipped boolean;
  v_content text;
  v_note text;
  v_lat numeric;
  v_count int;
  v_refused boolean := false;
BEGIN
  INSERT INTO public.relationships(user_a, user_b, status)
  VALUES (a, b, 'active') RETURNING id INTO v_rel;

  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);

  v_msg := public.post_place_update(
    v_rel, '  Osu Castle  ', '   ', 5.5476, -0.1925, 'Accra', 'Ghana'
  );

  SELECT m.message_analysis_skipped, m.content, p.note, p.latitude
    INTO v_skipped, v_content, v_note, v_lat
  FROM public.messages m
  JOIN public.place_updates p ON p.message_id = m.id
  WHERE m.id = v_msg AND m.media_type = 'place';

  IF v_skipped IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a place message was left for the AI analysis';
  END IF;
  IF v_content IS DISTINCT FROM 'Osu Castle' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the label was not trimmed (%)', v_content;
  END IF;
  IF v_note IS NOT NULL THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: an empty note was stored';
  END IF;
  IF v_lat IS DISTINCT FROM 5.5476 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the chosen point was not kept as sent';
  END IF;

  -- A note is kept as written (trimmed).
  v_msg := public.post_place_update(v_rel, 'My location', ' On my way ', 5.6, -0.2);
  SELECT note INTO v_note FROM public.place_updates WHERE message_id = v_msg;
  IF v_note IS DISTINCT FROM 'On my way' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the note was not kept (%)', v_note;
  END IF;

  -- Deleting the message (a tombstone, deleted_at) takes the point with it.
  UPDATE public.messages SET deleted_at = now(), content = NULL WHERE id = v_msg;
  SELECT count(*) INTO v_count FROM public.place_updates WHERE message_id = v_msg;
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a deleted place message kept its point';
  END IF;

  -- The app's delete_message clears media_type with the tombstone; the
  -- point must go then too (20270110101400 fixed the trigger's WHEN).
  v_msg := public.post_place_update(v_rel, 'Home', NULL, 5.61, -0.21);
  PERFORM public.delete_message(v_msg);
  SELECT count(*) INTO v_count FROM public.place_updates WHERE message_id = v_msg;
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: delete_message left a place''s point';
  END IF;

  -- A paused space refuses a place, like any other send.
  UPDATE public.relationships SET status = 'paused' WHERE id = v_rel;
  BEGIN
    PERFORM public.post_place_update(v_rel, 'Somewhere', NULL, 5.6, -0.2);
  EXCEPTION WHEN OTHERS THEN
    v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a place was posted into a paused space';
  END IF;
END $$;

-- The signature, its grants and the entry gate are unchanged.
DO $$
DECLARE
  v_src text;
BEGIN
  SELECT p.prosrc INTO v_src FROM pg_proc p
   WHERE p.oid = 'public.post_place_update(uuid,text,text,numeric,numeric,text,text,text,integer,integer)'::regprocedure;
  IF v_src NOT LIKE '%private.account_ready%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: post_place_update lost its entry gate';
  END IF;
  IF has_function_privilege('anon',
       'public.post_place_update(uuid,text,text,numeric,numeric,text,text,text,integer,integer)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: anon can post a place';
  END IF;
  IF NOT has_function_privilege('authenticated',
       'public.post_place_update(uuid,text,text,numeric,numeric,text,text,text,integer,integer)', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a member cannot post a place';
  END IF;
  IF has_function_privilege('authenticated',
       'public.messages_place_point_on_delete()', 'EXECUTE') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the delete trigger function is callable';
  END IF;
END $$;

-- Fix pass (final review M-2, M-4): a place's words never change (no
-- edit), and its point belongs to its sender's own place message: the
-- partner cannot attach a second row to it, nor anyone a row to a message
-- that is not their own place.
CREATE FUNCTION pg_temp.sl_as(p uuid) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM set_config('request.jwt.claim.sub', p::text, true);
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', p, 'role', 'authenticated')::text, true);
END $$;
CREATE FUNCTION pg_temp.sl_admin() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE 'RESET ROLE';
  PERFORM set_config('request.jwt.claim.sub', '', true);
  PERFORM set_config('request.jwt.claims', '', true);
END $$;
GRANT EXECUTE ON FUNCTION pg_temp.sl_as(uuid), pg_temp.sl_admin() TO authenticated;

DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-00000000f101';
  b uuid := '00000000-0000-0000-0000-00000000f102';
  v_rel uuid;
  v_place uuid;
  v_text uuid;
  v_refused boolean;
  v_count int;
BEGIN
  INSERT INTO public.relationships(user_a, user_b, status)
  VALUES (a, b, 'active') RETURNING id INTO v_rel;

  PERFORM pg_temp.sl_as(a);
  v_place := public.post_place_update(v_rel, 'Osu Castle', NULL, 5.5476, -0.1925);

  -- M-2: no edit of a place, even within the 5 minutes.
  v_refused := false;
  BEGIN
    PERFORM public.edit_message(v_place, 'Somewhere else');
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a place message was edited';
  END IF;

  -- M-4: the partner cannot attach a row to my place message.
  PERFORM pg_temp.sl_as(b);
  v_refused := false;
  BEGIN
    INSERT INTO public.place_updates (relationship_id, user_id, message_id, label)
    VALUES (v_rel, b, v_place, 'Not here');
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the partner attached a place row to my place message';
  END IF;

  -- Nor can I add a second row to my own place message.
  PERFORM pg_temp.sl_as(a);
  v_refused := false;
  BEGIN
    INSERT INTO public.place_updates (relationship_id, user_id, message_id, label)
    VALUES (v_rel, a, v_place, 'Second');
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a place message took a second place row';
  END IF;

  -- Nor attach a place row to a message that is not a place.
  INSERT INTO public.messages (relationship_id, sender_id, client_message_id, content)
  VALUES (v_rel, a, gen_random_uuid(), 'hello') RETURNING id INTO v_text;
  v_refused := false;
  BEGIN
    INSERT INTO public.place_updates (relationship_id, user_id, message_id, label)
    VALUES (v_rel, a, v_text, 'Sneaky');
  EXCEPTION WHEN OTHERS THEN v_refused := true;
  END;
  IF NOT v_refused THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a place row was attached to a text message';
  END IF;
  PERFORM pg_temp.sl_admin();

  SELECT count(*) INTO v_count FROM public.place_updates WHERE message_id = v_place;
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the place message has % rows', v_count;
  END IF;
  IF (SELECT content FROM public.messages WHERE id = v_place) IS DISTINCT FROM 'Osu Castle' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the place''s words changed';
  END IF;
  -- Its sender can still delete it (the 5-minute rule), and the point goes.
  PERFORM pg_temp.sl_as(a);
  PERFORM public.delete_message(v_place);
  PERFORM pg_temp.sl_admin();
  IF EXISTS (SELECT 1 FROM public.place_updates WHERE message_id = v_place) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: delete_message left the point after the guard';
  END IF;
END $$;

ROLLBACK;
