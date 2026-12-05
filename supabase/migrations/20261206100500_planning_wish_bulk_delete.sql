-- Planning workspace Round 2, final review C1 + M7.
--
-- C1: deleting or restoring a plan, or deleting a category, bulk-updates its
-- items as the signed-in user, which the wish guard (planning_wish_guard)
-- refused for wishes. These three functions now switch on the same
-- transaction-local bypass the wish RPCs use, right before their bulk
-- update. The guard itself is unchanged: a deleted_at-only change is NOT
-- exempt, so delete/restore of a single wish through the generic item RPCs
-- stays refused.
--
-- M7: deleting a Wishlist block (directly, or with its plan or category)
-- must not quietly take a partner's private thoughts. Before the delete,
-- planning_v2_rehome_wish_secrets moves them to the couple's newest other
-- live Wishlist (same category first): each claimed, not-yet-given wish
-- becomes the claimer's Idea (from_wish) with a private notice (spec call 5;
-- no notice when the claimer did the deleting), and the claimer's ideas and
-- notices move with it. Restoring the block later brings the wish back
-- unclaimed; nothing is duplicated. With no other Wishlist, nothing moves
-- (a restore returns everything as it was); the purge tries again, through
-- the BEFORE DELETE trigger below, before the block is gone for good.
--
-- Function bodies are the live definitions (delete_planning_entry
-- 20261012200300, restore_planning_entry 20261012200600,
-- delete_planning_category 20261203400000, delete_planning_block
-- 20261012200800) plus the marked lines.
-- Grants in 20261206100510_planning_wish_bulk_delete_grants.sql.

CREATE OR REPLACE FUNCTION public.planning_v2_rehome_wish_secrets(p_rel uuid, p_blocks uuid[], p_actor uuid)
RETURNS int LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_target uuid; v_c record; v_n int := 0;
BEGIN
  IF p_blocks IS NULL OR cardinality(p_blocks) = 0 THEN RETURN 0; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.planning_wish_claims c JOIN public.planning_block_items i ON i.id = c.item_id
                 WHERE i.block_id = ANY (p_blocks))
     AND NOT EXISTS (SELECT 1 FROM public.planning_wish_ideas WHERE block_id = ANY (p_blocks))
     AND NOT EXISTS (SELECT 1 FROM public.planning_wish_notices WHERE block_id = ANY (p_blocks)) THEN
    RETURN 0;
  END IF;
  SELECT b.id INTO v_target
  FROM public.planning_blocks b
  JOIN public.planning_entries e ON e.id = b.entry_id
  JOIN public.planning_categories c ON c.id = e.category_id
  WHERE b.relationship_id = p_rel AND b.block_type = 'wishlist' AND b.deleted_at IS NULL
    AND e.deleted_at IS NULL AND NOT e.is_template AND c.deleted_at IS NULL
    AND b.id <> ALL (p_blocks)
  ORDER BY (e.category_id IN (SELECT e2.category_id FROM public.planning_blocks b2
                              JOIN public.planning_entries e2 ON e2.id = b2.entry_id
                              WHERE b2.id = ANY (p_blocks))) DESC,
           e.updated_at DESC, b.id
  LIMIT 1;
  IF v_target IS NULL THEN RETURN 0; END IF;

  FOR v_c IN
    SELECT c.item_id, c.claimer, i.text, i.url, i.amount_minor, i.notes, i.wish_owner
    FROM public.planning_wish_claims c JOIN public.planning_block_items i ON i.id = c.item_id
    WHERE i.block_id = ANY (p_blocks) AND i.deleted_at IS NULL AND i.wish_given_at IS NULL
  LOOP
    INSERT INTO public.planning_wish_ideas (id, relationship_id, block_id, author, text, url, amount_minor, notes, from_wish)
    VALUES (gen_random_uuid(), p_rel, v_target, v_c.claimer,
            left(coalesce(nullif(btrim(v_c.text), ''), 'Wish'), 500), v_c.url, v_c.amount_minor, v_c.notes, true);
    IF v_c.claimer IS DISTINCT FROM coalesce(p_actor, v_c.wish_owner) THEN
      INSERT INTO public.planning_wish_notices (relationship_id, block_id, user_id, wisher, wish_text)
      VALUES (p_rel, v_target, v_c.claimer, coalesce(p_actor, v_c.wish_owner), coalesce(v_c.text, ''));
    END IF;
    DELETE FROM public.planning_wish_claims WHERE item_id = v_c.item_id;
    v_n := v_n + 1;
  END LOOP;
  UPDATE public.planning_wish_ideas SET block_id = v_target WHERE block_id = ANY (p_blocks);
  UPDATE public.planning_wish_notices SET block_id = v_target WHERE block_id = ANY (p_blocks);
  RETURN v_n;
