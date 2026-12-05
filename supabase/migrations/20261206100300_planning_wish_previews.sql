-- Planning workspace Round 2, Task 4: a wish's link preview
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round2.md).
--
-- The Link block's machinery, reused: the planning-link-preview function,
-- called with {item_id}, asks planning_wish_preview_target (as the user:
-- membership + the same 30/min limit) and writes through
-- set_planning_wish_preview (service role; same cleaning and image rule, no
-- version bump since the preview is server-owned). Wishes are shared, so the
-- picture sits in the couple's plan folder like a Link block's.
-- planning_v2_purge: a wish's preview picture counts as in use, and is queued
-- for deletion when its wish (or its block) is purged.
-- Grants in 20261206100310_planning_wish_previews_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE OR REPLACE FUNCTION public.planning_wish_preview_target(p_item_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_row public.planning_block_items; v_block public.planning_blocks;
BEGIN
  SELECT * INTO v_row FROM public.planning_block_items WHERE id = p_item_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_actor(v_row.relationship_id);
  SELECT * INTO v_block FROM public.planning_blocks WHERE id = v_row.block_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF v_block.block_type <> 'wishlist' OR v_row.url IS NULL THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"url"}');
  END IF;
  -- Serialize this user's count-then-insert so parallel calls can't all pass.
  PERFORM pg_advisory_xact_lock(hashtext('planning_link_preview:' || auth.uid()));
  IF (SELECT count(*) FROM public.planning_link_preview_requests
      WHERE user_id = auth.uid() AND requested_at > clock_timestamp() - interval '1 minute') >= 30 THEN
    PERFORM public.planning_v2_fail('rate_limited', '{"retry_after":60}');
  END IF;
  INSERT INTO public.planning_link_preview_requests (user_id) VALUES (auth.uid());
  RETURN jsonb_build_object('item_id', v_row.id, 'url', v_row.url,
    'relationship_id', v_row.relationship_id, 'entry_id', v_block.entry_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.set_planning_wish_preview(p_item_id uuid, p_url text, p_preview jsonb)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_row public.planning_block_items; v_entry uuid; v_clean jsonb; v_old text;
BEGIN
  SELECT * INTO v_row FROM public.planning_block_items WHERE id = p_item_id AND deleted_at IS NULL FOR UPDATE;
  IF NOT FOUND OR v_row.url IS DISTINCT FROM p_url THEN RETURN false; END IF;
  SELECT entry_id INTO v_entry FROM public.planning_blocks WHERE id = v_row.block_id AND block_type = 'wishlist';
  IF NOT FOUND THEN RETURN false; END IF;
  v_clean := jsonb_strip_nulls(jsonb_build_object(
    'status', CASE WHEN p_preview ->> 'status' = 'ok' THEN 'ok' ELSE 'failed' END,
    'title', left(p_preview ->> 'title', 200),
    'description', left(p_preview ->> 'description', 500),
    'host', left(p_preview ->> 'host', 255),
    'image_path', CASE WHEN (p_preview ->> 'image_path') ~ ('^' || v_row.relationship_id || '/' || v_entry || '/[A-Za-z0-9._-]{1,100}$')
                       THEN p_preview ->> 'image_path' END,
    'fetched_at', now()));
  v_old := v_row.link_preview ->> 'image_path';
  IF v_old IS NOT NULL AND v_old IS DISTINCT FROM v_clean ->> 'image_path' THEN
    PERFORM public.queue_media_deletion('planning-media', v_old);
  END IF;
  -- Server-owned: no version bump (an edit in flight must not go stale).
  UPDATE public.planning_block_items SET link_preview = v_clean WHERE id = p_item_id;
  PERFORM public.bump_planning_signal(v_row.relationship_id);
  RETURN true;
END;
$$;

CREATE OR REPLACE FUNCTION public.planning_v2_purge()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_cutoff timestamptz := now() - interval '30 days';
  v_items int := 0; v_blocks int := 0; v_entries int := 0; v_cats int := 0; v_ops int := 0;
  v_n int;
  v_i int;
BEGIN
  -- Queue photo and preview files of every block about to be purged
  -- (directly deleted, or deleted with its plan or category).
  PERFORM public.queue_media_deletion('planning-media', f)
  FROM public.planning_blocks b
  CROSS JOIN LATERAL (
    SELECT jsonb_array_elements_text(coalesce(b.payload -> 'paths', '[]'::jsonb)) AS f
    UNION ALL SELECT b.payload -> 'preview' ->> 'image_path') files
  WHERE b.deleted_at < v_cutoff AND files.f IS NOT NULL;

  -- A wish's preview picture, with its wish (or its block).
  PERFORM public.queue_media_deletion('planning-media', i.link_preview ->> 'image_path')
  FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
  WHERE (i.deleted_at < v_cutoff OR b.deleted_at < v_cutoff) AND i.link_preview ? 'image_path';

  -- Uploads nothing points at after a day: a photo whose attach failed, a
  -- preview image whose write lost a race (M4). Soft-deleted blocks still
  -- count as pointing, so an Undo never loses its file.
  PERFORM public.queue_media_deletion('planning-media', o.name)
  FROM storage.objects o
  WHERE o.bucket_id = 'planning-media' AND o.created_at < now() - interval '1 day'
    AND o.name NOT IN (
      SELECT r.name FROM (
        SELECT jsonb_array_elements_text(coalesce(payload -> 'paths', '[]'::jsonb)) AS name
        FROM public.planning_blocks WHERE block_type = 'photo'
        UNION
        SELECT payload -> 'preview' ->> 'image_path' FROM public.planning_blocks
        WHERE block_type = 'link' AND payload -> 'preview' ? 'image_path'
        UNION
        SELECT link_preview ->> 'image_path' FROM public.planning_block_items
        WHERE link_preview ? 'image_path') r
      WHERE r.name IS NOT NULL);

  FOR v_i IN 1..20 LOOP
    DELETE FROM public.planning_block_items WHERE id IN (
      SELECT id FROM public.planning_block_items WHERE deleted_at < v_cutoff LIMIT 5000);
    GET DIAGNOSTICS v_n = ROW_COUNT; v_items := v_items + v_n; EXIT WHEN v_n < 5000;
  END LOOP;
  FOR v_i IN 1..20 LOOP
    DELETE FROM public.planning_blocks WHERE id IN (
      SELECT id FROM public.planning_blocks WHERE deleted_at < v_cutoff LIMIT 5000);
    GET DIAGNOSTICS v_n = ROW_COUNT; v_blocks := v_blocks + v_n; EXIT WHEN v_n < 5000;
  END LOOP;
  FOR v_i IN 1..20 LOOP
    DELETE FROM public.planning_entries WHERE id IN (
      SELECT id FROM public.planning_entries WHERE deleted_at < v_cutoff LIMIT 5000);
    GET DIAGNOSTICS v_n = ROW_COUNT; v_entries := v_entries + v_n; EXIT WHEN v_n < 5000;
  END LOOP;
  FOR v_i IN 1..20 LOOP
    DELETE FROM public.planning_categories WHERE id IN (
      SELECT id FROM public.planning_categories WHERE deleted_at < v_cutoff LIMIT 5000);
    GET DIAGNOSTICS v_n = ROW_COUNT; v_cats := v_cats + v_n; EXIT WHEN v_n < 5000;
  END LOOP;
  DELETE FROM public.planning_link_preview_requests WHERE requested_at < now() - interval '1 day';
  DELETE FROM public.planning_link_previews WHERE fetched_at < now() - interval '7 days';

  FOR v_i IN 1..20 LOOP
    DELETE FROM public.planning_applied_ops WHERE op_id IN (
      SELECT op_id FROM public.planning_applied_ops WHERE applied_at < now() - interval '7 days' LIMIT 5000);
    GET DIAGNOSTICS v_n = ROW_COUNT; v_ops := v_ops + v_n; EXIT WHEN v_n < 5000;
  END LOOP;
  RETURN jsonb_build_object('items', v_items, 'blocks', v_blocks, 'entries', v_entries,
                            'categories', v_cats, 'ops', v_ops);
END;
$function$;

COMMIT;
