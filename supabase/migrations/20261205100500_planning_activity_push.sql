-- Planning workspace Round 1, Task 6: partner activity digest and per-plan
-- mute (docs/superpowers/plans/2026-12-04-planning-workspace-round1.md).
--
-- Triggers write planning_activity_events when a signed-in person adds,
-- edits or deletes an item or a block of a real plan (not a template).
-- Not activity: ticks, version-only bumps, ask/answer hand-offs (they
-- push already), an assignment to the partner (it pushes already), repeat
-- advances (planning.skip_activity), cheers, writes with no signed-in
-- person. An add undone (deleted before it was sent) cancels out; an
-- undone delete (restored before it was sent) cancels out.
-- planning_enqueue_activity(p_now), every 15 minutes (pg_cron
-- 'planning_activity', flag 'planning_activity_push'): per partner of the
-- actor and plan, once the newest unsent event is 10 minutes old and no
-- digest for that plan reached them in the last 3 hours, one push:
-- "{First} added n things to {Plan}." or "{First} made changes to {Plan}."
-- {Plan} is the starter's name for a starter category, else "a plan"
-- (never a title the couple typed). Muted plan, no zone, a plan gone or a
-- couple no longer active: the events are marked sent with no push.
-- Quiet and holds wait. The push, the sent marks and the last-push row
-- commit together (one statement).
-- get_planning_entry gains activity_muted (the caller's).
-- Grants in 20261205100510_planning_activity_push_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE TABLE public.planning_activity_events (
  id bigserial PRIMARY KEY,
  relationship_id uuid NOT NULL REFERENCES public.relationships (id) ON DELETE CASCADE,
  entry_id uuid NOT NULL REFERENCES public.planning_entries (id) ON DELETE CASCADE,
  subject_id uuid NOT NULL,                                    -- the item or block
  actor uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  kind text NOT NULL CHECK (kind IN ('add', 'edit', 'delete')),
  created_at timestamptz NOT NULL DEFAULT now(),
  sent_at timestamptz
);
ALTER TABLE public.planning_activity_events ENABLE ROW LEVEL SECURITY;
CREATE INDEX planning_activity_events_unsent_idx
  ON public.planning_activity_events (entry_id, actor) WHERE sent_at IS NULL;
CREATE INDEX planning_activity_events_subject_idx
  ON public.planning_activity_events (subject_id) WHERE sent_at IS NULL;

CREATE TABLE public.planning_activity_mutes (
  user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  entry_id uuid NOT NULL REFERENCES public.planning_entries (id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, entry_id)
);
ALTER TABLE public.planning_activity_mutes ENABLE ROW LEVEL SECURITY;

-- The last digest a person got for a plan (the 3-hour gap).
CREATE TABLE public.planning_activity_last_push (
  user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  entry_id uuid NOT NULL REFERENCES public.planning_entries (id) ON DELETE CASCADE,
  pushed_at timestamptz NOT NULL,
  PRIMARY KEY (user_id, entry_id)
);
ALTER TABLE public.planning_activity_last_push ENABLE ROW LEVEL SECURITY;

-- One event, or a cancelled pair (add then delete; delete then restore).
CREATE OR REPLACE FUNCTION public.planning_activity_record(
  p_rel uuid, p_entry uuid, p_subject uuid, p_actor uuid, p_kind text)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF p_kind = 'delete' THEN
    DELETE FROM public.planning_activity_events
     WHERE subject_id = p_subject AND sent_at IS NULL AND kind = 'add' AND actor = p_actor;
    IF FOUND THEN RETURN; END IF;
  ELSIF p_kind = 'restore' THEN
    DELETE FROM public.planning_activity_events
     WHERE subject_id = p_subject AND sent_at IS NULL AND kind = 'delete' AND actor = p_actor;
    IF FOUND THEN RETURN; END IF;
    p_kind := 'add';
  END IF;
  INSERT INTO public.planning_activity_events (relationship_id, entry_id, subject_id, actor, kind)
  VALUES (p_rel, p_entry, p_subject, p_actor, p_kind);
END;
$$;

-- The kind of change between two rows; NULL when it is not activity.
CREATE OR REPLACE FUNCTION public.planning_activity_kind(p_old jsonb, p_new jsonb, p_ignore text[])
RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE
    WHEN p_old IS NULL THEN CASE WHEN p_new ->> 'deleted_at' IS NULL THEN 'add' END
    WHEN p_old ->> 'deleted_at' IS NULL AND p_new ->> 'deleted_at' IS NOT NULL THEN 'delete'
    WHEN p_new ->> 'deleted_at' IS NOT NULL THEN NULL
    WHEN p_old ->> 'deleted_at' IS NOT NULL THEN 'restore'
    WHEN (p_new - p_ignore) IS DISTINCT FROM (p_old - p_ignore) THEN 'edit'
  END;
$$;

CREATE OR REPLACE FUNCTION public.planning_activity_item_trg()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_actor uuid := auth.uid(); v_kind text; v_entry uuid; v_template boolean;
        v_old jsonb := CASE WHEN TG_OP = 'UPDATE' THEN to_jsonb(OLD) END;
        v_new jsonb := to_jsonb(NEW);
        v_ignore constant text[] := ARRAY['checked_at', 'checked_by', 'version', 'updated_at', 'created_at',
                                          'asked_by', 'ask_state', 'ask_note'];
BEGIN
  IF v_actor IS NULL OR coalesce(current_setting('planning.skip_activity', true), '') = 'on' THEN
    RETURN NULL;
  END IF;
  v_kind := public.planning_activity_kind(v_old, v_new, v_ignore);
  IF v_kind IS NULL THEN RETURN NULL; END IF;
  IF v_kind = 'edit'
     AND (v_new - v_ignore - 'assigned_to') = (v_old - v_ignore - 'assigned_to')
     AND (NEW.ask_state IS DISTINCT FROM OLD.ask_state
          OR NEW.assigned_to = public.planning_v2_partner_of(NEW.relationship_id, v_actor)) THEN
    RETURN NULL;                     -- an assignment the partner was already told about
  END IF;
  SELECT b.entry_id, e.is_template INTO v_entry, v_template
    FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
   WHERE b.id = NEW.block_id;
  IF v_entry IS NULL OR v_template THEN RETURN NULL; END IF;
  PERFORM public.planning_activity_record(NEW.relationship_id, v_entry, NEW.id, v_actor, v_kind);
  RETURN NULL;
END;
$$;

CREATE OR REPLACE FUNCTION public.planning_activity_block_trg()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_actor uuid := auth.uid(); v_kind text; v_template boolean;
BEGIN
  IF v_actor IS NULL OR coalesce(current_setting('planning.skip_activity', true), '') = 'on' THEN
    RETURN NULL;
  END IF;
  v_kind := public.planning_activity_kind(CASE WHEN TG_OP = 'UPDATE' THEN to_jsonb(OLD) END, to_jsonb(NEW),
                                          ARRAY['version', 'updated_at', 'created_at']);
  IF v_kind IS NULL THEN RETURN NULL; END IF;
  SELECT is_template INTO v_template FROM public.planning_entries WHERE id = NEW.entry_id;
  IF v_template IS DISTINCT FROM false THEN RETURN NULL; END IF;
  PERFORM public.planning_activity_record(NEW.relationship_id, NEW.entry_id, NEW.id, v_actor, v_kind);
  RETURN NULL;
END;
$$;

CREATE TRIGGER planning_block_items_activity
  AFTER INSERT OR UPDATE ON public.planning_block_items
  FOR EACH ROW EXECUTE FUNCTION public.planning_activity_item_trg();
CREATE TRIGGER planning_blocks_activity
  AFTER INSERT OR UPDATE ON public.planning_blocks
  FOR EACH ROW EXECUTE FUNCTION public.planning_activity_block_trg();

CREATE OR REPLACE FUNCTION public.set_planning_activity_muted(p_entry_id uuid, p_muted boolean)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_rel uuid; v_actor uuid;
BEGIN
  SELECT relationship_id INTO v_rel FROM public.planning_entries
   WHERE id = p_entry_id AND deleted_at IS NULL AND NOT is_template;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_actor := public.planning_v2_actor(v_rel);
  IF coalesce(p_muted, false) THEN
    INSERT INTO public.planning_activity_mutes (user_id, entry_id) VALUES (v_actor, p_entry_id)
    ON CONFLICT DO NOTHING;
  ELSE
    DELETE FROM public.planning_activity_mutes WHERE user_id = v_actor AND entry_id = p_entry_id;
  END IF;
END;
$$;

-- The entry read, with the caller's mute.
CREATE OR REPLACE FUNCTION public.get_planning_entry(p_id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_rel      uuid;
  v_template boolean;
  v_actor    uuid;
BEGIN
  SELECT relationship_id, is_template INTO v_rel, v_template
  FROM public.planning_entries WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_actor := public.planning_v2_actor(v_rel);
  IF NOT v_template THEN
    INSERT INTO public.planning_entry_seen (entry_id, relationship_id, user_id, seen_at)
    VALUES (p_id, v_rel, v_actor, clock_timestamp())
    ON CONFLICT (entry_id, user_id) DO UPDATE SET seen_at = EXCLUDED.seen_at;
  END IF;
  RETURN public.planning_v2_entry_detail(p_id)
    || jsonb_build_object('activity_muted', EXISTS (
         SELECT 1 FROM public.planning_activity_mutes m WHERE m.user_id = v_actor AND m.entry_id = p_id));
END;
$$;

-- The push copy. Counts and the starter's own name only.
CREATE OR REPLACE FUNCTION public.planning_activity_body(p_first text, p_adds int, p_plan text)
RETURNS text LANGUAGE sql IMMUTABLE SET search_path = public AS $$
  SELECT CASE
    WHEN coalesce(p_adds, 0) = 1 THEN p_first || ' added 1 thing to ' || p_plan || '.'
    WHEN coalesce(p_adds, 0) > 1 THEN p_first || ' added ' || p_adds || ' things to ' || p_plan || '.'
    ELSE p_first || ' made changes to ' || p_plan || '.'
  END;
$$;

CREATE OR REPLACE FUNCTION public.planning_enqueue_activity(p_now timestamptz DEFAULT now())
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_n int := 0;
BEGIN
  IF NOT public.feature_flag_on('planning_activity_push') THEN RETURN 0; END IF;
  IF NOT pg_try_advisory_xact_lock(hashtext('planning_enqueue_activity')) THEN RETURN 0; END IF;

  WITH pair AS (                                         -- per actor and plan, unsent
    SELECT ev.entry_id, ev.actor, ev.relationship_id, max(ev.id) AS newest_id,
           max(ev.created_at) AS newest_at, count(*) FILTER (WHERE ev.kind = 'add') AS adds
    FROM public.planning_activity_events ev
    WHERE ev.sent_at IS NULL AND ev.created_at <= p_now
    GROUP BY ev.entry_id, ev.actor, ev.relationship_id
  ), settled AS (
    SELECT p.*, public.planning_v2_partner_of(p.relationship_id, p.actor) AS recipient
    FROM pair p WHERE p.newest_at <= p_now - interval '10 minutes'
  ), judged AS (
    SELECT s.*, z.tz,
      -- Nothing to wait for: the events are let go without a push.
      (z.tz IS NULL OR s.recipient IS NULL
       OR e.id IS NULL OR e.deleted_at IS NOT NULL OR e.is_template
       OR r.status IS DISTINCT FROM 'active' OR r.chat_archived_at IS NOT NULL
       OR EXISTS (SELECT 1 FROM public.planning_activity_mutes m
                   WHERE m.user_id = s.recipient AND m.entry_id = s.entry_id)) AS drop_it,
      (NOT EXISTS (SELECT 1 FROM public.planning_activity_last_push lp
                    WHERE lp.user_id = s.recipient AND lp.entry_id = s.entry_id
                      AND lp.pushed_at > p_now - interval '3 hours')
       AND s.recipient IS NOT NULL
       AND public.planning_reminder_person_ok(s.recipient, p_now)) AS may_send,
      coalesce((SELECT t.name FROM public.planning_starter_templates t
                 WHERE t.seed_key = c.seed_key ORDER BY t.version DESC LIMIT 1), 'a plan') AS plan_name
    FROM settled s
    LEFT JOIN public.planning_entries e ON e.id = s.entry_id
    LEFT JOIN public.planning_categories c ON c.id = e.category_id
    LEFT JOIN public.relationships r ON r.id = s.relationship_id
    CROSS JOIN LATERAL (SELECT CASE WHEN s.recipient IS NOT NULL
                                    THEN public.notification_recipient_tz(s.recipient) END AS tz) z
  ), to_send AS (
    SELECT * FROM judged WHERE NOT drop_it AND may_send
  ), queued AS (
    INSERT INTO public.scheduled_notifications
      (user_id, notification_type, scheduled_for, status, metadata, source_key, created_at, updated_at)
    SELECT t.recipient, 'immediate', p_now, 'pending',
      jsonb_build_object('type', 'planning_entry', 'relationship_id', t.relationship_id,
        'entry_id', t.entry_id, 'title', 'Planning',
        'body', public.planning_activity_body(public.planning_v2_first_name(t.actor), t.adds::int, t.plan_name)),
      'planning_activity:' || t.recipient || ':' || t.entry_id || ':' || t.newest_id, p_now, p_now
    FROM to_send t
    ON CONFLICT (source_key) WHERE source_key IS NOT NULL DO NOTHING
    RETURNING user_id, (metadata ->> 'entry_id')::uuid AS entry_id
  ), done AS (                                           -- queued, or let go
    SELECT j.entry_id, j.actor, j.newest_id FROM judged j WHERE j.drop_it
    UNION ALL
    SELECT t.entry_id, t.actor, t.newest_id FROM to_send t
      JOIN queued q ON q.user_id = t.recipient AND q.entry_id = t.entry_id
  ), marked AS (
    UPDATE public.planning_activity_events ev SET sent_at = p_now
      FROM done d
     WHERE ev.entry_id = d.entry_id AND ev.actor = d.actor AND ev.id <= d.newest_id AND ev.sent_at IS NULL
    RETURNING 1
  ), stamped AS (
    INSERT INTO public.planning_activity_last_push (user_id, entry_id, pushed_at)
    SELECT q.user_id, q.entry_id, p_now FROM queued q
    ON CONFLICT (user_id, entry_id) DO UPDATE SET pushed_at = excluded.pushed_at
    RETURNING 1
  )
  SELECT count(*) INTO v_n FROM queued;
  RETURN v_n;
END;
$$;

DO $$
BEGIN
  PERFORM cron.unschedule(jobid) FROM cron.job WHERE jobname = 'planning_activity';
END;
$$;
SELECT cron.schedule(
  'planning_activity',
  '*/15 * * * *',
  $$ SELECT public.planning_enqueue_activity(); $$
);

COMMIT;
