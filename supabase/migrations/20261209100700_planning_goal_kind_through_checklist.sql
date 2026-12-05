-- Planning workspace Round 5, final review I1: "Finish steps" (checklist
-- mode) was a way round the progress guard — money -> checklist -> habit
-- read a GHS 5,000 contribution as "500000 this week". A progress block's
-- own contributions now keep their kind through checklist mode: going to
-- checklist keeps the previous unit in the payload, and the guard compares
-- the kind of the contributions (habit, or numeric-<unit>; checklist counts
-- as numeric-<unit>, count when none), refusing money <-> anything else while
-- live contributions exist. Re-created from the live definition
-- (20261209100000); only the kind derivation and the unit carry change.
CREATE OR REPLACE FUNCTION public.planning_v2_progress_guard()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_new text;
  v_old text;
BEGIN
  IF TG_OP = 'UPDATE' THEN
    -- Into checklist mode without a unit: the contributions keep theirs.
    IF NEW.payload ->> 'mode' = 'checklist' AND NOT (NEW.payload ? 'unit') AND OLD.payload ? 'unit' THEN
      NEW.payload := NEW.payload || jsonb_build_object('unit', OLD.payload -> 'unit');
    END IF;
    v_old := CASE WHEN OLD.payload ->> 'mode' = 'habit' THEN 'habit'
             ELSE 'numeric-' || coalesce(OLD.payload ->> 'unit', 'count') END;
    v_new := CASE WHEN NEW.payload ->> 'mode' = 'habit' THEN 'habit'
             ELSE 'numeric-' || coalesce(NEW.payload ->> 'unit', 'count') END;
    IF v_old IS DISTINCT FROM v_new
       AND (v_old = 'numeric-money' OR v_new = 'numeric-money')
       AND EXISTS (SELECT 1 FROM public.planning_block_items i WHERE i.block_id = NEW.id AND i.deleted_at IS NULL) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"mode"}');
    END IF;
    -- Becoming a habit with a target it can't hold: the target is cleared
    -- (the app then asks "Times a week").
    IF NEW.payload ->> 'mode' = 'habit' AND OLD.payload ->> 'mode' IS DISTINCT FROM 'habit'
       AND NEW.target_minor IS NOT NULL
       AND NEW.target_minor IS NOT DISTINCT FROM OLD.target_minor AND NEW.target_minor NOT BETWEEN 1 AND 7 THEN
      NEW.target_minor := NULL;
    END IF;
  END IF;
  IF NEW.payload ->> 'mode' = 'habit' AND NEW.target_minor IS NOT NULL AND NEW.target_minor NOT BETWEEN 1 AND 7 THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"target_minor"}');
  END IF;
  RETURN NEW;
END;
$function$;
