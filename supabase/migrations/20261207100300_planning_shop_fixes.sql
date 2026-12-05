-- Round 3 final review fixes (plan docs/superpowers/plans/2026-12-05-planning-workspace-round3.md):
--  C1  log_planning_shop_total: a Done shopping total can be logged with no
--      open trip (started offline, or the trip had already ended), once per
--      client id; both RPCs answer what was really logged.
--  I1  the shop push is dropped in the partner's quiet hours, at enqueue
--      (start_planning_shop_trip) and in the shared quiet guard (planning_shop
--      rows are cancelled, every other row is deferred exactly as before).
--  I2  the trip's shopper is the payer, not whoever taps Done.
-- Re-created from the live definitions on attune_spec3a.
BEGIN;

-- What a shop total became: the line, its amount and the plan it went to.
CREATE OR REPLACE FUNCTION public.planning_v2_shop_result(p_item_id uuid)
RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object(
    'ended', true,
    'expense_entry_id', b.entry_id,
    'expense_item_id', i.id,
    'total_minor', i.amount_minor,
    'expense_title', e.title)
  FROM (SELECT 1) one
  LEFT JOIN public.planning_block_items i ON i.id = p_item_id AND i.deleted_at IS NULL
  LEFT JOIN public.planning_blocks b ON b.id = i.block_id
  LEFT JOIN public.planning_entries e ON e.id = b.entry_id;
$$;

-- Logs [p_total] as one expense line (id [p_item_id]) paid by [p_paid_by]:
-- in Home & bills when the couple has it, else this plan's first Expenses
-- block, else a new "Shopping" block. Caller holds the entry lock.
CREATE OR REPLACE FUNCTION public.planning_v2_shop_log(
  p_entry_id uuid, p_total bigint, p_item_id uuid, p_paid_by uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_entry  public.planning_entries;
  v_target jsonb;
  v_block  uuid;
  v_last   uuid;
BEGIN
  SELECT * INTO v_entry FROM public.planning_entries WHERE id = p_entry_id;
  v_target := public.planning_v2_shop_expense_target(p_entry_id);
  v_block := (v_target ->> 'block_id')::uuid;
  IF v_block IS NULL THEN
    SELECT id INTO v_last FROM public.planning_blocks
     WHERE entry_id = p_entry_id AND deleted_at IS NULL ORDER BY sort_key DESC, id DESC LIMIT 1;
    v_block := gen_random_uuid();
    PERFORM public.add_planning_block(v_block, p_entry_id, 'expenses', '{"title":"Shopping"}', NULL, NULL, v_last);
  END IF;
  PERFORM public.save_planning_rich_item(p_item_id, v_block, NULL,
    jsonb_build_object('label', left(v_entry.title, 120), 'amount_minor', p_total,
                       'currency', v_entry.currency, 'paid_by', p_paid_by), NULL);
END $$;

CREATE OR REPLACE FUNCTION public.end_planning_shop_trip(p_trip_id uuid, p_total_minor bigint, p_log boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_trip   public.planning_shop_trips;
  v_item   uuid;
BEGIN
  SELECT * INTO v_trip FROM public.planning_shop_trips WHERE id = p_trip_id;
  IF NOT FOUND OR auth.uid() IS NULL OR NOT public.planning_v2_is_member(v_trip.relationship_id, auth.uid()) THEN
    PERFORM public.planning_v2_fail('not_found');
  END IF;
  PERFORM public.planning_v2_lock_entry(v_trip.entry_id);
  SELECT * INTO v_trip FROM public.planning_shop_trips WHERE id = p_trip_id FOR UPDATE;
  -- Ended already (a retry, or the other of you was quicker): same answer,
  -- with what was really logged (nothing, when expense_item_id is null).
  IF v_trip.ended_at IS NOT NULL THEN
    RETURN CASE WHEN v_trip.expense_item_id IS NULL
                THEN jsonb_build_object('ended', true, 'expense_entry_id', NULL, 'expense_item_id', NULL)
                ELSE public.planning_v2_shop_result(v_trip.expense_item_id) END;
  END IF;
  IF coalesce(p_log, false) AND (p_total_minor IS NULL OR p_total_minor NOT BETWEEN 1 AND 1000000000000) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"total"}');
  END IF;
  IF coalesce(p_log, false) THEN
    v_item := gen_random_uuid();
    -- The shopper paid, whoever taps Done (review I2).
    PERFORM public.planning_v2_shop_log(v_trip.entry_id, p_total_minor, v_item, v_trip.shopper);
  END IF;
  UPDATE public.planning_shop_trips
     SET ended_at = now(), ended_by = auth.uid(),
         total_minor = CASE WHEN coalesce(p_log, false) THEN p_total_minor END,
         expense_entry_id = CASE WHEN v_item IS NOT NULL
                                 THEN (SELECT b.entry_id FROM public.planning_block_items i
                                         JOIN public.planning_blocks b ON b.id = i.block_id
                                        WHERE i.id = v_item) END,
         expense_item_id = v_item
   WHERE id = p_trip_id
  RETURNING * INTO v_trip;
  PERFORM public.bump_planning_signal(v_trip.relationship_id);
  RETURN CASE WHEN v_item IS NULL
              THEN jsonb_build_object('ended', true, 'expense_entry_id', NULL, 'expense_item_id', NULL)
              ELSE public.planning_v2_shop_result(v_item) END;
END $function$;

-- Done shopping with no open trip (started offline, or the trip had already
-- ended without a log): logs the total once per client id [p_item_id]. The
-- payer is [p_paid_by] (the trip's shopper the app knew), else the caller.
-- No push, no trip.
CREATE OR REPLACE FUNCTION public.log_planning_shop_total(
  p_block_id uuid, p_total_minor bigint, p_item_id uuid, p_paid_by uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_block public.planning_blocks := public.planning_v2_lock_block(p_block_id);
  v_entry public.planning_entries;
  v_payer uuid := coalesce(p_paid_by, auth.uid());
  v_rel   uuid;
BEGIN
  SELECT * INTO v_entry FROM public.planning_entries WHERE id = v_block.entry_id;
  IF v_entry.is_template THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"template"}'); END IF;
  IF v_block.block_type <> 'checklist' OR v_block.payload ->> 'mode' IS DISTINCT FROM 'groceries' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}');
  END IF;
  IF p_item_id IS NULL THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"id"}'); END IF;
  -- A retry: the line already exists (it may have gone to Home & bills).
  SELECT relationship_id INTO v_rel FROM public.planning_block_items WHERE id = p_item_id;
  IF FOUND THEN
    IF v_rel IS DISTINCT FROM v_block.relationship_id THEN PERFORM public.planning_v2_fail('not_found'); END IF;
    RETURN public.planning_v2_shop_result(p_item_id);
  END IF;
  IF p_total_minor IS NULL OR p_total_minor NOT BETWEEN 1 AND 1000000000000 THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"total"}');
  END IF;
  IF NOT public.planning_v2_is_member(v_block.relationship_id, v_payer) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"paid_by"}');
  END IF;
  PERFORM public.planning_v2_shop_log(v_block.entry_id, p_total_minor, p_item_id, v_payer);
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_shop_result(p_item_id);
END $$;

