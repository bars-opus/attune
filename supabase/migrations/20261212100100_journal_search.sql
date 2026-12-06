-- Personal journal: search your own entries (plan docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 2).
-- Owner-only (auth.uid()), live entries only, substring match on title and
-- text with ILIKE's own characters (\ % _) escaped, as chat search does.
-- Returns list summaries plus a short excerpt around the first match; never
-- the whole text. Paged newest first by created_at (keyset p_before).
-- A single person's journal is small: the (user_id, created_at) index
-- narrows to their rows; no trigram index at launch.

CREATE OR REPLACE FUNCTION public.journal_search_excerpt(p_content text, p_query text)
 RETURNS text
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
  v_flat text := btrim(regexp_replace(coalesce(p_content, ''), '\s+', ' ', 'g'));
  v_pos int := strpos(lower(v_flat), lower(p_query));
  v_start int;
  v_out text;
BEGIN
  IF v_pos = 0 THEN
    -- Matched in the title only: the text from its start.
    RETURN left(v_flat, 120) || CASE WHEN char_length(v_flat) > 120 THEN '…' ELSE '' END;
  END IF;
  v_start := greatest(1, v_pos - 40);
  v_out := substr(v_flat, v_start, 120);
  RETURN CASE WHEN v_start > 1 THEN '…' ELSE '' END || v_out
      || CASE WHEN v_start + 120 <= char_length(v_flat) THEN '…' ELSE '' END;
END $function$;

CREATE OR REPLACE FUNCTION public.search_journal_entries(
  p_query text, p_before timestamptz DEFAULT NULL, p_limit integer DEFAULT 20)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
  v_uid uuid := auth.uid();
  v_q text := left(btrim(coalesce(p_query, '')), 100);
  v_esc text;
  v_limit int := least(greatest(coalesce(p_limit, 20), 1), 50);
  v_rows jsonb;
BEGIN
  IF v_uid IS NULL THEN PERFORM public.journal_fail('unauthenticated'); END IF;
  IF v_q = '' THEN RETURN jsonb_build_object('results', '[]'::jsonb, 'has_more', false); END IF;
  v_esc := replace(replace(replace(v_q, '\', '\\'), '%', '\%'), '_', '\_');
  SELECT coalesce(jsonb_agg(public.journal_summary(s.x)
                            || jsonb_build_object('excerpt', public.journal_search_excerpt((s.x).content, v_q))
                            ORDER BY (s.x).created_at DESC), '[]'::jsonb)
    INTO v_rows
    FROM (SELECT e AS x FROM public.reflection_journal_entries e
           WHERE e.user_id = v_uid AND e.deleted_at IS NULL
             AND e.created_at < coalesce(p_before, 'infinity'::timestamptz)
             AND (coalesce(e.title, '') || E'\n' || e.content) ILIKE '%' || v_esc || '%' ESCAPE '\'
           ORDER BY e.created_at DESC LIMIT v_limit) s;
  RETURN jsonb_build_object('results', v_rows, 'has_more', jsonb_array_length(v_rows) = v_limit);
END $function$;
