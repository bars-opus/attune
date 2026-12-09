-- Memories videos (docs/superpowers/plans/2026-12-07-memories-video-calendar-map.md,
-- Round 1): a photo block holds MP4 videos beside its photos. A video is
-- {rel}/{entry}/{id}.mp4 with its JPEG poster at {id}.jpg; paths lists the
-- .mp4, payload.videos[path] its duration and size. Posters go wherever
-- their video goes (planning_v2_photo_files): remove, purge, the orphan sweep.
-- Also re-creates add_planning_block, planning_v2_copy_blocks and
-- add_planning_photo (review fixes, at the end).
BEGIN;

-- Hosted storage: videos up to 25 MB (chat's ceiling); photos stay at 10 MB
-- in add_planning_photo. The local harness's stub has no such columns.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_schema = 'storage' AND table_name = 'buckets' AND column_name = 'file_size_limit') THEN
    EXECUTE $q$UPDATE storage.buckets SET file_size_limit = 26214400, allowed_mime_types = ARRAY['image/jpeg', 'video/mp4']
              WHERE id = 'planning-media'$q$;
  END IF;
END $$;

-- A photo block's files: each listed path, and a video's poster (the same
-- name, .jpg). Every delete and keep of planning media goes through this.
CREATE OR REPLACE FUNCTION public.planning_v2_photo_files(p_paths jsonb)
 RETURNS SETOF text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  SELECT f FROM jsonb_array_elements_text(coalesce(p_paths, '[]'::jsonb)) p,
    LATERAL (SELECT p UNION ALL SELECT regexp_replace(p, '\.mp4$', '.jpg') WHERE p ~ '\.mp4$') x(f);
$function$;

-- A video (MP4, compressed on the phone) with its JPEG poster at the same
-- name; both uploaded before this is called. Shares the 10-item limit.
CREATE OR REPLACE FUNCTION public.add_planning_video(p_block_id uuid, p_path text, p_duration_ms integer,
                                                    p_width integer, p_height integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_block  public.planning_blocks := public.planning_v2_lock_block(p_block_id);
  v_meta   jsonb;
  v_poster text;
  v_paths  jsonb;
BEGIN
  IF v_block.block_type <> 'photo' THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}'); END IF;
  IF p_path IS NULL OR p_path !~ ('^' || v_block.relationship_id || '/' || v_block.entry_id || '/[A-Za-z0-9._-]{1,100}\.mp4$') THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"path"}');
  END IF;
  IF p_duration_ms IS NULL OR p_duration_ms NOT BETWEEN 1 AND 185000
     OR p_width IS NULL OR p_width NOT BETWEEN 1 AND 4096 OR p_height IS NULL OR p_height NOT BETWEEN 1 AND 4096 THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"video"}');
  END IF;
  SELECT metadata INTO v_meta FROM storage.objects WHERE bucket_id = 'planning-media' AND name = p_path;
  IF NOT FOUND OR coalesce(v_meta ->> 'mimetype', '') <> 'video/mp4'
     OR coalesce((v_meta ->> 'size')::bigint, 0) NOT BETWEEN 1 AND 26214400 THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"path"}');
  END IF;
  -- Listed once per plan (as add_planning_photo).
  IF EXISTS (SELECT 1 FROM public.planning_blocks b WHERE b.entry_id = v_block.entry_id AND b.id <> p_block_id
              AND b.block_type = 'photo' AND b.deleted_at IS NULL AND b.payload -> 'paths' ? p_path) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"path"}');
  END IF;
  v_poster := regexp_replace(p_path, '\.mp4$', '.jpg');
  SELECT metadata INTO v_meta FROM storage.objects WHERE bucket_id = 'planning-media' AND name = v_poster;
  IF NOT FOUND OR coalesce(v_meta ->> 'mimetype', '') <> 'image/jpeg'
     OR coalesce((v_meta ->> 'size')::bigint, 0) NOT BETWEEN 1 AND 10485760 THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"poster"}');
  END IF;
  v_paths := coalesce(v_block.payload -> 'paths', '[]'::jsonb);
  IF v_paths ? p_path THEN RETURN public.planning_v2_block_object(p_block_id); END IF;
  IF jsonb_array_length(v_paths) >= 10 THEN
    PERFORM public.planning_v2_fail('limit_reached', '{"limit":"photos_per_block"}');
  END IF;
  UPDATE public.planning_blocks
     SET payload = payload || jsonb_build_object(
           'paths', v_paths || to_jsonb(p_path),
           'videos', coalesce(payload -> 'videos', '{}'::jsonb) || jsonb_build_object(p_path,
             jsonb_build_object('duration_ms', p_duration_ms, 'width', p_width, 'height', p_height))),
         version = version + 1
   WHERE id = p_block_id;
  PERFORM public.planning_v2_touch_entry(v_block.entry_id, auth.uid());
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_block_object(p_block_id);
END;
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_validate_block(p_type text, p_payload jsonb, p_date_start date, p_date_end date)
 RETURNS text
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_col  jsonb;
  v_keys text[] := '{}';
