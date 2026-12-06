-- Snakes and Ladders and Word Hunt end only the game they were asked about;
-- a Word Hunt nobody has started can be ended; a generic invitation has its
-- board or its puzzle.
--
-- WHAT WAS WRONG.
--   1. snakes_decline_session (20260935110000:253-292) abandons a Snakes and
--      Ladders game in any state but abandoned or completed, and writes no
--      reason. The app reads the game, then calls it: a Cancel invitation
--      sent in the instant the partner joined ends the game the partner just
--      joined.
--   2. word_hunt_decline_session (20260936190000:30-89) refuses every
--      session that is not an invitation, so an accepted Word Hunt nobody
--      has started cannot be ended: it lapses a day later.
--   3. game_invite_create (20260937140000:80-212) inserts a bare session row
--      for every allowed type: a Snakes and Ladders game with no board (its
--      first roll answers NOT_FOUND) and a Word Hunt with no puzzle.
--
-- Both ends take the state the caller's screen was drawn for and end the
-- game under the session's row lock only if it is still in that state. The
-- old functions are NOT changed and stay for the old app (trap 3: a changed
-- contract gets a new name, never a second overload). An earlier draft of
-- this file restated word_hunt_decline_session to accept an active hunt
-- with no attempt; that let the old app's Cancel invitation, crossing the
-- partner's Join, end the hunt the partner had just joined. It is not
-- restated: its definition is the one 20260936190000 left.
--
-- 1. public.snakes_end_session(p_session_id uuid, p_expected_status text) --
--    NEW. 'invited' for Cancel invitation and Not now, 'active' for Leave game.
--      {ok: true, existing: false}  ended: abandoned, abandon_reason
--                                   'user_initiated', no turn
--      {ok: true, existing: true}   it was already abandoned (one end is one end)
--      STATE_CHANGED                it moved on (joined, finished, or not yet
--                                   joined when the caller thought it was);
--                                   nothing is written
--      INVALID_INPUT                p_expected_status is not 'invited' or 'active'
--      UNAUTHORIZED, NOT_FOUND (no such Snakes and Ladders game), FORBIDDEN
--    snakes_error(text) is not restated: STATE_CHANGED is not one of its
--    codes; it keeps the code and answers its fallback sentence, which no
--    app shows. snakes_decline_session is NOT changed.
--
-- 2. public.word_hunt_end_session(p_session_id uuid, p_expected_status text) --
--    NEW. 'invited' for Cancel invitation and Not now, 'active' for End hunt
--    on the Start step. It makes the checks word_hunt_decline_session makes,
--    in its order (the caller; the session, locked; the couple), then:
--      {ok: true, existing: true}   the hunt is already abandoned or
--                                   completed -- exactly what the old
--                                   decline answers for a hunt that is over
--      STATE_CHANGED                its status is not the one expected;
--                                   nothing is written
--      GAME_IN_PROGRESS             expected 'active', and either partner has
--                                   an attempt row (in progress or over): the
--                                   griefing case of 20260936190000:9-27
--                                   stays closed -- nobody may end a hunt the
--                                   other is in, and be handed the answer
--      {ok: true, existing: false}  ended, with the old decline's writes: any
--                                   in-progress attempt closed (none can
--                                   exist here; kept as the decline keeps
--                                   it), the session abandoned, abandoned_at,
--                                   COALESCE(abandon_reason, 'user_initiated'),
--                                   no turn
--      INVALID_INPUT, UNAUTHORIZED, NOT_FOUND (no such Word Hunt), FORBIDDEN
--    word_hunt_error(text) is not restated: for STATE_CHANGED, a code it does
--    not know, it answers {"code": "STATE_CHANGED", "error": true, "message":
--    "Something went wrong. Please try again."} -- the code survives.
--    Why "no attempt row" is safe to decide here: word_hunt_start takes the
--    session's row lock before it inserts an attempt (20260936210000:198-250,
--    the only insert into word_hunt_attempts), and this function takes the
--    same lock first, so the EXISTS (a new statement, after the lock) sees
--    every committed attempt. An abandoned hunt shows its placement to both:
--    here nobody had looked. word_hunt_decline_session is NOT changed.
--
-- 3. public.game_invite_create(uuid, text, text, text) -- RESTATED from its
--    last definition, 20260937140000_game_invite_36q_rounds.sql lines
--    80-212. Grants: 20260937140000 lines 214-217, repeated below; no later
--    migration changed them (checked on the database: authenticated may
--    execute, anon and PUBLIC may not). Not a wrapped function (no __ungated
--    twin); same signature, no second overload. The diff is one block added,
--    after the INVALID_INPUT block and before the relationship check:
--      diff <(sed -n '80,212p' 20260937140000_game_invite_36q_rounds.sql) \
--           <(sed -n '307,448p' this file)
--      37a38,46
--      >   -- Snakes and Ladders and Word Hunt are made by their own create, with
--      >   -- its board or its puzzle (20261201100040).
--      >   IF p_game_type = 'snakes_and_ladders' THEN
--      >     RETURN public.snakes_create_session(p_relationship_id, p_idempotency_key);
--      >   END IF;
--      >   IF p_game_type = 'word_hunt' THEN
--      >     RETURN public.word_hunt_create_session(p_relationship_id, p_idempotency_key);
--      >   END IF;
--      >
--    Everything else is identical, and every other game type takes the old
--    path unchanged. The block delegates rather than copies: each game's own
--    create (snakes_create_session, 20260935160000:133-230;
--    word_hunt_create_session, 20260936120000:238-382) holds its membership
--    check, its locks, its sweep, its limiter and its board or puzzle, and
--    answers {session_id, existing} or an error object {error, code,
--    message} -- the shape game_invite_create answers. game_invite_type_
--    allowed is not touched. What the old path did for these two types, and
--    whether the delegated path does it:
--      the caller and the arguments checked (UNAUTHORIZED, INVALID_INPUT,
--        the tone)                     yes: checked here, before the block
--      a member of an active couple    yes, and stricter: the game's create
--        (FORBIDDEN)                   also refuses an archived chat
--      the couple's advisory lock      yes (both creates)
--      the key's advisory lock         Snakes yes; Word Hunt no (as its own
--                                      create always was: two creates with
--                                      one key in two couples are kept apart
--                                      by the key table's primary key)
--      the same key: the same game; the same key for another game or couple
--        refused                       yes (both)
--      a live game of the type handed back (existing true)
--                                      yes, after the game's own expiry sweep
--      five new games an hour, counting every game (RATE_LIMITED)
--                                      yes (both; the same count)
--      the session row (invited)       yes, now with its board or puzzle and
--                                      the game's own rounds counters
--      the invitation push (notify_game_invite) and the chat card
--        (post_game_message)           yes: both are AFTER INSERT triggers on
--                                      game_sessions, whichever function inserts
--      the idempotency key row         yes (both)
--      the tone column = p_tone and intimate_consent_a = (p_tone =
--        'intimate')                   no: the column defaults ('connecting',
--                                      false). Neither game has a tone, reads
--                                      it or shows it; nothing reads them.
--
-- LOCK ORDER (Tasks 1 and 2: the session's game_sessions row first, before
-- any round, attempt, chat card message (M) or queue row (Q)).
--   snakes_end_session: the session row FOR UPDATE is its first lock; the
--     relationship is a plain read; the UPDATE of that row then fires
--     game_push_on_session_change (abandoned: game_cancel_turn_push takes the
--     same row FOR NO KEY UPDATE -- already held -- then cancels Q) and
--     resurface_game_message (M): S -> Q -> M, as every session update.
--     A refused end writes nothing and fires nothing.
--   word_hunt_end_session: the session row FOR UPDATE is its first lock; the
--     relationship and word_hunt_attempts are plain reads after it (the
--     EXISTS takes no lock); then the attempt sweep (no rows) and the session
--     UPDATE with the same triggers: S -> attempts -> Q -> M, the order of
--     word_hunt_start (S, then the attempt insert) and of the old decline.
--   game_invite_create: nothing before the new block takes a lock; the
--     delegated create takes the couple's advisory lock (and Snakes' key
--     lock) before any row: its expiry sweep updates stale sessions (each S
--     -> Q -> M), then the new session row is inserted (notify_game_invite
--     inserts Q, post_game_message inserts M), then the key. Other types:
--     unchanged.
-- No trigger is added by this file. In a couple that is not active, an end's
-- UPDATE raises lifecycle:not_active from aa_game_write_guard, as the old
-- declines' do.
--
-- OLD APP, NEW SERVER; NEW APP, OLD SERVER.
--   snakes_end_session: the old app does not call it; snakes_decline_session
--     is unchanged. The new app (Task 10) on an old server finds it missing
--     and sends the old decline after its read, as today.
--   word_hunt_end_session: the old app does not call it;
--     word_hunt_decline_session is unchanged (the old app's Cancel invitation
--     answers exactly as before, GAME_IN_PROGRESS across a Join included).
--     The new app (Task 11) on an old server finds it missing and falls back
--     to the old decline: End hunt on Start is then refused GAME_IN_PROGRESS
--     and says "This hunt could not be ended. It may already have begun."
--   game_invite_create: nothing in either app calls it for these two games
--     (the chat composer is unreachable).
--
-- Pinned by supabase/tests/snakes_word_hunt_rules_contracts.sql and the race
-- scripts supabase/tests/snakes_end_concurrent_test.sh and
-- supabase/tests/word_hunt_end_concurrent_test.sh.

