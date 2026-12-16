-- supabase/tests/planning_personalised_starters_contracts.sql
-- Planning personalised starters + To-dos (plan 2026-12-03-planning-
-- personalised-starters, Phase 1). Starters fit About us (stage, living,
-- children, ceremonies); add-only on change; unedited templates
-- re-personalise, edited never; To-dos items capped at 5 with a fallback;
-- Events for every couple (20261214103000: its customary rites are per
-- plan now, planning_events_contracts.sql); per-couple gallery (had ideas
-- hidden, fitting ideas suggested first); gallery-made categories block the
-- starter; grants.
-- Backfill: planning_personalised_starters_backfill.sh. Concurrency:
-- planning_personalised_starters_concurrency.sh. One BEGIN ... ROLLBACK.
-- Run only on attune_spec3a (or a clone), after 20261203400010.
\set ON_ERROR_STOP on
BEGIN;

CREATE FUNCTION pg_temp.id(p text) RETURNS uuid LANGUAGE sql IMMUTABLE AS $$
  SELECT ('c0f1' || substr(md5(p), 5))::uuid;   -- deterministic per label
$$;
CREATE FUNCTION pg_temp.as_user(p uuid) RETURNS void LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims', json_build_object('sub', p, 'role', 'authenticated')::text, true) $$;
CREATE FUNCTION pg_temp.no_user() RETURNS void LANGUAGE sql AS $$
  SELECT set_config('request.jwt.claims', '', true) $$;