BEGIN
  IF p_payload IS NULL OR jsonb_typeof(p_payload) <> 'object' THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"payload"}');
  END IF;
  IF octet_length(p_payload::text) > 16384 THEN
    PERFORM public.planning_v2_fail('limit_reached', '{"limit":"payload_bytes"}');
  END IF;
  -- A countdown may hold its own date (20261214100800).
  IF p_type NOT IN ('date', 'countdown') AND (p_date_start IS NOT NULL OR p_date_end IS NOT NULL) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"date"}');
  END IF;
  IF NOT public.planning_v2_title_ok(p_payload) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"title"}');
  END IF;

  CASE p_type
  WHEN 'text' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['delta']) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"payload"}');
    END IF;
    RETURN public.planning_validate_delta(p_payload -> 'delta');
  -- mode: 'groceries' makes a checklist a shopping list (Round 3).
  WHEN 'checklist' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','mode'])
       OR (p_payload ? 'mode' AND (p_payload -> 'mode') IS DISTINCT FROM '"groceries"'::jsonb) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"payload"}');
    END IF;
  WHEN 'expenses', 'date_poll', 'dual_clock', 'wishlist' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title']) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"payload"}');
    END IF;
  WHEN 'budget' THEN
    -- source_block_id: the Expenses or table block it counts (any uuid is
    -- stored; planning_v2_block_computed only follows one in this plan).
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','source_block_id'])
       OR (p_payload ? 'source_block_id' AND jsonb_typeof(p_payload -> 'source_block_id') <> 'null'
           AND NOT public.planning_v2_is_uuid(p_payload -> 'source_block_id')) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"payload"}');
    END IF;
  WHEN 'date' THEN
    -- poll_history is written only by lock_planning_poll.
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','poll_history'])
       OR (p_payload ? 'poll_history' AND (jsonb_typeof(p_payload -> 'poll_history') <> 'array'
           OR jsonb_array_length(p_payload -> 'poll_history') > 20)) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"payload"}');
    END IF;
    IF p_date_end IS NOT NULL AND (p_date_start IS NULL OR p_date_end < p_date_start) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"date"}');
    END IF;
  WHEN 'countdown' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','date_block_id'])
       OR (p_payload ? 'date_block_id' AND jsonb_typeof(p_payload -> 'date_block_id') <> 'null'
           AND NOT public.planning_v2_is_uuid(p_payload -> 'date_block_id')) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"date_block_id"}');
    END IF;
    IF p_date_end IS NOT NULL AND (p_date_start IS NULL OR p_date_end < p_date_start) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"date"}');
    END IF;
  WHEN 'progress' THEN
    -- Round 5: mode 'habit' ("n times a week"); checkin: the weekly check-in switch.
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','mode','unit','checklist_block_id','date_block_id','checkin'])
       OR coalesce(p_payload ->> 'mode', '') NOT IN ('numeric', 'checklist', 'habit')
       OR (p_payload ? 'checkin' AND jsonb_typeof(p_payload -> 'checkin') <> 'boolean')
       OR coalesce(p_payload ->> 'unit', 'count') NOT IN ('count', 'money')
       OR (p_payload ? 'checklist_block_id' AND jsonb_typeof(p_payload -> 'checklist_block_id') <> 'null'
           AND NOT public.planning_v2_is_uuid(p_payload -> 'checklist_block_id'))
       -- date_block_id: the date it is due by (its pace).
       OR (p_payload ? 'date_block_id' AND jsonb_typeof(p_payload -> 'date_block_id') <> 'null'
           AND NOT public.planning_v2_is_uuid(p_payload -> 'date_block_id')) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"progress"}');
    END IF;
  WHEN 'table' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','columns','group_by'])
       OR jsonb_typeof(p_payload -> 'columns') IS DISTINCT FROM 'array'
       OR jsonb_array_length(p_payload -> 'columns') NOT BETWEEN 1 AND 12 THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"columns"}');
    END IF;
    FOR v_col IN SELECT value FROM jsonb_array_elements(p_payload -> 'columns') LOOP
      IF jsonb_typeof(v_col) <> 'object'
         OR NOT public.planning_v2_keys_within(v_col, ARRAY['key','label','type','hint','options'])
         -- hint: a short example shown in the column's empty field.
         OR (v_col ? 'hint' AND (jsonb_typeof(v_col -> 'hint') <> 'string'
             OR char_length(btrim(v_col ->> 'hint')) NOT BETWEEN 1 AND 60))
         OR coalesce(v_col ->> 'key', '') !~ '^c[0-9]{1,2}$'
         OR (v_col ->> 'key') = ANY (v_keys)
         OR char_length(btrim(coalesce(v_col ->> 'label', ''))) NOT BETWEEN 1 AND 40
         OR coalesce(v_col ->> 'type', '') NOT IN ('text','number','money','date','check','person','choice') THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"columns"}');
      END IF;
      -- Round 6: a choice column has 1-12 distinct options (1-30 chars);
      -- no other column has options.
      IF (v_col ->> 'type' = 'choice') IS DISTINCT FROM (v_col ? 'options') THEN
        PERFORM public.planning_v2_fail('invalid_input', '{"field":"columns"}');
      END IF;
      IF v_col ? 'options' THEN
        IF jsonb_typeof(v_col -> 'options') <> 'array'
           OR jsonb_array_length(v_col -> 'options') NOT BETWEEN 1 AND 12 THEN
          PERFORM public.planning_v2_fail('invalid_input', '{"field":"columns"}');
        END IF;
        IF EXISTS (SELECT 1 FROM jsonb_array_elements(v_col -> 'options') o
                   WHERE jsonb_typeof(o) <> 'string' OR char_length(btrim(o #>> '{}')) NOT BETWEEN 1 AND 30)
           OR (SELECT count(DISTINCT lower(btrim(o #>> '{}'))) FROM jsonb_array_elements(v_col -> 'options') o)
              <> jsonb_array_length(v_col -> 'options') THEN
          PERFORM public.planning_v2_fail('invalid_input', '{"field":"columns"}');
        END IF;
      END IF;
      v_keys := v_keys || (v_col ->> 'key');
    END LOOP;
    -- Round 7: grouped by day, through one of its own date columns.
    IF p_payload ? 'group_by' AND jsonb_typeof(p_payload -> 'group_by') <> 'null'
       AND (jsonb_typeof(p_payload -> 'group_by') <> 'string' OR NOT EXISTS (
             SELECT 1 FROM jsonb_array_elements(p_payload -> 'columns') c
             WHERE c ->> 'key' = p_payload ->> 'group_by' AND c ->> 'type' = 'date')) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"group_by"}');
    END IF;
  -- Round 6: a list each of you hearts privately (names or ideas).
  WHEN 'pick_list' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','kind'])
       OR coalesce(p_payload ->> 'kind', '') NOT IN ('names', 'ideas') THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"payload"}');
    END IF;
  WHEN 'photo' THEN
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','paths','videos'])
       OR (p_payload ? 'paths' AND (jsonb_typeof(p_payload -> 'paths') <> 'array'
           OR jsonb_array_length(p_payload -> 'paths') > 10))
       OR (p_payload ? 'videos' AND jsonb_typeof(p_payload -> 'videos') <> 'object') THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"paths"}');
    END IF;
  WHEN 'link' THEN
    -- A template's link has only a label until the couple adds the address.
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['url','label','preview'])
       OR (p_payload ? 'url' AND (jsonb_typeof(p_payload -> 'url') <> 'string'
           OR char_length(p_payload ->> 'url') > 2048
           OR (p_payload ->> 'url') !~* '^https?://[^[:space:]]+$'))
       OR (p_payload ? 'label' AND char_length(btrim(coalesce(p_payload ->> 'label', ''))) NOT BETWEEN 1 AND 80) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"url"}');
    END IF;
  WHEN 'place' THEN
    -- A template's place has only a title until the couple picks one.
    IF NOT public.planning_v2_keys_within(p_payload, ARRAY['title','name','address','lat','lng'])
       OR (p_payload ? 'name' AND char_length(btrim(coalesce(p_payload ->> 'name', ''))) NOT BETWEEN 1 AND 120)
       OR (NOT p_payload ? 'name' AND (p_payload ? 'address' OR p_payload ? 'lat' OR p_payload ? 'lng'))
       OR char_length(coalesce(p_payload ->> 'address', '')) > 300
       OR (p_payload ? 'lat' AND (jsonb_typeof(p_payload -> 'lat') <> 'number'
           OR (p_payload ->> 'lat')::numeric NOT BETWEEN -90 AND 90))
       OR (p_payload ? 'lng' AND (jsonb_typeof(p_payload -> 'lng') <> 'number'
           OR (p_payload ->> 'lng')::numeric NOT BETWEEN -180 AND 180)) THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"place"}');
    END IF;
  ELSE
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}');
  END CASE;
  RETURN NULL;
