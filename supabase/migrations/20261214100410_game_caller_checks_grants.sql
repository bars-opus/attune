-- Grants for 20261214100400_game_caller_checks.sql (restated as live).
REVOKE ALL ON FUNCTION public.edit_message(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.edit_message(uuid, text) TO authenticated;
REVOKE ALL ON FUNCTION public.delete_message(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_message(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.game_invite_accept(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.game_invite_accept(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.mark_thirty_six_questions_seen(uuid, uuid[]) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mark_thirty_six_questions_seen(uuid, uuid[]) TO authenticated;
