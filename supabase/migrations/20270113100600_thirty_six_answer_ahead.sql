-- 36 Questions, answer ahead (owner 2026-12-13; spec
-- docs/superpowers/specs/2026-12-13-thirty-six-answer-ahead-design.md).
--
-- A player may answer ahead of the partner (the app always could; it now
-- offers "Next question"). A round revealed while the player was on a later
-- question is shown to them once, on its own screen. This records, per
-- player, which revealed rounds they have seen:
--
--   thirty_six_reveals_seen            private; no client access
--   thirty_six_play_state(session)     the viewer's own: seen round ids and
--                                      how many revealed rounds are unseen;
--                                      never any answer text
--   mark_thirty_six_reveal_seen(round) first time only: true, and the
--                                      session's state_version moves so
--                                      the chat card and the landing page
--                                      hear of it
--   thirty_six_backfill_reveals_seen() rounds already revealed count as
--                                      seen by both (run below, once)
--
-- Pushes are unchanged: game_queue_turn_push already cancels the
-- recipient's pending push before queueing one, so answering several in a
-- row sends one.

CREATE TABLE IF NOT EXISTS public.thirty_six_reveals_seen (
  round_id uuid NOT NULL
    REFERENCES public.game_session_rounds(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  seen_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (round_id, user_id)
);
ALTER TABLE public.thirty_six_reveals_seen ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.thirty_six_reveals_seen FROM PUBLIC, anon, authenticated;

-- ---------------------------------------------------------------------
-- The viewer's own state. NULL when there is no user, the chapter is
-- closed, the caller is not a member, or the session is not 36 Questions.
CREATE OR REPLACE FUNCTION public.thirty_six_play_state(
  p_session_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_seen jsonb;
  v_unseen int;
BEGIN
  IF v_user IS NULL THEN
    RETURN NULL;
  END IF;
  IF NOT EXISTS (
    SELECT 1
      FROM public.game_sessions s
      JOIN public.relationships rel ON rel.id = s.relationship_id
     WHERE s.id = p_session_id
       AND s.game_type = '36_questions'
       AND (rel.user_a = v_user OR rel.user_b = v_user)
  ) THEN
    RETURN NULL;
  END IF;
  IF NOT public.chapter_rpc_open('session', p_session_id) THEN
    RETURN NULL;
  END IF;

  SELECT COALESCE(jsonb_agg(seen.round_id ORDER BY r.round_number), '[]'::jsonb)
    INTO v_seen
    FROM public.thirty_six_reveals_seen seen
    JOIN public.game_session_rounds r ON r.id = seen.round_id
   WHERE r.session_id = p_session_id
     AND seen.user_id = v_user;

  SELECT count(*)
    INTO v_unseen
    FROM public.game_session_rounds r
   WHERE r.session_id = p_session_id
     AND r.both_answered
     AND NOT EXISTS (
       SELECT 1 FROM public.thirty_six_reveals_seen seen
        WHERE seen.round_id = r.id AND seen.user_id = v_user
     );

  RETURN jsonb_build_object(
    'seen_round_ids', v_seen,
    'unseen_reveals', v_unseen
  );
END;
$$;
REVOKE ALL ON FUNCTION public.thirty_six_play_state(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.thirty_six_play_state(uuid) TO authenticated;

-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.mark_thirty_six_reveal_seen(
  p_round_id uuid
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session_id uuid;
  v_revealed boolean;
  v_rows int;
BEGIN
  SELECT r.session_id, r.both_answered
    INTO v_session_id, v_revealed
    FROM public.game_session_rounds r
    JOIN public.game_sessions s ON s.id = r.session_id
    JOIN public.relationships rel ON rel.id = s.relationship_id
   WHERE r.id = p_round_id
     AND s.game_type = '36_questions'
     AND v_user IS NOT NULL
     AND (rel.user_a = v_user OR rel.user_b = v_user);

  IF v_session_id IS NULL
     OR NOT public.chapter_rpc_open('session', v_session_id) THEN
    RAISE EXCEPTION 'Round not found';
  END IF;

  -- The session row first: the state_version bump below is serialised
  -- with every other write to the chapter.
  PERFORM 1 FROM public.game_sessions WHERE id = v_session_id FOR UPDATE;

  SELECT r.both_answered INTO v_revealed
    FROM public.game_session_rounds r WHERE r.id = p_round_id;
  IF NOT COALESCE(v_revealed, false) THEN
    RAISE EXCEPTION 'Round is not revealed';
  END IF;

  INSERT INTO public.thirty_six_reveals_seen (round_id, user_id)
  VALUES (p_round_id, v_user)
  ON CONFLICT (round_id, user_id) DO NOTHING;
  GET DIAGNOSTICS v_rows = ROW_COUNT;

  IF v_rows > 0 THEN
    UPDATE public.game_sessions
       SET state_version = state_version + 1
     WHERE id = v_session_id;
  END IF;

  RETURN v_rows > 0;
END;
$$;
REVOKE ALL ON FUNCTION public.mark_thirty_six_reveal_seen(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mark_thirty_six_reveal_seen(uuid) TO authenticated;

-- ---------------------------------------------------------------------
-- Rounds revealed before answer ahead count as seen by both: a couple mid
-- chapter is not handed a queue of answers they have read already.
CREATE OR REPLACE FUNCTION public.thirty_six_backfill_reveals_seen()
RETURNS void
LANGUAGE sql
SECURITY DEFINER
SET search_path TO 'public'
AS $$
  INSERT INTO public.thirty_six_reveals_seen (round_id, user_id, seen_at)
  SELECT r.id, member.user_id, COALESCE(r.reveal_triggered_at, now())
    FROM public.game_session_rounds r
    JOIN public.game_sessions s ON s.id = r.session_id
    JOIN public.relationships rel ON rel.id = s.relationship_id
    CROSS JOIN LATERAL (VALUES (rel.user_a), (rel.user_b)) AS member(user_id)
   WHERE s.game_type = '36_questions'
     AND r.both_answered
     AND member.user_id IS NOT NULL
  ON CONFLICT (round_id, user_id) DO NOTHING;
$$;
REVOKE ALL ON FUNCTION public.thirty_six_backfill_reveals_seen()
  FROM PUBLIC, anon, authenticated;

SELECT public.thirty_six_backfill_reveals_seen();
