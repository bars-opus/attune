-- Planning workspace Round 1, Task 9: the To-dos read carries each
-- item's details (docs/superpowers/plans/2026-12-04-planning-workspace-round1.md).
--
-- list_planning_todos merges planning_v2_item_object into every row (the
-- To-dos fields win: its owner rule, kind, plan and category), so the
-- To-dos row shows the same meta line as the checklist: repeat, notes,
-- sub-steps, Ask. Otherwise unchanged (copied from
-- 20261203400000_planning_personalised_starters.sql).
-- Grants in 20261205100610_planning_todos_item_details_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE OR REPLACE FUNCTION public.list_planning_todos(p_relationship_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $$
DECLARE
  c_cap constant int := 200;
  v_todos jsonb;
  v_n int;
  v_members jsonb;
BEGIN
  PERFORM public.planning_v2_actor(p_relationship_id);

  WITH cand AS (
    SELECT i.id, i.text, i.assigned_to AS raw_assigned, i.due_date, i.version, i.block_id, i.sort_key,
           b.block_type, e.id AS entry_id, e.title AS entry_title,
           c.id AS category_id, c.name, c.icon, c.color, c.seed_key, false AS in_todos_category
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
      AND NOT (b.block_type = 'checklist' AND c.seed_key IS NOT DISTINCT FROM 'todos')
    UNION ALL
    SELECT i.id, i.text, i.assigned_to, i.due_date, i.version, i.block_id, i.sort_key,
           b.block_type, e.id, e.title,
           c.id, c.name, c.icon, c.color, c.seed_key, true
    FROM public.planning_categories c
    JOIN public.planning_entries e
      ON e.category_id = c.id AND e.deleted_at IS NULL AND NOT e.is_template AND e.status = 'active'
    JOIN public.planning_blocks b
      ON b.entry_id = e.id AND b.deleted_at IS NULL AND b.block_type = 'checklist'
    JOIN public.planning_block_items i
      ON i.block_id = b.id AND i.deleted_at IS NULL AND i.checked_at IS NULL
    WHERE c.relationship_id = p_relationship_id AND c.seed_key = 'todos'
      AND c.deleted_at IS NULL AND c.hidden_at IS NULL
  ), page AS (
    SELECT x.id, x.text,
           -- The job's recipient rule: a member, else both (unassigned).
           CASE WHEN x.raw_assigned IN (r.user_a, r.user_b) THEN x.raw_assigned END AS assigned_to,
           x.due_date, x.version, x.block_id, x.sort_key,
           CASE WHEN x.block_type = 'expenses' THEN 'bill' ELSE 'todo' END AS kind,
           x.entry_id, x.entry_title, x.category_id, x.name, x.icon, x.color, x.seed_key,
           x.in_todos_category
    FROM cand x JOIN public.relationships r ON r.id = p_relationship_id
    ORDER BY x.due_date ASC NULLS LAST, x.entry_title, x.sort_key, x.id
    LIMIT c_cap + 1
  ), numbered AS (
    SELECT p.*, row_number() OVER (
             ORDER BY p.due_date ASC NULLS LAST, p.entry_title, p.sort_key, p.id) AS rn
    FROM page p
  )
  SELECT
    -- The item object first (notes, steps, repeat, ask, cheers...), then
    -- the To-dos fields over it (its owner rule, kind, plan and category).
    coalesce(jsonb_agg(public.planning_v2_item_object(n.id) || jsonb_build_object(
      'id', n.id, 'kind', n.kind, 'text', n.text, 'assigned_to', n.assigned_to,
      'due_date', n.due_date, 'version', n.version, 'block_id', n.block_id,
      'entry_id', n.entry_id, 'entry_title', n.entry_title,
      'in_todos_category', n.in_todos_category,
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
