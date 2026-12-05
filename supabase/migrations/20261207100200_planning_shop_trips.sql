-- Planning workspace Round 3, Task 3 (plan
-- docs/superpowers/plans/2026-12-05-planning-workspace-round3.md):
-- "I'm at the shop" and "Done shopping". One open trip per shopping list
-- (open = not ended and under 6 hours old); the partner gets at most one
-- calm push per trip and per shopper per plan per 3 hours, never while
-- muted or in a quiet state. Done can log the total as an audited expense
-- line: in Home & bills when the couple has one, else in this plan.
-- planning_v2_block_object re-created from its live definition.

CREATE TABLE IF NOT EXISTS public.planning_shop_trips (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  relationship_id  uuid NOT NULL,
  entry_id         uuid NOT NULL,
  block_id         uuid NOT NULL,
  shopper          uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  started_at       timestamptz NOT NULL DEFAULT now(),
  ended_at         timestamptz NULL,
  ended_by         uuid NULL REFERENCES auth.users(id) ON DELETE SET NULL,
  total_minor      bigint NULL CHECK (total_minor IS NULL OR total_minor >= 0),
  expense_entry_id uuid NULL,
  expense_item_id  uuid NULL,
  pushed           boolean NOT NULL DEFAULT false,
  FOREIGN KEY (block_id, relationship_id) REFERENCES public.planning_blocks(id, relationship_id) ON DELETE CASCADE
);
CREATE UNIQUE INDEX IF NOT EXISTS planning_shop_trips_one_open
  ON public.planning_shop_trips (block_id) WHERE ended_at IS NULL;
CREATE INDEX IF NOT EXISTS planning_shop_trips_entry
  ON public.planning_shop_trips (entry_id, shopper, started_at DESC);
ALTER TABLE public.planning_shop_trips ENABLE ROW LEVEL SECURITY;

-- Where Done shopping logs the total: the most recent active Home & bills
-- plan with an Expenses block, else this plan's first Expenses block, else
-- this plan (a "Shopping" block is made on Done).
CREATE OR REPLACE FUNCTION public.planning_v2_shop_expense_target(p_entry_id uuid)
RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  WITH me AS (SELECT * FROM public.planning_entries WHERE id = p_entry_id),
  hb AS (
    SELECT e.id AS entry_id, e.title,
           (SELECT x.id FROM public.planning_blocks x
             WHERE x.entry_id = e.id AND x.block_type = 'expenses' AND x.deleted_at IS NULL
             ORDER BY x.sort_key, x.id LIMIT 1) AS block_id
    FROM public.planning_entries e JOIN public.planning_categories c ON c.id = e.category_id, me
    WHERE e.relationship_id = me.relationship_id AND c.seed_key = 'home_bills' AND c.deleted_at IS NULL
      AND e.deleted_at IS NULL AND NOT e.is_template AND e.status = 'active'
      AND EXISTS (SELECT 1 FROM public.planning_blocks x
                   WHERE x.entry_id = e.id AND x.block_type = 'expenses' AND x.deleted_at IS NULL)
    ORDER BY e.last_activity_at DESC, e.id LIMIT 1)
  SELECT coalesce(
    (SELECT jsonb_build_object('entry_id', hb.entry_id, 'block_id', hb.block_id, 'title', hb.title, 'home_bills', true) FROM hb),
    (SELECT jsonb_build_object('entry_id', me.id, 'title', me.title, 'home_bills', false,
              'block_id', (SELECT x.id FROM public.planning_blocks x
                            WHERE x.entry_id = me.id AND x.block_type = 'expenses' AND x.deleted_at IS NULL
                            ORDER BY x.sort_key, x.id LIMIT 1))
     FROM me));
$$;

CREATE OR REPLACE FUNCTION public.planning_v2_shop_trip_object(p_block_id uuid)
RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT coalesce((
    SELECT jsonb_build_object('id', t.id, 'block_id', t.block_id, 'shopper', t.shopper,
                              'started_at', t.started_at,
                              'expense_target', public.planning_v2_shop_expense_target(t.entry_id))
    FROM public.planning_shop_trips t
    WHERE t.block_id = p_block_id AND t.ended_at IS NULL AND t.started_at > now() - interval '6 hours'), 'null'::jsonb);
$$;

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
    'version', b.version, 'updated_at', b.updated_at,
    'computed', public.planning_v2_block_computed(b),
    'items', coalesce((
      SELECT jsonb_agg(public.planning_v2_item_object(i.id) ORDER BY i.sort_key, i.id)
      FROM public.planning_block_items i WHERE i.block_id = b.id AND i.deleted_at IS NULL), '[]'::jsonb))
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
  FROM public.planning_blocks b WHERE b.id = p_id;
$function$;