END $$;

-- The purge (or any hard delete) of a soft-deleted Wishlist: last chance.
CREATE OR REPLACE FUNCTION public.planning_v2_wish_block_purge()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  PERFORM public.planning_v2_rehome_wish_secrets(OLD.relationship_id, ARRAY[OLD.id], NULL);
  RETURN OLD;
END $$;

DROP TRIGGER IF EXISTS planning_wish_block_purge ON public.planning_blocks;
CREATE TRIGGER planning_wish_block_purge
  BEFORE DELETE ON public.planning_blocks
  FOR EACH ROW WHEN (OLD.block_type = 'wishlist' AND OLD.deleted_at IS NOT NULL)
  EXECUTE FUNCTION public.planning_v2_wish_block_purge();

CREATE OR REPLACE FUNCTION public.delete_planning_entry(p_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_rel uuid; v_row public.planning_entries; v_now timestamptz := now(); v_actor uuid;
BEGIN
  SELECT relationship_id INTO v_rel FROM public.planning_entries WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_actor := public.planning_v2_actor(v_rel);
  SELECT * INTO v_row FROM public.planning_entries WHERE id = p_id FOR UPDATE;
  IF v_row.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF v_row.is_template THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"template"}'); END IF;
  -- Round 2 (M7): the claimer keeps their thoughts.
  PERFORM public.planning_v2_rehome_wish_secrets(v_rel, ARRAY(
    SELECT id FROM public.planning_blocks WHERE entry_id = p_id AND block_type = 'wishlist' AND deleted_at IS NULL), v_actor);
  -- Round 2 (C1): the plan's wishes go with it.
  PERFORM set_config('planning.wish_rpc', 'on', true);
  UPDATE public.planning_block_items SET deleted_at = v_now
  WHERE deleted_at IS NULL AND block_id IN (SELECT id FROM public.planning_blocks WHERE entry_id = p_id);
  UPDATE public.planning_blocks SET deleted_at = v_now WHERE entry_id = p_id AND deleted_at IS NULL;
  UPDATE public.planning_entries SET deleted_at = v_now WHERE id = p_id;
  PERFORM public.bump_planning_signal(v_rel);
  RETURN jsonb_build_object('deleted', true);
END $$;

