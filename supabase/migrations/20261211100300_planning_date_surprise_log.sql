-- Round 7 Task 4 (docs/superpowers/plans/2026-12-05-planning-workspace-round7.md):
-- "Surprise us" and the log of past date nights.
-- surprise_planning_date returns one of the reader's matched ideas in the
-- category's bank at random. Its candidates are exactly the matches (both
-- people's current likes), so what it can and can't return, its empty
-- reply and its skip handling depend only on matches. It writes nothing.
-- list_planning_date_log lists the category's plans whose first dated Date
-- block ends before the reader's local today, newest first.
BEGIN;

-- The category, checked: live, the reader a member, a Date nights one.
CREATE OR REPLACE FUNCTION public.planning_v2_date_category(p_category_id uuid)
RETURNS public.planning_categories LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
DECLARE v_cat public.planning_categories;
BEGIN
  SELECT * INTO v_cat FROM public.planning_categories WHERE id = p_category_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_actor(v_cat.relationship_id);
  IF v_cat.seed_key IS DISTINCT FROM 'date_nights' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"category"}');
  END IF;
  RETURN v_cat;
END;
$$;

CREATE OR REPLACE FUNCTION public.surprise_planning_date(p_category_id uuid, p_skip uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = public AS $$
DECLARE v_cat public.planning_categories := public.planning_v2_date_category(p_category_id); v_c uuid[]; v_n int;
BEGIN
  SELECT coalesce(array_agg(i.id ORDER BY i.id), '{}') INTO v_c
    FROM public.planning_entries e
    JOIN public.planning_blocks b ON b.entry_id = e.id AND b.block_type = 'pick_list' AND b.deleted_at IS NULL
    JOIN public.planning_block_items i ON i.block_id = b.id AND i.deleted_at IS NULL
   WHERE e.category_id = v_cat.id AND e.purpose = 'date_ideas' AND e.deleted_at IS NULL
     AND (public.planning_v2_like_state(i.id) ->> 'matched')::boolean;
  -- "Another": not the one just shown, while there is another. Any other
  -- p_skip (unknown, unmatched, foreign) changes nothing and is no error.
  IF cardinality(v_c) > 1 AND p_skip = ANY (v_c) THEN v_c := array_remove(v_c, p_skip); END IF;
  v_n := cardinality(v_c);
  IF v_n = 0 THEN RETURN jsonb_build_object('idea', NULL); END IF;
  RETURN jsonb_build_object('idea', public.planning_v2_item_object(v_c[1 + floor(random() * v_n)::int]));
END;
$$;

CREATE OR REPLACE FUNCTION public.list_planning_date_log(p_category_id uuid, p_before_date date, p_before_id uuid, p_limit integer)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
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
                        AND t.plain_text ILIKE 'What we loved%' ORDER BY t.sort_key, t.id LIMIT 1))
         ORDER BY p.rn) FILTER (WHERE p.rn <= v_limit), '[]'::jsonb),
         CASE WHEN max(p.rn) > v_limit THEN
           (SELECT jsonb_build_object('date', q.date_start, 'id', q.id) FROM past q WHERE q.rn = v_limit)
         ELSE 'null'::jsonb END
    INTO v_rows, v_next
    FROM past p;
  RETURN jsonb_build_object('rows', v_rows, 'next_cursor', coalesce(v_next, 'null'::jsonb));
END;
$$;

-- get_planning_date_nights shares the category check (no behaviour change).
CREATE OR REPLACE FUNCTION public.get_planning_date_nights(p_category_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_cat public.planning_categories := public.planning_v2_date_category(p_category_id); v_bank uuid; v_blk uuid;
BEGIN
  v_bank := public.planning_v2_date_bank(v_cat.id);
  SELECT id INTO v_blk FROM public.planning_blocks
   WHERE entry_id = v_bank AND block_type = 'pick_list' AND deleted_at IS NULL
   ORDER BY sort_key, id LIMIT 1;
  RETURN jsonb_build_object(
    'ideas_entry_id', v_bank,
    'ideas_block_id', v_blk,
    -- Matches only: both people's current hearts (Round 6's like state).
    'has_matches', coalesce((
      SELECT bool_or((public.planning_v2_like_state(i.id) ->> 'matched')::boolean)
        FROM public.planning_block_items i WHERE i.block_id = v_blk AND i.deleted_at IS NULL), false));
END;
$$;

COMMIT;
