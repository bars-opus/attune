-- Truth or Dare, the envelope game (docs/superpowers/specs/
-- 2026-12-13-truth-or-dare-envelopes-design.md).
--
-- The owner's game: the partner who ACCEPTED plays round 1, turns
-- alternate; the turn player chooses the Truth or the Dare envelope; a
-- truth is typed and the reader moves the game on; a dare ends only when
-- the partner confirms it ("Yes, they did it"), and "Not yet" keeps it
-- open. The random type and the private swap are gone.
--
-- The server owns every rule, because the phone used to own them: it
-- inserted the round, bumped current_round, set both_answered and wrote
-- status directly, so one phone could end a dare without the partner's
-- Yes. From here, for Truth or Dare rows only:
--
--   1. the phone may INSERT an invited session of its own, and the turn
--      player's round (checked: active game, the current round, the
--      right player, truth or dare, one round a number); every other
--      client INSERT, UPDATE and DELETE of a Truth or Dare row is refused;
--   2. the moves are SECURITY DEFINER RPCs: accept, leave, the truth's
--      Next round (section 2), dare Done and the partner's confirm
--      (section 3).
--
-- Every other game's rows and paths are untouched: each guard returns
-- at once unless the row's session is truth_or_dare, and shared functions
-- replaced here keep every other branch as it was.

-- =====================================================================
-- 1. Turn order and the client write guards
-- =====================================================================

-- Round N's turn player: the member who did NOT start the game on odd
-- rounds (the acceptor plays first), the one who started it on even.
-- SECURITY INVOKER: a phone sees only its own couple's sessions.
CREATE OR REPLACE FUNCTION public.truth_or_dare_turn_player(
  p_session_id uuid,
  p_round integer
)
RETURNS uuid
LANGUAGE sql
STABLE
SET search_path = ''
AS $$
  SELECT CASE
           WHEN p_round % 2 = 1 THEN
             CASE WHEN r.user_a = s.initiator_id THEN r.user_b ELSE r.user_a END
           ELSE s.initiator_id
         END
    FROM public.game_sessions s
    JOIN public.relationships r ON r.id = s.relationship_id
   WHERE s.id = p_session_id
     AND s.game_type = 'truth_or_dare';
$$;