CREATE FUNCTION pg_temp.want(p_what text, p_got text, p_want text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF p_got IS DISTINCT FROM p_want THEN
    RAISE EXCEPTION 'CONTRACT VIOLATED: % (got %, want %)', p_what, p_got, p_want;
  END IF;
END $$;
-- A couple 'lbl': users lbl-a / lbl-b, relationship lbl. Optional profile.
CREATE FUNCTION pg_temp.couple(p text) RETURNS uuid LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO auth.users (id) VALUES (pg_temp.id(p || '-a')), (pg_temp.id(p || '-b'));
  INSERT INTO public.users (id, phone, display_name) VALUES
    (pg_temp.id(p || '-a'), '+1555' || lpad((abs(hashtext(p || 'a')) % 10000000)::text, 7, '0'), 'A'),
    (pg_temp.id(p || '-b'), '+1555' || lpad((abs(hashtext(p || 'b')) % 10000000)::text, 7, '0'), 'B');
  INSERT INTO public.relationships (id, user_a, user_b, status, started_at, created_at)
  VALUES (pg_temp.id(p), pg_temp.id(p || '-a'), pg_temp.id(p || '-b'), 'active', now(), now());
  RETURN pg_temp.id(p);
END $$;
CREATE FUNCTION pg_temp.profile(p_rel uuid, p_stage text, p_living text, p_children text,
                                p_ceremonies jsonb DEFAULT '[]') RETURNS void LANGUAGE sql AS $$
  INSERT INTO public.couple_profiles (relationship_id, stage, living, children, ceremonies)
  VALUES (p_rel, p_stage, p_living, p_children, p_ceremonies)
  ON CONFLICT (relationship_id) DO UPDATE
    SET stage = EXCLUDED.stage, living = EXCLUDED.living, children = EXCLUDED.children,
        ceremonies = EXCLUDED.ceremonies $$;
-- Home read as partner A (seeds), then the starter keys in home order.
CREATE FUNCTION pg_temp.home(p_rel uuid) RETURNS text LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_temp.as_user((SELECT user_a FROM public.relationships WHERE id = p_rel));
  PERFORM public.get_planning_home(p_rel);
  PERFORM pg_temp.no_user();
  RETURN (SELECT string_agg(seed_key, ',' ORDER BY sort_key, id) FROM public.planning_categories
          WHERE relationship_id = p_rel AND seed_key IS NOT NULL);
END $$;
CREATE FUNCTION pg_temp.cat(p_rel uuid, p_seed text) RETURNS uuid LANGUAGE sql AS $$
  SELECT id FROM public.planning_categories WHERE relationship_id = p_rel AND seed_key = p_seed $$;
CREATE FUNCTION pg_temp.tpl(p_rel uuid, p_seed text) RETURNS public.planning_entries LANGUAGE sql AS $$
  SELECT e.* FROM public.planning_entries e
  WHERE e.category_id = pg_temp.cat(p_rel, p_seed) AND e.is_template AND e.deleted_at IS NULL $$;
-- Live template items of a category's template, in order, '|'-joined.
CREATE FUNCTION pg_temp.items_of(p_cat uuid) RETURNS text LANGUAGE sql AS $$
  SELECT string_agg(i.text, '|' ORDER BY b.sort_key, i.sort_key)
  FROM public.planning_entries e
  JOIN public.planning_blocks b ON b.entry_id = e.id AND b.deleted_at IS NULL
  JOIN public.planning_block_items i ON i.block_id = b.id AND i.deleted_at IS NULL
  WHERE e.category_id = p_cat AND e.is_template AND e.deleted_at IS NULL $$;
CREATE FUNCTION pg_temp.items(p_rel uuid, p_seed text) RETURNS text LANGUAGE sql AS $$
  SELECT pg_temp.items_of(pg_temp.cat(p_rel, p_seed)) $$;
-- Live template block ids, '|'-joined (changes iff the template was rebuilt).
CREATE FUNCTION pg_temp.blocks(p_rel uuid, p_seed text) RETURNS text LANGUAGE sql AS $$
  SELECT string_agg(b.id::text, '|' ORDER BY b.sort_key)
  FROM public.planning_blocks b
  WHERE b.entry_id = (pg_temp.tpl(p_rel, p_seed)).id AND b.deleted_at IS NULL $$;
CREATE FUNCTION pg_temp.gallery(p_rel uuid) RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE v jsonb;
BEGIN
  PERFORM pg_temp.as_user((SELECT user_a FROM public.relationships WHERE id = p_rel));
  v := public.list_planning_gallery(p_rel);
  PERFORM pg_temp.no_user();
  RETURN v;
END $$;
-- 'key:suggested' pairs in gallery order.
CREATE FUNCTION pg_temp.gal(p jsonb) RETURNS text LANGUAGE sql AS $$
  SELECT coalesce(string_agg((x ->> 'key') || ':' || (x ->> 'suggested'), ',' ORDER BY n), '')
  FROM jsonb_array_elements(p) WITH ORDINALITY t(x, n) $$;

-- ---------------------------------------------------------------------------
-- S1: each profile shape seeds the right set, To-dos items, variants.
DO $$
DECLARE v_rel uuid; v_tpl public.planning_entries;
BEGIN
  -- S1a no couple_profiles row at all: today's set + To-dos + Events (every
  -- couple, 20261214103000); fallback items.
  v_rel := pg_temp.couple('s1a');
  PERFORM pg_temp.want('S1a set', pg_temp.home(v_rel),
    'notes,goals,todos,trips,date_nights,home_bills,groceries,wishlist,diet,events,everyday');
  PERFORM pg_temp.want('S1a todos', pg_temp.items(v_rel, 'todos'),
    'Plan our next date|Restock the basics|Call family this week');
  v_tpl := pg_temp.tpl(v_rel, 'todos');
  PERFORM pg_temp.want('S1a todos title', v_tpl.title, 'This week');
  PERFORM pg_temp.want('S1a todos variant', v_tpl.seed_variant, 'stage=;living=;children=');
  PERFORM pg_temp.want('S1a todos seed_version', v_tpl.seed_version::text, '1');
  PERFORM pg_temp.want('S1a todos style',
    (SELECT icon || '/' || color || '/' || name FROM public.planning_categories WHERE id = pg_temp.cat(v_rel, 'todos')),
    'check/green/To-dos');
  PERFORM pg_temp.want('S1a starters without fit have no variant',
    (SELECT count(*) FROM public.planning_entries e JOIN public.planning_categories c ON c.id = e.category_id
     WHERE c.relationship_id = v_rel AND e.is_template AND e.seed_variant IS NOT NULL)::text, '1');
  PERFORM pg_temp.want('S1a no fit/fallback/max_items keys leak into blocks',
    (SELECT count(*) FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
     WHERE e.relationship_id = v_rel AND b.payload ? 'max_items')::text, '0');

  -- S1b a profile row with every field unanswered = S1a.
  v_rel := pg_temp.couple('s1b');
  PERFORM pg_temp.profile(v_rel, NULL, NULL, NULL);
  PERFORM pg_temp.want('S1b set', pg_temp.home(v_rel),
    'notes,goals,todos,trips,date_nights,home_bills,groceries,wishlist,diet,events,everyday');
  PERFORM pg_temp.want('S1b todos', pg_temp.items(v_rel, 'todos'),
    'Plan our next date|Restock the basics|Call family this week');

  -- S1c dating, apart nearby, no children: no Home & bills/Groceries/Diet.
  v_rel := pg_temp.couple('s1c');
  PERFORM pg_temp.profile(v_rel, 'dating', 'apart_nearby', 'none');
  PERFORM pg_temp.want('S1c set', pg_temp.home(v_rel), 'notes,goals,todos,trips,date_nights,wishlist,events,everyday');
  PERFORM pg_temp.want('S1c todos', pg_temp.items(v_rel, 'todos'),
    'Plan our next date|Book a weekend away|Plan a weekend together');
  PERFORM pg_temp.want('S1c variant', (pg_temp.tpl(v_rel, 'todos')).seed_variant,
    'stage=dating;living=apart_nearby;children=');

  -- S1d engaged, together, children unanswered: Events like everyone (no
  -- stage-only starter any more); no Family/Baby. The Events template keeps
  -- only general bookings: an engaged couple's customary rites go on a
  -- wedding plan when it is made (planning_events_contracts.sql).
  v_rel := pg_temp.couple('s1d');
  PERFORM pg_temp.profile(v_rel, 'engaged', 'together', NULL);
  PERFORM pg_temp.want('S1d set', pg_temp.home(v_rel),
    'notes,goals,todos,trips,date_nights,home_bills,groceries,wishlist,diet,events,everyday');
  PERFORM pg_temp.want('S1d todos', pg_temp.items(v_rel, 'todos'),
    'Agree a wedding budget|Meet both families|Restock the basics|Pay the rent');
  PERFORM pg_temp.want('S1d engaged events template: general items only', pg_temp.items(v_rel, 'events'),
    'Venue|Food and drinks|Decorations|Photography|Music or DJ|Outfits|Venue|Food and drinks|Invites');
  PERFORM pg_temp.want('S1d events template has no sectioned items',
    (SELECT count(*) FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
     WHERE b.entry_id = (pg_temp.tpl(v_rel, 'events')).id AND b.deleted_at IS NULL AND i.deleted_at IS NULL
       AND i.section IS NOT NULL)::text, '0');
  PERFORM pg_temp.want('S1d events style',
    (SELECT icon || '/' || color || '/' || name FROM public.planning_categories WHERE id = pg_temp.cat(v_rel, 'events')),
    'party/violet/Events');
  PERFORM pg_temp.want('S1d events title', (pg_temp.tpl(v_rel, 'events')).title, 'Event');
  PERFORM pg_temp.want('S1d events variant (no fit items)', (pg_temp.tpl(v_rel, 'events')).seed_variant, NULL);

  -- S1e married (customary), long distance, children yes: + Family, Next
  -- visit; To-dos capped at 5 in table order (School fees cut).
  v_rel := pg_temp.couple('s1e');
  PERFORM pg_temp.profile(v_rel, 'married', 'long_distance', 'yes',
                          '[{"year": 2020, "label": "customary"}, {"year": 2021, "label": "church"}]');
  PERFORM pg_temp.want('S1e set', pg_temp.home(v_rel),
    'notes,goals,todos,trips,date_nights,wishlist,family,events,next_visit,everyday');
  PERFORM pg_temp.want('S1e todos cap+order', pg_temp.items(v_rel, 'todos'),
    'Review our budget together|Plan our anniversary|Book the next visit|Set our call times|Book the kids'' check-ups');
  PERFORM pg_temp.want('S1e family items', pg_temp.items(v_rel, 'family'),
    'Doctor and dentist visits|School fees|Uniforms and books|Activities');
  PERFORM pg_temp.want('S1e family blocks',
    (SELECT string_agg(b.block_type || coalesce(':' || (b.payload ->> 'title'), ''), ',' ORDER BY b.sort_key)
     FROM public.planning_blocks b WHERE b.entry_id = (pg_temp.tpl(v_rel, 'family')).id AND b.deleted_at IS NULL),
    -- Who to call after Next appointment (20270110101100).
    'checklist:Kids,date:Next appointment,contacts:Who to call,text');
  PERFORM pg_temp.want('S1e family style+title',
    (SELECT c.icon || '/' || c.color || '/' || (pg_temp.tpl(v_rel, 'family')).title
     FROM public.planning_categories c WHERE c.id = pg_temp.cat(v_rel, 'family')), 'family/indigo/This term');
  PERFORM pg_temp.want('S1e next visit = gallery blocks',
    (SELECT count(*) FROM public.planning_blocks b
     WHERE b.entry_id = (pg_temp.tpl(v_rel, 'next_visit')).id AND b.deleted_at IS NULL)::text,
    (SELECT jsonb_array_length(blocks)::text FROM public.planning_gallery_templates WHERE key = 'next_visit'));

  -- S1f other, living unanswered, expecting: + Baby; Home & bills etc.
  -- still seed (living unanswered = today's behaviour); one matched row is
  -- topped up from the fallback group to 3 (fix pass M3).
  v_rel := pg_temp.couple('s1f');
  PERFORM pg_temp.profile(v_rel, 'other', NULL, 'expecting');
  PERFORM pg_temp.want('S1f set', pg_temp.home(v_rel),
    'notes,goals,todos,trips,date_nights,home_bills,groceries,wishlist,diet,events,baby,everyday');
  PERFORM pg_temp.want('S1f todos topped up to 3', pg_temp.items(v_rel, 'todos'),
    'Book the next scan|Plan our next date|Restock the basics');

  -- S1g other / together / prefer not to say: only the living rows match
  -- (prefer_not_to_say matches no row); topped up to 3 from the fallback
  -- group without repeating an item already there (Restock the basics).
  v_rel := pg_temp.couple('s1g');
  PERFORM pg_temp.profile(v_rel, 'other', 'together', 'prefer_not_to_say');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S1g todos topped up, no duplicate', pg_temp.items(v_rel, 'todos'),
    'Restock the basics|Pay the rent|Plan our next date');
  -- S1j other / apart nearby / prefer not to say: one row matches -> 3.
  v_rel := pg_temp.couple('s1j');
  PERFORM pg_temp.profile(v_rel, 'other', 'apart_nearby', 'prefer_not_to_say');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S1j todos topped up to 3', pg_temp.items(v_rel, 'todos'),
    'Plan a weekend together|Plan our next date|Restock the basics');
  -- S1h answered but nothing matched (other / unanswered / none): fallback.
  v_rel := pg_temp.couple('s1h');
  PERFORM pg_temp.profile(v_rel, 'other', NULL, 'none');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S1h nothing matched -> fallback', pg_temp.items(v_rel, 'todos'),
    'Plan our next date|Restock the basics|Call family this week');
  PERFORM pg_temp.want('S1h variant', (pg_temp.tpl(v_rel, 'todos')).seed_variant, 'stage=;living=;children=');

  -- S1i dating + together + children yes: rows across fields, in table order, cap 5.
  v_rel := pg_temp.couple('s1i');
  PERFORM pg_temp.profile(v_rel, 'dating', 'together', 'yes');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S1i todos', pg_temp.items(v_rel, 'todos'),
    'Plan our next date|Book a weekend away|Restock the basics|Pay the rent|Book the kids'' check-ups');
END $$;

