-- 36 Questions: the round mark and the chapter completion answer only one of
-- the chapter's couple (Games platform phase 5, task 4; owner decision 39).
--
-- What was wrong (both from 20260625120000_thirty_six_questions_journey.sql,
-- each its one and last definition; 20261017195000_security_lockdown.sql:22-28
-- gave EXECUTE to authenticated and changed nothing else):
--   * mark_thirty_six_round_complete(uuid) (lines 374-427) never read
--     auth.uid(): any signed-in user who knew a round id could mark it, and
--     so reveal a couple's two answers before either app asked.
--   * complete_thirty_six_chapter(uuid) (lines 546-618) never read auth.uid():
--     any signed-in user who knew a session id could close a couple's
--     chapter, stamp their journey and mark its questions seen.
--
-- Each body below is the original, copied, with two changes and nothing
-- else (the pattern 20261201100010 gave replace_thirty_six_question):
--   1. One declaration added: v_user uuid := auth.uid();
--   2. The first SELECT's WHERE widened: the round (the mark) or the chapter
--      (the completion) is found only when the caller is the session's
--      relationship's user_a or user_b (an EXISTS on public.relationships).
--      An outsider, a member of another couple and a call with no user get
--      the refusal a missing row gets ('Round not found',
--      '36 Questions chapter not found'; P0001, no detail, no hint), so the
--      answer says nothing about whether the round or the chapter exists.
--
-- The diffs (trap 2), each against its last definition:
--   diff <(sed -n '374,427p' supabase/migrations/20260625120000_thirty_six_questions_journey.sql) \
--        <(sed -n '79,136p' supabase/migrations/20261201100050_thirty_six_caller_checks.sql)
--     7a8
--     >   v_user uuid := auth.uid();
--     19c20,23
--     <   WHERE r.id = p_round_id;
--     ---
--     >   WHERE r.id = p_round_id
--     >     AND EXISTS (SELECT 1 FROM public.relationships rel
--     >                  WHERE rel.id = s.relationship_id
--     >                    AND (rel.user_a = v_user OR rel.user_b = v_user));
--   diff <(sed -n '546,618p' supabase/migrations/20260625120000_thirty_six_questions_journey.sql) \
--        <(sed -n '138,214p' supabase/migrations/20261201100050_thirty_six_caller_checks.sql)
--     7a8
--     >   v_user uuid := auth.uid();
--     19a21,23
--     >     AND EXISTS (SELECT 1 FROM public.relationships rel
--     >                  WHERE rel.id = s.relationship_id
--     >                    AND (rel.user_a = v_user OR rel.user_b = v_user))
-- The rest of each body is identical, line for line.
--
-- Unchanged: the signatures and return shapes (no overload: the argument
-- lists are the same, so CREATE OR REPLACE replaces each in place and keeps
-- its owner and ACL), SECURITY DEFINER, SET search_path = public, every
-- existing refusal ('Chapter is not complete' included), and every write.
-- Neither function is wrapped (the __ungated wrappers of
-- 20261018110200_chapter_reads.sql do not include them).
--
-- Locks: the member check is a plain read of public.relationships in a
-- sub-SELECT and takes no row lock. The mark still takes no lock on the
-- session (it reads it, then updates the round alone, as before). The
-- completion's FOR UPDATE is still its first statement and still locks the
-- session row alone: FOR UPDATE locks the rows of the FROM list's tables, and
-- an EXISTS sub-SELECT in WHERE is not among them. Lock order is unchanged in
-- both.
--
-- Side effects: unchanged. The mark's UPDATE of game_session_rounds fires
-- what it fired before (aa_game_write_guard, game_push_lock_on_round_answer
-- -- Truth or Dare only --, guard_this_or_that_round_write and
-- bump_this_or_that_session_version -- This or That only --,
-- game_push_on_round_complete -- Truth or Dare and This or That only --,
-- queue_truth_answer_safety -- truths only --, resurface_game_message_for_round
-- -- no answer slot moved, so no card move); the completion's UPDATE of
-- game_sessions still fires game_push_on_session_change (one 'ended' push for
-- the partner), resurface_game_message, aa_game_write_guard and
-- guard_this_or_that_session_write; it still stamps the journey and writes
-- thirty_six_questions_seen, which have no triggers.
--
-- The REVOKE / GRANT lines of 20261017195000_security_lockdown.sql:22-23 and
-- :27-28 are repeated, so each ACL is what that migration left.
--
-- Pinned by supabase/tests/thirty_six_caller_contracts.sql.

CREATE OR REPLACE FUNCTION public.mark_thirty_six_round_complete(p_round_id uuid)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session_id uuid;
  v_relationship_id uuid;
  v_user_a uuid;
  v_user_b uuid;
  v_user_a_answered boolean;
  v_user_b_answered boolean;