-- ---------------------------------------------------------------------
-- 1. Snakes and Ladders: end the game it was asked about, or nothing.
-- ---------------------------------------------------------------------
CREATE FUNCTION public.snakes_end_session(p_session_id uuid, p_expected_status text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
BEGIN
  IF v_user IS NULL THEN
    RETURN public.snakes_error('UNAUTHORIZED');
  END IF;
  IF p_expected_status IS NULL OR p_expected_status NOT IN ('invited', 'active') THEN
    RETURN public.snakes_error('INVALID_INPUT');
  END IF;

  -- The session's row first: the lock every game write takes before
  -- anything else (20261201100020, LOCK ORDER).
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'snakes_and_ladders'
   FOR UPDATE;
  IF NOT FOUND THEN
    RETURN public.snakes_error('NOT_FOUND');
  END IF;

  SELECT * INTO v_rel FROM public.relationships
   WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a <> v_user AND v_rel.user_b <> v_user) THEN
    RETURN public.snakes_error('FORBIDDEN');
  END IF;

  -- One end is one end.
  IF v_session.status = 'abandoned' THEN
    RETURN jsonb_build_object('ok', true, 'existing', true);
  END IF;

  -- The game moved on between the caller's read and this write: the
  -- partner joined, the game finished, or it was not joined yet.
  IF v_session.status <> p_expected_status THEN
    RETURN public.snakes_error('STATE_CHANGED');
  END IF;

  UPDATE public.game_sessions
     SET status = 'abandoned', abandoned_at = now(),
         abandon_reason = 'user_initiated', current_turn_user_id = NULL
   WHERE id = p_session_id;

  RETURN jsonb_build_object('ok', true, 'existing', false);
