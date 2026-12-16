-- Games inside the chat: the 2026-12-06 review's server fixes.
--
-- These contracts pin docs/reviews/2026-12-06-games-in-chat-review.md as
-- fixed by 20261214100000..20261214100310:
--   I-1  a game card or a card's trail queues no ordinary chat push;
--   I-2  the invitation push respects push_enabled and the quiet state, and
--        is cancelled when the session leaves 'invited';
--   I-3  one open session per couple and game;
--   M-1  edit_message / delete_message refuse a game card and its trail;
--   M-2  a couple leaving 'active' ends every open game;
--   M-8  no client DELETE on game_sessions;
--   M-9  game_invite_accept refuses the inviter and games with their own accept;
--   M-10 mark_thirty_six_questions_seen answers only a member.
--
-- Run on attune_spec3a only. BEGIN; ... ROLLBACK;. Callers are set through
-- request.jwt.claims (pg_temp.act); the queue and the outbox are read as the
-- table owner. Each RAISE names the block it protects.
BEGIN;

INSERT INTO auth.users(id) VALUES
  ('00000000-0000-0000-0000-0000000d6c01'),
  ('00000000-0000-0000-0000-0000000d6c02'),
  ('00000000-0000-0000-0000-0000000d6c03') ON CONFLICT DO NOTHING;
INSERT INTO public.users(id, phone, display_name, timezone) VALUES
  ('00000000-0000-0000-0000-0000000d6c01', '+15554561201', 'Araminta', NULL),
  ('00000000-0000-0000-0000-0000000d6c02', '+15554561202', 'Bertrand', NULL),
  ('00000000-0000-0000-0000-0000000d6c03', '+15554561203', 'Outsider', NULL)
  ON CONFLICT (id) DO NOTHING;
DELETE FROM public.notification_settings
 WHERE user_id IN ('00000000-0000-0000-0000-0000000d6c01',
                   '00000000-0000-0000-0000-0000000d6c02');
DELETE FROM public.quiet_states
 WHERE user_id IN ('00000000-0000-0000-0000-0000000d6c01',
                   '00000000-0000-0000-0000-0000000d6c02');

INSERT INTO public.relationships(id, user_a, user_b, status)
VALUES ('00000000-0000-0000-0000-0000000d6ce1',
        '00000000-0000-0000-0000-0000000d6c01',
        '00000000-0000-0000-0000-0000000d6c02', 'active')
ON CONFLICT (id) DO NOTHING;

CREATE FUNCTION pg_temp.act(p_user uuid) RETURNS void
LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims',
    CASE WHEN p_user IS NULL THEN ''
         ELSE json_build_object('sub', p_user, 'role', 'authenticated')::text END,
    true);
$$;

-- The five-an-hour limit is not what these blocks test.
CREATE FUNCTION pg_temp.unthrottle() RETURNS void
LANGUAGE sql AS $$
  UPDATE public.game_sessions SET created_at = created_at - interval '2 hours'
   WHERE relationship_id = '00000000-0000-0000-0000-0000000d6ce1';
$$;

-- Ends every open session of the couple, as the table owner.
CREATE FUNCTION pg_temp.close_all() RETURNS void
LANGUAGE sql AS $$
  UPDATE public.game_sessions SET status = 'completed', completed_at = now()
   WHERE relationship_id = '00000000-0000-0000-0000-0000000d6ce1'
     AND status IN ('invited', 'active');
$$;

-- The invitation pushes of one session, by status.
CREATE FUNCTION pg_temp.invites(p_session uuid, p_status text)
RETURNS bigint LANGUAGE sql AS $$
  SELECT count(*) FROM public.scheduled_notifications
   WHERE metadata->>'type' = 'game_invite'
     AND metadata->>'session_id' = p_session::text
     AND status = p_status;
$$;

-- An invitation made the way the phone makes it: a's INSERT as authenticated.
CREATE FUNCTION pg_temp.invite(p_type text) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE sid uuid;
BEGIN
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000d6c01');
  SET LOCAL ROLE authenticated;
  INSERT INTO public.game_sessions(
    relationship_id, initiator_id, game_type, tone, status, total_rounds, current_round)
  VALUES ('00000000-0000-0000-0000-0000000d6ce1',
          '00000000-0000-0000-0000-0000000d6c01', p_type, 'playful', 'invited',
          CASE WHEN p_type = 'truth_or_dare' THEN 10 ELSE 3 END, 1)
  RETURNING id INTO sid;
  RESET ROLE;
  RETURN sid;
END $$;

