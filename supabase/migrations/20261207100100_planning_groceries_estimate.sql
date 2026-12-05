-- Planning workspace Round 3, Task 2 (plan
-- docs/superpowers/plans/2026-12-05-planning-workspace-round3.md): a budget
-- counts a shopping list (checklist, mode 'groceries') as its Estimated
-- total: Σ round(price × coalesce(quantity, 1)) of the open items, by
-- currency. New budgets in a plan with one shopping list and no Expenses
-- block are linked to it; existing ones are linked here.
-- planning_v2_block_computed re-created from its live definition.

CREATE OR REPLACE FUNCTION public.planning_v2_block_computed(p_block planning_blocks)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT CASE p_block.block_type
  WHEN 'budget' THEN (
    -- What it counts: the linked Expenses or table block when that is live
    -- and in THIS plan, else every Expenses block in the plan.
    WITH src AS (
      SELECT s.id, s.block_type, s.payload FROM public.planning_blocks s
      WHERE public.planning_v2_is_uuid(p_block.payload -> 'source_block_id')
        AND s.id = (p_block.payload ->> 'source_block_id')::uuid
        AND s.entry_id = p_block.entry_id AND s.deleted_at IS NULL
        AND (s.block_type IN ('expenses', 'table', 'wishlist')
             -- A shopping list: its Estimated total (Round 3).
             OR (s.block_type = 'checklist' AND s.payload ->> 'mode' = 'groceries'))),
    -- Before a target is set the budget has no currency: the plan's counts.
    cur AS (
      SELECT coalesce(p_block.target_currency, e.currency) AS budget_currency, e.currency AS plan_currency
      FROM public.planning_entries e WHERE e.id = p_block.entry_id),
    spent AS (
      SELECT i.currency, sum(i.amount_minor) AS minor
      FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
      WHERE b.entry_id = p_block.entry_id AND b.block_type = 'expenses' AND b.deleted_at IS NULL
        AND i.deleted_at IS NULL AND i.amount_minor IS NOT NULL
        AND (NOT EXISTS (SELECT 1 FROM src) OR b.id IN (SELECT id FROM src WHERE block_type = 'expenses'))
      GROUP BY i.currency
      UNION ALL
      -- A table: every money cell (minor units, the plan's currency).
      SELECT (SELECT plan_currency FROM cur), sum((i.cells ->> col.k)::numeric)
      FROM src
      JOIN public.planning_block_items i ON i.block_id = src.id AND i.deleted_at IS NULL
      CROSS JOIN LATERAL (
        SELECT c ->> 'key' AS k FROM jsonb_array_elements(src.payload -> 'columns') c
        WHERE c ->> 'type' = 'money') col
      WHERE src.block_type = 'table' AND jsonb_typeof(i.cells -> col.k) = 'number'
      HAVING count(*) > 0
      UNION ALL
      -- A Wishlist: only what the viewer is giving (their claims and ideas).
      SELECT (SELECT plan_currency FROM cur), public.planning_v2_wish_gifts(src.id)
      FROM src WHERE src.block_type = 'wishlist'
      UNION ALL
      -- A shopping list: each open item's price × quantity, rounded per item.
      SELECT i.currency, sum(round(i.amount_minor * coalesce(i.quantity, 1)))
      FROM src JOIN public.planning_block_items i ON i.block_id = src.id
      WHERE src.block_type = 'checklist' AND i.deleted_at IS NULL AND i.checked_at IS NULL
        AND i.amount_minor IS NOT NULL
      GROUP BY i.currency),
    totals AS (SELECT currency, sum(minor)::bigint AS minor FROM spent GROUP BY currency)
    SELECT jsonb_build_object(
      'spent_minor', coalesce((SELECT minor FROM totals WHERE currency = (SELECT budget_currency FROM cur)), 0),
      'other_currencies', coalesce((
        SELECT jsonb_agg(jsonb_build_object('currency', currency, 'minor', minor) ORDER BY currency)
        FROM totals WHERE currency IS DISTINCT FROM (SELECT budget_currency FROM cur)), '[]'::jsonb),
      'source', coalesce((SELECT CASE WHEN block_type = 'checklist' THEN 'groceries' ELSE block_type END FROM src), 'all'),
      'source_block_id', (SELECT id FROM src)))
  WHEN 'wishlist' THEN jsonb_build_object(
    'currency', (SELECT currency FROM public.planning_entries WHERE id = p_block.entry_id),
    'gifts_minor', public.planning_v2_wish_gifts(p_block.id))
  -- date_block_id: the Date block it counts to (null while there is none).
  WHEN 'countdown' THEN jsonb_build_object('target_date', public.planning_v2_countdown_target(p_block),
    'date_block_id', public.planning_v2_countdown_date_block(p_block))
  WHEN 'progress' THEN
    CASE WHEN p_block.payload ->> 'mode' = 'checklist' THEN (
      -- checklist_block_id: the checklist it tracks (null while there is none).
      SELECT jsonb_build_object('mode', 'checklist',
               'done', count(*) FILTER (WHERE i.checked_at IS NOT NULL), 'total', count(*),
               'checklist_block_id', public.planning_v2_progress_checklist(p_block))
             || public.planning_v2_progress_pace(p_block)
      FROM public.planning_block_items i
      WHERE i.block_id = public.planning_v2_progress_checklist(p_block) AND i.deleted_at IS NULL)
    ELSE (
      SELECT jsonb_build_object('mode', 'numeric', 'current', coalesce(sum(i.amount_minor), 0))
             || public.planning_v2_progress_pace(p_block)
      FROM public.planning_block_items i WHERE i.block_id = p_block.id AND i.deleted_at IS NULL)
    END
  ELSE NULL END;
$function$;

-- The one shopping list a budget in this plan should count (NULL: none or
-- several, or the plan has an Expenses block).
CREATE OR REPLACE FUNCTION public.planning_v2_only_grocery_list(p_entry_id uuid)
RETURNS uuid LANGUAGE sql STABLE SET search_path = public AS $$
  SELECT CASE WHEN EXISTS (SELECT 1 FROM public.planning_blocks x
                           WHERE x.entry_id = p_entry_id AND x.block_type = 'expenses' AND x.deleted_at IS NULL)
              THEN NULL
              ELSE (SELECT min(g.id::text)::uuid FROM public.planning_blocks g
                    WHERE g.entry_id = p_entry_id AND g.block_type = 'checklist'
                      AND g.payload ->> 'mode' = 'groceries' AND g.deleted_at IS NULL
                    HAVING count(*) = 1) END;
$$;

CREATE OR REPLACE FUNCTION public.planning_v2_link_budget_to_groceries()
RETURNS trigger LANGUAGE plpgsql SET search_path = public AS $$
DECLARE v_only uuid;
BEGIN
  IF NEW.block_type = 'budget' AND NOT (NEW.payload ? 'source_block_id') THEN
    v_only := public.planning_v2_only_grocery_list(NEW.entry_id);
    IF v_only IS NOT NULL THEN
      NEW.payload := NEW.payload || jsonb_build_object('source_block_id', v_only);
    END IF;
  END IF;
  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS planning_blocks_link_budget_to_groceries ON public.planning_blocks;
CREATE TRIGGER planning_blocks_link_budget_to_groceries
  BEFORE INSERT ON public.planning_blocks
  FOR EACH ROW EXECUTE FUNCTION public.planning_v2_link_budget_to_groceries();

-- Existing budgets with no source in a plan with one shopping list (re-runnable).
CREATE OR REPLACE FUNCTION public.planning_v2_link_grocery_budgets()
RETURNS int LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_n int;
BEGIN
  UPDATE public.planning_blocks b
     SET payload = b.payload || jsonb_build_object('source_block_id', public.planning_v2_only_grocery_list(b.entry_id)),
         version = b.version + 1
   WHERE b.block_type = 'budget' AND b.deleted_at IS NULL AND NOT (b.payload ? 'source_block_id')
     AND public.planning_v2_only_grocery_list(b.entry_id) IS NOT NULL;
  GET DIAGNOSTICS v_n = ROW_COUNT;
  RETURN v_n;
END $$;

SELECT public.planning_v2_link_grocery_budgets();
