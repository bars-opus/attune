-- A Truth or Dare round completes when the turn player answers.
--
-- THE BUG THIS FIXES. submit_truth_or_dare_answer (20260934200000) marks a
-- round complete only when BOTH answer columns are filled. In Truth or
-- Dare only the turn player (game_session_rounds.active_partner_id) ever
-- answers a card, so no turn-based round could ever finish: both_answered
-- stayed false and revealed_at stayed null for every one of them.
--
-- It used to work by accident. Until the 7 September change the client
-- wrote the '__revealed__' placeholder into the partner's column on
-- submit, which filled the second column and so completed the round. That
-- change rightly removed the placeholder (it destroyed real answers), but
-- nothing replaced the job it had been doing.
--
-- Two changes to the function; everything else is copied unchanged:
--   1. A round whose turn player has just answered is complete. A round
--      with no active_partner_id keeps the two-answer rule.
--   2. In the idempotent branch, a round left open by the old rule is
--      closed when its turn player sends again. The stored answer is kept.
--      There is deliberately no bulk update of old rounds: they heal on
--      the turn player's next send.
--
-- What fires when both_answered becomes true: the completing UPDATE below
-- touches only both_answered and revealed_at, exactly as the two-answer
-- path always did, so the same AFTER UPDATE triggers see the same change
-- (resurface_game_message_for_round finds no answer slot newly filled and
-- does not move the card; queue_truth_answer_safety sees no new answer
-- text). The answer write itself is the same statement as before.
CREATE OR REPLACE FUNCTION public.submit_truth_or_dare_answer(
  p_round_id uuid,
  p_answer text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_round public.game_session_rounds%ROWTYPE;
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
  v_is_a boolean;
  v_both boolean;
BEGIN
  IF v_user IS NULL THEN
    RETURN jsonb_build_object('error', true, 'code', 'UNAUTHORIZED');
  END IF;

  IF p_answer IS NULL OR btrim(p_answer) = '' THEN
    RETURN jsonb_build_object('error', true, 'code', 'EMPTY_ANSWER');
  END IF;

  -- Bounded so a client cannot store an unbounded blob in a shared row.
  IF char_length(p_answer) > 2000 THEN
    RETURN jsonb_build_object('error', true, 'code', 'ANSWER_TOO_LONG');
  END IF;

  SELECT * INTO v_round FROM public.game_session_rounds
  WHERE id = p_round_id
  FOR UPDATE;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_FOUND');
  END IF;

  SELECT * INTO v_session FROM public.game_sessions
  WHERE id = v_round.session_id AND game_type = 'truth_or_dare';
  IF NOT FOUND THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_FOUND');
  END IF;

  SELECT * INTO v_rel FROM public.relationships
  WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a <> v_user AND v_rel.user_b <> v_user) THEN
    RETURN jsonb_build_object('error', true, 'code', 'FORBIDDEN');
  END IF;

  IF v_session.status <> 'active' THEN
    RETURN jsonb_build_object('error', true, 'code', 'SESSION_EXPIRED');
  END IF;

  v_is_a := v_rel.user_a = v_user;

  -- Idempotent: a retried submit returns the stored state rather than
  -- overwriting an answer the player may have already moved past.
  IF (v_is_a AND v_round.answer_a IS NOT NULL)
     OR (NOT v_is_a AND v_round.answer_b IS NOT NULL) THEN
    -- A round left open by the old two-answer rule is closed when its
    -- turn player sends again. The stored answer is not replaced. With no
    -- turn player the comparison is NULL and this falls through.
    IF v_round.active_partner_id = v_user
       AND NOT COALESCE(v_round.both_answered, false) THEN
      UPDATE public.game_session_rounds
         SET both_answered = true,
             revealed_at = COALESCE(revealed_at, now())
       WHERE id = p_round_id;
      RETURN jsonb_build_object('ok', true, 'existing', true, 'both_answered', true);
    END IF;

    RETURN jsonb_build_object(
      'ok', true,
      'existing', true,
      'both_answered', v_round.both_answered
    );
  END IF;

  -- Writes ONLY the caller's own column. The partner's is untouched --
  -- which is the whole point of this function existing.
  IF v_is_a THEN
    UPDATE public.game_session_rounds
       SET answer_a = p_answer,
           answer_a_submitted_at = now(),
           a_revealed_at = COALESCE(a_revealed_at, now())
     WHERE id = p_round_id;
  ELSE
    UPDATE public.game_session_rounds
       SET answer_b = p_answer,
           answer_b_submitted_at = now(),
           b_revealed_at = COALESCE(b_revealed_at, now())
     WHERE id = p_round_id;
  END IF;

  -- Complete when both columns are filled, or when the caller is the
  -- round's turn player: only the turn player answers a Truth or Dare card.
  SELECT (answer_a IS NOT NULL AND answer_b IS NOT NULL)
         OR (active_partner_id IS NOT NULL AND active_partner_id = v_user)
    INTO v_both
  FROM public.game_session_rounds WHERE id = p_round_id;

  IF v_both AND NOT v_round.both_answered THEN
    UPDATE public.game_session_rounds
       SET both_answered = true,
           revealed_at = COALESCE(revealed_at, now())
     WHERE id = p_round_id;
  END IF;

  RETURN jsonb_build_object(
    'ok', true,
    'existing', false,
    'both_answered', COALESCE(v_both, false)
  );
END;
$$;

REVOKE ALL ON FUNCTION public.submit_truth_or_dare_answer(uuid, text)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.submit_truth_or_dare_answer(uuid, text)
  TO authenticated;

COMMENT ON FUNCTION public.submit_truth_or_dare_answer(uuid, text) IS
  'Writes only the calling partner''s answer. The turn player''s answer '
  'completes the round (a round with no turn player completes when both '
  'partners have answered). Replaces a client-side update that set the '
  'other partner''s column to a sentinel, destroying their answer.';
