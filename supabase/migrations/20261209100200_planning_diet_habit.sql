-- Planning workspace Round 5, Task 3
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round5.md):
-- Diet's "Cook at home" becomes a 5-a-week habit, so it finally resets each
-- week. The Diet starter moves to version 2 (unedited templates re-seed on
-- the next home read). Existing "Cook at home" blocks (exact title, a count,
-- in a Diet category; plans and edited templates) become habits; their
-- contributions are untouched and keep counting in the week they were
-- added (planning_v2_habit_day). Renamed or money blocks are left alone.
BEGIN;

-- Only the progress element changes; the rest of the starter is kept as is.
UPDATE public.planning_starter_templates t
   SET version = 2,
       blocks = (SELECT jsonb_agg(CASE WHEN b.value ->> 'type' = 'progress'
                                       THEN '{"type":"progress","payload":{"title":"Cook at home","mode":"habit"},"target_minor":5}'::jsonb
                                       ELSE b.value END ORDER BY b.ord)
                 FROM jsonb_array_elements(t.blocks) WITH ORDINALITY b(value, ord))
 WHERE t.seed_key = 'diet' AND t.version < 2;

-- Moves every remaining "Cook at home" count in a Diet category to a habit;
-- returns how many it moved (0 on a second run).
CREATE OR REPLACE FUNCTION public.planning_v2_move_cook_at_home()
RETURNS int LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_n int;
BEGIN
  PERFORM set_config('planning.skip_activity', 'on', true);
  UPDATE public.planning_blocks b
     SET payload = (b.payload - 'unit') || '{"mode":"habit"}'::jsonb,
         target_minor = least(greatest(coalesce(b.target_minor, 5), 1), 7),
         version = b.version + 1
    FROM public.planning_entries e
    JOIN public.planning_categories c ON c.id = e.category_id
   WHERE b.entry_id = e.id AND b.block_type = 'progress' AND b.deleted_at IS NULL
     AND b.payload ->> 'mode' = 'numeric' AND coalesce(b.payload ->> 'unit', 'count') = 'count'
     AND b.payload ->> 'title' = 'Cook at home'
     AND (c.seed_key = 'diet' OR c.gallery_key = 'diet');
  GET DIAGNOSTICS v_n = ROW_COUNT;
  PERFORM set_config('planning.skip_activity', '', true);
  RETURN v_n;
END;
$$;

DO $$
BEGIN
  RAISE NOTICE 'planning_diet_habit: % Cook at home blocks moved to a habit', public.planning_v2_move_cook_at_home();
END $$;

COMMIT;
