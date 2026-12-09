# Memories: videos, calendar and map — Implementation Plan

> Native build on main (owner 2026-12-07: "yes include videos and plan and build"). No commits, no deploys, no full suite/analyzer; SQL only on local attune_spec3a; never dart format existing files.

**Goal:** A plan's photo block (a date night's Memories) holds videos as well as photos; a date night opens from the calendar (date-night icon) and from a date pin on the couple map. The Memories note then says so.

**Architecture:** Videos reuse chat's pipeline (pick → `VideoTrimScreen` → `ChatVideoPreparer` → MP4 + JPEG poster). A video is stored as `{rel}/{entry}/{id}.mp4` with its poster at the same name `.jpg`; the block's `paths` list holds the `.mp4` in order with photos, and `payload.videos[path]` holds `{duration_ms,width,height}`.

## Global constraints
- Video limits = chat's: ≤ 3 minutes (trim screen), ≤ 25 MB after compression (`ChatVideoPreparer.maxBytes`); server: mp4 1..26214400 bytes, duration 1..185000 ms, width/height 1..4096.
- Photo + video together: still 10 per block.
- A trip's Cover (hero camera) stays photos only.
- Posters are never listed in `paths`; every place that deletes or keeps planning media treats a video's poster as part of it (`planning_v2_photo_files`).
- Reuse: `VideoTrimScreen`, `ChatVideoPreparer`, `VideoMessagePlayer`, `PlanningStoredImage`, `StackedMediaCards`, `SemanticContainerWidget`, `showPhotoSourceSheet`.

## Round 1 — Videos in a photo block
Server `20261214102700_planning_photo_videos.sql` (+ `_grants`):
- Hosted bucket: `allowed_mime_types = {image/jpeg, video/mp4}`, `file_size_limit = 26214400` (jpeg cap stays 10 MB in `add_planning_photo`).
- `planning_v2_photo_files(p_paths jsonb) RETURNS SETOF text` — each path, plus its poster for an `.mp4`.
- `add_planning_video(p_block_id uuid, p_path text, p_duration_ms int, p_width int, p_height int) RETURNS jsonb` — photo block only; path `^{rel}/{entry}/[A-Za-z0-9._-]{1,100}\.mp4$`; object `video/mp4` within size; poster object exists `image/jpeg` ≤ 10 MB; meta in range; idempotent on the same path; 10-item limit; appends path, sets `videos[path]`, bumps version, touches entry, bumps signal.
- `remove_planning_photo`: also drops `videos[path]` and queues the poster.
- `planning_v2_validate_block` photo keys: `title, paths, videos` (videos an object).
- `update_planning_block`: the server's `videos` is kept, like `paths`.
- `planning_v2_purge`: soft-deleted blocks queue posters; the orphan sweep keeps posters of listed videos.
Contract `supabase/tests/planning_photo_videos_contracts.sql`.

App:
- `PlanningBlock.videoMeta(path)` → `PlanningVideoMeta?`; `planningIsVideoPath`, `planningPosterPath` (planning_models.dart).
- `PlanningMediaGateway.uploadVideo(String path, File file)`; repo `addVideo`; controller `addVideo(blockId, PlanningPreparedVideo)` (poster first, then video, then RPC).
- `planningVideoPickerProvider` (test seam): source sheet (video wording) → pick → trim → prepare with progress dialog → `PlanningPreparedVideo?`.
- `PhotoBlockView`: "Add a video" button; stack shows posters with a play badge; viewer plays videos with `VideoMessagePlayer`; remove wording "Remove this video?".
Tests: `test/features/planning/planning_photo_videos_test.dart`, repository/model unit cases.

## Round 2 — Calendar icon, map pins (date nights + trips), note (owner 2026-12-07: "add the date item itself"; "same for trips")
The calendar already lists each dated plan and opens it on tap; no photos on it.
- Calendar: `list_planning_calendar_entries` gains `category_key text` (DROP + CREATE). A date night's row leads with the violet heart, a trip's with the teal plane (`planningPlanMark`); others keep the event icon.
- Map: `list_planning_map_places(p_relationship_id uuid)` → entry_id, title, date_start, lat, lng, place_name, category_key for live, non-template date nights and trips with a placed Place block (first). The couple map draws `PlanScenePin`s (layer `couple-plans-pins`, image `plan-<kind>`); a tap opens the plan (before stories).
- Memories note: "Add photos and videos you took together. Already posted them on social media? Add the link instead. You can open this date from your calendar and map too."
Server `20261214102800_planning_map_places.sql` (+ `_grants`). Contract `planning_map_places_contracts.sql`.

## Review focus
1. A video whose poster upload failed is refused (no poster → invalid_input), never half-shown.
2. Removing / purging / sweeping a video takes its poster with it; a listed video's poster is never swept.
3. A title edit (update_planning_block) never drops `videos`.
4. A trip Cover never offers video.
5. Calendar/map never show a template's or a deleted plan.
