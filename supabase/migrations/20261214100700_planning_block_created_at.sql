-- A block says when it was added (owner 2026-12-06): the countdown draws
-- the days gone since it was added against the days left. Only adds
-- 'created_at' to planning_v2_block_object (last defined in
-- 20261209100400_planning_goal_checkins.sql); everything else is as it was.
-- Grants in 20261214100710_planning_block_created_at_grants.sql.
BEGIN;

CREATE OR REPLACE FUNCTION public.planning_v2_block_object(p_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT jsonb_build_object(
    'id', b.id, 'block_type', b.block_type, 'sort_key', b.sort_key,
    'payload', b.payload, 'plain_text', b.plain_text,
    'date_start', b.date_start, 'date_end', b.date_end,
    'target_minor', b.target_minor, 'target_currency', b.target_currency,
    'version', b.version, 'updated_at', b.updated_at, 'created_at', b.created_at,
    'computed', public.planning_v2_block_computed(b),
    'items', coalesce((
      SELECT jsonb_agg(public.planning_v2_item_object(i.id) ORDER BY i.sort_key, i.id)
      FROM public.planning_block_items i WHERE i.block_id = b.id AND i.deleted_at IS NULL
        -- Round 5: a goal embeds its newest 60 contributions (it can hold 5,000).
        AND (b.block_type <> 'progress' OR i.id IN (
          SELECT n.id FROM public.planning_block_items n WHERE n.block_id = b.id AND n.deleted_at IS NULL
          ORDER BY n.created_at DESC, n.id DESC LIMIT 60))), '[]'::jsonb))
  || CASE WHEN b.block_type = 'progress' THEN jsonb_build_object('items_more', (
       SELECT count(*) > 60 FROM public.planning_block_items n WHERE n.block_id = b.id AND n.deleted_at IS NULL))
     ELSE '{}'::jsonb END
  || CASE WHEN b.block_type = 'wishlist' THEN jsonb_build_object(
       'ideas', coalesce((
         SELECT jsonb_agg(public.planning_v2_wish_idea_object(d) ORDER BY d.created_at, d.id)
         FROM public.planning_wish_ideas d WHERE d.block_id = b.id AND d.author = auth.uid()), '[]'::jsonb),
       'wish_notices', coalesce((
         SELECT jsonb_agg(jsonb_build_object('id', n.id, 'wisher', n.wisher, 'text', n.wish_text,
                                             'created_at', n.created_at) ORDER BY n.created_at, n.id)
         FROM public.planning_wish_notices n WHERE n.block_id = b.id AND n.user_id = auth.uid()), '[]'::jsonb))
     ELSE '{}'::jsonb END
  -- A shopping list: the aisles the couple moved things to (Round 3).
  || CASE WHEN b.block_type = 'checklist' AND b.payload ->> 'mode' = 'groceries' THEN jsonb_build_object(
       'aisle_memory', coalesce((
         SELECT jsonb_object_agg(g.item_key, g.aisle) FROM public.planning_grocery_aisles g
         WHERE g.entry_id = b.entry_id), '{}'::jsonb),
       -- The open "I'm at the shop" trip, or null (Task 3).
       'shop_trip', public.planning_v2_shop_trip_object(b.id))
     ELSE '{}'::jsonb END
  -- Round 5: a goal's story (the weekly check-ins, both people's, newest
  -- 52) and the reader's own check-in for this week. No counts.
  || CASE WHEN b.block_type = 'progress' THEN jsonb_build_object(
       'checkins', coalesce((
         SELECT jsonb_agg(public.planning_v2_checkin_object(k) ORDER BY k.week_start DESC, k.created_at DESC)
         FROM (SELECT * FROM public.planning_goal_checkins c WHERE c.block_id = b.id
               ORDER BY c.week_start DESC, c.created_at DESC LIMIT 52) k), '[]'::jsonb),
       'checkin_mine_this_week', (
         SELECT c.id FROM public.planning_goal_checkins c
         WHERE c.block_id = b.id AND c.user_id = auth.uid()
           AND c.week_start = public.planning_v2_week_start(public.planning_v2_local_today(auth.uid()))))
     ELSE '{}'::jsonb END
  FROM public.planning_blocks b WHERE b.id = p_id;
$function$;

COMMIT;
