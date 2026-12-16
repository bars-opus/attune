-- Truth or Dare's card sits with whoever acted last, like every game's.
--
-- 20260932190000 moved the card to active_partner_id: the player whose
-- turn the new round is. That is the opposite of the rule the card
-- machinery keeps everywhere else (20260932180000: the card sits on the
-- side of whoever last acted), so on a player's own turn their chat showed
-- "Your turn" on their own side, as if they had sent it (owner
-- 2026-12-13). A new round naming one player as up means the other one
-- just played: the card moves to that other player.
--
-- Only for Truth or Dare. The trigger fires for every game that inserts a
-- round naming a player (Mirror's subject, a roll's roller, ...), where
-- that player is the one acting; those keep moving the card to them,
-- exactly as before.
CREATE OR REPLACE FUNCTION public.move_game_card_for_new_round()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_actor uuid;
BEGIN
  IF NEW.active_partner_id IS NULL OR NEW.session_id IS NULL THEN
    RETURN NEW;
  END IF;

  -- Truth or Dare: the member of the couple who is not up, the one who
  -- just played. Every other game: the player the round names, as before.
  SELECT CASE
           WHEN gs.game_type <> 'truth_or_dare' THEN NEW.active_partner_id
           WHEN r.user_a = NEW.active_partner_id THEN r.user_b
           WHEN r.user_b = NEW.active_partner_id THEN r.user_a
         END
    INTO v_actor
    FROM public.game_sessions gs
    JOIN public.relationships r ON r.id = gs.relationship_id
   WHERE gs.id = NEW.session_id;

  IF v_actor IS NOT NULL THEN
    PERFORM public.move_game_card(NEW.session_id, v_actor);
  END IF;

  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.move_game_card_for_new_round()
  FROM PUBLIC, anon, authenticated;

-- Cards of open games already on the wrong side (their player's own) go
-- to the player who just played, now, rather than at the next turn. No
-- trail: nothing was played; the card was only drawn on the wrong side.
UPDATE public.messages m
   SET sender_id = CASE WHEN r.user_a = lr.active_partner_id THEN r.user_b
                        ELSE r.user_a END
  FROM public.game_sessions gs
  JOIN public.relationships r ON r.id = gs.relationship_id
  JOIN LATERAL (
    SELECT gr.active_partner_id
      FROM public.game_session_rounds gr
     WHERE gr.session_id = gs.id
     ORDER BY gr.round_number DESC
     LIMIT 1
  ) lr ON true
 WHERE m.game_session_id = gs.id
   AND m.media_type = 'game'
   AND gs.game_type = 'truth_or_dare'
   AND gs.status IN ('invited', 'active')
   AND lr.active_partner_id IN (r.user_a, r.user_b)
   AND m.sender_id = lr.active_partner_id;
