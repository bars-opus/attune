-- Planning workspace Round 5, Task 7
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round5.md):
-- the item object carries counts_for, so a habit mark's row can say the day
-- it counts for ("Ama - Tue, 2 Dec"). Re-created from its live definition.
BEGIN;

CREATE OR REPLACE FUNCTION public.planning_v2_item_object(p_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT jsonb_build_object(
    'id', i.id, 'sort_key', i.sort_key, 'text', i.text, 'section', i.section,
    'checked_at', i.checked_at, 'checked_by', i.checked_by,
    'assigned_to', i.assigned_to, 'due_date', i.due_date, 'version', i.version,
    'amount_minor', i.amount_minor, 'currency', i.currency, 'paid_by', i.paid_by,
    'split_share_minor', i.split_share_minor, 'cells', i.cells,
    'date_start', i.date_start, 'date_end', i.date_end, 'created_by', i.created_by,
    'created_at', i.created_at,
    'notes', i.notes, 'quantity', i.quantity, 'unit', i.unit,
    'important', i.important, 'subitems', i.subitems,
    'asked_by', i.asked_by, 'ask_state', i.ask_state, 'ask_note', i.ask_note,
    'cheered_by', coalesce((SELECT array_agg(c.user_id ORDER BY c.created_at)
                              FROM public.planning_item_cheers c WHERE c.item_id = i.id), '{}'::uuid[]),
    'repeat_rule', i.repeat_rule,
    'last_done', (SELECT jsonb_build_object('by', o.done_by, 'at', o.done_at)
                    FROM public.planning_item_occurrences o WHERE o.item_id = i.id
                   ORDER BY o.done_at DESC, o.id LIMIT 1),
    'reminder', i.reminder,
    'reminder_time', to_char(i.reminder_time, 'HH24:MI'),
    'url', i.url, 'link_preview', i.link_preview,
    -- Round 5: the day a habit mark counts for (NULL on every other item).
    'counts_for', i.counts_for,
    'wish_owner', i.wish_owner, 'wish_given_at', i.wish_given_at,
    'claimed_by_me', EXISTS (SELECT 1 FROM public.planning_wish_claims w
                             WHERE w.item_id = i.id AND w.claimer = auth.uid()))
  FROM public.planning_block_items i WHERE i.id = p_id;
$function$;

COMMIT;