CREATE OR REPLACE FUNCTION public.start_planning_shop_trip(p_block_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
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
     -- Not in the partner's quiet hours: dropped, not moved to 08:00 (review I1).
     -- An unknown zone is not guessed, as in the shared quiet guard.
     AND (public.notification_recipient_tz(v_partner) IS NULL
          OR public.quiet_hours_release_at(now(), public.notification_recipient_tz(v_partner)) <= now())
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
END $function$;

CREATE OR REPLACE FUNCTION public.scheduled_notifications_quiet_guard()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_meta jsonb := coalesce(NEW.metadata, '{}'::jsonb);
  v_type text := v_meta->>'type';
  v_claim boolean := TG_OP = 'UPDATE' AND OLD.status = 'pending' AND NEW.status = 'processing';
  v_neutral_chat constant jsonb := jsonb_build_object(
    'type', 'new_message', 'title', 'New messages in Attune', 'body', 'Open Attune to read them.');
  v_off int;
  v_base timestamptz;
  v_tz text;
  v_release timestamptz;
  v_days int;
  v_key text;
  v_n int;
BEGIN
  -- Inserts and returns to pending are checked; so is the worker's claim
  -- (pending -> processing), so a row reached late in a backlog, or queued
  -- before the recipient's zone was known, is not sent at night.
  IF NOT v_claim AND NEW.status IS DISTINCT FROM 'pending' THEN RETURN NEW; END IF;
  IF NEW.delivery_channel IS DISTINCT FROM 'push' OR v_type IN ('safety_resources', 'me_checkin') THEN -- Spec 2 W6c (R17): a check-in the person timed
    RETURN NEW;
  END IF;
  -- Short-notice plan alarms ("Starting now", "In 1 hour"); the offset is the
  -- 4th key field (together_alarm:<event>:<date>:<offset>:<user>). Day-ahead
  -- heads-ups are still true at 08:00 and wait (D1, review I1).
  v_off := CASE WHEN v_type = 'together_event'
                     AND NEW.source_key ~ '^together_alarm:[^:]+:[^:]+:[0-9]+:'
                THEN split_part(NEW.source_key, ':', 4)::int END;
  IF v_off IS NOT NULL AND v_off <= 120 THEN RETURN NEW; END IF;
  IF public.quiet_hours_game_live(NEW.user_id, v_meta) THEN RETURN NEW; END IF;

  IF TG_OP = 'UPDATE' THEN
    -- A pending row being rewritten to pending is left alone.
    IF NOT v_claim AND OLD.status = 'pending' THEN RETURN NEW; END IF;
    v_base := greatest(NEW.scheduled_for, now());
  ELSE
    v_base := coalesce(NEW.scheduled_for, now());
  END IF;

  v_tz := public.notification_recipient_tz(NEW.user_id);
  -- Unknown zone: no guess, no deferral (review C1). The user keeps today's
  -- behaviour until their app reports a zone.
  IF v_tz IS NULL THEN RETURN NEW; END IF;
  v_release := public.quiet_hours_release_at(v_base, v_tz);
  IF v_release <= v_base THEN RETURN NEW; END IF;

  -- "I'm at the shop" is only true now: in quiet hours it is dropped, never
  -- moved to 08:00 (Round 3 final review I1). Nothing else changes here.
  IF NEW.source_key LIKE 'planning_shop:%' THEN
    NEW.status := 'cancelled';
    NEW.last_error := 'quiet_hours_dropped';
    RETURN NEW;
  END IF;

  IF v_claim THEN
    -- Bounce the claim: the worker skips a row that did not become
    -- 'processing'; it goes out at 08:00 as queued.
    NEW.status := 'pending';
  END IF;
  NEW.scheduled_for := v_release;
  v_meta := v_meta || jsonb_build_object('quiet_deferred', true);

  -- "Today" / "Tomorrow" / "Today's the day" are false on the next local day.
  IF (v_release AT TIME ZONE v_tz)::date <> (v_base AT TIME ZONE v_tz)::date THEN
    IF v_type = 'reminder_upcoming' THEN
      v_meta := v_meta || jsonb_build_object('body', 'Open Attune to see it.');
    ELSIF v_type = 'planning_entry' AND NEW.source_key LIKE 'planning_countdown:%' THEN
      v_meta := v_meta || jsonb_build_object('title', 'Your plan', 'body', 'Open Attune to see it.');
    END IF;
  END IF;
  -- A day-ahead alarm says how far the plan is from 08:00, not from the night
  -- it was queued (follow-up M5). The plan starts offset minutes after the
  -- alarm was due.
  IF v_off IS NOT NULL THEN
    v_days := ((v_base + make_interval(mins => v_off)) AT TIME ZONE v_tz)::date
              - (v_release AT TIME ZONE v_tz)::date;
    v_meta := v_meta || jsonb_build_object('body',
      CASE WHEN v_days <= 0 THEN 'Today' WHEN v_days = 1 THEN 'Tomorrow'
           ELSE 'In ' || v_days || ' days' END);
  END IF;

  -- Overnight chat: one neutral push per conversation at 08:00. A retried
  -- push joins it too (follow-up M1). A claim bounced back keeps its row.
  IF v_type IN ('new_message', 'message_reaction') AND NOT v_claim THEN
    v_meta := v_meta || v_neutral_chat;
    IF NEW.source_key IS NOT NULL AND NEW.source_key NOT LIKE 'quiet_chat:%' THEN
      -- The inserter's own key (its idempotency) is kept: no collapse
      -- (follow-up M2).
      NEW.metadata := v_meta;
      RETURN NEW;
    END IF;
    v_key := 'quiet_chat:' || NEW.user_id || ':' || coalesce(v_meta->>'relationship_id', '')
             || ':' || to_char(v_release AT TIME ZONE 'UTC', 'YYYYMMDDHH24MI');
    PERFORM pg_advisory_xact_lock(hashtext(v_key));
    UPDATE public.scheduled_notifications s
       SET metadata = s.metadata || v_neutral_chat || jsonb_build_object(
             'quiet_count', coalesce((s.metadata->>'quiet_count')::int, 1) + 1),
           updated_at = now()
     WHERE s.source_key = v_key AND s.status = 'pending' AND s.id IS DISTINCT FROM NEW.id;
    GET DIAGNOSTICS v_n = ROW_COUNT;
    IF v_n > 0 THEN
      IF TG_OP = 'INSERT' THEN RETURN NULL; END IF;
      -- A retry joins the overnight push and is itself cancelled.
      NEW.status := 'cancelled';
      NEW.last_error := 'joined_quiet_push';
      NEW.source_key := NULL;
      NEW.metadata := v_meta;
      RETURN NEW;
    END IF;
    IF EXISTS (SELECT 1 FROM public.scheduled_notifications s
               WHERE s.source_key = v_key AND s.id IS DISTINCT FROM NEW.id) THEN
      -- The key's row already left 'pending' (claimed at 08:00, sent,
      -- failed): queue this one on its own. Taking the key would hit the
      -- unique index and dead-letter the chat outbox job (review I4).
      NEW.source_key := NULL;
    ELSE
      NEW.source_key := v_key;
    END IF;
  END IF;

  NEW.metadata := v_meta;
  RETURN NEW;
END $function$;

COMMIT;
