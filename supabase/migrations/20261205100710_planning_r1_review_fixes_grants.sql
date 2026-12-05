-- Grants for 20261205100700_planning_r1_review_fixes (unchanged; restated).
BEGIN;
REVOKE ALL ON FUNCTION public.update_planning_block_item(uuid, int, text, text, uuid, date, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.update_planning_block_item(uuid, int, text, text, uuid, date, jsonb) TO authenticated;
REVOKE ALL ON FUNCTION public.set_planning_block_item_checked(uuid, boolean, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.set_planning_block_item_checked(uuid, boolean, uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_enqueue_reminders(timestamptz) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.planning_enqueue_reminders(timestamptz) TO service_role;
COMMIT;
