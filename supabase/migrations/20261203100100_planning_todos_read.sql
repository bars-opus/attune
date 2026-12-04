-- Planning to-dos, the read
-- (docs/superpowers/plans/2026-12-03-planning-todos-reminders.md, Task 2).
--
-- list_planning_todos(rel): every open to-do across the couple's plans, for
-- the To-dos card and screen. A to-do (Decision 2) is an item in a live
-- checklist block that is unchecked, in an active, non-template,
-- non-deleted plan, in a non-deleted, non-hidden category (Recent's rule,
-- 20261015140000), with an owner or a due date. Expense lines are not
-- to-dos (they can't be ticked).
--
-- Ordered by due date (none last), then plan title, then the item's place;
-- capped at c_cap (200) with "truncated". Built in one query, no per-row
-- helpers (index planning_block_items_todo_idx). members: the same query as
-- planning_v2_entry_detail. Members of an active couple only
-- (planning_v2_actor: not_found for strangers, inactive otherwise).
-- Grants in 20261203100110_planning_todos_read_grants.sql.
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
    SELECT i.id, i.text, i.assigned_to, i.due_date, i.version, i.block_id, i.sort_key,
           e.id AS entry_id, e.title AS entry_title,
           c.id AS category_id, c.name, c.icon, c.color, c.seed_key
    FROM public.planning_block_items i
    JOIN public.planning_blocks b
      ON b.id = i.block_id AND b.deleted_at IS NULL AND b.block_type = 'checklist'
    JOIN public.planning_entries e
      ON e.id = b.entry_id AND e.deleted_at IS NULL AND NOT e.is_template AND e.status = 'active'
    JOIN public.planning_categories c
      ON c.id = e.category_id AND c.deleted_at IS NULL AND c.hidden_at IS NULL
    WHERE i.relationship_id = p_relationship_id
      AND i.deleted_at IS NULL AND i.checked_at IS NULL
      AND (i.assigned_to IS NOT NULL OR i.due_date IS NOT NULL)
    ORDER BY i.due_date ASC NULLS LAST, e.title, i.sort_key, i.id
    LIMIT c_cap + 1
  ), numbered AS (
    SELECT p.*, row_number() OVER (
             ORDER BY p.due_date ASC NULLS LAST, p.entry_title, p.sort_key, p.id) AS rn
    FROM page p
  )
  SELECT
    coalesce(jsonb_agg(jsonb_build_object(
      'id', n.id, 'text', n.text, 'assigned_to', n.assigned_to, 'due_date', n.due_date,
      'version', n.version, 'block_id', n.block_id, 'entry_id', n.entry_id,
      'entry_title', n.entry_title,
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

COMMIT;
