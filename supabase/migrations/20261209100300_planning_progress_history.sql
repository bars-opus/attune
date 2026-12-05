-- Planning workspace Round 5, Task 4
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round5.md):
-- progress over time. A snapshot (the goal's value and total, no user) is
-- taken by triggers on every contribution, tick, untick, delete, restore
-- and target change, deduped against the latest. Existing goals are
-- backfilled from their items. get_planning_progress_history returns the
-- points (numeric/checklist; at most 120, the latest per day beyond that)
-- or, for a habit, the last 12 weeks summed from its marks. No scorecards:
-- nothing here records or returns who.
BEGIN;

CREATE TABLE IF NOT EXISTS public.planning_progress_snapshots (
  id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  relationship_id uuid NOT NULL REFERENCES public.relationships (id) ON DELETE CASCADE,
  block_id        uuid NOT NULL REFERENCES public.planning_blocks (id) ON DELETE CASCADE,
  taken_at        timestamptz NOT NULL DEFAULT clock_timestamp(),
  value           bigint NOT NULL,
  total           bigint
);
CREATE INDEX IF NOT EXISTS planning_progress_snapshots_block_idx
  ON public.planning_progress_snapshots (block_id, taken_at);
ALTER TABLE public.planning_progress_snapshots ENABLE ROW LEVEL SECURITY;

-- One snapshot of a live, non-template numeric or checklist goal, when its
-- (value, total) differs from its latest. Habits are skipped (their weeks
-- come from the marks).
CREATE OR REPLACE FUNCTION public.planning_v2_snapshot_progress(p_block_id uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_b public.planning_blocks; v_c jsonb; v_value bigint; v_total bigint; v_last record;
BEGIN
  SELECT b.* INTO v_b FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
   WHERE b.id = p_block_id AND b.block_type = 'progress' AND b.deleted_at IS NULL AND NOT e.is_template;
  IF v_b.id IS NULL OR coalesce(v_b.payload ->> 'mode', 'numeric') = 'habit' THEN RETURN; END IF;
  v_c := public.planning_v2_block_computed(v_b);
  IF v_c ->> 'mode' = 'checklist' THEN
    v_value := (v_c ->> 'done')::bigint; v_total := (v_c ->> 'total')::bigint;
  ELSE
    v_value := (v_c ->> 'current')::bigint; v_total := v_b.target_minor;
  END IF;
  SELECT value, total INTO v_last FROM public.planning_progress_snapshots
   WHERE block_id = p_block_id ORDER BY taken_at DESC, id DESC LIMIT 1;
  IF FOUND AND v_last.value = v_value AND v_last.total IS NOT DISTINCT FROM v_total THEN RETURN; END IF;
  INSERT INTO public.planning_progress_snapshots (relationship_id, block_id, value, total)
  VALUES (v_b.relationship_id, v_b.id, v_value, v_total);
END;
$$;

-- An item changed: its own goal (a contribution), or every checklist goal
-- in the plan that tracks its list (a step). Cheap exit for everything else.
CREATE OR REPLACE FUNCTION public.planning_v2_progress_snapshot_item_trg()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_type text; v_entry uuid; v_b public.planning_blocks;
BEGIN
  IF TG_OP = 'UPDATE' AND NEW.amount_minor IS NOT DISTINCT FROM OLD.amount_minor
     AND NEW.deleted_at IS NOT DISTINCT FROM OLD.deleted_at
     AND NEW.checked_at IS NOT DISTINCT FROM OLD.checked_at THEN
    RETURN NULL;
  END IF;
  SELECT block_type, entry_id INTO v_type, v_entry FROM public.planning_blocks WHERE id = NEW.block_id;
  IF v_type = 'progress' THEN
    PERFORM public.planning_v2_snapshot_progress(NEW.block_id);
  ELSIF v_type = 'checklist' THEN
    FOR v_b IN SELECT * FROM public.planning_blocks
                WHERE entry_id = v_entry AND block_type = 'progress' AND deleted_at IS NULL
                  AND payload ->> 'mode' = 'checklist' LOOP
      IF public.planning_v2_progress_checklist(v_b) = NEW.block_id THEN
        PERFORM public.planning_v2_snapshot_progress(v_b.id);
      END IF;
    END LOOP;
  END IF;
  RETURN NULL;
END;
$$;
DROP TRIGGER IF EXISTS planning_progress_snapshot_item ON public.planning_block_items;
CREATE TRIGGER planning_progress_snapshot_item
  AFTER INSERT OR UPDATE OF amount_minor, deleted_at, checked_at ON public.planning_block_items
  FOR EACH ROW EXECUTE FUNCTION public.planning_v2_progress_snapshot_item_trg();

-- A goal's target or kind changed.
CREATE OR REPLACE FUNCTION public.planning_v2_progress_snapshot_block_trg()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  PERFORM public.planning_v2_snapshot_progress(NEW.id);
  RETURN NULL;
END;
$$;
DROP TRIGGER IF EXISTS planning_progress_snapshot_block ON public.planning_blocks;
CREATE TRIGGER planning_progress_snapshot_block
  AFTER UPDATE OF target_minor, payload ON public.planning_blocks
  FOR EACH ROW WHEN (NEW.block_type = 'progress')
  EXECUTE FUNCTION public.planning_v2_progress_snapshot_block_trg();

-- Every goal without snapshots gets its history from its items: the running
-- sum of contributions (numeric) or the running count of ticked steps
-- (checklist), at each item's own time, against today's total. Returns the
-- number of goals backfilled; a second run does nothing.
CREATE OR REPLACE FUNCTION public.planning_v2_backfill_progress_snapshots()
RETURNS int LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_b public.planning_blocks; v_list uuid; v_total bigint; v_n int := 0;
BEGIN
  FOR v_b IN SELECT b.* FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
              WHERE b.block_type = 'progress' AND b.deleted_at IS NULL AND NOT e.is_template AND e.deleted_at IS NULL
                AND coalesce(b.payload ->> 'mode', 'numeric') <> 'habit'
                AND NOT EXISTS (SELECT 1 FROM public.planning_progress_snapshots s WHERE s.block_id = b.id) LOOP
    IF v_b.payload ->> 'mode' = 'checklist' THEN
      v_list := public.planning_v2_progress_checklist(v_b);
      SELECT count(*) INTO v_total FROM public.planning_block_items WHERE block_id = v_list AND deleted_at IS NULL;
      INSERT INTO public.planning_progress_snapshots (relationship_id, block_id, taken_at, value, total)
      SELECT v_b.relationship_id, v_b.id, i.checked_at,
             row_number() OVER (ORDER BY i.checked_at, i.id), v_total
      FROM public.planning_block_items i
      WHERE i.block_id = v_list AND i.deleted_at IS NULL AND i.checked_at IS NOT NULL;
    ELSE
      INSERT INTO public.planning_progress_snapshots (relationship_id, block_id, taken_at, value, total)
      SELECT v_b.relationship_id, v_b.id, i.created_at,
             sum(coalesce(i.amount_minor, 0)) OVER (ORDER BY i.created_at, i.id), v_b.target_minor
      FROM public.planning_block_items i
      WHERE i.block_id = v_b.id AND i.deleted_at IS NULL;
    END IF;
    PERFORM public.planning_v2_snapshot_progress(v_b.id);   -- "now", deduped
    v_n := v_n + 1;
  END LOOP;
  RETURN v_n;
END;
$$;

DO $$
BEGIN
  RAISE NOTICE 'planning_progress_history: % goals backfilled', public.planning_v2_backfill_progress_snapshots();
END $$;

-- A goal's history for the chart. No user anywhere.
CREATE OR REPLACE FUNCTION public.get_planning_progress_history(p_block_id uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
DECLARE v_b public.planning_blocks; v_actor uuid; v_ws date;
BEGIN
  SELECT * INTO v_b FROM public.planning_blocks WHERE id = p_block_id AND deleted_at IS NULL;
  IF v_b.id IS NULL OR v_b.block_type <> 'progress' THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_actor := public.planning_v2_actor(v_b.relationship_id);
  IF v_b.payload ->> 'mode' = 'habit' THEN
    v_ws := public.planning_v2_week_start(public.planning_v2_local_today(v_actor));
    RETURN jsonb_build_object('mode', 'habit', 'per_week', v_b.target_minor,
      'weeks', (
        SELECT jsonb_agg(jsonb_build_object('week_start', w.d, 'count', coalesce((
                 SELECT sum(coalesce(i.amount_minor, 1)) FROM public.planning_block_items i
                 WHERE i.block_id = v_b.id AND i.deleted_at IS NULL
                   AND public.planning_v2_habit_day(i) BETWEEN w.d AND w.d + 6), 0)) ORDER BY w.d)
        FROM (SELECT (v_ws - 7 * g)::date AS d FROM generate_series(0, 11) g) w));
  END IF;
  RETURN jsonb_build_object(
    'mode', coalesce(v_b.payload ->> 'mode', 'numeric'),
    'started_on', (SELECT (e.created_at AT TIME ZONE 'UTC')::date FROM public.planning_entries e WHERE e.id = v_b.entry_id),
    'points', coalesce((
      WITH s AS (SELECT * FROM public.planning_progress_snapshots WHERE block_id = v_b.id),
      kept AS (
        SELECT * FROM s WHERE (SELECT count(*) FROM s) <= 120
        UNION ALL
        SELECT * FROM (SELECT DISTINCT ON ((taken_at AT TIME ZONE 'UTC')::date) *
                       FROM s WHERE (SELECT count(*) FROM s) > 120
                       ORDER BY (taken_at AT TIME ZONE 'UTC')::date, taken_at DESC, id DESC) d),
      last AS (SELECT * FROM kept ORDER BY taken_at DESC, id DESC LIMIT 120)
      SELECT jsonb_agg(jsonb_build_object('at', taken_at, 'value', value, 'total', total) ORDER BY taken_at, id)
      FROM last), '[]'::jsonb));
END;
$$;

COMMIT;
