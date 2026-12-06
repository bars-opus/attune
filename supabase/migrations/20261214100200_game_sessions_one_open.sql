-- Games inside the chat, review I-3 and M-8
-- (docs/reviews/2026-12-06-games-in-chat-review.md).
--
-- I-3. WHAT WAS WRONG. Truth or Dare, 36 Questions and the session games
-- (Mirror, Sliding Scale, Scenario) create their session with a client
-- INSERT after an unlocked "is one open?" read. Two phones pressing Start
-- in the same second made two open sessions: two cards in the chat, two
-- invitation pushes, and then every ".maybeSingle()" read of "the open
-- session" threw, so the game would not open for either partner until a
-- sweep ended one. Every server create (game_invite_create,
-- create_this_or_that_session, paint_ball_create_session,
-- snakes_create_session, word_hunt_create_session) already keeps one open
-- session per couple and game; nothing in the database enforced it.
--
-- WHAT THIS CHANGES.
--   1. Any couple that already has two or more open sessions of one game
--      keeps one: the session in play over an invitation, then the newest.
--      The others end as 'abandoned' ('invite_expired' for an invitation,
--      'inactivity' for a game in play), as the sweeps end them; the push
--      trigger cancels their pending pushes.
--   2. A partial unique index: one open ('invited' or 'active') session per
--      (relationship_id, game_type), for every game. A second insert raises
--      23505; the app catches it and opens the session that won.
--
-- M-8. WHAT WAS WRONG. The policy game_sessions_relationship_members_delete
-- let a member hard-delete a session of Truth or Dare, 36 Questions or a
-- legacy game; messages.game_session_id cascades, so the card vanished from
-- the partner's chat too. The app never deletes a session (it abandons
-- one). Account deletion, chapter deletion and the purge delete sessions
-- inside SECURITY DEFINER functions, and the edge functions use the service
-- role; neither needs the policy.
--
-- WHAT THIS CHANGES. The DELETE policy is dropped. With row security on and
-- no DELETE policy, a client DELETE matches no row.

-- 1
WITH ranked AS (
  SELECT id,
         row_number() OVER (
           PARTITION BY relationship_id, game_type
           ORDER BY (status = 'active') DESC, created_at DESC, id DESC
         ) AS rn
    FROM public.game_sessions
   WHERE status IN ('invited', 'active')
)
UPDATE public.game_sessions s
   SET status = 'abandoned',
       abandoned_at = now(),
       abandon_reason = CASE WHEN s.status = 'invited' THEN 'invite_expired'
                             ELSE 'inactivity' END,
       current_turn_user_id = NULL
  FROM ranked
 WHERE ranked.id = s.id
   AND ranked.rn > 1;

-- 2
CREATE UNIQUE INDEX IF NOT EXISTS game_sessions_one_open_per_game
  ON public.game_sessions (relationship_id, game_type)
  WHERE status IN ('invited', 'active');

-- M-8
DROP POLICY IF EXISTS game_sessions_relationship_members_delete ON public.game_sessions;
