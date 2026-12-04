-- Planning to-dos and reminders: a reminder's tap always lands on a screen
-- that holds every item it mentions (final review I-1; plan
-- docs/superpowers/plans/2026-12-03-planning-todos-reminders.md, "Fix
-- pass: final review I-1").
--
-- 1. list_planning_todos also answers the dated Home & bills Expenses
--    lines (bills) the reminder job sends, as kind 'bill' (checklist items
--    are kind 'todo'): the same filters as the job (live block, active
--    non-template plan, visible category, unpaid, not deleted, with a due
--    date). assigned_to is the job's recipient rule (rule 6): a member as
--    is; anyone outside the couple reads as unassigned, so "Mine"
--    (assigned to me or unassigned) is exactly what reminders send me.
--    Bills can't be ticked from the list (the client shows no tick box).
-- 2. planning_enqueue_reminders: a person's group of several items all in
--    one plan is sent as planning_entry for that plan (no item_id); only a
--    group across plans is planning_todos.
--
-- CREATE OR REPLACE keeps each function's grants; they are restated
-- below exactly as 20261203100110 and 20261203100300 set them. search_path,
-- the membership check, the copy (counts only, no item text or plan
-- title), the advisory lock, the source keys and the ledger are unchanged.
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE OR REPLACE FUNCTION public.list_planning_todos(p_relationship_id uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
DECLARE
  c_cap constant int := 200;
  v_todos jsonb;
  v_n int;
  v_members jsonb;
BEGIN
  PERFORM public.planning_v2_actor(p_relationship_id);

  WITH page AS (
    SELECT i.id, i.text,
           -- The job's recipient rule: a member, else both (unassigned).
           CASE WHEN i.assigned_to IN (r.user_a, r.user_b) THEN i.assigned_to END AS assigned_to,
           i.due_date, i.version, i.block_id, i.sort_key,
           CASE WHEN b.block_type = 'expenses' THEN 'bill' ELSE 'todo' END AS kind,
           e.id AS entry_id, e.title AS entry_title,
           c.id AS category_id, c.name, c.icon, c.color, c.seed_key
    FROM public.planning_block_items i
    JOIN public.relationships r ON r.id = i.relationship_id
    JOIN public.planning_blocks b
      ON b.id = i.block_id AND b.deleted_at IS NULL AND b.block_type IN ('checklist', 'expenses')
    JOIN public.planning_entries e
      ON e.id = b.entry_id AND e.deleted_at IS NULL AND NOT e.is_template AND e.status = 'active'
    JOIN public.planning_categories c
      ON c.id = e.category_id AND c.deleted_at IS NULL AND c.hidden_at IS NULL
    WHERE i.relationship_id = p_relationship_id
      AND i.deleted_at IS NULL AND i.checked_at IS NULL
      AND (i.assigned_to IS NOT NULL OR i.due_date IS NOT NULL)   -- planning_block_items_todo_idx
      AND CASE WHEN b.block_type = 'checklist'
               THEN i.assigned_to IN (r.user_a, r.user_b) OR i.due_date IS NOT NULL
               ELSE c.seed_key = 'home_bills' AND i.due_date IS NOT NULL END
    ORDER BY i.due_date ASC NULLS LAST, e.title, i.sort_key, i.id
    LIMIT c_cap + 1
  ), numbered AS (
    SELECT p.*, row_number() OVER (
             ORDER BY p.due_date ASC NULLS LAST, p.entry_title, p.sort_key, p.id) AS rn
    FROM page p
  )
  SELECT
    coalesce(jsonb_agg(jsonb_build_object(
      'id', n.id, 'kind', n.kind, 'text', n.text, 'assigned_to', n.assigned_to,
      'due_date', n.due_date, 'version', n.version, 'block_id', n.block_id,
      'entry_id', n.entry_id, 'entry_title', n.entry_title,
      'category', jsonb_build_object('id', n.category_id, 'name', n.name, 'icon', n.icon,
                                     'color', n.color, 'seed_key', n.seed_key))
      ORDER BY n.rn) FILTER (WHERE n.rn <= c_cap), '[]'::jsonb),
    count(*)
  INTO v_todos, v_n
  FROM numbered n;

  SELECT jsonb_agg(jsonb_build_object('id', u.id, 'display_name', u.display_name) ORDER BY u.id)
  INTO v_members
  FROM public.relationships r JOIN public.users u ON u.id IN (r.user_a, r.user_b)
  WHERE r.id = p_relationship_id;

  RETURN jsonb_build_object(
    'members', coalesce(v_members, '[]'::jsonb),
    'todos', v_todos,
    'truncated', v_n > c_cap);
END;
$$;

CREATE OR REPLACE FUNCTION public.planning_enqueue_reminders(p_now timestamptz DEFAULT now())
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_todo int := 0;
  v_goal int := 0;
  v_utc_day constant date := (p_now AT TIME ZONE 'UTC')::date;
BEGIN
  IF NOT public.feature_flag_on('planning_reminders') THEN RETURN 0; END IF;
  -- An overlapping run (a slow previous tick) does nothing (I5).
  IF NOT pg_try_advisory_xact_lock(hashtext('planning_enqueue_reminders')) THEN RETURN 0; END IF;

  WITH cand AS (                                         -- rules 1-5
    SELECT i.id AS item_id, i.due_date, i.assigned_to, e.id AS entry_id,
           c.seed_key, r.id AS relationship_id, r.user_a, r.user_b
    FROM public.planning_block_items i
    JOIN public.planning_blocks b ON b.id = i.block_id AND b.deleted_at IS NULL
    JOIN public.planning_entries e ON e.id = b.entry_id AND e.deleted_at IS NULL
         AND NOT e.is_template AND e.status = 'active'
    JOIN public.planning_categories c ON c.id = e.category_id
         AND c.deleted_at IS NULL AND c.hidden_at IS NULL
    JOIN public.relationships r ON r.id = i.relationship_id
         AND r.status = 'active' AND r.chat_archived_at IS NULL
    WHERE i.deleted_at IS NULL AND i.checked_at IS NULL AND i.due_date IS NOT NULL
      -- every zone's local day lies in utc_day ± 1; the day before adds one
      AND i.due_date BETWEEN v_utc_day - 1 AND v_utc_day + 2
      AND (b.block_type = 'checklist'
           OR (b.block_type = 'expenses' AND c.seed_key = 'home_bills'))
  ), rcpt AS (                                           -- rule 6
    SELECT cand.*, u.user_id
    FROM cand CROSS JOIN LATERAL unnest(
      CASE WHEN cand.assigned_to IN (cand.user_a, cand.user_b) THEN ARRAY[cand.assigned_to]
           ELSE ARRAY[cand.user_a, cand.user_b] END) AS u(user_id)
    WHERE u.user_id IS NOT NULL
  ), due AS (                                            -- rules 7-11
    SELECT rcpt.*, (p_now AT TIME ZONE z.tz)::date AS local_day
    FROM rcpt
    CROSS JOIN LATERAL (SELECT public.notification_recipient_tz(rcpt.user_id) AS tz) z
    LEFT JOIN public.notification_settings ns ON ns.user_id = rcpt.user_id
    WHERE z.tz IS NOT NULL                               -- rule 7: no zone, no push
      AND coalesce(ns.planning_todo_reminders, true)     -- rule 9
      AND public.planning_reminder_window_ok(rcpt.user_id, z.tz, p_now)   -- rules 7, 10
      AND CASE WHEN rcpt.seed_key = 'home_bills' THEN rcpt.due_date - 1 ELSE rcpt.due_date END
          = (p_now AT TIME ZONE z.tz)::date               -- rule 8
      AND NOT EXISTS (SELECT 1 FROM public.planning_reminder_log l       -- rule 11
                      WHERE l.kind = 'todo' AND l.subject_id = rcpt.item_id
                        AND l.user_id = rcpt.user_id AND l.period = '')
  ), grp AS (
    SELECT user_id, relationship_id, local_day, count(*) AS n,
           count(*) FILTER (WHERE due_date = local_day) AS n_today,
           count(*) FILTER (WHERE due_date = local_day + 1) AS n_tomorrow,
           (array_agg(entry_id ORDER BY due_date, item_id))[1] AS one_entry,
           (array_agg(item_id ORDER BY due_date, item_id))[1] AS one_item,
           count(DISTINCT entry_id) AS n_entries
    FROM due GROUP BY user_id, relationship_id, local_day
  ), queued AS (
    INSERT INTO public.scheduled_notifications
      (user_id, notification_type, scheduled_for, status, metadata, source_key, created_at, updated_at)
    SELECT g.user_id, 'immediate', p_now, 'pending',
      -- One item: the plan at the item. Several in one plan: that plan
      -- (no item_id). Several plans: the To-dos list (final review I-1).
      CASE WHEN g.n = 1
           THEN jsonb_build_object('type', 'planning_entry', 'relationship_id', g.relationship_id,
                                   'entry_id', g.one_entry, 'item_id', g.one_item)
           WHEN g.n_entries = 1
           THEN jsonb_build_object('type', 'planning_entry', 'relationship_id', g.relationship_id,
                                   'entry_id', g.one_entry)
           ELSE jsonb_build_object('type', 'planning_todos', 'relationship_id', g.relationship_id) END
      || jsonb_build_object('title', 'To-dos',
           'body', public.planning_todo_reminder_body(g.n_today::int, g.n_tomorrow::int)),
      'planning_todo:' || g.user_id || ':' || to_char(g.local_day, 'YYYY-MM-DD'), p_now, p_now
    FROM grp g
    ON CONFLICT (source_key) WHERE source_key IS NOT NULL DO NOTHING
    RETURNING user_id, to_date(split_part(source_key, ':', 3), 'YYYY-MM-DD') AS local_day
  ), logged AS (
    -- Only the items of a push that was actually queued.
    INSERT INTO public.planning_reminder_log (kind, subject_id, user_id, period, sent_at)
    SELECT 'todo', d.item_id, d.user_id, '', p_now
    FROM due d JOIN queued q ON q.user_id = d.user_id AND q.local_day = d.local_day
    ON CONFLICT DO NOTHING
    RETURNING 1
  )
  SELECT count(*) INTO v_todo FROM queued;

  WITH people AS (                                       -- opted-in only (default off: a small set)
    SELECT ns.user_id, z.tz, (p_now AT TIME ZONE z.tz)::date AS local_day
    FROM public.notification_settings ns
    CROSS JOIN LATERAL (SELECT public.notification_recipient_tz(ns.user_id) AS tz) z
    WHERE ns.planning_goal_nudges AND z.tz IS NOT NULL
      AND public.planning_reminder_window_ok(ns.user_id, z.tz, p_now)
  ), goal AS (                                           -- a goal: rules 3-5, its first progress bar
    SELECT DISTINCT ON (e.id) e.id AS entry_id, e.relationship_id, r.user_a, r.user_b, b.target_minor,
           coalesce(b.payload ->> 'mode', 'numeric') AS mode,
           public.planning_v2_block_computed(b) AS c, public.planning_v2_progress_pace(b) AS p
    FROM people pp
    JOIN public.relationships r ON pp.user_id IN (r.user_a, r.user_b)
         AND r.status = 'active' AND r.chat_archived_at IS NULL
    JOIN public.planning_entries e ON e.relationship_id = r.id AND e.deleted_at IS NULL
         AND NOT e.is_template AND e.status = 'active'
    JOIN public.planning_categories c ON c.id = e.category_id AND c.seed_key = 'goals'
         AND c.deleted_at IS NULL AND c.hidden_at IS NULL
    JOIN public.planning_blocks b ON b.entry_id = e.id AND b.block_type = 'progress' AND b.deleted_at IS NULL
    ORDER BY e.id, b.sort_key, b.id
  ), cand AS (
    SELECT pp.user_id, pp.local_day, g.entry_id, g.relationship_id,
           (g.p ->> 'target_date')::date AS target_date
    FROM goal g
    JOIN people pp ON pp.user_id IN (g.user_a, g.user_b)
    WHERE public.planning_goal_behind_pace(
            CASE WHEN g.mode = 'checklist' THEN (g.c ->> 'done')::bigint ELSE (g.c ->> 'current')::bigint END,
            CASE WHEN g.mode = 'checklist' THEN (g.c ->> 'total')::bigint ELSE coalesce(g.target_minor, 0) END,
            (g.p ->> 'started_on')::date, (g.p ->> 'target_date')::date, pp.local_day)
      AND NOT EXISTS (SELECT 1 FROM public.planning_reminder_log l
                      WHERE l.kind = 'goal' AND l.subject_id = g.entry_id AND l.user_id = pp.user_id
                        AND l.period = to_char(pp.local_day, 'IYYY-IW'))
  ), pick AS (                                           -- one a day: the earliest target date
    SELECT DISTINCT ON (user_id) * FROM cand ORDER BY user_id, target_date, entry_id
  ), queued AS (
    INSERT INTO public.scheduled_notifications
      (user_id, notification_type, scheduled_for, status, metadata, source_key, created_at, updated_at)
    SELECT k.user_id, 'immediate', p_now, 'pending',
      jsonb_build_object('type', 'planning_entry', 'relationship_id', k.relationship_id,
        'entry_id', k.entry_id, 'title', 'Your goal',
        'body', 'A small step this week would get it back on pace.'),
      'planning_goal:' || k.user_id || ':' || to_char(k.local_day, 'YYYY-MM-DD'), p_now, p_now
    FROM pick k
    ON CONFLICT (source_key) WHERE source_key IS NOT NULL DO NOTHING
    RETURNING user_id, (metadata ->> 'entry_id')::uuid AS entry_id,
              to_date(split_part(source_key, ':', 3), 'YYYY-MM-DD') AS local_day
  ), logged AS (
    INSERT INTO public.planning_reminder_log (kind, subject_id, user_id, period, sent_at)
    SELECT 'goal', q.entry_id, q.user_id, to_char(q.local_day, 'IYYY-IW'), p_now FROM queued q
    ON CONFLICT DO NOTHING
    RETURNING 1
  )
  SELECT count(*) INTO v_goal FROM queued;

  RETURN v_todo + v_goal;
END;
$$;

REVOKE ALL ON FUNCTION public.list_planning_todos(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.list_planning_todos(uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.planning_enqueue_reminders(timestamptz) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.planning_enqueue_reminders(timestamptz) TO service_role;

COMMIT;