END;
$function$;

CREATE OR REPLACE FUNCTION public.update_planning_block(p_id uuid, p_version integer, p_payload jsonb, p_date_start date, p_date_end date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_entry_id uuid;
  v_entry    public.planning_entries;
  v_row      public.planning_blocks;
  v_plain    text;
  v_payload  jsonb := coalesce(p_payload, '{}'::jsonb);
  v_stale    text[];
  v_ren      jsonb;
  v_key      text;
  v_map      jsonb;
  v_ncol     jsonb;
BEGIN
  SELECT entry_id INTO v_entry_id FROM public.planning_blocks WHERE id = p_id AND deleted_at IS NULL;
  IF NOT FOUND THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  v_entry := public.planning_v2_lock_entry(v_entry_id);
  SELECT * INTO v_row FROM public.planning_blocks WHERE id = p_id FOR UPDATE;
  IF v_row.deleted_at IS NOT NULL THEN PERFORM public.planning_v2_fail('not_found'); END IF;
  IF p_version IS DISTINCT FROM v_row.version THEN
    PERFORM public.planning_v2_fail('stale_version',
      jsonb_build_object('current', public.planning_v2_block_object(p_id)));
  END IF;
  IF v_row.block_type = 'photo' THEN
    v_payload := (v_payload - 'paths' - 'videos') || jsonb_build_object('paths', coalesce(v_row.payload -> 'paths', '[]'::jsonb));
    -- A video's details are the server's (add_planning_video), as its paths.
    IF v_row.payload ? 'videos' THEN
      v_payload := v_payload || jsonb_build_object('videos', v_row.payload -> 'videos');
    END IF;
  ELSIF v_row.block_type = 'date' THEN
    v_payload := v_payload - 'poll_history';
    IF v_row.payload ? 'poll_history' THEN
      v_payload := v_payload || jsonb_build_object('poll_history', v_row.payload -> 'poll_history');
    END IF;
  ELSIF v_row.block_type = 'checklist' THEN
    -- A shopping list stays one: mode is the server's, never the client's.
    v_payload := v_payload - 'mode';
    IF v_row.payload ? 'mode' THEN
      v_payload := v_payload || jsonb_build_object('mode', v_row.payload -> 'mode');
    END IF;
  ELSIF v_row.block_type = 'pick_list' THEN
    -- Fix M1: names stay names (the adder stays hidden), ideas stay ideas.
    IF (v_payload ->> 'kind') IS DISTINCT FROM (v_row.payload ->> 'kind') THEN
      PERFORM public.planning_v2_fail('invalid_input', '{"field":"kind"}');
    END IF;
  ELSIF v_row.block_type = 'table' THEN
    -- Fix M3: renamed choice options ({"key": {"old": "new"}}), never stored.
    v_ren := v_payload -> 'renames';
    v_payload := v_payload - 'renames';
  ELSIF v_row.block_type = 'link' THEN
    v_payload := v_payload - 'preview';
    IF (v_payload ->> 'url') IS NOT DISTINCT FROM (v_row.payload ->> 'url') THEN
      IF v_row.payload ? 'preview' THEN
        v_payload := v_payload || jsonb_build_object('preview', v_row.payload -> 'preview');
      END IF;
    ELSIF v_row.payload -> 'preview' ->> 'image_path' IS NOT NULL THEN
      PERFORM public.queue_media_deletion('planning-media', v_row.payload -> 'preview' ->> 'image_path');
    END IF;
  END IF;
  v_plain := public.planning_v2_validate_block(v_row.block_type, v_payload, p_date_start, p_date_end);
  IF v_row.block_type = 'table' THEN
    SELECT array_agg(o ->> 'key') INTO v_stale FROM jsonb_array_elements(v_row.payload -> 'columns') o
    WHERE NOT EXISTS (SELECT 1 FROM jsonb_array_elements(v_payload -> 'columns') n
                      WHERE n ->> 'key' = o ->> 'key' AND n ->> 'type' = o ->> 'type');
    IF v_stale IS NOT NULL THEN
      -- Deleted rows too, so an Undo can't bring stale values back.
      UPDATE public.planning_block_items SET cells = cells - v_stale, version = version + 1
      WHERE block_id = p_id AND cells ?| v_stale;
    END IF;
    IF v_ren IS NOT NULL AND jsonb_typeof(v_ren) <> 'null' THEN
      IF jsonb_typeof(v_ren) <> 'object' THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"renames"}'); END IF;
      FOR v_key, v_map IN SELECT key, value FROM jsonb_each(v_ren) LOOP
        v_ncol := (SELECT n FROM jsonb_array_elements(v_payload -> 'columns') n
                    WHERE n ->> 'key' = v_key AND n ->> 'type' = 'choice' LIMIT 1);
        IF v_ncol IS NULL OR jsonb_typeof(v_map) <> 'object' OR EXISTS (
             SELECT 1 FROM jsonb_each(v_map) m
              WHERE jsonb_typeof(m.value) <> 'string' OR NOT ((v_ncol -> 'options') @> jsonb_build_array(m.value))) THEN
          PERFORM public.planning_v2_fail('invalid_input', '{"field":"renames"}');
        END IF;
        -- One statement, so a swap (A->B, B->A) lands right. Deleted rows
        -- too, so an Undo brings back the new name.
        UPDATE public.planning_block_items
           SET cells = cells || jsonb_build_object(v_key, v_map -> (cells ->> v_key)), version = version + 1
         WHERE block_id = p_id AND jsonb_typeof(cells -> v_key) = 'string'
           AND v_map ? (cells ->> v_key) AND v_map ->> (cells ->> v_key) <> cells ->> v_key;
      END LOOP;
    END IF;
  END IF;
  UPDATE public.planning_blocks
     SET payload = v_payload, plain_text = v_plain,
         date_start = p_date_start, date_end = p_date_end, version = version + 1
   WHERE id = p_id;
  IF v_row.block_type = 'progress' THEN PERFORM public.planning_v2_maybe_celebrate(v_entry_id, auth.uid()); END IF;
  PERFORM public.planning_v2_touch_entry(v_entry_id, auth.uid());
  PERFORM public.bump_planning_signal(v_entry.relationship_id);
  RETURN public.planning_v2_block_object(p_id);
