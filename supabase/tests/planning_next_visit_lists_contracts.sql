-- Next visit's lists start filled (20261214103200, owner 2026-12-08). Run
-- on attune_spec3a.
BEGIN;
DO $$
DECLARE v text;
BEGIN
  SELECT string_agg((b -> 'payload' ->> 'title') || ':' || coalesce(jsonb_array_length(b -> 'items'), 0), ',' ORDER BY o)
    INTO v
  FROM public.planning_starter_templates t, jsonb_array_elements(t.blocks) WITH ORDINALITY x(b, o)
  WHERE t.seed_key = 'next_visit' AND b ->> 'type' = 'checklist';
  IF v IS DISTINCT FROM 'Things to do together:7,Packing:9' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: next visit lists (got %)', v;
  END IF;
  IF (SELECT version FROM public.planning_starter_templates WHERE seed_key = 'next_visit') <> 2 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: next visit v2';
  END IF;
  IF (SELECT blocks FROM public.planning_starter_templates WHERE seed_key = 'next_visit')
     IS DISTINCT FROM (SELECT blocks FROM public.planning_gallery_templates WHERE key = 'next_visit') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: gallery next visit = starter';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.planning_starter_templates t, jsonb_array_elements(t.blocks) b,
                 jsonb_array_elements(b -> 'items') i
                 WHERE t.seed_key = 'next_visit' AND b -> 'payload' ->> 'title' = 'Packing'
                   AND i ->> 'text' = 'Toiletries') THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: packing has toiletries';
  END IF;
  RAISE NOTICE 'planning_next_visit_lists_contracts: PASS';
END $$;
ROLLBACK;
