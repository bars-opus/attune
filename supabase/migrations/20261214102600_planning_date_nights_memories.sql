-- Date nights (owner 2026-12-07): the template's Photos are the night's
-- "Memories", and a new plan carries an empty "Idea link" under "The plan"
-- for the idea's address. Plan this date fills that link instead of adding a
-- second one. Existing date-night plans' default "Photos" title is renamed
-- too (pre-launch, no older builds); untouched template copies reseed.
BEGIN;

UPDATE public.planning_starter_templates t
   SET version = t.version + 1,
       blocks = (SELECT jsonb_agg(x.b ORDER BY x.o, x.n) FROM (
                   SELECT CASE WHEN b ->> 'type' = 'photo' AND b -> 'payload' ->> 'title' = 'Photos'
                               THEN jsonb_set(b, '{payload,title}', '"Memories"') ELSE b END AS b, o, 0 AS n
                     FROM jsonb_array_elements(t.blocks) WITH ORDINALITY e(b, o)
                   UNION ALL
                   SELECT '{"type":"link","payload":{"label":"Idea link"}}'::jsonb, o, 1
                     FROM jsonb_array_elements(t.blocks) WITH ORDINALITY e(b, o)
                    WHERE b ->> 'type' = 'text' AND b -> 'payload' -> 'delta' -> 0 ->> 'insert' = 'The plan') x)
 WHERE t.seed_key = 'date_nights'
   AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(t.blocks) b WHERE b ->> 'type' = 'link');

UPDATE public.planning_blocks pb
   SET payload = jsonb_set(pb.payload, '{title}', '"Memories"')
  FROM public.planning_entries e
  JOIN public.planning_categories c ON c.id = e.category_id AND c.seed_key = 'date_nights'
 WHERE pb.entry_id = e.id AND pb.block_type = 'photo' AND pb.deleted_at IS NULL
   AND pb.payload ->> 'title' = 'Photos';

CREATE OR REPLACE FUNCTION public.plan_planning_date_idea(p_id uuid, p_idea_id uuid, p_date date, p_currency text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_idea  public.planning_block_items;
  v_cat   uuid;
  v_prior public.planning_entries;
  v_text  public.planning_blocks;
  v_delta jsonb;
  v_note  text;
  v_pay   jsonb;
  v_link  public.planning_blocks;
BEGIN
  IF p_id IS NULL OR p_idea_id IS NULL THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"id"}'); END IF;
  SELECT i.* INTO v_idea
    FROM public.planning_block_items i
    JOIN public.planning_blocks b ON b.id = i.block_id AND b.deleted_at IS NULL AND b.block_type = 'pick_list'
                                 AND b.payload ->> 'kind' = 'ideas'
    JOIN public.planning_entries e ON e.id = b.entry_id AND e.deleted_at IS NULL AND e.purpose = 'date_ideas'
   WHERE i.id = p_idea_id AND i.deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  PERFORM public.planning_v2_actor(v_idea.relationship_id);
  SELECT e.category_id INTO v_cat FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
   WHERE b.id = v_idea.block_id;
  -- Two taps (or a retry racing the first) make one plan.
  PERFORM pg_advisory_xact_lock(hashtext('planning_plan_date_idea:' || p_id));
  SELECT * INTO v_prior FROM public.planning_entries WHERE id = p_id;
  IF FOUND THEN
    IF v_prior.relationship_id <> v_idea.relationship_id OR v_prior.source_idea_id IS DISTINCT FROM p_idea_id THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"id"}');
    END IF;
    IF v_prior.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
    RETURN public.planning_v2_entry_detail(p_id);
  END IF;

  PERFORM public.create_planning_entry(p_id, v_cat, left(btrim(v_idea.text), 120), true, p_currency,
    CASE WHEN p_date IS NULL THEN NULL ELSE jsonb_build_object('date', p_date) END);

  SELECT * INTO v_text FROM public.planning_blocks
   WHERE entry_id = p_id AND block_type = 'text' AND deleted_at IS NULL AND plain_text ILIKE 'The plan%'
   ORDER BY sort_key, id LIMIT 1;
  v_note := nullif(btrim(coalesce(v_idea.notes, '')), '');
  IF v_text.id IS NOT NULL AND v_note IS NOT NULL THEN
    v_delta := coalesce(v_text.payload -> 'delta', '[]'::jsonb);
    IF jsonb_array_length(v_delta) > 0 AND v_delta -> -1 = '{"insert":"\n"}'::jsonb THEN
      v_delta := v_delta - (jsonb_array_length(v_delta) - 1);
    END IF;
    v_delta := v_delta || jsonb_build_array(jsonb_build_object('insert', v_note || E'\n'));
    v_pay := v_text.payload || jsonb_build_object('delta', v_delta);
    UPDATE public.planning_blocks
       SET payload = v_pay, plain_text = public.planning_v2_validate_block('text', v_pay, NULL, NULL)
     WHERE id = v_text.id;
  END IF;
  IF v_idea.url IS NOT NULL THEN
    -- The template's empty "Idea link" takes the idea's address; a plan
    -- without one (an older template) gets a new link after "The plan".
    SELECT * INTO v_link FROM public.planning_blocks
     WHERE entry_id = p_id AND block_type = 'link' AND deleted_at IS NULL
       AND nullif(btrim(coalesce(payload ->> 'url', '')), '') IS NULL
     ORDER BY sort_key, id LIMIT 1;
    IF v_link.id IS NOT NULL THEN
      UPDATE public.planning_blocks SET payload = payload || jsonb_build_object('url', v_idea.url)
       WHERE id = v_link.id;
    ELSE
      INSERT INTO public.planning_blocks (id, relationship_id, entry_id, block_type, sort_key, payload, created_by)
      VALUES (gen_random_uuid(), v_idea.relationship_id, p_id, 'link',
              public.planning_v2_key_after_block(p_id, v_text.id, NULL),
              jsonb_build_object('url', v_idea.url, 'label', 'Idea link'), auth.uid());
    END IF;
  END IF;
  UPDATE public.planning_entries SET source_idea_id = p_idea_id WHERE id = p_id;
  RETURN public.planning_v2_entry_detail(p_id);
END;
$function$;

COMMIT;