END;
$function$;

CREATE OR REPLACE FUNCTION public.remove_planning_photo(p_block_id uuid, p_path text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE v_block public.planning_blocks := public.planning_v2_lock_block(p_block_id);
BEGIN
  IF v_block.block_type <> 'photo' THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}'); END IF;
  IF coalesce(v_block.payload -> 'paths', '[]'::jsonb) ? p_path THEN
    UPDATE public.planning_blocks
       SET payload = payload || jsonb_build_object('paths', (
             SELECT coalesce(jsonb_agg(p), '[]'::jsonb) FROM jsonb_array_elements_text(payload -> 'paths') p WHERE p <> p_path))
           || CASE WHEN payload ? 'videos' THEN jsonb_build_object('videos', (payload -> 'videos') - p_path) ELSE '{}'::jsonb END,
           version = version + 1
     WHERE id = p_block_id;
    -- A video goes with its poster.
    PERFORM public.queue_media_deletion('planning-media', f)
       FROM public.planning_v2_photo_files(jsonb_build_array(p_path)) f;
    PERFORM public.planning_v2_touch_entry(v_block.entry_id, auth.uid());
    PERFORM public.bump_planning_signal(v_block.relationship_id);
  END IF;
  RETURN public.planning_v2_block_object(p_block_id);
