-- Grants for 20261206100100_planning_wishes_rpc.sql.
-- Client RPCs for signed-in members; helpers are internal.
BEGIN;
REVOKE ALL ON FUNCTION public.planning_v2_lock_wishlist(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_wish_fields(jsonb, text[]) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_lock_wish(uuid, boolean) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.save_planning_wish(uuid, uuid, int, jsonb, uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.set_planning_wish_owner(uuid, int, uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.delete_planning_wish(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.claim_planning_wish(uuid, boolean) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.give_planning_wish(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.save_planning_wish_idea(uuid, uuid, int, jsonb) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.delete_planning_wish_idea(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.dismiss_planning_wish_notice(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.save_planning_wish(uuid, uuid, int, jsonb, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.set_planning_wish_owner(uuid, int, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.delete_planning_wish(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.claim_planning_wish(uuid, boolean) TO authenticated;
GRANT EXECUTE ON FUNCTION public.give_planning_wish(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.save_planning_wish_idea(uuid, uuid, int, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.delete_planning_wish_idea(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.dismiss_planning_wish_notice(uuid) TO authenticated;
COMMIT;