-- ---------------------------------------------------------------------------
-- S2: add-only on change. Nothing hidden, deleted or moved; a hidden starter
-- stays hidden and is never re-added; newly fitting starters are added.
DO $$
DECLARE v_rel uuid; v_before text; v_sort text;
BEGIN
  v_rel := pg_temp.couple('s2');
  PERFORM pg_temp.profile(v_rel, 'dating', 'apart_nearby', 'none');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.as_user(pg_temp.id('s2-a'));
  PERFORM public.set_planning_category_hidden(pg_temp.cat(v_rel, 'trips'), true);
  PERFORM pg_temp.no_user();
  SELECT string_agg(id || '@' || sort_key, ',' ORDER BY id) INTO v_sort
  FROM public.planning_categories WHERE relationship_id = v_rel;

  -- engaged + long distance + expecting: Baby, Next visit added at the end
  -- (rank order); Groceries etc. not (living is answered, apart). Events was
  -- there from the first read (every couple).
  PERFORM pg_temp.profile(v_rel, 'engaged', 'long_distance', 'expecting');
  PERFORM pg_temp.want('S2 added', pg_temp.home(v_rel),
    'notes,goals,todos,trips,date_nights,wishlist,events,everyday,baby,next_visit');
  PERFORM pg_temp.want('S2 old rows untouched (id@sort_key)',
    (SELECT string_agg(id || '@' || sort_key, ',' ORDER BY id) FROM public.planning_categories
     WHERE relationship_id = v_rel AND seed_key NOT IN ('baby', 'next_visit')), v_sort);
  PERFORM pg_temp.want('S2 trips still hidden, one row',
    (SELECT count(*) || ':' || bool_and(hidden_at IS NOT NULL) FROM public.planning_categories
     WHERE relationship_id = v_rel AND seed_key = 'trips'), '1:true');
  PERFORM pg_temp.want('S2 todos re-personalised', pg_temp.items(v_rel, 'todos'),
    'Agree a wedding budget|Meet both families|Book the next visit|Set our call times|Book the next scan');

  -- married + apart nearby + none: hides nothing, removes nothing, moves nothing.
  SELECT string_agg(id || '@' || sort_key || '@' || (hidden_at IS NOT NULL) || '@' || (deleted_at IS NOT NULL), ',' ORDER BY id)
    INTO v_before FROM public.planning_categories WHERE relationship_id = v_rel;
  PERFORM pg_temp.profile(v_rel, 'married', 'apart_nearby', 'none');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S2 change hides/deletes/moves nothing',
    (SELECT string_agg(id || '@' || sort_key || '@' || (hidden_at IS NOT NULL) || '@' || (deleted_at IS NOT NULL), ',' ORDER BY id)
     FROM public.planning_categories WHERE relationship_id = v_rel), v_before);

  -- living together -> apart: Home & bills / Groceries / Diet stay.
  v_rel := pg_temp.couple('s2b');
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'none');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.profile(v_rel, 'married', 'apart_nearby', 'none');
  PERFORM pg_temp.want('S2b living -> apart keeps home starters', pg_temp.home(v_rel),
    'notes,goals,todos,trips,date_nights,home_bills,groceries,wishlist,diet,events,everyday');
  PERFORM pg_temp.want('S2b none hidden',
    (SELECT count(*) FROM public.planning_categories WHERE relationship_id = v_rel AND hidden_at IS NOT NULL)::text, '0');

  -- An existing couple (seeded before To-dos) gets To-dos appended at the end.
  v_rel := pg_temp.couple('s2c');
  PERFORM pg_temp.home(v_rel);
  DELETE FROM public.planning_categories WHERE relationship_id = v_rel AND seed_key = 'todos';
  DELETE FROM public.planning_starter_offers WHERE relationship_id = v_rel AND seed_key = 'todos';
  PERFORM pg_temp.want('S2c To-dos added last for an existing couple', pg_temp.home(v_rel),
    'notes,goals,trips,date_nights,home_bills,groceries,wishlist,diet,events,everyday,todos');

  -- An everyone-starter can still not be deleted; a hidden one stays (re-read twice).
  PERFORM pg_temp.as_user(pg_temp.id('s2-a'));
  BEGIN PERFORM public.delete_planning_category(pg_temp.cat(pg_temp.id('s2'), 'goals'));
    RAISE EXCEPTION 'CONTRACT VIOLATED: S2 Goals starter deleted';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'planning:invalid_input' THEN RAISE; END IF; END;
  PERFORM public.set_planning_category_hidden(pg_temp.cat(pg_temp.id('s2'), 'baby'), true);
  PERFORM public.set_planning_category_hidden(pg_temp.cat(pg_temp.id('s2'), 'events'), true);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.profile(pg_temp.id('s2'), 'engaged', 'long_distance', 'expecting');
  PERFORM pg_temp.home(pg_temp.id('s2')); PERFORM pg_temp.home(pg_temp.id('s2'));
  PERFORM pg_temp.want('S2 hidden Baby never re-added',
    (SELECT count(*) || ':' || bool_and(hidden_at IS NOT NULL) FROM public.planning_categories
     WHERE relationship_id = pg_temp.id('s2') AND (seed_key = 'baby' OR name = 'Baby')), '1:true');
  PERFORM pg_temp.want('S2 hidden Events never re-added',
    (SELECT count(*) || ':' || bool_and(hidden_at IS NOT NULL) FROM public.planning_categories
     WHERE relationship_id = pg_temp.id('s2') AND (seed_key = 'events' OR name = 'Events')), '1:true');
END $$;

-- ---------------------------------------------------------------------------
-- S3: had ideas block starters. A gallery-made Baby (live or deleted) and
-- a same-named custom category stop the starter; gallery-made categories
-- stay deletable (not starters). A gallery-made Events before the first home
-- read stops the Events starter too.
DO $$
DECLARE v_rel uuid; v_r jsonb;
BEGIN
  -- Live gallery-made Baby, then expecting: no second Baby.
  v_rel := pg_temp.couple('s3a');
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'none');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.as_user(pg_temp.id('s3a-a'));
  v_r := public.create_planning_category_from_gallery(pg_temp.id('s3a-w'), v_rel, 'baby');
  PERFORM pg_temp.want('S3a gallery_key returned', v_r ->> 'gallery_key', 'baby');
  PERFORM pg_temp.want('S3a not a starter', v_r ->> 'seed_key', NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'expecting');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S3a one Baby',
    (SELECT count(*) FROM public.planning_categories WHERE relationship_id = v_rel AND deleted_at IS NULL
     AND (seed_key = 'baby' OR gallery_key = 'baby'))::text, '1');
  PERFORM pg_temp.want('S3a no Baby starter', pg_temp.cat(v_rel, 'baby')::text, NULL);
  -- Belt and braces: renamed (no name match) and with the ledger row gone,
  -- gallery_key alone still blocks the starter; the skip rewrites the row.
  PERFORM pg_temp.as_user(pg_temp.id('s3a-a'));
  PERFORM public.update_planning_category(pg_temp.id('s3a-w'), 'Our little one', 'baby', 'rose');
  PERFORM pg_temp.no_user();
  DELETE FROM public.planning_starter_offers WHERE relationship_id = v_rel AND seed_key = 'baby';
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S3a gallery_key alone blocks the starter', pg_temp.cat(v_rel, 'baby')::text, NULL);
  PERFORM pg_temp.want('S3a skip rewrote the ledger',
    (SELECT count(*) FROM public.planning_starter_offers WHERE relationship_id = v_rel AND seed_key = 'baby')::text, '1');

  -- Deleted gallery-made Baby: still had for seeding (never re-added),
  -- but offered again in the gallery (suggested while expecting).
  v_rel := pg_temp.couple('s3b');
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'none');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.as_user(pg_temp.id('s3b-a'));
  PERFORM public.create_planning_category_from_gallery(pg_temp.id('s3b-w'), v_rel, 'baby');
  v_r := public.delete_planning_category(pg_temp.id('s3b-w'));   -- gallery categories stay deletable
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'expecting');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S3b deleted gallery Baby not re-added as starter', pg_temp.cat(v_rel, 'baby')::text, NULL);
  PERFORM pg_temp.want('S3b gallery offers Baby again, suggested first',
    pg_temp.gal(pg_temp.gallery(v_rel)), 'baby:true,next_visit:false,moving_house:false');

  -- Same-named custom category (any case) blocks the starter.
  v_rel := pg_temp.couple('s3c');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.as_user(pg_temp.id('s3c-a'));
  PERFORM public.create_planning_category(pg_temp.id('s3c-b'), v_rel, 'baby', 'baby', 'rose');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'expecting');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S3c custom "baby" blocks Baby starter', pg_temp.cat(v_rel, 'baby')::text, NULL);
  PERFORM pg_temp.want('S3c gallery hides Baby by name',
    (SELECT count(*) FROM jsonb_array_elements(pg_temp.gallery(v_rel)) x WHERE x ->> 'key' = 'baby')::text, '0');

  -- Gallery-made Events before the first home read: the read seeds no
  -- second Events (the unconditional starter is blocked the same way).
  v_rel := pg_temp.couple('s3d');
  PERFORM pg_temp.as_user(pg_temp.id('s3d-a'));
  v_r := public.create_planning_category_from_gallery(pg_temp.id('s3d-e'), v_rel, 'events');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('S3d gallery events style', (v_r ->> 'icon') || '/' || (v_r ->> 'color') || '/' || (v_r ->> 'name'),
    'party/violet/Events');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S3d one Events',
    (SELECT count(*) FROM public.planning_categories WHERE relationship_id = v_rel AND deleted_at IS NULL
     AND (seed_key = 'events' OR gallery_key = 'events'))::text, '1');
  PERFORM pg_temp.want('S3d no Events starter', pg_temp.cat(v_rel, 'events')::text, NULL);
