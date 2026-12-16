# Games hub + entry page artwork look: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the Games hub and each game's entry page artwork-led (carousel of art cards, Continue cards, hero art with a gradient panel, stats row, More games), with an artwork slot Fable fills tomorrow.

**Architecture:** One shared `GameArtwork` widget draws a game's gradient plus either its `artworkBuilder` scene or a placeholder (its existing hero sample, or its icon). The hub and the landing screen are restyled around it. A new Riverpod read gives per-game "played" stats from `game_sessions`, no server change.

**Tech Stack:** Flutter, Riverpod, Supabase client, flutter_test goldens.

**Spec:** `docs/superpowers/specs/2026-12-10-games-hub-art-design.md` (read it first; it is the authority).

## Global Constraints

- Only `lib/features/games/**` and `test/features/games/**` change.
- Never run `dart format` on existing files; new files may be formatted.
- Work on `main`'s working tree. **Do not commit**: the owner commits.
- Reuse the shell's pieces: `GameRoundButton`, `GamePrimaryButton`, `GameMotion` (`GameMotion.of` for Reduce Motion), `GameTheme`, `hubCardInk`, `PlusChip`, the existing `_PressDown` behaviour (press scale 0.97).
- Dates through `MyDateFormat` (`lib/core/utils/date_formatter.dart`), e.g. `toDayMonth`.
- New user-facing words go in `GameStrings` (`lib/features/games/platform/game_strings.dart`), full sentences per the fluid wording rule.
- White words on art need 4.5:1: the bottom fade must reach near-black under the text.
- Goldens regenerate with `--update-goldens`; open the PNGs and look at them before calling a task done.

## Review Focus

1. **Text size 2.0 on a 320-wide phone:** no card or panel clips; the hub falls back to a vertical list of full-width cards. Pinned in Task 2 and Task 3 fit tests.
2. **Screen reader:** every launch game reachable from the hub, including cards off screen in the carousel. Pinned in Task 2.
3. **Reduce Motion:** no parallax and no animated scaling; artwork `animate: false`. Pinned in Task 2.
4. **Stats read fails or the couple never played:** the row hides on failure; "Not played yet" at zero. Pinned in Task 1 and Task 3.
5. **A game type this build does not know, in progress:** its Continue card still shows with a grey placeholder and opens. Pinned in Task 2.

---

### Task 1: Artwork slot + play stats read

**Files:**
- Modify: `lib/features/games/platform/game_definition.dart` (add the typedef + optional field)
- Create: `lib/features/games/platform/shell/game_artwork.dart`
- Create: `lib/features/games/platform/game_play_stats.dart`
- Modify: `lib/features/games/platform/game_strings.dart` (stats words)
- Test: `test/features/games/platform/game_artwork_test.dart`, `test/features/games/platform/game_play_stats_test.dart`

**Interfaces:**
- Produces:
  - `typedef GameArtworkBuilder = Widget Function(BuildContext context, GameTheme theme, {required bool animate});`
  - `GameDefinition.artworkBuilder` (`GameArtworkBuilder?`, default null)
  - `class GameArtwork extends StatelessWidget { const GameArtwork({super.key, required GameDefinition? definition, String? gameType, bool animate = true, BorderRadius borderRadius = BorderRadius.zero}); }`: fills its box; gradient `primary → deep` (or `GameColors.comingSoon` for a null definition); then `artworkBuilder` if set, else the placeholder: `heroBuilder` inside `FittedBox` with padding, or, if the hero is empty (coming soon) or definition is null, the icon (`definition.icon` / `gameGlyphFor(gameType)`) at ~40% of the shorter side, white at 0.9. Wrapped in `ExcludeSemantics`. `animate` is forced false when `reduceMotionOf(context)`.
  - `@immutable class GamePlayStats { final int played; final DateTime? lastPlayed; }`
  - `final gamePlayStatsProvider = FutureProvider.family<GamePlayStats, String>((ref, gameType) …)`: watches `gameSessionEventsProvider`-driven invalidation by being invalidated from it (see Step 3), reads `currentRelationshipIdProvider` and `currentUserIdProvider`.
  - `GameStrings.playedTimes(int n)` → "Played once" / "Played $n times"; `GameStrings.notPlayedYet` = "Not played yet"; `GameStrings.lastPlayedOn(String date)` → "Last played $date".

