-- An amount goal can be taken out of, never below what was put in
-- (20261214101000, owner 2026-12-06); "Why this matters to us" sits last in
-- the Goals template and in goal templates already made. Run on
-- attune_spec3a.
BEGIN;
INSERT INTO auth.users (id) VALUES ('7c5a0000-0000-0000-0000-0000000000a1'), ('7c5a0000-0000-0000-0000-0000000000b2')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.users (id, phone, display_name) VALUES
  ('7c5a0000-0000-0000-0000-0000000000a1', '+233279990001', 'Ama'),
  ('7c5a0000-0000-0000-0000-0000000000b2', '+233279990002', 'Kofi')
ON CONFLICT (id) DO NOTHING;
INSERT INTO public.relationships (id, user_a, user_b, status, started_at, created_at) VALUES
  ('7c5b0000-0000-0000-0000-000000000001', '7c5a0000-0000-0000-0000-0000000000a1',
   '7c5a0000-0000-0000-0000-0000000000b2', 'active', now(), now())
ON CONFLICT (id) DO NOTHING;

DO $$
DECLARE
  v_entry uuid := '7c5d0000-0000-0000-0000-000000000001';
  v_goal  uuid := '7c5e0000-0000-0000-0000-000000000001';
  v_list  uuid := '7c5e0000-0000-0000-0000-000000000002';
  v_in    uuid := '7c5f0000-0000-0000-0000-000000000001';
  v_out   uuid := '7c5f0000-0000-0000-0000-000000000002';
  v_cur   bigint;
  v_ok    boolean;
BEGIN
  PERFORM set_config('request.jwt.claims', json_build_object('sub', '7c5a0000-0000-0000-0000-0000000000a1', 'role', 'authenticated')::text, true);
  PERFORM public.create_planning_category('7c5c0000-0000-0000-0000-000000000001', '7c5b0000-0000-0000-0000-000000000001',
    'Saving', (public.planning_v2_icons())[1], (public.planning_v2_colors())[1]);
  PERFORM public.create_planning_entry(v_entry, '7c5c0000-0000-0000-0000-000000000001', 'New sofa', false, 'GHS');
  PERFORM public.add_planning_block(v_goal, v_entry, 'progress', '{"mode":"numeric","unit":"money"}', NULL, NULL, NULL);

  -- Put in 100.00, take out 30.00: 70.00 left.
  PERFORM public.save_planning_rich_item(v_in, v_goal, NULL, '{"amount_minor":10000}', NULL);
  PERFORM public.save_planning_rich_item(v_out, v_goal, NULL, '{"amount_minor":-3000,"label":"Delivery"}', NULL);
  SELECT (public.planning_v2_block_computed(b) ->> 'current')::bigint INTO v_cur FROM public.planning_blocks b WHERE id = v_goal;
  IF v_cur IS DISTINCT FROM 7000 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a take-out does not come off the total: %', v_cur;
  END IF;

  -- More than is there: refused.
  BEGIN
    PERFORM public.save_planning_rich_item(gen_random_uuid(), v_goal, NULL, '{"amount_minor":-7001}', NULL);
    RAISE EXCEPTION 'CONTRACT VIOLATED: took out more than was saved';
  EXCEPTION WHEN others THEN
    IF SQLERRM LIKE 'CONTRACT VIOLATED%' THEN RAISE; END IF;
  END;
  -- Exactly what is there: fine (back to zero).
  PERFORM public.save_planning_rich_item(gen_random_uuid(), v_goal, NULL, '{"amount_minor":-7000}', NULL);

  -- Taking back the 100.00 now would leave the total below zero: refused.
  BEGIN
    PERFORM public.delete_planning_block_item(v_in);
    RAISE EXCEPTION 'CONTRACT VIOLATED: taking back a contribution left the total below zero';
  EXCEPTION WHEN others THEN
    IF SQLERRM LIKE 'CONTRACT VIOLATED%' THEN RAISE; END IF;
  END;
  -- Taking back a take-out is always fine.
  PERFORM public.delete_planning_block_item(v_out);

  -- Zero is never a contribution.
  BEGIN
    PERFORM public.save_planning_rich_item(gen_random_uuid(), v_goal, NULL, '{"amount_minor":0}', NULL);
    RAISE EXCEPTION 'CONTRACT VIOLATED: a zero contribution was saved';
  EXCEPTION WHEN others THEN
    IF SQLERRM LIKE 'CONTRACT VIOLATED%' THEN RAISE; END IF;
  END;

  -- Anything else stays at zero or more, even written directly.
  PERFORM public.add_planning_block(v_list, v_entry, 'expenses', '{}', NULL, NULL, NULL);
  v_ok := false;
  BEGIN
    INSERT INTO public.planning_block_items (id, relationship_id, block_id, created_by, sort_key, text, amount_minor)
    VALUES (gen_random_uuid(), '7c5b0000-0000-0000-0000-000000000001', v_list,
            '7c5a0000-0000-0000-0000-0000000000a1', 'V', 'Refund', -500);
  EXCEPTION WHEN check_violation THEN v_ok := true;
  END;
  IF NOT v_ok THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a negative amount was stored outside an amount goal';
  END IF;
