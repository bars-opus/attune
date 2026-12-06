-- Search the couples journal (owner 2026-12-06), as the personal journal's
-- search (20261212100100): titles, text blocks and list items (with their
-- notes), for the couple's two current partners only (planning_v2_actor:
-- an active, unarchived couple). Only what both already see is searched:
-- the secret side tables (wish claims, private idea lists, notices, private
-- likes) are never read. Templates and deleted entries, blocks and items
-- are not searched. Newest activity first, 20 a page, keyset paged.
-- Matching is a plain substring, case-insensitive, with %, _ and \ escaped
-- (as chat and journal search). Nothing searched is logged.
-- Grants in 20261214100610_planning_search_grants.sql.
BEGIN;

CREATE OR REPLACE FUNCTION public.search_planning_entries(
  p_relationship_id uuid,
  p_query text,
  p_before_at timestamptz DEFAULT NULL,
  p_before_id uuid DEFAULT NULL,
  p_limit integer DEFAULT 20)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
  v_q text := left(btrim(coalesce(p_query, '')), 100);
  v_esc text;
  v_like text;
  v_limit int := least(greatest(coalesce(p_limit, 20), 1), 50);
  v_hits jsonb;
  v_rows jsonb := '[]'::jsonb;
  v_last jsonb;
  v_more boolean;
  v_next jsonb := 'null'::jsonb;
BEGIN
  PERFORM public.planning_v2_actor(p_relationship_id);
  IF (p_before_at IS NULL) <> (p_before_id IS NULL) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"cursor"}');
  END IF;
  IF v_q = '' THEN
    RETURN jsonb_build_object('results', '[]'::jsonb, 'has_more', false, 'next_cursor', 'null'::jsonb);
  END IF;
  v_esc := replace(replace(replace(v_q, '\', '\\'), '%', '\%'), '_', '\_');
  v_like := '%' || v_esc || '%';

  -- One pass, one more than a page, newest first.
  SELECT coalesce(jsonb_agg(to_jsonb(h) ORDER BY h.last_activity_at DESC, h.id DESC), '[]'::jsonb)
    INTO v_hits
    FROM (
    SELECT e.id, e.last_activity_at,
           jsonb_build_object('id', c.id, 'name', c.name, 'icon', c.icon, 'color', c.color) AS category,
           -- The excerpt: the first matching block or item, in page order;
           -- a title-only match shows the page's first words instead.
           coalesce(
             (SELECT t.body FROM (
                SELECT b.sort_key AS k1, ''::text AS k2, b.plain_text AS body
                  FROM public.planning_blocks b
                 WHERE b.entry_id = e.id AND b.deleted_at IS NULL
                   AND b.plain_text ILIKE v_like ESCAPE '\'
                UNION ALL
                SELECT b.sort_key, i.sort_key, i.text || coalesce(' — ' || nullif(btrim(i.notes), ''), '')
                  FROM public.planning_block_items i
                  JOIN public.planning_blocks b ON b.id = i.block_id AND b.deleted_at IS NULL
                 WHERE b.entry_id = e.id AND i.deleted_at IS NULL
                   AND (i.text ILIKE v_like ESCAPE '\' OR coalesce(i.notes, '') ILIKE v_like ESCAPE '\')
              ) t ORDER BY t.k1, t.k2 LIMIT 1),
             (SELECT b.plain_text FROM public.planning_blocks b
               WHERE b.entry_id = e.id AND b.deleted_at IS NULL
                 AND nullif(btrim(coalesce(b.plain_text, '')), '') IS NOT NULL
               ORDER BY b.sort_key, b.id LIMIT 1),
             '') AS body
      FROM public.planning_entries e
      JOIN public.planning_categories c ON c.id = e.category_id AND c.deleted_at IS NULL
     WHERE e.relationship_id = p_relationship_id
       AND NOT e.is_template AND e.deleted_at IS NULL
       AND (p_before_at IS NULL OR (e.last_activity_at, e.id) < (p_before_at, p_before_id))
       AND (coalesce(e.title, '') ILIKE v_like ESCAPE '\'
         OR EXISTS (SELECT 1 FROM public.planning_blocks b
                     WHERE b.entry_id = e.id AND b.deleted_at IS NULL
                       AND b.plain_text ILIKE v_like ESCAPE '\')
         OR EXISTS (SELECT 1 FROM public.planning_block_items i
                      JOIN public.planning_blocks b ON b.id = i.block_id AND b.deleted_at IS NULL
                     WHERE b.entry_id = e.id AND i.deleted_at IS NULL
                       AND (i.text ILIKE v_like ESCAPE '\' OR coalesce(i.notes, '') ILIKE v_like ESCAPE '\')))
     ORDER BY e.last_activity_at DESC, e.id DESC
     LIMIT v_limit + 1
    ) h;

  v_more := jsonb_array_length(v_hits) > v_limit;
  FOR i IN 0 .. least(jsonb_array_length(v_hits), v_limit) - 1 LOOP
    v_last := v_hits->i;
    v_rows := v_rows || jsonb_build_array(
      public.planning_v2_entry_summary((v_last->>'id')::uuid)
      || jsonb_build_object(
           'category', v_last->'category',
           'excerpt', public.journal_search_excerpt(v_last->>'body', v_q)));
  END LOOP;
  IF v_more THEN
    v_next := jsonb_build_object('at', v_last->'last_activity_at', 'id', v_last->'id');
  END IF;

  RETURN jsonb_build_object('results', v_rows, 'has_more', v_more, 'next_cursor', v_next);
END $function$;

COMMIT;
