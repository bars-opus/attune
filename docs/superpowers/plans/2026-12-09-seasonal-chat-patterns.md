# Seasonal Chat Patterns Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The chat wallpaper switches to a matching pattern on the couple's anniversary and milestones, and in seasons each person chooses, with a one-time greeting chip.

**Architecture:**
- **Pattern choice:** a pure resolver (`resolveChatPattern`) decides the pattern for a day from Together since, lifecycle, quiet state and the person's chosen seasons. A Riverpod provider feeds it live data. The chat screen passes the resulting asset to `AttuneChatWallpaper`.
- **Tiles:** the existing generator (tool/chat_pattern) builds one tile per motif set into assets/images/chat_patterns/.
- **Storage:** season choices and "greeted" marks live in SharedPreferences on the phone.

**Tech Stack:** Flutter, Riverpod (StateNotifier and Provider, as in settings/data), SharedPreferences, flutter_svg (tool only).

**Spec:** docs/superpowers/specs/2026-12-09-seasonal-chat-patterns-design.md

## Global Constraints

- Work on main, no commits unless the owner asks. Never `dart format` an existing file; format new files only.
- No server, no migration, no deploy. Season choices never leave the phone.
- Reuse shared widgets: `ChatDateChip` for the greeting, `InfoRowWidget` toggles for settings, and `BottomSheetHeader` for the sheet.
- Show pattern off always wins: no pattern of any kind.
- Blocked (a lifecycle status exists, quiet, or either is loading or errored) → `ChatPatternKey.standard`.
- Precedence: anniversary > milestone > faith/cultural season > shared season > standard.
- Milestones: day 100, 500, then every 1000 (`n % 1000 == 0`), only for day-precision Together since.
- Windows are local, inclusive dates:
  - New Year: Dec 31 to Jan 2.
  - Valentine's: Feb 14.
  - Christmas: Dec 20 to 26.
  - Anniversary and milestone: the day only.
