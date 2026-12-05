-- Recent keeps pinned plans on top (owner 2026-12-04: "Pinning an item
-- should move it to the top of the list and keep it there until it's
-- unpinned"). Same contract as list_planning_entries: the first page
-- (cursor null) also carries `pinned`, the couple's pinned plans newest pin
-- first; pinned plans are left out of the paged `entries`, so paging over
-- the rest is unchanged. Later pages carry `pinned: []`.
--
-- Same filters as the entries: the couple's plans, not templates, not
-- deleted, not put away (archived), in a category that is neither deleted
-- nor hidden. Each pinned item has the entries' shape, `category` included.
-- Pins are shared per plan (planning_entries.pinned_at) and capped at 20 per
-- category by pin_planning_entry; the cap of 50 here only bounds the read.
-- Signature unchanged. An older client that reads only `entries` no longer
-- sees pinned plans in Recent (they stay in their categories); a new client
-- against an older server (no `pinned` key) sorts its loaded pinned plans
-- first itself.

-- The couple's pinned plans across categories, newest pin first.
CREATE INDEX IF NOT EXISTS planning_entries_recent_pinned_idx
  ON public.planning_entries (relationship_id, pinned_at DESC, id DESC)
  WHERE NOT is_template AND deleted_at IS NULL AND pinned_at IS NOT NULL;

CREATE OR REPLACE FUNCTION public.list_planning_recent(
  p_relationship_id uuid, p_cursor_at timestamptz, p_cursor_id uuid, p_limit int
) RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_limit   int := greatest(1, least(coalesce(p_limit, 30), 100));
  v_entries jsonb;
  v_next    jsonb := 'null'::jsonb;
  v_pinned  jsonb := '[]'::jsonb;
BEGIN
  PERFORM public.planning_v2_actor(p_relationship_id);
  IF (p_cursor_at IS NULL) <> (p_cursor_id IS NULL) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"cursor"}');
  END IF;

  WITH page AS (
    SELECT e.id, e.last_activity_at, c.id AS category_id, c.name, c.icon, c.color,
           row_number() OVER (ORDER BY e.last_activity_at DESC, e.id DESC) AS rn
    FROM public.planning_entries e
    JOIN public.planning_categories c
      ON c.id = e.category_id AND c.deleted_at IS NULL AND c.hidden_at IS NULL
    WHERE e.relationship_id = p_relationship_id
      AND NOT e.is_template AND e.deleted_at IS NULL
      AND e.status <> 'archived'  -- Spec 7 (B9 (c)): put away gently
      AND e.pinned_at IS NULL     -- pinned plans come in `pinned`
      AND (p_cursor_at IS NULL OR (e.last_activity_at, e.id) < (p_cursor_at, p_cursor_id))
    ORDER BY e.last_activity_at DESC, e.id DESC
    LIMIT v_limit + 1
  )
  SELECT
    coalesce(jsonb_agg(
      public.planning_v2_entry_summary(p.id) || jsonb_build_object('category', jsonb_build_object(
        'id', p.category_id, 'name', p.name, 'icon', p.icon, 'color', p.color))
      ORDER BY p.rn) FILTER (WHERE p.rn <= v_limit), '[]'::jsonb),
    CASE WHEN max(p.rn) > v_limit THEN
      (SELECT jsonb_build_object('at', q.last_activity_at, 'id', q.id) FROM page q WHERE q.rn = v_limit)
    ELSE 'null'::jsonb END
  INTO v_entries, v_next
  FROM page p;

  IF p_cursor_at IS NULL THEN
    SELECT coalesce(jsonb_agg(
             public.planning_v2_entry_summary(p.id) || jsonb_build_object('category', jsonb_build_object(
               'id', p.category_id, 'name', p.name, 'icon', p.icon, 'color', p.color))
             ORDER BY p.pinned_at DESC, p.id DESC), '[]'::jsonb)
      INTO v_pinned
    FROM (
      SELECT e.id, e.pinned_at, c.id AS category_id, c.name, c.icon, c.color
      FROM public.planning_entries e
      JOIN public.planning_categories c
        ON c.id = e.category_id AND c.deleted_at IS NULL AND c.hidden_at IS NULL
      WHERE e.relationship_id = p_relationship_id
        AND NOT e.is_template AND e.deleted_at IS NULL
        AND e.status <> 'archived'
        AND e.pinned_at IS NOT NULL
      ORDER BY e.pinned_at DESC, e.id DESC
      LIMIT 50
    ) p;
  END IF;

  RETURN jsonb_build_object('entries', v_entries, 'pinned', v_pinned,
                            'next_cursor', coalesce(v_next, 'null'::jsonb));
END;
$$;
