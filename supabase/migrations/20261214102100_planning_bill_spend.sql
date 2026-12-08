-- Home & bills v2, Task 5 (docs/superpowers/plans/2026-12-08-home-bills.md):
-- what went on bills in a period, for the Spent tab.
--
-- get_planning_bill_spend(block, from, to): per line and currency, the sum
-- of its paid bill periods and top-ups whose day (planning_item_occurrences
-- .due_date) falls in [from, to], plus one-off lines (no repeat, not a
-- top-up) ticked in range by the caller's local day, with who paid what.
-- Unpaid lines never count; a deleted bill's past payments still do (they
-- happened); a deleted one-off doesn't (removing it removes the spend).
-- Members only; Expenses blocks only; at most 366 days.
BEGIN;

CREATE OR REPLACE FUNCTION public.get_planning_bill_spend(p_block_id uuid, p_from date, p_to date)
RETURNS jsonb
LANGUAGE plpgsql
STABLE SECURITY DEFINER
SET search_path TO 'public'
AS $function$
DECLARE v_b public.planning_blocks; v_actor uuid; v_tz text;
BEGIN
  SELECT * INTO v_b FROM public.planning_blocks WHERE id = p_block_id AND deleted_at IS NULL;
  IF v_b.id IS NULL OR v_b.block_type <> 'expenses' THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_actor := public.planning_v2_actor(v_b.relationship_id);
  IF p_from IS NULL OR p_to IS NULL OR p_to < p_from OR p_to - p_from > 366 THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"range"}');
  END IF;
  v_tz := coalesce(public.notification_recipient_tz(v_actor), 'UTC');
  RETURN jsonb_build_object('lines', coalesce((
    WITH paid AS (
      SELECT o.item_id, coalesce(o.currency, i.currency)::text AS currency, o.amount_minor AS minor, o.paid_by
      FROM public.planning_item_occurrences o
      JOIN public.planning_block_items i ON i.id = o.item_id
      WHERE i.block_id = v_b.id AND o.amount_minor IS NOT NULL
        AND o.due_date BETWEEN p_from AND p_to
      UNION ALL
      SELECT i.id, i.currency::text, i.amount_minor, i.paid_by
      FROM public.planning_block_items i
      WHERE i.block_id = v_b.id AND i.deleted_at IS NULL AND i.repeat_rule IS NULL AND NOT i.topup
        AND i.checked_at IS NOT NULL AND i.amount_minor IS NOT NULL
        AND (i.checked_at AT TIME ZONE v_tz)::date BETWEEN p_from AND p_to
    ),
    by_payer AS (
      SELECT item_id, currency, paid_by, sum(minor) AS minor
      FROM paid WHERE currency IS NOT NULL GROUP BY item_id, currency, paid_by
    ),
    lines AS (
      SELECT p.item_id, p.currency, sum(p.minor) AS minor,
             coalesce(jsonb_object_agg(p.paid_by, p.minor) FILTER (WHERE p.paid_by IS NOT NULL), '{}'::jsonb) AS by
      FROM by_payer p GROUP BY p.item_id, p.currency
    )
    SELECT jsonb_agg(jsonb_build_object('item_id', l.item_id, 'text', coalesce(i.text, ''),
             'currency', l.currency, 'minor', l.minor, 'by', l.by)
           ORDER BY l.minor DESC, i.text, l.item_id)
    FROM lines l JOIN public.planning_block_items i ON i.id = l.item_id), '[]'::jsonb));
END;
$function$;

COMMIT;