- Defaults: personal moments on; seasons `{newYear, valentines}` on; every other season off and not offered until `reviewed: true`.
- Greetings:
  - Anniversary: `Happy anniversary 💛`
  - Milestone: `Day {n} together 💛` (n formatted with `NumberFormat.decimalPattern()`)
  - New Year: `Happy New Year`
  - Valentine's: `Happy Valentine's`
- Settings copy:
  - Row: title `Seasonal patterns`, subtitle `Your anniversary, and the seasons you celebrate`.
  - Personal switch: `Anniversary and milestones`.
- Targeted tests per task; no full suite unless the owner asks.

## Review Focus

1. Midnight while the chat is open: the pattern and the greeting follow the new local day on the next rebuild. Covered by the clock provider (Task 4 test).
2. Month- or year-precision Together since: never an anniversary or milestone (Task 2 test).
3. 29 February start: celebrates on 28 February in non-leap years (Task 2 test).
4. The greeting must show at most once per window, even across app restarts, and never for the standard pattern (Task 6 test).
5. Lifecycle or quiet still loading: the standard pattern, never a celebratory flash (Task 4 test).

---

### Task 1: Generator builds one tile per motif set

**Files:**
- Modify: `tool/chat_pattern/generate.dart` (scatter and build take the motif list)
- Modify: `tool/chat_pattern/render_test.dart` (renders every set)
- Create: `tool/chat_pattern/pattern_sets.dart`
- Test: `test/features/chat/chat_pattern_assets_test.dart`

**Interfaces:**
- Produces: `scatter({required List<Motif> motifs, int seed})`, `buildTileSvg({required List<Motif> motifs, int seed = 7, String? background})`, `const Map<String, ({List<Motif> motifs, int seed})> chatPatternSets` keyed `standard`, `anniversary`, `milestone`, `new_year`, `valentines`.
- Outputs:
  - `standard` keeps writing `assets/images/attune_chat_pattern.png`, so the existing goldens don't churn.
  - The others write `assets/images/chat_patterns/<key>.png`.
  - Previews go to `build/chat_pattern/<key>_preview.png`.

- [ ] **Step 1: Write the failing asset test**

```dart
// For each key in ['anniversary','milestone','new_year','valentines']:
// the file assets/images/chat_patterns/<key>.png exists, is 1024x1536, has
// 4 channels, and its ink density (alpha > 8) is within [0.03, 0.35], the
// same check as attune_chat_wallpaper_test.dart.
```

- [ ] **Step 2: Run it; expect FAIL (files missing).** `flutter test test/features/chat/chat_pattern_assets_test.dart`
- [ ] **Step 3: Parameterise the generator, and add `pattern_sets.dart` with `standard` = today's `attuneMotifs` and seed 7.** The output for `standard` must be byte-identical to today's tile. Check it with `git diff --stat assets/images/attune_chat_pattern.png` showing no change.
- [ ] **Step 4: Run Task 2 (the motif sets) before this test can pass.** The sets live in Task 2; for now the other four keys point at `attuneMotifs` with seeds 11, 13, 17 and 19. That lets this task pass on its own, and Task 2 replaces the lists.
- [ ] **Step 5: Render (`flutter test tool/chat_pattern/render_test.dart`), then run the asset test; expect PASS.**

### Task 2: The four motif sets

**Files:**
- Modify: `tool/chat_pattern/motifs.dart` (new motifs)
- Modify: `tool/chat_pattern/pattern_sets.dart`

**Interfaces:**
- Consumes: Task 1's `chatPatternSets`.

The drawing rules are the same as the existing motifs: a 100 × 100 box, 3/4 view, inner detail, `_behind` for overlaps, nothing traced from another app. Each set is about half new motifs and half reused ones (romance and fillers).

New motifs to draw:
- **Anniversary:**
  - champagne toast (two flutes clinking);
  - an open ring box with two rings;
  - a "years" ribbon banner;
  - a love-lock-free heart garland;
  - a framed photo of two;
  - a bouquet wrapped in paper;
  - a gift with a tag.
- **Milestone:**
  - a number balloon cluster;
  - confetti burst;
  - party popper;
  - a medal with a heart;
  - a flag pennant string;
  - a star-shaped cake topper.
- **New Year:**
  - fireworks burst (two kinds);
  - a clock at midnight;
  - a party hat;
  - a noisemaker horn;
  - a disco ball;
  - a calendar flipping its last page;
  - sparkler.
- **Valentine's:**
  - a heart-shaped chocolate box;
  - a single rose;
  - cupid's bow and arrow (bow only, no heart-arrow, which the Telegram pattern has);
  - a heart lollipop;
  - a teddy-free plush heart;
  - a love note on a string;
  - lips sticker.

- [ ] **Step 1: Draw the motifs, then render the sheet and every tile.** Review `build/chat_pattern/*_preview.png` by eye against the Global look rule (same density and weight as `standard`).
- [ ] **Step 2: Run** `flutter test test/features/chat/chat_pattern_assets_test.dart test/features/chat/presentation/widgets/attune_chat_wallpaper_test.dart`. Expected: PASS (density in range).

### Task 3: The resolver

**Files:**
- Create: `lib/features/chat/domain/chat_pattern.dart`
- Test: `test/features/chat/chat_pattern_test.dart`

**Interfaces:**
- Consumes: `daysTogetherCount`, `nextAnniversary` (couple_profile/domain/together_time.dart), `TogetherSince` and `DatePrecision` (couple_profile/domain/couple_profile.dart).
- Produces:
  - `enum ChatPatternKey { standard, anniversary, milestone, newYear, valentines }`, with `String get asset`:
    - `standard` → `assets/images/attune_chat_pattern.png`;
    - the others → `assets/images/chat_patterns/<snake_key>.png`.
  - `enum ChatSeason { newYear, valentines }` with `bool get reviewed` (true for both) and `bool get onByDefault` (true for both). Faith seasons are added in a later phase, once reviewed.
  - `class ChatPatternChoice { final ChatPatternKey key; final String? greeting; final String windowId; }`, where `windowId` is e.g. `anniversary-2026-12-09` or `newYear-2026`. The standard choice has `greeting == null` and `windowId == 'standard'`.
  - `ChatPatternChoice resolveChatPattern({required DateTime today, required TogetherSince? since, required bool blocked, required bool personalOn, required Set<ChatSeason> seasons})`

- [ ] **Step 1: Write the failing tests**

```dart
// blocked → standard, even on the anniversary.
// since 2021-12-09 (day), today 2026-12-09 → anniversary, greeting 'Happy anniversary 💛'.
// since 2026-12-09, today 2026-12-09 → not anniversary (year 0) → standard.
// since 2020-02-29, today 2025-02-28 → anniversary; today 2024-02-29 → anniversary.
// since precision month → never anniversary or milestone.
// day 100 / 500 / 1000 / 2000 → milestone, greeting 'Day 1,000 together 💛' for 1000; day 1500 → not.
// personalOn false → no anniversary/milestone.
// seasons {newYear}: 2026-12-31, 2027-01-01, 2027-01-02 → newYear (windowId 'newYear-2027' for all three: the year the window ends); 2027-01-03 → standard.
// seasons {} on 2027-02-14 → standard; {valentines} → valentines.
// anniversary on 2027-02-14 with {valentines} → anniversary (precedence).
```

- [ ] **Step 2: Run it; expect FAIL (undefined).** `flutter test test/features/chat/chat_pattern_test.dart`
- [ ] **Step 3: Implement it.** Compare dates as `DateUtils.dateOnly`. The anniversary is `DateUtils.isSameDay(nextAnniversary(since.date, today).next, today) && number >= 1`; check the record's `number` meaning in together_time.dart and use whichever field gives the year count.
- [ ] **Step 4: Run; expect PASS.**

### Task 4: Preferences and the live provider

**Files:**
- Create: `lib/features/settings/data/chat_seasons_preference.dart`
- Create: `lib/features/chat/presentation/providers/chat_pattern_providers.dart`
- Test: `test/features/settings/chat_seasons_preference_test.dart`, `test/features/chat/chat_pattern_provider_test.dart`

**Interfaces:**
- Produces:
  - `chatSeasonsPreferenceProvider`: a `StateNotifierProvider<ChatSeasonsPreferenceNotifier, ({bool personal, Set<ChatSeason> seasons})>`.
    - Prefs keys: `chat_pattern_personal` (bool, default true) and `chat_seasons` (string list of names, default = `onByDefault` seasons).
    - Methods: `setPersonal(bool)`, `setSeason(ChatSeason, bool)`.
    - Same in-memory fallback as `chatPatternPreferenceProvider`.
  - `chatPatternClockProvider`: `Provider<DateTime Function()>`, defaulting to `DateTime.now`.
  - `chatPatternChoiceProvider`: a `Provider.autoDispose.family<ChatPatternChoice, String /*relationshipId*/>` that combines:
    - `coupleProfileProvider(AboutUsTarget.shared(id))`, via `.valueOrNull?.togetherSince`;
    - `relationshipLifecycleProvider`, where blocked means loading, error or a non-null value;
    - `isQuietProvider`;
    - the seasons preference;
    - the clock.

- [ ] **Step 1: Write failing tests.**
  - Preferences: the defaults; set and persist; read back; the fallback without prefs.
  - Provider, with the profile, lifecycle and quiet overrides:
    - a lifecycle still loading → standard;
    - `isQuiet` true → standard;
    - the anniversary date with everything clear → anniversary;
    - a clock change to the next day → standard after `container.invalidate` and a re-read.
- [ ] **Step 2: Run; expect FAIL.**
- [ ] **Step 3: Implement both files.**
- [ ] **Step 4: Run; expect PASS.**

### Task 5: Wallpaper takes the pattern

**Files:**
- Modify: `lib/features/chat/presentation/widgets/attune_chat_wallpaper.dart`
- Modify: `lib/features/chat/presentation/screens/chat_screen.dart` (the `AttuneChatWallpaper(` call near line 1730)
- Test: `test/features/chat/presentation/widgets/attune_chat_wallpaper_test.dart`

**Interfaces:**
- Produces: `AttuneChatWallpaper({..., String patternAsset = ChatPatternKey.standard.asset})`. `_WallpaperTile` takes the asset.
- Consumes: `chatPatternChoiceProvider(conversation.relationshipId).key.asset`. Without a relationship id, use standard.

- [ ] **Step 1: Write a failing widget test.** `patternAsset: ChatPatternKey.anniversary.asset` → exactly one `DecorationImage` with that `AssetImage`, and none with the standard path.
- [ ] **Step 2: Run; expect FAIL.**
- [ ] **Step 3: Implement it, and precache the asset in the chat screen's `didChangeDependencies` when it isn't standard.**
- [ ] **Step 4: Run the wallpaper test and `test/accessibility/w10/chat_large_text_test.dart`; expect PASS, with goldens unchanged.**

### Task 6: The greeting chip

**Files:**
- Create: `lib/features/chat/presentation/widgets/chat_pattern_greeting.dart`
- Modify: `lib/features/chat/presentation/screens/chat_screen.dart` (the body Stack: under the header reserve, above the list)
- Test: `test/features/chat/chat_pattern_greeting_test.dart`

**Interfaces:**
- Produces: `ChatPatternGreeting({required ChatPatternChoice choice, required String relationshipId})`. It renders a `ChatDateChip(label: choice.greeting!)` when `greeting != null` and the prefs flag `chat_pattern_greeted_<windowId>` is unset.
  - It sets the flag on first build, so it shows for this visit only.
  - Anniversary tap → `Navigator.push` to `TogetherSinceScreen(relationshipId:)`.
  - Show pattern off → it renders nothing.
  - Reduce motion → no fade.

- [ ] **Step 1: Write failing tests.**
  - The anniversary choice shows `Happy anniversary 💛`.
  - A second pump with the same prefs (simulating a restart) shows nothing.
  - The standard choice shows nothing.
  - Tapping the anniversary chip opens `TogetherSinceScreen`.
  - Pattern off shows nothing.
- [ ] **Step 2: Run; expect FAIL.**
- [ ] **Step 3: Implement it.**
- [ ] **Step 4: Run; expect PASS.**

### Task 7: Seasonal patterns setting

**Files:**
- Create: `lib/features/chat/presentation/widgets/chat_seasons_sheet.dart`
- Modify: `lib/features/chat/presentation/widgets/chat_settings_static_rows.dart` (a row after Show pattern, `showDivider: true`)
- Modify: `lib/app/documentations/user_manual/data/chat_docs.dart` (FAQ `faq_chat_seasons`, order 11)
- Test: `test/features/chat/chat_settings_seen_receipts_toggle_test.dart` (extend), `test/features/chat/chat_seasons_sheet_test.dart`

**Interfaces:**
- Consumes: `chatSeasonsPreferenceProvider`, and `ChatSeason.values.where((s) => s.reviewed)`.
- Produces:
  - The row: key `chat_seasons_row`, title and subtitle from the Global Constraints, trailing arrow.
  - The sheet:
    - a `BottomSheetHeader`;
    - an `Anniversary and milestones` switch;
    - one `InfoRowWidget` toggle per reviewed season: `New Year`, `Valentine's Day`;
    - a footnote: `Only you see your choices. They stay on this phone.`

- [ ] **Step 1: Write failing tests.**
  - The row opens the sheet.
  - The switches reflect the defaults.
  - Toggling Valentine's off persists.
  - Unreviewed seasons are absent.
- [ ] **Step 2: Run; expect FAIL.**
- [ ] **Step 3: Implement it.**
  - FAQ question: `Does the chat pattern change for special days?`
  - FAQ answer: `On your anniversary and on milestone days (day 100, day 500, then every 1,000 days) your chat shows a pattern for the day. You can also pick seasons you celebrate in the chat's settings, under Seasonal patterns. Those choices are yours alone and stay on your phone. Nothing celebratory shows while your shared space is paused or ended, or while you're in a quiet time.`
- [ ] **Step 4: Run the sheet test, the settings test and `test/app/documentations`; expect PASS.**

### Phase 3 (not in this plan's build): faith and cultural seasons

When the owner starts this phase:
- Add each season to `ChatSeason`, with a dated window table filled from a cited source.
- Give each one its motif set (Tasks 1 and 2 pattern).
- Leave each one at `reviewed: false` until the cultural reviewer signs off on its drawings and greeting.
- Revisit remote delivery (spec, Approach 2) once more than about 8 tiles ship.
