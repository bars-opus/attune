-- Planning workspace Round 2, final review M4: a template's Wishlist holds
-- no wishes (spec: "Wishes are added in each plan, not the template"; the
-- view says so and the wish RPCs refuse templates). Rows the Task 5 move
-- turned into wishes inside an edited template would otherwise be invisible
-- and copied into every new plan. This moves them, as "Ours — to sort"
-- wishes, into the couple's newest live plan of that category that has a
-- Wishlist (after its last wish); with no such plan they are soft-deleted.
-- Runs once here; idempotent.
-- Grants in 20261206100610_planning_wish_templates_grants.sql.

CREATE OR REPLACE FUNCTION public.planning_v2_move_template_wishes()
RETURNS int LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_t record; v_target uuid; v_max text; v_n int := 0; v_c int;
BEGIN
  FOR v_t IN
    SELECT b.id, b.relationship_id, e.category_id
    FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
    WHERE b.block_type = 'wishlist' AND b.deleted_at IS NULL AND e.is_template
      AND EXISTS (SELECT 1 FROM public.planning_block_items i WHERE i.block_id = b.id AND i.deleted_at IS NULL)
    ORDER BY b.id
    FOR UPDATE OF b
  LOOP
    SELECT b.id INTO v_target
    FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
    WHERE e.category_id = v_t.category_id AND NOT e.is_template AND e.deleted_at IS NULL
      AND b.block_type = 'wishlist' AND b.deleted_at IS NULL
    ORDER BY e.updated_at DESC, b.sort_key, b.id LIMIT 1;
    IF v_target IS NULL THEN
      UPDATE public.planning_block_items SET deleted_at = now()
      WHERE block_id = v_t.id AND deleted_at IS NULL;
    ELSE
      SELECT max(sort_key) INTO v_max FROM public.planning_block_items WHERE block_id = v_target AND deleted_at IS NULL;
      UPDATE public.planning_block_items
         SET block_id = v_target, sort_key = coalesce(v_max, '') || sort_key, wish_owner = NULL,
             wish_given_at = NULL, version = version + 1
       WHERE block_id = v_t.id AND deleted_at IS NULL;
    END IF;
    GET DIAGNOSTICS v_c = ROW_COUNT;
    v_n := v_n + v_c;
  END LOOP;
  RETURN v_n;
END $$;

SELECT public.planning_v2_move_template_wishes();