END;
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_purge()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_cutoff timestamptz := now() - interval '30 days';
  v_items int := 0; v_blocks int := 0; v_entries int := 0; v_cats int := 0; v_ops int := 0;
  v_n int;
  v_i int;
BEGIN
  -- Queue photo and preview files of every block about to be purged
  -- (directly deleted, or deleted with its plan or category).
  PERFORM public.queue_media_deletion('planning-media', f)
  FROM public.planning_blocks b
  CROSS JOIN LATERAL (
    SELECT public.planning_v2_photo_files(b.payload -> 'paths') AS f
    UNION ALL SELECT b.payload -> 'preview' ->> 'image_path') files
  WHERE b.deleted_at < v_cutoff AND files.f IS NOT NULL;

  -- A wish's preview picture, with its wish (or its block).
  PERFORM public.queue_media_deletion('planning-media', i.link_preview ->> 'image_path')
  FROM public.planning_block_items i JOIN public.planning_blocks b ON b.id = i.block_id
  WHERE (i.deleted_at < v_cutoff OR b.deleted_at < v_cutoff) AND i.link_preview ? 'image_path';

  -- Uploads nothing points at after a day: a photo whose attach failed, a
  -- preview image whose write lost a race (M4). Soft-deleted blocks still
  -- count as pointing, so an Undo never loses its file.
  PERFORM public.queue_media_deletion('planning-media', o.name)
  FROM storage.objects o
  WHERE o.bucket_id = 'planning-media' AND o.created_at < now() - interval '1 day'
    AND o.name NOT IN (
      SELECT r.name FROM (
        SELECT public.planning_v2_photo_files(payload -> 'paths') AS name
        FROM public.planning_blocks WHERE block_type = 'photo'
        UNION
        SELECT payload -> 'preview' ->> 'image_path' FROM public.planning_blocks
        WHERE block_type = 'link' AND payload -> 'preview' ? 'image_path'
        UNION
        SELECT link_preview ->> 'image_path' FROM public.planning_block_items
        WHERE link_preview ? 'image_path') r
      WHERE r.name IS NOT NULL);

  FOR v_i IN 1..20 LOOP
    DELETE FROM public.planning_block_items WHERE id IN (
      SELECT id FROM public.planning_block_items WHERE deleted_at < v_cutoff LIMIT 5000);
    GET DIAGNOSTICS v_n = ROW_COUNT; v_items := v_items + v_n; EXIT WHEN v_n < 5000;
  END LOOP;
  FOR v_i IN 1..20 LOOP
    DELETE FROM public.planning_blocks WHERE id IN (
      SELECT id FROM public.planning_blocks WHERE deleted_at < v_cutoff LIMIT 5000);
    GET DIAGNOSTICS v_n = ROW_COUNT; v_blocks := v_blocks + v_n; EXIT WHEN v_n < 5000;
  END LOOP;
  FOR v_i IN 1..20 LOOP
    DELETE FROM public.planning_entries WHERE id IN (
      SELECT id FROM public.planning_entries WHERE deleted_at < v_cutoff LIMIT 5000);
    GET DIAGNOSTICS v_n = ROW_COUNT; v_entries := v_entries + v_n; EXIT WHEN v_n < 5000;
  END LOOP;
  FOR v_i IN 1..20 LOOP
    DELETE FROM public.planning_categories WHERE id IN (
      SELECT id FROM public.planning_categories WHERE deleted_at < v_cutoff LIMIT 5000);
    GET DIAGNOSTICS v_n = ROW_COUNT; v_cats := v_cats + v_n; EXIT WHEN v_n < 5000;
  END LOOP;
  DELETE FROM public.planning_link_preview_requests WHERE requested_at < now() - interval '1 day';
  DELETE FROM public.planning_link_previews WHERE fetched_at < now() - interval '7 days';

  FOR v_i IN 1..20 LOOP
    DELETE FROM public.planning_applied_ops WHERE op_id IN (
      SELECT op_id FROM public.planning_applied_ops WHERE applied_at < now() - interval '7 days' LIMIT 5000);
    GET DIAGNOSTICS v_n = ROW_COUNT; v_ops := v_ops + v_n; EXIT WHEN v_n < 5000;
  END LOOP;
  RETURN jsonb_build_object('items', v_items, 'blocks', v_blocks, 'entries', v_entries,
                            'categories', v_cats, 'ops', v_ops);
