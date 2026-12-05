-- Grants for 20261206100000_planning_wishlist.sql.
-- Hosted has no default grants. The three secret tables are reached only
-- through SECURITY DEFINER functions; the reads and the guard are internal.
-- Replaced functions (validate_block, item/block object, the activity
-- trigger, copy_blocks) keep their grants; restated here for hosted.
BEGIN;
REVOKE ALL ON TABLE public.planning_wish_claims FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.planning_wish_ideas FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.planning_wish_notices FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_wish_guard() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_wish_idea_object(public.planning_wish_ideas) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_item_object(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_block_object(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_validate_block(text, jsonb, date, date) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_copy_blocks(uuid, uuid, uuid, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_activity_item_trg() FROM PUBLIC, anon, authenticated;
COMMIT;
