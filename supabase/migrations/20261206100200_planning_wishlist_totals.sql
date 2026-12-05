-- Planning workspace Round 2, Task 3: totals that count only your own gifts
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round2.md).
--
-- planning_v2_wish_gifts(block): what the CALLER is giving from a Wishlist —
-- the prices of the wishes they claimed (Given included) plus their own
-- ideas, in the plan's currency. A Wishlist's computed figure is that, and
-- a Budget that follows a Wishlist counts exactly that: the wisher's budget
-- never sums a hidden claim on their own wishes.
-- A new Budget in a plan with one Wishlist and no Expenses follows the
-- Wishlist (template plans included); existing ones are linked once below.
-- Grants in 20261206100210_planning_wishlist_totals_grants.sql.
BEGIN;
SET LOCAL lock_timeout = '5s';

CREATE OR REPLACE FUNCTION public.planning_v2_wish_gifts(p_block_id uuid)
RETURNS bigint LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT coalesce((SELECT sum(i.amount_minor)
                     FROM public.planning_wish_claims c
                     JOIN public.planning_block_items i ON i.id = c.item_id
                    WHERE i.block_id = p_block_id AND i.deleted_at IS NULL AND c.claimer = auth.uid()), 0)
       + coalesce((SELECT sum(d.amount_minor) FROM public.planning_wish_ideas d
                    WHERE d.block_id = p_block_id AND d.author = auth.uid()), 0);
$$;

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
        AND s.block_type IN ('expenses', 'table', 'wishlist')),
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
      FROM src WHERE src.block_type = 'wishlist'),
    totals AS (SELECT currency, sum(minor)::bigint AS minor FROM spent GROUP BY currency)
    SELECT jsonb_build_object(
      'spent_minor', coalesce((SELECT minor FROM totals WHERE currency = (SELECT budget_currency FROM cur)), 0),
      'other_currencies', coalesce((
        SELECT jsonb_agg(jsonb_build_object('currency', currency, 'minor', minor) ORDER BY currency)
        FROM totals WHERE currency IS DISTINCT FROM (SELECT budget_currency FROM cur)), '[]'::jsonb),
      'source', coalesce((SELECT block_type FROM src), 'all'),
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

CREATE OR REPLACE FUNCTION public.planning_v2_link_budget_to_wishlist()
RETURNS trigger LANGUAGE plpgsql SET search_path = public AS $$
DECLARE v_only uuid;
BEGIN
  IF NEW.block_type = 'budget' AND NOT (NEW.payload ? 'source_block_id')
     AND NOT EXISTS (SELECT 1 FROM public.planning_blocks x
                     WHERE x.entry_id = NEW.entry_id AND x.block_type = 'expenses' AND x.deleted_at IS NULL) THEN
    SELECT min(w.id::text)::uuid INTO v_only FROM public.planning_blocks w
    WHERE w.entry_id = NEW.entry_id AND w.block_type = 'wishlist' AND w.deleted_at IS NULL
    HAVING count(*) = 1;
    IF v_only IS NOT NULL THEN
      NEW.payload := NEW.payload || jsonb_build_object('source_block_id', v_only);
    END IF;
  END IF;
  RETURN NEW;
END;
$$;
CREATE TRIGGER planning_blocks_link_budget_to_wishlist
  BEFORE INSERT ON public.planning_blocks
  FOR EACH ROW EXECUTE FUNCTION public.planning_v2_link_budget_to_wishlist();

-- One-time: existing budgets beside a lone Wishlist (and no Expenses).
UPDATE public.planning_blocks bud
SET payload = bud.payload || jsonb_build_object('source_block_id', w.id), version = bud.version + 1
FROM public.planning_blocks w
WHERE bud.block_type = 'budget' AND bud.deleted_at IS NULL AND NOT (bud.payload ? 'source_block_id')
  AND w.entry_id = bud.entry_id AND w.block_type = 'wishlist' AND w.deleted_at IS NULL
  AND NOT EXISTS (SELECT 1 FROM public.planning_blocks x
                  WHERE x.entry_id = bud.entry_id AND x.block_type = 'expenses' AND x.deleted_at IS NULL)
  AND (SELECT count(*) FROM public.planning_blocks y
       WHERE y.entry_id = bud.entry_id AND y.block_type = 'wishlist' AND y.deleted_at IS NULL) = 1;

COMMIT;