END $$;

-- ---------------------------------------------------------------------------
-- S4: an unedited template re-personalises when its inputs change; an edited
-- one never; a change its blocks don't reference rebuilds nothing; reset
-- personalises. Events (no fit) is never rebuilt by a profile change.
DO $$
DECLARE v_rel uuid; v_blk uuid; v_trips text; v_todos text; v_ev text;
BEGIN
  v_rel := pg_temp.couple('s4');
  PERFORM pg_temp.profile(v_rel, 'engaged', 'together', 'none');
  PERFORM pg_temp.home(v_rel);
  v_trips := pg_temp.blocks(v_rel, 'trips');
  v_todos := pg_temp.blocks(v_rel, 'todos');
  v_ev := pg_temp.blocks(v_rel, 'events');

  -- children none -> yes: To-dos rebuilt (Book the kids' check-ups is 5th);
  -- Events and Trips (no fit) untouched.
  PERFORM pg_temp.profile(v_rel, 'engaged', 'together', 'yes');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S4 unedited todos rebuilt', pg_temp.items(v_rel, 'todos'),
    'Agree a wedding budget|Meet both families|Restock the basics|Pay the rent|Book the kids'' check-ups');
  IF pg_temp.blocks(v_rel, 'todos') = v_todos THEN RAISE EXCEPTION 'CONTRACT VIOLATED: S4 todos not rebuilt'; END IF;
  PERFORM pg_temp.want('S4 trips not rebuilt', pg_temp.blocks(v_rel, 'trips'), v_trips);
  PERFORM pg_temp.want('S4 events not rebuilt (no fit)', pg_temp.blocks(v_rel, 'events'), v_ev);
  PERFORM pg_temp.want('S4 one live todos block',
    (SELECT count(*) FROM public.planning_blocks WHERE entry_id = (pg_temp.tpl(v_rel, 'todos')).id AND deleted_at IS NULL)::text, '1');
  PERFORM pg_temp.want('S4 old todos items soft-deleted',
    (SELECT count(*) FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
     WHERE b.entry_id = (pg_temp.tpl(v_rel, 'todos')).id AND b.deleted_at IS NOT NULL AND i.deleted_at IS NULL)::text, '0');
  PERFORM pg_temp.want('S4 seed_version kept', (pg_temp.tpl(v_rel, 'todos')).seed_version::text, '1');

  -- Edit the To-dos template (add an item): seed_version NULL; a later
  -- profile change never touches it.
  SELECT id INTO v_blk FROM public.planning_blocks
  WHERE entry_id = (pg_temp.tpl(v_rel, 'todos')).id AND deleted_at IS NULL;
  PERFORM pg_temp.as_user(pg_temp.id('s4-a'));
  PERFORM public.add_planning_block_item(pg_temp.id('s4-item'), v_blk, 'Our own', NULL, NULL, NULL, NULL);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('S4 edit marks template', (pg_temp.tpl(v_rel, 'todos')).seed_version::text, NULL);
  v_todos := pg_temp.items(v_rel, 'todos');

  -- married (customary ceremony recorded): the edited To-dos is untouched;
  -- the Events template keeps its general items (no stage-driven items any
  -- more; customary rites are per wedding plan) and is not rebuilt.
  PERFORM pg_temp.want('S4 engaged events template: general items', pg_temp.items(v_rel, 'events'),
    'Venue|Food and drinks|Decorations|Photography|Music or DJ|Outfits|Venue|Food and drinks|Invites');
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'yes', '[{"year": 2026, "label": "customary"}]');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S4 edited todos untouched', pg_temp.items(v_rel, 'todos'), v_todos);
  PERFORM pg_temp.want('S4 married events template unchanged', pg_temp.items(v_rel, 'events'),
    'Venue|Food and drinks|Decorations|Photography|Music or DJ|Outfits|Venue|Food and drinks|Invites');
  PERFORM pg_temp.want('S4 events not rebuilt by a stage change', pg_temp.blocks(v_rel, 'events'), v_ev);
  PERFORM pg_temp.want('S4 events still present after stage left engaged',
    (SELECT count(*) FROM public.planning_categories WHERE relationship_id = v_rel AND seed_key = 'events')::text, '1');

  -- Reset template re-personalises the edited To-dos for today's profile.
  PERFORM pg_temp.as_user(pg_temp.id('s4-a'));
  PERFORM public.reset_planning_template(pg_temp.cat(v_rel, 'todos'));
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('S4 reset personalised', pg_temp.items(v_rel, 'todos'),
    'Review our budget together|Plan our anniversary|Restock the basics|Pay the rent|Book the kids'' check-ups');
  PERFORM pg_temp.want('S4 reset variant', (pg_temp.tpl(v_rel, 'todos')).seed_variant,
    'stage=married;living=together;children=yes');
  PERFORM pg_temp.want('S4 reset unedited again', (pg_temp.tpl(v_rel, 'todos')).seed_version::text, '1');

  -- Version bump still upgrades an unedited template (and personalises).
  UPDATE public.planning_starter_templates SET version = version + 1 WHERE seed_key = 'family';
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'yes', '[]');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S4 family upgraded', (pg_temp.tpl(v_rel, 'family')).seed_version::text,
    (SELECT version::text FROM public.planning_starter_templates WHERE seed_key = 'family'));
  PERFORM pg_temp.want('S4 a ceremonies change rebuilds no Events', pg_temp.blocks(v_rel, 'events'), v_ev);
END $$;