CREATE OR REPLACE FUNCTION public.start_planning_shop_trip(p_block_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_block   public.planning_blocks := public.planning_v2_lock_block(p_block_id);
  v_actor   uuid := auth.uid();
  v_entry   public.planning_entries;
  v_partner uuid;
  v_trip    public.planning_shop_trips;
  v_title   text;
BEGIN
  SELECT * INTO v_entry FROM public.planning_entries WHERE id = v_block.entry_id;
  IF v_entry.is_template THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"template"}'); END IF;
  IF v_block.block_type <> 'checklist' OR v_block.payload ->> 'mode' IS DISTINCT FROM 'groceries' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}');
  END IF;
  -- A trip left open for 6 hours has ended.
  UPDATE public.planning_shop_trips SET ended_at = started_at + interval '6 hours'
   WHERE block_id = p_block_id AND ended_at IS NULL AND started_at <= now() - interval '6 hours';
  -- Already open (either of you): join it, no second push.
  IF EXISTS (SELECT 1 FROM public.planning_shop_trips WHERE block_id = p_block_id AND ended_at IS NULL) THEN
    RETURN public.planning_v2_shop_trip_object(p_block_id);
  END IF;

  INSERT INTO public.planning_shop_trips (relationship_id, entry_id, block_id, shopper)
  VALUES (v_block.relationship_id, v_block.entry_id, p_block_id, v_actor)
  RETURNING * INTO v_trip;

  v_partner := public.planning_v2_partner_of(v_block.relationship_id, v_actor);
  IF v_partner IS NOT NULL
     AND EXISTS (SELECT 1 FROM public.relationships r WHERE r.id = v_block.relationship_id
                   AND r.status = 'active' AND r.chat_archived_at IS NULL)
     AND NOT EXISTS (SELECT 1 FROM public.planning_activity_mutes m
                      WHERE m.user_id = v_partner AND m.entry_id = v_block.entry_id)
     AND public.planning_reminder_person_ok(v_partner, now())
     AND NOT EXISTS (SELECT 1 FROM public.planning_shop_trips t
                      WHERE t.entry_id = v_block.entry_id AND t.shopper = v_actor AND t.pushed
                        AND t.started_at > now() - interval '3 hours') THEN
    -- The starter's name ("Groceries"), never a title the couple typed.
    SELECT coalesce((SELECT t.name FROM public.planning_categories c
                       JOIN public.planning_starter_templates t ON t.seed_key = c.seed_key
                      WHERE c.id = v_entry.category_id ORDER BY t.version DESC LIMIT 1), 'Planning')
      INTO v_title;
    INSERT INTO public.scheduled_notifications
      (user_id, notification_type, scheduled_for, status, metadata, source_key, created_at, updated_at)
    VALUES (v_partner, 'immediate', now(), 'pending',
            jsonb_build_object('type', 'planning_entry', 'relationship_id', v_block.relationship_id,
                               'entry_id', v_block.entry_id, 'block_id', p_block_id, 'title', v_title,
                               'body', public.planning_v2_first_name(v_actor) || '''s at the shop. Anything to add?'),
            'planning_shop:' || v_trip.id, now(), now())
    ON CONFLICT (source_key) WHERE source_key IS NOT NULL DO NOTHING;
    UPDATE public.planning_shop_trips SET pushed = true WHERE id = v_trip.id;
  END IF;
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_shop_trip_object(p_block_id);
END $$;

CREATE OR REPLACE FUNCTION public.end_planning_shop_trip(p_trip_id uuid, p_total_minor bigint, p_log boolean)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_trip   public.planning_shop_trips;
  v_entry  public.planning_entries;
  v_target jsonb;
  v_block  uuid;
  v_item   uuid;
  v_last   uuid;
BEGIN
  SELECT * INTO v_trip FROM public.planning_shop_trips WHERE id = p_trip_id;
  IF NOT FOUND OR auth.uid() IS NULL OR NOT public.planning_v2_is_member(v_trip.relationship_id, auth.uid()) THEN
    PERFORM public.planning_v2_fail('not_found');
  END IF;
  PERFORM public.planning_v2_lock_entry(v_trip.entry_id);
  SELECT * INTO v_trip FROM public.planning_shop_trips WHERE id = p_trip_id FOR UPDATE;
  -- Ended already (a retry, or the other of you was quicker): same answer.
  IF v_trip.ended_at IS NOT NULL THEN
    RETURN jsonb_build_object('ended', true, 'expense_entry_id', v_trip.expense_entry_id,
                              'expense_item_id', v_trip.expense_item_id);
  END IF;
  IF coalesce(p_log, false) AND (p_total_minor IS NULL OR p_total_minor NOT BETWEEN 1 AND 1000000000000) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"total"}');
  END IF;
  SELECT * INTO v_entry FROM public.planning_entries WHERE id = v_trip.entry_id;
  IF coalesce(p_log, false) THEN
    v_target := public.planning_v2_shop_expense_target(v_trip.entry_id);
    v_block := (v_target ->> 'block_id')::uuid;
    IF v_block IS NULL THEN
      SELECT id INTO v_last FROM public.planning_blocks
       WHERE entry_id = v_trip.entry_id AND deleted_at IS NULL ORDER BY sort_key DESC, id DESC LIMIT 1;
      v_block := gen_random_uuid();
      PERFORM public.add_planning_block(v_block, v_trip.entry_id, 'expenses', '{"title":"Shopping"}', NULL, NULL, v_last);
    END IF;
    v_item := gen_random_uuid();
    PERFORM public.save_planning_rich_item(v_item, v_block, NULL,
      jsonb_build_object('label', left(v_entry.title, 120), 'amount_minor', p_total_minor,
                         'currency', v_entry.currency, 'paid_by', auth.uid()), NULL);
  END IF;
  UPDATE public.planning_shop_trips
     SET ended_at = now(), ended_by = auth.uid(),
         total_minor = CASE WHEN coalesce(p_log, false) THEN p_total_minor END,
         expense_entry_id = CASE WHEN v_item IS NOT NULL
                                 THEN (SELECT entry_id FROM public.planning_blocks WHERE id = v_block) END,
         expense_item_id = v_item
   WHERE id = p_trip_id
  RETURNING * INTO v_trip;
  PERFORM public.bump_planning_signal(v_trip.relationship_id);
  RETURN jsonb_build_object('ended', true, 'expense_entry_id', v_trip.expense_entry_id,
                            'expense_item_id', v_trip.expense_item_id);
END $$;