END;
$$;

REVOKE ALL ON FUNCTION public.snakes_end_session(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.snakes_end_session(uuid, text) TO authenticated;

-- ---------------------------------------------------------------------
-- 2. Word Hunt: end the hunt it was asked about, or nothing.
-- ---------------------------------------------------------------------
CREATE FUNCTION public.word_hunt_end_session(p_session_id uuid, p_expected_status text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
  v_now timestamptz;
BEGIN
  IF v_user IS NULL THEN
    RETURN public.word_hunt_error('UNAUTHORIZED');
  END IF;
  IF p_expected_status IS NULL OR p_expected_status NOT IN ('invited', 'active') THEN
    RETURN public.word_hunt_error('INVALID_INPUT');
  END IF;

  -- The session's row first: the lock word_hunt_start takes before it
  -- inserts an attempt, so "no attempt row" below is decided under it.
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'word_hunt'
   FOR UPDATE;
  IF NOT FOUND THEN
    RETURN public.word_hunt_error('NOT_FOUND');
  END IF;

  v_now := clock_timestamp();

  SELECT * INTO v_rel FROM public.relationships
   WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a <> v_user AND v_rel.user_b <> v_user) THEN
    RETURN public.word_hunt_error('FORBIDDEN');
  END IF;

  -- A hunt that is over: one end is one end (as word_hunt_decline_session).
  IF v_session.status IN ('abandoned', 'completed') THEN
    RETURN jsonb_build_object('ok', true, 'existing', true);
  END IF;

  -- The hunt moved on between the caller's read and this write: the
  -- partner joined, or it was not joined yet.
  IF v_session.status <> p_expected_status THEN
    RETURN public.word_hunt_error('STATE_CHANGED');
  END IF;

  -- Once either partner has an attempt row, in progress or over, the hunt
  -- is not one person's to end (20260936190000:9-27).
  IF p_expected_status = 'active' AND EXISTS (
       SELECT 1 FROM public.word_hunt_attempts a
        WHERE a.session_id = p_session_id) THEN
    RETURN public.word_hunt_error('GAME_IN_PROGRESS');
  END IF;

  -- The old decline's writes, unchanged. No attempt can be in progress
  -- here; the sweep is kept as the decline keeps it.
  UPDATE public.word_hunt_attempts
     SET status = 'timed_out',
         finished_at = GREATEST(v_now, started_at)
   WHERE session_id = p_session_id AND status = 'in_progress';

  UPDATE public.game_sessions
     SET status = 'abandoned', abandoned_at = v_now,
         abandon_reason = COALESCE(abandon_reason, 'user_initiated'),
         current_turn_user_id = NULL
   WHERE id = p_session_id;

  RETURN jsonb_build_object('ok', true, 'existing', false);
END;
$$;

REVOKE ALL ON FUNCTION public.word_hunt_end_session(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.word_hunt_end_session(uuid, text) TO authenticated;

-- ---------------------------------------------------------------------
-- 3. The generic invite: Snakes and Ladders and Word Hunt by their own create.
--    Restated from 20260937140000:80-212; the diff is in the header.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.game_invite_create(
  p_relationship_id uuid,
  p_game_type text,
  p_idempotency_key text,
  p_tone text DEFAULT 'connecting'
)
RETURNS jsonb
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session uuid;
  v_key_relationship uuid;
  v_key_game_type text;
  v_recent int;
  v_rounds int;
  v_journey uuid;
BEGIN
  IF v_user IS NULL THEN
    RETURN public.game_invite_error('UNAUTHORIZED');
  END IF;

  IF p_relationship_id IS NULL
     OR p_game_type IS NULL
     OR p_idempotency_key IS NULL
     OR length(p_idempotency_key) = 0
     OR length(p_idempotency_key) > 200
     OR NOT public.game_invite_type_allowed(p_game_type)
     OR p_tone IS NULL
     OR p_tone NOT IN ('connecting', 'playful', 'romantic', 'intimate')
  THEN
    RETURN public.game_invite_error('INVALID_INPUT');
  END IF;

  -- Snakes and Ladders and Word Hunt are made by their own create, with
  -- its board or its puzzle (20261201100040).
  IF p_game_type = 'snakes_and_ladders' THEN
    RETURN public.snakes_create_session(p_relationship_id, p_idempotency_key);
  END IF;
  IF p_game_type = 'word_hunt' THEN
    RETURN public.word_hunt_create_session(p_relationship_id, p_idempotency_key);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.relationships
     WHERE id = p_relationship_id
       AND status = 'active'
       AND (user_a = v_user OR user_b = v_user)
  ) THEN
    RETURN public.game_invite_error('FORBIDDEN');
  END IF;

  PERFORM pg_advisory_xact_lock(hashtext(p_relationship_id::text));
  PERFORM pg_advisory_xact_lock(hashtext(p_idempotency_key));

  SELECT k.session_id, s.relationship_id, s.game_type
    INTO v_session, v_key_relationship, v_key_game_type
    FROM public.session_idempotency_keys k
    JOIN public.game_sessions s ON s.id = k.session_id
   WHERE k.key = p_idempotency_key;
  IF v_session IS NOT NULL THEN
    IF v_key_relationship <> p_relationship_id THEN
      RETURN public.game_invite_error('FORBIDDEN');
    END IF;
    IF v_key_game_type <> p_game_type THEN
      RETURN public.game_invite_error('INVALID_INPUT');
    END IF;
    RETURN jsonb_build_object('session_id', v_session, 'existing', true);
  END IF;

  SELECT id INTO v_session
    FROM public.game_sessions
   WHERE relationship_id = p_relationship_id
     AND game_type = p_game_type
     AND status IN ('invited', 'active')
   ORDER BY created_at DESC
   LIMIT 1;
  IF v_session IS NOT NULL THEN
    RETURN jsonb_build_object('session_id', v_session, 'existing', true);
  END IF;

  SELECT count(*) INTO v_recent
    FROM public.game_sessions
   WHERE relationship_id = p_relationship_id
     AND created_at > now() - interval '1 hour';
  IF v_recent >= 5 THEN
    RETURN public.game_invite_error('RATE_LIMITED');
  END IF;

  v_rounds := public.game_invite_total_rounds(p_game_type);

  IF p_game_type = '36_questions' THEN
    SELECT id INTO v_journey
      FROM public.thirty_six_question_journeys
     WHERE relationship_id = p_relationship_id
       AND status = 'in_progress'
     ORDER BY created_at DESC
     LIMIT 1;

    IF v_journey IS NULL THEN
      INSERT INTO public.thirty_six_question_journeys (
        relationship_id, status
      ) VALUES (p_relationship_id, 'in_progress')
      RETURNING id INTO v_journey;
    END IF;
  END IF;

  INSERT INTO public.game_sessions (
    relationship_id, initiator_id, game_type, status, tone,
    total_rounds, current_round,
    intimate_consent_a,
    journey_id, chapter
  ) VALUES (
    p_relationship_id, v_user, p_game_type, 'invited', p_tone,
    v_rounds,
    CASE WHEN v_rounds > 0 THEN 1 ELSE 0 END,
    p_tone = 'intimate',
    v_journey,
    CASE WHEN p_game_type = '36_questions' THEN 1 ELSE NULL END
  ) RETURNING id INTO v_session;

  -- The twelve questions, so every path into the chapter finds a real
  -- one rather than only the path that happens to build them.
  IF p_game_type = '36_questions' THEN
    PERFORM public.game_invite_build_36q_rounds(v_session, 1);
  END IF;

  IF p_game_type = 'love_map' THEN
    UPDATE public.game_sessions
       SET status = 'active', started_at = now()
     WHERE id = v_session;
  END IF;

  INSERT INTO public.session_idempotency_keys (key, session_id)
  VALUES (p_idempotency_key, v_session);

  RETURN jsonb_build_object('session_id', v_session, 'existing', false);
END;
$$;

REVOKE ALL ON FUNCTION public.game_invite_create(uuid, text, text, text)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.game_invite_create(uuid, text, text, text)
  TO authenticated;
