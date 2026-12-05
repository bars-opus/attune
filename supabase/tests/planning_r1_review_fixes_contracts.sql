-- supabase/tests/planning_r1_review_fixes_contracts.sql
-- Round 1 final review fixes (20261205100700_planning_r1_review_fixes):
-- I1 a snooze dies with its occurrence (tick, due change, reminder change);
-- I2 a monthly repeat re-anchors when its due date moves; I5 Undo of a
-- repeating tick restores the date and forgets the occurrence; I6 a timed
-- reminder whose tick was missed still goes out (the day before at 23:50).
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 20261205100710.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.setup(p text) RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE v_rel uuid := pg_temp.couple(p); v_e uuid;
BEGIN
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (pg_temp.a(v_rel), pg_temp.b(v_rel));
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, p || ' cat'), p || ' plan');
  RETURN pg_temp.block(v_rel, v_e, p || ' list');
END $$;
CREATE FUNCTION pg_temp.rel(p_blk uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT relationship_id FROM public.planning_blocks WHERE id = p_blk $$;
CREATE FUNCTION pg_temp.snoozes(p_item uuid) RETURNS text LANGUAGE sql AS $$
  SELECT count(*)::text FROM public.planning_reminder_snoozes WHERE item_id = p_item $$;
CREATE FUNCTION pg_temp.tick(p_user uuid, p_item uuid, p_on boolean) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user(p_user);
  v := public.set_planning_block_item_checked(p_item, p_on, gen_random_uuid());
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
CREATE FUNCTION pg_temp.move_due(p_user uuid, p_item uuid, p_due date, p_details jsonb DEFAULT '{}')
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb; r public.planning_block_items;
BEGIN
  SELECT * INTO r FROM public.planning_block_items WHERE id = p_item;
  PERFORM pg_temp.as_user(p_user);
  v := public.update_planning_block_item(p_item, r.version, r.text, r.section, r.assigned_to, p_due, p_details);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;

-- I1: ticking (a repeat advancing, or a plain tick), a due change and a
-- reminder change each clear the item's snoozes.
DO $$
DECLARE v_blk uuid := pg_temp.setup('f1'); v_rel uuid; v_a uuid; v_it uuid; v_today date;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel);
  v_today := (now() AT TIME ZONE 'Africa/Accra')::date;
  v_it := pg_temp.item(v_rel, v_blk, 'f1 pills', v_a, v_today, v_a);
  PERFORM pg_temp.upd(v_a, v_it, '{"repeat":{"freq":"daily"},"reminder":"day_of","reminder_time":"09:00"}');
  INSERT INTO public.planning_reminder_snoozes (item_id, user_id, until) VALUES (v_it, v_a, now() + interval '1 hour');
  PERFORM pg_temp.tick(v_a, v_it, true);
  PERFORM pg_temp.want('I1 repeat tick clears the snooze', pg_temp.snoozes(v_it), '0');

  INSERT INTO public.planning_reminder_snoozes (item_id, user_id, until) VALUES (v_it, v_a, now() + interval '1 hour');
  PERFORM pg_temp.move_due(v_a, v_it, v_today + 3);
  PERFORM pg_temp.want('I1 a due change clears the snooze', pg_temp.snoozes(v_it), '0');

  INSERT INTO public.planning_reminder_snoozes (item_id, user_id, until) VALUES (v_it, v_a, now() + interval '1 hour');
  PERFORM pg_temp.upd(v_a, v_it, '{"reminder":"day_before"}');
  PERFORM pg_temp.want('I1 a reminder change clears the snooze', pg_temp.snoozes(v_it), '0');

  INSERT INTO public.planning_reminder_snoozes (item_id, user_id, until) VALUES (v_it, v_a, now() + interval '1 hour');
  PERFORM pg_temp.upd(v_a, v_it, '{"notes":"with food"}');
  PERFORM pg_temp.want('I1 other edits keep it', pg_temp.snoozes(v_it), '1');

  v_it := pg_temp.item(v_rel, v_blk, 'f1 plain', v_a, v_today, v_a);
  INSERT INTO public.planning_reminder_snoozes (item_id, user_id, until) VALUES (v_it, v_a, now() + interval '1 hour');
  PERFORM pg_temp.tick(v_a, v_it, true);
  PERFORM pg_temp.want('I1 a plain tick clears the snooze', pg_temp.snoozes(v_it), '0');
END $$;

-- I2: a monthly repeat moved from the 31st to the 5th advances to the 5th.
DO $$
DECLARE v_blk uuid := pg_temp.setup('f2'); v_rel uuid; v_a uuid; v_it uuid; v jsonb;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel);
  v_it := pg_temp.item(v_rel, v_blk, 'f2 rent', v_a, DATE '2027-01-31', v_a);
  PERFORM pg_temp.upd(v_a, v_it, '{"repeat":{"freq":"monthly"}}');
  PERFORM pg_temp.want('I2 anchored on the 31st',
    (SELECT repeat_rule ->> 'anchor_day' FROM public.planning_block_items WHERE id = v_it), '31');
  v := pg_temp.move_due(v_a, v_it, DATE '2027-02-05');
  PERFORM pg_temp.want('I2 re-anchored on the 5th',
    (SELECT repeat_rule ->> 'anchor_day' FROM public.planning_block_items WHERE id = v_it), '5');
  PERFORM pg_temp.want('I2 next after Feb 5',
    public.planning_next_due((SELECT repeat_rule FROM public.planning_block_items WHERE id = v_it),
                             DATE '2027-02-05', DATE '2027-02-05')::text, '2027-03-05');
