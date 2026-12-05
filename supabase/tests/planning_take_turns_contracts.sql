-- supabase/tests/planning_take_turns_contracts.sql
-- Round 4 Task 1 (docs/superpowers/plans/2026-12-05-planning-workspace-round4.md):
-- "Take turns" is repeat_rule.turns = true. It needs a member assignee and a
-- linked partner; turns:false is never stored; a save that keeps turns but
-- moves the item to Us/no one ends taking turns (the repeat stays).
-- One BEGIN ... ROLLBACK. attune_spec3a only, after 20261208100010.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
\ir support/planning_r1_fixtures.sql

CREATE FUNCTION pg_temp.setup(p text) RETURNS uuid LANGUAGE plpgsql AS $$
DECLARE v_rel uuid := pg_temp.couple(p); v_e uuid;
BEGIN
  UPDATE public.users SET timezone = 'Africa/Accra' WHERE id IN (pg_temp.a(v_rel), pg_temp.b(v_rel));
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, p || ' cat'), p || ' plan');
  RETURN pg_temp.block(v_rel, v_e, p || ' list');
END $$;
CREATE FUNCTION pg_temp.rel(p_blk uuid) RETURNS uuid LANGUAGE sql AS $$
  SELECT relationship_id FROM public.planning_blocks WHERE id = p_blk $$;
CREATE FUNCTION pg_temp.rule(p_item uuid) RETURNS text LANGUAGE sql AS $$
  SELECT repeat_rule::text FROM public.planning_block_items WHERE id = p_item $$;
-- update_planning_block_item as p_user with an explicit assignee.
CREATE FUNCTION pg_temp.save(p_user uuid, p_item uuid, p_assigned uuid, p_details jsonb) RETURNS jsonb
LANGUAGE plpgsql AS $$
DECLARE v jsonb; r public.planning_block_items;
BEGIN
  SELECT * INTO r FROM public.planning_block_items WHERE id = p_item;
  PERFORM pg_temp.as_user(p_user);
  v := public.update_planning_block_item(p_item, r.version, r.text, r.section, p_assigned, r.due_date, p_details);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
-- The error and its hint (planning_v2_fail puts {"field": ...} in HINT).
CREATE FUNCTION pg_temp.save_field(p_user uuid, p_item uuid, p_assigned uuid, p_details jsonb) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE v_d text; v_m text;
BEGIN
  PERFORM pg_temp.save(p_user, p_item, p_assigned, p_details);
  RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
  GET STACKED DIAGNOSTICS v_d = PG_EXCEPTION_HINT, v_m = MESSAGE_TEXT;
  PERFORM pg_temp.no_user();
  RETURN v_m || ' ' || coalesce(v_d, '');
END $$;

DO $$
DECLARE v_blk uuid := pg_temp.setup('tt1'); v_rel uuid; v_a uuid; v_b uuid; v_it uuid; v_today date;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel); v_b := pg_temp.b(v_rel);
  v_today := (now() AT TIME ZONE 'Africa/Accra')::date;
  v_it := pg_temp.item(v_rel, v_blk, 'tt1 bins', v_a, v_today, v_a);

  PERFORM pg_temp.save(v_a, v_it, v_a, '{"repeat":{"freq":"weekly","turns":true}}');
  PERFORM pg_temp.want('turns saves', pg_temp.rule(v_it), '{"freq": "weekly", "turns": true}');

  PERFORM pg_temp.save(v_a, v_it, v_a, '{"repeat":{"freq":"weekly","turns":false}}');
  PERFORM pg_temp.want('turns:false is not stored', pg_temp.rule(v_it), '{"freq": "weekly"}');

  PERFORM pg_temp.want('turns must be boolean',
    pg_temp.save_field(v_a, v_it, v_a, '{"repeat":{"freq":"weekly","turns":"yes"}}'),
    'planning:invalid_input {"field": "repeat"}');

  PERFORM pg_temp.save(v_a, v_it, v_a, '{"repeat":{"freq":"weekdays","days":[2,4],"turns":true}}');
  PERFORM pg_temp.want('weekdays + turns', pg_temp.rule(v_it), '{"days": [2, 4], "freq": "weekdays", "turns": true}');
  PERFORM pg_temp.save(v_a, v_it, v_a, '{"repeat":{"freq":"monthly","turns":true}}');
  PERFORM pg_temp.want('monthly + turns keeps anchor and turns',
    (SELECT (repeat_rule ? 'anchor_day' AND repeat_rule -> 'turns' = 'true'::jsonb)::text
       FROM public.planning_block_items WHERE id = v_it), 'true');

  -- turns_needs_a_member: a new turn-on with Us is refused (a kept rule is
  -- dropped instead: final I2, below).
  PERFORM pg_temp.save(v_a, v_it, v_a, '{"repeat":{"freq":"monthly"}}');
  PERFORM pg_temp.want('turns_needs_a_member: Us refused',
    pg_temp.save_field(v_a, v_it, NULL, '{"repeat":{"freq":"weekly","turns":true}}'),
    'planning:invalid_input {"field": "turns"}');
  PERFORM pg_temp.save(v_a, v_it, v_a, '{"repeat":{"freq":"monthly","turns":true}}');

  -- Keeping the rule with the assignee: turns stays.
  PERFORM pg_temp.save(v_a, v_it, v_b, '{}');
  PERFORM pg_temp.want('a save keeping the assignee keeps turns',
    (SELECT (repeat_rule -> 'turns')::text FROM public.planning_block_items WHERE id = v_it), 'true');

  -- us_ends_turns
  PERFORM pg_temp.save(v_a, v_it, NULL, '{}');
  PERFORM pg_temp.want('us_ends_turns: turns dropped, repeat kept',
    (SELECT (repeat_rule ->> 'freq') || ':' || (repeat_rule ? 'turns')::text
       FROM public.planning_block_items WHERE id = v_it), 'monthly:false');
