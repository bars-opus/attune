-- This or That: the partner who accepted chooses first, and the choosing
-- alternates from the choices saved (owner 2026-12-13: "when you sent the
-- invite, once your partner accepts they start playing", the rule Truth or
-- Dare's turns follow since 20270113100100 / 20270113100200).
--
-- Both partners answer every card at once; a turn in This or That is
-- choosing where the next card comes from. Round 1 is dealt when the
-- invite is accepted, so the first choice is round 2's.
--
-- WHAT WAS WRONG. 20260934100000:481-486 gave round 2 to user_a, round 3 to
-- user_b, and so on: the order the couple's row happens to keep, not who
-- invited whom. For about half of couples the inviter chose first.
--
-- THE RULE (this_or_that_chooser):
--   * round 1: nobody (it is dealt);
--   * a round whose previous round has its chooser saved: the other partner;
--   * round 2 otherwise: the acceptor (the member who is not initiator_id);
--   * a later round with no chooser saved before it (a game begun before
--     this file, mid-way): the old order, user_a on even rounds, so a game
--     in play never hands two choices running to one partner (the Truth or
--     Dare bug 20270113100200 fixed).
-- Each choice is now saved on its round (active_partner_id = the chooser;
-- nothing else reads it for This or That).
--
-- Everything that asks who chooses calls the one function: the choose
-- RPC's guard, whose move between rounds (the chat card and the hub,
-- session_game_round_state__ungated), the push when a round is answered by
-- both (game_push_on_round_complete), and the app (this_or_that_round_state
-- gains next_chooser_id on every round).
--
-- Deploy: plain `supabase db push`. App and server ship together
-- (pre-launch, no older builds).

CREATE OR REPLACE FUNCTION public.this_or_that_chooser(
  p_session_id uuid,
  p_round integer
)
RETURNS uuid
LANGUAGE sql
STABLE
SET search_path = ''
AS $$
  SELECT CASE
           WHEN p_round IS NULL OR p_round < 2 THEN NULL
           ELSE COALESCE(
             (SELECT CASE WHEN gr.active_partner_id = r.user_a THEN r.user_b
                          WHEN gr.active_partner_id = r.user_b THEN r.user_a
                     END
                FROM public.game_session_rounds gr
               WHERE gr.session_id = s.id
                 AND gr.round_number = p_round - 1
               ORDER BY gr.created_at
               LIMIT 1),
             CASE
               WHEN p_round = 2 THEN
                 CASE WHEN r.user_a = s.initiator_id THEN r.user_b ELSE r.user_a END
               WHEN p_round % 2 = 0 THEN r.user_a
               ELSE r.user_b
             END
           )
         END
    FROM public.game_sessions s
    JOIN public.relationships r ON r.id = s.relationship_id
   WHERE s.id = p_session_id
     AND s.game_type = 'this_or_that';
$$;