-- ---------------------------------------------------------------------
-- I-1 A game card queues no chat push; an ordinary message still does.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000d6c01';
  b uuid := '00000000-0000-0000-0000-0000000d6c02';
  rel uuid := '00000000-0000-0000-0000-0000000d6ce1';
  sid uuid;
  card uuid;
  trail uuid;
  msg uuid;
BEGIN
  sid := pg_temp.invite('truth_or_dare');
  SELECT id INTO card FROM public.messages WHERE game_session_id = sid;
  IF card IS NULL THEN
    RAISE EXCEPTION 'fixture (I-1): the invitation posted no card';
  END IF;
  IF EXISTS (SELECT 1 FROM public.message_notification_outbox WHERE message_id = card) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (I-1): a game card queued an ordinary chat push';
  END IF;
  -- The safety outbox and the counter are kept.
  IF NOT EXISTS (SELECT 1 FROM public.message_safety_outbox WHERE message_id = card) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (I-1): the game card lost its safety outbox row';
  END IF;

  -- The trail a move leaves.
  PERFORM public.leave_game_trail(card);
  SELECT id INTO trail FROM public.messages
   WHERE relationship_id = rel AND media_type = 'game_trail'
   ORDER BY created_at DESC LIMIT 1;
  IF trail IS NULL THEN
    RAISE EXCEPTION 'fixture (I-1): no trail was left';
  END IF;
  IF EXISTS (SELECT 1 FROM public.message_notification_outbox WHERE message_id = trail) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (I-1): a card''s trail queued an ordinary chat push';
  END IF;

  -- Control: an ordinary message from a still queues b's push.
  INSERT INTO public.messages(relationship_id, sender_id, client_message_id, content, source)
  VALUES (rel, a, gen_random_uuid(), 'hello', 'native') RETURNING id INTO msg;
  IF NOT EXISTS (SELECT 1 FROM public.message_notification_outbox
                  WHERE message_id = msg AND recipient_id = b) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (I-1 control): an ordinary message queued no chat push';
  END IF;
  PERFORM pg_temp.close_all();
END $$;

-- ---------------------------------------------------------------------
-- I-2 The invitation push: push off, quiet, and the control.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  b uuid := '00000000-0000-0000-0000-0000000d6c02';
  sid uuid;
BEGIN
  PERFORM pg_temp.unthrottle();
  INSERT INTO public.notification_settings(user_id, push_enabled) VALUES (b, false);
  sid := pg_temp.invite('mirror');
  IF pg_temp.invites(sid, 'pending') <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (I-2): an invitation push was queued for a person with pushes off';
  END IF;
  DELETE FROM public.notification_settings WHERE user_id = b;
  PERFORM pg_temp.close_all();

  INSERT INTO public.quiet_states(user_id, kind, until)
  VALUES (b, 'hard_time', now() + interval '3 days');
  sid := pg_temp.invite('mirror');
  IF pg_temp.invites(sid, 'pending') <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (I-2): an invitation push was queued for a person in a quiet state';
  END IF;
  DELETE FROM public.quiet_states WHERE user_id = b;
  PERFORM pg_temp.close_all();

  sid := pg_temp.invite('mirror');
  IF pg_temp.invites(sid, 'pending') <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (I-2 control): an invitation queued % pushes, expected one',
      pg_temp.invites(sid, 'pending');
  END IF;
  PERFORM pg_temp.close_all();
END $$;

-- ---------------------------------------------------------------------
-- I-2 A pending invitation push is cancelled when the session leaves
-- 'invited': cancelled by the inviter, accepted, expired by a sweep.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  b uuid := '00000000-0000-0000-0000-0000000d6c02';
  sid uuid;
BEGIN
  PERFORM pg_temp.unthrottle();
  -- Cancelled by the inviter.
  sid := pg_temp.invite('scenario');
  IF pg_temp.invites(sid, 'pending') <> 1 THEN
    RAISE EXCEPTION 'fixture (I-2 cancel): no pending invitation push';
  END IF;
  SET LOCAL ROLE authenticated;
  UPDATE public.game_sessions SET status = 'abandoned', abandoned_at = now(),
         abandon_reason = 'user_initiated' WHERE id = sid;
  RESET ROLE;
  IF pg_temp.invites(sid, 'pending') <> 0 OR pg_temp.invites(sid, 'cancelled') <> 1 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (I-2 cancel): a cancelled invitation''s push is still pending';
  END IF;

  -- Accepted by b.
  sid := pg_temp.invite('scenario');
  PERFORM pg_temp.act(b);
  SET LOCAL ROLE authenticated;
  UPDATE public.game_sessions SET status = 'active', started_at = now() WHERE id = sid;
  RESET ROLE;
  IF pg_temp.invites(sid, 'pending') <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (I-2 accept): an accepted invitation''s push is still pending';
  END IF;
  PERFORM pg_temp.close_all();

  -- Expired by a sweep with no signed-in caller.
  sid := pg_temp.invite('scenario');
  PERFORM pg_temp.act(NULL);
  UPDATE public.game_sessions SET status = 'abandoned', abandoned_at = now(),
         abandon_reason = 'invite_expired' WHERE id = sid;
  IF pg_temp.invites(sid, 'pending') <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (I-2 expire): an expired invitation''s push is still pending';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- I-3 One open session per couple and game.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  sid uuid;
  refused boolean;
  t text;
