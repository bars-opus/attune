# Games Platform — Phase 3a: Truth or Dare on the Shell — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make Truth or Dare a game that can be played to the end, and move it onto the shell: its own landing page with the tones, its screens redrawn in tiles on the red backdrop, the shared settings, tutorial and completion screen.

**Architecture:** Truth or Dare gets a `GameController` like This or That's, replacing the thin legacy one. Its one shared UI file (`truth_or_dare_game_ui.dart`) is redrawn on `GameScaffold`, which moves six screens at once; the screens that still use a plain `Scaffold` are put on it. The round is played inside the session router from start to finish, with no route swapping. One small migration lets a round complete.

**Tech stack:** Flutter 3.29.1, Riverpod, GoRouter 10.2.0, Supabase (one PL/pgSQL function), the platform in `lib/features/games/platform/`. No new dependencies.

**Spec:** `docs/superpowers/specs/2026-11-19-games-platform-design.md` — §1.1, §1.3, §2, §3.2, §3.4, §4, §7. The reference port is This or That: `lib/features/games/this_or_that/this_or_that_game.dart`, `presentation/start_this_or_that.dart`, `presentation/widgets/this_or_that_game_ui.dart`. The platform contract is in the doc comments of `lib/features/games/platform/game_definition.dart`.

This is **phase 3a of 5** (phase 3 is split: 3a Truth or Dare, 3b 36 Questions), in **8 tasks**.

## Global Constraints