CREATE OR REPLACE FUNCTION public.restore_planning_entry(p_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_rel    uuid;
  v_cat_id uuid;
  v_actor  uuid;
  v_row    public.planning_entries;
BEGIN
  SELECT relationship_id, category_id INTO v_rel, v_cat_id
  FROM public.planning_entries WHERE id = p_id AND deleted_at IS NOT NULL AND NOT is_template;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_actor := public.planning_v2_actor(v_rel);
  PERFORM 1 FROM public.planning_categories WHERE id = v_cat_id FOR UPDATE;
  IF NOT EXISTS (SELECT 1 FROM public.planning_categories WHERE id = v_cat_id AND deleted_at IS NULL) THEN
    PERFORM public.planning_v2_fail('not_found');
  END IF;
  SELECT * INTO v_row FROM public.planning_entries WHERE id = p_id FOR UPDATE;
  IF v_row.deleted_at IS NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF v_row.pinned_at IS NOT NULL AND (
       SELECT count(*) FROM public.planning_entries
       WHERE category_id = v_cat_id AND NOT is_template AND deleted_at IS NULL AND pinned_at IS NOT NULL) >= 20 THEN
    UPDATE public.planning_entries SET pinned_at = NULL WHERE id = p_id;
  END IF;

  -- Round 2 (C1): the plan's wishes come back with it.
  PERFORM set_config('planning.wish_rpc', 'on', true);
  UPDATE public.planning_block_items SET deleted_at = NULL
  WHERE deleted_at = v_row.deleted_at
    AND block_id IN (SELECT id FROM public.planning_blocks WHERE entry_id = p_id);
  UPDATE public.planning_blocks SET deleted_at = NULL
  WHERE entry_id = p_id AND deleted_at = v_row.deleted_at;
  UPDATE public.planning_entries SET deleted_at = NULL WHERE id = p_id;
  PERFORM public.planning_v2_touch_entry(p_id, v_actor);
  PERFORM public.bump_planning_signal(v_rel);
  RETURN jsonb_build_object('entry', public.planning_v2_entry_object(p_id));
END $$;

CREATE OR REPLACE FUNCTION public.delete_planning_category(p_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_rel uuid; v_row public.planning_categories; v_n int; v_now timestamptz := now(); v_actor uuid;
BEGIN
  SELECT relationship_id INTO v_rel FROM public.planning_categories WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_actor := public.planning_v2_actor(v_rel);
  SELECT * INTO v_row FROM public.planning_categories WHERE id = p_id FOR UPDATE;
  IF v_row.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF v_row.seed_key IS NOT NULL AND NOT coalesce(
       (SELECT deletable FROM public.planning_starter_templates WHERE seed_key = v_row.seed_key), false) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"starter"}');
  END IF;
  IF v_row.seed_key IS NOT NULL THEN
    INSERT INTO public.planning_starter_offers (relationship_id, seed_key)
    VALUES (v_rel, v_row.seed_key) ON CONFLICT DO NOTHING;
  END IF;
  -- Lock order is category -> entry -> block -> item. Every block and item
  -- RPC locks its ENTRY first, so take the entries here before touching any
  -- block or item row; updating items/blocks first deadlocked against a
  -- partner's concurrent save (final review I1).
  PERFORM 1 FROM public.planning_entries WHERE category_id = p_id ORDER BY id FOR UPDATE;
  SELECT count(*) INTO v_n FROM public.planning_entries
  WHERE category_id = p_id AND NOT is_template AND deleted_at IS NULL;
  -- Round 2 (M7): the claimer keeps their thoughts.
  PERFORM public.planning_v2_rehome_wish_secrets(v_rel, ARRAY(
    SELECT b.id FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
    WHERE e.category_id = p_id AND b.block_type = 'wishlist' AND b.deleted_at IS NULL), v_actor);
  -- Round 2 (C1): the category's wishes go with it.
  PERFORM set_config('planning.wish_rpc', 'on', true);
  UPDATE public.planning_block_items SET deleted_at = v_now
  WHERE deleted_at IS NULL AND block_id IN (
    SELECT b.id FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
    WHERE e.category_id = p_id);
  UPDATE public.planning_blocks SET deleted_at = v_now
  WHERE deleted_at IS NULL AND entry_id IN (SELECT id FROM public.planning_entries WHERE category_id = p_id);
  UPDATE public.planning_entries SET deleted_at = v_now WHERE category_id = p_id AND deleted_at IS NULL;
  UPDATE public.planning_categories SET deleted_at = v_now WHERE id = p_id;
  PERFORM public.bump_planning_signal(v_rel);
  RETURN jsonb_build_object('deleted_entries', v_n);
END $$;

CREATE OR REPLACE FUNCTION public.delete_planning_block(p_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_entry_id uuid; v_entry public.planning_entries; v_row public.planning_blocks;
BEGIN
  SELECT entry_id INTO v_entry_id FROM public.planning_blocks WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_entry := public.planning_v2_lock_entry(v_entry_id);
  -- Round 2 (M7): the claimer keeps their thoughts.
  IF EXISTS (SELECT 1 FROM public.planning_blocks WHERE id = p_id AND block_type = 'wishlist' AND deleted_at IS NULL) THEN
    PERFORM public.planning_v2_rehome_wish_secrets(v_entry.relationship_id, ARRAY[p_id], auth.uid());
  END IF;
  UPDATE public.planning_blocks SET deleted_at = now() WHERE id = p_id AND deleted_at IS NULL RETURNING * INTO v_row;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF v_row.block_type = 'expenses' THEN
    PERFORM public.planning_v2_audit_expense(v_entry.relationship_id, v_entry_id, i.id, 'delete',
              public.planning_v2_item_object(i.id), NULL)
    FROM public.planning_block_items i WHERE i.block_id = p_id AND i.deleted_at IS NULL;
  END IF;
  PERFORM public.planning_v2_touch_entry(v_entry_id, auth.uid());
  PERFORM public.bump_planning_signal(v_entry.relationship_id);
  RETURN jsonb_build_object('deleted', true);
END $$;