END;
$function$;

-- Review fixes (2026-12-07): a new block or a copy never carries videos; a
-- poster is never a photo; a file is listed once per plan.
CREATE OR REPLACE FUNCTION public.add_planning_block(p_id uuid, p_entry_id uuid, p_block_type text, p_payload jsonb, p_date_start date, p_date_end date, p_after_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_entry   public.planning_entries := public.planning_v2_lock_entry(p_entry_id);
  v_actor   uuid := auth.uid();
  v_row     public.planning_blocks;
  v_plain   text;
  v_count   int;
  v_payload jsonb := coalesce(p_payload, '{}'::jsonb);
BEGIN
  SELECT * INTO v_row FROM public.planning_blocks WHERE id = p_id;
  IF FOUND THEN
    IF v_row.entry_id = p_entry_id AND v_row.block_type = p_block_type AND v_row.deleted_at IS NULL THEN
      RETURN public.planning_v2_block_object(p_id);
    END IF;
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"id"}');
  END IF;
  -- A video's details are the server's (add_planning_video), as its paths.
  IF p_block_type = 'photo' THEN v_payload := (v_payload - 'paths' - 'videos') || '{"paths":[]}'::jsonb; END IF;
  IF p_block_type = 'link' THEN v_payload := v_payload - 'preview'; END IF;
  IF p_block_type = 'date' THEN v_payload := v_payload - 'poll_history'; END IF;
  v_plain := public.planning_v2_validate_block(p_block_type, v_payload, p_date_start, p_date_end);
  SELECT count(*) INTO v_count FROM public.planning_blocks WHERE entry_id = p_entry_id AND deleted_at IS NULL;
  IF v_count >= 200 THEN PERFORM public.planning_v2_fail('limit_reached', '{"limit":"blocks_per_entry"}'); END IF;

  INSERT INTO public.planning_blocks (id, relationship_id, entry_id, created_by, block_type, sort_key,
                                      payload, plain_text, date_start, date_end)
  VALUES (p_id, v_entry.relationship_id, p_entry_id, v_actor, p_block_type,
          public.planning_v2_key_after_block(p_entry_id, p_after_id, p_id),
          v_payload, v_plain, p_date_start, p_date_end)
  RETURNING * INTO v_row;
  IF char_length(v_row.sort_key) > 32 THEN PERFORM public.planning_v2_rebalance_blocks(p_entry_id); END IF;
  PERFORM public.planning_v2_touch_entry(p_entry_id, v_actor);
  PERFORM public.bump_planning_signal(v_entry.relationship_id);
  RETURN public.planning_v2_block_object(p_id);