- **Worktree only.** `/Users/user/attune/.worktrees/games-v2`, branch `feat/games-advance`. Never run commands in, or edit, `/Users/user/attune`. One commit per task; fix rounds add commits, never amend. No push, merge or rebase. Never commit `backup-before-planning-p2.sql` or `supabase/.temp/cli-latest`.
- **Files outside Games.** Exactly these may change: `supabase/migrations/20261201100000_truth_or_dare_round_completes.sql` (new) and `supabase/tests/truth_or_dare_answer_test.sql` (Task 1); `lib/features/chat/presentation/screens/chat_screen.dart` and `test/architecture/games_untouched_test.dart` (Task 7). `lib/app/routing/app_router.dart` is not edited: no route is added, renamed or rebuilt, and every Truth or Dare screen keeps its constructor exactly (the route table's source is pinned by hash).
- **Migrations** use only the range `20261201100000`–`20261201109999` (agreed with the owner on 2026-11-23). Nothing is deployed; the owner deploys.
- **No rule change** beyond Task 1. Repositories, models and existing providers are not edited. A screen may call `ref.invalidate` on an existing provider.
- **Existing tests are the authority.** Every test that passes today passes at the end. Where a test is tied to an old widget, sentence or source string, re-point the hook and keep the behaviour it names; a re-pointed test must fail when that behaviour is broken. Never delete or loosen one to get green.
- **Inside `platform/`:** no ScreenUtil units; the column is `GameContentWidth`; no blur, `MaskFilter`, `saveLayer`, `BackdropFilter` or `Opacity` widget; durations through `GameMotion.of`; hand-built controls carry `Semantics(container: true, excludeSemantics: true, onTap: …)`.
- **In Truth or Dare's files:** no blur and no `Opacity` widget in anything redrawn; animation durations through `GameMotion.of`; every animation reaches its end state at once under reduce motion; white (`GameTheme.onGround`) for text on the red top; a start, an open and a row tap complete once navigation has begun and never await the pushed screen closing.
- **Text.** New shell text in `platform/game_strings.dart`; game text stays in the game's files, English only, no `.arb` edits. A partner with no name is "your partner" / "Your partner", never "Partner". Never "both of you" or "you both". Raw exception text is never shown to a player.
- **Formatting.** `dart format` new files only. Edit existing files by hand.
- **Tests.** Screen tests call `useSurface(tester, phone)` or another named surface. An assertion of absence names its positive control. A collection is asserted non-empty before it is iterated. Fit tests run under both themes in `fitThemes`. Goldens are phone-pinned, generated on macOS, and opened and looked at before commit. Every new test has been seen to fail first.
- **Known, unrelated:** flaky `session_game_abandon`, `session_game_happy_path`, `session_game_invite`, `sound_service`, `audio_session_coordinator` (re-run the file alone); three failing pictures in `test/accessibility/w10/healing_journal_large_text_test.dart`.
- **Baseline before Task 1:** `flutter test test/features/games test/core/ui` → `+1304: All tests passed!`; `flutter test test/features/chat test/architecture test/accessibility` → `+1849 -3`; `flutter analyze lib/features/games test/features/games` → `102 issues found.`

## What is wrong today, and what this plan decides

Found by reading the game before planning. Each is a decision, recorded so it is not an accident.

1. **A round can never finish.** `submit_truth_or_dare_answer` marks a round done only when both answer columns are filled, and only the turn player ever answers. The game stops in round 1. **Fix (owner approved): the turn player's answer completes the round, on the server** (Task 1).
2. **Stuck games are not swept on deploy.** The migration does not bulk-update old rounds, because completing a round moves chat cards and may notify. A stuck round heals when its turn player sends again.
3. **Starting, accepting, cancelling, advancing and drawing a prompt are cached for the whole app run.** Each is a `FutureProvider.family` read with `.future` and never invalidated, so a second game in the same tone returns the first game, a failed attempt can never be retried, and a player's second truth repeats their first. **Fix: every call site invalidates the family member before reading it.** The providers themselves are untouched.
4. **The round is played inside the session router.** Today the flip screen replaces the router with a `truthReveal` / `dareReveal` route and each step replaces it back. Meanwhile the router's own live update can swap the screen mid-flip. **Decision: nothing navigates between steps; a screen that changes the round refreshes the round, and the router shows the next screen.** The two reveal routes stay registered and unreached.
5. **The flip decides, shows, then saves.** The round row is inserted after the card has landed, so the router cannot replace the flip while it is turning.
6. **The result names the wrong person.** Both players are shown the partner's name over the answer. **Fix: the player who answered reads "You".**
7. **"Your turn" before each flip is shown to both players** on the landing page, the hub row and the chat card, because the shared session state has no round to read yet. **Left as it is:** opening the game shows the waiting player "{name} is up". Phase 5 defines "whose move" on the server for the push, and fixes this at its source.
8. **No "Leave game".** Truth or Dare has no way to end a started game; adding one is a rule change. Settings offer sound, vibration and How to play.
9. **The old lobby and tone screen stay registered and unreached from the shell.** Phase 5 removes them with the sheet.
10. **Three sounds have no event.** `GameEvent` gains `flip`, `truth` and `dare`, so the card's sounds follow the gear's switches like every other.

## Review Focus

What a person will meet that no task's tests exercised before this list was written. Each has a test in the task named.

1. **A second game in the same tone, in the same app run,** starts a new game, not the finished one. (Task 2.)
2. **Two quick taps on Play or a tone row** start one game. (Task 2.)
3. **The turn player answers:** both players reach the result, and "Next round" works. (Task 1 on the server; Task 6 through the router.)
4. **Coming back in the middle of a round** (the app was closed after the flip): the prompt is there, and answering works. (Task 5.)
5. **A failed step can be tried again:** accept, cancel, flip, send, next round. (Tasks 4–6.)
6. **A light app theme:** the answer field and every dialog stay readable on the dark ground. (Tasks 3 and 5.)
7. **A 200-character prompt with a long partner name at 320 wide,** and at the largest text size: nothing overflows. (Task 8.)

---

## File map

```
supabase/migrations/20261201100000_truth_or_dare_round_completes.sql   NEW
supabase/tests/truth_or_dare_answer_test.sql                           MOD

lib/features/games/platform/
  feel/game_feedback.dart        MOD  GameEvent.flip, .truth, .dare
  game_strings.dart              MOD  partnerKnown, partnerLabel
  games_catalogue.dart           MOD  truth_or_dare -> truthOrDareGame

lib/features/games/truth_or_dare/
  truth_or_dare_game.dart                        NEW  theme, definition, controller
  domain/truth_or_dare_tones.dart                NEW  the five tones, once
  presentation/start_truth_or_dare.dart          NEW  starts a game in a tone
  presentation/truth_or_dare_round_calls.dart    NEW  the round's direct Supabase calls, behind providers
  presentation/widgets/truth_or_dare_game_ui.dart          MOD  palette, scaffold, prompt card, button
  presentation/widgets/custom_truth_or_dare_card.dart      MOD  colours; invalidate before each write
  presentation/screens/truth_or_dare_tone_selector_screen.dart   MOD  calls startTruthOrDare
  presentation/screens/truth_or_dare_session_router_screen.dart  MOD  its own screens; exits; Play again
  presentation/screens/card_flip_screen.dart               MOD  redrawn
  presentation/screens/truth_reveal_screen.dart            MOD
  presentation/screens/dare_reveal_screen.dart             MOD
  presentation/screens/partner_watching_screen.dart        MOD
  presentation/screens/truth_or_dare_round_result_screen.dart    MOD
  presentation/screens/truth_or_dare_end_screen.dart       MOD  on GameCompleteScreen
  presentation/screens/truth_or_dare_history_screen.dart   MOD  onto the scaffold
  presentation/screens/custom_truth_or_dare_list_screen.dart     MOD  onto the scaffold
  presentation/screens/custom_truth_or_dare_create_screen.dart   MOD  onto the scaffold

lib/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart   MOD  two helpers delegate to GameStrings
lib/features/chat/presentation/screens/chat_screen.dart                          MOD  one case of openGameRoute

test/features/games/truth_or_dare/     NEW  support/, controller, start, shell, flip, round, end, goldens
```

Names used below: `S/` is `lib/features/games/truth_or_dare/presentation/screens/`, `providers` is `lib/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart`. That file declares its own `supabaseClientProvider`, `currentUserIdProvider`, `currentRelationshipIdProvider`, `partnerNameProvider` and `relationshipMembersProvider`; the first three clash with `lib/features/games/presentation/providers/games_hub_providers.dart`, so a file importing both uses `hide`, as `this_or_that_game.dart` does. The platform reads the hub's; the game reads its own; a test overrides both.

---

### Task 1: A round completes when the turn player answers

**Files:**
- Create: `supabase/migrations/20261201100000_truth_or_dare_round_completes.sql`
- Modify: `supabase/tests/truth_or_dare_answer_test.sql`

**Interfaces:**
- Consumes: `public.submit_truth_or_dare_answer(p_round_id uuid, p_answer text) returns jsonb`, defined in `supabase/migrations/20260934200000_truth_or_dare_answer_write_path.sql`; `game_session_rounds.active_partner_id`.
- Produces: the same function, same signature, same grants, same return shape. `both_answered` in its result and on the row is true once the round's `active_partner_id` has answered.

The migration is `CREATE OR REPLACE FUNCTION` with the body copied from the existing migration and two changes. Its header comment says what was wrong: the 7 September change removed the placeholder that used to complete a round, and nothing replaced it.

```sql
-- 1. After the caller's column is written, in place of the existing SELECT:
SELECT (answer_a IS NOT NULL AND answer_b IS NOT NULL)
       OR (active_partner_id IS NOT NULL AND active_partner_id = v_user)
  INTO v_both
FROM public.game_session_rounds WHERE id = p_round_id;

-- 2. In the idempotent branch (the caller's column is already filled),
--    before returning: a round left open by the old rule is closed when its
--    turn player sends again.
IF v_round.active_partner_id = v_user AND NOT COALESCE(v_round.both_answered, false) THEN
  UPDATE public.game_session_rounds
     SET both_answered = true, revealed_at = COALESCE(revealed_at, now())
   WHERE id = p_round_id;
  RETURN jsonb_build_object('ok', true, 'existing', true, 'both_answered', true);
END IF;
```

The `REVOKE` / `GRANT` / `COMMENT` lines are repeated after the function. A round with no `active_partner_id` keeps the old two-answer rule. There is no bulk update of old rounds (decision 2).

- [ ] **Step 1: Extend the contract test first.** The existing scenario (a round with no turn player, two answers) stays as it is. Add, in the same `DO` block, on rounds 2, 3 and 4 of the same session:

```sql
-- The turn player's answer completes the round, and writes only their column.
--   round 2, active_partner_id = a; a submits 'Done.'
--   -> result both_answered true; row both_answered true; answer_b IS NULL
-- The other player's answer does not complete the turn player's round.
--   round 3, active_partner_id = a; b submits
--   -> result both_answered false; row both_answered false
-- A round left open by the old rule closes when its turn player sends again.
--   round 4, active_partner_id = a, answer_a already 'Before.', both_answered false; a submits 'Again.'
--   -> result existing true, both_answered true; row both_answered true; answer_a still 'Before.'
```

Each `RAISE EXCEPTION` names the contract it protects.

- [ ] **Step 2: Run it and watch it fail.** `scripts/run_sql_contracts.sh truth_or_dare_answer` (it needs the Supabase CLI and a running local stack; read the script's header). Expected: the round 2 assertion raises. If no local stack can be started, stop and report that plainly; do not claim the test ran.
- [ ] **Step 3: Write the migration.** Before writing, read every trigger on `game_session_rounds` (`grep -n "ON public.game_session_rounds" supabase/migrations/*.sql`) and say in the report what fires when `both_answered` becomes true for a Truth or Dare round. That must be what fired when two answers completed one.
- [ ] **Step 4: Run** `scripts/run_sql_contracts.sh truth_or_dare_answer`, then the whole `scripts/run_sql_contracts.sh --no-reset` — Expected: the first passes; the second shows no failure that was not there before the migration (record the before and after).
- [ ] **Step 5: Commit.** `git commit -m "fix(games): a Truth or Dare round completes when the turn player answers (platform phase 3a, task 1)"`

---

### Task 2: Truth or Dare's tones, its start, and its controller

**Files:**
- Create: `lib/features/games/truth_or_dare/truth_or_dare_game.dart`, `domain/truth_or_dare_tones.dart`, `presentation/start_truth_or_dare.dart`
- Modify: `S/truth_or_dare_tone_selector_screen.dart`, `lib/features/games/platform/games_catalogue.dart`, `lib/features/games/platform/game_strings.dart`, `lib/features/games/this_or_that/presentation/widgets/this_or_that_game_ui.dart`
- Test: `test/features/games/truth_or_dare/support/truth_or_dare_fakes.dart`, `truth_or_dare_controller_test.dart`, `start_truth_or_dare_test.dart`; re-point `test/features/games/platform/games_hub_test.dart`, `games_hub_golden_test.dart`, `legacy_game_opener_test.dart`

**Interfaces:**
- Consumes: `activeTruthOrDareSessionProvider`, `createTruthOrDareSessionProvider((relationshipId:, tone:))`, `currentRelationshipIdProvider` (all `providers`); `recentGamesProvider`, `gameSessionEventsProvider`; `watchSessionLanding`; `GameStrings`.
- Produces:

```dart
// platform/game_strings.dart
/// False for null, empty and the repositories' 'Partner' placeholder.
static bool partnerKnown(String? name);
/// The name, or 'your partner' ('Your partner' at the start of a sentence).
static String partnerLabel(String? name, {bool sentenceStart = false});
// thisOrThatPartnerKnown / thisOrThatPartnerLabel keep their names and delegate.

// domain/truth_or_dare_tones.dart
@immutable
class TruthOrDareTone { const TruthOrDareTone({required this.id, required this.label, required this.emoji, required this.description}); }
const List<TruthOrDareTone> truthOrDareTones; // connecting, romantic, playful, spicy, intimate
String truthOrDareToneLabel(String? id);      // 'Connecting' for null or unknown

// presentation/start_truth_or_dare.dart
/// Starts a game in [tone]. Returns the session's id, or null when it did
/// not start: no active relationship, Intimate declined, or an error
/// (already shown to the player).
Future<String?> startTruthOrDare(BuildContext context, WidgetRef ref, {required String tone});

// truth_or_dare_game.dart
const GameTheme truthOrDareTheme = GameTheme(primary: GameColors.truthOrDare);
class TruthOrDareController extends GameController { const TruthOrDareController(); }
final GameDefinition truthOrDareGame;
```

Tones: ids, labels and emoji are the tone screen's private list, moved unchanged. Descriptions, for the landing rows: Connecting "Warm questions and gentle dares"; Romantic "Soft, close and affectionate"; Playful "Silly truths and sillier dares"; Spicy "Flirty, with extra heat"; Intimate "Adult prompts, and each of you is asked first". The four other copies of the tone labels (history, custom create, custom card) use `truthOrDareToneLabel` when their file is edited in Task 3.

`startTruthOrDare` is `_startGame` moved, with its Intimate dialog and both messages word for word, and three repairs: the relationship read is inside the `try` (a failure shows "Could not start Truth or Dare right now." and invalidates the read); `ref.invalidate(createTruthOrDareSessionProvider(request))` runs before the read (decision 3); the dialog is shown in the game's dark theme. The tone screen calls it and keeps only its own `pushReplacementNamed(`; it sets its busy flag before the first await.

`truthOrDareGame`: title from `gameTypeDisplayName`, collection label "Fun and playful", tagline "Playful prompts for two", icon `gameGlyphFor('truth_or_dare')` (all unchanged, so the hub's pictures do not change). Hero: two `GameTile`s, TRUTH on the white tile in `GameTheme.tileInk` and DARE on `Color(0xFFFFC53D)` in `GameTheme.tileInk`, with a small "or" between, built like This or That's hero.

```dart
howToPlay: [
  'Take turns. On your turn, flip the card: it gives you a truth or a dare.',
  'Answer the truth, or do the dare and say it is done.',
  'Once a game, each of you can swap a dare for a truth.',
  'Ten rounds. There is no score.',
],
```

`TruthOrDareController`:

| Member | Behaviour |
|---|---|
| `watchLanding` | Listens to `gameSessionEventsProvider` and invalidates `activeTruthOrDareSessionProvider`. Read in flight with no session known → `loading`. A session (kept through a re-read) → `watchSessionLanding(sessionId, initiatorId)`, with the caption replaced by `GameStrings.roundOf` of `currentRound` clamped to 1…`totalRounds`. None → `finished` when the newest row of `recentGamesProvider` is a `truth_or_dare`, else `fresh`. A failed read with no value → `fresh`. |
| `onPrimary` | `fresh` / `finished` → `startTruthOrDare(tone: 'connecting')`, then `openSession`. `invited` / `yourTurn` / `waiting` → `openSession(state.sessionId)`. The status decides, never the id. |
| `entries` | No game in progress: the five tones (title = label, subtitle = description; tap → `startTruthOrDare` in that tone, then `openSession`, using the page's context), then **Your prompts** → `customTruthOrDareList`, **Past games** → `truthOrDareHistory`, **From the community** → the same navigation `CommunityQuestionsEntry(typeFilter: 'Truth')` makes. A game in progress: the last three only. `loading` with no session: the tone rows are drawn with `onTap: null`; a tone tap also does nothing while the session read is in flight (as This or That's rows do). |
| `openSession` | `unawaited(context.pushNamed('truthOrDareSessionRouter', extra: sessionId))`. |
| `onResume` | Invalidates `activeTruthOrDareSessionProvider` and `recentGamesProvider`. |

The catalogue's `truth_or_dare` entry becomes `truthOrDareGame`.

- [ ] **Step 1: Write the failing tests.** The fakes file gives a mocktail `TruthOrDareRepository`, session and round builders, and a `truthOrDareOverrides(...)` list that overrides both sets of same-named providers.

```dart
// start_truth_or_dare_test.dart
testWidgets('starts a game in the tone asked for and returns its id', …);       // createSession once, tone 'playful'
testWidgets('Intimate asks first, and Cancel starts nothing', …);               // 'Intimate tone' shows; Cancel -> null; verifyNever(createSession)
testWidgets('Intimate continues after "Yes, set Intimate"', …);
testWidgets('the Intimate question is readable in a light app', …);             // dialog text contrast >= 4.5 under AppTheme.lightTheme
testWidgets('with no relationship it explains and starts nothing', …);          // 'Games unlock only for an active relationship.'
testWidgets('a failed relationship read is shown and read again next time', …); // 'Could not start Truth or Dare right now.'; second call reads again
testWidgets('a second game in the same tone is a new game', (tester) async {
  // Review Focus 1. Same tone twice in one ProviderContainer.
  // createSession (tone 'playful') is called twice, and the second id is returned.
});
testWidgets('a failed start can be tried again', …);                            // first throws, second returns an id

// truth_or_dare_controller_test.dart (probe widget in gameRouterHost, and through GameLandingPage)
testWidgets('no game: Play, with the five tones first', …);
// titles == ['Connecting','Romantic','Playful','Spicy','Intimate','Your prompts','Past games','From the community']
testWidgets('a game in progress hides the tones and keeps the rest', …);
testWidgets('Play starts a Connecting game and opens it', …);                   // 'opened:truthOrDareSessionRouter:new-session'
testWidgets('a tone row starts a game in that tone', …);
testWidgets('two taps on a tone row in one frame start one game', …);           // Review Focus 2, through GameLandingPage
testWidgets('Your turn opens the game in progress and starts nothing', …);
testWidgets('a re-read keeps a game in progress on screen', …);                 // held re-read: status and caption stay; control: no game -> loading, rows inert
testWidgets('the round caption never passes the last round', …);                // currentRound 11, totalRounds 10 -> 'Round 10 of 10'
testWidgets('after a finished game the button offers another', …);
testWidgets('coming back re-reads where the game stands', …);                   // reads == 2
testWidgets('a partner\'s move refreshes it', …);
testWidgets('the rows open the prompts, past games and the community feed', …);
test('an unknown partner is "your partner", never "Partner"', …);               // GameStrings.partnerLabel(null), ('Partner'), ('Ama'), sentenceStart
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/truth_or_dare` — Expected: compile errors.
- [ ] **Step 3: Implement.** Edit the tone screen and This or That's UI file by hand.
- [ ] **Step 4: Re-point the platform tests.** `games_hub_test.dart` expects the legacy opener to receive `('truth_or_dare', 's1')` in four places, and `legacy_game_opener_test.dart` opens `'truth_or_dare'`: where a test is about a game that is not yet redrawn, switch its game to `word_hunt`; add one hub test that a Truth or Dare row opens `truthOrDareSessionRouter` with its id. `games_hub_golden_test.dart`'s `landing_truth_or_dare` picture gains the game's provider overrides and is regenerated and looked at (five tone rows under Play; the TRUTH and DARE tiles readable on red). Say in the report which tests changed game and why.
- [ ] **Step 5: Run** `flutter test test/features/games` — Expected: all pass, the tone-screen source tests (`tone_selector_navigation_test.dart`, `community_entry_test.dart`) unedited. Analyzer: no new issue.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): Truth or Dare's definition and controller (platform phase 3a, task 2)"`

---

### Task 3: Every Truth or Dare screen onto the shell

`truth_or_dare_game_ui.dart` gives six screens their palette and scaffold; redrawing it moves them at once. The screens still on a plain app-theme `Scaffold` are put on it here: everything the session router draws itself (sign-in, loading, error, expired, invitation sent, invitation decision, "{name} is up"), the history, the custom prompt list, the custom prompt form and the custom prompt card. The old lobby (`truth_or_dare_game_screen.dart`) is left alone (decision 9).

**Files:**
- Modify: `presentation/widgets/truth_or_dare_game_ui.dart`, `presentation/widgets/custom_truth_or_dare_card.dart`, `S/truth_or_dare_session_router_screen.dart`, `S/truth_or_dare_history_screen.dart`, `S/custom_truth_or_dare_list_screen.dart`, `S/custom_truth_or_dare_create_screen.dart`, `S/partner_watching_screen.dart` (its `leading:` only)
- Test: `test/features/games/truth_or_dare/truth_or_dare_shell_test.dart`, `truth_or_dare_shell_golden_test.dart`; `test/features/games/truth_or_dare_ui_test.dart` stays green; `waiting_screens_exit_test.dart` re-pointed

**Interfaces:**
- Consumes: `GameScaffold`, `GamePrimaryButton`, `GameSecondaryButton`, `GameTile`, `showGameSettingsSheet`, `showGameHowToPlay`, `truthOrDareGame`, `truthOrDareTheme`, `GameStrings.partnerLabel`, `truthOrDareToneLabel`.
- Produces (same names; constructors unchanged except where said):

```dart
class TruthOrDarePalette { static TruthOrDarePalette of(BuildContext context, {String? tone}); }  // one palette, whatever the app theme
class TruthOrDareScaffold { … this.onBack, this.onHowToPlay … }   // `leading` removed; two optional callbacks added
class TruthOrDarePromptCard { … }                                   // a tile-shaped panel, hard shadow
class TruthOrDarePrimaryAction { … }                                // draws a GamePrimaryButton
/// Wraps a dialog or sheet opened from above the backdrop in the game's dark theme.
Widget truthOrDareDarkTheme(BuildContext context, {required Widget child});
```

The palette, whatever the app theme: `canvas GameTheme.ground`, `panel GameTheme.raised`, `ink GameTheme.onGround`, `mutedInk GameTheme.mutedOnGround`, `line GameTheme.hairline`; `truth`, `dare` and the five `toneAccent`s keep the values of today's dark variant (the five accents stay distinct: an existing test requires it); `truthSurface` and `dareSurface` are dark fills on which `ink` reaches 4.5:1.

The scaffold builds `GameScaffold(theme: truthOrDareTheme)`: with a round, the title is "Round r of t" and the subtitle is `title`; without, the title is `title`. The thin progress track stays under the header, drawn without an `Opacity` widget. The tone glow is removed; the backdrop replaces it. `bottom` goes in the scaffold's `bottom` slot. The gear opens `showGameSettingsSheet(definition: truthOrDareGame, onHowToPlay: …)` with no `onLeaveGame` (decision 8). `onBack` defaults to popping. `actions`: remove it if no caller passes it.

The prompt card is one tile-shaped panel (radius 22, a hard shadow 6 px down and 3.6 px right in `GameTheme.tileShadow`, no blur), with the TRUTH or DARE label in that kind's colour; its fade-and-slide entrance and "Written by {author}" stay.

In the router's own screens, the custom screens and the history: the game's scaffold and palette; `AppButton`s become `GamePrimaryButton` / `GameSecondaryButton`; "Error: $error" becomes "Something went wrong. Go back and try again."; `?? 'Partner'` becomes `GameStrings.partnerLabel`; dates in the history use `MyDateFormat`; dialogs and menus are wrapped in `truthOrDareDarkTheme`. "Start a new game when you are both ready." becomes "Start a new game whenever you like." In `custom_truth_or_dare_card.dart` and the two custom screens, each write through a cached provider (create, toggle privacy, delete, report) invalidates the family member first (decision 3), and the form's **Save question** enables as the player types.

`PartnerWatchingScreen` passes its "Leave for now?" function as `onBack` instead of a `leading` button.

- [ ] **Step 1: Write the failing tests.**

```dart
// truth_or_dare_shell_test.dart
testWidgets('the palette is the same in a light app and a dark one', …);
testWidgets('with a round, the header reads the round over the game\'s name', …);
testWidgets('the gear opens settings with sound and vibration, and no Leave game', …);   // control: the platform test where onLeaveGame shows it
testWidgets('the primary action shows progress while busy and takes no taps', …);
testWidgets('everything written on the ground can be read, in a light app too', …);
// for each of: invitation sent, invitation decision (plain and Intimate), expired, "{name} is up",
// history, the prompt list, the prompt form -- under ThemeData.light() and AppTheme.lightTheme; the list of screens is asserted non-empty
testWidgets('leaving the watching screen still asks first', …);                           // Back -> 'Leave for now?'; 'Stay' stays; 'Leave' pops
testWidgets('a failed load says so in plain words', …);                                   // find.textContaining('Exception') findsNothing; control: the plain sentence found
testWidgets('an unknown partner is never called "Partner"', …);                           // router screens and the prompt list
testWidgets('Save question enables as the player types', …);
testWidgets('making a prompt private, shared, then private again writes three times', …); // the cached toggle
```

Golden test, phone, with real fonts and the macOS skip: invitation decision for Intimate, invitation sent, "{name} is up", past games, the prompt list, and the prompt form **under `AppTheme.lightTheme`**.

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/truth_or_dare/truth_or_dare_shell_test.dart` — Expected: failures.
- [ ] **Step 3: Implement.** Re-point `waiting_screens_exit_test.dart`'s Truth or Dare row to `onBack: _confirmExit` (as This or That's row was), keeping `showDialog`.
- [ ] **Step 4: Run** `flutter test test/features/games --update-goldens`, then without the flag — Expected: all pass. **Open every new picture:** dark ground with red at the top; every word readable; fields and rows dark with light text; nothing clipped; buttons are the white pill.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): Truth or Dare's screens move onto the shell (platform phase 3a, task 3)"`

---

### Task 4: The flip

**Files:**
- Modify: `S/card_flip_screen.dart`, `lib/features/games/platform/feel/game_feedback.dart`
- Test: `test/features/games/truth_or_dare/truth_or_dare_flip_test.dart`; `test/features/games/truth_or_dare_ui_test.dart` (two source tests re-pointed); the platform's feedback test extended

**Interfaces:**
- Consumes: `TruthOrDareScaffold`, `GameTile`, `GameMotion`, `GameCoach` / `GameCoachStep`, `gameFeedbackProvider`; `selectQuestionForRoundProvider`, `createTruthOrDareRoundProvider`, `truthOrDareSessionRoundsProvider(sessionId)`, the repository's `selectRandomType()`.
- Produces: `CardFlipScreen` keeps its constructor exactly. `GameEvent` gains:

```dart
/// A card began to turn.            sound gameCardFlip, haptic selection
flip,
/// The card landed on a truth.      sound gameTruth,    haptic light
truth,
/// The card landed on a dare.       sound gameDare,     haptic medium
dare,
```

The screen, on `TruthOrDareScaffold` with the round in the header: "Your turn", then one large face-down card — a `GameTile` 220 wide and 300 high at most, shrinking to fit, showing "?" — and "Tap the card". A tap, in this order (decision 5):

1. Refuse a second tap (a flag set before the first await).
2. Pick truth or dare (`selectRandomType`) and the prompt (`selectQuestionForRoundProvider`, invalidated before it is read).
3. Fire `GameEvent.flip` and turn the card: it narrows to an edge, the face changes, it widens again. The face reads TRUTH or DARE in that kind's colour; nothing is ever drawn mirrored. Under reduce motion the face is shown at once.
4. When it has landed, fire `GameEvent.truth` or `GameEvent.dare`, then insert the round (`createTruthOrDareRoundProvider`, invalidated before it is read) and invalidate `truthOrDareSessionRoundsProvider(sessionId)`. The router then shows the prompt. The screen does not navigate.

If step 2 or 4 fails, the card returns face down and a message says "The card could not be turned. Try again." — and the next tap tries again. No `setState` after an await without a `mounted` check. The "Continue to Truth →" button and both `pushReplacementNamed` calls are removed.

The body is wrapped in `GameCoach(gameType: 'truth_or_dare')` with two steps, the first pointing at the card: "Tap the card. It gives you a truth or a dare." and "Answer it, or do it. `<partnerName>` sees how it went." How to play, from the gear on this screen, closes the sheet and replays the tutorial.

- [ ] **Step 1: Write the failing tests.**

```dart
testWidgets('a tap turns the card and saves the round once it has landed', …);
// before the turn ends: verifyNever(createRound); after pumpAndSettle: called(1), with the turn player as active partner
testWidgets('two taps turn one card', …);
testWidgets('landing on a dare plays the dare sound, on a truth the truth sound', …);     // [gameCardFlip, gameDare] / [gameCardFlip, gameTruth]
testWidgets('with sound switched off the flip is silent', …);                             // control: the test above
testWidgets('with vibration switched off the flip does not buzz', …);
testWidgets('under reduce motion the face is there on the next frame', …);                // no transient callbacks pending
testWidgets('the face is never drawn mirrored', …);                                       // no Transform above the label has a negative x scale at rest
testWidgets('a prompt that cannot be drawn says so, and the next tap tries again', …);    // Review Focus 5
testWidgets('a player\'s second truth is a new draw, not the first one again', …);        // the select provider is read twice with the same key -> repository called twice
testWidgets('a first-time player is shown how, and can still tap the card', …);
testWidgets('the screen does not navigate', …);                                           // the route recorder saw nothing
// platform feedback test: every GameEvent has a sound; flip/truth/dare map to the three clips
```

`truth_or_dare_ui_test.dart` has two tests that read `card_flip_screen.dart` for the text `AppSound.gameTruth` / `AppSound.gameDare`: re-point them to the behaviour (the two sound tests above cover it; keep one assertion in the old file that the three sound files exist).

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/truth_or_dare/truth_or_dare_flip_test.dart` — Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test test/features/games test/core/ui` — Expected: all pass. Add `flip.phone.png`, `flip_truth.phone.png`, `flip_dare.phone.png` and `flip_coach.phone.png` to the shell golden test, regenerate, **open them**: the card reads as a card; TRUTH and DARE unmistakable and different; the tutorial bubble does not cover the card's centre.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): Truth or Dare's card flip redrawn in tiles (platform phase 3a, task 4)"`

---

### Task 5: The truth, the dare, and watching

**Files:**
- Create: `lib/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart`
- Modify: `S/truth_reveal_screen.dart`, `S/dare_reveal_screen.dart`, `S/partner_watching_screen.dart`
- Test: `test/features/games/truth_or_dare/truth_or_dare_round_test.dart`; `truth_or_dare_ui_test.dart`'s source test re-pointed (below)

**Interfaces:**
- Consumes: `TruthOrDareScaffold`, `TruthOrDarePromptCard`, `TruthOrDarePrimaryAction`, `GameSecondaryButton`, `gameFeedbackProvider`; `truthOrDareSessionProvider(sessionId)`, `truthOrDareSessionRoundsProvider(sessionId)`.
- Produces: the three screens keep their constructors exactly, and:

```dart
// truth_or_dare_round_calls.dart -- the same requests the screens make today, moved so a test can stand in for them
/// Calls submit_truth_or_dare_answer; returns its result map.
final truthOrDareSubmitAnswerProvider = Provider<Future<Map<String, dynamic>> Function({required String roundId, required String answer})>(…);
/// The swap's direct update of the round row to a truth.
final truthOrDareSwapRoundProvider = Provider<Future<void> Function({required String roundId, required Map<String, dynamic> values})>(…);
/// Emits the round row as it changes, for the watcher.
final truthOrDareRoundStreamProvider = StreamProvider.autoDispose.family<Map<String, dynamic>, String>(…);
```

The screens talk to Supabase directly today (the answer RPC, the swap's update, the watcher's stream), which no widget test can stand in for. Those three calls move behind the providers above with the same table, columns, filters and parameters; nothing about what is sent changes. Any other direct read these screens make (the swap's skip status) moves the same way if a test needs it; say so in the report.

All three: no navigation between steps (decision 4). After the round changes — an answer sent, a dare done, a dare swapped, the partner finishing — the screen invalidates `truthOrDareSessionRoundsProvider(sessionId)` and `truthOrDareSessionProvider(sessionId)`, and the router above it shows what is next. Only when the screen was opened as its own route (`ModalRoute.of(context)?.settings.name` is `truthReveal` or `dareReveal`) does it then `pushReplacementNamed('truthOrDareSessionRouter', extra: sessionId)`, as before.

Truth: the prompt card, an answer field readable in any app theme (max 200, as now), the lock line, and **Send it**. Opening fires `GameEvent.reveal` once; sending fires `GameEvent.place`. A failure says "Your answer could not be sent. Try again." and the button works again.

Dare: the prompt card, **Done — I did it**, and **Swap this for a truth** as a `GameSecondaryButton` (or the existing notice once the swap is used). Opening fires `GameEvent.reveal` once; done fires `GameEvent.place`; the swap fires `GameEvent.tap`. Every rule about the swap is unchanged. Failures: "That could not be saved. Try again." and "The swap did not work. Try again."

Watching: "`<name>`'s turn", the prompt they got, the waiting mark. Its own stream stays; when the round completes it invalidates the two providers instead of navigating.

- [ ] **Step 1: Write the failing tests.** They override the three providers above. `truth_or_dare_ui_test.dart` has a source test that both reveal files contain `submit_truth_or_dare_answer` and never `'__revealed__'`: re-point the first half to `truth_or_dare_round_calls.dart` (the one place that names the RPC) and add that neither reveal file writes `game_session_rounds` answers itself; keep the `'__revealed__'` half as it is.

```dart
testWidgets('sending a truth saves it and refreshes the round, without navigating', …);
// rpc called once with the round id and the text; the rounds provider is read again; the route recorder saw nothing
testWidgets('opened as its own route, it still returns to the game', …);                  // route named truthReveal -> 'opened:truthOrDareSessionRouter:s1'
testWidgets('a truth that fails to send says so plainly and can be sent again', …);       // Review Focus 5; no 'Exception' text
testWidgets('the answer field is readable in a light app', …);                            // Review Focus 6: typed text and hint contrast >= 4.5 under AppTheme.lightTheme
testWidgets('a dare marked done saves and refreshes the round', …);
testWidgets('swapping a dare gives a truth without leaving the game', …);                 // the round row is updated; no navigation; the swap is not offered again
testWidgets('the swap is offered once a game', …);                                        // existing rule: with the skip used, the notice shows; control: unused -> button shows
testWidgets('opening a prompt plays the reveal sound once, and respects the switch', …);
testWidgets('the watcher sees the round finish without leaving the game', …);             // stream emits both_answered -> rounds provider read again; no navigation
testWidgets('coming back to a round already drawn shows its prompt', …);
// Review Focus 4, through TruthOrDareSessionRouterScreen: a round row for the current round, viewer is the turn player -> the prompt, 'Send it' works
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/truth_or_dare/truth_or_dare_round_test.dart` — Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test test/features/games` — Expected: all pass. Add `truth.phone.png`, `dare.phone.png`, `dare_swapped.phone.png`, `watching.phone.png` to the shell golden test, regenerate, **open them**.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): Truth or Dare's prompts and watching screen redrawn; the round stays in one place (platform phase 3a, task 5)"`

---

### Task 6: The result, the end, and where the buttons lead

**Files:**
- Modify: `S/truth_or_dare_round_result_screen.dart`, `S/truth_or_dare_end_screen.dart`, `S/truth_or_dare_session_router_screen.dart`
- Test: `test/features/games/truth_or_dare/truth_or_dare_end_test.dart`; `truth_or_dare_ui_test.dart` (the end-screen source test re-pointed); `game_session_live_test.dart` stays green unedited

**Interfaces:**
- Consumes: `GameCompleteScreen` (with `busy`), `startTruthOrDare`, `GameTile`, `gameFeedbackProvider`; `acceptTruthOrDareSessionProvider`, `abandonTruthOrDareSessionProvider`, `advanceTruthOrDareSessionProvider`.
- Produces: `TruthOrDareRoundResultScreen` and `TruthOrDareEndScreen` keep their constructors exactly.

Result: the prompt (compact) and the answer in a tile that arrives once; `GameEvent.reveal` fires once in place of the direct sound and haptic. The router passes the name of **whoever answered**: "You" when the viewer is the round's `activePartnerId`, otherwise the partner's label (decision 6); the screen's sentences read correctly for both ("You did it." / "Ama did it."). **Next round** / **See how it went** is a `GamePrimaryButton` showing progress while the advance runs; the advance provider is invalidated before it is read; a failure says "That did not go through. Try again." and the button works again.

End: `GameCompleteScreen(theme: truthOrDareTheme)` with `headline` "That was the game", `word` `COMPLETE`, `names` `['You', <partner label>]`, and a `summary` holding the two tallies in words ("You: 3 truths, 2 dares.") and "the one that stayed with us" as a tile. The screen's own completion sound and haptic are removed: `GameCompleteScreen` fires `GameEvent.complete` once. Nothing ranks one player against the other.

In the router:
- **Play again** starts a game in the finished game's tone — `startTruthOrDare(tone: session.tone)`, then `context.pushReplacementNamed('truthOrDareSessionRouter', extra: id)` — showing `busy` meanwhile, and doing nothing more if that returns null.
- **Back to games** (the end screen's second button, the expired screen, and after **Cancel invitation**) is `Navigator.of(context).maybePop()`, replacing the three `pushReplacementNamed('truthOrDareGame')` calls and the one to the tone selector.
- Accept, decline and cancel invalidate their provider before reading it, show progress, and on failure say "That did not go through. Try again." Their rules are unchanged, including that **Maybe later** ends the invitation and that declining Intimate starts the game in Spicy.
- It still reads `ref.watch(gameSessionLiveProvider(` (a source test requires it).

- [ ] **Step 1: Write the failing tests.**

```dart
testWidgets('the result names whoever answered', …);
// through the router, a both-answered round whose active partner is the viewer: 'You' over the answer; as the other player: 'Ama'
testWidgets('Next round moves on, and a failure can be tried again', …);                  // Review Focus 3 and 5: advance called twice after one failure
testWidgets('two taps on Next round advance once', …);
testWidgets('the last round leads to the end', …);                                        // advance with isCompleted true
testWidgets('the end names the two players and says the tallies in words', …);            // 8 GameTiles spell COMPLETE; 'You & Ama'
testWidgets('the end does not rank the players', …);                                      // none of 'won','lost','beat','more than' (case-insensitive); control: the tallies are found
testWidgets('the win sound plays once', …);                                               // [gameComplete], once after a rebuild
testWidgets('Play again starts a new game in the same tone', …);                          // completed 'spicy' session -> createSession tone 'spicy'; 'opened:truthOrDareSessionRouter:new-session'
testWidgets('Play again shows it is working, and a failure lets go', …);
testWidgets('Back to games returns to where the player came from', …);                    // from the end, the expired screen, and after Cancel invitation
testWidgets('accepting an invitation can be retried after a failure', …);
testWidgets('declining Intimate still starts the game in Spicy', …);                      // accept called with intimateConsent false, fallbackTone 'spicy'
```

The source test that reads the end screen for `AppSound.gameComplete` is re-pointed to "the win sound plays once".

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/truth_or_dare/truth_or_dare_end_test.dart` — Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test test/features/games` — Expected: all pass. Add `result_truth.phone.png`, `result_dare_self.phone.png`, `end.phone.png` to the shell golden test, regenerate, **open them**.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): Truth or Dare ends on the shared completion screen (platform phase 3a, task 6)"`

---

### Task 7: The way in from chat

**Files:**
- Modify: `lib/features/chat/presentation/screens/chat_screen.dart` (the Truth or Dare case of `openGameRoute` only), `test/architecture/games_untouched_test.dart`
- Test: `test/features/games/platform/chat_entry_test.dart` (add), `legacy_game_opener_test.dart` (already on another game since Task 2)

**Interfaces:**
- Consumes: routes `truthOrDareSessionRouter` (extra: the session id) and `gameLanding`.
- Produces: a chat card for a Truth or Dare game opens that game; with no session the game's landing page opens.

```dart
case ChatGameDestination.truthOrDare:
  if (sessionId != null) {
    await context.pushNamed('truthOrDareSessionRouter', extra: sessionId);
  } else {
    await context.pushNamed(
      'gameLanding',
      pathParameters: {'gameType': 'truth_or_dare'},
    );
  }
```

Match the This or That case directly above it for shape; change nothing else in the file and do not format it.

- [ ] **Step 1: Record the before.** `flutter test test/features/chat test/architecture test/accessibility --reporter failures-only` — Expected: `+1849 -3` (the three healing-journal pictures).
- [ ] **Step 2: Write the failing tests** in `chat_entry_test.dart`, in the way that file already tests This or That: the Truth or Dare case pushes `truthOrDareSessionRouter` with the id when there is one and `gameLanding` for `truth_or_dare` when there is none, and never the old `truthOrDareGame`.
- [ ] **Step 3: Run and watch them fail.**
- [ ] **Step 4: Make the edit,** then update `games_untouched_test.dart`'s pinned chat use sites in the same change, as its header says.
- [ ] **Step 5: Run** the command from Step 1 and `flutter test test/features/games` — Expected: the same three failures and no other; all Games tests pass. `git diff --stat lib/features/chat/presentation/screens/chat_screen.dart` — Expected: a handful of lines.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): a Truth or Dare chat card opens its game (platform phase 3a, task 7)"`

---

### Task 8: The pictures, the fit, and the count

**Files:**
- Modify: `test/features/games/truth_or_dare/truth_or_dare_shell_golden_test.dart`, `truth_or_dare_shell_test.dart`
- Test: the same

- [ ] **Step 1: Fit.** For each of the flip, the truth, the dare, watching, the result and the end, under both themes in `fitThemes` (assert the list non-empty): at 320×568 with a 200-character prompt and the partner name "Bartholomew-James", nothing overflows and the pinned button is fully on screen (assert its rect, not only `takeException`); at 360×640 with text at the largest scale the games routes allow, the same.
- [ ] **Step 2: Pictures under the app's own theme.** One `*.app_light.phone.png` each for the flip, the truth with text typed, the result and the end. Regenerate all pictures and **open every one**. Write down, plainly, what falls short; fix what is a defect, with a test; list what is a matter of art.
- [ ] **Step 3: Whole-suite check.**
  - `flutter test test/features/games test/core/ui` — Expected: all pass; record the count.
  - `flutter test test/features/chat test/architecture test/accessibility` — Expected: the three known failures only.
  - `flutter analyze lib/features/games test/features/games` — Expected: `102 issues found.` or fewer.
  - `git diff --stat a97d5727 -- . ':!lib/features/games' ':!test/features/games' ':!docs'` — Expected: exactly the migration, its SQL test, `chat_screen.dart` and `games_untouched_test.dart`.
  - `grep -rnE "[0-9)]\.(w|h|r|sp)\b" lib/features/games/platform; grep -rnE "MaskFilter|saveLayer|BackdropFilter|ImageFilter|Opacity\(" lib/features/games/platform` — Expected: no output.
  - `grep -rnE "'Partner'|both of you|you both" lib/features/games/truth_or_dare/presentation` — Expected: no output in a file this phase redrew (the old lobby is exempt).
- [ ] **Step 4: Report** the matters of art and anything a device must settle. The controller writes the phase notes.
- [ ] **Step 5: Commit.** `git commit -m "test(games): Truth or Dare pictures and fit; phase 3a complete (platform phase 3a, task 8)"`

---

## Phase notes (written 2026-11-24, after the final review)

### Where the work stands

- All 8 tasks are built, reviewed and committed on `feat/games-advance`, from `32cf2dcb` to `1159e09d` (41 commits after the plan). Nothing was pushed, merged or deployed.
- Tests at `1159e09d`: Games and core UI 1743 passing, 4 skipped on purpose (1.3× text margin cases; game screens are held at 1.0). Chat, architecture and accessibility 1849 passing and 3 failing; the 3 are the healing journal's large-text pictures, which fail the same way before this work. The SQL contract test for the answer function passes on a throwaway database.
- Outside Games, three files changed: one case of `openGameRoute` in `chat_screen.dart`, the migration `20261201100000_truth_or_dare_round_completes.sql`, and its SQL test.

### What changed for a player

1. A round finishes when the turn player answers (server). Before, the game stopped in round 1.
2. Truth or Dare has a landing page: Play, the five tones, Your prompts, Past games, From the community.
3. Every screen is on the games shell: dark ground, red at the top, tiles, the shared settings, a first-time tutorial on the card.
4. The card decides, turns, then saves. It is never drawn mirrored, and it is not cut off mid-turn.
5. A round is played on one screen stack; nothing swaps routes between steps. A step that fails says so in plain words and can be tried again.
6. The result names whoever answered. **Next round belongs to the partner who is reading** (owner decision); the one who answered sees "{name} is reading it."
7. The game ends on the shared completion screen. Play again starts a new game in the same tone.
8. **Leave game** is in the settings of a game in play (owner decision). It ends the game for both, after a confirmation.
9. Prompts are drawn at random and do not repeat in a game while others remain (owner decision). A partner's own shared prompt is played once a game — and can be played at all: before, it could never be saved.
10. Opening a game reads it again, in Truth or Dare **and This or That**. Before, a game reopened in the same app run showed where it stood when the player left.
11. A chat card for a Truth or Dare game opens that game.

### Before this reaches users

- **Deploy the migration before, or together with, the app.** With the new app on the old server, the turn player's "Send it" goes busy and comes back with no message, forever.
- **Rounds stuck by the old rule are not repaired in bulk.** Each heals when its turn player sends again.
- **Prompt content.** The migrations seed 5 truths and 5 dares per tone. A ten-round game runs out of unseen prompts of one kind about three times in four.
- **The card's turn is silent on a device:** `assets/sounds/game_card_flip.wav` has never existed. `tool/generate_truth_or_dare_sounds.dart` writes the truth, dare and answer sounds only.

### To look at on a phone

- The truth, dare, watching and result screens are top-heavy: a third or more of the screen is empty above the pinned button. This or That centres its content.
- Every open of a game shows the loading screen for two reads in a row. Watch for a flash.
- The landed card has nothing under it until the prompt arrives.
- Two shadow styles: black, and coloured on the landed card.
- The invitation does not look like This or That's invitation.
- The round screens do not show the tone.
- The TRUTH / DARE / name label is the smallest type on the most important card.
- "Invitation sent" is sparse.
- The prompt form's Private switch is the only pink in the game.
- The tutorial ring sits off-centre round the card and its shadow.
- The answer's type size follows the app's theme, not the shell.
- iPhone font wrapping, screen-reader announcements, emoji, and the flip's speed on a low-end Android cannot be tested here.

### Known limits, recorded for the owner

- Between rounds the landing page, the hub row and the chat card say "Your turn" to both players. For the player who answered that is untrue; opening the game shows "{name} is reading it." Phase 5's server-side "whose move" should name the reader.
- A swap whose round update fails still uses up the swap (the counter is raised before the row is updated).
- The swapped-away dare's id is kept in a JSON field because the round row has no column for it. A real column belongs in the phase 5 migration.
- There is no unique index on open sessions: two phones pressing Play again together make two invitations, and Play then fails until one is cancelled. Phase 5 migration.
- "Leave for now?" (Back on the watching screen) and "Leave this game?" (the gear) sit close together with opposite meanings.
- Leave game is not offered on the error screen, so a game whose rounds cannot be read cannot be left.
- The inviter is never told that Intimate was declined to Spicy.
- The old lobby and tone screen, and the two reveal routes, stay registered and unreached. Phase 5 removes them.
- The user manual's Truth or Dare topic is not updated. Phase 5.
- At 1.3× text two things break (the Intimate invitation with an error line on the smallest phone; one label on the end screen). Fix them before game screens are ever released from the 1.0 text hold.
- Outside Games: `scripts/local_pg_setup.sh` stops at its grants step on two Dating grants files on a clean build; about 14 AI SQL test files keep their data instead of rolling back; `chat_streak_retry_test` failed once in its tearDown and passes alone; a `flutter_tester` process has been idle in the main checkout for over a day.

### Before a third game is ported

The final review's list, for the phase 3b plan. Lift into `platform/`: a session gate widget (live listener, nested reads, loading, sign-in, error with Try again, re-read on open, last data kept on a refresh the player did not cause); a base controller for single-session toned games; one start function; a write-gate (busy, failed, written; released only when the re-read came back with data — five copies in this game); the tutorial replay, the message block, the failure line, the tone model; test support (the ink judge, the fit loop). Leave in each game: palettes, cards, sentences, round calls, scoring.

### Appendix A: decisions made during the build

Copied from the build ledger, in the order they were made. Each ends with what it costs if it is wrong.

- Ruling: Task 5 adds three small providers (answer RPC, swap update, watcher stream) in a new file — the plan's "no existing provider is edited" stands; without a seam these screens cannot be widget-tested at all, which is why they have no tests today — cost if wrong: one extra file to fold back.
- Ruling: the migration does not bulk-heal rounds stuck by the old rule; they heal when the turn player sends again — completing rounds in bulk on deploy would move chat cards and could notify for stale games — cost if wrong: a couple stuck in round 1 stays stuck until the turn player taps Send again or the 7-day sweep ends the game. FOR THE OWNER.
- Ruling: "Your turn" shown to both players before each flip is left as it is (landing, hub row, chat card agree with each other); fixed at its source in phase 5 with the push's "whose move" — cost if wrong: a player opens the game to find it is their partner's flip.
- Task 1: Ruling: reviewer's Minors 1–4 (the non-turn player's retry, the null-turn retry, user_b as turn player and revealed_at are not pinned by the contract test) are re-graded Important together and enter one fix round — the contract test is the only guard on a SECURITY DEFINER function, and losing the turn-player check in the heal would let the other player close a round — cost if wrong: four extra assertions.
- Task 1: Ruling: the fix round is test-only SQL; the controller reads the diff and runs the test itself instead of dispatching a re-review — cost if wrong: one small test change not seen by a fresh reviewer.
- Task 2: Ruling: the reviewer's Important (the controller and start function copy This or That's almost verbatim — the plan asked for a sibling) stands for this task; whether to lift the shared rules (loading vs kept state, the tap-time check, the page's context, start-then-open) into a platform helper is decided when phase 3b is planned: if 36 Questions' controller would copy those blocks a third time, the extraction is 3b's first task — cost if wrong: the same rules live in two files until then, and a fix to one must be made in the other.
- Task 2: Ruling: reviewer's Minors 1 (first item: a tone row's start-then-open must use the PAGE's context — no test fails if it uses the row's), 2 (onPrimary must decide by status, not id — the test passes a null id, so it cannot tell), 8 (a failed read of the game's own relationship provider: no controller-level test, where This or That has two) are re-graded Important together and enter one test-only fix round, with the contract's hygiene items (3, 4, 5: unnamed controls, an unguarded loop, a two-tap test with no control) — these are the rules phase 2 paid for — cost if wrong: a handful of tests.
- Task 2: Ruling: that fix round is test-only; the controller reads the diff and runs the files instead of dispatching a re-review — cost if wrong: one test-only change not seen by a fresh reviewer.
- Task 3: Ruling: reviewer's Minor 2 (the hand-built type and tone pills have no test — a dead pill passes) is re-graded Important and enters the fix round with a semantics-tap check and a 48 px minimum height — a hand-built control with no test is what the spec's §7 forbids — cost if wrong: one test.
- Task 3: Ruling: these Minors enter the same fix round because each is a line or two on screens nothing later redraws: the false comment about the 'Partner' literal (1), the waiting mark drawn in Playful's green whatever the tone (4), the card's spinner under reduce motion, Delete losing its red, and onSuccess inside the try (6), the unnamed absence control (9), the field's cursor following the app theme (10), and the tone selector's muted line on the red at about 3.4:1 — cost if wrong: a slightly larger fix commit.
- Task 4: Ruling: the tutorial is marked seen when the player turns the card (the brief was silent) — following the tutorial is the same as finishing it — cost if wrong: a player who taps the card without reading step 2 never sees step 2; How to play replays it.
- Task 4: Ruling: reviewer's Minors 1 (reduce motion switched on mid-turn strands the card face up and inert), 2 (leaving mid-turn has no test — the property this task exists for), 3 (a save whose response was lost can insert the same round again on retry: re-read the rounds on failure), 4 (the comment gives the wrong reason for the retry working) and 5 (a screen reader is not told what the card landed on) enter the fix round — cost if wrong: a slightly larger fix commit.
- Task 4: Ruling: the create-round invalidate stays although no test can observe it (its key holds a fresh map each turn) — it guards a future key change; the comment says so — cost if wrong: one dead line.
- Task 4: Ruling: fix round 2 follows the reviewer — in the failure branch read the rounds from the repository directly inside a try; invalidate the provider only when a row for this round came back; otherwise fail in place — cost if wrong: one extra read on a failed save.
- Task 5: Ruling: fix round follows the reviewer — busy flags clear only on failure; controls return when the router re-reads and still shows this screen; Completer-held tests — cost if wrong: a screen that stays busy if the router never re-reads; the back button still works.
- Task 5: Ruling: these Minors enter the same round: (1) refresh right after the answer is saved and run "mark question seen" best-effort, so a saved answer is never reported as not sent; (2) pin that a failed send does not re-read, with one router-level test; (3) the swap button is not drawn until the skip status is known (it looked live while dead); (4) a swap whose round update failed says what is true instead of "Try again" beside a button that is gone; (5) a picture of the empty truth screen; (7) the watcher stream forwards errors; (8) the own-route fallback after a swap is tested; (10) the answer field's focus ring comes back — cost if wrong: a larger fix commit.
- Task 6: Ruling: fix round follows the reviewer and Task 5's pattern — controls stay quiet after success and are released only once the re-read has settled; router-level tests hold the re-read on a Completer — cost if wrong: a button that stays busy if the re-read never returns; Back still works.
- Task 6: Ruling: these Minors enter the same round: (1) the decline/cancel ring is excluded from semantics or announced as working, not "75%"; (2) tests for the ring, the refused second tap and a failed decline; (3) two-tap tests tap twice with no pump between; (4) the "cannot start" test asserts its message so a missed tap fails it; (5) useSurface on the re-pointed ui test; (6) the unknown-partner sentences pinned with their capitals; (7) the session is re-read through a container captured before the await, so leaving mid-write does not leave a stale invitation cached; (8) Try again shows progress while the reads are loading — cost if wrong: a larger fix commit.
- Task 7: Ruling: the controller (Fable) reviewed this nine-line diff itself instead of dispatching a reviewer — it is the planned edit verbatim, and the controller re-ran the architecture, chat-entry, community-entry and legacy-opener tests — cost if wrong: one small shared-file edit not seen by a fresh reviewer; the final whole-branch review still covers it.
- Task 8: Ruling: Task 8 changed no production code, so it gets no task reviewer of its own; its tests are reviewed in the final whole-branch review, which is told to judge them — cost if wrong: a weak closing test is caught one step later.
- Final: Ruling: both Criticals and Importants I1 (Next), I3 (past games and prompt lists cached for the app run) enter the one fix wave, with the owner's three decisions — cost if wrong: none; each is something a couple meets.
- Final: Ruling: C1 is fixed in BOTH routers (Truth or Dare and This or That) — This or That is on main and has the same stale reopen — cost if wrong: one extra read each time a game is opened.
- Final: Ruling: the plan's "repositories and models are not edited" is lifted for this fix wave only, for C2 (send no question_id for a custom prompt; the model's questionId becomes nullable), the owner's prompt-picking decision, and honouring the server's refusal of a second swap — the first is a bug that stops the game, the second the owner approved, the third closes a way round the one-swap rule — cost if wrong: three small repository changes to revert.
- Final: Ruling: I4 (new client on the old server: the turn player's Send goes busy and comes back with no message, forever) gets no client code — the fix is deploy order: the migration ships before, or with, the client — FOR THE OWNER.
- Final: Ruling: these Minors join the fix wave: a refresh that fails keeps the last data on screen (a typed truth is not lost to the error screen); the server's refusal of a swap is honoured; tests for the Delete and Report dialogs in a light app, the watcher reaching the result on a live event through the real router, and two taps on Truth or Dare's own Play — cost if wrong: a larger fix commit.
- Final: Ruling (correction): Task 5's deferred note "one swap per game rests on the client's read" was wrong — increment_skip_count refuses a second swap on the server; the real gap is that the client ignored that refusal and rewrote the round anyway, which the fix wave closes. Task 6's note about the abandon provider and the hub's list is not a defect (the hub re-reads on resume and on session events).
- Final: Ruling: (reviewer's "Declined to judge" and remaining Minors — each stands, recorded) accepting an abandoned session revives it (existing repository); the user id cached across sign-out/in (existing); the landing's Play again starts Connecting while the end screen's keeps the tone (plan); the inviter is not told Intimate was declined to Spicy; a cached null relationship says "Games unlock only for an active relationship" until restart; one realtime channel kept per opened session for the app run; the user manual's Truth or Dare topic not updated (phase 5); no unique index on open sessions, so two phones pressing Play again together make two invitations and Play then fails until one is cancelled (phase 5 migration); the heal path asks the player to type again and then shows the stored old answer; the win sound replays when an old finished card is opened; "Back to games" returns to chat when opened from chat; "prompt" and "question" both used; dead code (_roundAnswer, randomTypeProvider, partnerIdProvider, hasAnswered, customQuestionId, the end screen's tone, the two reveal routes); four overlapping readability loops; no 430-wide or tablet pictures for this game — cost if wrong: each is a known, listed limit.
- Final: Ruling: F5 deviation accepted for now — the swapped-away dare's id is kept in custom_question_data.swapped_from_question_id because the round row has no column for it — cost if wrong: a workaround in a JSON field; a real column belongs in the phase 5 migration. FOR THE OWNER.
- Final: Ruling (correction to my brief): F7's premise was wrong — the server refuses a second swap by RAISING skip_unavailable, so the round was never rewritten; what a player saw was "The swap did not work. Try again." over and over. The fix as built (useSkip turns the refusal into false; the screen shows the "used" notice) is right for that.
- Final: Ruling: F1's "a failed refresh keeps the last data" is in Truth or Dare only; This or That gets the re-read on open and the loading screen, nothing more — its invitation has no quiet-after-write guard, so keeping stale data there would show a live "Let's play" after an accept that worked — cost if wrong: in This or That a refresh that fails still shows its error screen, as before.
- Final: Ruling: the re-review's N1 (after a write that worked, a re-read that FAILS now hands live controls back on the stale screen — F1's keep-last-data meeting the write gates: "Maybe later" abandons a game just accepted; Done closes a swapped dare as a done dare), N2 (a partner's one shared prompt is now drawn every time its kind comes up — unreachable before F2, and my brief said "preferred exactly as now") and N3 (Leave game dies if the screen under the open sheet changes) get a second, narrow fix from the same implementer. This breaks "no second fix wave" for the second time in this programme; I break it because N1 can end or corrupt a couple's game and came from two of my own decisions meeting, and N2 from my brief. The controller reads the diff and runs the suites instead of a third review — cost if wrong: three small changes not seen by a fresh reviewer.
- Final: Ruling: N1's fix is the reviewer's — the gates treat a failed re-read as not settled, and after a write that worked the router stops keeping the last data, so a failed re-read is the error screen with Try again (as before the fix wave); keep-last-data then covers only refreshes the player did not cause — cost if wrong: after a successful write on a bad connection the player sees the error screen and taps Try again.
- Final: Ruling: N2 — a partner's shared prompt is preferred once per game: prompts already played in this game are skipped, then the catalogue takes over — cost if wrong: a partner with one shared prompt sees it once a game instead of every time; that is the intent of "no repeat within a game".

### Appendix B: small findings left open

Copied from the build ledger.

- Task 1: minor (deferred): redundant COALESCE on both_answered in the heal condition (plan-mandated text; column is NOT NULL) (20261201100000_truth_or_dare_round_completes.sql:92)
- Task 1: minor (deferred): the report undercounts the throwaway build's error lines (8 more from the privileges replay, identical before and after); task-1-green.log is empty — GREEN rests on the mutation log and the suite's PASS line
- Task 2: minor (deferred): surviving mutants — failed read → loading instead of fresh (truth_or_dare_game.dart:64-68); dropping the recentGamesProvider invalidate (:106); the caption clamp's lower bound and total==0 fallback (:94-97); truthOrDareToneLabel untested until Task 3 uses it
- Task 2: minor (deferred): no direct RED for the new hub test (games_hub_test.dart:295), only the before-log of the test it was split from
- Task 2: minor (deferred): the old tone screen no longer catches a throw from its own pushReplacementNamed (truth_or_dare_tone_selector_screen.dart:25-52) — the screen is unreached from the shell
- Task 2: minor (deferred): offline, the first open of Truth or Dare's landing page shows "Play" even with a game in progress until one tap fails and re-reads (the game's own relationship read stays cached; the page's retry drops only the hub's) — same as This or That
- Task 2: minor (deferred): the "game not yet redrawn" tests will need moving again when Word Hunt is ported; a fixture game type that is never ported would end the churn — phase 4
- Task 3: minor (deferred): the waiting mark keeps a raw 1800 ms loop (GameMotion has no loop name; never runs under reduce motion) (truth_or_dare_game_ui.dart:472)
- Task 3: minor (deferred): three near-identical message widgets (router :537, history :178, list :216) and two identical chips (history :150, card :290) — lift one of each into the UI file
- Task 3: minor (deferred): the non-Intimate invitation shows a fire icon for every tone (router :464) — matter of art
- Task 3: minor (deferred): the ink helper does not see ColoredBox fills, a Material with no explicit colour, or typed text in a field (support/shell_screens.dart:230-241)
- Task 3: minor (deferred): the tone selector's chosen row is a 12% accent over the backdrop, so it reads as see-through among dark panels (truth_or_dare_tone_selector_screen.dart:117) — the screen is unreached after Tasks 6 and 7
- Task 3: minor (deferred): the semantics test disposes its handle at the end of the body, so a failed expect adds a second error — use addTearDown (truth_or_dare_shell_test.dart:638)
- Task 3: minor (deferred): the menu's "Delete" is #FF8A80 while the confirm dialog's "Delete" button takes the theme's error colour — two reds for one action (custom_truth_or_dare_card.dart:47)
- Task 3: minor (deferred): the "Private" badge and the "Rounds" chip carry a dot that means nothing; type badges show a dot beside an emoji — matter of art
- Task 4: minor (deferred): _replayCoach is a verbatim copy of This or That's (card_flip_screen.dart:166-172; question_screen.dart:227-233) — lift into the platform when next touched
- Task 4: minor (deferred): a retried flip redraws, so TRUTH can come back as DARE, and each draw bumps times_used on the partner's custom prompt (truth_or_dare_repository.dart:325-329) — a failed save burns one (plan-mandated "the next tap tries again")
- Task 4: minor (deferred): RED evidence is one harness failure for all 26 flip tests, with break checks for five behaviours; in the mirror loop a frame where neither label is found asserts nothing (truth_or_dare_flip_test.dart:358-369)
- Task 4: minor (deferred): "every event has a sound" passes although GameEvent.flip's clip has no file (game_feedback_test.dart:34); no test asserts every AppSound has a file — FOR THE OWNER with the missing game_card_flip.wav (tool/generate_truth_or_dare_sounds.dart writes only truth, dare and answer; adding the flip there is outside this phase's files)
- Task 4: minor (deferred): "a round that cannot be saved says so, and the next tap tries again" now passes through an unstubbed mock read that throws and is swallowed — stub getSessionRounds explicitly (truth_or_dare_flip_test.dart:420)
- Task 4: minor (deferred): the control named in the offline test is itself an absence; the real evidence is the assertions beside it — reword the comment (truth_or_dare_flip_test.dart:757-758)
- Task 4: minor (deferred): on a failed save the flip treats any error in its own rounds read (a parse error included) as "not saved"; whether a retry is then refused as a duplicate depends on a unique (session_id, round_number) constraint on game_session_rounds, not verified (card_flip_screen.dart:167)
- Task 5: minor (deferred): a swap whose round update fails leaves the swap spent with the dare still showing (the counter is incremented before the row is updated — existing order; retrying only the update would fix it) — FOR THE OWNER
- Task 5: minor (deferred): one swap per game rests on the client's read: the repository's useSkip drops the server's answer (truth_or_dare_repository.dart:487-498), and a failed skip-status read leaves the swap offered — FOR THE OWNER (repository is outside this phase) — CORRECTED at the final review: the server does refuse a second swap; the fix wave made the app honour that refusal
- Task 5: minor (deferred): the sentinel source check does not look at truth_or_dare_round_calls.dart, and the swap provider takes any values map (truth_or_dare_ui_test.dart:87-101)
- Task 5: minor (deferred): TruthOrDareRoundFailure lives in the truth screen and is imported by the dare screen (truth_reveal_screen.dart:220) — belongs with the shared widgets
- Task 5: minor (deferred): the report says 34 tests; the file has 29
- Task 5: minor (deferred): a stated control that is always true (round_test.dart:1155) — the test still discriminates through the equality after the error
- Task 5: minor (deferred): giving the controls back is pinned under a stand-in, not the session router (round_test.dart:977-1015) — one router-level test (send succeeds, rounds unchanged, Send it live again) would close it — carry to Task 8 — DONE in Task 8
- Task 5: minor (deferred): truthOrDareRoundRereading can initialise a provider from didUpdateWidget (truth_or_dare_round_calls.dart:145-146) — harmless under the router
- Task 5: minor (deferred): the best-effort "mark question seen" catch logs nothing (truth_or_dare_round_calls.dart:138-140)
- Task 5: minor (deferred): after a swap whose re-read comes back stale, the dare returns with Done live while the server holds a truth — root is the client-side swap ordering in the repository — FOR THE OWNER
- Task 6: minor (deferred): after a successful "Maybe later" the busy ring moves into "Let's play!" for the length of the re-read — reads as if a game is starting (router:750)
- Task 6: minor (deferred): the two "a still ring" tests do not assert stillness (end_test:1027, 1055)
- Task 6: minor (deferred): no test holds the re-read for a cancel with nothing to pop (router:126, 612-613), or holds the rounds read, the second half of the result's gate (result_screen:115-118) — both share code with tested paths
- Task 6: minor (deferred): after a cancel that pops, the cached session stays "invited" for the app run; reopening that same session before a live event shows the old "Invitation sent" (its Cancel repeats an idempotent abandon and pops) — invalidate once the route has finished leaving — FIXED by the final fix wave (a game is read again when it is opened)
- Task 8: minor (deferred): the two 1.3× margin breaks above — fix before games routes are ever released from the 1.0 text hold
- Final: minor (deferred): the "every screen a player can reach" list is a floor, not derived from the router; missing sign-in, session not found, loading, the three failure lines, a result with no answer, empty lists (truth_or_dare_fit_test.dart:440-466)
- Final: minor (deferred): the 3:1 inactive allowance matches by label text, not by widget (truth_or_dare_fit_test.dart:514-538); the pinned-rect assertions are near-tautological for a bottom slot; no keyboard-up case for the truth screen at 320×568
- Final: minor (deferred): every open of either game now shows the loading screen for two reads in a row (session, then rounds) — watch for a flash on a device — LIST FOR THE GATE
- Final: minor (deferred): Leave game is not offered on the error screen, so a game whose rounds cannot be read cannot be left
- Final: minor (deferred): "Leave for now?" (Back on watching) and "Leave this game?" (gear) sit close together with opposite meanings — wording, FOR THE OWNER
- Final: minor (deferred): a last-round advance still in flight when Leave lands can mark the abandoned game completed (the advance write has no status guard — existing repository)
- Final: minor (deferred): skip_unavailable is also raised when the game is not in play; the notice then says the swap was used
- Final: minor (deferred): the advance tells the router "a write landed" just after its re-read is triggered, not before (the invalidation lives in the providers file) — the re-read cannot land in the same microtask run; covered by a router test
