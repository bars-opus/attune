-- Date nights v2, Task 3 (docs/superpowers/plans/2026-12-07-date-nights-v2.md):
-- Past date nights rows carry the plan's first photo (photo_path).
-- Grants: 20261214102510.

CREATE OR REPLACE FUNCTION public.list_planning_date_log(p_category_id uuid, p_before_date date, p_before_id uuid, p_limit integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $fn$
DECLARE
  v_cat   public.planning_categories := public.planning_v2_date_category(p_category_id);
  v_today date := public.planning_v2_local_today(auth.uid());
  v_limit int := greatest(1, least(coalesce(p_limit, 30), 100));
  v_rows  jsonb;
  v_next  jsonb := 'null'::jsonb;
BEGIN
  IF (p_before_date IS NULL) <> (p_before_id IS NULL) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"cursor"}');
  END IF;
  WITH past AS (
    SELECT e.id, e.title, e.status, d.date_start, d.date_end,
           row_number() OVER (ORDER BY d.date_start DESC, e.id DESC) AS rn
      FROM public.planning_entries e
      CROSS JOIN LATERAL (
        SELECT b.date_start, b.date_end FROM public.planning_blocks b
         WHERE b.entry_id = e.id AND b.deleted_at IS NULL AND b.block_type = 'date' AND b.date_start IS NOT NULL
         ORDER BY b.sort_key, b.id LIMIT 1) d
     WHERE e.category_id = v_cat.id AND NOT e.is_template AND e.deleted_at IS NULL AND e.purpose IS NULL
       AND coalesce(d.date_end, d.date_start) < v_today
       AND (p_before_date IS NULL OR (d.date_start, e.id) < (p_before_date, p_before_id))
     ORDER BY d.date_start DESC, e.id DESC
     LIMIT v_limit + 1)
  SELECT coalesce(jsonb_agg(jsonb_build_object(
           'entry_id', p.id, 'title', p.title, 'status', p.status,
           'date_start', p.date_start, 'date_end', p.date_end,
           'place_name', (SELECT nullif(btrim(pl.payload ->> 'name'), '') FROM public.planning_blocks pl
                           WHERE pl.entry_id = p.id AND pl.block_type = 'place' AND pl.deleted_at IS NULL
                             AND pl.payload ? 'name' ORDER BY pl.sort_key, pl.id LIMIT 1),
           -- The template's "What we loved" text, without its heading.
           'loved', (SELECT nullif(left(btrim(regexp_replace(t.plain_text, '^[^\n]*\n?', '')), 200), '')
                       FROM public.planning_blocks t
                      WHERE t.entry_id = p.id AND t.block_type = 'text' AND t.deleted_at IS NULL
                        AND t.plain_text ILIKE 'What we loved%' ORDER BY t.sort_key, t.id LIMIT 1),
           -- Date nights v2: the first photo of the first Photos block.
           'photo_path', (SELECT ph.payload -> 'paths' ->> 0 FROM public.planning_blocks ph
                           WHERE ph.entry_id = p.id AND ph.block_type = 'photo' AND ph.deleted_at IS NULL
                             AND jsonb_typeof(ph.payload -> 'paths') = 'array'
                             AND jsonb_array_length(ph.payload -> 'paths') > 0
                           ORDER BY ph.sort_key, ph.id LIMIT 1))
         ORDER BY p.rn) FILTER (WHERE p.rn <= v_limit), '[]'::jsonb),
         CASE WHEN max(p.rn) > v_limit THEN
           (SELECT jsonb_build_object('date', q.date_start, 'id', q.id) FROM past q WHERE q.rn = v_limit)
         ELSE 'null'::jsonb END
    INTO v_rows, v_next
    FROM past p;
  RETURN jsonb_build_object('rows', v_rows, 'next_cursor', coalesce(v_next, 'null'::jsonb));
END;
$fn$;
