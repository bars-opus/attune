-- This or That, all at once (owner 2026-12-13; design
-- docs/superpowers/specs/2026-12-13-this-or-that-all-at-once-design.md).
--
-- Each partner answers all ten cards at their own pace and locks them in.
-- A partner's answers stay in the private this_or_that_round_answers until
-- both have locked in; the second lock-in copies every answer onto the
-- rounds, scores the game and completes it, in one transaction under the
-- session row's lock. Who has watched the reveal is kept per player.
--
-- This supersedes 20270113100300's between-rounds chooser: the choice of
-- the next card, its alternation and its push are gone, and so is the
-- client's completion RPC (the server completes the game now).
--
-- Replaced, as the database holds them, with only the changes named:
--   submit_this_or_that_answer        any unrevealed round, any order;
--                                     refused once the caller locked in;
--                                     never reveals.
--   this_or_that_round_state__ungated without next_chooser_id.
--   session_game_round_state__ungated This or That: whoever has not locked
--                                     in is waited on. THIS REPLACES THE
--                                     __ungated BODY; the gated public
--                                     wrapper is never named here.
--   game_push_on_round_complete       Truth or Dare only.
--   request_this_or_that_reminder     2 hours after the caller locked in,
--                                     while the partner has not.
--   expire_stale_session_games        an active This or That gets 72 hours
--                                     from its start.
-- New: this_or_that_players, this_or_that_has_locked,
-- lock_in_this_or_that_answers, mark_this_or_that_reveal_seen,
-- this_or_that_play_state.
-- game_push_on_this_or_that_pick is now cancel-only (no push per answer).
-- Dropped: choose_this_or_that_next_question, this_or_that_chooser,
-- complete_this_or_that_session.