BEGIN
  PERFORM pg_temp.unthrottle();
  FOREACH t IN ARRAY ARRAY['truth_or_dare', '36_questions'] LOOP
    sid := pg_temp.invite(t);
    refused := false;
    BEGIN
      PERFORM pg_temp.invite(t);
    EXCEPTION WHEN unique_violation THEN
      refused := true;
      RESET ROLE;
    END;
    IF NOT refused THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (I-3): a second open % session was made for the couple', t;
    END IF;
    -- Once the first is over, a new one is allowed.
    PERFORM pg_temp.close_all();
    PERFORM pg_temp.unthrottle();
    PERFORM pg_temp.invite(t);
    PERFORM pg_temp.close_all();
  END LOOP;
END $$;

-- ---------------------------------------------------------------------
-- M-1 A game card and its trail are never edited or deleted.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000d6c01';
  sid uuid;
  card uuid;
  trail uuid;
  m uuid;
  err text;
BEGIN
  PERFORM pg_temp.unthrottle();
  sid := pg_temp.invite('truth_or_dare');
  SELECT id INTO card FROM public.messages WHERE game_session_id = sid;
  PERFORM public.leave_game_trail(card);
  SELECT id INTO trail FROM public.messages
   WHERE relationship_id = '00000000-0000-0000-0000-0000000d6ce1'
     AND media_type = 'game_trail'
   ORDER BY created_at DESC LIMIT 1;
  PERFORM pg_temp.act(a);
  FOREACH m IN ARRAY ARRAY[card, trail] LOOP
    err := NULL;
    BEGIN
      PERFORM public.edit_message(m, 'rewritten');
    EXCEPTION WHEN OTHERS THEN err := SQLERRM;
    END;
    IF err IS DISTINCT FROM 'not_editable' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (M-1): edit_message on a game message answered %', coalesce(err, 'success');
    END IF;
    err := NULL;
    BEGIN
      PERFORM public.delete_message(m);
    EXCEPTION WHEN OTHERS THEN err := SQLERRM;
    END;
    IF err IS DISTINCT FROM 'not_deletable' THEN
      RAISE EXCEPTION 'CONTRACT VIOLATED (M-1): delete_message on a game message answered %', coalesce(err, 'success');
    END IF;
  END LOOP;
  IF (SELECT content FROM public.messages WHERE id = card) IS DISTINCT FROM 'Truth or Dare' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (M-1): the card''s label was rewritten';
  END IF;
  PERFORM pg_temp.close_all();
END $$;

-- ---------------------------------------------------------------------
-- M-8 A member cannot delete a session.
-- ---------------------------------------------------------------------
DO $$
DECLARE sid uuid;
BEGIN
  PERFORM pg_temp.unthrottle();
  sid := pg_temp.invite('truth_or_dare');
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000d6c01');
  SET LOCAL ROLE authenticated;
  DELETE FROM public.game_sessions WHERE id = sid;
  RESET ROLE;
  IF NOT EXISTS (SELECT 1 FROM public.game_sessions WHERE id = sid) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (M-8): a member hard-deleted a game session';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.messages WHERE game_session_id = sid) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (M-8): the card went with it';
  END IF;
  PERFORM pg_temp.close_all();
END $$;

-- ---------------------------------------------------------------------
-- M-9 game_invite_accept: never the inviter, never a game with its own accept.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  a uuid := '00000000-0000-0000-0000-0000000d6c01';
  b uuid := '00000000-0000-0000-0000-0000000d6c02';
  rel uuid := '00000000-0000-0000-0000-0000000d6ce1';
  sid uuid;
  v jsonb;