REVOKE ALL ON FUNCTION public.this_or_that_chooser(uuid, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.this_or_that_chooser(uuid, integer) TO authenticated;

-- ---------------------------------------------------------------------
-- The choose RPC: 20260934100000:409-640 as it stands (the database holds
-- that body byte for byte), with the chooser from this_or_that_chooser and
-- the choice saved on its round. Nothing else changes.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.choose_this_or_that_next_question(
  p_session_id uuid,
  p_round_number integer,
  p_source text,
  p_custom_owner_id uuid DEFAULT NULL
)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_user_a uuid;
  v_user_b uuid;
  v_tone text;
  v_current_round integer;
  v_total_rounds integer;
  v_chooser_id uuid;
  v_tone_level integer;
  v_question public.game_questions%ROWTYPE;
  v_custom public.custom_this_or_that_questions%ROWTYPE;
  v_result text := p_source;
  v_match_count integer;
  v_completed_count integer;
  v_updated_count integer;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;
  IF p_source NOT IN ('preset', 'custom') THEN
    RAISE EXCEPTION 'Source must be preset or custom';
  END IF;

  SELECT rel.user_a,
         rel.user_b,
         s.tone,
         s.current_round,
         s.total_rounds
    INTO v_user_a,
         v_user_b,
         v_tone,
         v_current_round,
         v_total_rounds
  FROM public.game_sessions s
  JOIN public.relationships rel ON rel.id = s.relationship_id
  WHERE s.id = p_session_id
    AND s.game_type = 'this_or_that'
    AND s.status = 'active'
    AND (rel.user_a = v_user_id OR rel.user_b = v_user_id)
  FOR UPDATE OF s;

  IF v_user_a IS NULL THEN
    RAISE EXCEPTION 'Active session not found';
  END IF;
  IF p_round_number <= v_current_round THEN
    RETURN 'already_selected';
  END IF;
  IF p_round_number <> v_current_round + 1
     OR p_round_number > v_total_rounds THEN
    RAISE EXCEPTION 'Invalid next round';
  END IF;
  IF NOT EXISTS (
    SELECT 1
    FROM public.game_session_rounds current_round
    WHERE current_round.session_id = p_session_id
      AND current_round.round_number = v_current_round
      AND current_round.both_answered = true
  ) THEN
    RAISE EXCEPTION 'Current round is not complete';
  END IF;

  -- The acceptor chooses first, then the choosing alternates from the
  -- choices saved (this_or_that_chooser, 20270113100300).
  v_chooser_id := public.this_or_that_chooser(p_session_id, p_round_number);
  IF v_chooser_id IS NULL OR v_user_id <> v_chooser_id THEN
    RAISE EXCEPTION 'It is not your turn to choose';
  END IF;

  IF p_source = 'custom' THEN
    IF p_custom_owner_id IS NULL
       OR p_custom_owner_id NOT IN (v_user_a, v_user_b) THEN
      RAISE EXCEPTION 'Custom deck owner must be one of the partners';
    END IF;

    SELECT cq.*
      INTO v_custom
    FROM public.custom_this_or_that_questions cq
    WHERE cq.user_id = p_custom_owner_id
      AND cq.is_private = false
      AND cq.hidden_for_review = false
      AND cq.tone = v_tone
      AND NOT EXISTS (
        SELECT 1
        FROM public.game_session_rounds used
        WHERE used.session_id = p_session_id
          AND used.custom_question_data->>'custom_question_id' = cq.id::text
      )
    ORDER BY cq.times_used ASC, cq.last_used_at ASC NULLS FIRST
    LIMIT 1;

    IF v_custom.id IS NULL THEN
      v_result := 'preset_fallback';
    END IF;
  END IF;

  IF p_source = 'preset' OR v_custom.id IS NULL THEN
    v_tone_level := CASE v_tone
      WHEN 'intimate' THEN 4
      WHEN 'spicy' THEN 3
      WHEN 'romantic' THEN 2
      ELSE 1
    END;

    SELECT q.*
      INTO v_question
    FROM public.game_questions q
    WHERE q.game_type = 'this_or_that'
      AND q.active = true
      AND (q.tone = 'playful' OR q.tone_level <= v_tone_level)
      AND NOT EXISTS (
        SELECT 1
        FROM public.game_session_rounds used
        WHERE used.session_id = p_session_id
          AND used.question_id = q.id
      )
    ORDER BY random()
    LIMIT 1;

    IF v_question.id IS NULL THEN
      SELECT q.*
        INTO v_question
      FROM public.game_questions q
      WHERE q.game_type = 'this_or_that'
        AND q.active = true
        AND (q.tone = 'playful' OR q.tone_level <= v_tone_level)
      ORDER BY random()
      LIMIT 1;
    END IF;
    IF v_question.id IS NULL THEN
      RAISE EXCEPTION 'No eligible preset question is available';
    END IF;
  END IF;

  IF v_custom.id IS NOT NULL THEN
    DELETE FROM public.this_or_that_round_answers private_answer
    USING public.game_session_rounds target_round
    WHERE target_round.id = private_answer.round_id
      AND target_round.session_id = p_session_id
      AND target_round.round_number = p_round_number;

    UPDATE public.game_session_rounds
       SET question_id = NULL,
           is_custom = true,
           custom_question_data = jsonb_build_object(
             'custom_question_id', v_custom.id,
             'question_text', v_custom.question_text,
             'option_a', v_custom.option_a,
             'option_b', v_custom.option_b,
             'emoji_a', v_custom.emoji_a,
             'emoji_b', v_custom.emoji_b
           ),
           answer_a = NULL,
           answer_b = NULL,
           answer_a_submitted_at = NULL,
           answer_b_submitted_at = NULL,
           both_answered = false,
           reveal_triggered_at = NULL,
           -- Who chose it: the next choice is the other partner's.
           active_partner_id = v_user_id
     WHERE session_id = p_session_id
       AND round_number = p_round_number;
    GET DIAGNOSTICS v_updated_count = ROW_COUNT;

    UPDATE public.custom_this_or_that_questions
       SET times_used = times_used + 1,
           last_used_at = now()
     WHERE id = v_custom.id;
  ELSE
    DELETE FROM public.this_or_that_round_answers private_answer
    USING public.game_session_rounds target_round
    WHERE target_round.id = private_answer.round_id
      AND target_round.session_id = p_session_id
      AND target_round.round_number = p_round_number;

    UPDATE public.game_session_rounds
       SET question_id = v_question.id,
           is_custom = false,
           custom_question_data = NULL,
           answer_a = NULL,
           answer_b = NULL,
           answer_a_submitted_at = NULL,
           answer_b_submitted_at = NULL,
           both_answered = false,
           reveal_triggered_at = NULL,
           -- Who chose it: the next choice is the other partner's.
           active_partner_id = v_user_id
     WHERE session_id = p_session_id
       AND round_number = p_round_number;
    GET DIAGNOSTICS v_updated_count = ROW_COUNT;
  END IF;

  IF v_updated_count = 0 THEN
    RAISE EXCEPTION 'Prepared round not found';
  END IF;

  SELECT count(*) FILTER (WHERE both_answered),
         count(*) FILTER (
           WHERE both_answered
             AND answer_a IS NOT NULL
             AND answer_a = answer_b
         )
    INTO v_completed_count, v_match_count
  FROM public.game_session_rounds
  WHERE session_id = p_session_id;

  UPDATE public.game_sessions
     SET current_round = p_round_number,
         total_rounds_completed = v_completed_count,
         match_count = v_match_count
   WHERE id = p_session_id;

  RETURN v_result;
END;
$$;

REVOKE ALL ON FUNCTION public.choose_this_or_that_next_question(
  uuid,
  integer,
  text,
  uuid
) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.choose_this_or_that_next_question(
  uuid,
  integer,
  text,
  uuid
) TO authenticated;

-- ---------------------------------------------------------------------
-- The round state, for the app, with next_chooser_id on each round (who
-- chooses the round after it; null after the last round).
--
-- THIS REPLACES this_or_that_round_state__ungated AND MUST NEVER NAME
-- public.this_or_that_round_state(uuid) IN A CREATE OR A GRANT: that name
-- is the closed-chapter gate since 20261018110200_chapter_reads.sql, which
-- renamed the real body to __ungated and revoked it from every client
-- role. The body is 20260934100000:192-270 as the database holds it, with
-- the one key added; the same attributes; nothing is granted.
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
    'next_chooser_id', CASE
      WHEN r.round_number < s.total_rounds
        THEN public.this_or_that_chooser(r.session_id, r.round_number + 1)
    END,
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
-- Whose move, for the chat card and the hub. THIS REPLACES
-- session_game_round_state__ungated AND MUST NEVER NAME
-- public.session_game_round_state(uuid) IN A CREATE OR A GRANT (the gate,
-- 20261018110200; whose_move_contracts [wrapper_intact]). The body is
-- 20270113100100's as the database holds it, with a This or That branch
-- ahead of the fall-through; nothing is granted.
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

  -- This or That after a reveal that is not the last: whoever chooses the
  -- next card is waited on (this_or_that_chooser; it was user_a on even
  -- rounds in the body below, 20261213100060 File E 3).
  IF FOUND AND v_type = 'this_or_that' AND v_status = 'active'
     AND v_round_no < COALESCE(v_total, 0)
     AND EXISTS (
       SELECT 1 FROM public.game_session_rounds gsr
        WHERE gsr.session_id = p_session_id
          AND gsr.round_number = v_round_no
          AND gsr.both_answered IS TRUE
     ) THEN
    v_waited := public.this_or_that_chooser(p_session_id, v_round_no + 1);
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
-- The push when a round is answered by both: 20261213100030:186-236 as the
-- database holds it, with This or That's recipient from
-- this_or_that_chooser. The trigger is unchanged.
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

      IF v_game_type IN ('truth_or_dare', 'this_or_that') THEN
        PERFORM public.game_cancel_turn_push(NEW.session_id, v_actor);

        IF v_game_type = 'truth_or_dare' AND NEW.active_partner_id IS NOT NULL THEN
          -- a: the reader is the member who did not answer the card.
          v_recipient := CASE WHEN NEW.active_partner_id = v_user_a THEN v_user_b
                              WHEN NEW.active_partner_id = v_user_b THEN v_user_a END;
        ELSIF v_game_type = 'this_or_that'
              AND NEW.round_number < v_total_rounds THEN
          -- b: the next card's chooser (this_or_that_chooser).
          v_recipient := public.this_or_that_chooser(NEW.session_id, NEW.round_number + 1);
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
