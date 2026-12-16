-- Chess: whoever accepts the invitation is White and moves first.
--
-- WHAT WAS WRONG (owner 2026-12-15). In every other game the person who
-- accepted goes first (Snakes and Ladders 4.1a, Truth or Dare). Chess made
-- the inviter White in a couple's first game, then swapped colours by the
-- last completed game, so the inviter often moved first: the chat card never
-- left the inviter's side on the first move and no "Chess" trail marked the
-- invitation.
--
-- WHAT THIS CHANGES. One block of chess_create_session (Decision 6): White
-- is the member who did not create the session, the one who will accept.
-- Colours still change hands as the couple takes turns inviting.
-- RESTATED FROM LIVE (pg_get_functiondef on attune_spec3a, last file
-- 20270113100800); nothing else moves. Its grants are unchanged by CREATE OR
-- REPLACE. Games already in play keep their colours.

CREATE OR REPLACE FUNCTION public.chess_create_session(
  p_relationship_id uuid,
  p_idempotency_key text
)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
 SET lock_timeout TO '3s'
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session uuid;
  v_key_relationship uuid;
  v_key_game_type text;
  v_recent int;
  v_user_a uuid;
  v_user_b uuid;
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

  -- Decision 6 (owner 2026-12-15): whoever accepts is White and moves
  -- first, every game, as in the other games (the invitee goes first). The
  -- caller is the inviter, so White is the other member.
  v_white := CASE WHEN v_user = v_user_a THEN v_user_b ELSE v_user_a END;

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
$$
