-- Planning: "Ama ticked off …", the server
-- (docs/superpowers/plans/2026-12-04-planning-partner-ticks.md, Phase 1).
--
-- When one partner ticks off a to-do, the other sees a snackbar naming it
-- (or how many) the next time they open Planning home, once per tick per
-- person across phones.
--
--   * planning_tick_seen: one "last seen" marker per person per couple.
--     Server-only (RLS on, no policies, no client grants). Backfilled at
--     deploy with now() for every member of every relationship row, so the
--     first open after deploy shows no flood of old ticks. A missing row (a
--     couple made later) means "since 14 days ago".
--   * list_planning_partner_ticks: the partner's ticks since the caller's
--     marker (never older than 14 days) on live to-dos: a checklist item
--     with a member owner, or a due date, or in the To-dos starter
--     category (list_planning_todos's checklist rule). Never bills
--     (expenses lines), never plain checklist lines, never the caller's
--     own ticks; deleted items/blocks/plans/categories, hidden categories,
--     templates and archived/done plans are left out. NEVER writes.
--   * mark_planning_partner_ticks_seen: moves the caller's marker forward
--     to least(p_until, now()); never back, never into the future; a null
--     p_until does nothing.
-- partner_name is the partner's display name (normalised), NULL when blank
-- or a phone number (private.invite_first_name's rule), so the app never
-- shows a phone number; the app takes the first word.
-- Grants in 20261204100010_planning_partner_ticks_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE TABLE public.planning_tick_seen (
  relationship_id uuid NOT NULL REFERENCES public.relationships(id) ON DELETE CASCADE,
  user_id         uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  seen_at         timestamptz NOT NULL,
  PRIMARY KEY (relationship_id, user_id)
);
ALTER TABLE public.planning_tick_seen ENABLE ROW LEVEL SECURITY;   -- server-only, no policies

-- Backfill: every member of every relationship row (null seats and users
-- without an auth row are skipped; the FK would refuse them).
INSERT INTO public.planning_tick_seen (relationship_id, user_id, seen_at)
SELECT r.id, m.user_id, now()
FROM public.relationships r
CROSS JOIN LATERAL (VALUES (r.user_a), (r.user_b)) AS m(user_id)
WHERE m.user_id IS NOT NULL
  AND EXISTS (SELECT 1 FROM auth.users au WHERE au.id = m.user_id)
ON CONFLICT (relationship_id, user_id) DO NOTHING;

-- The ticks read: a couple's ticked, live items, newest first.
CREATE INDEX IF NOT EXISTS planning_block_items_checked_idx
  ON public.planning_block_items (relationship_id, checked_at DESC)
  WHERE deleted_at IS NULL AND checked_at IS NOT NULL;

CREATE OR REPLACE FUNCTION public.list_planning_partner_ticks(p_relationship_id uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
DECLARE
  c_cap     constant int := 20;
  c_window  constant interval := interval '14 days';
  v_actor   uuid := public.planning_v2_actor(p_relationship_id);
  v_partner uuid;
  v_since   timestamptz;
  v_ticks   jsonb;
  v_count   int;
  v_until   timestamptz;
  v_name    text;
BEGIN
  SELECT CASE WHEN r.user_a = v_actor THEN r.user_b ELSE r.user_a END
  INTO v_partner
  FROM public.relationships r WHERE r.id = p_relationship_id;

  SELECT greatest(coalesce(max(s.seen_at), '-infinity'::timestamptz), now() - c_window)
  INTO v_since
  FROM public.planning_tick_seen s
  WHERE s.relationship_id = p_relationship_id AND s.user_id = v_actor;

  WITH m AS (
    SELECT i.id, i.text, e.id AS entry_id, e.title AS entry_title, i.checked_at
    FROM public.planning_block_items i
    JOIN public.relationships r ON r.id = i.relationship_id
    JOIN public.planning_blocks b
      ON b.id = i.block_id AND b.deleted_at IS NULL AND b.block_type = 'checklist'
    JOIN public.planning_entries e
      ON e.id = b.entry_id AND e.deleted_at IS NULL AND NOT e.is_template AND e.status = 'active'
    JOIN public.planning_categories c
      ON c.id = e.category_id AND c.deleted_at IS NULL AND c.hidden_at IS NULL
    WHERE i.relationship_id = p_relationship_id
      AND i.deleted_at IS NULL
      AND i.checked_at IS NOT NULL
      AND v_partner IS NOT NULL AND v_partner <> v_actor
      AND i.checked_by = v_partner
      AND i.checked_at > v_since
      AND (i.assigned_to IN (r.user_a, r.user_b) OR i.due_date IS NOT NULL
           OR c.seed_key IS NOT DISTINCT FROM 'todos')
  ), numbered AS (
    SELECT m.*, row_number() OVER (ORDER BY m.checked_at DESC, m.id) AS rn FROM m
  )
  SELECT
    coalesce(jsonb_agg(jsonb_build_object(
      'id', n.id, 'text', n.text, 'entry_id', n.entry_id,
      'entry_title', n.entry_title, 'checked_at', n.checked_at)
      ORDER BY n.rn) FILTER (WHERE n.rn <= c_cap), '[]'::jsonb),
    count(*),
    max(n.checked_at)
  INTO v_ticks, v_count, v_until
  FROM numbered n;

  SELECT CASE WHEN private.invite_first_name(u.id) IS NULL THEN NULL
              ELSE private.normalize_display_name(u.display_name) END
  INTO v_name
  FROM public.users u WHERE u.id = v_partner;

  RETURN jsonb_build_object(
    'ticks', v_ticks,
    'count', v_count,
    'partner_name', v_name,
    'until', v_until);
END;
$$;

CREATE OR REPLACE FUNCTION public.mark_planning_partner_ticks_seen(p_relationship_id uuid, p_until timestamptz)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_actor uuid := public.planning_v2_actor(p_relationship_id);
BEGIN
  IF p_until IS NULL THEN RETURN; END IF;
  INSERT INTO public.planning_tick_seen AS s (relationship_id, user_id, seen_at)
  VALUES (p_relationship_id, v_actor, least(p_until, now()))
  ON CONFLICT (relationship_id, user_id)
  DO UPDATE SET seen_at = greatest(s.seen_at, EXCLUDED.seen_at);
END;
$$;

COMMIT;
