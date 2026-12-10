# Drawing a day pattern for Attune's chat wallpaper

Attune is a Flutter couples app (repo: /Users/user/attune). You are drawing the line illustrations for ONE day pattern (the chat wallpaper shown on that day). The owner's bar: when you see the pattern you instantly know which day it is, and the drawings are as nice as a top-quality Telegram doodle wallpaper (bold, clean, charming outline doodles, packed edge to edge).

## The bar, already met once
- The Christmas pattern was just drawn this way and the owner called it "very impressive". Study it first:
  - its drawings: `tool/chat_pattern/seasons_v2/christmas.dart` (how they are built, private helpers, detail density per tier)
  - its phone preview: `build/chat_pattern/christmas_v2_preview.png`
  - the default pattern's preview: `build/chat_pattern/standard_v2_preview.png`
  (big images: view a resized copy, e.g. `sips -Z 1400 <in> --out <your scratch dir>/x.png`, and crops at full resolution with `sips -c H W --cropOffset Y X`.)
- Style (header of `tool/chat_pattern/motifs.dart`): objects in a three-quarter view with depth (ellipse tops, sides, thickness), inner detail (stripes, highlights, texture), one line weight.

## How the generator uses your drawings
`tool/chat_pattern/render_v2_test.dart` (don't edit it) takes the drawings by tier:
- **large** = heroes, drawn 300px in a 1536x2304 tile; 12 hero places in all, kept inside the part of the width a phone shows. Give exactly 12 large drawings so none repeats (fewer means some repeat).
- **medium** = fill the wide gaps, drawn 160–225px; each copy ≥780px from its twin. Aim 16–18.
- **small** = fill middling gaps, ~64–128px. Aim 6–7.
- **filler** = the tiny pieces in the narrow gaps, ~30–46px. Aim 3 (if none, generic sparkles/hearts are used).
Pieces are packed by their real outline with even gaps, slightly rotated.

## What to write
Only your season's file, `tool/chat_pattern/seasons_v2/<key>.dart` (it holds a placeholder of the first version's drawings — reuse, improve or replace them; they are plain at the new size). Keep the exported list's name as it is in the placeholder. Import `'../motifs.dart'` for `Motif`, `MotifTier` and the public helpers `heart(cx, cy, s, {filled})` and `sparkle(cx, cy, r)`; write your own private helpers in your file (motifs.dart's are private; you may copy helper code from christmas.dart into your file).
- Each `Motif(name, tier, svg)`: SVG markup in a 100x100 box centred on (50, 50), strokes only — the renderer wraps it in a group with stroke black, fill none, round caps and joins, and sets the stroke width itself (don't set stroke-width). A path with `fill="#000" stroke="none"` is turned into an outline; filled `<circle>`/`<ellipse>` stay solid dots (eyes, berries, buttons). Use most of the box (roughly 6..94).
- Line weight at tile scale is fixed at 4.2px, so in box units: hero → ≈1.4; medium → ≈1.9; small → ≈3.8; filler → ≈10. Keep parallel lines/detail at least ~3 line widths apart for that tier. Smalls: clear silhouette plus 1–2 details. Fillers: one simple shape.
- Names must be unique and must not reuse any name in `attuneMotifs` (motifs.dart) or in any other file in `tool/chat_pattern/seasons_v2/` — prefix yours with your season key (e.g. `easter_lily`, `ny_clock`).
- Every drawing unmistakably of the day — no generic pieces. Keep the warm couple feel where it fits (it's a couples app).
- No text, letters, words or script of any language anywhere (digits only where the brief for your day allows).
- `dart format` your one file when done (never format any other file). Don't edit any other file. Don't commit.

## How to check
Another agent may be rendering at the same time; run your flutter commands one at a time (never two of yours in parallel). If flutter says it is waiting for a startup lock, just let it wait.
- Drawing sheet, every drawing at its real size and line weight, named: `flutter test tool/chat_pattern/render_v2_test.dart --dart-define=SHEET=<key>` → `build/chat_pattern/<key>_v2_sheet.png`.
- Tile + phone preview: `flutter test tool/chat_pattern/render_v2_test.dart --dart-define=SETS=<key>` → `build/chat_pattern/<key>_v2_preview.png` (and the tile `assets/images/chat_patterns/<key>_v2.png`). It prints how many of each drawing were placed: check all 12 heroes were placed once.
- Iterate until each drawing is recognisable at a glance, well-proportioned and clean at its size, and the preview reads as the day instantly with the same density and calm as the Christmas preview (few tiny fillers, no clutter, no near-identical twins side by side).

## Report (short)
The drawings by tier (names), the final preview path, the placement counts line, and anything you're unsure about.