-- ---------------------------------------------------------------------------
-- S5: the pure helpers. Fallback only when nothing fit-tagged matched; cap;
-- keys stripped; blocks without items unchanged; when_unknown.
DO $$
DECLARE v jsonb;
BEGIN
  v := public.planning_v2_personalise_blocks(
    '[{"type":"checklist","payload":{"title":"T","max_items":2},"items":[
       {"text":"plain"},{"text":"d","fit":{"stage":["dating"]}},{"text":"e","fit":{"stage":["engaged"]}},
       {"text":"f","fallback":true}]},
      {"type":"text","payload":{"delta":[{"insert":"x\n"}]}}]', '{"stage":"dating"}');
  PERFORM pg_temp.want('S5 matched + plain, cap 2, no fallback', v::text,
    '[{"type": "checklist", "items": [{"text": "plain"}, {"text": "d"}], "payload": {"title": "T"}}, {"type": "text", "payload": {"delta": [{"insert": "x\n"}]}}]');
  v := public.planning_v2_personalise_blocks(
    '[{"type":"checklist","payload":{"title":"T"},"items":[{"text":"d","fit":{"stage":["dating"]}},{"text":"f","fallback":true}]}]',
    '{"stage":"married"}');
  PERFORM pg_temp.want('S5 fallback when nothing matched', v -> 0 ->> 'items', '[{"text": "f"}]');
  v := public.planning_v2_personalise_blocks(
    '[{"type":"checklist","payload":{"title":"T","min_items":3,"max_items":5},"items":[
       {"text":"d","fit":{"stage":["dating"]}},{"text":"x","fit":{"stage":["married"]}},
       {"text":"d","fallback":true},{"text":"f1","fallback":true},{"text":"f2","fallback":true}]}]',
    '{"stage":"dating"}');
  PERFORM pg_temp.want('S5 min_items tops up from fallback, skipping duplicates', v::text,
    '[{"type": "checklist", "items": [{"text": "d"}, {"text": "f1"}, {"text": "f2"}], "payload": {"title": "T"}}]');
  v := public.planning_v2_personalise_blocks(
    '[{"type":"checklist","payload":{"title":"T"},"items":[{"text":"c","fit":{"ceremonies":["customary"]}}]}]',
    '{"ceremonies":["church"]}');
  PERFORM pg_temp.want('S5 ceremonies label miss', v -> 0 ->> 'items', '[]');
  v := public.planning_v2_personalise_blocks(
    '[{"type":"checklist","payload":{"title":"T"},"items":[{"text":"c","fit":{"ceremonies":["customary"]}}]}]',
    '{"ceremonies":["church","customary"]}');
  PERFORM pg_temp.want('S5 ceremonies any label matches', v -> 0 ->> 'items', '[{"text": "c"}]');
  PERFORM pg_temp.want('S5 fit null matches', public.planning_v2_fit_matches(NULL, '{}', false)::text, 'true');
  PERFORM pg_temp.want('S5 unknown + when_unknown', public.planning_v2_fit_matches('{"living":["together"]}', '{"living":null}', true)::text, 'true');
  PERFORM pg_temp.want('S5 unknown, not when_unknown', public.planning_v2_fit_matches('{"living":["together"]}', '{}', false)::text, 'false');
  PERFORM pg_temp.want('S5 answered mismatch ignores when_unknown', public.planning_v2_fit_matches('{"living":["together"]}', '{"living":"long_distance"}', true)::text, 'false');
  PERFORM pg_temp.want('S5 AND across fields', public.planning_v2_fit_matches('{"living":["apart_nearby"],"stage":["dating","engaged"]}', '{"living":"apart_nearby","stage":"married"}', false)::text, 'false');
  PERFORM pg_temp.want('S5 variant: unreferenced value reads empty', public.planning_v2_seed_variant(
    '[{"type":"checklist","items":[{"text":"a","fit":{"stage":["dating"]}}]}]', '{"stage":"other"}'), 'stage=');
  PERFORM pg_temp.want('S5 variant: no fits -> NULL', public.planning_v2_seed_variant('[{"type":"text","payload":{}}]', '{"stage":"x"}'), NULL);
  PERFORM pg_temp.want('S5 profile of a couple without a row', public.planning_v2_couple_profile(gen_random_uuid())::text, '{}');
END $$;

-- ---------------------------------------------------------------------------
-- S6: gallery per couple: had ideas hidden (hidden still counts), fitting
-- ideas suggested and first, then rank; the old no-arg list unchanged.
DO $$
DECLARE v_rel uuid; v jsonb;
BEGIN
  -- No About us, seeded: Events is had (every couple's starter); the other
  -- three, none suggested, rank order.
  PERFORM pg_temp.want('S6 no profile', pg_temp.gal(pg_temp.gallery(pg_temp.id('s1a'))),
    'next_visit:false,moving_house:false,baby:false');
  -- Dating, apart nearby: Moving house suggested first.
  PERFORM pg_temp.want('S6 dating apart', pg_temp.gal(pg_temp.gallery(pg_temp.id('s1c'))),
    'moving_house:true,next_visit:false,baby:false');
  -- Engaged + apart nearby too (the stage list allows engaged). Before the
  -- first home read Events is offered (no fit, so never suggested); after it, had.
  v_rel := pg_temp.couple('s6e');
  PERFORM pg_temp.profile(v_rel, 'engaged', 'apart_nearby', NULL);
  PERFORM pg_temp.want('S6 engaged apart, before home read: Moving house suggested, Events offered',
    pg_temp.gal(pg_temp.gallery(v_rel)), 'moving_house:true,next_visit:false,events:false,baby:false');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S6 engaged apart, Events starter now had',
    pg_temp.gal(pg_temp.gallery(v_rel)), 'moving_house:true,next_visit:false,baby:false');
  -- Married, apart nearby: Moving house not suggested (dating/engaged only).
  v_rel := pg_temp.couple('s6m');
  PERFORM pg_temp.profile(v_rel, 'married', 'apart_nearby', NULL);
  PERFORM pg_temp.want('S6 married apart', pg_temp.gal(pg_temp.gallery(v_rel)),
    'next_visit:false,moving_house:false,events:false,baby:false');
  -- Long distance + expecting: Next visit and Baby are starters (had).
  v_rel := pg_temp.couple('s6l');
  PERFORM pg_temp.profile(v_rel, 'married', 'long_distance', 'expecting');
  PERFORM pg_temp.want('S6 long distance expecting, before home', pg_temp.gal(pg_temp.gallery(v_rel)),
    'next_visit:true,baby:true,moving_house:false,events:false');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.as_user(pg_temp.id('s6l-a'));
  PERFORM public.set_planning_category_hidden(pg_temp.cat(v_rel, 'next_visit'), true);
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('S6 hidden starter still had', pg_temp.gal(pg_temp.gallery(v_rel)),
    'moving_house:false');
  -- Gallery-added Moving house is had.
  PERFORM pg_temp.as_user(pg_temp.id('s6l-a'));
  PERFORM public.create_planning_category_from_gallery(pg_temp.id('s6l-m'), v_rel, 'moving_house');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('S6 gallery-added hidden (nothing left to offer)', pg_temp.gal(pg_temp.gallery(v_rel)), '');
  -- Old no-arg list: unchanged shape and order, no per-couple filtering.
  PERFORM pg_temp.as_user(pg_temp.id('s6l-a'));
  v := public.list_planning_gallery();
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('S6 old list keys', (SELECT string_agg(x ->> 'key', ',' ORDER BY n)
    FROM jsonb_array_elements(v) WITH ORDINALITY t(x, n)), 'next_visit,moving_house,events,baby');
  PERFORM pg_temp.want('S6 old list has no suggested', (SELECT bool_or(x ? 'suggested') FROM jsonb_array_elements(v) x)::text, 'false');
  PERFORM pg_temp.want('S6 old list fields', (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(v -> 0) k),
    'block_types,color,description,icon,key,name');
  -- New list carries the same fields + suggested (s6l has every idea now).
  PERFORM pg_temp.want('S6 new list fields', (SELECT string_agg(k, ',' ORDER BY k) FROM jsonb_object_keys(pg_temp.gallery(pg_temp.id('s6m')) -> 0) k),
    'block_types,color,description,icon,key,name,suggested');
END $$;

