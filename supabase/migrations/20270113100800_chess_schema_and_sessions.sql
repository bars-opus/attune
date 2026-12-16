-- Chess, the server referee, part 1: the schema, the session's life (create,
-- accept, end, lapse) and the reads. Plan: docs/superpowers/plans/
-- 2026-12-14-chess.md, Task 6. Moves (20270113100810) and resign / draws
-- (20270113100820) follow and build on the names made here.
--
-- Every statement is re-runnable (ADD COLUMN IF NOT EXISTS, DROP ... IF
-- EXISTS then ADD/CREATE, CREATE OR REPLACE, CREATE ... IF NOT EXISTS), so
-- while this file is under review it is edited in place and re-applied.
--
-- WHAT IT ADDS.
--   game_sessions: chess_white_user_id, chess_fen, chess_ply, chess_result,
--     chess_result_reason, chess_draw_offered_by, chess_draw_offer_ply (all
--     NULL, chess_ply 0, for every other game), their CHECKs, and
--     game_sessions_chess_result_shape: a completed chess game has a result
--     and a reason, and has a winner exactly when it is not a draw.
--   public.chess_moves: one row per half-move. RLS on and NO policy; every
--     privilege revoked from PUBLIC, anon and authenticated; service_role
--     may SELECT and INSERT only (a move is never edited or deleted; the
--     session's ON DELETE CASCADE still removes them). Clients read moves
--     only through get_chess_state.
--   chess_start_fen(), chess_start_key(), chess_inactivity() -- constants.
--   chess_error(p_code) -- the error object {error, code, message} in the
--     shape of snakes_error, with chess's codes; messages are generic and
--     never carry a FEN, an id or SQL text.
--   chess_create_session, chess_accept_session, chess_end_session,
--     get_chess_state, get_active_chess_session, expire_chess_for_relationship,
--     expire_chess_sessions; trigger chess_session_starts; cron job
--     'expire-chess-sessions' ('31 * * * *').
--
-- MIRRORED FROM SNAKES AND LADDERS (live definitions on attune_spec3a were
-- checked equal to the files named, apart from pg_get_functiondef's layout).
--   chess_create_session = snakes_create_session (20260935160000:133-230).
--     Differences: errors from chess_error; the key's game type compared with
--     'chess'; the sweep is expire_chess_for_relationship; the open game
--     looked up is a 'chess' one; no board lookup; the membership check
--     reads the couple's row (user_a, user_b), needed for Decision 6; the
--     row inserted is game_type 'chess', status 'invited', chess_fen =
--     chess_start_fen(), chess_ply 0, current_round 1, total_rounds 0,
--     total_rounds_completed 0, chess_white_user_id = Decision 6: the member
--     who was NOT chess_white_user_id in the couple's newest completed chess
--     game (by completed_at); with none, or with that White's account gone
--     (NULL), the caller. Abandoned games do not count.
--   chess_accept_session = snakes_accept_session (20260935160000:273-325).
--     Differences: game_type 'chess'; chess_error; an invitation abandoned
--     here because it lapsed (48 hours) gets abandon_reason 'invite_expired'
--     (one abandoned because the couple is no longer active gets
--     'user_initiated', as the relationship trigger writes); the accept sets
--     only status = 'active': trigger chess_session_starts sets the turn
--     (White) and started_at.
--   chess_session_starts: BEFORE UPDATE ON game_sessions, WHEN NEW.game_type
--     = 'chess' AND OLD.status = 'invited' AND NEW.status = 'active'. Sets
--     NEW.current_turn_user_id := NEW.chess_white_user_id and NEW.started_at
--     := COALESCE(NEW.started_at, now()). So a chess game cannot start
--     without its first mover whichever accept wrote the status: the generic
--     game_invite_accept (which now hands chess to chess_accept_session,
--     section 10) included. Review Focus 11.
--   chess_end_session = snakes_end_session (20261213100040:169-220).
--     Differences: game_type 'chess'; chess_error; after the STATE_CHANGED
--     check, expected 'active' with chess_ply >= 2 answers RESIGN_INSTEAD
--     and writes nothing (Decision 7).
--   get_chess_state -- NEW. UNAUTHORIZED (signed out); NOT_FOUND (no such
--     chess session); FORBIDDEN unless the caller is user_a or user_b AND
--     public.relationship_chat_open(relationship_id) -- a closed chapter is
--     answered as a stranger is. Inline gate, a new name: no __ungated twin,
--     no chapter-gated public name created or granted. No sweep here (a read
--     of a paused or ended couple must not write). last_move_at = the newest
--     move's created_at. Every move, by ply.
--   get_active_chess_session = get_active_snakes_session
--     (20260935160000:232-271). Differences: chess_error; the chess sweep;
--     game_type 'chess'; answers get_chess_state(session).
--   expire_chess_for_relationship / expire_chess_sessions = expire_snakes_
--     for_relationship (20260935160000:113-131) / expire_snakes_sessions.
--     Differences: game_type 'chess'; abandon_reason written
--     ('invite_expired' for an invitation older than 48 hours,
--     'inactivity' for an active game whose newest move -- else started_at,
--     else created_at -- is older than chess_inactivity()).
--
-- RESTATED FROM LIVE (pg_get_functiondef / pg_policies on attune_spec3a),
-- each with 'chess' added and nothing else changed.
--   game_invite_type_allowed(text) -- last file 20260937120000:15. Diff:
--       -    'word_hunt'
--       +    'word_hunt',
--       +    'chess'
--   game_invite_create(uuid, text, text, text) -- last file
--     20261213100040:307-448 (live text identical to it). Diff
--     (live pg_get_functiondef vs this file):
--       39a40,44
--       >   -- Chess is made by its own create, with its start position and its White
--       >   -- (20270113100800).
--       >   IF p_game_type = 'chess' THEN
--       >     RETURN public.chess_create_session(p_relationship_id, p_idempotency_key);
--       >   END IF;
--     Its grants are repeated (authenticated may execute; PUBLIC, anon not).
--   Policies game_sessions_relationship_members_insert / _update and
--     game_rounds_relationship_members_insert / _update / _delete -- last
--     file 20261018110200:171-215; pg_policies read first (roles {public},
--     same expressions). Diff in each: the array
--       ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt']
--     becomes
--       ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess'].
--     game_sessions_relationship_members_delete is NOT recreated: a later
--     migration dropped it and pg_policies shows it absent; it stays dropped.
--     The SELECT policies are not touched (members read their sessions; the
--     move list is in chess_moves, which has no policy).
--   Section 10 (phase 2 review I1, M1): the generic member-callable game
--     functions that could end or alter a chess game, each restated from
--     live pg_get_functiondef with the smallest change. Other games'
--     behaviour is unchanged. Their grants are repeated.
--   abandon_session_game(uuid) -- last file 20260913190000:14-55. It
--     abandoned any member's session with no game type filter, so a member
--     could end a chess game at any ply with no result (round Decision 7
--     and RESIGN_INSTEAD). For chess it is now a no-op (its void, no-error
--     shape kept). Diff (live vs this file):
--       31a32
--       >   -- Chess ends only through its own functions (20270113100800): a no-op.
--       37c38,39
--       <      AND status IN ('invited', 'active');
--       ---
--       >      AND status IN ('invited', 'active')
--       >      AND game_type IS DISTINCT FROM 'chess';
--   increment_skip_count(uuid, uuid, text) -- last file
--     20261213100010. It bumped skips_used_a/_b on any active session; on a
--     chess game it now answers skip_unavailable (22023) and writes
--     nothing. Diff (live vs this file), in both UPDATEs:
--       <       AND s.status = 'active';
--       ---
--       >       AND s.status = 'active'
--       >       AND s.game_type IS DISTINCT FROM 'chess';
--   game_invite_accept(uuid) -- last file 20270113100100:662-675 (the
--     wrapper over game_invite_accept__before_envelopes, which is not
--     touched). It started a chess invitation with no 48-hour lapse and no
--     archived-chat check; it now hands chess to chess_accept_session, so
--     a lapsed invitation answers SESSION_EXPIRED and is abandoned
--     'invite_expired', and a started game still has White to move (Review
--     Focus 11). The answer is chess's ({ok, existing} or chess_error).
--     Diff (live vs this file):
--       11a12,17
--       >   -- Chess is accepted by its own accept: the 48-hour lapse, the archived
--       >   -- chat, and White to move (20270113100800).
--       >   IF EXISTS (SELECT 1 FROM public.game_sessions s
--       >               WHERE s.id = p_session_id AND s.game_type = 'chess') THEN
--       >     RETURN public.chess_accept_session(p_session_id);
--       >   END IF;
--   Known, accepted limit (not restated): game_invite_decline lets a member
--     withdraw or decline a chess invitation; it acts only on 'invited'.
--
-- ALREADY LAW, NOT RESTATED.
--   One open game per couple and game type: the unique index
--     game_sessions_one_open_per_game (20261214100200).
--
-- NOT TOUCHED, AND WHY.
--   game_type_display_name -- its fallback already answers 'Chess'.
--   abandon_session_games_on_relationship_change -- it ends every open game
--     but the three it names (snakes_and_ladders, word_hunt, paint_ball), so
--     it ends chess when a couple pauses, ends or is archived (pinned by the
--     contract, BLOCK couple_leaves).
--   notify_game_invite and post_game_message (the chat card) -- generic
--     AFTER INSERT triggers; they fire for the chess insert.
--   expire_stale_session_games -- names its own games; chess has its own
--     sweep.
--   game_invite_accept__before_envelopes -- the chess_session_starts trigger
--     stays as the safety net; the public wrapper no longer reaches it for
--     chess (section 10).
--   game_queue_turn_push -- restated with 'chess' by 20270113100810.
--
-- TIME BOUND (review M7). chess_create_session, chess_accept_session and
--   chess_end_session SET lock_timeout = '3s' (a stuck holder of the row or
--   the advisory lock fails the call, 55P03, instead of waiting).
--   statement_timeout is not set: a function's SET of it does not bound the
--   statement that called it.
--
-- LOCK ORDER (20261213100020: the session's game_sessions row first).
--   chess_create_session: the couple's and the key's advisory locks, then
--     the sweep's session updates, then the insert (its AFTER INSERT
--     triggers write the push queue and the chat card), then the key row --
--     snakes_create_session's order.
--   chess_accept_session, chess_end_session: the session row FOR UPDATE
--     first; the relationship is a plain read; then the one UPDATE of that
--     row (and its triggers). A refused end writes nothing.
--   get_chess_state: reads only.
--
-- Pinned by supabase/tests/chess_sessions_contracts.sql.

-- ---------------------------------------------------------------------
-- 1. Schema.
-- ---------------------------------------------------------------------
ALTER TABLE public.game_sessions
  ADD COLUMN IF NOT EXISTS chess_white_user_id uuid,
  ADD COLUMN IF NOT EXISTS chess_fen text,
  ADD COLUMN IF NOT EXISTS chess_ply integer NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS chess_result text,
  ADD COLUMN IF NOT EXISTS chess_result_reason text,
  ADD COLUMN IF NOT EXISTS chess_draw_offered_by uuid,
  ADD COLUMN IF NOT EXISTS chess_draw_offer_ply integer;

ALTER TABLE public.game_sessions
  DROP CONSTRAINT IF EXISTS game_sessions_chess_white_user_id_fkey,
  DROP CONSTRAINT IF EXISTS game_sessions_chess_result_check,
  DROP CONSTRAINT IF EXISTS game_sessions_chess_result_reason_check,
  DROP CONSTRAINT IF EXISTS game_sessions_chess_result_shape;

ALTER TABLE public.game_sessions
  ADD CONSTRAINT game_sessions_chess_white_user_id_fkey
    FOREIGN KEY (chess_white_user_id) REFERENCES auth.users(id) ON DELETE SET NULL,
  ADD CONSTRAINT game_sessions_chess_result_check
    CHECK (chess_result IN ('white', 'black', 'draw')),
  ADD CONSTRAINT game_sessions_chess_result_reason_check
    CHECK (chess_result_reason IN ('checkmate', 'resignation', 'stalemate',
      'agreement', 'repetition', 'seventy_five_moves', 'insufficient_material')),
  ADD CONSTRAINT game_sessions_chess_result_shape
    CHECK (game_type <> 'chess' OR status <> 'completed'
      OR (chess_result IS NOT NULL AND chess_result_reason IS NOT NULL
          AND (chess_result = 'draw') = (winner_user_id IS NULL)));

CREATE TABLE IF NOT EXISTS public.chess_moves (
  session_id uuid NOT NULL REFERENCES public.game_sessions(id) ON DELETE CASCADE,
  ply integer NOT NULL CHECK (ply >= 1),
  user_id uuid NOT NULL,
  uci text NOT NULL CHECK (uci ~ '^[a-h][1-8][a-h][1-8][qrbn]?$'),
  san text NOT NULL CHECK (char_length(san) BETWEEN 2 AND 10),
  fen_after text NOT NULL,
  position_key text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (session_id, ply)
);

CREATE INDEX IF NOT EXISTS chess_moves_session_position_key
  ON public.chess_moves (session_id, position_key);

ALTER TABLE public.chess_moves ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.chess_moves FROM PUBLIC, anon, authenticated, service_role;
GRANT SELECT, INSERT ON public.chess_moves TO service_role;

-- ---------------------------------------------------------------------
-- 2. Constants and the error object.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.chess_start_fen()
RETURNS text
LANGUAGE sql
IMMUTABLE
AS $$ SELECT 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1'::text $$;

CREATE OR REPLACE FUNCTION public.chess_start_key()
RETURNS text
LANGUAGE sql
IMMUTABLE
AS $$ SELECT 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -'::text $$;

-- Decision 8: a game with no move for this long ends as abandoned
-- (inactivity). Owner may change it here.
CREATE OR REPLACE FUNCTION public.chess_inactivity()
RETURNS interval
LANGUAGE sql
IMMUTABLE
AS $$ SELECT interval '14 days' $$;

CREATE OR REPLACE FUNCTION public.chess_error(p_code text)
RETURNS jsonb
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT jsonb_build_object(
    'error', true,
    'code', p_code,
    'message', CASE p_code
      WHEN 'UNAUTHORIZED'        THEN 'Please sign in to play games.'
      WHEN 'INVALID_INPUT'       THEN 'Invalid value provided.'
      WHEN 'NOT_FOUND'           THEN 'Game session not found.'
      WHEN 'FORBIDDEN'           THEN 'You don''t have access to this game.'
      WHEN 'RATE_LIMITED'        THEN 'Slow down a moment.'
      WHEN 'SESSION_EXPIRED'     THEN 'This session expired. Start a new game.'
      WHEN 'GAME_OVER'           THEN 'This game has already finished.'
      WHEN 'NOT_YOUR_TURN'       THEN 'It''s not your turn yet.'
      WHEN 'STALE_MOVE'          THEN 'The board has changed. Look at it again before you move.'
      WHEN 'ILLEGAL_MOVE'        THEN 'That move is not allowed.'
      WHEN 'STATE_CHANGED'       THEN 'This game has changed. Look at it again.'
      WHEN 'RESIGN_INSTEAD'      THEN 'This game has begun. You can resign or offer a draw.'
      WHEN 'NO_DRAW_OFFER'       THEN 'There is no draw offer to answer.'
      WHEN 'DRAW_OFFER_OPEN'     THEN 'A draw offer is already open.'
      WHEN 'DRAW_OFFER_TOO_SOON' THEN 'Play a little more before you offer another draw.'
      ELSE 'Something went wrong. Please try again.'
    END
  );
$$;

-- ---------------------------------------------------------------------
-- 3. Expiry: lazily per couple, and hourly for every couple.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.expire_chess_for_relationship(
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
     AND s.game_type = 'chess'
     AND (
       (s.status = 'invited'
        AND s.created_at < now() - interval '48 hours')
       OR
       (s.status = 'active'
        AND COALESCE(
          (SELECT max(m.created_at) FROM public.chess_moves m
            WHERE m.session_id = s.id),
          s.started_at, s.created_at
        ) < now() - public.chess_inactivity())
     );
$$;

CREATE OR REPLACE FUNCTION public.expire_chess_sessions()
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
     WHERE s.game_type = 'chess'
       AND (
         (s.status = 'invited' AND s.created_at < now() - interval '48 hours')
         OR (
           s.status = 'active'
           AND COALESCE(
                 (SELECT max(m.created_at) FROM public.chess_moves m
                   WHERE m.session_id = s.id),
                 s.started_at, s.created_at
               ) < now() - public.chess_inactivity()
         )
       )
    RETURNING 1
  )
  SELECT count(*) INTO v_count FROM expired;
  RETURN v_count;
END;
$$;

-- ---------------------------------------------------------------------
-- 4. A chess game starts with White to move, whichever accept starts it.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.chess_session_starts()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  NEW.current_turn_user_id := NEW.chess_white_user_id;
  NEW.started_at := COALESCE(NEW.started_at, now());
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS chess_session_starts ON public.game_sessions;
CREATE TRIGGER chess_session_starts
BEFORE UPDATE ON public.game_sessions
FOR EACH ROW
WHEN (NEW.game_type = 'chess' AND OLD.status = 'invited' AND NEW.status = 'active')
EXECUTE FUNCTION public.chess_session_starts();

-- ---------------------------------------------------------------------
-- 5. Create, accept, end.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.chess_create_session(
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
  v_last_white uuid;
  v_white uuid;
BEGIN
  IF v_user IS NULL THEN
    RETURN public.chess_error('UNAUTHORIZED');
  END IF;
  IF p_relationship_id IS NULL
     OR p_idempotency_key IS NULL OR btrim(p_idempotency_key) = ''
     OR char_length(p_idempotency_key) > 200 THEN
    RETURN public.chess_error('INVALID_INPUT');
  END IF;
  SELECT user_a, user_b INTO v_user_a, v_user_b
    FROM public.relationships
   WHERE id = p_relationship_id
     AND status = 'active'
     AND chat_archived_at IS NULL
     AND (user_a = v_user OR user_b = v_user);
  IF NOT FOUND THEN
    RETURN public.chess_error('FORBIDDEN');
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
      RETURN public.chess_error('FORBIDDEN');
    END IF;
    IF v_key_game_type <> 'chess' THEN
      RETURN public.chess_error('INVALID_INPUT');
    END IF;
    RETURN jsonb_build_object('session_id', v_session, 'existing', true);
  END IF;

  PERFORM public.expire_chess_for_relationship(p_relationship_id);
  SELECT id INTO v_session
    FROM public.game_sessions
   WHERE relationship_id = p_relationship_id
     AND game_type = 'chess'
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
    RETURN public.chess_error('RATE_LIMITED');
  END IF;

  -- Decision 6: White is whoever was Black in the couple's newest completed
  -- game; in their first game (or if that White's account is gone), the
  -- inviter. Abandoned games do not count.
  SELECT chess_white_user_id INTO v_last_white
    FROM public.game_sessions
   WHERE relationship_id = p_relationship_id
     AND game_type = 'chess'
     AND status = 'completed'
   ORDER BY completed_at DESC NULLS LAST, created_at DESC
   LIMIT 1;
  v_white := CASE
    WHEN v_last_white = v_user_a THEN v_user_b
    WHEN v_last_white = v_user_b THEN v_user_a
    ELSE v_user
  END;

  INSERT INTO public.game_sessions (
    relationship_id, initiator_id, game_type, status,
    chess_white_user_id, chess_fen, chess_ply,
    current_round, total_rounds, total_rounds_completed
  ) VALUES (
    p_relationship_id, v_user, 'chess', 'invited',
    v_white, public.chess_start_fen(), 0,
    1, 0, 0
  ) RETURNING id INTO v_session;

  INSERT INTO public.session_idempotency_keys (key, session_id)
  VALUES (p_idempotency_key, v_session);
  RETURN jsonb_build_object('session_id', v_session, 'existing', false);
END;
$$;

CREATE OR REPLACE FUNCTION public.chess_accept_session(p_session_id uuid)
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
    RETURN public.chess_error('UNAUTHORIZED');
  END IF;

  SELECT * INTO v_session FROM public.game_sessions
  WHERE id = p_session_id AND game_type = 'chess'
  FOR UPDATE;
  IF NOT FOUND THEN
    RETURN public.chess_error('NOT_FOUND');
  END IF;

  SELECT * INTO v_rel FROM public.relationships
  WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a <> v_user AND v_rel.user_b <> v_user) THEN
    RETURN public.chess_error('FORBIDDEN');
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
    RETURN public.chess_error('SESSION_EXPIRED');
  END IF;
  IF v_session.initiator_id = v_user THEN
    RETURN public.chess_error('FORBIDDEN');
  END IF;

  -- The turn (White) and started_at are set by trigger chess_session_starts.
  UPDATE public.game_sessions
     SET status = 'active'
   WHERE id = p_session_id;
  RETURN jsonb_build_object('ok', true, 'existing', false);
END;
$$;

CREATE OR REPLACE FUNCTION public.chess_end_session(p_session_id uuid, p_expected_status text)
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
    RETURN public.chess_error('UNAUTHORIZED');
  END IF;
  IF p_expected_status IS NULL OR p_expected_status NOT IN ('invited', 'active') THEN
    RETURN public.chess_error('INVALID_INPUT');
  END IF;

  -- The session's row first: the lock every game write takes before
  -- anything else (20261213100020, LOCK ORDER).
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'chess'
   FOR UPDATE;
  IF NOT FOUND THEN
    RETURN public.chess_error('NOT_FOUND');
  END IF;

  SELECT * INTO v_rel FROM public.relationships
   WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a <> v_user AND v_rel.user_b <> v_user) THEN
    RETURN public.chess_error('FORBIDDEN');
  END IF;

  -- One end is one end.
  IF v_session.status = 'abandoned' THEN
    RETURN jsonb_build_object('ok', true, 'existing', true);
  END IF;

  -- The game moved on between the caller's read and this write: the
  -- partner joined, the game finished, or it was not joined yet.
  IF v_session.status <> p_expected_status THEN
    RETURN public.chess_error('STATE_CHANGED');
  END IF;

  -- Decision 7: once two half-moves are played, the only ways out are
  -- Resign and an agreed draw.
  IF p_expected_status = 'active' AND v_session.chess_ply >= 2 THEN
    RETURN public.chess_error('RESIGN_INSTEAD');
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
CREATE OR REPLACE FUNCTION public.get_chess_state(p_session_id uuid)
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
  v_moves jsonb;
  v_last_move_at timestamptz;
BEGIN
  IF v_user IS NULL THEN
    RETURN public.chess_error('UNAUTHORIZED');
  END IF;

  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'chess';
  IF NOT FOUND THEN
    RETURN public.chess_error('NOT_FOUND');
  END IF;

  -- A closed chapter is answered as a stranger is.
  SELECT * INTO v_rel FROM public.relationships
   WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a <> v_user AND v_rel.user_b <> v_user)
     OR NOT public.relationship_chat_open(v_session.relationship_id) THEN
    RETURN public.chess_error('FORBIDDEN');
  END IF;

  SELECT COALESCE(jsonb_agg(jsonb_build_object(
           'ply', m.ply,
           'user_id', m.user_id,
           'uci', m.uci,
           'san', m.san,
           'fen_after', m.fen_after
         ) ORDER BY m.ply), '[]'::jsonb),
         max(m.created_at)
    INTO v_moves, v_last_move_at
    FROM public.chess_moves m
   WHERE m.session_id = p_session_id;

  RETURN jsonb_build_object(
    'session_id', v_session.id,
    'relationship_id', v_session.relationship_id,
    'status', v_session.status,
    'abandon_reason', v_session.abandon_reason,
    'initiator_id', v_session.initiator_id,
    'user_a', v_rel.user_a,
    'user_b', v_rel.user_b,
    'white_user_id', v_session.chess_white_user_id,
    'black_user_id', CASE
      WHEN v_session.chess_white_user_id = v_rel.user_a THEN v_rel.user_b
      WHEN v_session.chess_white_user_id = v_rel.user_b THEN v_rel.user_a
      ELSE NULL END,
    'fen', v_session.chess_fen,
    'ply', v_session.chess_ply,
    'current_turn_user_id', v_session.current_turn_user_id,
    'result', v_session.chess_result,
    'result_reason', v_session.chess_result_reason,
    'winner_user_id', v_session.winner_user_id,
    'draw_offered_by', v_session.chess_draw_offered_by,
    'draw_offer_ply', v_session.chess_draw_offer_ply,
    'created_at', v_session.created_at,
    'started_at', v_session.started_at,
    'completed_at', v_session.completed_at,
    'last_move_at', v_last_move_at,
    'moves', v_moves
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.get_active_chess_session(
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
    RETURN public.chess_error('UNAUTHORIZED');
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.relationships
     WHERE id = p_relationship_id
       AND status = 'active'
       AND chat_archived_at IS NULL
       AND (user_a = v_user OR user_b = v_user)
  ) THEN
    RETURN public.chess_error('FORBIDDEN');
  END IF;

  PERFORM public.expire_chess_for_relationship(p_relationship_id);
  SELECT id INTO v_session
    FROM public.game_sessions
   WHERE relationship_id = p_relationship_id
     AND game_type = 'chess'
     AND status IN ('invited', 'active')
   ORDER BY created_at DESC
   LIMIT 1;
  IF v_session IS NULL THEN
    RETURN jsonb_build_object('session_id', NULL);
  END IF;
  RETURN public.get_chess_state(v_session);
END;
$$;

-- ---------------------------------------------------------------------
-- 7. Grants.
-- ---------------------------------------------------------------------
REVOKE ALL ON FUNCTION public.chess_start_fen() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.chess_start_key() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.chess_inactivity() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.chess_error(text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.chess_create_session(uuid, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.chess_accept_session(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.chess_end_session(uuid, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.get_chess_state(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.get_active_chess_session(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.expire_chess_for_relationship(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.expire_chess_sessions() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.chess_session_starts()
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public.chess_error(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.chess_create_session(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.chess_accept_session(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.chess_end_session(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_chess_state(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_active_chess_session(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.expire_chess_sessions() TO service_role;

-- ---------------------------------------------------------------------
-- 8. The hourly sweep.
-- ---------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS pg_cron;

DO $$
BEGIN
  PERFORM cron.unschedule(jobid) FROM cron.job WHERE jobname = 'expire-chess-sessions';
END;
$$;
SELECT cron.schedule(
  'expire-chess-sessions',
  '31 * * * *',
  $$ SELECT public.expire_chess_sessions(); $$
);

-- ---------------------------------------------------------------------
-- 9. Restated from live with 'chess' added (diffs in the header).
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
    'chess'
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

DROP POLICY IF EXISTS game_sessions_relationship_members_insert ON public.game_sessions;
CREATE POLICY game_sessions_relationship_members_insert ON public.game_sessions
  FOR INSERT WITH CHECK (
    game_type <> ALL (ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess'])
    AND public.relationship_active_for_me(relationship_id));
DROP POLICY IF EXISTS game_sessions_relationship_members_update ON public.game_sessions;
CREATE POLICY game_sessions_relationship_members_update ON public.game_sessions
  FOR UPDATE
  USING (game_type <> ALL (ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess'])
    AND public.relationship_active_for_me(relationship_id))
  WITH CHECK (game_type <> ALL (ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess'])
    AND public.relationship_active_for_me(relationship_id));

DROP POLICY IF EXISTS game_rounds_relationship_members_insert ON public.game_session_rounds;
CREATE POLICY game_rounds_relationship_members_insert ON public.game_session_rounds
  FOR INSERT WITH CHECK (EXISTS (
    SELECT 1 FROM public.game_sessions s
    WHERE s.id = game_session_rounds.session_id
      AND s.game_type <> ALL (ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess'])
      AND public.relationship_active_for_me(s.relationship_id)));
DROP POLICY IF EXISTS game_rounds_relationship_members_update ON public.game_session_rounds;
CREATE POLICY game_rounds_relationship_members_update ON public.game_session_rounds
  FOR UPDATE
  USING (EXISTS (
    SELECT 1 FROM public.game_sessions s
    WHERE s.id = game_session_rounds.session_id
      AND s.game_type <> ALL (ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess'])
      AND public.relationship_active_for_me(s.relationship_id)))
  WITH CHECK (EXISTS (
    SELECT 1 FROM public.game_sessions s
    WHERE s.id = game_session_rounds.session_id
      AND s.game_type <> ALL (ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess'])
      AND public.relationship_active_for_me(s.relationship_id)));
DROP POLICY IF EXISTS game_rounds_relationship_members_delete ON public.game_session_rounds;
CREATE POLICY game_rounds_relationship_members_delete ON public.game_session_rounds
  FOR DELETE USING (EXISTS (
    SELECT 1 FROM public.game_sessions s
    WHERE s.id = game_session_rounds.session_id
      AND s.game_type <> ALL (ARRAY['paint_ball', 'snakes_and_ladders', 'word_hunt', 'chess'])
      AND public.relationship_active_for_me(s.relationship_id)));

-- ---------------------------------------------------------------------
-- 10. Generic member-callable game functions keep out of chess (review I1,
--     M1). Restated from live with the smallest change; diffs in the header.
-- ---------------------------------------------------------------------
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
  UPDATE public.game_sessions
     SET status = 'abandoned',
         abandon_reason = 'user_initiated',
         abandoned_at = now()
   WHERE id = p_session_id
     AND status IN ('invited', 'active')
     AND game_type IS DISTINCT FROM 'chess';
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
      AND s.game_type IS DISTINCT FROM 'chess';
  ELSE
    UPDATE public.game_sessions s
    SET skips_used_b = skips_used_b + 1
    FROM public.relationships r
    WHERE s.id = p_session_id
      AND s.relationship_id = r.id
      AND r.user_b = p_user_id
      AND s.skips_used_b < 1
      AND s.status = 'active'
      AND s.game_type IS DISTINCT FROM 'chess';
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
  RETURN public.game_invite_accept__before_envelopes(p_session_id);
END;
$function$;

REVOKE ALL ON FUNCTION public.game_invite_accept(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.game_invite_accept(uuid) TO authenticated;