END $$;

-- The Goals template: "Why this matters to us" last.
DO $$
DECLARE v_last jsonb;
BEGIN
  SELECT blocks -> (jsonb_array_length(blocks) - 1) INTO v_last
  FROM public.planning_starter_templates WHERE seed_key = 'goals';
  IF v_last ->> 'type' <> 'text' OR v_last #>> '{payload,delta,0,insert}' <> 'Why this matters to us' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: the Goals template does not end with Why this matters: %', v_last;
  END IF;
END $$;

-- A couple's goal template made from it: Why this matters last too.
DO $$
DECLARE v_last text; v_bad int;
BEGIN
  PERFORM set_config('request.jwt.claims', json_build_object('sub', '7c5a0000-0000-0000-0000-0000000000a1', 'role', 'authenticated')::text, true);
  PERFORM public.planning_v2_ensure_starters('7c5b0000-0000-0000-0000-000000000001');
  SELECT b.plain_text INTO v_last
  FROM public.planning_blocks b
  JOIN public.planning_entries e ON e.id = b.entry_id
  JOIN public.planning_categories c ON c.id = e.category_id AND c.seed_key = 'goals'
  WHERE e.relationship_id = '7c5b0000-0000-0000-0000-000000000001' AND e.is_template AND b.deleted_at IS NULL
  ORDER BY b.sort_key DESC, b.id DESC LIMIT 1;
  IF v_last IS NULL OR v_last NOT LIKE 'Why this matters to us%' THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: a new goal template does not end with Why this matters: %', v_last;
  END IF;

  -- Every goal template already made: its Why this matters below the rest.
  WITH r AS (
    SELECT b.entry_id, b.plain_text,
           row_number() OVER (PARTITION BY b.entry_id ORDER BY b.sort_key DESC, b.id DESC) AS from_end
    FROM public.planning_blocks b WHERE b.deleted_at IS NULL)
  SELECT count(*) INTO v_bad FROM r
  JOIN public.planning_entries e ON e.id = r.entry_id AND e.is_template
  JOIN public.planning_categories c ON c.id = e.category_id AND c.seed_key = 'goals'
  WHERE r.plain_text LIKE 'Why this matters to us%' AND r.from_end > 1;
  IF v_bad > 0 THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % goal template(s) with Why this matters above another block', v_bad;
  END IF;
END $$;

DO $$
BEGIN
  IF has_function_privilege('authenticated', 'public.planning_v2_item_amount_guard()', 'EXECUTE')
     OR has_function_privilege('anon', 'public.planning_v2_item_amount_guard()', 'EXECUTE') THEN
    RAISE EXCEPTION 'EXPLOIT: planning_v2_item_amount_guard is callable by clients';
  END IF;
END $$;
ROLLBACK;