- [ ] **Step 1: Write failing tests**
  - `game_artwork_test.dart`:
    - `uses artworkBuilder when set` (finds a keyed widget from the builder).
    - `falls back to the hero sample` (definition with `artworkBuilder: null` shows the hero's keyed widget).
    - `coming soon and unknown games show the icon` (null definition + `gameType: 'mirror'` finds `Icon(gameGlyphFor('mirror'))`).
    - `passes animate false under reduce motion` (MediaQuery `disableAnimations: true`; builder records `animate == false`).
    - `is excluded from semantics` (no semantics nodes from inside).
  - `game_play_stats_test.dart` (pure function tests on the row→stats reducer, see Step 3):
    - `counts started games of any end`: rows `[{status:'completed', started_at:…}, {status:'abandoned', started_at:…}, {status:'invited', started_at:null}]` → `played == 2`.
    - `skips rows this user hid`: a row with `hidden_by_user_ids: [me]` is not counted.
    - `last played is the latest of completed_at, abandoned_at, started_at`.
    - `zero rows → played 0, lastPlayed null`.
- [ ] **Step 2: Run** `flutter test test/features/games/platform/game_artwork_test.dart test/features/games/platform/game_play_stats_test.dart`. Expected: FAIL (missing symbols).
- [ ] **Step 3: Implement.**
  - `GamePlayStats reduceGamePlayStats(List<Map<String, dynamic>> rows, {required String? userId})`, pure and exported for tests. A row counts when `started_at != null || status in ('active','completed')`, and its `hidden_by_user_ids` does not contain `userId`.
  - Before writing the query, check the launch games' RPCs in `supabase/migrations` for whether each sets `started_at` when play begins (`this_or_that`, `truth_or_dare`, `36_questions`, `word_hunt`, `snakes_and_ladders`). If any does not, also count rows with status `abandoned` whose `created_at` is set **and** `total_rounds_completed > 0` or `current_round > 0` for that game. Record what you found as a comment in `game_play_stats.dart`.
  - The query selects only `status, started_at, completed_at, abandoned_at, hidden_by_user_ids, created_at, total_rounds_completed, current_round` for `relationship_id` + `game_type`, with status not `invited`/`declined`.
  - In `games_hub_providers.dart`'s `gameSessionEventsProvider` callback, also `ref.invalidate(gamePlayStatsProvider)` (the family). This is the one edit there.
- [ ] **Step 4: Run** the same tests. Expected: PASS. Then `flutter analyze lib/features/games` and expect no new issues.

### Task 2: The hub

**Files:**
- Modify: `lib/features/games/platform/shell/games_hub_screen.dart`
- Modify: `lib/features/games/platform/shell/game_hub_card.dart` (becomes the carousel art card; keep `hubCardInk`)
- Create: `lib/features/games/platform/shell/game_hub_carousel.dart`
- Modify: `lib/features/games/platform/game_strings.dart` (`continueTitle = 'Continue'` replaces the "In play" heading, `yourTurn` pill text if not present)
- Test: `test/features/games/platform/games_hub_test.dart`, `games_hub_golden_test.dart`, `phase5_fit_test.dart`

**Interfaces:**
- Consumes: `GameArtwork`, `GameDefinition.artworkBuilder` (Task 1).
- Produces: `GameHubCard({required GameDefinition definition, VoidCallback? onTap, bool plus = false, bool compact = false})`. `compact` is the small 120×150 card used by Coming soon here and More games in Task 3. Its art sits on top and its name underneath; it has no tagline and no play button.

- [ ] **Step 1: Update and add failing tests in `games_hub_test.dart`**
  - `the launch games sit in a carousel with every card reachable`: find `PageView`; `tester.getSemantics` / `find.bySemanticsLabel(RegExp('Word Hunt'))` finds all five launch cards without scrolling (cache extent).
  - `swiping moves to the next card`: drag left on the PageView; the second card becomes centred (its scale is 1.0 via a `Transform` key, `game-hub-card-scale-<gameType>`).
  - `tapping a card or its play button opens the landing page`: both route to `gameLanding` with the game type.
  - `Continue shows a your-turn pill for my move and a muted pill otherwise`: keys `games-hub-pill-<sessionId>`; the your-turn pill's `DecoratedBox` colour is `GameTheme.tile`.
  - `an unknown game in progress still shows and opens` (game_type `'future_game'`).
  - `reduce motion: no parallax` (`disableAnimations: true`; the art's `Transform.translate` offset stays zero after a drag).
  - `large text shows the games as a list`: text scale 2.0 at 320×568 → no `PageView`, five full-width cards, no overflow exceptions.
  - Coming soon cards: still read "<Name>, coming soon" and take no taps.
  - Update existing assertions that name "In play" to "Continue".
- [ ] **Step 2: Run** `flutter test test/features/games/platform/games_hub_test.dart`. Expected: new tests FAIL.
- [ ] **Step 3: Implement**, per the spec's Hub section:
  - **Carousel:** `PageController(viewportFraction: 0.78)`. Card height `min(440, width * 1.15)`. Neighbour scale is `1 - 0.1 * |page - index|`, clamped to 0.9. Art parallax is an offset of `(page - index) * 24` px. Both are off under Reduce Motion.
  - **Dots:** under the carousel, and decorative, so excluded from semantics.
  - **Large-text fallback:** use it when `MediaQuery.textScalerOf(context).scale(1) > 1.3`, or the existing `_twoFit`-style word measurement says the title won't fit at 0.78 width.
  - **Continue card:** a 64 px `GameArtwork` thumbnail (radius 14, `animate: false`), the title, and a pill.
  - **Coming soon:** a horizontal `ListView` of `GameHubCard(compact: true)`.
- [ ] **Step 4: Run** the hub tests, `phase5_fit_test.dart`, then `flutter test test/features/games/platform/games_hub_golden_test.dart --update-goldens`. **Open every regenerated hub PNG and look at it**: text on the art must be readable, and nothing clipped. Expected: PASS.

### Task 3: The entry page

**Files:**
- Modify: `lib/features/games/platform/shell/game_landing_screen.dart`
- Modify: `lib/features/games/platform/shell/game_landing_page.dart` (passes stats + More games taps)
- Test: `test/features/games/platform/game_landing_test.dart`, `game_shell_golden_test.dart`, `phase5_fit_test.dart`, `game_shell_flow_test.dart`

**Interfaces:**
- Consumes: `GameArtwork`, `gamePlayStatsProvider`, `GamePlayStats`, `GameStrings.playedTimes/notPlayedYet/lastPlayedOn` (Task 1); `GameHubCard(compact: true)` (Task 2).
- Produces: `GameLandingScreen` gains `AsyncValue<GamePlayStats>? stats`, `List<GameDefinition> moreGames = const []`, `void Function(GameDefinition)? onOpenGame`.

- [ ] **Step 1: Failing tests in `game_landing_test.dart`**
  - `shows the artwork on top with back and how-to-play over it`: finds `GameArtwork` above the title.
  - `stats row says how often and when`: `GamePlayStats(played: 12, lastPlayed: DateTime(2026,12,5))` → finds "Played 12 times" and `'Last played ${MyDateFormat.toDayMonth(DateTime(2026,12,5))}'`.
  - `never played says so, with no date`: played 0 → "Not played yet", no "Last played".
  - `a failed stats read hides the row`: `AsyncValue.error` → neither text.
  - `More games lists the other launch games and opens one`: four cards, not this game; tap calls `onOpenGame` with that definition.
  - Existing Play, Remind, rows, busy and coming-soon tests still pass unchanged.
  - `phase5_fit_test.dart`: at text 2.0, 320×568, the page scrolls to the last More games card with no overflow.
- [ ] **Step 2: Run** `flutter test test/features/games/platform/game_landing_test.dart`. Expected: new tests FAIL.
- [ ] **Step 3: Implement** per the spec's Entry page section:
  - **Page:** one `CustomScrollView`/`ListView`.
  - **Artwork:** about 300 high and full-bleed under the status bar. Status-bar padding comes from `MediaQuery.paddingOf`, and the round buttons sit inside the safe area over the art.
  - **Panel:** overlaps the art by 28 with top radius 28, gradient `deep → ground`.
  - **Stats row:** two items with `Icons.sports_esports_rounded` / `Icons.calendar_today_rounded`.
  - **More games:** a horizontal list of `GameHubCard(compact: true)`. `GameLandingPage` wires `onOpenGame` to `context.pushNamed('gameLanding', …)` through its tap guard, and watches `gamePlayStatsProvider(gameType)`.
- [ ] **Step 4: Run** the landing, flow and fit tests, then `flutter test test/features/games/platform/game_shell_golden_test.dart --update-goldens`. **Open the landing PNGs and look at them.** Then run the whole Games folder: `flutter test test/features/games` > log. Expected: all pass apart from the known skips.

## Final

- One fresh Opus review of the whole diff (`git diff` on main against `10256e8b`), with the spec and this plan's Review Focus.
- Fix Critical/Important in one pass, each with a failing test first.
- Report to the owner, who runs it on a device. Fable fills `artworkBuilder` per game on 2026-12-11.