-- ---------------------------------------------------------------------------
-- S7: a gallery-made Events has the template's general bookings whatever
-- the couple's About us (customary rites are per wedding plan now), and the
-- Events gallery blocks stay identical to the starter's; gallery Moving house.
DO $$
DECLARE v_rel uuid;
BEGIN
  v_rel := pg_temp.couple('s7');
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'none', '[{"year": 2019, "label": "customary"}]');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.as_user(pg_temp.id('s7-a'));
  PERFORM public.create_planning_category_from_gallery(pg_temp.id('s7-w'), v_rel, 'events');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('S7 married (customary ceremony) gallery events: general items',
    pg_temp.items_of(pg_temp.id('s7-w')), 'Venue|Food and drinks|Decorations|Photography|Music or DJ|Outfits|Venue|Food and drinks|Invites');
  v_rel := pg_temp.couple('s7e');
  PERFORM pg_temp.profile(v_rel, 'engaged', 'apart_nearby', NULL);
  PERFORM pg_temp.as_user(pg_temp.id('s7e-a'));
  PERFORM public.create_planning_category_from_gallery(pg_temp.id('s7e-w'), v_rel, 'events');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('S7e engaged gallery events: no customary items in the template', pg_temp.items_of(pg_temp.id('s7e-w')),
    'Venue|Food and drinks|Decorations|Photography|Music or DJ|Outfits|Venue|Food and drinks|Invites');
  v_rel := pg_temp.couple('s7b');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.as_user(pg_temp.id('s7b-a'));
  PERFORM public.create_planning_category_from_gallery(pg_temp.id('s7b-w'), v_rel, 'events');
  PERFORM public.create_planning_category_from_gallery(pg_temp.id('s7b-m'), v_rel, 'moving_house');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('S7b gallery events items', pg_temp.items_of(pg_temp.id('s7b-w')),
    'Venue|Food and drinks|Decorations|Photography|Music or DJ|Outfits|Venue|Food and drinks|Invites');
  PERFORM pg_temp.want('S7b moving house items', pg_temp.items_of(pg_temp.id('s7b-m')),
    'Boxes and tape|Change our address|Move the internet|Final meter readings');
  PERFORM pg_temp.want('S7 starter events blocks = gallery blocks',
    ((SELECT blocks FROM public.planning_starter_templates WHERE seed_key = 'events')
      = (SELECT blocks FROM public.planning_gallery_templates WHERE key = 'events'))::text, 'true');
  -- Idempotent retry returns the category, no second template.
  PERFORM pg_temp.as_user(pg_temp.id('s7b-a'));
  PERFORM public.create_planning_category_from_gallery(pg_temp.id('s7b-w'), v_rel, 'events');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('S7b retry one template',
    (SELECT count(*) FROM public.planning_entries WHERE category_id = pg_temp.id('s7b-w') AND is_template)::text, '1');
  PERFORM pg_temp.want('S7b retry no duplicate blocks',
    (SELECT count(*) FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
     WHERE e.category_id = pg_temp.id('s7b-w') AND b.deleted_at IS NULL)::text,
    (SELECT jsonb_array_length(blocks)::text FROM public.planning_gallery_templates WHERE key = 'events'));
  -- To-dos and Family icons are accepted by restyle (allow-list).
  PERFORM pg_temp.as_user(pg_temp.id('s7b-a'));
  PERFORM public.update_planning_category(pg_temp.cat(v_rel, 'todos'), 'To-dos', 'check', 'green');
  PERFORM public.update_planning_category(pg_temp.cat(v_rel, 'todos'), 'To-dos', 'family', 'indigo');
  PERFORM pg_temp.no_user();
END $$;

-- ---------------------------------------------------------------------------
-- S8: access. Strangers, signed-out callers and inactive couples are refused;
-- grants: the per-couple gallery for authenticated only; helpers server-only.
DO $$
DECLARE v_rel uuid := pg_temp.id('s1c');
BEGIN
  PERFORM pg_temp.as_user(pg_temp.id('s1a-a'));     -- a member of another couple
  BEGIN PERFORM public.list_planning_gallery(v_rel); RAISE EXCEPTION 'CONTRACT VIOLATED: S8 non-member read gallery';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'planning:not_found' THEN RAISE; END IF; END;
  PERFORM pg_temp.no_user();
  BEGIN PERFORM public.list_planning_gallery(v_rel); RAISE EXCEPTION 'CONTRACT VIOLATED: S8 signed-out read gallery';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'planning:unauthenticated' THEN RAISE; END IF; END;
  UPDATE public.relationships SET status = 'ended' WHERE id = v_rel;
  PERFORM pg_temp.as_user(pg_temp.id('s1c-a'));
  BEGIN PERFORM public.list_planning_gallery(v_rel); RAISE EXCEPTION 'CONTRACT VIOLATED: S8 ended couple read gallery';
  EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'planning:inactive' THEN RAISE; END IF; END;
  PERFORM pg_temp.no_user();
  UPDATE public.relationships SET status = 'active' WHERE id = v_rel;

  PERFORM pg_temp.want('S8 gallery(uuid) authenticated',
    has_function_privilege('authenticated', 'public.list_planning_gallery(uuid)', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('S8 gallery(uuid) anon',
    has_function_privilege('anon', 'public.list_planning_gallery(uuid)', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('S8 gallery() still authenticated',
    has_function_privilege('authenticated', 'public.list_planning_gallery()', 'EXECUTE')::text, 'true');
  PERFORM pg_temp.want('S8 gallery() anon',
    has_function_privilege('anon', 'public.list_planning_gallery()', 'EXECUTE')::text, 'false');
  PERFORM pg_temp.want('S8 reset/from_gallery still authenticated-only',
    (has_function_privilege('authenticated', 'public.reset_planning_template(uuid)', 'EXECUTE')
     AND has_function_privilege('authenticated', 'public.create_planning_category_from_gallery(uuid,uuid,text)', 'EXECUTE')
     AND NOT has_function_privilege('anon', 'public.reset_planning_template(uuid)', 'EXECUTE')
     AND NOT has_function_privilege('anon', 'public.create_planning_category_from_gallery(uuid,uuid,text)', 'EXECUTE'))::text,
    'true');
  PERFORM pg_temp.want('S8 helpers server-only', (
    SELECT count(*) FROM unnest(ARRAY['public.planning_v2_fit_matches(jsonb,jsonb,boolean)',
                                      'public.planning_v2_personalise_blocks(jsonb,jsonb)',
                                      'public.planning_v2_seed_variant(jsonb,jsonb)',
                                      'public.planning_v2_couple_profile(uuid)',
                                      'public.planning_v2_ensure_starters(uuid)']) f,
                  unnest(ARRAY['anon','authenticated','public']) r
    WHERE has_function_privilege(r, f, 'EXECUTE'))::text, '0');
  PERFORM pg_temp.want('S8 template tables server-only', (
    SELECT count(*) FROM information_schema.role_table_grants
    WHERE grantee IN ('anon','authenticated','PUBLIC') AND table_schema = 'public'
      AND table_name IN ('planning_starter_templates','planning_gallery_templates'))::text, '0');
END $$;

-- ---------------------------------------------------------------------------
-- S9: the offers ledger (fix round 1, I1 + M2). A starter key, once seeded,
-- skipped as already had, or made from the gallery, is remembered for good:
-- the 30-day purge of a deleted category, a rename or a delete of a
-- same-named category never spawns an undeletable starter later.
DO $$
DECLARE v_rel uuid; v_r jsonb;
BEGIN
  -- S9a gallery Baby deleted, then purged for real (planning_v2_purge).
  v_rel := pg_temp.couple('s9a');
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'none');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.as_user(pg_temp.id('s9a-a'));
  PERFORM public.create_planning_category_from_gallery(pg_temp.id('s9a-w'), v_rel, 'baby');
  PERFORM public.delete_planning_category(pg_temp.id('s9a-w'));
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.want('S9a gallery add writes the ledger',
    (SELECT count(*) FROM public.planning_starter_offers WHERE relationship_id = v_rel AND seed_key = 'baby')::text, '1');
  UPDATE public.planning_block_items SET deleted_at = now() - interval '31 days'
   WHERE block_id IN (SELECT b.id FROM public.planning_blocks b JOIN public.planning_entries e ON e.id = b.entry_id
                      WHERE e.category_id = pg_temp.id('s9a-w'));
  UPDATE public.planning_blocks SET deleted_at = now() - interval '31 days'
   WHERE entry_id IN (SELECT id FROM public.planning_entries WHERE category_id = pg_temp.id('s9a-w'));
  UPDATE public.planning_entries SET deleted_at = now() - interval '31 days' WHERE category_id = pg_temp.id('s9a-w');
  UPDATE public.planning_categories SET deleted_at = now() - interval '31 days' WHERE id = pg_temp.id('s9a-w');
  PERFORM public.planning_v2_purge();
  PERFORM pg_temp.want('S9a purge removed the category',
    (SELECT count(*) FROM public.planning_categories WHERE id = pg_temp.id('s9a-w'))::text, '0');
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'expecting');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S9a purged gallery Baby never becomes a starter', pg_temp.cat(v_rel, 'baby')::text, NULL);

  -- S9b same-named category skipped, then renamed: still no starter.
  v_rel := pg_temp.couple('s9b');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.as_user(pg_temp.id('s9b-a'));
  PERFORM public.create_planning_category(pg_temp.id('s9b-f'), v_rel, 'Family', 'star', 'teal');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'yes');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S9b skip by name writes the ledger',
    (SELECT count(*) FROM public.planning_starter_offers WHERE relationship_id = v_rel AND seed_key = 'family')::text, '1');
  PERFORM pg_temp.as_user(pg_temp.id('s9b-a'));
  PERFORM public.update_planning_category(pg_temp.id('s9b-f'), 'Kids', 'star', 'teal');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S9b rename spawns no Family starter', pg_temp.cat(v_rel, 'family')::text, NULL);

  -- S9c same-named category skipped, then deleted, then purged: no starter.
  v_rel := pg_temp.couple('s9c');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.as_user(pg_temp.id('s9c-a'));
  PERFORM public.create_planning_category(pg_temp.id('s9c-b'), v_rel, 'Baby', 'baby', 'teal');
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'expecting');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.as_user(pg_temp.id('s9c-a'));
  PERFORM public.delete_planning_category(pg_temp.id('s9c-b'));
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S9c delete spawns no Baby starter', pg_temp.cat(v_rel, 'baby')::text, NULL);
  UPDATE public.planning_entries SET deleted_at = now() - interval '31 days' WHERE category_id = pg_temp.id('s9c-b');
  UPDATE public.planning_categories SET deleted_at = now() - interval '31 days' WHERE id = pg_temp.id('s9c-b');
  PERFORM public.planning_v2_purge();
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S9c purge spawns no Baby starter', pg_temp.cat(v_rel, 'baby')::text, NULL);
  PERFORM pg_temp.want('S9c Baby offered in the gallery again (deleted is not had)',
    pg_temp.gal(pg_temp.gallery(v_rel)), 'baby:true,next_visit:false,moving_house:false');

  -- S9f a same-named category deleted BEFORE the starter ever fitted (so
  -- never skipped, no ledger row) still blocks it: deleted counts as had.
  v_rel := pg_temp.couple('s9f');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.as_user(pg_temp.id('s9f-a'));
  PERFORM public.create_planning_category(pg_temp.id('s9f-b'), v_rel, 'Baby', 'baby', 'teal');
  PERFORM public.delete_planning_category(pg_temp.id('s9f-b'));
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.profile(v_rel, 'married', 'together', 'expecting');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S9f deleted same-named category blocks the starter', pg_temp.cat(v_rel, 'baby')::text, NULL);

  -- S9d seeding writes the ledger for every starter it adds (and only those).
  PERFORM pg_temp.want('S9d ledger = seeded starters (S1d)',
    (SELECT string_agg(seed_key, ',' ORDER BY seed_key) FROM public.planning_starter_offers
     WHERE relationship_id = pg_temp.id('s1d')),
    (SELECT string_agg(seed_key, ',' ORDER BY seed_key) FROM public.planning_categories
     WHERE relationship_id = pg_temp.id('s1d') AND seed_key IS NOT NULL));
  -- A gallery idea that is not a starter (Moving house) writes nothing.
  PERFORM pg_temp.want('S9d moving_house not in the ledger',
    (SELECT count(*) FROM public.planning_starter_offers WHERE seed_key = 'moving_house')::text, '0');

  -- S9e the ledger is server-only.
  PERFORM pg_temp.want('S9e ledger RLS on',
    (SELECT relrowsecurity::text FROM pg_class WHERE oid = 'public.planning_starter_offers'::regclass), 'true');
  PERFORM pg_temp.want('S9e ledger ungranted', (
    SELECT count(*) FROM information_schema.role_table_grants
    WHERE grantee IN ('anon','authenticated','PUBLIC') AND table_schema = 'public'
      AND table_name = 'planning_starter_offers')::text, '0');