BEGIN
  SELECT r.session_id, s.relationship_id
  INTO v_session_id, v_relationship_id
  FROM public.game_session_rounds r
  JOIN public.game_sessions s ON s.id = r.session_id
  WHERE r.id = p_round_id
    AND EXISTS (SELECT 1 FROM public.relationships rel
                 WHERE rel.id = s.relationship_id
                   AND (rel.user_a = v_user OR rel.user_b = v_user));

  IF v_session_id IS NULL THEN
    RAISE EXCEPTION 'Round not found';
  END IF;

  SELECT rel.user_a, rel.user_b
  INTO v_user_a, v_user_b
  FROM public.relationships rel
  WHERE rel.id = v_relationship_id;

  SELECT EXISTS (
    SELECT 1 FROM public.thirty_six_question_answers
    WHERE round_id = p_round_id
      AND user_id = v_user_a
      AND is_removed = false
  ) INTO v_user_a_answered;

  SELECT EXISTS (
    SELECT 1 FROM public.thirty_six_question_answers
    WHERE round_id = p_round_id
      AND user_id = v_user_b
      AND is_removed = false
  ) INTO v_user_b_answered;

  IF v_user_a_answered AND v_user_b_answered THEN
    UPDATE public.game_session_rounds
    SET both_answered = true,
        reveal_triggered_at = COALESCE(reveal_triggered_at, now())
    WHERE id = p_round_id;
    RETURN true;
  END IF;

  RETURN false;
END;
$$;

CREATE OR REPLACE FUNCTION public.complete_thirty_six_chapter(p_session_id uuid)
RETURNS TABLE(journey_id uuid, chapter int, journey_completed boolean)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_journey_id uuid;
  v_relationship_id uuid;
  v_chapter int;
  v_total_rounds int;
  v_completed_rounds int;
  v_all_completed boolean;
BEGIN
  SELECT s.journey_id, s.relationship_id, s.chapter, s.total_rounds
  INTO v_journey_id, v_relationship_id, v_chapter, v_total_rounds
  FROM public.game_sessions s
  WHERE s.id = p_session_id
    AND s.game_type = '36_questions'
    AND EXISTS (SELECT 1 FROM public.relationships rel
                 WHERE rel.id = s.relationship_id
                   AND (rel.user_a = v_user OR rel.user_b = v_user))
  FOR UPDATE;

  IF v_journey_id IS NULL OR v_chapter IS NULL THEN
    RAISE EXCEPTION '36 Questions chapter not found';
  END IF;

  SELECT COUNT(*)
  INTO v_completed_rounds
  FROM public.game_session_rounds
  WHERE session_id = p_session_id
    AND both_answered = true;

  IF v_completed_rounds < COALESCE(v_total_rounds, 12) THEN
    RAISE EXCEPTION 'Chapter is not complete';
  END IF;

  UPDATE public.game_sessions
  SET status = 'completed',
      current_round = total_rounds,
      completed_at = COALESCE(completed_at, now())
  WHERE id = p_session_id;

  UPDATE public.thirty_six_question_journeys
  SET chapter_1_completed_at = CASE WHEN v_chapter = 1 THEN COALESCE(chapter_1_completed_at, now()) ELSE chapter_1_completed_at END,
      chapter_2_completed_at = CASE WHEN v_chapter = 2 THEN COALESCE(chapter_2_completed_at, now()) ELSE chapter_2_completed_at END,
      chapter_3_completed_at = CASE WHEN v_chapter = 3 THEN COALESCE(chapter_3_completed_at, now()) ELSE chapter_3_completed_at END,
      updated_at = now()
  WHERE id = v_journey_id;

  INSERT INTO public.thirty_six_questions_seen (relationship_id, canonical_question_id)
  SELECT v_relationship_id, canonical_question_id
  FROM public.game_session_rounds
  WHERE session_id = p_session_id
    AND canonical_question_id IS NOT NULL
  ON CONFLICT (relationship_id, canonical_question_id)
  DO UPDATE SET seen_at = EXCLUDED.seen_at;

  SELECT chapter_1_completed_at IS NOT NULL
     AND chapter_2_completed_at IS NOT NULL
     AND chapter_3_completed_at IS NOT NULL
  INTO v_all_completed
  FROM public.thirty_six_question_journeys
  WHERE id = v_journey_id;

  IF v_all_completed THEN
    UPDATE public.thirty_six_question_journeys
    SET status = 'completed',
        updated_at = now()
    WHERE id = v_journey_id;
  END IF;

  RETURN QUERY SELECT v_journey_id, v_chapter, v_all_completed;
END;
$$;

REVOKE ALL ON FUNCTION public.mark_thirty_six_round_complete(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.complete_thirty_six_chapter(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mark_thirty_six_round_complete(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.complete_thirty_six_chapter(uuid) TO authenticated;
