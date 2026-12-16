-- Pool (8-ball), the server referee, part 1: the schema, the session's life
-- (create, accept, end, lapse), the reads and the recording trim. Plan:
-- docs/superpowers/plans/2026-12-16-eight-ball.md, Task 14; spec
-- docs/superpowers/specs/2026-12-16-eight-ball-design.md §5, §6, §7. The shot
-- writer and resigning follow in 20270113100910.
--
-- Every statement is re-runnable (ADD COLUMN IF NOT EXISTS, DROP ... IF
-- EXISTS then ADD/CREATE, CREATE OR REPLACE, CREATE ... IF NOT EXISTS), so
-- while this file is under review it is edited in place and re-applied.
--
-- WHAT IT ADDS.
--   game_sessions: pool_breaker_user_id, pool_shot_no (NOT NULL DEFAULT 0),
--     pool_phase, pool_solids_user_id, pool_ball_in_hand (NOT NULL DEFAULT
--     false), pool_balls, pool_result_reason (NULL / default for every other
--     game), their CHECKs, and game_sessions_pool_result_shape: a completed
--     pool game has a reason, and has a winner exactly when the reason is not
--     shot_limit (Spec §5).
--   public.pool_shots: one row per shot. RLS on and NO policy; every
--     privilege revoked from PUBLIC, anon and authenticated; service_role
--     may SELECT and INSERT only (a shot is never edited by a client; the
--     sweep, running as the owner, sets rec NULL; the session's ON DELETE
--     CASCADE removes them). Clients read shots only through get_pool_state.
--   pool_rack() -- the fifteen object balls of Spec §3.1 as [[id, x, y], ...]
--     in u, apex on the foot spot (0, 9906), rows towards the foot rail,
--     row pitch 990, ball pitch 1144, each row's balls left to right (x
--     rising): 1 / 10 2 / 3 8 11 / 12 4 13 5 / 6 14 7 15 9; listed in id
--     order, as PoolTable.rack() lists them. No cue ball: the break is taken
--     with ball in hand.
--   pool_inactivity() -- '14 days'; pool_shot_limit() -- 200.
--   pool_error(p_code) -- {error, code, message} in chess_error's shape with
--     Pool's codes (STALE_SHOT for STALE_MOVE, BAD_RECORDING; no draw codes);
--     messages are generic and never carry a table, an id or SQL text.
--   pool_create_session, pool_accept_session, pool_end_session,
--     get_pool_state, get_active_pool_session, expire_pool_for_relationship,
--     expire_pool_sessions; trigger pool_session_starts; cron job
--     'expire-pool-sessions' ('37 * * * *').
--
-- MIRRORED FROM CHESS (each is its twin in 20270113100800, as live on
-- attune_spec3a after 20270113100830), with only these differences.
--   pool_create_session = chess_create_session (live, 20270113100830).
--     Differences: pool_error; the key's game type compared with 'pool'; the
--     sweep is expire_pool_for_relationship; the open game looked up is a
--     'pool' one; the row inserted is game_type 'pool', pool_phase 'break',
--     pool_ball_in_hand true, pool_balls = pool_rack(), pool_shot_no 0,
--     pool_breaker_user_id = the member who did not create it (Spec §6: the
--     partner who accepts breaks, as Chess's White, 20270113100830).
--   pool_session_starts = chess_session_starts: BEFORE UPDATE, WHEN game_type
--     = 'pool' AND invited -> active: current_turn_user_id :=
--     pool_breaker_user_id, started_at := COALESCE(started_at, now()).
--   pool_accept_session = chess_accept_session. Differences: 'pool';
--     pool_error.
--   pool_end_session = chess_end_session. Differences: 'pool'; pool_error;
--     expected 'active' with pool_shot_no >= 2 answers RESIGN_INSTEAD.
--   get_pool_state = get_chess_state, with Spec §7's reply: the head
--     (session_id, relationship_id, status, abandon_reason, initiator_id,
--     user_a, user_b, breaker_user_id, phase, solids_user_id,
--     stripes_user_id, ball_in_hand, balls, shot_no, current_turn_user_id,
--     result_reason, winner_user_id, created_at, started_at, completed_at,
--     last_shot_at) and shots: those numbered above p_after_shot, the newest
--     12 at most, ascending, each {shot_no, user_id, input, rec,
--     balls_before, balls_after, verdict}. p_after_shot NULL or negative ->
--     INVALID_INPUT. stripes_user_id is the other member once solids is set.
--   get_active_pool_session = get_active_chess_session ('pool', pool_error,
--     the pool sweep, answers get_pool_state(session)).
--   expire_pool_for_relationship / expire_pool_sessions = their chess twins
--     ('pool'; the newest pool_shots.created_at, else started_at, else
--     created_at, against pool_inactivity()). expire_pool_sessions also sets
--     pool_shots.rec NULL for pool games completed or abandoned more than 7
--     days ago (Spec §5: a past game shows its result and its last table, not
--     its shots); it answers the number of games it ended.
--
-- RESTATED FROM LIVE (pg_get_functiondef / pg_policies on attune_spec3a,
-- read after Chess's four migrations and the Truth or Dare / This or That
-- migrations were applied there; each live text was checked identical to
-- its last file, apart from pg_get_functiondef's trailing layout), each with
-- 'pool' added beside 'chess' and nothing else changed. Grants repeated.
--   game_invite_type_allowed(text) -- last file 20270113100800:769-787. Diff:
--       -    'chess'
--       +    'chess',
--       +    'pool'
--   game_invite_create(uuid, text, text, text) -- last file
--     20270113100800:789-929. Diff:
--       >   -- Pool is made by its own create, with its rack and its breaker
--       >   -- (20270113100900).
--       >   IF p_game_type = 'pool' THEN
--       >     RETURN public.pool_create_session(p_relationship_id, p_idempotency_key);
--       >   END IF;
--   game_invite_accept(uuid) -- last file 20270113100800:1077-1096. Diff:
--       >   -- Pool is accepted by its own accept: the 48-hour lapse, the archived
--       >   -- chat, and the breaker to shoot (20270113100900).
--       >   IF EXISTS (SELECT 1 FROM public.game_sessions s
--       >               WHERE s.id = p_session_id AND s.game_type = 'pool') THEN
--       >     RETURN public.pool_accept_session(p_session_id);
--       >   END IF;
--   abandon_session_game(uuid) -- last file 20270113100800:981-1021. Pool
--     ends only through its own functions: a no-op for it. Diff:
--       >   -- So does Pool (20270113100900).
--       <      AND game_type IS DISTINCT FROM 'chess';
--       >      AND game_type IS DISTINCT FROM 'chess'
--       >      AND game_type IS DISTINCT FROM 'pool';
--   increment_skip_count(uuid, uuid, text) -- last file
--     20270113100800:1026-1072. Refuses pool (skip_unavailable). Diff, in
--     both UPDATEs:
--       <       AND s.game_type IS DISTINCT FROM 'chess';
--       >       AND s.game_type IS DISTINCT FROM 'chess'
--       >       AND s.game_type IS DISTINCT FROM 'pool';
--   game_queue_turn_push(uuid, uuid, text) -- last file
--     20270113100810:519-622. Diff:
--       <      ('this_or_that', 'truth_or_dare', '36_questions', 'word_hunt', 'snakes_and_ladders', 'chess') THEN
--       >      ('this_or_that', 'truth_or_dare', '36_questions', 'word_hunt', 'snakes_and_ladders', 'chess', 'pool') THEN
--     Its copy stays the neutral one ("Your move", "Game finished"); nothing
--     names the partner, the game, a ball or a result.
--   Policies game_sessions_relationship_members_insert / _update and
--     game_rounds_relationship_members_insert / _update / _delete -- last
--     file 20270113100800:936-975; pg_policies read first (roles {public},
--     same expressions). Diff in each: the array
--       ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess']
--     becomes
--       ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess', 'pool'].
--     The SELECT policies are not touched.
--
-- ALREADY LAW, NOT RESTATED.
--   One open game per couple and game type: game_sessions_one_open_per_game.
--
-- NOT TOUCHED, AND WHY.
--   game_type_display_name -- its fallback already answers 'Pool'.
--   abandon_session_games_on_relationship_change -- it ends every open game
--     but the three it names, so it ends pool when a couple pauses, ends or
--     is archived (BLOCK couple_leaves).
--   notify_game_invite and post_game_message (the chat card) -- generic
--     AFTER INSERT triggers; they fire for the pool insert.
--   game_push_on_session_change, game_cancel_turn_push, move_game_card --
--     generic; called as they are.
--   game_invite_accept__before_envelopes -- pool_session_starts stays the
--     safety net; the public wrapper no longer reaches it for pool.
--   Known, accepted limit (as Chess): game_invite_decline lets a member
--     withdraw or decline a pool invitation; it acts only on 'invited'.
--
-- TIME BOUND. pool_create_session, pool_accept_session and pool_end_session
--   SET lock_timeout = '3s'.
--
-- LOCK ORDER (20261213100020: the session's game_sessions row first).
--   pool_create_session: the couple's and the key's advisory locks, then the
--     sweep's session updates, then the insert (its AFTER INSERT triggers
--     write the push queue and the chat card), then the key row -- chess's
--     order. pool_accept_session, pool_end_session: the session row FOR
--     UPDATE first; then the one UPDATE of that row. get_pool_state: reads
--     only. expire_pool_sessions: the sessions, then pool_shots.
--
-- Pinned by supabase/tests/pool_sessions_contracts.sql.

-- ---------------------------------------------------------------------
-- 1. Schema.
-- ---------------------------------------------------------------------
ALTER TABLE public.game_sessions
  ADD COLUMN IF NOT EXISTS pool_breaker_user_id uuid,
  ADD COLUMN IF NOT EXISTS pool_shot_no integer NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS pool_phase text,
  ADD COLUMN IF NOT EXISTS pool_solids_user_id uuid,
  ADD COLUMN IF NOT EXISTS pool_ball_in_hand boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS pool_balls jsonb,
  ADD COLUMN IF NOT EXISTS pool_result_reason text;

ALTER TABLE public.game_sessions
  DROP CONSTRAINT IF EXISTS game_sessions_pool_breaker_user_id_fkey,
  DROP CONSTRAINT IF EXISTS game_sessions_pool_solids_user_id_fkey,
  DROP CONSTRAINT IF EXISTS game_sessions_pool_phase_check,
  DROP CONSTRAINT IF EXISTS game_sessions_pool_result_reason_check,
  DROP CONSTRAINT IF EXISTS game_sessions_pool_shot_no_check,
  DROP CONSTRAINT IF EXISTS game_sessions_pool_result_shape;

ALTER TABLE public.game_sessions
  ADD CONSTRAINT game_sessions_pool_breaker_user_id_fkey
    FOREIGN KEY (pool_breaker_user_id) REFERENCES auth.users(id) ON DELETE SET NULL,
  ADD CONSTRAINT game_sessions_pool_solids_user_id_fkey
    FOREIGN KEY (pool_solids_user_id) REFERENCES auth.users(id) ON DELETE SET NULL,
  ADD CONSTRAINT game_sessions_pool_phase_check
    CHECK (pool_phase IN ('break', 'open', 'groups')),
  ADD CONSTRAINT game_sessions_pool_result_reason_check
    CHECK (pool_result_reason IN ('eight_ball', 'eight_early', 'eight_wrong_pocket',
      'eight_foul', 'resignation', 'shot_limit')),
  ADD CONSTRAINT game_sessions_pool_shot_no_check
    CHECK (pool_shot_no >= 0),
  ADD CONSTRAINT game_sessions_pool_result_shape
    CHECK (game_type <> 'pool' OR status <> 'completed'
      OR (pool_result_reason IS NOT NULL
          AND (pool_result_reason = 'shot_limit') = (winner_user_id IS NULL)));

CREATE TABLE IF NOT EXISTS public.pool_shots (
  session_id uuid NOT NULL REFERENCES public.game_sessions(id) ON DELETE CASCADE,
  shot_no integer NOT NULL CHECK (shot_no >= 1),
  user_id uuid NOT NULL,
  input jsonb NOT NULL,
  rec text,
  rec_sha256 text NOT NULL,
  balls_before jsonb NOT NULL,
  balls_after jsonb NOT NULL,
  verdict jsonb NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (session_id, shot_no)
);

ALTER TABLE public.pool_shots ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.pool_shots FROM PUBLIC, anon, authenticated, service_role;
GRANT SELECT, INSERT ON public.pool_shots TO service_role;

-- ---------------------------------------------------------------------
-- 2. Constants and the error object.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.pool_rack()
RETURNS jsonb
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT '[[1,0,9906],
           [2,572,10896],
           [3,-1144,11886],
           [4,-572,12876],
           [5,1716,12876],
           [6,-2288,13866],
           [7,0,13866],
           [8,0,11886],
           [9,2288,13866],
           [10,-572,10896],
           [11,1144,11886],
           [12,-1716,12876],
           [13,572,12876],
           [14,-1144,13866],
           [15,1144,13866]]'::jsonb
$$;

-- A game with no shot for this long ends as abandoned (inactivity). Owner
-- may change it here.
CREATE OR REPLACE FUNCTION public.pool_inactivity()
RETURNS interval
LANGUAGE sql
IMMUTABLE
AS $$ SELECT interval '14 days' $$;

-- Spec §6 step 7: the game is drawn when this many shots are taken with no
-- result. Owner may change it here.
CREATE OR REPLACE FUNCTION public.pool_shot_limit()
RETURNS integer
LANGUAGE sql
IMMUTABLE
AS $$ SELECT 200 $$;

CREATE OR REPLACE FUNCTION public.pool_error(p_code text)
RETURNS jsonb
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT jsonb_build_object(
    'error', true,
    'code', p_code,
    'message', CASE p_code
      WHEN 'UNAUTHORIZED'    THEN 'Please sign in to play games.'
      WHEN 'INVALID_INPUT'   THEN 'Invalid value provided.'
      WHEN 'NOT_FOUND'       THEN 'Game session not found.'
      WHEN 'FORBIDDEN'       THEN 'You don''t have access to this game.'
      WHEN 'RATE_LIMITED'    THEN 'Slow down a moment.'
      WHEN 'SESSION_EXPIRED' THEN 'This session expired. Start a new game.'
      WHEN 'GAME_OVER'       THEN 'This game has already finished.'
      WHEN 'NOT_YOUR_TURN'   THEN 'It''s not your turn yet.'
      WHEN 'STALE_SHOT'      THEN 'The table has changed. Look at it again before you shoot.'
      WHEN 'BAD_RECORDING'   THEN 'That shot could not be checked.'
      WHEN 'STATE_CHANGED'   THEN 'This game has changed. Look at it again.'
      WHEN 'RESIGN_INSTEAD'  THEN 'This game has begun. You can resign.'
      ELSE 'Something went wrong. Please try again.'
    END
  );
$$;

-- ---------------------------------------------------------------------
-- 3. Expiry: lazily per couple, and hourly for every couple.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.expire_pool_for_relationship(
  p_relationship_id uuid
)
RETURNS void
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  UPDATE public.game_sessions s
     SET status = 'abandoned', abandoned_at = now(),
         abandon_reason = CASE WHEN s.status = 'invited'
                               THEN 'invite_expired' ELSE 'inactivity' END,
         current_turn_user_id = NULL
   WHERE s.relationship_id = p_relationship_id
     AND s.game_type = 'pool'
     AND (
       (s.status = 'invited'
        AND s.created_at < now() - interval '48 hours')
       OR
       (s.status = 'active'
        AND COALESCE(
          (SELECT max(p.created_at) FROM public.pool_shots p
            WHERE p.session_id = s.id),
          s.started_at, s.created_at
        ) < now() - public.pool_inactivity())
     );
$$;

CREATE OR REPLACE FUNCTION public.expire_pool_sessions()
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_count int;
BEGIN
  WITH expired AS (
    UPDATE public.game_sessions s
       SET status = 'abandoned', abandoned_at = now(),
           abandon_reason = CASE WHEN s.status = 'invited'
                                 THEN 'invite_expired' ELSE 'inactivity' END,
           current_turn_user_id = NULL
     WHERE s.game_type = 'pool'
       AND (
         (s.status = 'invited' AND s.created_at < now() - interval '48 hours')
         OR (
           s.status = 'active'
           AND COALESCE(
                 (SELECT max(p.created_at) FROM public.pool_shots p
                   WHERE p.session_id = s.id),
                 s.started_at, s.created_at
               ) < now() - public.pool_inactivity()
         )
       )
    RETURNING 1
  )
  SELECT count(*) INTO v_count FROM expired;

  -- Spec §5: a game that ended more than 7 days ago keeps its verdicts and
  -- tables, not its recordings.
  UPDATE public.pool_shots p
     SET rec = NULL
    FROM public.game_sessions s
   WHERE s.id = p.session_id
     AND s.game_type = 'pool'
     AND s.status IN ('completed', 'abandoned')
     AND COALESCE(s.completed_at, s.abandoned_at) < now() - interval '7 days'
     AND p.rec IS NOT NULL;

  RETURN v_count;
END;
$$;

-- ---------------------------------------------------------------------
-- 4. A pool game starts with the breaker to shoot, whichever accept starts it.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.pool_session_starts()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  NEW.current_turn_user_id := NEW.pool_breaker_user_id;
  NEW.started_at := COALESCE(NEW.started_at, now());
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS pool_session_starts ON public.game_sessions;
CREATE TRIGGER pool_session_starts
BEFORE UPDATE ON public.game_sessions
FOR EACH ROW
WHEN (NEW.game_type = 'pool' AND OLD.status = 'invited' AND NEW.status = 'active')
EXECUTE FUNCTION public.pool_session_starts();

-- ---------------------------------------------------------------------
-- 5. Create, accept, end.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.pool_create_session(
  p_relationship_id uuid,
  p_idempotency_key text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
SET lock_timeout = '3s'
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session uuid;
  v_key_relationship uuid;
  v_key_game_type text;
  v_recent int;
  v_user_a uuid;
  v_user_b uuid;
  v_breaker uuid;
BEGIN
  IF v_user IS NULL THEN
    RETURN public.pool_error('UNAUTHORIZED');
  END IF;
  IF p_relationship_id IS NULL
     OR p_idempotency_key IS NULL OR btrim(p_idempotency_key) = ''
     OR char_length(p_idempotency_key) > 200 THEN
    RETURN public.pool_error('INVALID_INPUT');
  END IF;
  SELECT user_a, user_b INTO v_user_a, v_user_b
    FROM public.relationships
   WHERE id = p_relationship_id
     AND status = 'active'
     AND chat_archived_at IS NULL
     AND (user_a = v_user OR user_b = v_user);
  IF NOT FOUND THEN
    RETURN public.pool_error('FORBIDDEN');
  END IF;

  -- Both locks are needed: relationship serialises competing invitations;
  -- key serialises the same idempotency key used across relationships.
  PERFORM pg_advisory_xact_lock(hashtext(p_relationship_id::text));
  PERFORM pg_advisory_xact_lock(hashtext(p_idempotency_key));

  SELECT k.session_id, s.relationship_id, s.game_type
    INTO v_session, v_key_relationship, v_key_game_type
    FROM public.session_idempotency_keys k
    JOIN public.game_sessions s ON s.id = k.session_id
   WHERE k.key = p_idempotency_key;
  IF v_session IS NOT NULL THEN
    IF v_key_relationship <> p_relationship_id THEN
      RETURN public.pool_error('FORBIDDEN');
    END IF;
    IF v_key_game_type <> 'pool' THEN
      RETURN public.pool_error('INVALID_INPUT');
    END IF;
    RETURN jsonb_build_object('session_id', v_session, 'existing', true);
  END IF;

  PERFORM public.expire_pool_for_relationship(p_relationship_id);
  SELECT id INTO v_session
    FROM public.game_sessions
   WHERE relationship_id = p_relationship_id
     AND game_type = 'pool'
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
    RETURN public.pool_error('RATE_LIMITED');
  END IF;

  -- Spec §6: whoever accepts breaks, every game (as Chess's White,
  -- 20270113100830). The caller is the inviter, so the breaker is the other
  -- member.
  v_breaker := CASE WHEN v_user = v_user_a THEN v_user_b ELSE v_user_a END;

  INSERT INTO public.game_sessions (
    relationship_id, initiator_id, game_type, status,
    pool_breaker_user_id, pool_phase, pool_ball_in_hand, pool_balls, pool_shot_no,
    current_round, total_rounds, total_rounds_completed
  ) VALUES (
    p_relationship_id, v_user, 'pool', 'invited',
    v_breaker, 'break', true, public.pool_rack(), 0,
    1, 0, 0
  ) RETURNING id INTO v_session;

  INSERT INTO public.session_idempotency_keys (key, session_id)
  VALUES (p_idempotency_key, v_session);
  RETURN jsonb_build_object('session_id', v_session, 'existing', false);
END;
$$;

CREATE OR REPLACE FUNCTION public.pool_accept_session(p_session_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
SET lock_timeout = '3s'
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
BEGIN
  IF v_user IS NULL THEN
    RETURN public.pool_error('UNAUTHORIZED');
  END IF;

  SELECT * INTO v_session FROM public.game_sessions
  WHERE id = p_session_id AND game_type = 'pool'
  FOR UPDATE;
  IF NOT FOUND THEN
    RETURN public.pool_error('NOT_FOUND');
  END IF;

  SELECT * INTO v_rel FROM public.relationships
  WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a <> v_user AND v_rel.user_b <> v_user) THEN
    RETURN public.pool_error('FORBIDDEN');
  END IF;

  IF v_session.status = 'active' THEN
    RETURN jsonb_build_object('ok', true, 'existing', true);
  END IF;
  IF v_session.status <> 'invited'
     OR v_rel.status <> 'active'
     OR v_rel.chat_archived_at IS NOT NULL
     OR v_session.created_at < now() - interval '48 hours' THEN
    IF v_session.status = 'invited' THEN
      UPDATE public.game_sessions
         SET status = 'abandoned', abandoned_at = now(),
             abandon_reason = CASE
               WHEN v_session.created_at < now() - interval '48 hours'
               THEN 'invite_expired' ELSE 'user_initiated' END,
             current_turn_user_id = NULL
       WHERE id = p_session_id;
    END IF;
    RETURN public.pool_error('SESSION_EXPIRED');
  END IF;
  IF v_session.initiator_id = v_user THEN
    RETURN public.pool_error('FORBIDDEN');
  END IF;

  -- The turn (the breaker) and started_at are set by trigger pool_session_starts.
  UPDATE public.game_sessions
     SET status = 'active'
   WHERE id = p_session_id;
  RETURN jsonb_build_object('ok', true, 'existing', false);
END;
$$;

CREATE OR REPLACE FUNCTION public.pool_end_session(p_session_id uuid, p_expected_status text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
SET lock_timeout = '3s'
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
BEGIN
  IF v_user IS NULL THEN
    RETURN public.pool_error('UNAUTHORIZED');
  END IF;
  IF p_expected_status IS NULL OR p_expected_status NOT IN ('invited', 'active') THEN
    RETURN public.pool_error('INVALID_INPUT');
  END IF;

  -- The session's row first: the lock every game write takes before
  -- anything else (20261213100020, LOCK ORDER).
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'pool'
   FOR UPDATE;
  IF NOT FOUND THEN
    RETURN public.pool_error('NOT_FOUND');
  END IF;

  SELECT * INTO v_rel FROM public.relationships
   WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a <> v_user AND v_rel.user_b <> v_user) THEN
    RETURN public.pool_error('FORBIDDEN');
  END IF;

  -- One end is one end.
  IF v_session.status = 'abandoned' THEN
    RETURN jsonb_build_object('ok', true, 'existing', true);
  END IF;

  -- The game moved on between the caller's read and this write.
  IF v_session.status <> p_expected_status THEN
    RETURN public.pool_error('STATE_CHANGED');
  END IF;

  -- Spec §6 Leaving: from the second shot the only way out is Resign.
  IF p_expected_status = 'active' AND v_session.pool_shot_no >= 2 THEN
    RETURN public.pool_error('RESIGN_INSTEAD');
  END IF;

  UPDATE public.game_sessions
     SET status = 'abandoned', abandoned_at = now(),
         abandon_reason = 'user_initiated', current_turn_user_id = NULL
   WHERE id = p_session_id;

  RETURN jsonb_build_object('ok', true, 'existing', false);
END;
$$;

-- ---------------------------------------------------------------------
-- 6. Reads.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_pool_state(p_session_id uuid, p_after_shot integer DEFAULT 0)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
  v_shots jsonb;
  v_last_shot_at timestamptz;
BEGIN
  IF v_user IS NULL THEN
    RETURN public.pool_error('UNAUTHORIZED');
  END IF;
  IF p_after_shot IS NULL OR p_after_shot < 0 THEN
    RETURN public.pool_error('INVALID_INPUT');
  END IF;

  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'pool';
  IF NOT FOUND THEN
    RETURN public.pool_error('NOT_FOUND');
  END IF;

  -- A closed chapter is answered as a stranger is.
  SELECT * INTO v_rel FROM public.relationships
   WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a <> v_user AND v_rel.user_b <> v_user)
     OR NOT public.relationship_chat_open(v_session.relationship_id) THEN
    RETURN public.pool_error('FORBIDDEN');
  END IF;

  -- The newest 12 above p_after_shot, ascending.
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
           'shot_no', t.shot_no,
           'user_id', t.user_id,
           'input', t.input,
           'rec', t.rec,
           'balls_before', t.balls_before,
           'balls_after', t.balls_after,
           'verdict', t.verdict
         ) ORDER BY t.shot_no), '[]'::jsonb)
    INTO v_shots
    FROM (SELECT * FROM public.pool_shots p
           WHERE p.session_id = p_session_id AND p.shot_no > p_after_shot
           ORDER BY p.shot_no DESC
           LIMIT 12) t;

  SELECT max(p.created_at) INTO v_last_shot_at
    FROM public.pool_shots p
   WHERE p.session_id = p_session_id;

  RETURN jsonb_build_object(
    'session_id', v_session.id,
    'relationship_id', v_session.relationship_id,
    'status', v_session.status,
    'abandon_reason', v_session.abandon_reason,
    'initiator_id', v_session.initiator_id,
    'user_a', v_rel.user_a,
    'user_b', v_rel.user_b,
    'breaker_user_id', v_session.pool_breaker_user_id,
    'phase', v_session.pool_phase,
    'solids_user_id', v_session.pool_solids_user_id,
    'stripes_user_id', CASE
      WHEN v_session.pool_solids_user_id = v_rel.user_a THEN v_rel.user_b
      WHEN v_session.pool_solids_user_id = v_rel.user_b THEN v_rel.user_a
      ELSE NULL END,
    'ball_in_hand', v_session.pool_ball_in_hand,
    'balls', v_session.pool_balls,
    'shot_no', v_session.pool_shot_no,
    'current_turn_user_id', v_session.current_turn_user_id,
    'result_reason', v_session.pool_result_reason,
    'winner_user_id', v_session.winner_user_id,
    'created_at', v_session.created_at,
    'started_at', v_session.started_at,
    'completed_at', v_session.completed_at,
    'last_shot_at', v_last_shot_at,
    'shots', v_shots
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.get_active_pool_session(
  p_relationship_id uuid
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
BEGIN
  IF v_user IS NULL THEN
    RETURN public.pool_error('UNAUTHORIZED');
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.relationships
     WHERE id = p_relationship_id
       AND status = 'active'
       AND chat_archived_at IS NULL
       AND (user_a = v_user OR user_b = v_user)
  ) THEN
    RETURN public.pool_error('FORBIDDEN');
  END IF;

  PERFORM public.expire_pool_for_relationship(p_relationship_id);
  SELECT id INTO v_session
    FROM public.game_sessions
   WHERE relationship_id = p_relationship_id
     AND game_type = 'pool'
     AND status IN ('invited', 'active')
   ORDER BY created_at DESC
   LIMIT 1;
  IF v_session IS NULL THEN
    RETURN jsonb_build_object('session_id', NULL);
  END IF;
  RETURN public.get_pool_state(v_session);
END;
$$;

-- ---------------------------------------------------------------------
-- 7. Grants.
-- ---------------------------------------------------------------------
REVOKE ALL ON FUNCTION public.pool_rack() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.pool_inactivity() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.pool_shot_limit() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.pool_error(text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.pool_create_session(uuid, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.pool_accept_session(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.pool_end_session(uuid, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.get_pool_state(uuid, integer) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.get_active_pool_session(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.expire_pool_for_relationship(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.expire_pool_sessions() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.pool_session_starts()
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public.pool_error(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.pool_create_session(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.pool_accept_session(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.pool_end_session(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_pool_state(uuid, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_active_pool_session(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.expire_pool_sessions() TO service_role;

-- ---------------------------------------------------------------------
-- 8. The hourly sweep.
-- ---------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS pg_cron;

DO $$
BEGIN
  PERFORM cron.unschedule(jobid) FROM cron.job WHERE jobname = 'expire-pool-sessions';
END;
$$;
SELECT cron.schedule(
  'expire-pool-sessions',
  '37 * * * *',
  $$ SELECT public.expire_pool_sessions(); $$
);

-- ---------------------------------------------------------------------
-- 9. Restated from live with 'pool' added (diffs in the header).
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.game_invite_type_allowed(p_game_type text)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
  SELECT p_game_type IN (
    'this_or_that',
    'truth_or_dare',
    '36_questions',
    'mirror',
    'sliding_scale',
    'scenario',
    'love_map',
    'paint_ball',
    'snakes_and_ladders',
    'word_hunt',
    'chess',
    'pool'
  );
$function$;

CREATE OR REPLACE FUNCTION public.game_invite_create(p_relationship_id uuid, p_game_type text, p_idempotency_key text, p_tone text DEFAULT 'connecting'::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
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
  -- Chess is made by its own create, with its start position and its White
  -- (20270113100800).
  IF p_game_type = 'chess' THEN
    RETURN public.chess_create_session(p_relationship_id, p_idempotency_key);
  END IF;
  -- Pool is made by its own create, with its rack and its breaker
  -- (20270113100900).
  IF p_game_type = 'pool' THEN
    RETURN public.pool_create_session(p_relationship_id, p_idempotency_key);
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
$function$;

REVOKE ALL ON FUNCTION public.game_invite_create(uuid, text, text, text)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.game_invite_create(uuid, text, text, text)
  TO authenticated;

CREATE OR REPLACE FUNCTION public.game_invite_accept(p_session_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
BEGIN
  IF EXISTS (SELECT 1 FROM public.game_sessions s
              WHERE s.id = p_session_id AND s.game_type = 'truth_or_dare') THEN
    RETURN public.game_invite_error('INVALID_INPUT');
  END IF;
  -- Chess is accepted by its own accept: the 48-hour lapse, the archived
  -- chat, and White to move (20270113100800).
  IF EXISTS (SELECT 1 FROM public.game_sessions s
              WHERE s.id = p_session_id AND s.game_type = 'chess') THEN
    RETURN public.chess_accept_session(p_session_id);
  END IF;
  -- Pool is accepted by its own accept: the 48-hour lapse, the archived
  -- chat, and the breaker to shoot (20270113100900).
  IF EXISTS (SELECT 1 FROM public.game_sessions s
              WHERE s.id = p_session_id AND s.game_type = 'pool') THEN
    RETURN public.pool_accept_session(p_session_id);
  END IF;
  RETURN public.game_invite_accept__before_envelopes(p_session_id);
END;
$function$;

REVOKE ALL ON FUNCTION public.game_invite_accept(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.game_invite_accept(uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.abandon_session_game(p_session_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_user_id uuid := auth.uid();
  v_is_member boolean;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT EXISTS (
    SELECT 1
    FROM public.game_sessions s
    JOIN public.relationships rel ON rel.id = s.relationship_id
    WHERE s.id = p_session_id
      AND (rel.user_a = v_user_id OR rel.user_b = v_user_id)
  ) INTO v_is_member;

  IF NOT v_is_member THEN
    -- Same response whether the session belongs to someone else or does
    -- not exist: a distinguishable error is a membership oracle.
    RAISE EXCEPTION 'Session unavailable';
  END IF;

  -- Only forward, and only from a live state. A completed session keeps
  -- its result, and a second call is a no-op rather than an error -- a
  -- double tap must not fail.
  -- Chess ends only through its own functions (20270113100800): a no-op.
  -- So does Pool (20270113100900).
  UPDATE public.game_sessions
     SET status = 'abandoned',
         abandon_reason = 'user_initiated',
         abandoned_at = now()
   WHERE id = p_session_id
     AND status IN ('invited', 'active')
     AND game_type IS DISTINCT FROM 'chess'
     AND game_type IS DISTINCT FROM 'pool';
END;
$function$;

REVOKE ALL ON FUNCTION public.abandon_session_game(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.abandon_session_game(uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.increment_skip_count(p_session_id uuid, p_user_id uuid, p_field text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_updated int := 0;
BEGIN
  IF p_user_id <> auth.uid() THEN
    RAISE EXCEPTION 'forbidden' USING ERRCODE = '42501';
  END IF;

  IF p_field NOT IN ('skips_used_a', 'skips_used_b') THEN
    RAISE EXCEPTION 'invalid_skip_field' USING ERRCODE = '22023';
  END IF;

  IF p_field = 'skips_used_a' THEN
    UPDATE public.game_sessions s
    SET skips_used_a = skips_used_a + 1
    FROM public.relationships r
    WHERE s.id = p_session_id
      AND s.relationship_id = r.id
      AND r.user_a = p_user_id
      AND s.skips_used_a < 1
      AND s.status = 'active'
      AND s.game_type IS DISTINCT FROM 'chess'
      AND s.game_type IS DISTINCT FROM 'pool';
  ELSE
    UPDATE public.game_sessions s
    SET skips_used_b = skips_used_b + 1
    FROM public.relationships r
    WHERE s.id = p_session_id
      AND s.relationship_id = r.id
      AND r.user_b = p_user_id
      AND s.skips_used_b < 1
      AND s.status = 'active'
      AND s.game_type IS DISTINCT FROM 'chess'
      AND s.game_type IS DISTINCT FROM 'pool';
  END IF;

  GET DIAGNOSTICS v_updated = ROW_COUNT;
  IF v_updated = 0 THEN
    RAISE EXCEPTION 'skip_unavailable' USING ERRCODE = '22023';
  END IF;

  RETURN true;
END;
$function$;

REVOKE ALL ON FUNCTION public.increment_skip_count(uuid, uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.increment_skip_count(uuid, uuid, text) TO authenticated;

CREATE OR REPLACE FUNCTION public.game_queue_turn_push(p_session_id uuid, p_recipient uuid, p_kind text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
 SET lock_timeout TO '250ms'
AS $function$
DECLARE
  v_actor uuid := auth.uid();
  v_game_type text;
  v_status text;
  v_relationship_id uuid;
  v_user_a uuid;
  v_user_b uuid;
  v_rel_status text;
  v_archived_at timestamptz;
  v_title text;
  v_body text;
BEGIN
  -- 1
  IF p_kind IS NULL OR p_kind NOT IN ('turn', 'joined', 'ended', 'reminder') THEN
    RAISE EXCEPTION 'game_push: unknown kind %', p_kind;
  END IF;

  -- 2 (this read takes the session's row lock, before the queue is touched)
  SELECT s.game_type, s.status, s.relationship_id
    INTO v_game_type, v_status, v_relationship_id
    FROM public.game_sessions s
   WHERE s.id = p_session_id
     FOR NO KEY UPDATE;
  IF NOT FOUND THEN
    RETURN;
  END IF;
  IF v_game_type IS NULL OR v_game_type NOT IN
     ('this_or_that', 'truth_or_dare', '36_questions', 'word_hunt', 'snakes_and_ladders', 'chess', 'pool') THEN
    RETURN;
  END IF;
  SELECT r.user_a, r.user_b, r.status, r.chat_archived_at
    INTO v_user_a, v_user_b, v_rel_status, v_archived_at
    FROM public.relationships r
   WHERE r.id = v_relationship_id;
  IF NOT FOUND OR v_rel_status IS DISTINCT FROM 'active' OR v_archived_at IS NOT NULL THEN
    RETURN;
  END IF;
  IF p_recipient IS NULL
     OR (p_recipient IS DISTINCT FROM v_user_a AND p_recipient IS DISTINCT FROM v_user_b) THEN
    RETURN;
  END IF;
  IF (p_kind = 'ended' AND v_status IS DISTINCT FROM 'completed')
     OR (p_kind <> 'ended' AND v_status IS DISTINCT FROM 'active') THEN
    RETURN;
  END IF;

  -- 3
  IF p_recipient = v_actor THEN
    RETURN;
  END IF;

  -- 4
  PERFORM public.game_cancel_turn_push(p_session_id, p_recipient);

  -- 5
  IF public.user_is_quiet(p_recipient) THEN
    RETURN;
  END IF;
  IF EXISTS (
    SELECT 1 FROM public.notification_settings ns
     WHERE ns.user_id = p_recipient AND ns.push_enabled = false
  ) THEN
    RETURN;
  END IF;

  -- 6
  IF p_kind IN ('turn', 'reminder') THEN
    v_title := 'Your move';
    v_body := 'A game is waiting for you.';
  ELSIF p_kind = 'joined' THEN
    v_title := 'Game started';
    v_body := 'Your partner has joined. Open Attune to play.';
  ELSE
    v_title := 'Game finished';
    v_body := 'Your game has finished. Open Attune to see it.';
  END IF;

  INSERT INTO public.scheduled_notifications (
    user_id, notification_type, scheduled_for, status, metadata
  ) VALUES (
    p_recipient,
    'immediate',
    CASE WHEN p_kind = 'reminder' THEN now() ELSE now() + interval '60 seconds' END,
    'pending',
    jsonb_build_object(
      'type', 'game_turn',
      'kind', p_kind,
      'title', v_title,
      'body', v_body,
      'relationship_id', v_relationship_id,
      'session_id', p_session_id,
      'game_type', v_game_type
    )
  );
END;
$function$;

REVOKE ALL ON FUNCTION public.game_queue_turn_push(uuid, uuid, text) FROM PUBLIC, anon, authenticated;

DROP POLICY IF EXISTS game_sessions_relationship_members_insert ON public.game_sessions;
CREATE POLICY game_sessions_relationship_members_insert ON public.game_sessions
  FOR INSERT WITH CHECK (
    game_type <> ALL (ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess', 'pool'])
    AND public.relationship_active_for_me(relationship_id));
DROP POLICY IF EXISTS game_sessions_relationship_members_update ON public.game_sessions;
CREATE POLICY game_sessions_relationship_members_update ON public.game_sessions
  FOR UPDATE
  USING (game_type <> ALL (ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess', 'pool'])
    AND public.relationship_active_for_me(relationship_id))
  WITH CHECK (game_type <> ALL (ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess', 'pool'])
    AND public.relationship_active_for_me(relationship_id));

DROP POLICY IF EXISTS game_rounds_relationship_members_insert ON public.game_session_rounds;
CREATE POLICY game_rounds_relationship_members_insert ON public.game_session_rounds
  FOR INSERT WITH CHECK (EXISTS (
    SELECT 1 FROM public.game_sessions s
    WHERE s.id = game_session_rounds.session_id
      AND s.game_type <> ALL (ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess', 'pool'])
      AND public.relationship_active_for_me(s.relationship_id)));
DROP POLICY IF EXISTS game_rounds_relationship_members_update ON public.game_session_rounds;
CREATE POLICY game_rounds_relationship_members_update ON public.game_session_rounds
  FOR UPDATE
  USING (EXISTS (
    SELECT 1 FROM public.game_sessions s
    WHERE s.id = game_session_rounds.session_id
      AND s.game_type <> ALL (ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess', 'pool'])
      AND public.relationship_active_for_me(s.relationship_id)))
  WITH CHECK (EXISTS (
    SELECT 1 FROM public.game_sessions s
    WHERE s.id = game_session_rounds.session_id
      AND s.game_type <> ALL (ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess', 'pool'])
      AND public.relationship_active_for_me(s.relationship_id)));
DROP POLICY IF EXISTS game_rounds_relationship_members_delete ON public.game_session_rounds;
CREATE POLICY game_rounds_relationship_members_delete ON public.game_session_rounds
  FOR DELETE USING (EXISTS (
    SELECT 1 FROM public.game_sessions s
    WHERE s.id = game_session_rounds.session_id
      AND s.game_type <> ALL (ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess', 'pool'])
      AND public.relationship_active_for_me(s.relationship_id)));
