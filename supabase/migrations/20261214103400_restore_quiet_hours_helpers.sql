-- Restore the quiet-hours helpers (owner 2026-12-08). The hosted database
-- has no public.quiet_hours_game_live(uuid, jsonb), so
-- scheduled_notifications_quiet_guard (which calls it on every queued push)
-- fails, and with it anything that queues one: logging a moment (its
-- "added a moment" push), a reminder's Timeline copy, and more. Both
-- helpers from 20261017170000_quiet_hours.sql again, unchanged; idempotent
-- where they already exist.

CREATE OR REPLACE FUNCTION public.quiet_hours_release_at(p_at timestamptz, p_tz text)
RETURNS timestamptz LANGUAGE sql STABLE SET search_path = public AS $$
  SELECT CASE
    WHEN (p_at AT TIME ZONE p_tz)::time >= time '22:00'
      THEN (((p_at AT TIME ZONE p_tz)::date + 1) + time '08:00') AT TIME ZONE p_tz
    WHEN (p_at AT TIME ZONE p_tz)::time < time '08:00'
      THEN ((p_at AT TIME ZONE p_tz)::date + time '08:00') AT TIME ZONE p_tz
    ELSE p_at
  END
$$;
REVOKE ALL ON FUNCTION public.quiet_hours_release_at(timestamptz, text) FROM PUBLIC, anon, authenticated;

-- A push about a game session skips quiet hours only while the game is
-- live: the recipient was in the app in the last 15 minutes, or the session
-- had a move in the last 15 minutes (owner follow-up 2026-10-17). A "your
-- turn" in a game being played at 22:30 goes now; an invite to a partner who
-- may be asleep waits. Only game pushes carry a game_sessions id.
CREATE OR REPLACE FUNCTION public.quiet_hours_game_live(p_user uuid, p_meta jsonb)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT CASE
    WHEN coalesce(p_meta->>'session_id', '') !~ '^[0-9a-fA-F-]{36}$' THEN false
    ELSE EXISTS (SELECT 1 FROM public.game_sessions gs WHERE gs.id = (p_meta->>'session_id')::uuid)
     AND (EXISTS (SELECT 1 FROM public.chat_presence cp
                  WHERE cp.user_id = p_user AND cp.updated_at > now() - interval '15 minutes')
          OR EXISTS (SELECT 1 FROM public.game_session_rounds r
                     WHERE r.session_id = (p_meta->>'session_id')::uuid
                       AND greatest(r.created_at, r.answer_a_submitted_at, r.answer_b_submitted_at,
                                    r.revealed_at, r.resolved_at) > now() - interval '15 minutes'))
  END
$$;
REVOKE ALL ON FUNCTION public.quiet_hours_game_live(uuid, jsonb) FROM PUBLIC, anon, authenticated;
