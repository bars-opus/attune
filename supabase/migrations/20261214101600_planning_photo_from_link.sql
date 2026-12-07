-- A photo from a link (owner 2026-12-07): a photo block (a Trips Cover, say)
-- can take a picture from a web address -- a Pinterest pin, a travel page,
-- or an image's own address -- as well as from the phone.
--
-- The planning-link-preview function finds the picture, stores a
-- re-encoded copy in the couple's folder and adds it with
-- add_planning_photo AS the user, so the photo rules stay in one place.
-- This is the check it runs first, AS the user: the block is a live photo
-- block in a plan of theirs, it has room, and the user is within the same
-- 30-a-minute limit as link previews (one shared counter).
CREATE OR REPLACE FUNCTION public.planning_photo_link_target(p_block_id uuid, p_url text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_block public.planning_blocks;
BEGIN
  SELECT * INTO v_block FROM public.planning_blocks WHERE id = p_block_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_actor(v_block.relationship_id);
  IF v_block.block_type <> 'photo' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}');
  END IF;
  IF p_url IS NULL OR char_length(p_url) > 2048 OR p_url !~* '^https?://[^[:space:]]+$' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"url"}');
  END IF;
  IF jsonb_array_length(coalesce(v_block.payload -> 'paths', '[]'::jsonb)) >= 10 THEN
    PERFORM public.planning_v2_fail('limit_reached', '{"limit":"photos_per_block"}');
  END IF;
  -- Serialize this user's count-then-insert so parallel calls can't all pass.
  PERFORM pg_advisory_xact_lock(hashtext('planning_link_preview:' || auth.uid()));
  IF (SELECT count(*) FROM public.planning_link_preview_requests
      WHERE user_id = auth.uid() AND requested_at > clock_timestamp() - interval '1 minute') >= 30 THEN
    PERFORM public.planning_v2_fail('rate_limited', '{"retry_after":60}');
  END IF;
  INSERT INTO public.planning_link_preview_requests (user_id) VALUES (auth.uid());
  RETURN jsonb_build_object('block_id', v_block.id, 'url', p_url,
    'relationship_id', v_block.relationship_id, 'entry_id', v_block.entry_id);
END;
$$;
