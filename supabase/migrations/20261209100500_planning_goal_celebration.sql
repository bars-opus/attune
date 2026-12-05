-- Planning workspace Round 5, Task 6
-- (docs/superpowers/plans/2026-12-05-planning-workspace-round5.md):
-- reaching a goal celebrates for each of you once. The entry object gains
-- celebrated_at and celebration_seen (for the reader);
-- mark_planning_goal_celebration_seen records it per person, so a second
-- phone doesn't celebrate again. Goals celebrated before this round are
-- marked seen for both (no replay). The quiet path (Spec 7) marks both seen:
-- nothing now, nothing later. planning_v2_maybe_celebrate and
-- planning_v2_entry_object are re-created from their live definitions.
BEGIN;

CREATE TABLE IF NOT EXISTS public.planning_goal_celebration_seen (
  entry_id uuid NOT NULL REFERENCES public.planning_entries (id) ON DELETE CASCADE,
  user_id  uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  seen_at  timestamptz NOT NULL DEFAULT clock_timestamp(),
  PRIMARY KEY (entry_id, user_id)
);
ALTER TABLE public.planning_goal_celebration_seen ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.planning_v2_maybe_celebrate(p_entry_id uuid, p_actor uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE v_entry public.planning_entries; v_seed text;
BEGIN
  SELECT * INTO v_entry FROM public.planning_entries WHERE id = p_entry_id;
  SELECT seed_key INTO v_seed FROM public.planning_categories WHERE id = v_entry.category_id;
  IF v_entry.id IS NULL OR v_entry.celebrated_at IS NOT NULL OR v_entry.is_template OR v_seed IS DISTINCT FROM 'goals'
     OR p_actor IS NULL THEN
    RETURN;
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.planning_blocks b, LATERAL (SELECT public.planning_v2_block_computed(b) AS c) x
    WHERE b.entry_id = p_entry_id AND b.block_type = 'progress' AND b.deleted_at IS NULL
      AND coalesce(b.payload ->> 'mode', 'numeric') <> 'habit'   -- Round 5: a habit never reaches
      AND CASE WHEN x.c ->> 'mode' = 'checklist'
               THEN (x.c ->> 'total')::int > 0 AND (x.c ->> 'done')::int = (x.c ->> 'total')::int
               ELSE coalesce(b.target_minor, 0) > 0 AND (x.c ->> 'current')::bigint >= b.target_minor END) THEN
    RETURN;
  END IF;
  -- Spec 7 (B9, A9; plan review I1): no goal notice while either member is
  -- quiet (it is shared, so it goes for both and says nothing about who),
  -- and none later either: the goal counts as celebrated.
  IF EXISTS (SELECT 1 FROM public.relationships r
             WHERE r.id = v_entry.relationship_id
               AND (public.user_is_quiet(r.user_a) OR public.user_is_quiet(r.user_b))) THEN
    UPDATE public.planning_entries SET celebrated_at = clock_timestamp() WHERE id = p_entry_id;
    -- Round 5: and no celebration in the app later, for either of you.
    INSERT INTO public.planning_goal_celebration_seen (entry_id, user_id)
    SELECT p_entry_id, u FROM public.relationships r, unnest(ARRAY[r.user_a, r.user_b]) u
    WHERE r.id = v_entry.relationship_id AND u IS NOT NULL
    ON CONFLICT DO NOTHING;
    RETURN;
  END IF;
  INSERT INTO public.messages (id, relationship_id, sender_id, client_message_id, content,
                               is_system_notice, message_analysis_skipped, source, created_at)
  VALUES (gen_random_uuid(), v_entry.relationship_id, p_actor, gen_random_uuid(),
          '🎉 Goal reached: ' || v_entry.title, true, true, 'native', clock_timestamp());
  UPDATE public.planning_entries SET celebrated_at = clock_timestamp() WHERE id = p_entry_id;
END;
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_entry_object(p_entry_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT jsonb_build_object(
    'id', e.id, 'category_id', e.category_id, 'category_name', c.name,
    'category_seed_key', c.seed_key, 'is_template', e.is_template, 'title', e.title,
    'status', e.status, 'currency', e.currency, 'cover_path', e.cover_path,
    'pinned_at', e.pinned_at,
    'split', CASE WHEN e.split_enabled THEN jsonb_build_object(
               'settled_at', e.split_settled_at,
               'balances', public.planning_v2_split_balances(e.id))
             ELSE 'null'::jsonb END,
    -- Round 5: a reached goal, and whether the reader has seen it celebrated.
    'celebrated_at', e.celebrated_at,
    'celebration_seen', EXISTS (SELECT 1 FROM public.planning_goal_celebration_seen s
                                WHERE s.entry_id = e.id AND s.user_id = auth.uid()),
    'last_activity_at', e.last_activity_at, 'created_at', e.created_at, 'updated_at', e.updated_at)
  FROM public.planning_entries e JOIN public.planning_categories c ON c.id = e.category_id
  WHERE e.id = p_entry_id;
$function$;

-- Every goal already celebrated counts as seen by both members.
CREATE OR REPLACE FUNCTION public.planning_v2_backfill_celebration_seen()
RETURNS int LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_n int;
BEGIN
  INSERT INTO public.planning_goal_celebration_seen (entry_id, user_id)
  SELECT e.id, u FROM public.planning_entries e
  JOIN public.relationships r ON r.id = e.relationship_id
  CROSS JOIN LATERAL unnest(ARRAY[r.user_a, r.user_b]) u
  WHERE e.celebrated_at IS NOT NULL AND u IS NOT NULL
  ON CONFLICT DO NOTHING;
  GET DIAGNOSTICS v_n = ROW_COUNT;
  RETURN v_n;
END;
$$;

DO $$
BEGIN
  RAISE NOTICE 'planning_goal_celebration: % seen rows backfilled', public.planning_v2_backfill_celebration_seen();
END $$;

-- The reader has seen this goal's celebration. A no-op until it is reached.
CREATE OR REPLACE FUNCTION public.mark_planning_goal_celebration_seen(p_entry_id uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_e public.planning_entries; v_actor uuid;
BEGIN
  SELECT * INTO v_e FROM public.planning_entries WHERE id = p_entry_id AND deleted_at IS NULL;
  IF v_e.id IS NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_actor := public.planning_v2_actor(v_e.relationship_id);
  IF v_e.celebrated_at IS NULL THEN RETURN; END IF;
  INSERT INTO public.planning_goal_celebration_seen (entry_id, user_id)
  VALUES (p_entry_id, v_actor) ON CONFLICT DO NOTHING;
END;
$$;

COMMIT;