BEGIN
  PERFORM pg_temp.unthrottle();
  PERFORM pg_temp.act(a);
  v := public.game_invite_create(rel, 'mirror', 'd6c-m9-mirror');
  sid := (v->>'session_id')::uuid;
  IF sid IS NULL THEN RAISE EXCEPTION 'fixture (M-9): %', v; END IF;
  v := public.game_invite_accept(sid);
  IF NOT (v ? 'error') OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'invited' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (M-9): the inviter accepted their own invitation: %', v;
  END IF;
  PERFORM pg_temp.act(b);
  v := public.game_invite_accept(sid);
  IF v ? 'error' OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'active' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (M-9 control): the partner could not accept: %', v;
  END IF;
  -- Idempotent for the partner, as before.
  v := public.game_invite_accept(sid);
  IF v ? 'error' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (M-9 control): a second accept failed: %', v;
  END IF;
  PERFORM pg_temp.close_all();

  -- Snakes and Ladders has its own accept: the generic one refuses it.
  PERFORM pg_temp.unthrottle();
  PERFORM pg_temp.act(a);
  v := public.snakes_create_session(rel, 'd6c-m9-snakes');
  sid := (v->>'session_id')::uuid;
  IF sid IS NULL THEN RAISE EXCEPTION 'fixture (M-9 snakes): %', v; END IF;
  PERFORM pg_temp.act(b);
  v := public.game_invite_accept(sid);
  IF NOT (v ? 'error') OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'invited' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (M-9): the generic accept started a Snakes and Ladders game: %', v;
  END IF;
  PERFORM pg_temp.close_all();

  -- An unknown game type is refused.
  PERFORM pg_temp.unthrottle();
  INSERT INTO public.game_sessions(relationship_id, initiator_id, game_type, status)
  VALUES (rel, a, 'retired_game', 'invited') RETURNING id INTO sid;
  PERFORM pg_temp.act(b);
  v := public.game_invite_accept(sid);
  IF NOT (v ? 'error') OR (SELECT status FROM public.game_sessions WHERE id = sid) <> 'invited' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (M-9): the generic accept started an unknown game: %', v;
  END IF;
  PERFORM pg_temp.close_all();
END $$;

-- ---------------------------------------------------------------------
-- M-10 mark_thirty_six_questions_seen answers only a member.
-- ---------------------------------------------------------------------
DO $$
DECLARE
  rel uuid := '00000000-0000-0000-0000-0000000d6ce1';
  q uuid;
  refused boolean := false;
BEGIN
  SELECT id INTO q FROM public.thirty_six_questions_canonical LIMIT 1;
  IF q IS NULL THEN RAISE EXCEPTION 'fixture (M-10): no canonical question'; END IF;
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000d6c03');
  BEGIN
    PERFORM public.mark_thirty_six_questions_seen(rel, ARRAY[q]);
  EXCEPTION WHEN OTHERS THEN refused := true;
  END;
  IF NOT refused OR EXISTS (SELECT 1 FROM public.thirty_six_questions_seen
                             WHERE relationship_id = rel AND canonical_question_id = q) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (M-10): an outsider marked a couple''s questions seen';
  END IF;
  PERFORM pg_temp.act('00000000-0000-0000-0000-0000000d6c01');
  PERFORM public.mark_thirty_six_questions_seen(rel, ARRAY[q]);
  IF NOT EXISTS (SELECT 1 FROM public.thirty_six_questions_seen
                  WHERE relationship_id = rel AND canonical_question_id = q) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (M-10 control): a member could not mark a question seen';
  END IF;
END $$;

-- ---------------------------------------------------------------------
-- M-2 A couple leaving 'active' ends every open game (last: it pauses
-- the couple).
-- ---------------------------------------------------------------------
DO $$
DECLARE
  rel uuid := '00000000-0000-0000-0000-0000000d6ce1';
  s1 uuid;
  s2 uuid;
BEGIN
  PERFORM pg_temp.unthrottle();
  s1 := pg_temp.invite('truth_or_dare');
  s2 := pg_temp.invite('mirror');
  UPDATE public.game_sessions SET status = 'active' WHERE id = s2;
  PERFORM pg_temp.act(NULL);
  UPDATE public.relationships SET status = 'paused' WHERE id = rel;
  IF EXISTS (SELECT 1 FROM public.game_sessions
              WHERE id IN (s1, s2) AND status IN ('invited', 'active')) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (M-2): a paused couple still has an open game';
  END IF;
  IF EXISTS (SELECT 1 FROM public.game_sessions
              WHERE id IN (s1, s2) AND (status <> 'abandoned' OR abandoned_at IS NULL)) THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (M-2): a paused couple''s game was not ended as abandoned';
  END IF;
  IF pg_temp.invites(s1, 'pending') <> 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED (M-2): the ended invitation''s push is still pending';
  END IF;
END $$;

ROLLBACK;
