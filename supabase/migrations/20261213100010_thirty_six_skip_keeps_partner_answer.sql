-- 36 Questions: a skip never deletes a partner's answer, and works before the
-- partner has joined (Games platform phase 3b, task 3; owner decision 11).
--
-- What was wrong with replace_thirty_six_question (20260625120000):
--   * It deleted every answer on the skipped round -- the partner's included.
--     One player could erase what the other had written, in a game about
--     hearing what your partner said.
--   * It refused unless the chapter's session was 'active', so the player who
--     started a chapter could not skip a question before the partner joined
--     ('invited').
--   * It never read auth.uid(): any signed-in user who knew a session and
--     round id could skip on someone else's chapter.
--
-- The body below is the original, copied, with only these changes:
--   1. The session is found only for one of its couple (an EXISTS on
--      public.relationships, user_a or user_b, as mark_thirty_six_round_complete
--      derives the couple). An outsider, and a call with no user, get the
--      refusal a missing session gets, so it says nothing about whether the
--      session exists. FOR UPDATE still locks the session row alone (a
--      sub-SELECT in WHERE is not locked).
--   2. status IN ('invited', 'active') -- was status = 'active'.
--   3. If the partner has a (not removed) answer on the round, the skip is
--      refused with 'partner_answered' (SQLSTATE 22023, the shape
--      increment_skip_count uses for skip_unavailable). Checked once after the
--      round is found and again as the last statement before RETURN QUERY.
--   4. Only the caller's own answer is deleted.
--   5. The round row is read FOR UPDATE. The partner's answer is a direct
--      INSERT into thirty_six_question_answers whose foreign-key check takes
--      FOR KEY SHARE on this round row; the function's own UPDATE of the round
--      (FOR NO KEY UPDATE) does not conflict with that, so without this lock
--      an answer whose INSERT was still uncommitted at the last check could
--      commit after it, onto a question that had just been replaced. With it,
--      an in-flight answer makes the skip wait and then see it (refused). An
--      answer INSERT that starts after the skip has locked the round waits
--      for the skip to commit and then lands on the NEW question; nothing in
--      this function stops that (the skip came first), so the app has to
--      notice the question changed. And an answer written over the partner's
--      own existing (removed) row -- the app's upsert taking its ON CONFLICT
--      DO UPDATE path -- changes no key, takes no lock on the round and is
--      not held back by this lock at all; only the second check catches it,
--      and only if it commits before that check runs. Lock order is
--      unchanged: session row, then round row.
--      (Pinned by supabase/tests/thirty_six_skip_concurrent_test.sh.)
--
-- Unchanged: signature, return shape, SECURITY DEFINER, search_path, the skip
-- limit (two a chapter), how the replacement question is chosen, and every
-- existing refusal. Triggers: no trigger fires on a DELETE of
-- thirty_six_question_answers; the round UPDATE and the skips_used UPDATE fire
-- exactly what they fired before (aa_game_write_guard and the This or That /
-- Truth or Dare / card triggers, which return early for a 36 Questions row).
-- The REVOKE / GRANT lines of 20261017195000_security_lockdown.sql are
-- repeated, so the function's ACL is what that migration left.

CREATE OR REPLACE FUNCTION public.replace_thirty_six_question(
  p_session_id uuid,
  p_round_id uuid,
  p_locale text DEFAULT 'en'
)
RETURNS TABLE(canonical_question_id uuid, question_text text, skips_used int)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_relationship_id uuid;
  v_chapter int;
  v_skips_used int;
  v_current_question_id uuid;
  v_new_question_id uuid;
  v_question_text text;
