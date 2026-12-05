-- Planning workspace Round 6, Task 5
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round6.md):
-- Baby names move to the private pick list (Task 4). Starter v2 (and the
-- gallery's Baby) uses {"type":"pick_list","payload":{"title":"Names we
-- like","kind":"names"}}. Existing "Names we like" tables convert in place
-- (same block id): every typed name is kept (cut to 120, the full text in
-- the note), other cells become "Label: value" note lines, and a "We both
-- love it" tick becomes a heart from each of you, which is a match.
BEGIN;

UPDATE public.planning_starter_templates t
   SET version = 2,
       blocks = (SELECT jsonb_agg(CASE WHEN b ->> 'type' = 'table' AND b -> 'payload' ->> 'title' = 'Names we like'
                   THEN '{"type":"pick_list","payload":{"title":"Names we like","kind":"names"}}'::jsonb
                   ELSE b END ORDER BY o)
                 FROM jsonb_array_elements(t.blocks) WITH ORDINALITY x(b, o))
 WHERE t.seed_key = 'baby' AND t.version < 2;
UPDATE public.planning_gallery_templates g
   SET version = g.version + 1,
       blocks = (SELECT blocks FROM public.planning_starter_templates WHERE seed_key = 'baby')
 WHERE g.key = 'baby'
   AND g.blocks IS DISTINCT FROM (SELECT blocks FROM public.planning_starter_templates WHERE seed_key = 'baby');

CREATE OR REPLACE FUNCTION public.planning_v2_move_baby_names()
RETURNS int LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_b record; v_i public.planning_block_items; v_col jsonb; v_val jsonb; v_name text; v_full text;
  v_notes text[]; v_s text; v_love boolean; v_any boolean; n int := 0; v_digits int;
BEGIN
  PERFORM set_config('planning.skip_activity', 'on', true);
  FOR v_b IN
    SELECT b.*, e.is_template, e.currency AS plan_currency, r.user_a, r.user_b FROM public.planning_blocks b
    JOIN public.planning_entries e ON e.id = b.entry_id AND e.deleted_at IS NULL
    JOIN public.planning_categories c ON c.id = e.category_id
    JOIN public.relationships r ON r.id = b.relationship_id
    WHERE b.block_type = 'table' AND b.deleted_at IS NULL
      AND (c.seed_key = 'baby' OR c.gallery_key = 'baby')
      AND EXISTS (SELECT 1 FROM jsonb_array_elements(b.payload -> 'columns') x WHERE x ->> 'type' = 'text')
      AND (b.payload ->> 'title' = 'Names we like'
           OR EXISTS (SELECT 1 FROM jsonb_array_elements(b.payload -> 'columns') x
                      WHERE x ->> 'type' = 'check' AND lower(btrim(x ->> 'label')) = 'we both love it'))
    FOR UPDATE OF b
  LOOP
    v_digits := CASE WHEN v_b.plan_currency IN ('JPY', 'KRW', 'IDR', 'VND', 'CLP', 'ISK', 'UGX') THEN 0 ELSE 2 END;
    UPDATE public.planning_blocks
       SET block_type = 'pick_list',
           payload = jsonb_build_object('title', coalesce(nullif(btrim(v_b.payload ->> 'title'), ''), 'Names we like'),
                                        'kind', 'names'),
           version = version + 1
     WHERE id = v_b.id;
    FOR v_i IN SELECT * FROM public.planning_block_items WHERE block_id = v_b.id AND deleted_at IS NULL FOR UPDATE LOOP
      v_name := NULL; v_full := NULL; v_notes := '{}'; v_love := false; v_any := false;
      -- The name: the first non-empty text cell, in column order.
      FOR v_col IN SELECT value FROM jsonb_array_elements(v_b.payload -> 'columns') LOOP
        v_val := coalesce(v_i.cells, '{}'::jsonb) -> (v_col ->> 'key');
        IF v_name IS NULL AND v_col ->> 'type' = 'text' AND jsonb_typeof(v_val) = 'string'
           AND btrim(v_val #>> '{}') <> '' THEN
          v_full := btrim(v_val #>> '{}');
          v_name := left(v_full, 120);
          v_any := true;
          v_i.cells := v_i.cells - (v_col ->> 'key');
        END IF;
      END LOOP;
      IF v_full IS NOT NULL AND char_length(v_full) > 120 THEN v_notes := v_notes || v_full; END IF;
      FOR v_col IN SELECT value FROM jsonb_array_elements(v_b.payload -> 'columns') LOOP
        v_val := coalesce(v_i.cells, '{}'::jsonb) -> (v_col ->> 'key');
        CONTINUE WHEN v_val IS NULL OR jsonb_typeof(v_val) = 'null';
        IF v_col ->> 'type' = 'check' THEN
          IF lower(btrim(v_col ->> 'label')) = 'we both love it' THEN
            IF v_val = 'true'::jsonb THEN v_love := true; END IF;
            CONTINUE;
          END IF;
          IF v_val <> 'true'::jsonb THEN CONTINUE; END IF;
          v_s := 'Yes';
        ELSIF v_col ->> 'type' = 'money' AND jsonb_typeof(v_val) = 'number' THEN
          v_s := CASE WHEN v_digits = 0 THEN (v_val #>> '{}')::numeric::bigint::text
                      ELSE to_char((v_val #>> '{}')::numeric / 100, 'FM999999999990.00') END;
        ELSIF v_col ->> 'type' = 'person' AND public.planning_v2_is_uuid(v_val) THEN
          v_s := public.planning_v2_first_name((v_val #>> '{}')::uuid);
        ELSE
          v_s := btrim(v_val #>> '{}');
        END IF;
        CONTINUE WHEN v_s IS NULL OR v_s = '';
        v_any := true;
        v_notes := v_notes || (btrim(coalesce(v_col ->> 'label', '')) || ': ' || v_s);
      END LOOP;
      IF NOT v_any AND NOT v_love THEN
        UPDATE public.planning_block_items SET deleted_at = now(), cells = NULL WHERE id = v_i.id;
        CONTINUE;
      END IF;
      UPDATE public.planning_block_items
         SET text = coalesce(v_name, 'Name'),
             notes = nullif(left(array_to_string(v_notes, E'\n'), 2000), ''),
             cells = NULL, version = version + 1
       WHERE id = v_i.id;
      IF v_love AND NOT v_b.is_template AND v_b.user_a IS NOT NULL AND v_b.user_b IS NOT NULL THEN
        INSERT INTO public.planning_item_likes (item_id, user_id)
        VALUES (v_i.id, v_b.user_a), (v_i.id, v_b.user_b)
        ON CONFLICT (item_id, user_id) DO NOTHING;
      END IF;
    END LOOP;
    n := n + 1;
  END LOOP;
  PERFORM set_config('planning.skip_activity', 'off', true);
  IF n > 0 THEN RAISE NOTICE 'planning baby names: % tables moved to the private pick list', n; END IF;
  RETURN n;
END;
$$;

-- The data step runs in 20261210100500_planning_r6_fixes.sql (fix M4: duplicates merge).

COMMIT;
