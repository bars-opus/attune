-- Truth or Dare turns alternate from the saved rounds (owner 2026-12-13).
--
-- 20270113100100 gave the turn by the round's number: the acceptor on odd
-- rounds, the initiator on even ones. Games begun before it ran the other
-- way (the initiator on odd rounds), so in one of those the player of
-- round 2 was handed round 3 too: one partner played a truth and then a
-- dare while the other only moved the game on.
--
-- A round is now the other partner's from the round saved before it. A
-- game begun under the envelopes plays exactly as before (its rounds
-- already alternate from the acceptor); an old game keeps alternating
-- from wherever it stands. Round 1, or a round with none saved before it,
-- keeps the order.
--
-- Everything that asks whose turn it is calls this one function: the
-- round insert guard, the round state behind the chat card and the game
-- page (session_game_round_state__ungated). The app mirrors it
-- (truthOrDareTurnPlayer, lib/features/games/truth_or_dare/domain).

CREATE OR REPLACE FUNCTION public.truth_or_dare_turn_player(
  p_session_id uuid,
  p_round integer
)
RETURNS uuid
LANGUAGE sql
STABLE
SET search_path = ''
AS $$
  SELECT COALESCE(
           (SELECT CASE WHEN gr.active_partner_id = r.user_a THEN r.user_b
                        WHEN gr.active_partner_id = r.user_b THEN r.user_a
                   END
              FROM public.game_session_rounds gr
             WHERE gr.session_id = s.id
               AND gr.round_number = p_round - 1
             ORDER BY gr.created_at
             LIMIT 1),
           CASE
             WHEN p_round % 2 = 1 THEN
               CASE WHEN r.user_a = s.initiator_id THEN r.user_b ELSE r.user_a END
             ELSE s.initiator_id
           END
         )
    FROM public.game_sessions s
    JOIN public.relationships r ON r.id = s.relationship_id
   WHERE s.id = p_session_id
     AND s.game_type = 'truth_or_dare';
$$;

REVOKE ALL ON FUNCTION public.truth_or_dare_turn_player(uuid, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.truth_or_dare_turn_player(uuid, integer) TO authenticated;
