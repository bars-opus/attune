-- "I got it" (owner 2026-12-07): a wisher can mark their own wish as got
-- (bought it themselves), and either of you a wish still "Ours — to sort".
-- It reads as Given to both (wish_given_at) with wish_got_self = true, so
-- the app says "Got it" / "{name} got this". Nobody can then get it.
-- A secret claim on it ends: the claimer alone gets a private notice
-- (kind 'got': no need to get it); the wisher's answer is the same either
-- way, so nothing reveals the claim. A gift the partner already gave can't
-- be overridden, and only a self-got wish can be undone ("Not yet").
-- Like Given: no activity event and no plan touch; the change signal bumps
-- so the partner's screen updates.
-- Restates planning_v2_item_object (from 20261210100500, + wish_got_self)
-- and planning_v2_block_object (from 20261214100700, + a notice's kind).
-- Grants in 20261214101710_planning_wish_got_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE public.planning_block_items
  ADD COLUMN wish_got_self boolean NOT NULL DEFAULT false;
ALTER TABLE public.planning_wish_notices
  ADD COLUMN kind text NOT NULL DEFAULT 'removed' CHECK (kind IN ('removed', 'got'));

CREATE OR REPLACE FUNCTION public.planning_v2_item_object(p_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT jsonb_build_object(
    'id', i.id, 'sort_key', i.sort_key, 'text', i.text, 'section', i.section,
    'checked_at', i.checked_at, 'checked_by', i.checked_by,
    'assigned_to', i.assigned_to, 'due_date', i.due_date, 'version', i.version,
    'amount_minor', i.amount_minor, 'currency', i.currency, 'paid_by', i.paid_by,
    'split_share_minor', i.split_share_minor, 'split_pct', i.split_pct, 'cells', i.cells,
    'date_start', i.date_start, 'date_end', i.date_end, -- Round 6 (owner): who added a name to a names list is never shown.
    'created_by', CASE WHEN EXISTS (SELECT 1 FROM public.planning_blocks pb WHERE pb.id = i.block_id
                                     AND pb.block_type = 'pick_list' AND pb.payload ->> 'kind' = 'names')
                       THEN NULL ELSE i.created_by END,
    'created_at', i.created_at,
    'notes', i.notes, 'quantity', i.quantity, 'unit', i.unit,
    'important', i.important, 'subitems', i.subitems,
    'asked_by', i.asked_by, 'ask_state', i.ask_state, 'ask_note', i.ask_note,
    'cheered_by', coalesce((SELECT array_agg(c.user_id ORDER BY c.created_at)
                              FROM public.planning_item_cheers c WHERE c.item_id = i.id), '{}'::uuid[]),
    'repeat_rule', i.repeat_rule,
    'last_done', (SELECT jsonb_build_object('by', o.done_by, 'at', o.done_at, 'due_date', o.due_date,
                                       'paid_by', o.paid_by)
                    FROM public.planning_item_occurrences o WHERE o.item_id = i.id
                   ORDER BY o.done_at DESC, o.id LIMIT 1),
    'reminder', i.reminder,
    'reminder_time', to_char(i.reminder_time, 'HH24:MI'),
    'url', i.url, 'link_preview', i.link_preview,
    -- Round 5: the day a habit mark counts for (NULL on every other item).
    'counts_for', i.counts_for,
    'wish_owner', i.wish_owner, 'wish_given_at', i.wish_given_at,
    -- "I got it" (owner 2026-12-07): the wisher got it themselves.
    'wish_got_self', i.wish_got_self,
    'claimed_by_me', EXISTS (SELECT 1 FROM public.planning_wish_claims w
                             WHERE w.item_id = i.id AND w.claimer = auth.uid()))
    -- Round 6: my own heart and a match, never the partner's heart alone.
    || public.planning_v2_like_state(i.id)
  FROM public.planning_block_items i WHERE i.id = p_id;
$function$;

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
                                             'kind', n.kind,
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

CREATE OR REPLACE FUNCTION public.set_planning_wish_got(p_id uuid, p_on boolean)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  -- The wisher, or either of you while it is to sort (the edit rule).
  v_row   public.planning_block_items := public.planning_v2_lock_wish(p_id, true);
  v_claim public.planning_wish_claims;
BEGIN
  IF p_on IS NULL THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"on"}'); END IF;
  IF p_on THEN
    IF v_row.wish_given_at IS NOT NULL THEN
      IF v_row.wish_got_self THEN RETURN public.planning_v2_item_object(p_id); END IF;   -- retried
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"given"}');           -- a gift stands
    END IF;
    SELECT * INTO v_claim FROM public.planning_wish_claims WHERE item_id = p_id;
    IF FOUND THEN
      INSERT INTO public.planning_wish_notices (relationship_id, block_id, user_id, wisher, wish_text, kind)
      VALUES (v_row.relationship_id, v_row.block_id, v_claim.claimer, auth.uid(), coalesce(v_row.text, ''), 'got');
      DELETE FROM public.planning_wish_claims WHERE item_id = p_id;
    END IF;
    PERFORM set_config('planning.wish_rpc', 'on', true);
    PERFORM set_config('planning.skip_activity', 'on', true);
    UPDATE public.planning_block_items
       SET wish_given_at = now(), wish_got_self = true, version = version + 1
     WHERE id = p_id;
  ELSE
    IF v_row.wish_given_at IS NULL THEN RETURN public.planning_v2_item_object(p_id); END IF;  -- retried
    IF NOT v_row.wish_got_self THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"given"}'); END IF;
    PERFORM set_config('planning.wish_rpc', 'on', true);
    PERFORM set_config('planning.skip_activity', 'on', true);
    UPDATE public.planning_block_items
       SET wish_given_at = NULL, wish_got_self = false, version = version + 1
     WHERE id = p_id;
  END IF;
  PERFORM set_config('planning.skip_activity', 'off', true);
  PERFORM public.bump_planning_signal(v_row.relationship_id);
  RETURN public.planning_v2_item_object(p_id);
END;
$$;

COMMIT;