END $$;

-- ---------------------------------------------------------------------------
-- S10: starters respect the 50-category limit (fix round 1, M3).
DO $$
DECLARE v_rel uuid; v_i int;
BEGIN
  v_rel := pg_temp.couple('s10');
  PERFORM pg_temp.home(v_rel);                                  -- 11 starters (Events included)
  PERFORM pg_temp.as_user(pg_temp.id('s10-a'));
  FOR v_i IN 1..39 LOOP
    PERFORM public.create_planning_category(pg_temp.id('s10-c' || v_i), v_rel, 'C' || v_i, 'star', 'teal');
  END LOOP;
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.profile(v_rel, 'engaged', 'long_distance', 'expecting');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S10 at the limit: no new starter',
    (SELECT count(*) FROM public.planning_categories WHERE relationship_id = v_rel AND deleted_at IS NULL)::text, '50');
  PERFORM pg_temp.want('S10 capped starter not remembered as offered',
    (SELECT count(*) FROM public.planning_starter_offers WHERE relationship_id = v_rel
     AND seed_key IN ('baby','next_visit'))::text, '0');
  PERFORM pg_temp.as_user(pg_temp.id('s10-a'));
  PERFORM public.delete_planning_category(pg_temp.id('s10-c1'));
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S10 below the limit: the first fitting starter is added, up to 50',
    (SELECT count(*) || ':' || string_agg(seed_key, ',') FILTER (WHERE seed_key IN ('baby','next_visit'))
     FROM public.planning_categories WHERE relationship_id = v_rel AND deleted_at IS NULL), '50:baby');
END $$;

