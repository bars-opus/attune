-- Grants for 20261209100300_planning_progress_history.sql.
-- Hosted has no default grants. The table is read only through the RPC.
BEGIN;
REVOKE ALL ON TABLE public.planning_progress_snapshots FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_snapshot_progress(uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_progress_snapshot_item_trg() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_progress_snapshot_block_trg() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.planning_v2_backfill_progress_snapshots() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.get_planning_progress_history(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_planning_progress_history(uuid) TO authenticated;
COMMIT;