REVOKE ALL ON FUNCTION public.truth_or_dare_turn_player(uuid, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.truth_or_dare_turn_player(uuid, integer) TO authenticated;

-- Rounds. Runs as the caller (not SECURITY DEFINER) so current_user tells
-- a phone from the server's own functions, as This or That's guard does
-- (20260934100000).
CREATE OR REPLACE FUNCTION public.guard_truth_or_dare_round_write()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_session_id uuid := CASE WHEN TG_OP = 'DELETE' THEN OLD.session_id ELSE NEW.session_id END;
  v_session public.game_sessions%ROWTYPE;
  v_data jsonb;
  v_prompt_id uuid;
  v_custom public.custom_truth_or_dare_questions%ROWTYPE;
BEGIN
  IF current_user NOT IN ('anon', 'authenticated') OR v_session_id IS NULL THEN
    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
  END IF;

  IF TG_OP <> 'INSERT' THEN
    IF EXISTS (SELECT 1 FROM public.game_sessions s
                WHERE s.id = v_session_id AND s.game_type = 'truth_or_dare') THEN
      RAISE EXCEPTION 'TRUTH_OR_DARE:SERVER_ONLY' USING ERRCODE = 'P0001';
    END IF;
    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
  END IF;

  -- The session row first (the push lock order, 20261213100030): two
  -- taps, or both phones, queue here and the second finds the round.
  SELECT * INTO v_session
    FROM public.game_sessions s
   WHERE s.id = v_session_id
     FOR UPDATE;
  IF NOT FOUND OR v_session.game_type IS DISTINCT FROM 'truth_or_dare' THEN
    RETURN NEW;
  END IF;

  IF v_session.status IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'TRUTH_OR_DARE:NOT_ACTIVE' USING ERRCODE = 'P0001';
  END IF;
  IF NEW.round_number IS DISTINCT FROM v_session.current_round THEN
    RAISE EXCEPTION 'TRUTH_OR_DARE:WRONG_ROUND' USING ERRCODE = 'P0001';
  END IF;
  IF NEW.chosen_type IS NULL OR NEW.chosen_type NOT IN ('truth', 'dare') THEN
    RAISE EXCEPTION 'TRUTH_OR_DARE:BAD_TYPE' USING ERRCODE = 'P0001';
  END IF;
  IF NEW.active_partner_id IS DISTINCT FROM auth.uid()
     OR NEW.active_partner_id IS DISTINCT FROM
        public.truth_or_dare_turn_player(v_session_id, NEW.round_number) THEN
    RAISE EXCEPTION 'TRUTH_OR_DARE:NOT_YOUR_TURN' USING ERRCODE = 'P0001';
  END IF;
  IF EXISTS (SELECT 1 FROM public.game_session_rounds gsr
              WHERE gsr.session_id = v_session_id
                AND gsr.round_number = NEW.round_number) THEN
    RAISE EXCEPTION 'TRUTH_OR_DARE:ROUND_EXISTS' USING ERRCODE = 'P0001';
  END IF;

  -- The prompt: the partner's own shared prompt of this kind and tone
  -- (its words and use count written here, from their row), or a
  -- catalogue prompt of this kind and tone. Nothing else.
  IF NEW.is_custom THEN
    BEGIN
      v_data := NEW.custom_question_data;
      IF jsonb_typeof(v_data) = 'string' THEN
        v_data := (v_data #>> '{}')::jsonb;
      END IF;
      v_prompt_id := (v_data ->> 'id')::uuid;
    EXCEPTION WHEN OTHERS THEN
      v_prompt_id := NULL;
    END;
    SELECT q.* INTO v_custom
      FROM public.custom_truth_or_dare_questions q
      JOIN public.relationships r ON r.id = v_session.relationship_id
     WHERE q.id = v_prompt_id
       AND q.user_id IN (r.user_a, r.user_b)
       AND q.user_id IS DISTINCT FROM auth.uid()
       AND NOT q.is_private
       AND NOT q.hidden_for_review
       AND q.question_type = NEW.chosen_type
       AND q.tone = v_session.tone;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'TRUTH_OR_DARE:BAD_PROMPT' USING ERRCODE = 'P0001';
    END IF;
    NEW.question_id := NULL;
    NEW.custom_question_data := to_jsonb(v_custom);
    -- Counted with the round: a refused or failed insert counts nothing.
    PERFORM public.increment_custom_question_usage(v_custom.id);
  ELSE
    IF NOT EXISTS (SELECT 1 FROM public.game_questions gq
                    WHERE gq.id = NEW.question_id
                      AND gq.game_type = 'truth_or_dare'
                      AND gq.question_subtype = NEW.chosen_type
                      AND gq.tone = v_session.tone
                      AND gq.active) THEN
      RAISE EXCEPTION 'TRUTH_OR_DARE:BAD_PROMPT' USING ERRCODE = 'P0001';
    END IF;
    NEW.custom_question_data := NULL;
  END IF;

  -- A new round is a fresh pick: nothing answered, nothing done.
  NEW.both_answered := false;
  NEW.revealed_at := NULL;
  NEW.answer_a := NULL;
  NEW.answer_b := NULL;
  NEW.is_skip := false;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS guard_truth_or_dare_round_write ON public.game_session_rounds;
CREATE TRIGGER guard_truth_or_dare_round_write
  BEFORE INSERT OR UPDATE OR DELETE ON public.game_session_rounds
  FOR EACH ROW EXECUTE FUNCTION public.guard_truth_or_dare_round_write();

-- Sessions: a phone may only open an invite of its own.
CREATE OR REPLACE FUNCTION public.guard_truth_or_dare_session_write()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  IF current_user NOT IN ('anon', 'authenticated') THEN
    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
  END IF;

  IF TG_OP = 'INSERT' THEN
    -- An invite of the phone's own, of ten rounds, at round 1.
    IF NEW.game_type = 'truth_or_dare'
       AND (NEW.status IS DISTINCT FROM 'invited'
            OR NEW.initiator_id IS DISTINCT FROM auth.uid()
            OR NEW.total_rounds IS DISTINCT FROM 10
            OR NEW.current_round IS DISTINCT FROM 1) THEN
      RAISE EXCEPTION 'TRUTH_OR_DARE:SERVER_ONLY' USING ERRCODE = 'P0001';
    END IF;
    RETURN NEW;
  END IF;

  IF OLD.game_type = 'truth_or_dare'
     OR (TG_OP = 'UPDATE' AND NEW.game_type = 'truth_or_dare') THEN
    RAISE EXCEPTION 'TRUTH_OR_DARE:SERVER_ONLY' USING ERRCODE = 'P0001';
  END IF;
  RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
END;
$$;

DROP TRIGGER IF EXISTS guard_truth_or_dare_session_write ON public.game_sessions;
CREATE TRIGGER guard_truth_or_dare_session_write
  BEFORE INSERT OR UPDATE OR DELETE ON public.game_sessions
  FOR EACH ROW EXECUTE FUNCTION public.guard_truth_or_dare_session_write();

REVOKE ALL ON FUNCTION public.guard_truth_or_dare_round_write() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.guard_truth_or_dare_session_write() FROM PUBLIC, anon, authenticated;

-- =====================================================================
-- 2. Accept, leave, and the truth's Next round
-- =====================================================================
-- Each returns jsonb: {ok: true, ...} or {error: true, code: '...'}, as
-- submit_truth_or_dare_answer does. Each takes the session row first
-- (the push lock order, 20261213100030).

-- Moves a Truth or Dare game past its current round: the next round, or
-- the end after the last. Server use only; the caller holds the lock.
CREATE OR REPLACE FUNCTION public.truth_or_dare_move_on(p_session_id uuid)
RETURNS void
LANGUAGE sql
SECURITY DEFINER
SET search_path = ''
AS $$
  UPDATE public.game_sessions s
     SET current_round = CASE WHEN s.current_round >= s.total_rounds
                              THEN s.current_round ELSE s.current_round + 1 END,
         status = CASE WHEN s.current_round >= s.total_rounds
                       THEN 'completed' ELSE s.status END,
         completed_at = CASE WHEN s.current_round >= s.total_rounds
                             THEN now() ELSE s.completed_at END
   WHERE s.id = p_session_id
     AND s.game_type = 'truth_or_dare'
     AND s.status = 'active';
$$;

REVOKE ALL ON FUNCTION public.truth_or_dare_move_on(uuid) FROM PUBLIC, anon, authenticated;

-- The invitee joins. An intimate game needs their consent.
CREATE OR REPLACE FUNCTION public.accept_truth_or_dare_session(
  p_session_id uuid,
  p_intimate_consent boolean,
  p_fallback_tone text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session public.game_sessions%ROWTYPE;
  v_member boolean;
  v_tone text;
BEGIN
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'truth_or_dare'
     FOR UPDATE;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_FOUND');
  END IF;
  SELECT EXISTS (SELECT 1 FROM public.relationships r
                  WHERE r.id = v_session.relationship_id
                    AND v_user IN (r.user_a, r.user_b))
    INTO v_member;
  IF v_user IS NULL OR NOT v_member THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_MEMBER');
  END IF;
  IF v_session.initiator_id = v_user THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_INVITEE');
  END IF;
  IF v_session.status = 'active' THEN
    RETURN jsonb_build_object('ok', true, 'existing', true, 'session', to_jsonb(v_session));
  END IF;
  IF v_session.status IS DISTINCT FROM 'invited' THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_INVITED');
  END IF;

  -- An intimate invite the acceptor declines is played in the tone they
  -- chose instead; no other invite's tone can be changed by the acceptor.
  v_tone := v_session.tone;
  IF p_fallback_tone IS NOT NULL AND v_session.tone = 'intimate' THEN
    IF p_fallback_tone NOT IN ('connecting', 'romantic', 'playful', 'spicy', 'intimate') THEN
      RETURN jsonb_build_object('error', true, 'code', 'BAD_TONE');
    END IF;
    v_tone := p_fallback_tone;
  END IF;
  IF v_tone = 'intimate' AND p_intimate_consent IS NOT TRUE THEN
    RETURN jsonb_build_object('error', true, 'code', 'CONSENT_REQUIRED');
  END IF;

  UPDATE public.game_sessions
     SET status = 'active',
         tone = v_tone,
         current_round = 1,
         intimate_consent_b = (v_tone = 'intimate' AND p_intimate_consent IS TRUE),
         started_at = now()
   WHERE id = p_session_id
  RETURNING * INTO v_session;

  RETURN jsonb_build_object('ok', true, 'existing', false, 'session', to_jsonb(v_session));
END;
$$;

-- Either partner ends an invite or a game in play.
CREATE OR REPLACE FUNCTION public.leave_truth_or_dare_session(p_session_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session public.game_sessions%ROWTYPE;
BEGIN
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'truth_or_dare'
     FOR UPDATE;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_FOUND');
  END IF;
  IF v_user IS NULL OR NOT EXISTS (
       SELECT 1 FROM public.relationships r
        WHERE r.id = v_session.relationship_id AND v_user IN (r.user_a, r.user_b)) THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_MEMBER');
  END IF;
  IF v_session.status NOT IN ('invited', 'active') THEN
    RETURN jsonb_build_object('ok', true, 'existing', true);
  END IF;

  UPDATE public.game_sessions
     SET status = 'abandoned', abandoned_at = now()
   WHERE id = p_session_id;
  RETURN jsonb_build_object('ok', true, 'existing', false);
END;
$$;

-- The reader of an answered truth moves the game on.
CREATE OR REPLACE FUNCTION public.advance_truth_or_dare_round(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session_id uuid;
  v_session public.game_sessions%ROWTYPE;
  v_round public.game_session_rounds%ROWTYPE;
BEGIN
  SELECT session_id INTO v_session_id FROM public.game_session_rounds WHERE id = p_round_id;
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = v_session_id AND game_type = 'truth_or_dare'
     FOR UPDATE;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_FOUND');
  END IF;
  IF v_user IS NULL OR NOT EXISTS (
       SELECT 1 FROM public.relationships r
        WHERE r.id = v_session.relationship_id AND v_user IN (r.user_a, r.user_b)) THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_MEMBER');
  END IF;
  SELECT * INTO v_round FROM public.game_session_rounds WHERE id = p_round_id FOR UPDATE;

  -- Already past this round (the other tap, a retry): nothing to do.
  IF v_session.status = 'completed' OR v_session.current_round > v_round.round_number THEN
    RETURN jsonb_build_object('ok', true, 'existing', true);
  END IF;
  IF v_session.status IS DISTINCT FROM 'active'
     OR v_session.current_round IS DISTINCT FROM v_round.round_number THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_ACTIVE');
  END IF;
  IF v_round.chosen_type = 'dare' THEN
    RETURN jsonb_build_object('error', true, 'code', 'DARE_NEEDS_CONFIRM');
  END IF;
  IF v_round.both_answered IS NOT TRUE THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_DONE');
  END IF;
  IF v_round.active_partner_id = v_user THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_READER');
  END IF;

  PERFORM public.truth_or_dare_move_on(v_session.id);
  RETURN jsonb_build_object('ok', true, 'existing', false);
END;
$$;

REVOKE ALL ON FUNCTION public.accept_truth_or_dare_session(uuid, boolean, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.leave_truth_or_dare_session(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.advance_truth_or_dare_round(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.accept_truth_or_dare_session(uuid, boolean, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.leave_truth_or_dare_session(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.advance_truth_or_dare_round(uuid) TO authenticated;

-- =====================================================================
-- 3. The dare: Done, then the partner's Yes or Not yet
-- =====================================================================

ALTER TABLE public.game_session_rounds
  ADD COLUMN IF NOT EXISTS dare_done_at timestamptz,
  ADD COLUMN IF NOT EXISTS dare_confirmed_at timestamptz,
  ADD COLUMN IF NOT EXISTS dare_not_yet_at timestamptz;

-- The doer says the dare is done. The partner is told, and the card moves
-- to the doer's side (it sits with whoever acted last, 20260932180000).
CREATE OR REPLACE FUNCTION public.mark_truth_or_dare_dare_done(p_round_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session_id uuid;
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
  v_round public.game_session_rounds%ROWTYPE;
BEGIN
  SELECT session_id INTO v_session_id FROM public.game_session_rounds WHERE id = p_round_id;
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = v_session_id AND game_type = 'truth_or_dare'
     FOR UPDATE;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_FOUND');
  END IF;
  SELECT * INTO v_rel FROM public.relationships WHERE id = v_session.relationship_id;
  IF v_user IS NULL OR v_user NOT IN (v_rel.user_a, v_rel.user_b) THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_MEMBER');
  END IF;
  SELECT * INTO v_round FROM public.game_session_rounds WHERE id = p_round_id FOR UPDATE;

  IF v_round.chosen_type IS DISTINCT FROM 'dare' THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_A_DARE');
  END IF;
  IF v_round.active_partner_id IS DISTINCT FROM v_user THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_YOUR_DARE');
  END IF;
  IF v_round.both_answered OR v_round.dare_done_at IS NOT NULL THEN
    RETURN jsonb_build_object('ok', true, 'existing', true);
  END IF;
  IF v_session.status IS DISTINCT FROM 'active'
     OR v_session.current_round IS DISTINCT FROM v_round.round_number THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_ACTIVE');
  END IF;

  UPDATE public.game_session_rounds
     SET dare_done_at = now(), dare_not_yet_at = NULL
   WHERE id = p_round_id;

  PERFORM public.move_game_card(v_session.id, v_user);
  BEGIN
    PERFORM public.game_cancel_turn_push(v_session.id, v_user);
    PERFORM public.game_queue_turn_push(
      v_session.id,
      CASE WHEN v_rel.user_a = v_user THEN v_rel.user_b ELSE v_rel.user_a END,
      'turn');
  EXCEPTION WHEN OTHERS THEN
    -- A push never fails a move (20261213100030).
    RAISE WARNING 'mark_truth_or_dare_dare_done push: %', SQLERRM;
  END;
  RETURN jsonb_build_object('ok', true, 'existing', false);
END;
$$;

-- The partner confirms. Yes completes the round and moves the game on
-- (the end after the last round); Not yet reopens the dare.
CREATE OR REPLACE FUNCTION public.confirm_truth_or_dare_dare(p_round_id uuid, p_did_it boolean)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session_id uuid;
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
  v_round public.game_session_rounds%ROWTYPE;
BEGIN
  IF p_did_it IS NULL THEN
    RETURN jsonb_build_object('error', true, 'code', 'BAD_ANSWER');
  END IF;
  SELECT session_id INTO v_session_id FROM public.game_session_rounds WHERE id = p_round_id;
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = v_session_id AND game_type = 'truth_or_dare'
     FOR UPDATE;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_FOUND');
  END IF;
  SELECT * INTO v_rel FROM public.relationships WHERE id = v_session.relationship_id;
  IF v_user IS NULL OR v_user NOT IN (v_rel.user_a, v_rel.user_b) THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_MEMBER');
  END IF;
  SELECT * INTO v_round FROM public.game_session_rounds WHERE id = p_round_id FOR UPDATE;

  IF v_round.chosen_type IS DISTINCT FROM 'dare' THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_A_DARE');
  END IF;
  IF v_round.active_partner_id IS NULL OR v_round.active_partner_id = v_user THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_CONFIRMER');
  END IF;
  IF v_round.dare_confirmed_at IS NOT NULL THEN
    RETURN jsonb_build_object('ok', true, 'existing', true);
  END IF;
  IF v_session.status IS DISTINCT FROM 'active'
     OR v_session.current_round IS DISTINCT FROM v_round.round_number THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_ACTIVE');
  END IF;
  -- Only an outstanding Done can be answered: a stale Yes after Not yet
  -- (the doer has not said Done again) is refused.
  IF v_round.dare_done_at IS NULL THEN
    RETURN jsonb_build_object('error', true, 'code', 'NOT_DONE');
  END IF;

  IF p_did_it THEN
    UPDATE public.game_session_rounds
       SET dare_confirmed_at = now(),
           both_answered = true,
           revealed_at = COALESCE(revealed_at, now())
     WHERE id = p_round_id;
    PERFORM public.truth_or_dare_move_on(v_session.id);
  ELSE
    UPDATE public.game_session_rounds
       SET dare_done_at = NULL, dare_not_yet_at = now()
     WHERE id = p_round_id;
    PERFORM public.move_game_card(v_session.id, v_user);
    BEGIN
      PERFORM public.game_cancel_turn_push(v_session.id, v_user);
      PERFORM public.game_queue_turn_push(v_session.id, v_round.active_partner_id, 'turn');
    EXCEPTION WHEN OTHERS THEN
      RAISE WARNING 'confirm_truth_or_dare_dare push: %', SQLERRM;
    END;
  END IF;
  RETURN jsonb_build_object('ok', true, 'existing', false, 'did_it', p_did_it);
END;
$$;

REVOKE ALL ON FUNCTION public.mark_truth_or_dare_dare_done(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.confirm_truth_or_dare_dare(uuid, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mark_truth_or_dare_dare_done(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.confirm_truth_or_dare_dare(uuid, boolean) TO authenticated;

-- An answer can no longer end a dare. The answer function as it stood
-- (20261213100000) is kept under a new name and fronted by a check.
DO $$
BEGIN
  IF to_regprocedure('public.submit_truth_or_dare_answer__answer(uuid, text)') IS NULL THEN
    ALTER FUNCTION public.submit_truth_or_dare_answer(uuid, text)
      RENAME TO submit_truth_or_dare_answer__answer;
  END IF;
END $$;
REVOKE ALL ON FUNCTION public.submit_truth_or_dare_answer__answer(uuid, text) FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.submit_truth_or_dare_answer(p_round_id uuid, p_answer text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  -- chosen_type never changes after the insert (section 1 refuses client
  -- updates), so no lock is needed to read it.
  IF EXISTS (SELECT 1 FROM public.game_session_rounds gsr
              WHERE gsr.id = p_round_id AND gsr.chosen_type = 'dare') THEN
    RETURN jsonb_build_object('error', true, 'code', 'DARE_NEEDS_CONFIRM');
  END IF;
  RETURN public.submit_truth_or_dare_answer__answer(p_round_id, p_answer);
END;
$$;
REVOKE ALL ON FUNCTION public.submit_truth_or_dare_answer(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.submit_truth_or_dare_answer(uuid, text) TO authenticated;

-- Whose move it is, for the chat card and the landing page. Only Truth or
-- Dare in play is answered here; everything else is the function as it
-- stood (20261213100060), kept under a new name. The public, gated
-- session_game_round_state(uuid) is not touched: it calls __ungated by
-- name.
DO $$
BEGIN
  IF to_regprocedure('public.session_game_round_state__before_envelopes(uuid)') IS NULL THEN
    ALTER FUNCTION public.session_game_round_state__ungated(uuid)
      RENAME TO session_game_round_state__before_envelopes;
  END IF;
END $$;
REVOKE ALL ON FUNCTION public.session_game_round_state__before_envelopes(uuid) FROM PUBLIC, anon, authenticated;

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

  RETURN QUERY SELECT * FROM public.session_game_round_state__before_envelopes(p_session_id);
END;
$$;
REVOKE ALL ON FUNCTION public.session_game_round_state__ungated(uuid) FROM PUBLIC, anon, authenticated;

-- =====================================================================
-- 4. The general invite accept leaves Truth or Dare to its own
-- =====================================================================
-- accept_truth_or_dare_session asks for Intimate consent and sets round 1;
-- game_invite_accept (20261214100400) does neither, so it refuses these
-- games as it refuses the others with their own accept. Everything else
-- is the function as it stood, kept under a new name.
DO $$
BEGIN
  IF to_regprocedure('public.game_invite_accept__before_envelopes(uuid)') IS NULL THEN
    ALTER FUNCTION public.game_invite_accept(uuid)
      RENAME TO game_invite_accept__before_envelopes;
  END IF;
END $$;
REVOKE ALL ON FUNCTION public.game_invite_accept__before_envelopes(uuid) FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.game_invite_accept(p_session_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF EXISTS (SELECT 1 FROM public.game_sessions s
              WHERE s.id = p_session_id AND s.game_type = 'truth_or_dare') THEN
    RETURN public.game_invite_error('INVALID_INPUT');
  END IF;
  RETURN public.game_invite_accept__before_envelopes(p_session_id);
END;
$$;
REVOKE ALL ON FUNCTION public.game_invite_accept(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.game_invite_accept(uuid) TO authenticated;