-- ---------------------------------------------------------------------
-- Per-player state. Written only by the functions below.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.this_or_that_players (
  session_id uuid NOT NULL
    REFERENCES public.game_sessions(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  locked_at timestamptz,
  reveal_seen_at timestamptz,
  PRIMARY KEY (session_id, user_id)
);
ALTER TABLE public.this_or_that_players ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.this_or_that_players FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.this_or_that_has_locked(
  p_session_id uuid,
  p_user_id uuid
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.this_or_that_players player
     WHERE player.session_id = p_session_id
       AND player.user_id = p_user_id
       AND player.locked_at IS NOT NULL
  );
$$;
REVOKE ALL ON FUNCTION public.this_or_that_has_locked(uuid, uuid)
  FROM PUBLIC, anon, authenticated;

-- No push per answer: a partner hears once, when the other locks in. The
-- pick trigger stays, cancel-only (as Word Hunt's Start and Truth or Dare's
-- draw are, 20261213100030): a pick still cancels the picker's own pending
-- push, so someone already playing is not pinged a minute later.
CREATE OR REPLACE FUNCTION public.game_push_on_this_or_that_pick()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
SET lock_timeout = '250ms'
AS $$
DECLARE
  v_actor uuid;
  v_session_id uuid;
BEGIN
  BEGIN
    v_actor := auth.uid();
    IF v_actor IS NOT NULL THEN
      SELECT r.session_id INTO v_session_id
        FROM public.game_session_rounds r
       WHERE r.id = NEW.round_id;
      IF v_session_id IS NOT NULL THEN
        PERFORM public.game_cancel_turn_push(v_session_id, v_actor);
      END IF;
    END IF;
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'game_push_on_this_or_that_pick: %', SQLERRM;
  END;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION public.game_push_on_this_or_that_pick()
  FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS game_push_on_this_or_that_pick
  ON public.this_or_that_round_answers;
CREATE TRIGGER game_push_on_this_or_that_pick
  AFTER INSERT ON public.this_or_that_round_answers
  FOR EACH ROW EXECUTE FUNCTION public.game_push_on_this_or_that_pick();

-- ---------------------------------------------------------------------
-- An answer: any round not yet revealed, in any order, until the caller
-- locks in. It never reveals; the second lock-in does.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.submit_this_or_that_answer(
  p_round_id uuid,
  p_choice text
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_session_id uuid;
  v_both_answered boolean;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;
  IF p_choice NOT IN ('a', 'b') THEN
    RAISE EXCEPTION 'Choice must be a or b';
  END IF;

  -- The round and the session, locked in that order (the LOCK ORDER of
  -- 20261213100030: R, S).
  SELECT s.id, r.both_answered
    INTO v_session_id, v_both_answered
  FROM public.game_session_rounds r
  JOIN public.game_sessions s ON s.id = r.session_id
  JOIN public.relationships rel ON rel.id = s.relationship_id
  WHERE r.id = p_round_id
    AND s.game_type = 'this_or_that'
    AND s.status = 'active'
    AND (rel.user_a = v_user_id OR rel.user_b = v_user_id)
  FOR UPDATE OF r, s;

  IF v_session_id IS NULL THEN
    RAISE EXCEPTION 'Playable round not found';
  END IF;
  IF v_both_answered THEN
    RAISE EXCEPTION 'Round is already revealed';
  END IF;
  IF public.this_or_that_has_locked(v_session_id, v_user_id) THEN
    RAISE EXCEPTION 'Answers are locked in';
  END IF;

  INSERT INTO public.this_or_that_round_answers (
    round_id, user_id, choice, submitted_at
  ) VALUES (
    p_round_id, v_user_id, p_choice, now()
  )
  ON CONFLICT (round_id, user_id) DO UPDATE
    SET choice = EXCLUDED.choice,
        submitted_at = EXCLUDED.submitted_at;

  RETURN false;
END;
$$;
REVOKE ALL ON FUNCTION public.submit_this_or_that_answer(uuid, text)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.submit_this_or_that_answer(uuid, text)
  TO authenticated;

-- ---------------------------------------------------------------------
-- Lock in: every card answered, then final. The second lock-in reveals
-- and completes the game; a repeat by either is a no-op.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.lock_in_this_or_that_answers(
  p_session_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_session public.game_sessions%ROWTYPE;
  v_user_a uuid;
  v_user_b uuid;
  v_partner uuid;
  v_round_count integer;
  v_answered integer;
  v_match_count integer;
  v_first_lock boolean;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT s.*
    INTO v_session
  FROM public.game_sessions s
  JOIN public.relationships rel ON rel.id = s.relationship_id
  WHERE s.id = p_session_id
    AND s.game_type = 'this_or_that'
    AND (rel.user_a = v_user_id OR rel.user_b = v_user_id)
  FOR UPDATE OF s;

  IF v_session.id IS NULL THEN
    RAISE EXCEPTION 'Game unavailable';
  END IF;
  IF v_session.status = 'completed' THEN
    RETURN jsonb_build_object('revealed', true);
  END IF;
  IF v_session.status <> 'active' THEN
    RAISE EXCEPTION 'Game is not in play';
  END IF;

  SELECT rel.user_a, rel.user_b INTO v_user_a, v_user_b
  FROM public.relationships rel
  WHERE rel.id = v_session.relationship_id;
  v_partner := CASE WHEN v_user_id = v_user_a THEN v_user_b ELSE v_user_a END;

  SELECT count(*), count(own_answer.round_id)
    INTO v_round_count, v_answered
  FROM public.game_session_rounds r
  LEFT JOIN public.this_or_that_round_answers own_answer
    ON own_answer.round_id = r.id AND own_answer.user_id = v_user_id
  WHERE r.session_id = p_session_id;

  IF v_round_count = 0 OR v_answered < v_round_count THEN
    RAISE EXCEPTION 'Answer every question first';
  END IF;

  -- The locker's own pending push goes: they are here. A push that fails
  -- never fails the move (20261213100030).
  BEGIN
    PERFORM public.game_cancel_turn_push(p_session_id, v_user_id);
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'lock_in_this_or_that_answers: %', SQLERRM;
  END;

  v_first_lock := NOT public.this_or_that_has_locked(p_session_id, v_user_id);
  IF v_first_lock THEN
    INSERT INTO public.this_or_that_players (session_id, user_id, locked_at)
    VALUES (p_session_id, v_user_id, now())
    ON CONFLICT (session_id, user_id) DO UPDATE
      SET locked_at = COALESCE(public.this_or_that_players.locked_at, now());
    -- The card comes back down the chat: it is the partner's move now.
    PERFORM public.move_game_card(p_session_id, v_user_id);
    -- The session row moves (already locked above), so the chat cards and
    -- the partner's screen, which listen to game_sessions, hear of it.
    UPDATE public.game_sessions
       SET state_version = state_version + 1
     WHERE id = p_session_id;
  END IF;

  IF NOT public.this_or_that_has_locked(p_session_id, v_partner) THEN
    -- Told once: a repeated lock-in does not ping the partner again.
    IF v_first_lock THEN
      BEGIN
        PERFORM public.game_queue_turn_push(p_session_id, v_partner, 'turn');
      EXCEPTION WHEN OTHERS THEN
        RAISE WARNING 'lock_in_this_or_that_answers: %', SQLERRM;
      END;
    END IF;
    RETURN jsonb_build_object('revealed', false);
  END IF;

  -- Both are in: every round turns over at once.
  UPDATE public.game_session_rounds r
     SET answer_a = answer_a_row.choice,
         answer_b = answer_b_row.choice,
         answer_a_submitted_at = answer_a_row.submitted_at,
         answer_b_submitted_at = answer_b_row.submitted_at,
         both_answered = true,
         reveal_triggered_at = COALESCE(r.reveal_triggered_at, now())
    FROM public.this_or_that_round_answers answer_a_row,
         public.this_or_that_round_answers answer_b_row
   WHERE r.session_id = p_session_id
     AND NOT r.both_answered
     AND answer_a_row.round_id = r.id AND answer_a_row.user_id = v_user_a
     AND answer_b_row.round_id = r.id AND answer_b_row.user_id = v_user_b;

  INSERT INTO public.game_questions_seen (
    relationship_id, question_id, game_type, seen_at
  )
  SELECT v_session.relationship_id, r.question_id, 'this_or_that', now()
    FROM public.game_session_rounds r
   WHERE r.session_id = p_session_id
     AND r.question_id IS NOT NULL
  ON CONFLICT (relationship_id, question_id)
  DO UPDATE SET seen_at = EXCLUDED.seen_at;

  SELECT count(*) FILTER (
           WHERE r.answer_a IS NOT NULL AND r.answer_a = r.answer_b
         )
    INTO v_match_count
  FROM public.game_session_rounds r
  WHERE r.session_id = p_session_id;

  -- The finished push ('ended') follows from this update's own trigger.
  UPDATE public.game_sessions
     SET status = 'completed',
         current_round = total_rounds,
         total_rounds_completed = v_round_count,
         match_count = v_match_count,
         completed_at = COALESCE(completed_at, now())
   WHERE id = p_session_id;

  RETURN jsonb_build_object('revealed', true);
END;
$$;
REVOKE ALL ON FUNCTION public.lock_in_this_or_that_answers(uuid)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.lock_in_this_or_that_answers(uuid)
  TO authenticated;

-- ---------------------------------------------------------------------
-- The reveal watched: true only for the call that first records it, so
-- the first opening celebrates and later ones do not, on any phone.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.mark_this_or_that_reveal_seen(
  p_session_id uuid
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_status text;
  v_rows integer;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT s.status INTO v_status
  FROM public.game_sessions s
  JOIN public.relationships rel ON rel.id = s.relationship_id
  WHERE s.id = p_session_id
    AND s.game_type = 'this_or_that'
    AND (rel.user_a = v_user_id OR rel.user_b = v_user_id)
  FOR UPDATE OF s;

  IF v_status IS NULL THEN
    RAISE EXCEPTION 'Game unavailable';
  END IF;
  IF v_status <> 'completed' THEN
    RAISE EXCEPTION 'Game is not finished';
  END IF;

  INSERT INTO public.this_or_that_players (session_id, user_id, reveal_seen_at)
  VALUES (p_session_id, v_user_id, now())
  ON CONFLICT (session_id, user_id) DO UPDATE
    SET reveal_seen_at = now()
    WHERE public.this_or_that_players.reveal_seen_at IS NULL;
  GET DIAGNOSTICS v_rows = ROW_COUNT;

  -- The first opening moves the session row (locked above), so the card's
  -- "Reveal ready" hears that it was watched.
  IF v_rows > 0 THEN
    UPDATE public.game_sessions
       SET state_version = state_version + 1
     WHERE id = p_session_id;
  END IF;

  RETURN v_rows > 0;
END;
$$;
REVOKE ALL ON FUNCTION public.mark_this_or_that_reveal_seen(uuid)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mark_this_or_that_reveal_seen(uuid)
  TO authenticated;

-- ---------------------------------------------------------------------
-- Where the game stands for the caller: counts, never choices. NULL for a
-- non-member, and for a closed chapter (answered as if never a member,
-- as the gated reads are: 20261018110200).
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.this_or_that_play_state(
  p_session_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_user_a uuid;
  v_user_b uuid;
  v_partner uuid;
BEGIN
  IF v_user_id IS NULL THEN
    RETURN NULL;
  END IF;
  IF NOT public.chapter_rpc_open('session', p_session_id) THEN
    RETURN NULL;
  END IF;

  SELECT rel.user_a, rel.user_b INTO v_user_a, v_user_b
  FROM public.game_sessions s
  JOIN public.relationships rel ON rel.id = s.relationship_id
  WHERE s.id = p_session_id
    AND s.game_type = 'this_or_that'
    AND (rel.user_a = v_user_id OR rel.user_b = v_user_id);
  IF v_user_a IS NULL THEN
    RETURN NULL;
  END IF;
  v_partner := CASE WHEN v_user_id = v_user_a THEN v_user_b ELSE v_user_a END;

  RETURN jsonb_build_object(
    'my_answered_count', (
      SELECT count(*) FROM public.this_or_that_round_answers a
      JOIN public.game_session_rounds r ON r.id = a.round_id
      WHERE r.session_id = p_session_id AND a.user_id = v_user_id
    ),
    'partner_answered_count', (
      SELECT count(*) FROM public.this_or_that_round_answers a
      JOIN public.game_session_rounds r ON r.id = a.round_id
      WHERE r.session_id = p_session_id AND a.user_id = v_partner
    ),
    'my_locked_at', (
      SELECT p.locked_at FROM public.this_or_that_players p
      WHERE p.session_id = p_session_id AND p.user_id = v_user_id
    ),
    'partner_locked_at', (
      SELECT p.locked_at FROM public.this_or_that_players p
      WHERE p.session_id = p_session_id AND p.user_id = v_partner
    ),
    'my_reveal_seen_at', (
      SELECT p.reveal_seen_at FROM public.this_or_that_players p
      WHERE p.session_id = p_session_id AND p.user_id = v_user_id
    )
  );
END;
$$;
REVOKE ALL ON FUNCTION public.this_or_that_play_state(uuid)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.this_or_that_play_state(uuid)
  TO authenticated;

-- ---------------------------------------------------------------------
-- The round state, without the chooser (20270113100300's body otherwise).
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.this_or_that_round_state__ungated(
  p_session_id uuid
)
RETURNS SETOF jsonb
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT jsonb_build_object(
    'id', r.id,
    'session_id', r.session_id,
    'round_number', r.round_number,
    'question_id', r.question_id,
    'answer_a', CASE
      WHEN r.both_answered THEN r.answer_a
      WHEN rel.user_a = auth.uid() THEN own_answer.choice
      ELSE NULL
    END,
    'answer_b', CASE
      WHEN r.both_answered THEN r.answer_b
      WHEN rel.user_b = auth.uid() THEN own_answer.choice
      ELSE NULL
    END,
    'answer_a_submitted_at', CASE
      WHEN r.both_answered THEN r.answer_a_submitted_at
      WHEN rel.user_a = auth.uid() THEN own_answer.submitted_at
      ELSE NULL
    END,
    'answer_b_submitted_at', CASE
      WHEN r.both_answered THEN r.answer_b_submitted_at
      WHEN rel.user_b = auth.uid() THEN own_answer.submitted_at
      ELSE NULL
    END,
    'has_answer_a', EXISTS (
      SELECT 1
      FROM public.this_or_that_round_answers answer_presence
      WHERE answer_presence.round_id = r.id
        AND answer_presence.user_id = rel.user_a
    ),
    'has_answer_b', EXISTS (
      SELECT 1
      FROM public.this_or_that_round_answers answer_presence
      WHERE answer_presence.round_id = r.id
        AND answer_presence.user_id = rel.user_b
    ),
    'both_answered', r.both_answered,
    'reveal_triggered_at', r.reveal_triggered_at,
    'is_custom', r.is_custom,
    'custom_question_data', r.custom_question_data,
    'game_questions', CASE
      WHEN q.id IS NULL THEN NULL
      ELSE jsonb_build_object(
        'question_text', q.question_text,
        'option_a', q.option_a,
        'option_b', q.option_b,
        'emoji_a', q.emoji_a,
        'emoji_b', q.emoji_b,
        'is_interesting', q.is_interesting
      )
    END
  )
  FROM public.game_session_rounds r
  JOIN public.game_sessions s ON s.id = r.session_id
  JOIN public.relationships rel ON rel.id = s.relationship_id
  LEFT JOIN public.game_questions q ON q.id = r.question_id
  LEFT JOIN public.this_or_that_round_answers own_answer
    ON own_answer.round_id = r.id
   AND own_answer.user_id = auth.uid()
  WHERE r.session_id = p_session_id
    AND s.game_type = 'this_or_that'
    AND (rel.user_a = auth.uid() OR rel.user_b = auth.uid())
  ORDER BY r.round_number;
$$;

REVOKE ALL ON FUNCTION public.this_or_that_round_state__ungated(uuid)
  FROM PUBLIC, anon, authenticated;


-- ---------------------------------------------------------------------
-- Whose move, for the chat card and the hub: 20270113100300's body with
-- the This or That branch replaced. THIS REPLACES
-- session_game_round_state__ungated AND MUST NEVER NAME
-- public.session_game_round_state(uuid) IN A CREATE OR A GRANT.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.session_game_round_state__ungated(p_session_id uuid)
RETURNS TABLE(viewer_answered boolean, partner_answered boolean)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
-- 'public', as the body it fronts (whose_move_contracts [wrapper_intact]).
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_type text;
  v_status text;
  v_round_no integer;
  v_total integer;
  v_user_a uuid;
  v_user_b uuid;
  v_round public.game_session_rounds%ROWTYPE;
  v_waited uuid;
BEGIN
  SELECT gs.game_type, gs.status, GREATEST(COALESCE(gs.current_round, 1), 1),
         gs.total_rounds, r.user_a, r.user_b
    INTO v_type, v_status, v_round_no, v_total, v_user_a, v_user_b
    FROM public.game_sessions gs
    JOIN public.relationships r ON r.id = gs.relationship_id
   WHERE gs.id = p_session_id
     AND v_user IN (r.user_a, r.user_b);

  IF FOUND AND v_type = 'truth_or_dare' AND v_status = 'active'
     AND v_round_no <= COALESCE(v_total, 0) THEN
    SELECT * INTO v_round FROM public.game_session_rounds gsr
     WHERE gsr.session_id = p_session_id AND gsr.round_number = v_round_no
     ORDER BY gsr.created_at
     LIMIT 1;

    IF NOT FOUND THEN
      -- No envelope chosen yet: the turn player (the acceptor on odd rounds).
      v_waited := public.truth_or_dare_turn_player(p_session_id, v_round_no);
    ELSIF v_round.active_partner_id IS NULL THEN
      v_waited := NULL;
    ELSIF v_round.both_answered
          OR (v_round.chosen_type = 'dare' AND v_round.dare_done_at IS NOT NULL) THEN
      -- A truth to read, or a dare to confirm: the other partner.
      v_waited := CASE WHEN v_round.active_partner_id = v_user_a THEN v_user_b ELSE v_user_a END;
    ELSE
      -- A truth to answer, or a dare to do: the turn player.
      v_waited := v_round.active_partner_id;
    END IF;

    IF v_waited IS NOT NULL THEN
      RETURN QUERY SELECT (v_waited <> v_user), (v_waited = v_user);
      RETURN;
    END IF;
  END IF;

  -- This or That, all at once (20270113100500): whoever has not locked in
  -- their ten is waited on; the viewer first, then the partner.
  IF FOUND AND v_type = 'this_or_that' AND v_status = 'active' THEN
    IF NOT public.this_or_that_has_locked(p_session_id, v_user) THEN
      v_waited := v_user;
    ELSIF NOT public.this_or_that_has_locked(
      p_session_id, CASE WHEN v_user = v_user_a THEN v_user_b ELSE v_user_a END
    ) THEN
      v_waited := CASE WHEN v_user = v_user_a THEN v_user_b ELSE v_user_a END;
    END IF;
    IF v_waited IS NOT NULL THEN
      RETURN QUERY SELECT (v_waited <> v_user), (v_waited = v_user);
      RETURN;
    END IF;
  END IF;

  RETURN QUERY SELECT * FROM public.session_game_round_state__before_envelopes(p_session_id);
END;
$$;
REVOKE ALL ON FUNCTION public.session_game_round_state__ungated(uuid) FROM PUBLIC, anon, authenticated;


-- ---------------------------------------------------------------------
-- The push when a round is answered by both: Truth or Dare only now (a
-- This or That round turns over only at the end, with the game).
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.game_push_on_round_complete()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
SET lock_timeout = '250ms'
AS $$
DECLARE
  v_actor uuid;
  v_game_type text;
  v_total_rounds integer;
  v_user_a uuid;
  v_user_b uuid;
  v_recipient uuid;
BEGIN
  BEGIN
    v_actor := auth.uid();
    IF v_actor IS NOT NULL AND NEW.session_id IS NOT NULL THEN
      SELECT s.game_type, s.total_rounds, rel.user_a, rel.user_b
        INTO v_game_type, v_total_rounds, v_user_a, v_user_b
        FROM public.game_sessions s
        JOIN public.relationships rel ON rel.id = s.relationship_id
       WHERE s.id = NEW.session_id;

      IF v_game_type = 'truth_or_dare' THEN
        PERFORM public.game_cancel_turn_push(NEW.session_id, v_actor);

        IF v_game_type = 'truth_or_dare' AND NEW.active_partner_id IS NOT NULL THEN
          -- a: the reader is the member who did not answer the card.
          v_recipient := CASE WHEN NEW.active_partner_id = v_user_a THEN v_user_b
                              WHEN NEW.active_partner_id = v_user_b THEN v_user_a END;
        END IF;
        -- c: anything else leaves v_recipient NULL: nothing is queued.

        IF v_recipient IS NOT NULL THEN
          PERFORM public.game_queue_turn_push(NEW.session_id, v_recipient, 'turn');
        END IF;
      END IF;
    END IF;
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'game_push_on_round_complete: %', SQLERRM;
  END;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION public.game_push_on_round_complete() FROM PUBLIC, anon, authenticated;

-- ---------------------------------------------------------------------
-- The nudge: two hours after the caller locked in, while the partner has
-- not; at most once every four hours (unchanged).
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.request_this_or_that_reminder(
  p_session_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_user_a uuid;
  v_user_b uuid;
  v_remind_last_sent_at timestamptz;
  v_locked_at timestamptz;
  v_recipient_id uuid;
  v_sender_name text;
  v_player_id text;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  SELECT rel.user_a, rel.user_b, session_row.remind_last_sent_at
    INTO v_user_a, v_user_b, v_remind_last_sent_at
  FROM public.game_sessions session_row
  JOIN public.relationships rel ON rel.id = session_row.relationship_id
  WHERE session_row.id = p_session_id
    AND session_row.game_type = 'this_or_that'
    AND session_row.status = 'active'
    AND (rel.user_a = v_user_id OR rel.user_b = v_user_id)
  FOR UPDATE OF session_row;

  IF v_user_a IS NULL THEN
    RAISE EXCEPTION 'Active session unavailable';
  END IF;
  v_recipient_id := CASE WHEN v_user_id = v_user_a THEN v_user_b ELSE v_user_a END;

  SELECT player.locked_at INTO v_locked_at
  FROM public.this_or_that_players player
  WHERE player.session_id = p_session_id AND player.user_id = v_user_id;

  IF v_locked_at IS NULL
     OR public.this_or_that_has_locked(p_session_id, v_recipient_id) THEN
    RAISE EXCEPTION 'A reminder is not available for this game';
  END IF;
  IF v_locked_at > now() - interval '2 hours' THEN
    RAISE EXCEPTION 'The reminder is not ready yet';
  END IF;
  IF v_remind_last_sent_at IS NOT NULL
     AND v_remind_last_sent_at > now() - interval '4 hours' THEN
    RAISE EXCEPTION 'A reminder was sent recently';
  END IF;

  UPDATE public.game_sessions
     SET remind_last_sent_at = now()
   WHERE id = p_session_id;
  PERFORM public.game_queue_turn_push(p_session_id, v_recipient_id, 'reminder');

  SELECT profile.display_name INTO v_sender_name
  FROM public.profiles profile
  WHERE profile.id = v_user_id;
  SELECT profile.onesignal_player_id INTO v_player_id
  FROM public.profiles profile
  WHERE profile.id = v_recipient_id;

  RETURN jsonb_build_object(
    'recipient_id', v_recipient_id,
    'player_id', v_player_id,
    'sender_name', COALESCE(v_sender_name, 'Your partner')
  );
END;
$$;
REVOKE ALL ON FUNCTION public.request_this_or_that_reminder(uuid)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.request_this_or_that_reminder(uuid)
  TO authenticated;

-- ---------------------------------------------------------------------
-- Expiry: 20260934100000's body with This or That's active window now 72
-- hours from the start for both to lock in (no per-round window).
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.expire_stale_session_games()
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_count integer;
BEGIN
  WITH stale AS (
    UPDATE public.game_sessions session_row
       SET status = 'abandoned',
           abandon_reason = CASE
             WHEN session_row.status = 'invited' THEN 'invite_expired'
             ELSE 'inactivity'
           END,
           abandoned_at = now()
     WHERE session_row.status IN ('invited', 'active')
       AND (
         (
           session_row.game_type = 'this_or_that'
           AND (
             (
               session_row.status = 'invited'
               AND session_row.created_at < now() - interval '48 hours'
             )
             OR (
               session_row.status = 'active'
               AND COALESCE(session_row.started_at, session_row.created_at)
                   < now() - interval '72 hours'
             )
           )
         )
         OR (
           session_row.game_type IN (
             'mirror',
             'sliding_scale',
             'scenario',
             'truth_or_dare'
           )
           AND COALESCE(
             (
               SELECT max(round_row.created_at)
               FROM public.game_session_rounds round_row
               WHERE round_row.session_id = session_row.id
             ),
             session_row.created_at
           ) < now() - interval '7 days'
         )
       )
    RETURNING session_row.id
  )
  SELECT count(*) INTO v_count FROM stale;

  RETURN v_count;
END;
$$;
REVOKE ALL ON FUNCTION public.expire_stale_session_games()
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.expire_stale_session_games()
  TO service_role;

-- ---------------------------------------------------------------------
-- Gone: the chooser and the client's completion.
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS public.choose_this_or_that_next_question(uuid, integer, text, uuid);
DROP FUNCTION IF EXISTS public.this_or_that_chooser(uuid, integer);
DROP FUNCTION IF EXISTS public.complete_this_or_that_session(uuid);