-- ---------------------------------------------------------------------------
-- S11: conditional starters (Baby, Family, Next visit) and Events (every
-- couple's, 20261214103000) can be deleted (final fix pass I2); the others cannot; a deleted one is never
-- seeded again, also after the real 30-day purge. get_planning_home says
-- which categories can be deleted.
DO $$
DECLARE v_rel uuid; v_home jsonb; v_k text;
BEGIN
  PERFORM pg_temp.want('S11 deletable keys',
    (SELECT string_agg(seed_key, ',' ORDER BY seed_key) FROM public.planning_starter_templates WHERE deletable),
    'baby,events,family,next_visit');
  v_rel := pg_temp.couple('s11');
  PERFORM pg_temp.profile(v_rel, 'engaged', 'long_distance', 'yes');
  PERFORM pg_temp.home(v_rel);
  UPDATE public.couple_profiles SET children = 'expecting' WHERE relationship_id = v_rel;
  PERFORM pg_temp.home(v_rel);   -- adds Baby; Family stays (add-only)
  PERFORM pg_temp.as_user(pg_temp.id('s11-a'));
  v_home := public.get_planning_home(v_rel);
  PERFORM pg_temp.want('S11 home: deletable per category',
    (SELECT string_agg((c ->> 'seed_key') || '=' || (c ->> 'deletable'), ',' ORDER BY c ->> 'seed_key')
     FROM jsonb_array_elements(v_home -> 'categories') c WHERE c ->> 'seed_key' IN ('events','baby','family','next_visit','goals','todos')),
    'baby=true,events=true,family=true,goals=false,next_visit=true,todos=false');
  PERFORM public.create_planning_category(pg_temp.id('s11-c'), v_rel, 'Ours', 'star', 'teal');
  v_home := public.get_planning_home(v_rel);
  PERFORM pg_temp.want('S11 home: custom deletable',
    (SELECT c ->> 'deletable' FROM jsonb_array_elements(v_home -> 'categories') c WHERE c ->> 'id' = pg_temp.id('s11-c')::text), 'true');
  FOREACH v_k IN ARRAY ARRAY['events','baby','family','next_visit'] LOOP
    PERFORM public.delete_planning_category(pg_temp.cat(v_rel, v_k));
  END LOOP;
  FOREACH v_k IN ARRAY ARRAY['notes','goals','todos','trips','date_nights','wishlist','everyday'] LOOP
    BEGIN PERFORM public.delete_planning_category(pg_temp.cat(v_rel, v_k));
      RAISE EXCEPTION 'CONTRACT VIOLATED: S11 % starter deleted', v_k;
    EXCEPTION WHEN raise_exception THEN IF SQLERRM <> 'planning:invalid_input' THEN RAISE; END IF; END;
  END LOOP;
  PERFORM pg_temp.no_user();
  PERFORM pg_temp.home(v_rel); PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S11 deleted conditional starters stay deleted',
    (SELECT count(*) FROM public.planning_categories WHERE relationship_id = v_rel AND deleted_at IS NULL
     AND seed_key IN ('events','baby','family','next_visit'))::text, '0');
  PERFORM pg_temp.want('S11 gallery offers the deleted ideas again',
    (SELECT count(*) FROM jsonb_array_elements((pg_temp.gallery(v_rel))) x WHERE x ->> 'key' IN ('events','baby','next_visit'))::text, '3');
  -- Age everything past 30 days and run the real purge: still never re-seeded.
  UPDATE public.planning_block_items SET deleted_at = now() - interval '31 days'
   WHERE relationship_id = v_rel AND deleted_at IS NOT NULL;
  UPDATE public.planning_blocks SET deleted_at = now() - interval '31 days'
   WHERE relationship_id = v_rel AND deleted_at IS NOT NULL;
  UPDATE public.planning_entries SET deleted_at = now() - interval '31 days'
   WHERE relationship_id = v_rel AND deleted_at IS NOT NULL;
  UPDATE public.planning_categories SET deleted_at = now() - interval '31 days'
   WHERE relationship_id = v_rel AND deleted_at IS NOT NULL;
  PERFORM public.planning_v2_purge();
  PERFORM pg_temp.want('S11 purge removed the rows',
    (SELECT count(*) FROM public.planning_categories WHERE relationship_id = v_rel
     AND seed_key IN ('events','baby','family','next_visit'))::text, '0');
  PERFORM pg_temp.home(v_rel);
  PERFORM pg_temp.want('S11 never re-seeded after purge',
    (SELECT count(*) FROM public.planning_categories WHERE relationship_id = v_rel
     AND seed_key IN ('events','baby','family','next_visit'))::text, '0');
  -- The CHECK agrees with the column: an everyone-starter can't be soft-deleted directly.
  BEGIN
    UPDATE public.planning_categories SET deleted_at = now() WHERE id = pg_temp.cat(v_rel, 'goals');
    RAISE EXCEPTION 'CONTRACT VIOLATED: S11 CHECK allowed a deleted Goals';
  EXCEPTION WHEN check_violation THEN NULL;
  END;
END $$;

-- ---------------------------------------------------------------------------
-- S12: list_planning_todos shows open checklist items in the To-dos
-- category's plans even with no owner and no date (final fix pass I3),
-- flagged in_todos_category; other rules unchanged.
DO $$
DECLARE v_rel uuid; v_todos uuid; v_trips uuid; v_e uuid; v_b uuid; v_r jsonb; v_i int;
BEGIN
  v_rel := pg_temp.couple('s12');
  PERFORM pg_temp.home(v_rel);
  v_todos := pg_temp.cat(v_rel, 'todos'); v_trips := pg_temp.cat(v_rel, 'trips');
  PERFORM pg_temp.as_user(pg_temp.id('s12-a'));
  PERFORM public.create_planning_entry(pg_temp.id('s12-e1'), v_todos, 'This week', false, 'GHS');
  PERFORM public.add_planning_block(pg_temp.id('s12-b1'), pg_temp.id('s12-e1'), 'checklist', '{}', NULL, NULL, NULL);
  PERFORM public.add_planning_block_item(pg_temp.id('s12-i1'), pg_temp.id('s12-b1'), 'Plain', NULL, NULL, NULL, NULL);
  PERFORM public.add_planning_block_item(pg_temp.id('s12-i2'), pg_temp.id('s12-b1'), 'Mine', NULL, pg_temp.id('s12-a'), NULL, pg_temp.id('s12-i1'));
  PERFORM public.add_planning_block_item(pg_temp.id('s12-i3'), pg_temp.id('s12-b1'), 'Ticked', NULL, NULL, NULL, pg_temp.id('s12-i2'));
  PERFORM public.set_planning_block_item_checked(pg_temp.id('s12-i3'), true, gen_random_uuid());
  PERFORM public.add_planning_block_item(pg_temp.id('s12-i4'), pg_temp.id('s12-b1'), 'Dated', NULL, NULL, '2026-12-10', pg_temp.id('s12-i3'));
  -- A plan in Trips: an unowned, undated item stays out.
  PERFORM public.create_planning_entry(pg_temp.id('s12-e2'), v_trips, 'Lisbon', false, 'GHS');
  PERFORM public.add_planning_block(pg_temp.id('s12-b2'), pg_temp.id('s12-e2'), 'checklist', '{}', NULL, NULL, NULL);
  PERFORM public.add_planning_block_item(pg_temp.id('s12-i5'), pg_temp.id('s12-b2'), 'Trip plain', NULL, NULL, NULL, NULL);
  v_r := public.list_planning_todos(v_rel);
  PERFORM pg_temp.want('S12 rows (due asc nulls last, then title, place) with in_todos_category',
    (SELECT string_agg((t ->> 'text') || ':' || (t ->> 'in_todos_category'), ',' ORDER BY n)
     FROM jsonb_array_elements(v_r -> 'todos') WITH ORDINALITY x(t, n)),
    'Dated:true,Plain:true,Mine:true');
  -- Template items never show (the To-dos template has 3 fallback items).
  PERFORM pg_temp.want('S12 no template items',
    (SELECT count(*) FROM jsonb_array_elements(v_r -> 'todos') t WHERE t ->> 'entry_id' = (pg_temp.tpl(v_rel, 'todos')).id::text)::text, '0');
  -- An owned item elsewhere: in_todos_category false.
  PERFORM public.add_planning_block_item(pg_temp.id('s12-i6'), pg_temp.id('s12-b2'), 'Trip mine', NULL, pg_temp.id('s12-a'), NULL, NULL);
  v_r := public.list_planning_todos(v_rel);
  PERFORM pg_temp.want('S12 owned elsewhere flagged false',
    (SELECT t ->> 'in_todos_category' FROM jsonb_array_elements(v_r -> 'todos') t WHERE t ->> 'text' = 'Trip mine'), 'false');
  -- Hidden To-dos category: its items go.
  PERFORM public.set_planning_category_hidden(v_todos, true);
  v_r := public.list_planning_todos(v_rel);
  PERFORM pg_temp.want('S12 hidden To-dos category excluded',
    (SELECT string_agg(t ->> 'text', ',') FROM jsonb_array_elements(v_r -> 'todos') t), 'Trip mine');
  PERFORM public.set_planning_category_hidden(v_todos, false);
  -- Cap 200 still holds with To-dos items.
  FOR v_i IN 1..205 LOOP
    INSERT INTO public.planning_block_items (id, relationship_id, block_id, sort_key, text)
    VALUES (gen_random_uuid(), v_rel, pg_temp.id('s12-b1'), 'z' || lpad(v_i::text, 4, '0'), 'Bulk ' || v_i);
  END LOOP;
  v_r := public.list_planning_todos(v_rel);
  PERFORM pg_temp.want('S12 cap', jsonb_array_length(v_r -> 'todos') || ':' || (v_r ->> 'truncated'), '200:true');
  PERFORM pg_temp.no_user();
END $$;

-- A real call as anon is refused by the grant, before the function runs.
SET LOCAL ROLE anon;
DO $$
BEGIN
  PERFORM public.list_planning_gallery('c0f10000-0000-0000-0000-000000000000'::uuid);
  RAISE EXCEPTION 'CONTRACT VIOLATED: S8 anon executed list_planning_gallery(uuid)';
EXCEPTION WHEN insufficient_privilege THEN NULL;
END $$;
RESET ROLE;

DO $$ BEGIN RAISE NOTICE 'planning_personalised_starters_contracts: PASS'; END $$;
ROLLBACK;