BEGIN
  SELECT relationship_id, chapter, COALESCE(game_sessions.skips_used, 0)
  INTO v_relationship_id, v_chapter, v_skips_used
  FROM public.game_sessions
  WHERE id = p_session_id
    AND game_type = '36_questions'
    AND status IN ('invited', 'active')
    AND EXISTS (
      SELECT 1 FROM public.relationships rel
      WHERE rel.id = game_sessions.relationship_id
        AND (rel.user_a = v_user OR rel.user_b = v_user)
    )
  FOR UPDATE;

  IF v_relationship_id IS NULL THEN
    RAISE EXCEPTION 'Active 36 Questions chapter not found';
  END IF;

  IF v_skips_used >= 2 THEN
    RAISE EXCEPTION 'No skips remaining';
  END IF;

  SELECT r.canonical_question_id
  INTO v_current_question_id
  FROM public.game_session_rounds r
  WHERE r.id = p_round_id
    AND r.session_id = p_session_id
  FOR UPDATE;

  IF v_current_question_id IS NULL THEN
    RAISE EXCEPTION 'Round not found for chapter';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.thirty_six_question_answers a
    WHERE a.round_id = p_round_id AND a.user_id <> v_user AND a.is_removed IS NOT TRUE
  ) THEN
    RAISE EXCEPTION 'partner_answered' USING ERRCODE = '22023';
  END IF;

  SELECT c.id, COALESCE(t.question_text, en.question_text)
  INTO v_new_question_id, v_question_text
  FROM public.thirty_six_questions_canonical c
  LEFT JOIN public.thirty_six_questions_translations t
    ON t.canonical_id = c.id AND t.locale = p_locale
  LEFT JOIN public.thirty_six_questions_translations en
    ON en.canonical_id = c.id AND en.locale = 'en'
  WHERE c.chapter = v_chapter
    AND c.active = true
    AND c.id <> v_current_question_id
    AND COALESCE(t.question_text, en.question_text) IS NOT NULL
    AND (v_chapter <> 3 OR COALESCE(t.is_reviewed, en.is_reviewed, false) = true)
    AND NOT EXISTS (
      SELECT 1 FROM public.game_session_rounds used
      WHERE used.session_id = p_session_id
        AND used.canonical_question_id = c.id
    )
    AND NOT EXISTS (
      SELECT 1 FROM public.thirty_six_questions_seen seen
      WHERE seen.relationship_id = v_relationship_id
        AND seen.canonical_question_id = c.id
    )
  ORDER BY c.intensity_order ASC
  LIMIT 1;

  IF v_new_question_id IS NULL THEN
    SELECT c.id, COALESCE(t.question_text, en.question_text)
    INTO v_new_question_id, v_question_text
    FROM public.thirty_six_questions_canonical c
    LEFT JOIN public.thirty_six_questions_translations t
      ON t.canonical_id = c.id AND t.locale = p_locale
    LEFT JOIN public.thirty_six_questions_translations en
      ON en.canonical_id = c.id AND en.locale = 'en'
    WHERE c.chapter = v_chapter
      AND c.active = true
      AND c.id <> v_current_question_id
      AND COALESCE(t.question_text, en.question_text) IS NOT NULL
      AND (v_chapter <> 3 OR COALESCE(t.is_reviewed, en.is_reviewed, false) = true)
      AND NOT EXISTS (
        SELECT 1 FROM public.game_session_rounds used
        WHERE used.session_id = p_session_id
          AND used.canonical_question_id = c.id
      )
    ORDER BY c.intensity_order ASC
    LIMIT 1;
  END IF;

  IF v_new_question_id IS NULL THEN
    RAISE EXCEPTION 'No replacement question available';
  END IF;

  DELETE FROM public.thirty_six_question_answers
  WHERE round_id = p_round_id AND user_id = v_user;

  UPDATE public.game_session_rounds
  SET canonical_question_id = v_new_question_id,
      question_text_snapshot = v_question_text,
      both_answered = false,
      reveal_triggered_at = NULL,
      revealed_at = NULL
  WHERE id = p_round_id
    AND session_id = p_session_id;

  UPDATE public.game_sessions
  SET skips_used = v_skips_used + 1
  WHERE id = p_session_id;

  IF EXISTS (
    SELECT 1 FROM public.thirty_six_question_answers a
    WHERE a.round_id = p_round_id AND a.user_id <> v_user AND a.is_removed IS NOT TRUE
  ) THEN
    RAISE EXCEPTION 'partner_answered' USING ERRCODE = '22023';
  END IF;

  RETURN QUERY SELECT v_new_question_id, v_question_text, v_skips_used + 1;
END;
$$;

REVOKE ALL ON FUNCTION public.replace_thirty_six_question(uuid, uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.replace_thirty_six_question(uuid, uuid, text) TO authenticated;