END;
$function$;

CREATE OR REPLACE FUNCTION public.planning_v2_copy_blocks(p_rel uuid, p_src uuid, p_dst uuid, p_actor uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_b       public.planning_blocks;
  v_new     uuid;
  v_payload jsonb;
  v_map     jsonb := '{}'::jsonb;
  v_ref     text;
  v_checks  text[];
  v_tpl     boolean := (SELECT is_template FROM public.planning_entries WHERE id = p_dst);
BEGIN
  FOR v_b IN SELECT * FROM public.planning_blocks
             WHERE entry_id = p_src AND deleted_at IS NULL ORDER BY sort_key, id LOOP
    v_new := gen_random_uuid();
    v_map := v_map || jsonb_build_object(v_b.id::text, v_new::text);
    v_payload := v_b.payload;
    IF v_b.block_type = 'photo' THEN v_payload := (v_payload - 'videos') || '{"paths":[]}'::jsonb; END IF;
    IF v_b.block_type = 'link' AND v_payload ? 'preview' THEN
      v_payload := jsonb_set(v_payload, '{preview}', (v_payload -> 'preview') - 'image_path');
    END IF;
    INSERT INTO public.planning_blocks (id, relationship_id, entry_id, created_by, block_type, sort_key,
      payload, plain_text, date_start, date_end, target_minor, target_currency)
    VALUES (v_new, p_rel, p_dst, p_actor, v_b.block_type, v_b.sort_key,
      v_payload, v_b.plain_text, v_b.date_start, v_b.date_end, v_b.target_minor, v_b.target_currency);
    -- Contributions belong to the occasion they were made for.
    CONTINUE WHEN v_b.block_type = 'progress';
    -- So do yes/no cells ("Paid ✓"); the rest of a row is the plan's shape.
    v_checks := CASE WHEN v_b.block_type = 'table' THEN ARRAY(
                  SELECT c ->> 'key' FROM jsonb_array_elements(v_b.payload -> 'columns') c WHERE c ->> 'type' = 'check')
                ELSE '{}'::text[] END;
    INSERT INTO public.planning_block_items (id, relationship_id, block_id, created_by, sort_key, text, section,
      assigned_to, due_date, amount_minor, currency, split_share_minor, split_pct, date_start, date_end, cells,
      wish_owner, url, link_preview, notes, important, quantity, unit, repeat_rule, topup)
    SELECT gen_random_uuid(), p_rel, v_new, p_actor, sort_key, text, section,
      assigned_to,
      -- A bill comes round again: a past due date on an expense moves to the
      -- same day of the first month that isn't past (clamped to its last
      -- day). Anything else keeps its date.
      CASE WHEN v_b.block_type = 'expenses' AND due_date < current_date
           THEN public.planning_v2_next_due(due_date, current_date) ELSE due_date END,
      amount_minor, currency, split_share_minor, split_pct, date_start, date_end,
      CASE WHEN cells IS NULL THEN NULL ELSE cells - v_checks END,
      -- A wish keeps who wished it and what it is; its preview picture is in
      -- the source plan's folder (re-fetched on the next edit).
      CASE WHEN v_b.block_type = 'wishlist' THEN wish_owner END,
      CASE WHEN v_b.block_type = 'wishlist' THEN url END,
      CASE WHEN v_b.block_type = 'wishlist' THEN link_preview - 'image_path' END,
      CASE WHEN v_b.block_type IN ('wishlist', 'pick_list') THEN notes END,
      CASE WHEN v_b.block_type = 'wishlist' THEN important ELSE false END,
      -- A shopping list keeps how much of each (Round 3).
      CASE WHEN v_b.payload ->> 'mode' = 'groceries' THEN quantity END,
      CASE WHEN v_b.payload ->> 'mode' = 'groceries' THEN unit END,
      -- A bill keeps repeating (Round 6); its paid months stay behind.
      CASE WHEN v_b.block_type = 'expenses' THEN repeat_rule END,
      -- Bills v2: a top-up stays a top-up.
      CASE WHEN v_b.block_type = 'expenses' THEN topup ELSE false END
    FROM public.planning_block_items WHERE block_id = v_b.id AND deleted_at IS NULL;
    IF v_b.block_type = 'expenses' AND NOT v_tpl THEN
      PERFORM public.planning_v2_audit_expense(p_rel, p_dst, i.id, 'create', NULL, public.planning_v2_item_object(i.id))
      FROM public.planning_block_items i WHERE i.block_id = v_new;
    END IF;
  END LOOP;
  -- The aisles the couple chose come along with the plan (Round 3).
  INSERT INTO public.planning_grocery_aisles (entry_id, relationship_id, item_key, aisle, updated_at)
  SELECT p_dst, p_rel, g.item_key, g.aisle, g.updated_at FROM public.planning_grocery_aisles g
  WHERE g.entry_id = p_src
  ON CONFLICT (entry_id, item_key) DO NOTHING;
  FOREACH v_ref IN ARRAY ARRAY['date_block_id', 'checklist_block_id', 'source_block_id'] LOOP
    UPDATE public.planning_blocks d
       SET payload = CASE WHEN v_map ? (d.payload ->> v_ref)
                          THEN jsonb_set(d.payload, ARRAY[v_ref], v_map -> (d.payload ->> v_ref))
                          ELSE d.payload - v_ref END
     WHERE d.entry_id = p_dst AND d.payload ? v_ref;
  END LOOP;