END $$;

-- I5: Undo right after a repeating tick puts the date back and forgets it.
DO $$
DECLARE v_blk uuid := pg_temp.setup('f5'); v_rel uuid; v_a uuid; v_b uuid; v_it uuid; v_today date; v jsonb;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_today := (now() AT TIME ZONE 'Africa/Accra')::date;
  v_it := pg_temp.item(v_rel, v_blk, 'f5 bins', v_a, v_today);
  PERFORM pg_temp.upd(v_a, v_it, '{"repeat":{"freq":"weekly"}}');
  v := pg_temp.tick(v_a, v_it, true);
  PERFORM pg_temp.want('I5 advanced', ((v ->> 'due_date')::date > v_today)::text, 'true');
  -- The partner's untick is not an undo of my tick.
  v := pg_temp.tick(v_b, v_it, false);
  PERFORM pg_temp.want('I5 partner untick: still advanced', ((v ->> 'due_date')::date > v_today)::text, 'true');
  v := pg_temp.tick(v_a, v_it, false);
  PERFORM pg_temp.want('I5 undo restores the date', v ->> 'due_date', v_today::text);
  PERFORM pg_temp.want('I5 undo forgets the occurrence', coalesce(v ->> 'last_done', 'null'), 'null');
  PERFORM pg_temp.want('I5 still open', coalesce(v ->> 'checked_at', 'null'), 'null');
  v := pg_temp.tick(v_a, v_it, false);
  PERFORM pg_temp.want('I5 a second untick changes nothing', v ->> 'due_date', v_today::text);
  -- An old occurrence (over 10 minutes) is not undone.
  PERFORM pg_temp.tick(v_a, v_it, true);
  UPDATE public.planning_item_occurrences SET done_at = now() - interval '11 minutes' WHERE item_id = v_it;
  v := pg_temp.tick(v_a, v_it, false);
  PERFORM pg_temp.want('I5 an old tick stays', ((v ->> 'due_date')::date > v_today)::text, 'true');
END $$;

-- I6: "the day before at 23:50": the 23:45 tick is early, the 00:00 tick
-- (already the due day) still sends it, once.
DO $$
DECLARE v_blk uuid := pg_temp.setup('f6'); v_rel uuid; v_a uuid; v_it uuid;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel);
  v_it := pg_temp.item(v_rel, v_blk, 'f6 bag', v_a, DATE '2026-12-11', v_a);
  UPDATE public.planning_block_items SET reminder = 'day_before', reminder_time = time '23:50' WHERE id = v_it;
  PERFORM public.planning_enqueue_reminders(TIMESTAMPTZ '2026-12-10 23:45Z');
  PERFORM pg_temp.want('I6 not yet', (SELECT count(*)::text FROM public.scheduled_notifications
    WHERE user_id = v_a AND source_key LIKE 'planning_todo%'), '0');
  PERFORM public.planning_enqueue_reminders(TIMESTAMPTZ '2026-12-11 00:00Z');
  PERFORM pg_temp.want('I6 sent on the next tick', (SELECT count(*)::text FROM public.scheduled_notifications
    WHERE user_id = v_a AND source_key LIKE 'planning_todo%'), '1');
  PERFORM public.planning_enqueue_reminders(TIMESTAMPTZ '2026-12-11 00:15Z');
  PERFORM pg_temp.want('I6 once', (SELECT count(*)::text FROM public.scheduled_notifications
    WHERE user_id = v_a AND source_key LIKE 'planning_todo%'), '1');
END $$;

-- I6: "on the day at 23:50" goes out on the 00:00 tick; a moment over a day
-- gone is not sent late.
DO $$
DECLARE v_blk uuid := pg_temp.setup('f7'); v_rel uuid; v_a uuid; v_it uuid;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel);
  v_it := pg_temp.item(v_rel, v_blk, 'f7 call', v_a, DATE '2026-12-10', v_a);
  UPDATE public.planning_block_items SET reminder = 'day_of', reminder_time = time '23:50' WHERE id = v_it;
  PERFORM public.planning_enqueue_reminders(TIMESTAMPTZ '2026-12-10 23:45Z');
  PERFORM pg_temp.want('I6 day_of not yet', (SELECT count(*)::text FROM public.planning_reminder_log
    WHERE kind = 'todo' AND subject_id = v_it), '0');
  PERFORM public.planning_enqueue_reminders(TIMESTAMPTZ '2026-12-11 00:00Z');
  PERFORM pg_temp.want('I6 day_of sent at 00:00', (SELECT count(*)::text FROM public.planning_reminder_log
    WHERE kind = 'todo' AND subject_id = v_it), '1');

  v_it := pg_temp.item(v_rel, v_blk, 'f7 old', v_a, DATE '2026-12-10', v_a);
  UPDATE public.planning_block_items SET reminder = 'day_of', reminder_time = time '10:00' WHERE id = v_it;
  PERFORM public.planning_enqueue_reminders(TIMESTAMPTZ '2026-12-11 10:15Z');
  PERFORM pg_temp.want('I6 over a day late: not sent', (SELECT count(*)::text FROM public.planning_reminder_log
    WHERE kind = 'todo' AND subject_id = v_it), '0');
END $$;

ROLLBACK;
