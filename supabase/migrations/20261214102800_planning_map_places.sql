-- Memories Round 2 (docs/superpowers/plans/2026-12-07-memories-video-calendar-map.md;
-- owner 2026-12-07: "add the date item itself"). The calendar already lists
-- each dated plan and opens it; its rows now carry the category's seed key so
-- a date night or a trip shows as one. The couple map gets each placed date
-- night (its Where) and trip (its Destination) as a pin that opens the plan
-- (trips too, owner 2026-12-07). Server and app ship together (pre-launch).
BEGIN;

DROP FUNCTION IF EXISTS public.list_planning_calendar_entries(uuid, date, date);
CREATE FUNCTION public.list_planning_calendar_entries(p_relationship_id uuid, p_start_date date, p_end_date date)
 RETURNS TABLE(entry_kind text, entry_id uuid, item_id uuid, entry_date date, title text, is_complete boolean,
               category_key text)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
  PERFORM public.planning_v2_actor(p_relationship_id);
  IF p_start_date IS NULL OR p_end_date IS NULL OR p_end_date < p_start_date OR p_end_date - p_start_date > 42 THEN
    RAISE EXCEPTION 'Calendar range must be at most 42 days';
  END IF;

  RETURN QUERY
  SELECT 'date'::text, e.id, NULL::uuid, d::date, e.title, false, c.seed_key
  FROM public.planning_blocks b
  JOIN public.planning_entries e ON e.id = b.entry_id
  LEFT JOIN public.planning_categories c ON c.id = e.category_id
  CROSS JOIN LATERAL generate_series(
    greatest(b.date_start, p_start_date), least(coalesce(b.date_end, b.date_start), p_end_date), interval '1 day') d
  WHERE b.relationship_id = p_relationship_id AND b.block_type = 'date' AND b.deleted_at IS NULL
    AND b.date_start IS NOT NULL AND b.date_start <= p_end_date AND coalesce(b.date_end, b.date_start) >= p_start_date
    AND e.deleted_at IS NULL AND NOT e.is_template
  UNION ALL
  SELECT 'item'::text, e.id, i.id, i.due_date, i.text, i.checked_at IS NOT NULL, c.seed_key
  FROM public.planning_block_items i
  JOIN public.planning_blocks b ON b.id = i.block_id
  JOIN public.planning_entries e ON e.id = b.entry_id
  LEFT JOIN public.planning_categories c ON c.id = e.category_id
  WHERE i.relationship_id = p_relationship_id AND i.deleted_at IS NULL
    AND i.due_date BETWEEN p_start_date AND p_end_date
    AND b.deleted_at IS NULL AND e.deleted_at IS NULL AND NOT e.is_template;
END;
$function$;

-- Each live date night and trip with a placed Place block (its Where /
-- Destination, else its first),
-- newest date first; undated ones last. The map draws a pin there (a heart
-- or a plane); a tap opens the plan.
CREATE OR REPLACE FUNCTION public.list_planning_map_places(p_relationship_id uuid)
 RETURNS TABLE(entry_id uuid, title text, date_start date, lat double precision, lng double precision, place_name text,
               category_key text)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
  PERFORM public.planning_v2_actor(p_relationship_id);
  RETURN QUERY
  SELECT e.id, e.title, d.date_start, (p.payload ->> 'lat')::double precision, (p.payload ->> 'lng')::double precision,
         p.payload ->> 'name', c.seed_key
  FROM public.planning_entries e
  JOIN public.planning_categories c ON c.id = e.category_id AND c.seed_key IN ('date_nights', 'trips')
                                   AND c.deleted_at IS NULL
  CROSS JOIN LATERAL (
    SELECT b.payload FROM public.planning_blocks b
     WHERE b.entry_id = e.id AND b.block_type = 'place' AND b.deleted_at IS NULL
       AND jsonb_typeof(b.payload -> 'lat') = 'number' AND jsonb_typeof(b.payload -> 'lng') = 'number'
     -- The trip's Destination / the night's Where, as the app's See on map.
     ORDER BY coalesce(b.payload ->> 'title' IN ('Destination', 'Where'), false) DESC, b.sort_key, b.id LIMIT 1) p
  LEFT JOIN LATERAL (
    SELECT b.date_start FROM public.planning_blocks b
     WHERE b.entry_id = e.id AND b.block_type = 'date' AND b.deleted_at IS NULL
     ORDER BY b.sort_key, b.id LIMIT 1) d ON true
  -- Plans only: never the date ideas list (purpose 'date_ideas').
  WHERE e.relationship_id = p_relationship_id AND e.deleted_at IS NULL AND NOT e.is_template AND e.purpose IS NULL
  ORDER BY d.date_start DESC NULLS LAST, e.id
  LIMIT 500;
END;
$function$;

COMMIT;