END $$;

-- Round 4 final I2: a kept rule never fails a save. Turns sent again with
-- Us (or with the partner gone) is dropped, ending taking turns; only a new
-- turn-on without a member owner is refused.
DO $$
DECLARE v_blk uuid := pg_temp.setup('tt5'); v_rel uuid; v_a uuid; v_it uuid;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel);
  v_it := pg_temp.item(v_rel, v_blk, 'tt5 bins', v_a, current_date, v_a);
  PERFORM pg_temp.save(v_a, v_it, v_a, '{"repeat":{"freq":"weekly","turns":true}}');
  PERFORM pg_temp.want('kept_turns_sent_with_us_drops: saves',
    pg_temp.save_field(v_a, v_it, NULL, '{"repeat":{"freq":"daily","turns":true}}'), 'ok');
  PERFORM pg_temp.want('kept_turns_sent_with_us_drops: repeat kept, turns gone', pg_temp.rule(v_it), '{"freq": "daily"}');
  -- Now off: sending it on again with Us is a new turn-on, refused.
  PERFORM pg_temp.want('a new turn-on with Us is refused',
    pg_temp.save_field(v_a, v_it, NULL, '{"repeat":{"freq":"daily","turns":true}}'),
    'planning:invalid_input {"field": "turns"}');
  -- Partner gone, rule stored: a repeat change with turns still saves.
  PERFORM pg_temp.save(v_a, v_it, v_a, '{"repeat":{"freq":"weekly","turns":true}}');
  UPDATE public.relationships SET user_b = NULL WHERE id = v_rel;
  PERFORM pg_temp.want('partner gone: saves',
    pg_temp.save_field(v_a, v_it, v_a, '{"repeat":{"freq":"daily","turns":true}}'), 'ok');
  PERFORM pg_temp.want('partner gone: turns dropped', pg_temp.rule(v_it), '{"freq": "daily"}');
END $$;

-- An outsider as assignee: the existing validate error comes first.
DO $$
DECLARE v_blk uuid := pg_temp.setup('tt2'); v_rel uuid; v_a uuid; v_it uuid; v_x uuid := pg_temp.id('tt2-outsider');
        v_got text;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel);
  v_it := pg_temp.item(v_rel, v_blk, 'tt2 dishes', v_a, current_date, v_a);
  INSERT INTO auth.users (id) VALUES (v_x);
  v_got := pg_temp.save_field(v_a, v_it, v_x, '{"repeat":{"freq":"daily","turns":true}}');
  PERFORM pg_temp.want('an outsider is refused (not saved)', (v_got <> 'ok')::text, 'true');
  PERFORM pg_temp.want('outsider: rule unchanged', pg_temp.rule(v_it), NULL);
END $$;

-- Turns on an expenses line is refused.
DO $$
DECLARE v_rel uuid := pg_temp.couple('tt3'); v_e uuid; v_blk uuid; v_a uuid; v_it uuid;
BEGIN
  v_a := pg_temp.a(v_rel);
  v_e := pg_temp.entry(v_rel, pg_temp.cat(v_rel, 'tt3 cat'), 'tt3 plan');
  v_blk := pg_temp.block(v_rel, v_e, 'tt3 exp', 'expenses');
  v_it := pg_temp.item(v_rel, v_blk, 'tt3 rent', v_a, current_date, v_a);
  -- An expenses line already refuses checklist details (block_type);
  -- either way nothing is stored.
  PERFORM pg_temp.want('turns on expenses refused',
    (pg_temp.save_field(v_a, v_it, v_a, '{"repeat":{"freq":"monthly","turns":true}}')
       LIKE 'planning:invalid_input%')::text, 'true');
  PERFORM pg_temp.want('expenses: rule unchanged', pg_temp.rule(v_it), NULL);
END $$;

-- A couple with one member can't take turns.
DO $$
DECLARE v_blk uuid := pg_temp.setup('tt4'); v_rel uuid; v_a uuid; v_it uuid;
BEGIN
  v_rel := pg_temp.rel(v_blk); v_a := pg_temp.a(v_rel);
  v_it := pg_temp.item(v_rel, v_blk, 'tt4 plants', v_a, current_date, v_a);
  UPDATE public.relationships SET user_b = NULL WHERE id = v_rel;
  PERFORM pg_temp.want('solo couple: turns refused',
    pg_temp.save_field(v_a, v_it, v_a, '{"repeat":{"freq":"weekly","turns":true}}'),
    'planning:invalid_input {"field": "turns"}');
END $$;

-- The flag, and grants.
DO $$
BEGIN
  PERFORM pg_temp.want('flag planning_workspace_r4 on',
    (SELECT enabled::text FROM public.feature_flags WHERE key = 'planning_workspace_r4'), 'true');
  PERFORM pg_temp.want('anon cannot update items',
    has_function_privilege('anon', 'public.update_planning_block_item(uuid,integer,text,text,uuid,date,jsonb)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('authenticated can update items',
    has_function_privilege('authenticated', 'public.update_planning_block_item(uuid,integer,text,text,uuid,date,jsonb)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('check_repeat is a helper',
    has_function_privilege('authenticated', 'public.planning_v2_check_repeat(jsonb)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('check_repeat not for anon',
    has_function_privilege('anon', 'public.planning_v2_check_repeat(jsonb)', 'EXECUTE')::text, 'false');
END $$;

ROLLBACK;
