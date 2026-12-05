-- Planning: the To-dos "Done" tab, the server
-- (docs/superpowers/plans/2026-12-04-todos-done-tab-tick-sequence.md, Phase 1).
--
-- list_planning_done_todos(p_relationship_id): the couple's to-dos ticked in
-- the last 30 days, both partners' ticks, newest first (checked_at DESC, id),
-- up to 100 with truncated. NEVER writes.
--
-- The to-do rule and joins are list_planning_todos's (20261203400000
-- section 9) for checklists: a live, non-deleted item in a non-deleted
-- checklist block of a live plan (not deleted, not a template, status
-- active) in a live category (not deleted, not hidden), that has a member
-- owner, or a due date, or sits in the couple's To-dos starter category
-- (seed_key 'todos'). Checklist only: bills (expenses lines) never appear.
-- The two disjoint branches of list_planning_todos collapse into one
-- predicate here, because both read the ticked rows through the same index.
--
-- Shape: as list_planning_todos (kind is always 'todo'; assigned_to is the
-- owner when a member, else null; in_todos_category; the category object;
-- the same members list) plus checked_at and checked_by (null when the
-- ticker is not a member of the couple).
--
-- Index: planning_block_items_checked_idx (relationship_id, checked_at DESC)
-- WHERE deleted_at IS NULL AND checked_at IS NOT NULL, made by
-- 20261204100000_planning_partner_ticks.sql, already serves this read; no
-- new index.
-- Grants in 20261204200010_planning_done_todos_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE OR REPLACE FUNCTION public.list_planning_done_todos(p_relationship_id uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
DECLARE
  c_cap     constant int := 100;
  c_window  constant interval := interval '30 days';
  v_todos   jsonb;
  v_n       int;
  v_members jsonb;
BEGIN
  PERFORM public.planning_v2_actor(p_relationship_id);

  WITH page AS (
    SELECT i.id, i.text,
           -- list_planning_todos's rule: a member, else null (unassigned).
           CASE WHEN i.assigned_to IN (r.user_a, r.user_b) THEN i.assigned_to END AS assigned_to,
           i.due_date, i.version, i.block_id, e.id AS entry_id, e.title AS entry_title,
           c.seed_key IS NOT DISTINCT FROM 'todos' AS in_todos_category,
           i.checked_at,
           CASE WHEN i.checked_by IN (r.user_a, r.user_b) THEN i.checked_by END AS checked_by,
           c.id AS category_id, c.name, c.icon, c.color, c.seed_key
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
      AND i.checked_at IS NOT NULL                                  -- planning_block_items_checked_idx
      AND i.checked_at > now() - c_window
      AND (i.assigned_to IN (r.user_a, r.user_b) OR i.due_date IS NOT NULL
           OR c.seed_key IS NOT DISTINCT FROM 'todos')
    ORDER BY i.checked_at DESC, i.id
    LIMIT c_cap + 1
  ), numbered AS (
    SELECT p.*, row_number() OVER (ORDER BY p.checked_at DESC, p.id) AS rn FROM page p
  )
  SELECT
    coalesce(jsonb_agg(jsonb_build_object(
      'id', n.id, 'kind', 'todo', 'text', n.text, 'assigned_to', n.assigned_to,
      'due_date', n.due_date, 'version', n.version, 'block_id', n.block_id,
      'entry_id', n.entry_id, 'entry_title', n.entry_title,
      'in_todos_category', n.in_todos_category,
      'checked_at', n.checked_at, 'checked_by', n.checked_by,
      'category', jsonb_build_object('id', n.category_id, 'name', n.name, 'icon', n.icon,
                                     'color', n.color, 'seed_key', n.seed_key))
      ORDER BY n.rn) FILTER (WHERE n.rn <= c_cap), '[]'::jsonb),
    count(*)
  INTO v_todos, v_n
  FROM numbered n;

  -- The same members list as list_planning_todos (the app's PlanningMember).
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

COMMIT;