END;
$function$;

CREATE OR REPLACE FUNCTION public.add_planning_photo(p_block_id uuid, p_path text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_block public.planning_blocks := public.planning_v2_lock_block(p_block_id);
  v_meta  jsonb;
  v_paths jsonb;
BEGIN
  IF v_block.block_type <> 'photo' THEN PERFORM public.planning_v2_fail('invalid_input', '{"field":"block_type"}'); END IF;
  IF p_path IS NULL OR p_path !~ ('^' || v_block.relationship_id || '/' || v_block.entry_id || '/[A-Za-z0-9._-]{1,100}\.jpg$') THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"path"}');
  END IF;
  -- A video's poster is never a photo of its own, and a file is listed once
  -- per plan: removing it from one list must not delete it from another.
  IF EXISTS (SELECT 1 FROM storage.objects WHERE bucket_id = 'planning-media'
              AND name = regexp_replace(p_path, '\.jpg$', '.mp4'))
     OR EXISTS (SELECT 1 FROM public.planning_blocks b WHERE b.entry_id = v_block.entry_id AND b.id <> p_block_id
                 AND b.block_type = 'photo' AND b.deleted_at IS NULL AND b.payload -> 'paths' ? p_path) THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"path"}');
  END IF;
  SELECT metadata INTO v_meta FROM storage.objects WHERE bucket_id = 'planning-media' AND name = p_path;
  IF NOT FOUND OR coalesce(v_meta ->> 'mimetype', '') <> 'image/jpeg'
     OR coalesce((v_meta ->> 'size')::bigint, 0) NOT BETWEEN 1 AND 10485760 THEN
    PERFORM public.planning_v2_fail('invalid_input', '{"field":"path"}');
  END IF;
  v_paths := coalesce(v_block.payload -> 'paths', '[]'::jsonb);
  IF v_paths ? p_path THEN RETURN public.planning_v2_block_object(p_block_id); END IF;
  IF jsonb_array_length(v_paths) >= 10 THEN
    PERFORM public.planning_v2_fail('limit_reached', '{"limit":"photos_per_block"}');
  END IF;
  UPDATE public.planning_blocks
     SET payload = payload || jsonb_build_object('paths', v_paths || to_jsonb(p_path)), version = version + 1
   WHERE id = p_block_id;
  PERFORM public.planning_v2_touch_entry(v_block.entry_id, auth.uid());
  PERFORM public.bump_planning_signal(v_block.relationship_id);
  RETURN public.planning_v2_block_object(p_block_id);
END;
$function$;

COMMIT;
