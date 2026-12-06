# Games Platform — Phase 4b: Snakes and Ladders on the Shell — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Move Snakes and Ladders — the fifth and last launch game — onto the shell: its own landing page, a session router that lands a player on the right screen from one read of the game, a board of white tiles painted on canvases, a move that plays once on each phone, an ending both partners can reach, and a way to end a game in play.

**Architecture:** One read of a game (`SnakesReading`: the server's payload and the account it was read for) and pure functions from it decide everything: the step, whose token is whose, what to do about the newest roll, the path a roll walks. A roll's reply is folded into the read, so the turn passes with no second round trip; the roll's own live event and its reply may arrive in either order and lead to the same screen, because a move is only ever derived from the read. The board, the die and the move player are built standalone; then the step screens on a test host; then `SnakesGameScreen` — same class, same constructor, same route — becomes the router and the old screen, board, die and notifier go in that one move.

**Tech stack:** Flutter 3.29.1, Riverpod 2, GoRouter 10.2.0, the platform in `lib/features/games/platform/`. No new dependency, no migration, no edge function.

**Spec:** `docs/superpowers/specs/2026-11-19-games-platform-design.md` — §1.1, §1.3, §2, §3.2, §3.4, §4, §7, §9. The map of today's code is `.superpowers/sdd/research/phase4b-snakes-and-ladders.md` (its D-numbers are used below). The nearest port and its phase notes: `docs/superpowers/plans/2026-11-27-games-platform-phase-4a-word-hunt.md`. The platform contract is in the doc comments of `lib/features/games/platform/game_definition.dart`.

This is **phase 4b of 5**, in **10 tasks**. The research proposed eleven; the four feedback events ride in the task that first fires them (Task 3), as decision 13 asks.

Names used below: `S/` is `lib/features/games/snakes_and_ladders/`; `T/` is `test/features/games/snakes_and_ladders/` (new); `P/` is `lib/features/games/platform/`; `W/` is `lib/features/games/word_hunt/` (the model to copy from); `M/` is `supabase/migrations/`. SQL short names: `final` is `M/20260935160000_snakes_final_hardening.sql`, `bounce` is `M/20260935150000_snakes_bounce_fidelity.sql`, `rpcs` is `M/20260935110000_snakes_and_ladders_rpcs.sql`, `schema` is `M/20260935100000_snakes_and_ladders_schema.sql`.

## Global Constraints

- **Worktree only.** `/Users/user/attune/.worktrees/games-v2`, branch `feat/games-advance`, from `0647b2cf`. Never run commands in, or edit, `/Users/user/attune`. No push, merge, rebase or deploy.
- **One task at a time** (owner, 2026-11-27): implementer, review, fix, re-review, then the next task. An implementer runs one test process at a time. No task below needs another to be in flight.
- **Model roles** (owner, 2026-11-28): this plan was written with Fable; every task is implemented and reviewed with Opus 5.5. A reviewer checks the task's brief and, beyond it, the task's own **Review this task for** list. A fix that reworks more than its finding asked for (the board's painters, the move player, the play screen's handling of a move) gets a scoped re-review before the next task builds on it.
- **Commits.** One commit per task with the message the task gives, path-limited (`git commit -m "…" -- <paths>`), ending with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Fix rounds add commits, never amend. Never stage `supabase/.temp/cli-latest` or `backup-before-planning-p2.sql`.
- **No server change.** No migration, no SQL, no edge function. If a task seems to need one, stop and report.
- **Files outside `lib/features/games/` and `test/features/games/`.** Exactly one may change: `lib/features/chat/presentation/screens/chat_screen.dart` (Task 9: the `ChatGameDestination.snakesAndLadders` case of `openGameRoute` only). `test/architecture/games_untouched_test.dart` changes only if that edit fails it. `lib/app/routing/app_router.dart` is **not** edited: the route `snakesGame` (`/games/snakes/:relationshipId`, query `session`) stays as it is, its source is pinned by hash, and it becomes the session route. There is no lobby route to redirect (checked: `snakesGame` is the game's only route).
- **Other games and the platform.** This or That, Truth or Dare, 36 Questions, Word Hunt and Paint Ball have no file edited. The platform is edited in two places only: `P/feel/game_feedback.dart` (Task 3: four events) and `P/games_catalogue.dart` (Task 4: the entry). `lib/features/games/presentation/widgets/round_handoff.dart` is not edited. `lib/features/games/presentation/widgets/game_message_bubble.dart` changes in Task 9 only.
- **Snakes and Ladders' existing files:**

| File | Rule |
|---|---|
| `S/models/snakes_models.dart` | Edited once, Task 1: `SnakesRollReply` is added and the doc comment on `SnakesSession.turns` is corrected (the server sends the last 20 rolls oldest first; `lastTurn` is right, the comment was not). Nothing is removed. |
| `S/services/snakes_service.dart` | Edited once, Task 1: `rollDie` returns the whole reply. `SnakesGateway` stays the one seam every test stands in for. |
| `S/presentation/state/snakes_provider.dart` | Task 1: one line, so the old notifier compiles against the wider reply. Task 8: `snakesCurrentUserIdProvider` (the account read once per app run), `SnakesUiState`, `SnakesNotifier` and `snakesProvider` are deleted; `snakesClientProvider` and `snakesGatewayProvider` stay. Until Task 8 no new file reads any of the four. |
| `S/presentation/screens/snakes_game_screen.dart` | `SnakesGameScreen` keeps its class name and `const SnakesGameScreen({super.key, required this.relationshipId, this.sessionId})` exactly: the route builds it. Everything else in the file is replaced in Task 8. |
| `S/presentation/widgets/snakes_board.dart` | Task 2: the pure geometry moves out to a new file and is re-exported, so the old screen and its tests compile unedited. Task 8: deleted. |
| `S/presentation/widgets/snakes_die.dart` | Untouched until Task 8, which deletes it. The new die is a new file and a new class. |
| `test/features/games/snakes_test.dart` | Task 1: its fake's `rollDie` return type only. Task 8: deleted, each test with a named successor. |

- **Who am I.** Nothing in Snakes and Ladders reads an account id and keeps it. The one identity read is `snakesSignedInNowProvider`, called at the moment of each use. The payload has no field that says who asked (it carries `user_a` and `user_b` only), so a reading carries the account that was signed in when its call was made, and every "mine / theirs" is decided from that pair. `snakesCurrentUserIdProvider`, the hub's `currentUserIdProvider`, `gamePartnerNameProvider` and `partnerNameOr` are read by no new file.
- **Existing tests are the authority.** Every test that passes today passes at the end, or has a named successor in Task 8's table that fails when the behaviour it names is broken. Never delete or loosen one to get green.
- **In every file this plan creates or redraws:** no ScreenUtil units (plain logical pixels); no blur, `MaskFilter`, `saveLayer`, `BackdropFilter` or `Opacity` widget; no app-theme colour; durations of movement through `GameMotion.of`; every animation at its end state at once under reduce motion, with what happened still said; sound and vibration only through `gameFeedbackProvider` (never `HapticFeedback`, `soundServiceProvider` or `hapticsProvider` directly); a dialog, sheet or menu in the game's dark theme (`gameDarkTheme` / `gameMaterialTheme` with `snakesTheme`); no `setState` after an await without a `mounted` check; a hand-built control carries `Semantics(container: true, excludeSemantics: true, onTap: …)`; the column is `GameContentWidth`; the board is painted (two painters, no widget per square) with the screen-reader path "The board" gives.
- **Time.** A pause is timed on something that cannot jump: an `AnimationController`, a `Timer`, or `snakesClockProvider` (a `Stopwatch`), clamped to its range. Nothing reads `DateTime.now()`.
- **Text.** Shell words in `P/game_strings.dart`; every Snakes and Ladders sentence in `S/domain/snakes_strings.dart`, word for word as "The words" gives it, non-breaking spaces included — an implementer never invents player-facing text. English only, no `.arb` edits. A partner with no name is "your partner" / "Your partner" through `GameStrings.partnerLabel`; never "Partner", never "both", never "they" for a named partner. No raw exception and no server sentence (`SnakesApiError.message`) is shown. Displayed dates go through `MyDateFormat`.
- **Formatting.** `dart format` new files only. Existing files are edited by hand and never formatted.
- **The write rules,** tested by name for every write in the task that introduces it: (1) failed: said in place, nothing a session router watches is invalidated, the control works again; (2) worked: that screen's controls stay quiet until the game is back WITH DATA — or, for a reply handed to the read, at once from the reply; (3) worked and the re-read fails: the gate's error with Try again, never the old screen with live buttons; (4) worked and the same screen is shown again: the control takes a tap again; and two taps write once. A write that worked and changed nothing never waits on a read. The writes: Play / Play again (create), Join, Not now, Cancel invitation, a roll, Leave game.
- **The platform contract.** A start, an open and a row tap complete once navigation has BEGUN (`unawaited` pushes); coming back only calls `onResume`; consumers branch on `GameLandingState.status`, never on `sessionId != null`.
- **Tests.** Screen tests call `useSurface`. A live event comes through `ControlledLive`, fired one pump AFTER mounting (the gate asks after its first frame), and a live-event test first proves its event LANDED (a call count that moved). A "two taps" test calls the handler twice and is checked against the guard's mutation (the report names the line removed and says the test then failed). An assertion of absence names its positive control. A collection is asserted non-empty before it is iterated. A request held open is a `Completer` made in the test body. A test never overrides a cached provider with a reactive one when the caching is the bug under test: the production provider body stays under test and the gateway is the fake. The fake's `verifyAllUsed()` runs in every `tearDown`. Nothing invalidates and then watches the same read inside a build. A guard reset by a pushed route's future also resets when the opener's route is in front again. Goldens are phone-pinned, generated on macOS, and opened and looked at before commit. Fit tests run under both themes in `fitThemes` (asserted non-empty) at 320×568 and 360×640 with the partner name "Bartholomew-James", at text 1.0, and 1.3 as margin (Games routes are clamped to 1.0 in the app). Every new test has been seen to fail first.
- **Known, unrelated:** flaky `session_game_abandon`, `session_game_happy_path`, `session_game_invite`, `sound_service`, `audio_session_coordinator` (re-run the file alone); three failing pictures in `test/accessibility/w10/healing_journal_large_text_test.dart`.
- **Baseline at `0647b2cf`:** `flutter test test/features/games test/core/ui` → `+3108 ~4: All tests passed!`; `flutter test test/features/chat test/architecture test/accessibility` → `+1849 -3`; `flutter analyze lib/features/games test/features/games` → `24 issues found.`

## What is wrong today, and what this plan decides

The research's defects, in its own numbering, in plain words.

| # | What a player gets today | Fixed by |
|---|---|---|
| D1 | A game that ended without a winner (declined, cancelled, lapsed, left) is drawn as "{name}'s turn", for good. | Task 1 (`endedUnplayed`, `ended`), Task 8. |
| D2 | The board closes itself seven seconds after every roll, or at any tap. | Task 6 (the board stays), Task 8 (`RoundHandoff` is no longer used). |
| D3 | The partner who did not make the last roll never sees the ending, and is told "You lost" by a card that cannot be opened. | Task 6 and Task 8 (under an open board the last move plays, then the result); Task 4 (See the last game, Past games); Task 9 (the card says who reached 100 and opens the result). Telling them by push: phase 5. |
| D4 | A stale Cancel invitation or Not now ends a game in progress. | Task 1 (`snakesDeclineWhile`: a decline is sent only after reading, in the same write, that the game is still in the state the button was drawn for), Task 5, Task 8 (the gate reads before it draws). What only the server can close: the partner's Join landing inside that one round trip. Left for phase 5's migration; the harm is a game zero rolls old. |
| D5 | Nothing in the app can end a game in play; a couple waits 24 hours to start another. | Task 8 (Leave game). |
| D6 | The signed-in account is read once and kept: a second account on the phone sees swapped tokens and cannot join. | Task 1 (the reading carries its account; the standing is kept per account), Task 8 (the old provider goes; a source scan). |
| D7 | After your first roll the turn line is gone, and the partner's number is never shown. | Task 6 (a sentence for every move; the turn line derived from the read). |
| D8 | A tap on the die just after your token stops replays the same roll. | Task 1 (the fold passes the turn at once), Task 6. |
| D9 | A roll whose reply was lost is never shown. | Task 1 (looked up inside the write by sending the same round again), Task 6 (a roll not yet shown is played, whoever made it). |
| D10 | The partner's replay blocks the die and cannot be skipped. | Task 6 (a tap ends it; no hold after it). |
| D11 | Under reduce motion a move says nothing. | Tasks 1, 3, 6 (the sentence is the whole of it). |
| D12 | Join on the landing page does not join. | Task 4. |
| D13 | Sound and vibration ignore the shell's switches. | Task 3 (four events), Task 6. |
| D14 | The server's sentences are shown word for word. | Task 1 (the game's own words), Task 8 (a source scan). |
| D15 | The server can hold a game with no board; every roll then says "Game session not found." for a day. | Tasks 1, 6: the app says "This game could not be set up." and offers to end it. The server fix is left for phase 5 (the app cannot make such a game today). |
| D16 | Five new games an hour, counting every game; the sixth says "Slow down a moment." | Tasks 1, 4, 7: said in the game's words. The number is the server's: phase 5 / the owner. |
| D17 | A create whose reply was lost keeps its key; a later Play can open a game that has since ended. | Task 8: whatever a create returns is drawn by its step. The one wrong screen it can cause is recorded as a known limit. |
| D18 | The state read does not sweep expiry: a day-old game opened from a card looks live until a roll. | Task 1: that roll's refusal is news; the game is read again and shows that it ended. |
| D19 | On a cold open the partner's token is at its end for a frame, then jumps back and walks. | Task 6 (positions are drawn as they were before the rolls not yet shown, from the first frame). |
| D20 | "Which rolls have I watched" lives in memory. | Kept, on purpose (decision 7): once per app run, per account. Left mid-replay it is not replayed again; the sentence still says it. |
| D21 | The service drops five fields of a roll's reply, and animates a reply with fields missing as a roll of 1 from the start. | Task 1 (`SnakesRollReply`; a reply with a field missing throws). |
| D22 | A `TextPainter` per numeral on every paint, and a `setState` of the whole screen per step. | Tasks 2, 3 (numerals cached; the tokens repaint alone). |
| D23 | The roll control is announced as "Die showing 4". | Task 3. |
| D24 | One realtime channel and one notifier kept per opened session for the app run. | The notifier goes (Task 8). The channel is as in the other games: left. |
| D25 | `snakes_decline_session` has no behavioural SQL test and writes no reason. | Left for phase 5's migration. |
| D26 | The die barely turns on a fast connection. | Tasks 3, 6 (it tumbles for at least 600 ms). |

## Decisions

1–13 are the owner's, taken on recommendation; 14 on are this plan's. "Owner may reverse" marks a product choice.

1. **Leave game ends the game for the couple, with no winner.** It asks first, in words that say it ends for the player and the partner and that nobody reaches 100. Offered in the gear whenever a game is in play, on either turn. The server's existing decline does it. *Owner may reverse.*
2. **The board stays after your roll:** no closing after seven seconds, none on a stray tap. *Owner may reverse.*
3. **The ending never says won, lost or beat:** "You reached 100" / "{Name} reached 100"; the completion tiles spell `HOME`. The game has a winner by its nature; the shell's language still does not rank. *Owner may reverse.*
4. **A finished chat card says the same and opens the result.** *Owner may reverse.*
5. **Past games:** a "See the last game" row and a sheet of the last 20 finished games by date only, each opening its result. No new server call. *Owner may reverse.*
6. **Play creates and invites with no question asked** (the invitation can be cancelled). The route opened with no session never creates: it resumes the open game or puts the landing page in its place. *Owner may reverse.*
7. **The partner's last move is replayed once per app run on open,** with a sentence saying what happened. A tap ends a replay and never rolls. Under reduce motion a move still says what happened. *Owner may reverse.*
8. **Every square is a white tile** painted with `paintGameTile`, with pictures at three widths. Ladders green, snakes red, your token yellow, the partner's blue — none relying on hue alone. *Owner may reverse.*
9. **The tutorial sits over the board the first time the die is yours.** *Owner may reverse.*
10. **The hourly limit and a board-less game:** the app says and defends; the server fixes wait for phase 5.
11. **The tagline stays:** "No questions, just a die".
12. **No server change in this phase.**
13. **Four `GameEvent`s** (roll, step, climb, slide) for the four existing sounds, added in the first task that fires them. The back fallback for a first route, a label for the gear's Leave row, and lifting the How-to-play-in-an-outlived-sheet fix into the platform wait for phase 5; this game's scaffold is built with Word Hunt's fix from the start.
14. **An ENDED (abandoned) card opens too.** It opens what the router draws: "This game ended before anyone reached 100." with where each token stood, or "This game ended before it was played." Why, for this game: the partner who did not end it learns from the card only the word "Ended"; the screen behind it is the one place that says nobody reached 100; the landing page keeps no row for an ended game; and the router draws that screen anyway for a board that was open, so the card adds none. It also keeps the two arcade cards alike after 4a's final review. The cost: a declined invitation's card opens onto one sentence. *Owner may reverse (one line in `gameCardOpens`).*
15. **A reading carries the account it was made for** (`SnakesReading.viewerId`), and "mine / theirs" is decided from `user_a` / `user_b` against it. A reading made for another account is never drawn.
16. **A roll's reply is folded into the read** (`snakesFold`): positions, turn, winner, round and the roll itself, with no second call. A reply the read already knows (its own live event's re-read got there first) installs nothing, marks nothing and reads nothing. *The reply and the event may arrive in either order.*
17. **A reply the server answers `existing: true` is not folded:** its positions and turn are the session's as they are now, perhaps several rolls later. The write counts as landed and the game is read again; its roll is shown by that read when it is still the newest.
18. **A refusal that says the game has moved is news, not a failure** (`snakesRefusalIsNews`: `NOT_YOUR_TURN`, `GAME_OVER`, `SESSION_EXPIRED`, `INVALID_INPUT`, `NOT_FOUND`, `FORBIDDEN`): the write counts as landed with no reply, the game is read again, no failure line is shown.
19. **How each roll leaves the write gate.** Folded, or already known: open at once, whatever any read is doing. `existing: true`, or a refusal that is news: quiet until the game is back with data; that read failing is the gate's error with Try again. Failed (the reply lost twice; the limiter three times): said in place, nothing invalidated, the die works again.
20. **A lost reply is looked up inside the write** by sending the same round once more: the server answers with the stored roll (decision 17) or makes the roll. `RATE_LIMITED` (one roll a second per player) is waited out for 1,100 ms and sent again, twice at most, and is never said.
21. **A decline is sent only after a read, inside the same write, that the game is still what the button was drawn for** (`invited` for Cancel invitation and Not now, `active` for Leave game). Otherwise nothing is sent and that read is the next screen.
22. **A move is derived from the read, never from an event.** The newest roll the screen has not begun to show is played — the partner's or the player's own, from a reply or a re-read alike. Only the newest is played; older ones are jumped. On opening, the player's own last roll is never replayed; the partner's is, once per app run per account.
23. **No hold after a move.** The sentence stays under the board until the next roll, so the die is live as soon as the partner's token stops. *Owner may reverse.*
24. **The player's own move cannot be cut short;** the partner's can, by a tap anywhere on the board or the die. *Owner may reverse.*
25. **Under an open board the last move is shown before the result,** then a 900 ms beat with the burst on 100. A finished game opened later goes straight to the result, whose summary carries the last roll's sentence and the final board.
26. **The die belongs to the player:** on the player's turn it is a white tile showing their own last roll (1 before any); while a move plays it rests, dark; on the partner's turn its place is the shell's waiting mark. The partner's number is in the sentence. *Owner may reverse.*
27. **Shapes carry what hue carries:** the player's token is a disc, the partner's a diamond, and the words under the board repeat both shapes; a ladder is two rails with rungs, a snake one curve with a head. Every stroke has a dark edge. *Owner may reverse.*
28. **Numerals:** under 400 wide only 1, the tens and both ends of every ladder and snake are numbered; from 400 every square. *Owner may reverse.*
29. **The invitation shows no board:** a message and its buttons, as Word Hunt's. The board is on the landing page's hero and on the play screen. *Owner may reverse.*
30. **Past games is a sheet over the landing page,** not a screen (a screen would need a route in `app_router.dart`). It lists `completed` games. "See the last game" is offered whenever the couple has a finished game, whatever the button says. Landing rows carry no numbers. *Owner may reverse.*
31. **How to play in the gear opens the rules sheet** on every Snakes and Ladders screen; the tutorial is not replayed. Tapping the die marks the tutorial seen.
32. **A step vibrates lightly** (`GameEvent.step`: the step sound and a selection tick, six a roll at most); the die landing and a slide land harder, a climb lighter. *Owner may reverse.*
33. **A game that cannot move is told after the fact:** a roll refused `NOT_FOUND`, or refused twice for the same round with a read in between, marks the game "could not be set up" for the app run and offers End this game. The payload hides a missing board, so it cannot be told before the first roll.
34. **The result names nobody above its summary** (`GameCompleteScreen.names` empty); the headline names who reached 100. One shared line gives the number of rolls. No per-player tally.
35. **The app coming back to the front reads the game again, once;** the live channel's own reconnect event covers a read that fails.
36. **The partner's name is read by the partner's id** from the payload or the couple, never through the cached `gamePartnerNameProvider`.
37. **The board is two painters, not one:** the tiles, numerals, ladders and snakes on one canvas, the tokens on another, so a walking token repaints nothing else (D22). No square is a widget.

## A game, as the app will show it

### The read

`snakesReadingProvider(sessionId)` answers a `SnakesReading`: `session` (the payload of `get_snakes_session_state`, or null when the server answers `NOT_FOUND` or `FORBIDDEN` — an answer, not a failure; a closed chapter answers `FORBIDDEN`) and `viewerId` (who was signed in when the call was made). The payload (`bounce:283-299`), the same for either partner:

| Field | What |
|---|---|
| `session_id`, `relationship_id`, `initiator_id`, `status` | `invited`, `active`, `completed` or `abandoned` |
| `user_a`, `user_b` | the relationship's own, to both partners. Nothing says who asked. |
| `position_a`, `position_b` | 0 (not on the board yet) to 100 |
| `board_version`, `board` | `{ladders: {from: to}, snakes: {from: to}}`; a game with no board reads with board `v1` all the same (D15) |
| `current_round` | the next roll's number; one per roll, counting both players' |
| `current_turn_user_id`, `winner_user_id` | each null when it does not apply |
| `rounds` | the last 20 rolls, **oldest first**: `round_number`, `active_partner_id`, `die_roll`, `moved_from`, `rolled_to`, `moved_to`, `movement_kind`, `did_bounce` |

A roll's reply (`final:483-497`) carries `existing`, the roll's own fields, `position_a`, `position_b`, `current_turn_user_id`, `winner_user_id` and `won` — both positions as they are after the roll. On an `existing: true` reply (`final:380-394`) the positions, the turn and the winner are the session's as they are now, and `won` is JSON null while the game has no winner.

### Whose side

Pure, from the pair `(session, viewerId)`: the viewer is a member when `viewerId` is `userA` or `userB`; the viewer's position is `positionA` when `viewerId == userA`, else `positionB`; the partner is the other of the two; the viewer sent the invitation when `initiatorId == viewerId`; the die is the viewer's when the status is `active` and `currentTurnUserId` is the viewer or null (a wrong "waiting" would lock a game shut).

### The step — `SnakesStepKind snakesStepFor(SnakesReading reading)`

Pure. The first row that matches, top to bottom:

| # | Condition | `SnakesStepKind` |
|---|---|---|
| 1 | `session == null`, or the viewer is not a member | `notFound` |
| 2 | `status == 'invited'` and the viewer sent it | `invitationSent` |
| 3 | `status == 'invited'` | `invitation` |
| 4 | `status == 'abandoned'`, no rolls and both positions 0 | `endedUnplayed` |
| 5 | `status == 'abandoned'` (Leave game, a lapse after rolls, a relationship paused or ended) | `ended` |
| 6 | `status == 'completed'` | `result` |
| 7 | `status == 'active'` | `play` |
| 8 | anything else | `notFound` |

The enum's order is: `notFound, invitationSent, invitation, endedUnplayed, ended, play, result`. `play` is one step for both turns: its screen's State must outlive a change of turn, or no move could be animated. A board-less game is not a step: the payload hides the missing board, so it reads as `play` until a roll shows it (decision 33).

**What is drawn — `SnakesStepKind snakesStepToDraw(SnakesStepKind step, {required bool boardOpen, required bool endingShown})`.** `play` when `step == result && boardOpen && !endingShown`; otherwise `step`. The router sets `boardOpen` when it draws `play` for an active game, and `endingShown` when the play screen says the last move has been shown.

### The steps, for each partner

| Step | This player sees | The partner sees | What moves it on | Live event |
|---|---|---|---|---|
| `invitationSent` | "Waiting for {name} to join" + Cancel invitation | `invitation` | The partner joins → `play`, their roll. Either declines, or 48 h → `endedUnplayed` | yes |
| `invitation` | "{Name} started a game" + Join the game / Not now | `invitationSent` | Join → `play`, this player's roll. Not now → leaves | yes |
| `play`, my roll | The board, both positions, the last move's sentence, "Your roll", a live die; Leave game in the gear | `play`, waiting | A roll → the walk, then the partner's roll — or `result` | yes, both phones |
| `play`, their roll | The board, the sentence, "{Name}'s roll", the waiting mark; Leave game in the gear | `play`, their roll | The partner's roll → their token walks here too; 24 h without a roll → `ended` | yes |
| `result` | Who reached 100, `HOME`, the last roll, the rolls, the final board, Play again | the same, with the other name | Play again → a new game's `invitationSent` | — |
| `ended` | "This game ended before anyone reached 100." and where each token stood | the same | Back to games | — |
| `endedUnplayed` | "This game ended before it was played." | the same | Back to games | — |
| `notFound` | A sentence and Back to games | — | — | — |

### The roll, and the move it shows

**The path — `SnakesMovePath snakesMovePath({required int from, required int die, required SnakesBoard board})`.** Pure. `walk` is every square stepped on, in order: `from + 1` upward; past 100 it turns back by the excess, so a walk is always `die` squares long and a bounce passes through 100 (`from 97, die 5` → `98, 99, 100, 99, 98`). `rolledTo` is `walk.last`. One feature at most applies there, never a second: a ladder (`board.ladders[rolledTo]`) or a snake (`board.snakes[rolledTo]`); `landsOn` is its far end, or `rolledTo`. The screen plays `snakesPathOfTurn(turn, board)`: that path from the turn's own start and die — or, when it does not land on the server's `movedTo`, a path that only lands there (no walk is ever played to a square the server did not name). The sentence is always built from the server's fields.

| `from` | `die` | `walk` | bounced | feature | `landsOn` |
|---|---|---|---|---|---|
| 0 | 3 | 1, 2, 3 | no | none | 3 |
| 0 | 2 | 1, 2 | no | ladder | 38 |
| 12 | 4 | 13, 14, 15, 16 | no | snake | 6 |
| 97 | 3 | 98, 99, 100 | no | none | 100 |
| 95 | 6 | 96, 97, 98, 99, 100, 99 | yes | none | 99 |
| 97 | 5 | 98, 99, 100, 99, 98 | yes | snake | 78 |
| 99 | 6 | 100, 99, 98, 97, 96, 95 | yes | snake | 75 |

(Board `v1`, `schema:36-50`: ladders 2→38, 4→14, 9→31, 21→42, 28→84, 36→44, 51→67, 71→91, 80→99; snakes 16→6, 47→26, 49→11, 56→53, 62→19, 64→60, 87→24, 93→73, 95→75, 98→78.)

**What to do about the newest roll — `SnakesShow snakesShowFor(SnakesReading reading, {required int seenThrough, required bool opening, required int watchedThrough})`.** Pure. `seenThrough` is the newest round this screen has begun to show; `opening` is true for the first reading a screen meets; `watchedThrough` is the newest round of this game this account has been shown in this app run.

| # | Condition | `SnakesShow` |
|---|---|---|
| 1 | no rolls, or the newest roll's round is not above `seenThrough` | `nothing` |
| 2 | not `opening` | `play` |
| 3 | `opening`, the viewer made the roll | `jump` |
| 4 | `opening`, its round is not above `watchedThrough` | `jump` |
| 5 | `opening` otherwise (the partner's, not yet watched) | `play` |

`jump`: the token is at its end, the sentence stands, nothing moves or sounds. A roll is noted as watched when its showing begins, so a replay left half-way is not replayed. Only the newest roll is ever played; when a move ends the screen asks again with the reading it then holds.

**Where the tokens rest — `({int mine, int theirs}) snakesShownPositions(SnakesReading reading, {required int shownThrough})`.** Pure: the session's positions, with each roll above `shownThrough` undone newest first (its roller put back on `movedFrom`). `shownThrough` is the newest round fully shown; while a move plays it is one behind `seenThrough`, so the words under the board change when the token arrives, not when it sets off.

### The landing state — `GameLandingState snakesLandingState(SnakesStanding standing, {String? partnerName})`

`SnakesStanding` is one read for one account: the couple, the open game (`get_active_snakes_session`, a read that also expires stale games and answers only `invited` or `active`) and the id of the newest `completed` game. An open game that reads `completed` or `abandoned` counts as no open game.

| Status | When | `sessionId` | Caption |
|---|---|---|---|
| `loading` | the read is in flight and nothing is known (decided by the controller) | — | — |
| `fresh` | no couple; the read failed; no open game and no finished one | — | — |
| `invited` | open, `invitation` | the open game | "{Name} started a game" |
| `waiting` | open, `invitationSent` | the open game | "Invitation sent" |
| `yourTurn` | open, `play`, the die is the viewer's | the open game | "No rolls yet", or "You 34 · {Name} 51" |
| `waiting` | open, `play`, the partner's roll | the open game | the same |
| `finished` | no open game; a finished one | the finished game | — |

## The words

Every sentence, in `S/domain/snakes_strings.dart` as `abstract final class SnakesStrings`. `{name}` is `GameStrings.partnerLabel(name)`; `{Name}` is `GameStrings.partnerLabel(name, sentenceStart: true)`. **In these tables `~` stands for a non-breaking space (` `)**: it keeps a last short word from standing alone on a line, and is part of the string.

**The game**

| Name | Text |
|---|---|
| `tagline` | No questions, just a die |
| `howToPlay` (six) | Take turns rolling one die. Your token moves that many squares. · Land at the foot of a ladder and you climb to its top. · Land on a snake's head and you slide down to its tail. · You need the exact number to land on 100. Roll more and your token turns back from 100. · The game ends when one of you reaches 100. · There is no clock. Roll whenever you like. |
| `coach` (three) | Tap the die to roll. · A ladder carries you up. A snake carries you down. · Land exactly on 100 to finish. |
| `sampleLabel` | A small board with a ladder, a snake and two tokens. |

**The landing page**

| Name | Text |
|---|---|
| `captionInvited(name)` | {Name} started a game |
| `captionInvitationSent` | Invitation sent |
| `captionNoRolls` | No rolls yet |
| `captionPositions(mine, theirs, name)` | You {mine} · {Name} {theirs} |
| `seeLastGame` | See the last game |
| `pastGames` | Past games |
| `tooManyGames` | That is enough new games for now. Try again in a little~while. |
| `pastGamesEmpty` | No finished games yet. |
| `pastGamesFailed` | Past games could not be loaded. |
| `pastGameLabel(date)` | Game of {date} *(a row, for a screen reader; the row shows `MyDateFormat.join([toDate, toTime])` of the local time)* |

A start with no relationship says `GameStrings.needsRelationship`; any other failed start `GameStrings.couldNotStart`.

**The invitation**

| Name | Text |
|---|---|
| `invitationTitle(name)` | {Name} started a~game |
| `invitationBody` | Take turns rolling one die up a board of ladders and snakes. You have the opening roll. There is no~clock. |
| `join` | Join the game |
| `notNow` | Not now |
| `joinFailed` | You could not join. Try~again. |
| `sentTitle(name)` | Waiting for {name} to~join |
| `sentBody(name)` | The invitation is in your chat. {Name} has the opening roll after~joining. |
| `cancelInvitation` | Cancel invitation |

**The board**

| Name | Text |
|---|---|
| `readoutYou(square)` | You: {square} *(square 0 is the word `start`: "You: start")* |
| `readoutPartner(name, square)` | {Name}: {square} |
| `noRollsYet` | Nobody has rolled~yet. |
| `yourRoll` | Your~roll |
| `yourRollExact(n)` | Your roll. Exactly {n} reaches~100. |
| `partnersRoll(name)` | {Name}'s~roll |
| `rollFailed` | The roll did not go through. Tap the die~again. |
| `notSetUp` | This game could not be set up. End it, then start a new~one. |
| `endThisGame` | End this game |
| `leaveTitle` | End this game? |
| `leaveBody(name)` | It ends for you and {name}. Nobody reaches~100. |
| `keepPlaying` | Keep playing |
| `endGame` | End game |

A leave that fails says `GameStrings.notThrough`. Not now and Cancel invitation that fail say `GameStrings.notThrough`.

**A move — `String snakesMoveSentence(SnakesTurn turn, {required bool mine, String? partnerName})`.** `{Who}` is "You" or `{Name}`; `{n}` is the die, `{m}` the square it ended on. The first row that holds:

| What the server recorded | Sentence |
|---|---|
| `movedTo == 100` | {Who} rolled {n} and reached~100. |
| `didBounce`, a snake | {Who} rolled {n}, turned back from 100 and slid down to~{m}. |
| `didBounce`, a ladder | {Who} rolled {n}, turned back from 100 and climbed to~{m}. |
| `didBounce` | {Who} rolled {n}, turned back from 100 and stopped on~{m}. |
| a ladder | {Who} rolled {n} and climbed to~{m}. |
| a snake | {Who} rolled {n} and slid down to~{m}. |
| otherwise | {Who} rolled {n} and moved to~{m}. |

**The ending**

| Name | Text |
|---|---|
| `headlineMine` | You reached~100 |
| `headlineTheirs(name)` | {Name} reached~100 |
| `headlineOver` | The game is~over *(a `completed` game whose winner is neither partner: defensive)* |
| `resultWord` | HOME |
| `rollsLine(n)` | The game took {n}~rolls. |
| `endedTitle` | This game ended before anyone reached~100. |
| `endedBody(mine, theirs, name)` | You were on {mine}. {Name} was on~{theirs}. *(square 0: "You were at the start." / "{Name} was at the~start.")* |
| `endedUnplayedTitle` / `endedUnplayedBody` | This game ended before it was~played. / Start a new one from Snakes and Ladders whenever you~like. |
| `notFoundTitle` | This game could not be~found. |

`String snakesHeadline(SnakesReading reading, {String? partnerName})`: `headlineMine` when the winner is the viewer, `headlineTheirs` when it is the partner, else `headlineOver`. A finished chat card says the same two sentences (Task 9 reads them from here). The words "won", "lost", "beat", "win", "winner", "loser", "first" and "both" appear in no sentence of this game; a test holds it.

**For a screen reader**

| Name | Text |
|---|---|
| `boardLabel(mine, theirs, name)` | Board of 100 squares. You are on square {mine}. {Name} is on square {theirs}. *(square 0: "You are at the start." / "{Name} is at the start.")* |
| `rollTheDie` | Roll the die |
| `rolling` | Rolling |
| `dieShows(n)` | The die shows {n} |
| `tokenYou` / `tokenPartner(name)` | Your token / {Name}'s token *(the two marks beside the words under the board)* |

Loading, sign-in and the read's error are the shell's (`GameStrings.signInToContinue`, `somethingWentWrong`, `tryAgain`); Back to games is `GameStrings.backToGames`.

**Where each failure is said, at 320×568.** The landing page: the shell's SnackBar. The invitation: `GameWriteStatus`, above its pinned buttons. The play screen: the line directly under the positions and above the die, never below the fold (the board gives up height first). The result: the first line of the summary, brought into view when it appears. Past games: in the sheet's body. The router: its own status screen.

**What a player expects to see later, and the path that shows it.** No sentence in this game promises a later screen. Two things are expected all the same:

| Ending | How it ended can be seen from |
|---|---|
| Someone reached 100 | An open board (the last move, then the result); the chat card (it opens the result); See the last game; Past games |
| Left, or lapsed after rolls | An open board becomes `ended`; the chat card (it opens `ended`). The landing page keeps no row: a known limit |
| Declined, cancelled, or lapsed before a roll | An open screen becomes `endedUnplayed`; the chat card |

## The board

`SnakesTileBoard`, in `S/presentation/widgets/snakes_tile_board.dart`: a `Stack` of two `CustomPaint`s, each in its own `RepaintBoundary`, and one `GameBurst` that is always in the tree. No square is a widget. It takes no touch.

**The numbering** is `snakesCellCentre` as it stands (moved, not rewritten): square 1 at the bottom left, the first row left to right, the next right to left, 100 at the top left. A token at 0 sits in the near corner of square 1, inside the board.

**Sizes.** The board is a square of side `min(maxWidth, maxHeight)`. With `p = side / 10`, a tile is Word Hunt's: `inset = p × 0.04`; shadow down `dy = p × 0.08`, right `dx = dy × GameTile.lean`; the face is a square of `p − 2 × inset − dy` at `(col × p + inset, rowFromTop × p + inset)`, radius `p × 0.2`, painted with `paintGameTile` in `GameTheme.tile` over `GameTheme.tileShadow`. On the play screen the board has 12 px on each side:

| Screen width | Side | Pitch `p` | Face | Numeral | Token across |
|---|---|---|---|---|---|
| 320 | 296 | 29.6 | 24.9 | 8.5 | 16.0 |
| 375 | 351 | 35.1 | 29.5 | 10.0 | 19.0 |
| 430 | 406 | 40.6 | 34.1 | 11.6 | 21.9 |

**The still layer** (repaints only when the board or `p` changes), in this order:
1. The hundred tiles.
2. Numerals: `face × 0.34` px, `FontWeight.w700`, `GameTheme.tileInk`, height 1.0, drawn without text scaling, their painted top left at `(face.left + face × 0.10, face.top + face × 0.08)`. `Set<int> snakesNumberedSquares(SnakesBoard board, double side)`: under 400, 1, every multiple of 10, and both ends of every ladder and snake; from 400, all hundred. One laid-out `TextPainter` per numeral, made again only when `p` or the text style changes and disposed with the State.
3. Ladders, each whole before the next: from the centre of its foot to the centre of its top, two rails `p × 0.14` either side of that line and a rung every `p × 0.5` along it (at least one). First every line in `SnakesColors.edge`, width `core + 2 × edge`; then every line in `SnakesColors.ladder`, width `core = max(2.0, p × 0.09)`; `edge = max(1.0, p × 0.035)`; round caps.
4. Snakes, each whole before the next: the curve `snakesFeaturePoint` traces from the head (the square that bites) to the tail, sampled at 24 points; first in `SnakesColors.edge`, width `body + 2 × edge`, then in `SnakesColors.snake`, width `body = max(3.0, p × 0.13)`; round caps. The head is a disc of radius `p × 0.17` on the head's centre (edge colour, then the snake's colour inset by `edge`) with one eye, a disc of radius `p × 0.04` in the edge colour at the head's centre.

**The token layer** (repaints whenever `moving` notifies, and when a resting position changes), in this order: the partner's token, the player's token, then the token in motion, if any, last.
- Radius `r = p × 0.27`. Each token is a shape in `SnakesColors.edge` (its rim) with the same shape in its colour inset by `rim = max(1.5, p × 0.06)`, over a copy of the rim's shape in `GameTheme.tileShadow` moved right `r × 0.11` and down `r × 0.18`.
- **The player's is a disc; the partner's a diamond** (a square of half-diagonal `r × 1.1`, turned 45°, corners rounded by `p × 0.04`).
- At rest a token sits on its square's centre. Two on one square are drawn side by side: the partner's `r × 0.55` to the right, the player's `r × 0.55` to the left. A token in motion is drawn unshifted where `snakesFeaturePoint` puts it (a straight line between squares on a walk and up a ladder; the snake's own curve down a snake).

**Colours, and what each sits on.** Computed for this plan (WCAG contrast, to one decimal); a test recomputes them and holds the bar.

| Piece | Colour | Sits on | Contrast | Bar |
|---|---|---|---|---|
| A tile | `#FFFFFF` | the backdrop at the top of the board — the game's blue `#4C7CF0`, the worst place | 3.9 | 3 |
| A tile | | the backdrop half-way down the fade (`#253867`) / the ground `#0B0B0B` | 11.4 / 19.7 | 3 |
| A numeral, a pip | `GameTheme.tileInk` `#111111` | a tile | 18.9 | 4.5 |
| A ladder | `SnakesColors.ladder` `#178A4F` | a tile | 4.4 | 3 |
| A snake | `SnakesColors.snake` `#E5484D` | a tile | 3.9 | 3 |
| Every edge and rim | `SnakesColors.edge` `#111111` | a tile | 18.9 | 3 |
| The player's token | `SnakesColors.you` `#FFC53D` | its own rim (on a tile it is only 1.6: the rim carries it) | 12.0 | 3 |
| The partner's token | `SnakesColors.partner` `#4C7CF0` | its own rim / a tile | 4.9 / 3.9 | 3 |
| A resting die's pips | `GameTheme.mutedOnGround` | its face `GameTheme.raised` | 8.5 | 3 |

Everything on the board is drawn on a white tile; only the tiles meet the fade, and white is the one colour that holds 3:1 from the blue at the top (3.9) to the ground (19.7). **What does not hold:** in the gaps between tiles (16% of the pitch) a ladder or a snake crosses the backdrop itself, and no single stroke colour holds 3:1 along a fade whose luminance runs from 0.22 to 0.003 — on the blue the red is 1.0 and the edge 4.9; half-way down the red is 2.9 and the edge 1.7; on the ground the red is 5.0 and the edge 1.0. The strokes are read on the tiles and are continuous across the gaps. Task 2's pictures put a ladder and a snake across the top rows for the owner to judge. The recorded fallback, if they break up: one flat plate of `GameTheme.ground` under the tiles (one `drawRRect`; the plate is 5.1 against the blue).

**The burst.** `GameBurst(size: p × 4)` centred on a square: `SnakesColors.ladder` at the top of a ladder when a climb ends; the game's blue on 100 when a token reaches it. Nothing under reduce motion.

**A screen reader.** With a `label`, the board is one node: `Semantics(container: true, image: true, excludeSemantics: true, label: …)`, the play screen's `boardLabel` of the positions as they rest. It changes when a token arrives, not per step. Each move is said once, by the sentence under the board (a live region); the turn is said once, by the turn line (a live region); the ending is said once, by the result announcing its headline on arrival; a replay is a move like any other. The steps of a walk announce nothing.

**The die** — `SnakesDieTile`, 64 px, in `S/presentation/widgets/snakes_die_tile.dart`. Pips are discs of radius `size × 0.085` in the usual patterns on a 3×3 grid whose outer points sit `size × 0.27` from the centre.

| `SnakesDieLook` | Drawn | Touch | For a screen reader |
|---|---|---|---|
| `ready` | A `GameTile` (white, pressing down), the face's pips in `GameTheme.tileInk` | `onTap` | one button, `rollTheDie`, activated through its semantics |
| `rolling` | The same tile; the face shown changes every `GameMotion.press` through 2, 5, 3, 6, 1, 4 and round again. Under reduce motion: no pips, a still ring (`CircularProgressIndicator(value: 0.75)`, `GameTheme.tileInk`) | none | `rolling`, a live region: said once |
| `resting` | A flat face in `GameTheme.raised`, radius 12, no shadow, pips in `GameTheme.mutedOnGround` | none | `dieShows(face)`, not a button |

**The move, in time.** One `AnimationController` per move, of length `lead + walk.length × step + (feature: pause + climb)`:

| Phase | Length | What moves | Event, as it begins |
|---|---|---|---|
| lead | what is left of `SnakesTiming.tumbleMin` (600 ms) since the tap, clamped to 0…600 ms; 0 for the partner's move | the die still tumbles | — |
| each square | `GameMotion.press` (90 ms) | the token, straight to the next square of the walk | `GameEvent.roll` as the first begins (the die lands); `GameEvent.step` as each square is reached |
| pause | `SnakesTiming.featurePause` (200 ms) | nothing | — |
| climb or slide | `GameMotion.burst` (420 ms) | the token along the ladder or the snake | `GameEvent.climb` or `GameEvent.slide` |

Every length goes through `GameMotion.of`. **Under reduce motion** all are zero: the token is at its end in the same call, `roll` sounds, then `climb` or `slide` if there was one, no `step`, and nothing is scheduled. The player's own die is pressed with `GameEvent.tap`. When the partner's move has finished being shown and the die is now the player's, `GameEvent.turn`.

## Review Focus

What a person will meet that no existing test exercises. Each has a test in the task named.

1. **Reopening in the same app run** shows the game, the landing page and Past games as they are now. (Tasks 4, 8.)
2. **A roll whose reply is lost:** looked up; shown; never rolled twice. (Tasks 1, 6.)
3. **My own roll's live event arriving during my walk, or before my reply:** one walk, one sentence, the die not re-armed. (Tasks 1, 6, 8.)
4. **The partner rolling while I watch, while my own walk plays, and while a replay plays.** (Tasks 6, 8.)
5. **Both phones open at the winning roll:** each sees the walk to 100, then the result. (Tasks 6, 8.)
6. **Leave from each side while the other's screen is open,** and while the other's roll is in flight. (Task 8.)
7. **A stale invitation screen:** Cancel invitation and Not now never end a game in play. (Tasks 1, 5.)
8. **The app closed mid-walk and reopened:** the token at its end, the sentence saying what happened, no second walk of the player's own roll. (Tasks 6, 8.)
9. **A second account on the same phone** sees its own token, its own side of an invitation, its own standing and the partner's last move, with no restart. (Tasks 1, 4, 6, 8.)
10. **320×568 with the board, the die and the turn line:** nothing overflows, the board is whole and at least 280 wide, a failure line is on screen. (Tasks 2, 6, 10.)
11. **An unknown partner name** is "your partner" in every sentence, caption and dialog. (Tasks 1, 5, 6, 7, 10.)
12. **A board-less game** says it could not be set up and can be ended. (Tasks 1, 6, 8.)
13. **The hourly limit** is said in the game's words on the landing page and on the result. (Tasks 1, 4, 7.)
14. **Reduce motion:** every move at its end at once, and said. (Tasks 3, 6, 10.)
15. **Two quick taps on anything that writes** write once: Play, Join, Not now, Cancel invitation, the die, End game, Play again. (Tasks 4, 5, 6, 7, 8.)
16. **A write that worked whose re-read fails** is the error with Try again, never the old screen with live buttons. (Tasks 5, 6, 8.)
17. **The board or the play screen removed mid-roll, mid-walk or mid-replay** throws nothing. (Tasks 3, 6, 8.)
18. **A light app theme:** the End this game dialog and the Past games sheet stay readable on the dark ground. (Tasks 4, 8, 10.)

---

## File map

```
lib/features/games/platform/
  feel/game_feedback.dart           MOD  GameEvent.roll, step, climb, slide (Task 3)
  games_catalogue.dart              MOD  snakes_and_ladders -> snakesGame; _launch goes (Task 4)

lib/features/games/snakes_and_ladders/
  snakes_game.dart                                   NEW  theme, definition, controller
  models/snakes_models.dart                          MOD  SnakesRollReply (Task 1)
  services/snakes_service.dart                       MOD  rollDie returns the whole reply (Task 1)
  domain/snakes_state.dart                           NEW  reading, standing, step, sides, show rule, fold, landing state, sentences (pure)
  domain/snakes_strings.dart                         NEW  every sentence
  domain/snakes_move.dart                            NEW  the path of a roll, and where a move is at each moment (pure)
  presentation/snakes_calls.dart                     NEW  the read, the roll, the guarded decline, the standing, past games, create
  presentation/widgets/snakes_geometry.dart          NEW  the numbering and the curve, moved from snakes_board.dart
  presentation/widgets/snakes_tile_board.dart        NEW  the board, the token marks, the hero sample, the colours
  presentation/widgets/snakes_move_player.dart       NEW  plays one move
  presentation/widgets/snakes_die_tile.dart          NEW  the die
  presentation/widgets/snakes_game_ui.dart           NEW  scaffold, status and loading screens
  presentation/widgets/snakes_past_games_sheet.dart  NEW
  presentation/screens/snakes_invitation_screen.dart NEW
  presentation/screens/snakes_play_screen.dart       NEW
  presentation/screens/snakes_result_screen.dart     NEW
  presentation/screens/snakes_game_screen.dart       MOD  resolve, then the router (Task 8)
  presentation/state/snakes_provider.dart            MOD  one line (Task 1); four members deleted (Task 8)
  presentation/widgets/snakes_board.dart             MOD  geometry re-exported (Task 2); DEL (Task 8)
  presentation/widgets/snakes_die.dart               DEL  (Task 8)

lib/features/games/presentation/widgets/game_message_bubble.dart   MOD  gameCardOpens, gameCardLabel (Task 9)
lib/features/chat/presentation/screens/chat_screen.dart            MOD  one case of openGameRoute (Task 9)

test/features/games/snakes_and_ladders/     NEW  support/, goldens/, and a test file per task
test/features/games/snakes_test.dart        MOD  the fake's rollDie (Task 1); DEL (Task 8, each test with a successor)
```

## Pre-flight: what each task hands the next

| Produced by | Consumed by | What, exactly |
|---|---|---|
| Task 1 | 3–9 | `SnakesRollReply`; `SnakesGateway.rollDie` returning it; `SnakesReading`, `SnakesStanding`, `SnakesPastGame`, `SnakesStepKind`, `snakesStepFor`, `snakesStepToDraw`, the side functions, `snakesCanRoll`, `snakesExactNeeded`, `snakesNewestRoll`, `SnakesShow`, `snakesShowFor`, `snakesShownPositions`, `snakesLandingState`, `snakesHeadline`, `snakesMoveSentence`, `SnakesStrings`, `SnakesTiming`; `snakesSignedInNowProvider`, `snakesClockProvider`, `snakesReadingProvider`, `snakesWriteLanded`, `snakesRereading`, `snakesReadAgain`, `rollSnakesDie`, `SnakesRollOutcome`, `snakesDeclineWhile`, `snakesWatchedProvider`, `snakesNotSetUpProvider`, `snakesJoinFailedProvider`, `snakesStandingProvider`, `snakesCoupleProvider`, `snakesCoupleOf`, `snakesPartnerNameProvider`, `snakesPastGamesProvider`, `createSnakesGame`, `snakesStartFailureText`; the fakes in `T/support/snakes_fakes.dart` |
| Task 2 | 3, 4, 6, 7 | `snakesCellCentre`, `SnakesFeatureMotion`, `snakesFeaturePoint` (in `snakes_geometry.dart`); `SnakesColors`; `SnakesMovingToken`; `SnakesTileBoard(board:, mine:, theirs:, moving:, label:, burstAt:, burst:, burstColor:)`; `SnakesTokenMark(mine:, size:)`; `SnakesSample(side:)` |
| Task 3 | 6 | `GameEvent.roll`, `step`, `climb`, `slide`; `SnakesMovePath`, `snakesMovePath`, `snakesPathOfTurn`, `SnakesMoveTimes`, `snakesMoveFrame`; `SnakesMovePlayer`; `SnakesDieTile`, `SnakesDieLook` |
| Task 4 | 5, 7, 8, 9 | `snakesTheme`, `snakesGame` (the scaffold's settings and rules sheet read it); `SnakesController.openSession` pushing `snakesGame` with `session`; sets `snakesJoinFailedProvider` |
| Task 5 | 6, 7, 8, 10 | `SnakesScaffold`, `SnakesScrollBody`, `SnakesStatusScreen`, `SnakesLoadingScreen`; `SnakesInvitationScreen`; `pumpSnakesStep` in `T/support/snakes_host.dart` |
| Task 6 | 8 | `SnakesPlayScreen(reading:, partnerName:, onLeave:, leaving:, leaveFailed:, onEndingShown:)` |
| Task 7 | 8 | `SnakesResultScreen(reading:, partnerName:)` |
| Task 8 | 9, 10 | `SnakesGameScreen` as the router; `snakesStepScreen(…)`; the route with no session creates nothing |
| Tasks 1, 3 share | — | `P/feel/game_feedback.dart` is Task 3's alone. `S/domain/snakes_state.dart`, `snakes_strings.dart` and `S/presentation/snakes_calls.dart` are Task 1's; later tasks only read them (a later task may add a non-breaking space to a string, and nothing else, and says so). |
| Tasks 2, 8 share | — | `S/presentation/widgets/snakes_board.dart`: Task 2 replaces its geometry with `export 'snakes_geometry.dart';`; Task 8 deletes the file. |
| Tasks 5–8 share | — | `T/support/snakes_host.dart` (Task 5 creates; 6 and 7 use, unedited); Task 8's tests use the real router and do not use the host. |

---

### Task 1: One read of a game, and what it means

No widget. Everything a screen decides is decided here, from data, and tested as tables. The fake gateway is written here, from the SQL.

**Files:**
- Modify: `S/models/snakes_models.dart`, `S/services/snakes_service.dart`; `S/presentation/state/snakes_provider.dart` (`:141-143` only: the old notifier takes `.turn` of the reply); `test/features/games/snakes_test.dart` (`_FakeSnakesGateway.rollDie` only: its return type, wrapping `rollResult` in a `SnakesRollReply` with `existing: false`, positions 0 and no turn or winner)
- Create: `S/domain/snakes_state.dart`, `S/domain/snakes_strings.dart`, `S/presentation/snakes_calls.dart`
- Test: `T/snakes_state_test.dart`, `T/snakes_calls_test.dart`, `T/snakes_fakes_test.dart`; `T/support/snakes_fakes.dart`

**Interfaces:**
- Consumes: `SnakesSession`, `SnakesTurn`, `SnakesBoard`, `SnakesMovement`, `SnakesApiError` (models); `snakesClientProvider`, `snakesGatewayProvider`; `GameLandingState`, `GameStrings`; `gameWriteLanded`, `gameRereading`, `GameWriteDeclined` (the platform's gates).
- Produces:

```dart
// S/models/snakes_models.dart
/// The server's whole answer to a roll.
@immutable
class SnakesRollReply {
  const SnakesRollReply({required this.turn, required this.existing, required this.positionA,
      required this.positionB, required this.currentTurnUserId, required this.winnerUserId});
  final SnakesTurn turn;              // the roll itself; playerId is who asked
  final bool existing;                // the server had this roll already
  final int positionA;                // as the session stands when it answered
  final int positionB;
  final String? currentTurnUserId;
  final String? winnerUserId;
  /// Throws FormatException when die_roll (1-6), moved_from, rolled_to or
  /// moved_to (0-100) or round_number (1 or more) is missing or out of
  /// range. `won` is not read: it is null on a repeated roll.
  factory SnakesRollReply.fromJson(Map<String, dynamic> json, {required String playerId});
}

// S/services/snakes_service.dart -- the one changed member
abstract class SnakesGateway {
  Future<SnakesRollReply> rollDie({required String sessionId, required int roundNumber});
}
// SnakesService.rollDie reads auth.currentUser?.id BEFORE the call, for playerId.

// S/domain/snakes_state.dart
abstract final class SnakesTiming {
  static const Duration tumbleMin = Duration(milliseconds: 600);     // movement: through GameMotion.of
  static const Duration featurePause = Duration(milliseconds: 200);  // movement
  static const Duration endBeat = Duration(milliseconds: 900);       // movement
  static const Duration limiterWait = Duration(milliseconds: 1100);  // a wait: never through GameMotion.of
  static const int limiterResends = 2;
  static const int exactFrom = 94;
  static const int pastGames = 20;
}

@immutable
class SnakesReading {
  const SnakesReading({required this.session, required this.viewerId});
  /// Null: no such game for this player (NOT_FOUND or FORBIDDEN).
  final SnakesSession? session;
  /// Who was signed in when the call was made. '' : nobody.
  final String viewerId;
}

@immutable
class SnakesStanding {
  const SnakesStanding({this.relationshipId, this.partnerId, this.open, this.lastFinishedId});
  final String? relationshipId;
  final String? partnerId;
  final SnakesReading? open;         // the couple's invited or active game
  final String? lastFinishedId;      // the newest completed game's session
}

@immutable
class SnakesPastGame {
  const SnakesPastGame({required this.sessionId, required this.completedAt});
  final String sessionId;
  final DateTime completedAt;        // UTC
}

enum SnakesStepKind { notFound, invitationSent, invitation, endedUnplayed, ended, play, result }
SnakesStepKind snakesStepFor(SnakesReading reading);
SnakesStepKind snakesStepToDraw(SnakesStepKind step, {required bool boardOpen, required bool endingShown});

bool snakesIsMember(SnakesSession session, String viewerId);
/// The other of user_a and user_b. Only for a member.
String snakesPartnerId(SnakesSession session, String viewerId);
({int mine, int theirs}) snakesPositions(SnakesSession session, String viewerId);
/// Active, a member, and the turn is the viewer's or nobody's.
bool snakesCanRoll(SnakesReading reading);
/// 100 - position from SnakesTiming.exactFrom to 99; else null.
int? snakesExactNeeded(int position);
/// turns.last: the server sends the last twenty, oldest first.
SnakesTurn? snakesNewestRoll(SnakesSession session);

enum SnakesShow { nothing, play, jump }
SnakesShow snakesShowFor(SnakesReading reading,
    {required int seenThrough, required bool opening, required int watchedThrough});
({int mine, int theirs}) snakesShownPositions(SnakesReading reading, {required int shownThrough});

/// The read already holds this roll, or a later one, or a game that is no
/// longer active: the reply has nothing to add.
bool snakesReplyIsKnown(SnakesSession current, SnakesRollReply reply);
/// [current] with a new roll's reply laid over it. Only for a reply with
/// existing false that is not snakesReplyIsKnown.
SnakesSession snakesFold(SnakesSession current, SnakesRollReply reply);
/// The server says the game is not where the screen thinks it is.
bool snakesRefusalIsNews(String code);

GameLandingState snakesLandingState(SnakesStanding standing, {String? partnerName});
String snakesHeadline(SnakesReading reading, {String? partnerName});
String snakesMoveSentence(SnakesTurn turn, {required bool mine, String? partnerName});

// S/domain/snakes_strings.dart
abstract final class SnakesStrings { … }        // "The words", name for name

// S/presentation/snakes_calls.dart
/// Who is signed in at the moment it is called. The one identity read in Snakes and Ladders.
final snakesSignedInNowProvider = Provider<String? Function()>(…);   // () => client.auth.currentUser?.id
/// Starts a clock now; call what it returns for the time since. A Stopwatch.
final snakesClockProvider = Provider<Duration Function() Function()>(…);
/// Waits. Future.delayed in the app; a test hands its own.
final snakesWaitProvider = Provider<Future<void> Function(Duration)>(…);

@immutable
class SnakesCouple { const SnakesCouple({required this.relationshipId, required this.partnerId}); … }  // == and hashCode
final snakesCoupleProvider = FutureProvider.family<SnakesCouple?, String>(…);
final snakesPartnerNameProvider = FutureProvider.family<String?, String>(…);
Future<SnakesCouple?> snakesCoupleOf(Future<SnakesCouple?> Function() read, void Function() drop);

/// One game, as the server sends it, for whoever is signed in as the call is
/// made. NOT_FOUND and FORBIDDEN are a reading with no session; anything
/// else that fails, fails. A reply handed by snakesWriteLanded is returned
/// instead of asking.
final snakesReadingProvider = FutureProvider.family<SnakesReading, String>(…);

/// A write of the player's worked. The gate is told first. With [reply]: it
/// becomes the read's value at once, with no call; and when a read was in
/// flight, one more read follows it. Without: the game is read again. The
/// standing is dropped either way.
void snakesWriteLanded(ProviderContainer container, String sessionId, {SnakesReading? reply});
/// Still being read again after a write: only data settles it.
bool snakesRereading(ProviderContainer container, String sessionId);
/// A refresh the player did not cause: drops the read, or, while one is in
/// flight, asks once more when it settles. Marks nothing.
void snakesReadAgain(ProviderContainer container, String sessionId);

/// What a roll came to.
enum SnakesRollOutcome {
  /// The reply was folded into the read: the game is drawn from it. Nothing to wait for.
  folded,
  /// The read already knew the roll: nothing installed, marked or read. Nothing to wait for.
  known,
  /// Landed, or refused because the game has moved: marked, and being read
  /// again. The screen waits for data.
  rereading,
}
/// Rolls [round] of [sessionId] for whoever is signed in. Throws
/// GameWriteDeclined, having sent nothing, when the read no longer offers
/// that roll; throws what failed when the roll failed in place (nothing is
/// invalidated).
Future<SnakesRollOutcome> rollSnakesDie(ProviderContainer container, String sessionId, {required int round});

/// Ends [sessionId] -- but only after reading, inside this call, that its
/// status is still [status] ('invited' or 'active'). Null: the decline was
/// sent and worked. A reading: the game as just read, which was not
/// [status] (or was not found): nothing was sent. Throws what the read or
/// the decline threw.
Future<SnakesReading?> snakesDeclineWhile(ProviderContainer container, String sessionId, {required String status});

/// The newest round of each game each account has been shown, for the app run.
class SnakesWatched {
  int through(String account, String sessionId);          // 0: none
  void note(String account, String sessionId, int round); // never lowers it
}
final snakesWatchedProvider = Provider<SnakesWatched>(…);
/// A roll showed that this game cannot move (decision 33). For the app run.
final snakesNotSetUpProvider = StateProvider.family<bool, String>((ref, sessionId) => false);
/// The landing page's Join failed for this session: its invitation opens
/// with the failure line showing, and clears this.
final snakesJoinFailedProvider = StateProvider.family<bool, String>((ref, sessionId) => false);

final snakesPastGamesReaderProvider =
    Provider<Future<List<SnakesPastGame>> Function(String relationshipId, {int limit})>(…);
/// For the Past games sheet: read each time it opens.
final snakesPastGamesProvider = FutureProvider.autoDispose<List<SnakesPastGame>>(…);
/// Where the couple stands, for [account] (snakesSignedInNowProvider at the
/// moment it is watched; null: nobody).
final snakesStandingProvider = FutureProvider.family<SnakesStanding, String?>(…);

class SnakesNeedsRelationship implements Exception { const SnakesNeedsRelationship(); }
class SnakesTooManyGames implements Exception { const SnakesTooManyGames(); }      // RATE_LIMITED on create
/// Creates a game for the couple of whoever is signed in now -- or returns the
/// one already open: the server allows one. The idempotency key
/// ('snakes_and_ladders:<relationship>:<uuid>') is kept across a failure,
/// dropped on success, and made anew for another relationship. Drops the standing.
Future<({String relationshipId, String sessionId})> createSnakesGame(ProviderContainer container);
/// tooManyGames, GameStrings.needsRelationship, or GameStrings.couldNotStart.
String snakesStartFailureText(Object error);
```

How the pieces work, where the signature leaves a choice:
- **Everything Word Hunt's calls file does, it does the same way** (`W/presentation/word_hunt_calls.dart`): the couple and name reads; the plain holder for a handed reply and the read in flight; the provider body that is not `async`; the follow-up read; the standing with its one re-read of the couple on `FORBIDDEN`; the past-games reader (`game_sessions`: `id, completed_at` where `relationship_id` is the couple's, `game_type` is `snakes_and_ladders` and `status` is `completed`, by `completed_at` descending, limited); the create key. Read that file first. The differences are below.
- **The reading's account.** The read asks `snakesSignedInNowProvider` immediately before the gateway call and stamps the answer with it. No clock is stamped: this game has none.
- **`snakesFold`.** Both positions, the turn and the winner are the reply's; the status is `completed` when the reply has a winner, else `active`; `currentRound` is the roll's round when there is a winner, else that plus one; the roll joins `turns` last, and `turns` keeps its newest twenty; the board and the ids are `current`'s.
- **`snakesReplyIsKnown`.** True when any roll in `current.turns` has a round at or above the reply's, or `current.status` is not `active`.
- **`snakesRefusalIsNews`** is true for `NOT_YOUR_TURN`, `GAME_OVER`, `SESSION_EXPIRED`, `INVALID_INPUT`, `NOT_FOUND`, `FORBIDDEN`; false for `RATE_LIMITED`, `UNAUTHORIZED`, `UNKNOWN` and any other code.
- **`rollSnakesDie`,** in this order:
  1. Read the game from the provider as it is now. No value, or `!snakesCanRoll`, or its `currentRound` is not `round`: throw `GameWriteDeclined` (a question answered after the step moved on sends nothing).
  2. `gateway.rollDie`. A `SnakesApiError` `RATE_LIMITED`: `snakesWaitProvider(SnakesTiming.limiterWait)`, then again, `limiterResends` times at most; a third is the failure. Anything thrown that is not a `SnakesApiError` (the reply lost, or malformed): send the same round once more; a second such throw is the failure.
  3. A refusal that is news: `NOT_FOUND` sets `snakesNotSetUpProvider(sessionId)`; so does any news refusal of a round already refused once for this session (a small map beside the reply holder); then `snakesWriteLanded(container, sessionId)` and `rereading`. Any other refusal is the failure.
  4. A reply with `existing: true`, or whose `turn.playerId` is not the reading's `viewerId`: `snakesWriteLanded(container, sessionId)`, `rereading`.
  5. Read the game from the provider again (a live event's re-read may have landed during the call). No value to fold into: as step 4. `snakesReplyIsKnown`: return `known` — nothing is installed, marked or read.
  6. Otherwise `snakesWriteLanded(container, sessionId, reply: SnakesReading(session: snakesFold(…), viewerId: …))` as the last step, synchronously, and `folded`.
- **`snakesDeclineWhile`.** `gateway.getState` directly (not through the provider). `NOT_FOUND` or `FORBIDDEN`: return a reading with no session. A status other than `status`: return that reading. Otherwise `gateway.declineSession`, and null. It calls `snakesWriteLanded` for nothing: its callers do.

`T/support/snakes_fakes.dart`. **The fake is a second implementation of the server: write it with the SQL open, function by function, and cite the lines in its comments.**
- `SnakesFacts` — what has happened to one game: the relationship's own `userA` and `userB` (sent to both partners; the default viewer `'me'` is `user_b`, the partner `'ama-id'` is `user_a`), who sent it, the status, both positions, the board version (null: no board), the next round, whose turn, the winner, every roll, and how long ago it was created and last rolled. `snakesPayload(facts)` builds the server's JSON key for key (`bounce:283-299`): no key says who asked; `board` is `v1`'s features even when the version is null; `rounds` is the last twenty, oldest first. `snakesSession(…)` parses it.
- `FakeSnakesGateway implements SnakesGateway` answers as whoever `signedIn` is at the moment of each call (a value the test may change), and refuses in the server's order:
  - `createSession` (`final:133-230`): nobody; a blank key; not a member of an active relationship → `FORBIDDEN`; a known key replays its session whatever its status; the couple's open game; the hourly limit (`createdThisHour >= 5` → `RATE_LIMITED`); no board → `INVALID_INPUT`; else a new `invited` game, both at 0, round 1. A key is recorded only for a game it made.
  - `getActiveSession` (`final:232-271`): `FORBIDDEN`; stale games expired first; the newest `invited` or `active` game's whole payload, else null.
  - `acceptSession` (`final:273-326`): `NOT_FOUND`; `FORBIDDEN`; `active` is success; not `invited`, or 48 hours old → `SESSION_EXPIRED` (an invitation is abandoned on the spot); the sender → `FORBIDDEN`; else `active`, the turn the accepter's.
  - `declineSession` (`rpcs:253-292`): `NOT_FOUND`; `FORBIDDEN`; over already is success; else `abandoned` with no turn and no winner — **whatever the status was, for either member**.
  - `rollDie` (`final:352-439`), the thirteen checks in the research's table, in that order: a stored roll of this player for this round is answered again BEFORE the relationship, expiry, limiter, `GAME_OVER`, status, turn, round and board checks; `RATE_LIMITED` before `GAME_OVER` before `SESSION_EXPIRED` before `NOT_YOUR_TURN` before `INVALID_INPUT` before `NOT_FOUND` (no board). The die comes from `dice`, a queue the test fills. The move is resolved by the fake's own port of `snakes_resolve_move` (`bounce:14-60`), not by any function in `lib/`. The reply carries the server's fields (`final:483-497`); a repeated one the session as it is now, with `won` null while nobody has won (`final:380-394`).
  - `getState` (`bounce:229-301`): `NOT_FOUND`; `FORBIDDEN`; else the payload. **An ended game stays readable,** after the next is made too.
- It records every call by name in `calls`, holds a call on a `Completer` the test hands it (`holdNext`), fails the next call of a given name with a given error — before the server acts, or with `applied: true` after it (a reply lost) — and `verifyAllUsed()` reports a hold or failure set twice or never used.
- `snakesOverrides({required gateway, String? signedIn = 'me', String? partnerName = 'Ama', ControlledLive? live})` gives the gateway, `snakesSignedInNowProvider` (a closure over a value the test may change), the couple, the partner's name, the past-games reader, `snakesWaitProvider` (recorded, instant) and the live stream. It does not override `snakesReadingProvider` or `snakesStandingProvider`: their bodies stay under test.

- [ ] **Step 1: Write the failing tests.**

```dart
// snakes_fakes_test.dart -- each test's comment cites the SQL it was read against
test('the state payload carries exactly the server\'s keys, the same for either partner', …);
// the key set equals bounce:283-299's; user_a and user_b are the relationship's own for 'me' and for 'ama-id';
// no key names the caller
test('the rolls come oldest first, the last twenty', …);                // 23 rolls -> rounds 4..23 in order
test('a game with no board still reads with one, and cannot be rolled', …);   // D15: board non-empty; rollDie -> NOT_FOUND
test('create, in the server\'s order', …);
// a known key replays an ENDED game; else the open game with existing; else RATE_LIMITED at five; else invited, 0, 0, round 1
test('accept, in the server\'s order', …);       // active -> success; lapsed -> SESSION_EXPIRED and abandoned; the sender -> FORBIDDEN
test('decline ends a game in any state, for either member; one already over is success', …);   // an ACTIVE game too
test('a roll is refused in the server\'s order', …);
// one case per check, each set up so that the NEXT check would also refuse: the earlier code wins
test('a roll\'s reply carries the server\'s fields; a repeated one the session as it is now', …);   // won null on a repeat with no winner
test('the move is resolved as the server resolves it', …);     // 0+2 -> 38 ladder; 12+4 -> 6 snake; 97+5 -> rolled 98, moved 78, bounced
test('the invitee rolls first, the turn passes, and landing on 100 completes the game', …);
test('an ended game stays readable after the next is made', …);
test('the open-game read answers only an invited or an active game', …);
test('a hold or a failure set twice, or never used, is reported', …);

// snakes_state_test.dart
test('the step, from the payload and the account it was read for', …);
// one row per line of the step table, and: an unknown status -> notFound; a viewer who is neither user -> notFound
test('who sent the invitation is decided by the account the read was made for', …);
// initiator 'a': viewerId 'a' -> invitationSent; viewerId 'b' -> invitation (Review Focus 9)
test('ended with no roll made is ended before it was played; ended part-way is ended', …);   // control: completed -> result
test('the last move is shown before the result only under a board that was open', …);
// snakesStepToDraw: (result, open, not shown) -> play; every other step and flag pair (SnakesStepKind.values, non-empty) -> itself
test('whose token is whose, from user_a and user_b', …);
test('the die is mine on my turn, and on a turn nobody holds', …);      // and not when invited, completed, abandoned, or not a member
test('the exact roll needed', …);                                       // 93 null; 94 -> 6; 99 -> 1; 100 null
test('what to do about the newest roll', …);                            // the five rows of the show table
test('the tokens rest where they were before the rolls not yet shown', …);
// rounds 1 (b: 0 -> 5) and 2 (a: 0 -> 38): shownThrough 2 -> the session's; 1 -> a at 0; 0 -> each at 0
test('a reply the read already knows has nothing to add', …);           // same round; a later round; a game no longer active; control: a newer reply
test('a roll\'s reply folded into the last read', …);
// positions, turn, round + 1, the roll last in turns; a winning reply: completed, winner, no turn, round unchanged;
// turns kept to twenty; board and ids unchanged
test('a refusal that is news', …);                                      // every code of snakes_error (rpcs:20-30), each with its answer
test('the landing state', …);                                           // one row per line of the landing table
test('an open game that reads over is no open game', …);
test('the captions and sentences name the partner, or say your partner', …);
test('the headline', …);                                                // mine; theirs, named and unknown; a winner who is neither
test('what a move did, in a sentence', …);                              // the seven rows, mine and theirs
test('no sentence ranks, or says first or both', …);
// every constant and every function of SnakesStrings with sample arguments (asserted non-empty): none of
// won, lost, beat, win, winner, loser, first, both
test('a last short word never stands alone', …);
// every string the words tables mark with ~ (listed by name, asserted non-empty) holds a   before its last word

// snakes_calls_test.dart -- a ProviderContainer, the fake gateway, the production providers
test('the read asks the server and carries the account it was made for', …);
test('the account is asked at each read, never kept', …);               // signedIn changes between two reads: viewerId follows
test('no such game, or no access, is an answer, not a failure', …);     // control: UNKNOWN throws
test('a handed reply is the next value, with no second read', …);
test('handing a reply tells the gate a write landed', …);
test('a read in flight when a reply is handed cannot replace it, and the game is asked for once more', …);
test('a refresh nobody caused marks nothing, and asks once more when a read in flight settles', …);
test('a roll folds its reply into the read: the turn passes with no second call', …);       // folded; getState count unchanged
test('a roll whose own live event got there first installs nothing', …);
// Review Focus 3: rollDie held; the read is dropped and lands with the roll; the reply completes -> known;
// gameWriteLandedProvider and the getState count both unchanged after it
test('a roll the server already had is read again, never folded', …);
// Review Focus 2: failNext('rollDie', applied: true) -> the resend answers existing -> rereading; one mark; one more getState
test('a roll whose request never arrived is rolled by the resend', …);  // two rollDie calls, the same round; folded
test('lost twice, it fails in place and invalidates nothing', …);
test('refused because the game moved, it is read again and nothing fails', …);   // the news codes looped (non-empty)
test('the limiter is waited out, twice at most', …);                    // waits recorded: [1100 ms]; three refusals -> the failure
test('a roll on a game with no board marks it could not be set up', …); // Review Focus 12
test('refused twice for the same round, the game cannot move', …);      // control: a different round between them
test('a roll asked for after the turn passed sends nothing', …);        // GameWriteDeclined; calls has no rollDie
test('a reply made for another account is not folded', …);
test('a decline is sent only after reading that the game is still as the button saw it', …);   // calls: getState, then declineSession
test('a stale Cancel ends nothing: the game the partner is playing is read, not declined', …);
// Review Focus 7, D4: the game is active; snakesDeclineWhile(status: 'invited') returns it; calls has no declineSession.
// Control: invited -> declineSession
test('the check read failing fails the decline in place; no such game is an answer', …);
test('the standing: the open game and the newest finished one', …);
test('the standing is kept per account: a second account never meets the first\'s', …);     // Review Focus 9
test('nobody signed in, or no couple: an empty standing, and the server is not asked', …);
test('past games: finished games of this couple, newest first, limited', …);
test('the Past games read is made again each time it is listened to', …);
test('creating holds its key across a failure and drops it on success', …);
test('the hourly limit is its own failure, in the game\'s words', …);   // Review Focus 13
test('with no relationship nothing is created', …);
test('what has been shown is remembered per account and per game', …);
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/snakes_and_ladders` — Expected: compile errors.
- [ ] **Step 3: Implement** the model's class, the service's return, the old notifier's one line and the old fake's one method; then the three new files and the fakes.
- [ ] **Step 4: Run** `flutter test test/features/games/snakes_and_ladders test/features/games/snakes_test.dart` then `flutter test test/features/games test/core/ui` — Expected: all pass, `snakes_test.dart` with no assertion edited. `grep -rn "currentUser\b" lib/features/games/snakes_and_ladders/presentation/snakes_calls.dart` — Expected: one line, inside `snakesSignedInNowProvider`. `grep -rn "DateTime.now" lib/features/games/snakes_and_ladders/domain lib/features/games/snakes_and_ladders/presentation/snakes_calls.dart` — Expected: no output.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): one read of a Snakes and Ladders game and what it means: the step, the fold of a roll, the guarded decline and the words (platform phase 4b, task 1)"`

**Review this task for:**
- The fake against the SQL, function by function: who `user_a` is for each partner, the order a roll is refused in, `won` on a repeat, the order of `rounds`, an ended game still readable.
- An account id captured when a provider is made, or kept across two calls.
- A roll outcome that makes the screen wait when it need not (`folded`, `known`) or not wait when it must (`existing`, news).
- Any path to `declineSession` that does not pass the check read.

---

### Task 2: The board in tiles

The game's face. Built to "The board" above, in new files; the old board and its tests keep working until Task 8.

**Files:**
- Create: `S/presentation/widgets/snakes_geometry.dart`, `S/presentation/widgets/snakes_tile_board.dart`
- Modify: `S/presentation/widgets/snakes_board.dart` (the moved lines replaced by an import and `export 'snakes_geometry.dart';` — by hand, nothing else)
- Test: `T/snakes_board_test.dart`, `T/snakes_board_golden_test.dart`; pictures in `T/goldens/`

**Interfaces:**
- Consumes: `paintGameTile`, `GameTile.lean`, `GameBurst`, `GameTheme`, `GameColors`; `SnakesBoard`, `SnakesMovement`; `SnakesStrings.sampleLabel`.
- Produces:

```dart
// snakes_geometry.dart -- moved from snakes_board.dart word for word
const int kSnakesCells = 100;
const int kSnakesPerRow = 10;
class SnakesFeatureMotion { const SnakesFeatureMotion({required this.from, required this.to, required this.progress, required this.movement}); }
Offset snakesFeaturePoint(SnakesFeatureMotion motion, Size size);
Offset snakesCellCentre(int cell, Size size);

// snakes_tile_board.dart
abstract final class SnakesColors {
  static const Color ladder = Color(0xFF178A4F);
  static const Color snake = Color(0xFFE5484D);
  static const Color you = Color(0xFFFFC53D);
  static const Color partner = GameColors.snakesAndLadders;
  static const Color edge = GameTheme.tileInk;
}

/// A token between squares.
@immutable
class SnakesMovingToken {
  const SnakesMovingToken({required this.mine, required this.motion});
  final bool mine;
  final SnakesFeatureMotion motion;
}

Set<int> snakesNumberedSquares(SnakesBoard board, double side);

class SnakesTileBoard extends StatefulWidget {
  const SnakesTileBoard({super.key, required this.board, required this.mine, required this.theirs,
      this.moving, this.label, this.burstAt, this.burst = 0, this.burstColor = SnakesColors.ladder});
  final SnakesBoard board;
  final int mine;                    // 0 to 100: where the viewer's token rests
  final int theirs;
  /// A token in motion: drawn where it says, in place of that token at rest.
  /// Each change repaints the token layer alone.
  final ValueListenable<SnakesMovingToken?>? moving;
  /// The board's one node for a screen reader. Null: no node.
  final String? label;
  /// Raise [burst] to play one burst in [burstColor] centred on square [burstAt].
  final int? burstAt;
  final int burst;
  final Color burstColor;
  @visibleForTesting
  static int debugNumeralLayouts = 0;
  @visibleForTesting
  static int debugStillPaints = 0;
}

/// A token's shape, for the words under the board: a disc for the viewer,
/// a diamond for the partner. One node, labelled by the caller.
class SnakesTokenMark extends StatelessWidget { const SnakesTokenMark({super.key, required this.mine, this.size = 16}); }

/// The landing page's hero: a still 5x5 of tiles, numbered as the board is,
/// with one ladder (3 to 14), one snake (22 to 9), the viewer's disc on 7
/// and the partner's diamond on 17; no numerals. Drawn by the board's own
/// tile, ladder, snake and token painting. Takes no touch; one node,
/// SnakesStrings.sampleLabel.
class SnakesSample extends StatelessWidget { const SnakesSample({super.key, this.side = 168}); }
```

- [ ] **Step 1: Write the failing tests.**

```dart
// snakes_board_test.dart
test('where a square\'s tile sits', …);
// side 296: square 1's face at the bottom left, 10 at the bottom right, 11 above 10, 100 at the top left; the face formula
testWidgets('every square is a tile painted on a canvas, and none is a widget', …);
// a recording canvas: 100 shadows then faces, each two rounded rectangles; find.byType(GameTile) findsNothing --
// its control: a GameTile pumped beside the board in the same test is found
test('under 400 wide only 1, the tens and the ends of ladders and snakes are numbered', …);
// v1 at 296: the set computed in the test from the board (asserted non-empty, fewer than 100); at 406: all hundred
testWidgets('the numerals are laid out once per size, not once per paint', …);
// D22: after the first frame debugNumeralLayouts equals the numbered count; five token moves later: unchanged
testWidgets('a token moving repaints the tokens, not the tiles', …);
// D22: debugStillPaints unchanged while `moving` notifies five times. Control: another board -> + 1
testWidgets('a ladder is two rails with rungs and a snake one curve with a head', …);
// one ladder: straight lines only (two rails, a rung or more), each drawn twice. One snake: one path twice, a head, an eye.
// Told apart by what is drawn, whatever its colour
testWidgets('every stroke has a dark edge under its colour', …);       // the edge first, wider, in SnakesColors.edge
testWidgets('my token is a disc and the partner\'s a diamond, each with a dark rim', …);
testWidgets('two tokens on one square are drawn side by side, mine over theirs', …);
testWidgets('a token not yet on the board sits inside square 1', …);
testWidgets('a token in motion is drawn where its motion says, unshifted and last', …);
test('everything on the board can be told from what it sits on', …);
// the contrast table, recomputed (the list asserted non-empty): a tile on gameBackdropAt at the board's top edge for
// snakesTheme at 320x568 and at 375x812 >= 3.0; ladder, snake, edge and the partner's token on a tile >= 3.0;
// each token's colour on its rim >= 3.0; numeral ink on a tile >= 4.5
testWidgets('the board is one node that says what its label says, and nothing under it', …);   // control: no label, no node
testWidgets('a burst plays on the square asked for, once each time it is raised', …);
// also raised in the same build that changes a resting position: it still plays
testWidgets('under reduce motion a burst moves nothing', …);
testWidgets('at 296 wide the board is whole and square', …);           // Review Focus 10
testWidgets('the token marks are a disc and a diamond', …);
testWidgets('the sample is still, and says what it shows', …);
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/snakes_and_ladders/snakes_board_test.dart` — Expected: compile errors.
- [ ] **Step 3: Move the geometry,** then implement the board, the marks and the sample to "The board".
- [ ] **Step 4: Run** the file, then `flutter test test/features/games/snakes_test.dart` — Expected: pass, with `snakes_test.dart` unedited (its geometry and board tests now reach the moved functions through the export).
- [ ] **Step 5: The pictures.** `snakes_board_golden_test.dart`, the board on the game's backdrop under the header's height, board `v1`: `board.small.png` (320×568), `board.phone.png` (375×812), `board.wide.png` (430×932), the tokens on 34 and 51; at phone also `board_shared.phone.png` (both on 28), `board_start.phone.png` (both at 0), `sample.phone.png`; at small `board_top.small.png` (the tokens on 99 and 100, and a test board with one ladder and one snake ending in the top two rows) and `board_grey.small.png` (the same frame through a greyscale `ColorFiltered`, in the test host only). Generate (`--update-goldens`, this file only) and **open every one**. Write down, plainly, what falls short at 320 — tiles of 24.9 px, 19 features, 8.5 px numerals — whether a ladder or a snake breaks up between tiles in the top rows (the plate is the recorded fallback), and whether the two tokens and the two features can be told apart in the grey picture.
- [ ] **Step 6: Run** `flutter test test/features/games test/core/ui` — Expected: all pass. `grep -nE "HapticFeedback|MaskFilter|saveLayer|BackdropFilter|Opacity\(|[0-9)]\.(w|h|r|sp)\b" lib/features/games/snakes_and_ladders/presentation/widgets/snakes_tile_board.dart lib/features/games/snakes_and_ladders/presentation/widgets/snakes_geometry.dart` — Expected: no output.
- [ ] **Step 7: Commit.** `git commit -m "feat(games): the Snakes and Ladders board in white tiles: ladders, snakes and two tokens that read without colour (platform phase 4b, task 2)"`

**Review this task for:**
- A ladder, a snake or a token that can only be told by its hue; a stroke with no edge; the top rows on the blue.
- The still layer repainting on a token's frame, or a numeral laid out per paint.
- The moved geometry changed in any character (the old tests are its check), or "no widget per square" asserted in a way that cannot fail.

---

### Task 3: The die and the move

The four feedback events (decision 13), the path of a roll as data, the player that plays it, and the die. Standalone: driven by a path, on a board from Task 2.

**Files:**
- Modify: `P/feel/game_feedback.dart`
- Create: `S/domain/snakes_move.dart`, `S/presentation/widgets/snakes_move_player.dart`, `S/presentation/widgets/snakes_die_tile.dart`
- Test: `test/features/games/platform/game_feedback_test.dart` (add); `T/snakes_move_test.dart`, `T/snakes_move_player_test.dart`, `T/snakes_die_test.dart`, `T/snakes_move_golden_test.dart`

**Interfaces:**
- Consumes: `SnakesBoard`, `SnakesTurn`; `SnakesFeatureMotion`, `SnakesMovingToken`, `SnakesTileBoard`; `SnakesTiming`; `GameMotion`, `GameTile`, `GameFeedback`; `SnakesStrings.rollTheDie`, `rolling`, `dieShows`; the fake's resolve (tests).
- Produces:

```dart
// P/feel/game_feedback.dart -- four values added after `dare`
enum GameEvent {
  …
  /// A die landed.
  roll,
  /// A token reached the next square.
  step,
  /// A token went up a ladder.
  climb,
  /// A token went down a snake.
  slide,
}
// sounds: roll -> AppSound.gameDice, step -> gameStep, climb -> gameLadder, slide -> gameSnake
// haptics: step -> selection; climb -> light; roll, slide -> medium

// S/domain/snakes_move.dart
enum SnakesFeature { none, ladder, snake }

@immutable
class SnakesMovePath {
  const SnakesMovePath({required this.from, required this.walk, required this.bounced,
      required this.feature, required this.landsOn});
  final int from;
  final List<int> walk;              // every square stepped on, in order; never empty
  final bool bounced;
  final SnakesFeature feature;
  final int landsOn;
  int get rolledTo => walk.last;
}
SnakesMovePath snakesMovePath({required int from, required int die, required SnakesBoard board});
/// What the screen plays for [turn]: snakesMovePath from the turn's start and
/// die -- or, when that does not land on turn.movedTo, a path whose walk is
/// [turn.movedTo] alone, with no feature.
SnakesMovePath snakesPathOfTurn(SnakesTurn turn, SnakesBoard board);

@immutable
class SnakesMoveTimes {
  const SnakesMoveTimes({required this.lead, required this.step, required this.pause, required this.climb});
  /// GameMotion.of each: tumble lead (given), GameMotion.press, SnakesTiming.featurePause, GameMotion.burst.
  factory SnakesMoveTimes.of(BuildContext context, {Duration lead = Duration.zero});
  static const SnakesMoveTimes none = …;           // all zero
  Duration lengthOf(SnakesMovePath path);
}

/// Where a move is, [elapsed] into it.
@immutable
class SnakesMoveFrame {
  final bool landed;                 // the lead is over: the die has landed
  final int stepsDone;               // squares of the walk reached
  final bool featureBegun;
  final bool done;
  final SnakesFeatureMotion motion;  // where the token is drawn
}
SnakesMoveFrame snakesMoveFrame(SnakesMovePath path, SnakesMoveTimes times, Duration elapsed);

// snakes_move_player.dart
/// Plays one move at a time. Owned by a State (its vsync), disposed with it.
/// Its value is the token in motion, or null: hand it to SnakesTileBoard.moving.
class SnakesMovePlayer extends ChangeNotifier implements ValueListenable<SnakesMovingToken?> {
  SnakesMovePlayer({required TickerProvider vsync, required void Function(GameEvent event) fire});
  bool get playing;
  /// The die of the move in play has landed, or nothing is playing.
  bool get landed;
  /// Not while [playing] (asserted). With times of no length it fires its
  /// events and calls [onDone] before it returns, and schedules nothing.
  void play(SnakesMovePath path, {required bool mine, required SnakesMoveTimes times, required VoidCallback onDone});
  /// The token at its end now; nothing more sounds; onDone once. Nothing playing: nothing.
  void finishNow();
}

// snakes_die_tile.dart
enum SnakesDieLook { ready, rolling, resting }
class SnakesDieTile extends StatefulWidget {
  const SnakesDieTile({super.key, required this.face, required this.look, this.onTap, this.size = 64});
  final int face;                    // 1 to 6
  final SnakesDieLook look;
  final VoidCallback? onTap;         // taken only when ready
  final double size;
}
```

The player fires `roll` when `landed` first reads true, `step` once for each square as `stepsDone` rises (never per frame), `climb` or `slide` when `featureBegun` first reads true; `finishNow` fires nothing. It notifies on every tick, and nothing above the board is rebuilt by a tick. After `dispose` no callback of it runs.

- [ ] **Step 1: Write the failing tests.**

```dart
// game_feedback_test.dart
test('a roll, a step, a climb and a slide each have their own sound', …);    // gameDice, gameStep, gameLadder, gameSnake
test('a step ticks, a climb taps, a roll and a slide land harder', …);       // selection 1; light 1; medium 2

// snakes_move_test.dart
test('the path of a roll', …);                                 // the seven rows of the path table
test('a walk is as long as the die, and a bounce passes through 100', …);    // every from 94..99 and die 1..6
test('one feature at most: a ladder\'s top or a snake\'s tail is never followed', …);
test('the path lands where the server\'s rule lands, for every square and every die', …);
// 600 cases on v1 (asserted non-empty), against the fake's own port of snakes_resolve_move: rolledTo, landsOn, bounced, feature
test('a turn the board does not agree with is not walked: it only lands', …);   // movedTo 40 where the path says 38 -> walk [40]
test('how long a move takes', …);
// times (lead 100, step 90, pause 200, climb 420): 0+3 -> 370 ms; 0+2 (a ladder) -> 100 + 180 + 620 ms
test('where a move is at each moment', …);
// before the lead ends: not landed, drawn on `from`; half-way through the second square; in the pause: on rolledTo,
// featureBegun false; half-way up the ladder: the motion along it; at the end and after it: done, on landsOn
test('with no time at all a move is done at once', …);         // SnakesMoveTimes.none: elapsed zero -> done, landed, featureBegun

// snakes_move_player_test.dart -- a host: SnakesTileBoard(moving: player), a recording `fire`
testWidgets('a move walks square by square, then climbs', …);  // fired: roll, step, step, climb -- in that order, once each
testWidgets('a bounce that lands on a snake walks to 100 and back, then slides', …);   // 97 + 5: roll, five steps, slide
testWidgets('nothing steps before the die has landed', …);     // a lead of 300 ms: nothing fired, landed false, until it ends
testWidgets('finished now, the token is at its end, nothing more sounds, and done is called once', …);
testWidgets('under reduce motion a move is at its end at once, and still sounds its roll and its climb', …);
// Review Focus 14: play returns with done called; fired: roll, climb -- no step; hasRunningAnimations false
testWidgets('disposed mid-move: no callback runs, no ticker is left, nothing throws', …);   // Review Focus 17
testWidgets('a tick repaints the tokens and rebuilds nothing above the board', …);     // the host's build count unchanged

// snakes_die_test.dart
testWidgets('ready: a white tile with the face\'s pips, and one control a screen reader can activate', …);
// performAction(tap) on the node labelled 'Roll the die' calls onTap once
test('the pips of each face', …);                              // 1..6: that many, in the usual places
testWidgets('rolling: the face changes and it takes no tap', …);     // control: ready, the same tap is taken
testWidgets('under reduce motion a rolling die is still, shows a ring, and says Rolling', …);
testWidgets('resting: dark, says what it shows, is not a button and takes no tap', …);
test('the die can be read in each look', …);                   // ink on white >= 4.5; muted pips on the raised face >= 3.0
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/platform/game_feedback_test.dart test/features/games/snakes_and_ladders/snakes_move_test.dart test/features/games/snakes_and_ladders/snakes_move_player_test.dart test/features/games/snakes_and_ladders/snakes_die_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement** the four events, the move's data, the player and the die.
- [ ] **Step 4: Run** the four files, then `flutter test test/features/games/platform` — Expected: all pass ("every event has a sound" and "every event plays its sound and one tap you can feel" now cover the four).
- [ ] **Step 5: The pictures.** `snakes_move_golden_test.dart`, phone-pinned: `die_ready.phone.png`, `die_rolling_still.phone.png` (reduce motion), `die_resting.phone.png`, `move_walk.phone.png` (half-way between two squares), `move_slide.phone.png` (half-way down a snake). Generate, **open each**, and say what falls short.
- [ ] **Step 6: Run** `flutter test test/features/games test/core/ui` — Expected: all pass. `git diff --stat 0647b2cf -- lib/features/games/platform` — Expected: `feel/game_feedback.dart` only.
- [ ] **Step 7: Commit.** `git commit -m "feat(games): a die, and a move that walks, climbs and slides once: four feedback events for it (platform phase 4b, task 3)"`

**Review this task for:**
- A `setState`, a callback or a ticker alive after `dispose`; `finishNow` calling `onDone` twice.
- Under reduce motion: a frame left pending, or a move that says nothing (no `roll`).
- An event fired per frame instead of per square, or twice when a tick lands on a boundary.
- A walk that can end on a square the server did not name.

---

### Task 4: The controller, the landing page, the catalogue, and Past games

After this the hub opens Snakes and Ladders' own landing page. Until Task 8, what it opens is still the old screen, on a branch nobody runs.

**Files:**
- Create: `S/snakes_game.dart`, `S/presentation/widgets/snakes_past_games_sheet.dart`
- Modify: `P/games_catalogue.dart` (the `snakes_and_ladders` entry becomes `snakesGame`; `_launch`, now with no caller, and the import only it used are deleted; the list's doc comment says what is true)
- Test: `T/snakes_controller_test.dart`, `T/snakes_past_games_test.dart`; `T/support/snakes_landing_support.dart`

**Interfaces:**
- Consumes: Task 1's providers and functions; `SnakesSample`; `GameController`, `GameDefinition`, `GameEntry`; `gameSessionEventsProvider`, `gameSessionLiveProvider`; `gameMaterialTheme`; `MyDateFormat`.
- Produces:

```dart
// S/snakes_game.dart
const GameTheme snakesTheme = GameTheme(primary: GameColors.snakesAndLadders);

final GameDefinition snakesGame = GameDefinition(
  gameType: 'snakes_and_ladders',
  title: gameTypeDisplayName('snakes_and_ladders'),
  collectionLabel: 'Arcade',
  tagline: SnakesStrings.tagline,
  theme: snakesTheme,
  icon: gameGlyphFor('snakes_and_ladders'),
  heroBuilder: (context, theme) => const SnakesSample(side: 168),
  howToPlay: SnakesStrings.howToPlay,
  controller: const SnakesController(),
  numberedRows: false,
);

class SnakesController extends GameController {
  const SnakesController();
  // watchLanding, onResume, onPrimary, entries, openSession
}

// snakes_past_games_sheet.dart
/// The couple's finished games, in the game's dark theme, over [context]'s
/// page. A row closes the sheet, then calls [onOpen] with its session.
Future<void> showSnakesPastGames(BuildContext context, {required void Function(String sessionId) onOpen});
```

The controller is `WordHuntController` (`W/word_hunt_game.dart`) with the names changed — read it first and keep each of its guards: the standing watched for the account asked at that moment; a cached standing dropped after the page's first frame, never in build (an `Expando` by element); a session event and a live event of the game in play dropping it; a read in flight that knows nothing is `loading`; a failed read that knows nothing is `fresh`; the partner's name watched by the standing's `partnerId`, never waited for; `onResume` dropping the standing and a couple or name read that failed; `onPrimary` branching on the status, never the id; a failed start said through the messenger taken before the first await; Join accepting and then opening either way, with `snakesJoinFailedProvider(sessionId)` set to what happened (a refusal that is news is not a failure); rows that open nothing while the standing is being read with nothing known; `openSession` pushing `snakesGame` with `relationshipId` in the path and `session` in the query, unawaited. The rows: `seeLastGame` when the standing has a `lastFinishedId`, then `pastGames`.

The sheet is `showWordHuntPastGames` with the names changed: the same shape, loading mark, `pastGamesEmpty`, `pastGamesFailed` with Try again, rows at least 56 px high with the date line and `pastGameLabel(date)`, and its guard against two rows opening two games.

- [ ] **Step 1: Write the failing tests.**

```dart
// snakes_controller_test.dart -- the landing page itself (GameLandingPage for 'snakes_and_ladders'), on a router host
testWidgets('nothing open and nothing finished: Play, and no rows', …);
testWidgets('their invitation: Join, and the caption names them', …);
testWidgets('an unknown partner: Your partner started a game', …);                 // Review Focus 11
testWidgets('my invitation: Waiting for Ama, Invitation sent, and Open game', …);
testWidgets('my roll: Your turn, with where each token is', …);                    // 'YOU 34 · AMA 51'
testWidgets('their roll: Waiting for Ama, the same caption, and Open game', …);
testWidgets('joined and nobody has rolled: No rolls yet', …);
testWidgets('the last game finished: Play again, with See the last game first and Past games after', …);
testWidgets('See the last game is offered while a new game is open too', …);       // decision 30
testWidgets('Play creates a game and opens it, with no question asked', …);        // createSession once; opened:snakesGame with ?session=
testWidgets('two taps on Play create one game', …);
// Review Focus 15: the page's onPrimary called twice in one frame; mutation: without the page's runOnce, two
testWidgets('Play at the hourly limit says so in the game\'s words, and the next tap asks again', …);   // Review Focus 13
testWidgets('a failed Play keeps its key and re-reads nothing: the next Play is the same request', …);  // rule 1
testWidgets('Join accepts and opens the game', …);                                  // D12
testWidgets('two taps on Join accept once', …);
testWidgets('a Join that fails opens the invitation with its failure flagged; one that then works clears it', …);
testWidgets('a Join the server refuses because the game moved opens it, with nothing flagged', …);      // the news codes looped
testWidgets('a start and an open complete once navigation has begun', …);          // the pushed route never pops; the future completes
testWidgets('opened a second time in the same app run, the page reads where the couple stands again', …);   // Review Focus 1
testWidgets('a second landing page opened over a first builds cleanly and reads again after its frame', …);
// mutation: the drop made in build -> an exception here
testWidgets('coming back to the page reads again, and a name that failed to read is asked again', …);
testWidgets('a roll\'s session event reads where the couple stands again', …);     // first: the call count moved
testWidgets('a second account on the same phone meets its own standing', …);       // Review Focus 9
testWidgets('a failed read is Play, not a dead button, and Play then opens the open game', …);
testWidgets('rows open nothing while the standing is being read with nothing known', …);
test('the definition: the tagline, six rules, no row numbers, and a hero', …);

// snakes_past_games_test.dart
testWidgets('lists the finished games by date, newest first', …);                  // dates built from local noon; the rows asserted non-empty
testWidgets('a row closes the sheet and opens that game', …);
testWidgets('two taps on rows open one game', …);                                  // the row handler called twice
testWidgets('opened a second time in the same app run, it reads again', …);        // Review Focus 1
testWidgets('nothing finished yet says so', …);
testWidgets('a read that fails says so, and Try again reads', …);
testWidgets('the sheet is readable in a light app', …);                            // Review Focus 18: expectDialogReadable under AppTheme.lightTheme
testWidgets('each row is one control for a screen reader, and can be activated', …);
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/snakes_and_ladders/snakes_controller_test.dart test/features/games/snakes_and_ladders/snakes_past_games_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement** the definition, the controller and the sheet; swap the catalogue entry.
- [ ] **Step 4: Run** the two files, then `flutter test test/features/games/platform`. Expected: all pass. The tagline is unchanged, so no hub picture should move; if one does, regenerate it (`--update-goldens`, that file only), **open it**, and say what changed.
- [ ] **Step 5: Run** `flutter test test/features/games test/core/ui` — Expected: all pass. `grep -n "_launch\|LegacyGameController('snakes" lib/features/games/platform/games_catalogue.dart` — Expected: no output.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): Snakes and Ladders' landing page, its controller and Past games (platform phase 4b, task 4)"`

**Review this task for:**
- A guard of Word Hunt's controller lost in the copy (the drop after the frame; the Join flag set to what happened; a failed name read dropped on resume).
- A branch on `sessionId != null` where the status decides.
- A row or the sheet that still opens something while the standing is unknown, or twice.

---

### Task 5: The game's frame and the invitation

The screens are built standalone, on a reading handed to them. A test host stands where the router will: a real `GameSessionGate` over the real `snakesReadingProvider`, with the fake gateway and a `ControlledLive`.

**Files:**
- Create: `S/presentation/widgets/snakes_game_ui.dart`, `S/presentation/screens/snakes_invitation_screen.dart`
- Test: `T/snakes_invitation_test.dart`; `T/support/snakes_host.dart`

**Interfaces:**
- Consumes: `snakesGame`, `snakesTheme`; `SnakesReading`, `snakesWriteLanded`, `snakesRereading`, `snakesRefusalIsNews`, `snakesDeclineWhile`, `snakesJoinFailedProvider`; `GameScaffold`, `GameWriteGates`, `GameWriteStatus`, `GameMessage`, `GameWaitingMark`, `GamePrimaryButton`, `GameSecondaryButton`, `GameLeaveScope`, `showGameSettingsSheet`, `showGameHowToPlay`, `leaveGameByItsRoute`.
- Produces:

```dart
// snakes_game_ui.dart
/// Every Snakes and Ladders screen's frame: the shell, in blue. The gear opens
/// the settings for snakesGame, with Leave game when a GameLeaveScope is
/// above (read when the gear is tapped). How to play opens the rules sheet.
/// [scrolls]: the body scrolls, centred when it fits; false for the board.
class SnakesScaffold extends StatelessWidget {
  const SnakesScaffold({super.key, required this.child, this.title = 'Snakes and Ladders', this.subtitle,
      this.onBack, this.bottom, this.scrolls = true});
}
class SnakesScrollBody extends StatelessWidget { const SnakesScrollBody({super.key, required this.child}); }
class SnakesStatusScreen extends StatelessWidget {
  const SnakesStatusScreen({super.key, required this.icon, required this.title, this.message,
      this.actionLabel, this.onAction, this.busy = false});
}
class SnakesLoadingScreen extends StatelessWidget { const SnakesLoadingScreen({super.key}); }

// snakes_invitation_screen.dart
class SnakesInvitationScreen extends ConsumerStatefulWidget {
  const SnakesInvitationScreen({super.key, required this.reading, required this.sent, this.partnerName});
  final SnakesReading reading;        // session is not null
  final bool sent;                    // true: the viewer sent it
  final String? partnerName;
}

// T/support/snakes_host.dart
/// A step screen under the gate, as the router will hold it: read, re-read
/// on the live stream, loading 'loading', error 'error' with Try again.
Future<void> pumpSnakesStep(WidgetTester tester, {required List<Override> overrides,
    required Widget Function(SnakesReading reading) step, ControlledLive? live, String sessionId = 's1',
    Size size = phone, bool fromAPage = false, Map<String, Object> stored = const {},
    bool reduceMotion = true, double textScale = 1, ThemeData? theme});
```

**The frame** is `WordHuntScaffold` (`W/presentation/widgets/word_hunt_game_ui.dart`) with the names changed, and it is built with that file's fix, not 36 Questions' scaffold: the navigator is captured when the gear is tapped, so How to play from a settings sheet that outlived its screen opens the rules from the navigator instead of a gone context. The status and loading screens are that file's too. The host is `pumpWordHuntStep` with the names changed, its refusal of a second live-stream override included.

**The invitation.** Sent: a `GameWaitingMark`, `sentTitle`, `sentBody`, and Cancel invitation (secondary). Received: `invitationTitle`, `invitationBody`, Join the game (primary), Not now (secondary). No board (decision 29). One write gate per write, `rereading: () => snakesRereading(container, sessionId)`; **every handler returns at its top while any gate of the screen is quiet.** Above the buttons, `GameWriteStatus` with `joinFailed` for Join and `GameStrings.notThrough` for the others; a working ring while Not now or Cancel invitation runs. Opened with `snakesJoinFailedProvider(sessionId)` true, `joinFailed` shows from the first frame and the flag is cleared after it.
- Join: `gateway.acceptSession`; then `snakesWriteLanded(container, sessionId)`. A refusal that is news is caught inside the write, which then counts as landed. While it runs the Join button itself shows it is working (`busy`).
- Not now and Cancel invitation: `snakesDeclineWhile(container, sessionId, status: 'invited')`. Null (declined): `leaveGameByItsRoute(context, reread: () => snakesWriteLanded(container, sessionId))` — back by the game's own route, or with nowhere to go back to the game is read again and shows that it ended. A reading (the game was no longer an invitation; nothing was sent): `snakesWriteLanded(container, sessionId, reply: reading)` — the screen that is true is drawn from the check's own read, and nothing is said. The standing is dropped either way.

- [ ] **Step 1: Write the failing tests.**

```dart
// snakes_invitation_test.dart
testWidgets('their invitation: who started it, Join the game and Not now', …);
testWidgets('my invitation: waiting for them, and Cancel invitation alone', …);     // Join findsNothing; control: on theirs it is found
testWidgets('an unknown partner is your partner in each', …);                       // Review Focus 11
testWidgets('Join that fails says so in place, re-reads nothing, and works again', …);        // rule 1: getState calls unchanged
testWidgets('Join that worked keeps the buttons quiet until the game is back with data', …);  // rule 2: the re-read held on a Completer
testWidgets('Join that worked, and the re-read fails: the error with Try again', …);          // rule 3, Review Focus 16
testWidgets('Join that worked and the invitation is shown again: Join takes a tap again', …); // rule 4
testWidgets('two taps on Join join once', …);              // the handler called twice; mutation: without the gate, two
testWidgets('Join when the game has moved reads it again and says nothing', …);               // SESSION_EXPIRED: no failure line
testWidgets('opened after a Join that failed on the landing page, the failure shows from the first frame, once', …);
testWidgets('Not now that fails says so, stays, and works again', …);                          // rule 1; the route is not popped
testWidgets('Not now shows it is working while it is sent', …);
testWidgets('Not now that worked goes back by the game\'s own route', …);                      // a sheet open over it is closed, not taken for the way back
testWidgets('Not now with nowhere to go back to reads the game again; that read failing is the error', …);   // rules 2, 3
testWidgets('two taps on Not now decline once and pop once', …);
testWidgets('Cancel invitation: the same five, by name', …);
// 'Cancel invitation that fails …', '… shows it is working …', '… that worked goes back …', '… with nowhere to go back to …',
// 'two taps on Cancel invitation …'
testWidgets('Cancel invitation after the partner joined ends nothing: the game is drawn from the check\'s read', …);
// Review Focus 7, D4: no live event was heard (the invitation is still on screen); the partner has joined and rolled.
// Tap Cancel invitation: calls has getState and no declineSession; the host draws the next step; no failure line.
// Its control: the same tap on a game still invited sends declineSession
testWidgets('Not now on an invitation that was cancelled meanwhile ends nothing and says nothing', …);
testWidgets('Join and Not now in one frame write once', …);                                    // both handlers called; one call in `calls`
testWidgets('the frame: Leave game is offered only under a GameLeaveScope', …);                // control: with one above, the row is there
testWidgets('How to play from a settings sheet that outlived its screen opens the rules', …);
// the sheet open; the step replaced under it (the host draws another screen); How to play: no exception, the rules sheet shows
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/snakes_and_ladders/snakes_invitation_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement** the frame, the invitation and the host.
- [ ] **Step 4: Run** the file, then `flutter test test/features/games test/core/ui` — Expected: all pass.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): Snakes and Ladders' frame and its invitation: a cancel or a decline is sent only for a game still waiting (platform phase 4b, task 5)"`

**Review this task for:**
- Any way Cancel invitation or Not now can reach `declineSession` for a game that is no longer `invited`.
- Two handlers writing in one frame; a button live while another's write runs.
- The scaffold copied from 36 Questions' instead of Word Hunt's (the navigator not captured at the gear's tap).

---

### Task 6: The play screen

The port's main risk: a presentation of moves over a read that changes under it. Every roll fires live events on both phones, the roller's included, so re-reads land in the middle of a walk as a matter of course.

**Files:**
- Create: `S/presentation/screens/snakes_play_screen.dart`
- Test: `T/snakes_play_test.dart`

**Interfaces:**
- Consumes: `SnakesTileBoard`, `SnakesTokenMark`, `SnakesColors`; `SnakesMovePlayer`, `SnakesMoveTimes`, `snakesPathOfTurn`, `SnakesDieTile`; `SnakesScaffold`; `SnakesReading`, `snakesCanRoll`, `snakesExactNeeded`, `snakesNewestRoll`, `snakesShowFor`, `snakesShownPositions`, `snakesPositions`, `snakesMoveSentence`, `rollSnakesDie`, `SnakesRollOutcome`, `snakesWatchedProvider`, `snakesNotSetUpProvider`, `snakesClockProvider`, `SnakesTiming`; `GameWriteGates`, `GameWriteStatus`, `GameFailureLine`, `GameWaitingMark`, `GameSecondaryButton`, `GameCoach`, `GameCoachStep`, `gameCoachStoreProvider`, `gameFeedbackProvider`; `pumpSnakesStep`.
- Produces:

```dart
class SnakesPlayScreen extends ConsumerStatefulWidget {
  const SnakesPlayScreen({super.key, required this.reading, this.partnerName, required this.onLeave,
      this.leaving = false, this.leaveFailed = false, this.onEndingShown});
  /// The session is not null and the viewer a member. Active -- or completed,
  /// while the last move is shown.
  final SnakesReading reading;
  final String? partnerName;
  /// The router asks and ends (Task 8). Called by End this game.
  final VoidCallback onLeave;
  final bool leaving;                // a leave is being sent: nothing here takes a touch
  final bool leaveFailed;            // the last leave failed: said in the line
  /// The game is over and nothing of it is left to show. Called once.
  final VoidCallback? onEndingShown;
}
```

**Layout.** `SnakesScaffold(scrolls: false)`, under one `GameCoach` that always wraps the body (one tree shape: the tutorial never remounts the board). The body is one block, centred in the space: the board, then the tray. The board is a square of side `min(width − 24, height − the tray)`.

The tray, top to bottom (gaps 10, 6, 4, 8, 8 px above each row and under the last):

| Row | What |
|---|---|
| The positions | A centred `Wrap` (spacing 16): `SnakesTokenMark(mine: true)` and `readoutYou(square)`; `SnakesTokenMark(mine: false)` and `readoutPartner(name, square)`. 15 px `w700`, `GameTheme.onGround`. Each mark and its words are one node (`tokenYou` / `tokenPartner(name)` is the mark's label, read before its words). The squares are `snakesShownPositions(reading, shownThrough: _shown)`. |
| Line A — what happened. Room for two lines, kept whether or not it is filled. | The first that holds: `leaveFailed` → `GameFailureLine(GameStrings.notThrough)`; `leaving` → `GameWriteStatus(working: true, failed: false)`; the last roll failed → `GameFailureLine(rollFailed)` (cleared when the next roll is sent); the game cannot move → `GameFailureLine(notSetUp)`; a roll has begun to be shown → its `snakesMoveSentence`, 15 px, `GameTheme.onGround`, a live region; else `noRollsYet` in `GameTheme.mutedOnGround`. |
| Line B — whose roll. Room for two lines, kept. | Nothing while a move plays, a roll is in flight or awaited, a roll is not yet shown, `leaving`, the game cannot move, or the game is over. Else `yourRollExact(n)` when the die is the player's and `snakesExactNeeded` of their position is `n`; `yourRoll` when the die is the player's; `partnersRoll(name)`. 16 px `w800`, `GameTheme.onGround`, a live region. |
| The die row, 72 px high | The game cannot move: `GameSecondaryButton(endThisGame)`, calling `onLeave` unless `leaving`. Else a `SnakesDieTile` when the die is the player's by the read, or the move in play is the player's own, or the roll gate is busy or quiet. Else, while the game is active, a `GameWaitingMark`; when it is over, nothing. |

The die's look: `rolling` while the roll gate is busy and the roll it sent has not begun to be shown, or while the player's own move is in play and its die has not landed; `ready` when `snakesCanRoll(reading)`, nothing is playing, every roll in the read has been shown, the gate is open and not `leaving`; otherwise `resting`. Its face: the player's own newest roll in the read (the one in play once it has landed), 1 before any. The heights of lines A and B follow the text scale; the board gives up height first; the die does not scale.

**What the State keeps:** `_seen` (the newest round whose showing has begun), `_shown` (the newest round fully shown), the sentence's roll, a `SnakesMovePlayer`, one write gate, and `_awaitingData`. Everything else on screen is derived from `widget.reading` each build.

**A reading arrives** — the first, handled once after `initState` (in `didChangeDependencies`: the times need the context), and each one after in `didUpdateWidget`. Ask `snakesShowFor(reading, seenThrough: _seen, opening: <the first>, watchedThrough: watched.through(viewerId, sessionId))`:
- `play`, and a move is in play: nothing now. The question is asked again when that move ends.
- `play`: `_seen = round`, `_shown = round − 1`, the roll noted as watched, the sentence is this roll's, and `player.play(snakesPathOfTurn(turn, board), mine: <the viewer rolled it>, times: SnakesMoveTimes.of(context, lead: …), onDone: …)`. The lead is what is left of `SnakesTiming.tumbleMin` since the die was tapped on this screen for this round — `snakesClockProvider`'s time since the tap, clamped to 0…`tumbleMin` — and zero for any other move.
- `jump`: `_seen = _shown = round`, noted as watched, the sentence is this roll's.
- `nothing`: nothing — a re-read that brings no new roll changes no move, sound or sentence.

**A move ends** (played out, or finished by a tap): `_shown = _seen`; a burst on the ladder's top when it climbed (`SnakesColors.ladder`) or on 100 when it reached it (`SnakesColors.partner`); `GameEvent.turn` when the move was the partner's and the die is now the player's; then the question is asked again with the reading the screen then holds.

**The game is over** (`reading.session.status == 'completed'`) **and nothing is left to show:** `onEndingShown`, once — after `GameMotion.of(context, SnakesTiming.endBeat)` on a `Timer` when a move was just played to its end, after the first frame when the screen opened on it.

**A tap during a move.** While the partner's move is in play, one opaque `GestureDetector` over the block ends it: `player.finishNow()`. It cannot roll: the die takes a tap only when nothing is playing. While the player's own move is in play, a tap does nothing.

**The roll.** The die's `onTap`, when the gate is not quiet: `GameEvent.tap`; the tutorial is marked seen; the tap's clock starts; then

```dart
final ok = await _roll.run(() async {
  final outcome = await rollSnakesDie(container, sessionId, round: round);
  if (!mounted) return;
  _awaitingData = outcome == SnakesRollOutcome.rereading;
  _rolledOn = widget.reading;
});
if (ok) _roll.settle();
```

with `late final _roll = writeGate(rereading: () => _awaitingData)`, the container read before the first await, and `round` the read's `currentRound` at the tap. In `didUpdateWidget`, **before** `super.didUpdateWidget`: a reading that is not `_rolledOn` clears `_awaitingData` — the game is back with data. So a folded or already-known roll opens the gate in the same turn, whatever any read is doing, and an `existing` or refused one opens it when the game is next handed in with data; a marked re-read that fails is the gate's error screen above this one. A roll that failed says `rollFailed` in line A. `GameWriteDeclined` (the turn had passed) says nothing.

**The tutorial.** The `GameCoach` is handed no steps until the tutorial is due: the first build on which the die's look is `ready` while `gameCoachStoreProvider.seen('snakes_and_ladders')` is false. Then it is handed three steps — `coach[0]` at the die, `coach[1]` at the board, `coach[2]` at nothing — and its `replay` is raised. Tapping the die marks it seen and hands it no steps again.

**Removed at any moment:** `dispose` disposes the player and cancels the timer; the roll's reply still reaches the read through the container.

- [ ] **Step 1: Write the failing tests.** Through `pumpSnakesStep(step: (reading) => SnakesPlayScreen(…))`, the fake gateway, a `ControlledLive`, a recording feedback.

```dart
// snakes_play_test.dart
testWidgets('my roll: the board, where each token is, Your roll, and a live die', …);
testWidgets('their roll: named, no die to tap, the waiting mark', …);              // control: on my roll the die is found
testWidgets('before any roll: Nobody has rolled yet', …);
testWidgets('from 94 the line gives the exact number', …);                          // on 97: 'Exactly 3 reaches 100.'; on 93: plain Your roll
testWidgets('an unknown partner is your partner in every line', …);                 // Review Focus 11
testWidgets('a tap rolls: the die tumbles, lands on the server\'s number, the token walks, and the turn passes from the reply', …);
// reduceMotion false: fired tap, roll, steps; calls: [rollDie]; the getState count unchanged by the reply; then 'Ama's roll'
testWidgets('the die tumbles for 600 ms even when the reply is in at once', …);     // D26: no roll event before it; the clock is the provider's
testWidgets('two taps on the die roll once', …);
// Review Focus 15: the handler called twice; mutation: without the gate's quiet check, two rollDie calls
testWidgets('a roll that fails says so under the positions, re-reads nothing, and the die works again', …);   // rule 1
testWidgets('a roll in flight: the die takes no tap and shows it is working', …);   // rule 2; under reduce motion: the ring, 'Rolling'
testWidgets('a roll the server already had: quiet until the game is back with data, then the token walks', …);
// Review Focus 2, D9: failNext('rollDie', applied: true); the re-read held: the die rests; released: the walk, the sentence
testWidgets('…and that re-read failing is the error with Try again', …);            // rule 3, Review Focus 16
testWidgets('a roll refused because the game moved is read again, says nothing, and the die takes a tap when it is mine again', …);   // rule 4
testWidgets('the limiter\'s wait keeps the die rolling and is not a failure', …);
testWidgets('a folded roll never waits on a read: the die is live as soon as the partner has rolled', …);
// my roll folded; the partner rolls; the read that brings it lands and a second refresh right behind it FAILS (each
// event proven landed): 'Your roll', the die ready, and a tap sends rollDie.
// Mutation: rereading: () => snakesRereading(container, sessionId) -> the die rests and the tap sends nothing
testWidgets('my own roll\'s live event during my walk changes nothing', …);
// Review Focus 3: fire() mid-walk, the getState count moved: fired holds one roll; one sentence; the walk's token
// motion never goes back; the die does not become ready
testWidgets('my own roll\'s live event before my reply: the walk starts from the read, and the reply installs nothing', …);
// rollDie held; the fake has the roll; fire(); the walk begins; the reply released: no second walk, no second roll event
testWidgets('a re-read that brings no new roll restarts nothing', …);
testWidgets('the partner rolling while I watch: their token walks, the sentence says what they rolled, then Your roll and a live die', …);
// Review Focus 4: fired ends with turn
testWidgets('the partner rolling while my own walk plays: mine finishes, then theirs plays', …);
testWidgets('a third roll arriving during a replay: only the newest is played next, from where its token stood', …);
testWidgets('opened on my roll: the partner\'s last move is replayed once, from where their token was', …);    // D19: frame one shows movedFrom
testWidgets('opened again in the same app run: not replayed; the sentence still says it', …);
testWidgets('left mid-replay and opened again: not replayed', …);                   // D20
testWidgets('opened on their roll: my own last roll is not replayed, and its sentence stands', …);            // Review Focus 8
testWidgets('a second account on the same phone watches the first account\'s last move', …);                  // Review Focus 9
testWidgets('a tap ends a replay and does not roll; the next tap rolls', …);        // D10: calls has no rollDie after the first tap
testWidgets('a tap during my own walk does nothing', …);
testWidgets('under reduce motion a move is at its end at once and the sentence says what happened', …);       // D11, Review Focus 14
testWidgets('a move is announced once, the turn once, and the steps of a walk not at all', …);
// the live regions' labels over a partner's move: [the sentence, 'Your roll'], each once
testWidgets('the board\'s label changes when a token arrives, not when it sets off', …);
testWidgets('the winning roll: the walk reaches 100, the burst plays, and the ending is reported once after the beat', …);   // Review Focus 5
testWidgets('opened on a game already over with nothing to show: the ending is reported after the first frame', …);
testWidgets('the board does not close itself after a roll, and a stray tap closes nothing', …);               // D2: 10 s on; nothing popped
testWidgets('while leaving nothing takes a touch and a working sign shows; a leave that failed is said in the line', …);
testWidgets('a game that cannot move: the line says so, and End this game calls the router', …);              // Review Focus 12
testWidgets('removed mid-roll: nothing throws, and the reply still reaches the read', …);                     // Review Focus 17
testWidgets('removed mid-walk: nothing throws', …);
testWidgets('removed mid-replay, and during the ending\'s beat: nothing throws, and the ending is not reported', …);
testWidgets('the tutorial shows over the board the first time the die is mine, pointing at the die and the board', …);
testWidgets('on the partner\'s roll the tutorial waits', …);
testWidgets('tapping the die marks the tutorial seen', …);
testWidgets('the tutorial does not remount the board', …);                           // the board's State is the same object before and after
testWidgets('at 320 by 568 the board is whole and at least 280 wide, the die is on screen, and a failure line is too', …);   // Review Focus 10
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/snakes_and_ladders/snakes_play_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement** the play screen.
- [ ] **Step 4: Run** the file, then `flutter test test/features/games test/core/ui` — Expected: all pass. The report says, for the two-taps test and the folded-roll test, which line was removed and that the test then failed.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): the Snakes and Ladders board in play: a roll folded into the read, a move shown once on each phone, a replay a tap can end (platform phase 4b, task 6)"`

**Review this task for:**
- A walk that plays twice, restarts, or is cut short by a re-read; a die that re-arms before the read says so.
- The roll's gate waiting on a read after a folded or known roll, or opening before data after an `existing` or refused one.
- A `setState`, timer, ticker or `onEndingShown` after dispose (mid-roll, mid-walk, mid-replay, mid-beat).
- Anything decided from State where the read decides (positions, the turn, the die's face); a failure line that can sit below the fold.

---

### Task 7: The result

**Files:**
- Create: `S/presentation/screens/snakes_result_screen.dart`
- Test: `T/snakes_result_test.dart`

**Interfaces:**
- Consumes: `SnakesTileBoard`; `snakesHeadline`, `snakesMoveSentence`, `snakesNewestRoll`, `snakesPositions`, `SnakesStrings`; `createSnakesGame`, `snakesStartFailureText`; `GameCompleteScreen`, `GameWriteGates`, `GameFailureLine`; `pumpSnakesStep`.
- Produces:

```dart
class SnakesResultScreen extends ConsumerStatefulWidget {
  const SnakesResultScreen({super.key, required this.reading, this.partnerName});
  final SnakesReading reading;       // session not null, completed
  final String? partnerName;
}
```

`GameCompleteScreen(theme: snakesTheme, headline: snakesHeadline(…), word: SnakesStrings.resultWord, names: const [], summary: …, onPlayAgain: …, onBackToGames: …, busy: …)`. The summary, top to bottom: a `GameFailureLine` when Play again failed — **first, and brought into view when it appears** (`Scrollable.ensureVisible` after the frame the gate turns failed, as `W/presentation/screens/word_hunt_result_screen.dart` does); the newest roll's `snakesMoveSentence`; `rollsLine(n)` with `n` the newest roll's round; then a `SnakesTileBoard` of side `min(maxWidth, 280)` with the final positions, no `moving`, and `boardLabel` as its label. On a small phone the board is reached by scrolling; everything above it is in view.

On arrival, once (not on a rebuild): the headline is announced (`SemanticsService.announce`).

Play again, through a gate that never opens again once it worked (`rereading: () => true`): `createSnakesGame`, then, if still mounted, `context.pushReplacementNamed('snakesGame', pathParameters: {'relationshipId': …}, queryParameters: {'session': …})`. What the server returns is opened, whatever it is: a new invitation, or the game the partner has already started. A failure says `snakesStartFailureText(error)` and Play again works again. Back to games pops.

- [ ] **Step 1: Write the failing tests.**

```dart
testWidgets('the result: who reached 100, HOME in tiles, what the last roll did, the rolls, the final board', …);
testWidgets('each headline, with a named and an unknown partner', …);           // Review Focus 11
testWidgets('each partner is told the same thing but for the name, and nothing ranks', …);
// the two viewers of one game: 'won', 'lost', 'beat', 'first' findsNothing in either; control: each headline is found
testWidgets('the headline is announced once, on arrival', …);                   // a rebuild announces nothing more
testWidgets('the final board takes no touch and says where each token ended', …);
testWidgets('Play again creates a game and opens it in the result\'s place', …);       // createSession once; the route replaced
testWidgets('Play again that fails says so in view and works again', …);
// rule 1 at 320x568: scrolled to the board first; after the failure the line's rect is inside the visible rect;
// nothing is re-read; the next tap is sent
testWidgets('Play again at the hourly limit says so in the game\'s words', …);         // Review Focus 13
testWidgets('while Play again runs neither button takes a tap, and the button shows it is working', …);   // rule 2: held; busy
testWidgets('two taps on Play again create one game', …);                               // Review Focus 15
testWidgets('Play again that worked stays quiet through a redraw from above', …);
// rule 4, for a screen that leaves: mutation: rereading: () => false -> a second create after the redraw
testWidgets('removed while Play again runs: nothing throws and nothing is pushed', …);  // mutation: without the mounted check, a push
testWidgets('Play again when the partner has already started the next game opens that one', …);   // existing: the same session id opened
testWidgets('the result fits at 320 by 568: the headline, the tiles, the last roll and each button on screen', …);
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/snakes_and_ladders/snakes_result_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement** the screen.
- [ ] **Step 4: Run** the file, then `flutter test test/features/games test/core/ui` — Expected: all pass.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): the Snakes and Ladders result: who reached 100, said the same to each partner; Play again starts a game (platform phase 4b, task 7)"`

**Review this task for:**
- Any word that ranks, on the screen or announced.
- A failure line that can be off screen at 320×568 (scroll to the bottom first, then fail).
- The two guards that survive a careless edit: quiet for good after a create that worked; no push after the screen has gone.

---

### Task 8: The session router and its route

`SnakesGameScreen` becomes the router, and the old way goes in the same move: its private views, the old board and die, the notifier and their tests.

**Files:**
- Modify: `S/presentation/screens/snakes_game_screen.dart` (rewritten; the class and constructor kept), `S/presentation/state/snakes_provider.dart` (four members deleted)
- Delete: `S/presentation/widgets/snakes_board.dart`, `S/presentation/widgets/snakes_die.dart`; `test/features/games/snakes_test.dart`
- Test: `T/snakes_router_test.dart`; `T/snakes_kept_test.dart` (the old file's tests that stand unchanged, moved); `T/support/snakes_router_host.dart`

**Interfaces:**
- Consumes: every screen of Tasks 5–7; `GameSessionGate`; `GameLeaveGate`, `GameLeaveScope`, `closeRoutesAbove`, `leaveGameByItsRoute`; Task 1's providers and functions; `ControlledLive`.
- Produces:

```dart
// snakes_game_screen.dart
class SnakesGameScreen extends ConsumerStatefulWidget {
  const SnakesGameScreen({super.key, required this.relationshipId, this.sessionId});   // as today
}
/// Whether Leave game is offered on [step]: a game in play alone.
@visibleForTesting
bool snakesOffersLeave(SnakesStepKind step);
/// The screen for [drawn] of [reading]. Back to games on the router's own screens is [onBack].
@visibleForTesting
Widget snakesStepScreen(SnakesStepKind drawn, SnakesReading reading, {String? partnerName,
    required VoidCallback onBack, required VoidCallback onLeave, bool leaving = false,
    bool leaveFailed = false, VoidCallback? onEndingShown});
```

The router is `WordHuntGameScreen` (`W/presentation/screens/word_hunt_game_screen.dart`) with the names changed — read it first. What is the same: which game (with a `sessionId`, that one; with none, after the first frame, `gateway.getActiveSession(widget.relationshipId)`: an open game is shown; none, or the server's `FORBIDDEN`, replaces this route with `gameLanding` for `snakes_and_ladders`; any other failure is the status screen with Try again; **nothing is ever created from here**); signed out with no session and then signed in resolves; the gate with its loading, sign-in and error screens; the partner's name through `gate.watch`, never waited for; a key per step screen (`ValueKey('snakes-$drawn-$sessionId')`); no `ref.watch(` after `GameSessionGate(`; `didUpdateWidget` dropping everything kept for the last session when the session changes under the same element. What differs:

**The gate and the account.** In `build`, above the gate: `final account = ref.watch(snakesSignedInNowProvider)();`. `GameSessionGate(key: ValueKey('$sessionId:$account'), sessionId: sessionId, reads: [snakesReadingProvider(sessionId)], retryAlso: [snakesCoupleProvider, snakesPartnerNameProvider], signedIn: account != null, …)`. In the data callback a reading whose `viewerId` is not `account` is drawn as loading, and `snakesReadAgain` is asked after that frame: a reading made for another account is never drawn.

**The step drawn.** `final step = snakesStepFor(reading); final drawn = snakesStepToDraw(step, boardOpen: _boardOpen, endingShown: _endingShown);`. `_boardOpen` becomes true when `step` is `play`; the play screen's `onEndingShown` sets `_endingShown` (a guarded `setState`). Both reset with the session. The play screen is wrapped in `GameLeaveScope` only when `step` itself is `play` (never while it is shown for an ending).

**The router's own screens.** `notFound` — `Icons.search_off_rounded`, `notFoundTitle`; `endedUnplayed` — `Icons.hourglass_disabled_outlined`, `endedUnplayedTitle`, `endedUnplayedBody`; `ended` — `Icons.hourglass_disabled_outlined`, `endedTitle`, `endedBody` of `snakesPositions`; each with Back to games. Sign-in: `Icons.lock_outline_rounded`; the read's error: `Icons.cloud_off_rounded` with Try again, busy while it is read again.

**The app coming back to the front** (`AppLifecycleState.resumed`): `snakesReadAgain`, once.

**Leave game.** One function, called by the gear's row (through `GameLeaveScope`) and by the play screen's End this game. Held: a `GameLeaveGate`, `_leaving`, `_leaveFailed`.
1. The step, read from the provider as it is now, is not `play`: what is open over the game is closed and nothing is asked.
2. `_leaveFailed` is cleared: it is being asked again.
3. `GameLeaveGate.run(context, theme: snakesTheme, title: leaveTitle, message: leaveBody(name), stayLabel: keepPlaying, leaveLabel: endGame, end: …)`, from the router's own context.
4. Inside `end`: the step is read again. Not `play`, or the gate is no longer this router's: nothing is sent (a question answered after the game moved on ends nothing). Else `_leaving` is set and `snakesDeclineWhile(container, sessionId, status: 'active')` is awaited.
   - It answers null (the game is ended): the standing is dropped, then `leaveGameByItsRoute(context, reread: () => snakesWriteLanded(container, sessionId))` — back by the game's own route, or, with nowhere to go back to, the game is read again and shows that it ended.
   - It answers a reading (the game had finished or ended under the question; nothing was sent): `_leaving` is cleared and `snakesWriteLanded(container, sessionId, reply: reading)` — the last move, then the result, or the ended screen.
5. `GameLeaveResult.failed`: `_leaving` cleared, `_leaveFailed` set; nothing is invalidated. `GameLeaveResult.stayed`: nothing changes — **`_leaving` is never cleared on it** (it also means "an end is already running"). `GameLeaveResult.left` after a stale answer: a new `GameLeaveGate`, so the question can be asked again.

The header's back arrow only leaves the screen: the game goes on.

**The old tests, each with its successor.** Delete `snakes_test.dart` only once every line below is green. "Moved" means moved word for word into `T/snakes_kept_test.dart`, with only an import path changed.

| Old test (`snakes_test.dart`) | Lives on as |
|---|---|
| board geometry: adjacent cells; oriented like the physical one; feature motion follows the drawn ladder and snake; an off-board token | Moved (the import is `snakes_geometry.dart`) |
| the die belongs to the server: the client cannot send a face value | Moved |
| movement model: a bounce and a snake are told apart; an unknown movement degrades | Moved |
| lifecycle: the invitation identifies its initiator | Task 1 "who sent the invitation is decided by the account the read was made for" |
| lifecycle: successful creates never reuse the key; a failed create keeps its key | Task 1 "creating holds its key across a failure and drops it on success" |
| lifecycle: a late load from another session cannot replace this game | Task 1 "a read in flight when a reply is handed cannot replace it…"; this task "another session under the same element shows that session and keeps nothing of the last" |
| lifecycle: an initial load failure offers a retry | this task "a game that cannot be read says so, and Try again reads" |
| lifecycle: tapping your own invitation shows the board, no die | Task 5 "my invitation: waiting for them, and Cancel invitation alone" (the invitation shows no board: decision 29) |
| lifecycle: the invitee is offered the game over the board | Task 5 "their invitation: who started it, Join the game and Not now" |
| lifecycle: joining puts the die in the invitee's hand | this task, the flow test |
| lifecycle: the die is hidden while it is the partner's turn | Task 6 "their roll: named, no die to tap, the waiting mark" |
| lifecycle: a rematch does not inherit the last game's hand-off; opening a board that is already theirs does not leave | Task 6 "the board does not close itself after a roll, and a stray tap closes nothing"; Task 7 "Play again creates a game and opens it in the result's place" |
| lifecycle: arriving without a session starts one | **Reversed by decision 6.** Task 4 "Play creates a game and opens it, with no question asked"; this task "with no session and nothing open: the landing page takes its place, and nothing is created" |
| lifecycle: arriving without a session resumes the game in progress | this task "with no session: the open game is resumed, and nothing is created" |
| board parsing: string keys; a malformed board | Moved |
| errors: a refusal carries the server message; a message-less refusal reads as English | Moved (the model is unchanged); this task "no server sentence, code or id is shown" |
| die widget: inert when it is not your turn; a roll in flight cannot be tapped again | Task 3 "resting: … takes no tap", "rolling: the face changes and it takes no tap"; Task 6 "two taps on the die roll once" |
| die widget: reduce motion shows a face rather than a tumble | Task 3 "under reduce motion a rolling die is still, shows a ring, and says Rolling" (a ring: the face is not known while it rolls) |
| sound: every sound this game plays has a file | Moved; Task 3 "a roll, a step, a climb and a slide each have their own sound" |
| wiring: the game is reachable from the chat (and no lobby); the display name | Moved |
| review fixes: a bounce that hits a snake records both | Moved |
| review fixes: the walk reads didBounce, not movement (a scan of the old screen's source) | Task 3 "a bounce that lands on a snake walks to 100 and back, then slides" (by behaviour) |
| review fixes: off-board tokens inside the board's bounds | Moved |
| review fixes: a phone-width board drops most numerals | Task 2 "under 400 wide only 1, the tens and the ends of ladders and snakes are numbered" (it now counts them) |
| review fixes: the board describes itself to a screen reader | Task 2 "the board is one node that says what its label says…"; Task 6 "the board's label changes when a token arrives…" |
| review fixes: the game screen subscribes to live updates, and does not pop itself (a scan for `gameSessionLiveProvider` and against `_leaving`) | this task "the partner rolling while my board is open…" (by behaviour, through `ControlledLive`); Task 6 "the board does not close itself…". The scan goes: the router reads through the gate, and holds a field named `_leaving`. |

- [ ] **Step 1: Write the failing tests.** Through the real `SnakesGameScreen` on a router host (`pumpSnakesRouter`, as `pumpWordHuntRouter`: the app's own route shape, a stand-in `gameLanding`, a page under the game), with the fake gateway and a `ControlledLive`.

```dart
// snakes_router_test.dart
test('every step has a screen, and only a game in play offers Leave game', …);     // SnakesStepKind.values, asserted non-empty
testWidgets('a game played through: invitation, Join, the invitee\'s die, a roll each, the walk to 100, the result', …);
// each write's re-read held in turn on a Completer made here: the controls are quiet meanwhile
testWidgets('opened a second time in the same app run, it shows the game as it is now', …);
// Review Focus 1: one container; my invitation; back; the partner joins and rolls; open again -> loading, then the board
testWidgets('the partner joining while my invitation is open shows the board, their roll', …);       // fire(); first the call count moved
testWidgets('the partner saying Not now while my invitation is open: it ended before it was played', …);   // D1: "'s roll" findsNothing
testWidgets('the inviter cancelling while their invitation is open: the same', …);
testWidgets('the partner rolling while my board is open moves their token, then gives me the die', …);     // Review Focus 4
testWidgets('my own roll\'s live event during my walk: one walk, and the die is not re-armed', …);          // Review Focus 3
testWidgets('the winning roll on my phone: the walk to 100, then the result', …);                          // Review Focus 5
testWidgets('the winning roll on the partner\'s phone, from a live event: the walk to 100, then the result', …);
testWidgets('a tap ends the last replay; the result still follows', …);
testWidgets('a finished game opened later goes straight to the result', …);
// no move is played (the feedback holds no roll); control: under an open board it does
testWidgets('the partner ending the game while my board is open: this game ended before anyone reached 100', …);   // Review Focus 6, D1
testWidgets('the partner ending the game while my roll is in flight: the ended screen, and no failure line', …);
testWidgets('a game that lapsed, opened from a card: it looks live until the roll, which shows that it ended', …);  // D18
testWidgets('a live refresh that fails keeps the board', …);
testWidgets('a roll that landed whose re-read fails is the error, and Try again shows the game', …);       // Review Focus 16
testWidgets('closed mid-walk and reopened: the token at its end, the sentence, and no second walk', …);    // Review Focus 8
testWidgets('the app coming back to the front reads the game again', …);
testWidgets('a game with no board says so after the first roll; End this game asks, and ends it', …);      // Review Focus 12
testWidgets('a game that cannot be found says so', …);
testWidgets('a game that cannot be read says so, and Try again reads', …);
testWidgets('signed out: the sign-in screen, and nothing is read', …);
testWidgets('the invitee signed in second on the same phone sees Join, then their own token', …);          // Review Focus 9, D6
testWidgets('a reading made for another account is never drawn', …);
testWidgets('Leave game asks first, in a dialog readable in a light app, and names the partner', …);       // Review Focus 18
testWidgets('Keep playing changes nothing', …);
testWidgets('End game reads, ends the game and goes back by the game\'s own route', …);                    // calls: getState, then declineSession
testWidgets('End game with nowhere to go back to shows that the game ended', …);
testWidgets('End game that fails says so on the board, re-reads nothing, and can be asked again', …);      // rule 1
testWidgets('while it is sent the board takes no touch and a working sign shows', …);                      // rule 2: the decline held
testWidgets('two confirms end once', …);                    // the function called twice; mutation: without the leave gate, two
testWidgets('a second Leave game while one is being sent does not give the board back', …);
// the decline held; Leave game again from the gear: still leaving. Mutation: clearing _leaving on stayed -> the die is ready
testWidgets('End game answered after the game finished under the question ends nothing: the last move, then the result', …);
// calls has no declineSession; control: answered on a game still in play, it has
testWidgets('End game whose check read fails is said on the board, and nothing was ended', …);
testWidgets('Leave game from the gear asks the same question, with the sheet closed first', …);
testWidgets('Leave game tapped after the game ended under the sheet closes the sheet and asks nothing', …);
testWidgets('Leave game is offered on the partner\'s roll too, and not on the result or the ended screens', …);
testWidgets('the header\'s back leaves the screen and ends nothing', …);
testWidgets('with no session: the open game is resumed, and nothing is created', …);
testWidgets('with no session and nothing open: the landing page takes its place, and nothing is created', …);
// calls has no createSession; the control: getActiveSession was asked
testWidgets('with no session and a read that fails: Try again', …);
testWidgets('signed out with no session, then signed in: the open game is looked for', …);
testWidgets('another session under the same element shows that session and keeps nothing of the last', …);
test('no account id is kept, and no server sentence, code or id is shown', …);
// source scans over lib/features/games/snakes_and_ladders: no 'snakesCurrentUserIdProvider', 'gamePartnerNameProvider',
// 'partnerNameOr', 'RoundHandoff', 'SnakesPalette', "'Partner'", 'Back to chat', 'soundServiceProvider', 'hapticsProvider',
// 'HapticFeedback', 'DateTime.now'; 'currentUser' only in snakes_calls.dart and the service; '.message' read from no
// SnakesApiError under domain/ or presentation/. Each scan first asserts its file list is non-empty.
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/snakes_and_ladders/snakes_router_test.dart` — Expected: failures on the old screen's sentences and reads.
- [ ] **Step 3: Rewrite the screen** as the router; delete the four members of `snakes_provider.dart`, the old board and the old die.
- [ ] **Step 4: Move the kept tests, then delete `snakes_test.dart`,** checking each line of the table against a green test first. The report gives the table with each successor's file and line.
- [ ] **Step 5: Run** `flutter test test/features/games/snakes_and_ladders` then `flutter test test/features/games test/core/ui` — Expected: all pass. `flutter test test/architecture` — Expected: pass (the route's source is unchanged). `grep -rn "snakesProvider\|SnakesNotifier\|SnakesUiState\|SnakesBoardView\|SnakesPalette\|snakesCurrentUserIdProvider\|RoundHandoff" lib/features/games/snakes_and_ladders test/features/games/snakes_and_ladders` — Expected: no output but the source scan's own strings. `git diff --stat 0647b2cf -- lib/app` — Expected: no output.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): Snakes and Ladders' session router: read again when opened, an ended game said as one, Leave game ends it for the couple; the old screen, board, die and notifier go (platform phase 4b, task 8)"`

**Review this task for:**
- The result drawn before the last move was shown under an open board — or never drawn (the play screen gone before it reported).
- `_leaving` cleared on `stayed`; a leave sent without its step re-check or its check read; a leave with no working sign.
- A reading for another account drawn; State of one session surviving into another.
- A deleted test whose successor does not fail when the behaviour breaks.

---

### Task 9: The way in from chat

**Files:**
- Modify: `lib/features/chat/presentation/screens/chat_screen.dart` (the `ChatGameDestination.snakesAndLadders` case of `openGameRoute` only); `lib/features/games/presentation/widgets/game_message_bubble.dart`
- Test: `test/features/games/platform/chat_entry_test.dart` (add); `test/features/games/game_card_opens_test.dart`, `test/features/games/game_card_label_test.dart` (add; one loop re-pointed); `test/features/games/thirty_six_cancel_invite_test.dart` (one pinned source line re-pointed)

**Interfaces:**
- Consumes: routes `snakesGame` and `gameLanding`; `SnakesStrings.headlineMine`, `headlineTheirs`.
- Produces:

```dart
// chat_screen.dart
case ChatGameDestination.snakesAndLadders:
  if (sessionId != null) {
    await context.pushNamed(
      'snakesGame',
      pathParameters: {'relationshipId': relationshipId},
      queryParameters: {'session': sessionId},
    );
  } else {
    await context.pushNamed(
      'gameLanding',
      pathParameters: {'gameType': 'snakes_and_ladders'},
    );
  }

// game_message_bubble.dart
/// The games whose finished and ended cards open: each has a router that
/// draws its result, or says how the game ended.
const Set<String> _cardsOpenWhenOver = {'word_hunt', 'snakes_and_ladders'};

bool gameCardOpens({required String gameType, required String? status}) {
  if (status == null) return false;
  if (status == 'abandoned') return _cardsOpenWhenOver.contains(gameType);
  if (status == 'completed') return _cardsOpenWhenOver.contains(gameType);
  return true;
}

// in gameCardLabel, case 'completed', after the null-winner line:
if (state.gameType == 'snakes_and_ladders') {
  return winner == viewerId
      ? SnakesStrings.headlineMine
      : SnakesStrings.headlineTheirs(partnerName == 'your partner' ? null : partnerName);
}
```

The four comment lines above the old `pushNamed('snakesGame'` go with it. Match the Word Hunt case for shape; change nothing else in `chat_screen.dart` and do not format it. In the bubble: the function, the set, the three lines in `gameCardLabel`, the function's doc comment (it names both games now) and one import; nothing else — the file is busy on `main`. Paint Ball's card still says "You won!" / "You lost": not this phase's.

- [ ] **Step 1: Record the before.** `flutter test test/features/chat test/architecture test/accessibility --reporter failures-only` — Expected: `+1849 -3` (the three healing-journal pictures).
- [ ] **Step 2: Write the failing tests.**

```dart
// chat_entry_test.dart, as it tests Word Hunt
testWidgets('a Snakes and Ladders card opens that game, not a landing page', …);     // opened:snakesGame with the relationship and ?session=
testWidgets('Snakes and Ladders with no session opens its landing page', …);         // opened:gameLanding:snakes_and_ladders

// game_card_opens_test.dart
test('which cards take a tap', …);
// re-pointed: completed and abandoned are true for word_hunt and snakes_and_ladders, false for every other type in the
// catalogue (asserted non-empty, and to hold both); invited and active true for all; a null status false
testWidgets('a finished Snakes and Ladders card opens its result, without accepting anything', …);   // onTap('snakes_and_ladders', id, false)
testWidgets('an ended Snakes and Ladders card opens, without accepting anything', …);                // decision 14
// the existing 'a finished This or That card still takes no tap' and 'an ended This or That card takes no tap' are the controls

// game_card_label_test.dart
test('a finished Snakes and Ladders card says who reached 100, and never won or lost', …);
// the winner: 'You reached 100'; the other, named: 'Ama reached 100'; unnamed: 'Your partner reached 100'
test('another game with a winner still reads as it did', …);                         // paint_ball: 'You won!' / 'You lost'

// thirty_six_cancel_invite_test.dart -- 'an abandoned game card is inert and labelled'
// the pinned line becomes "if (status == 'abandoned') return _cardsOpenWhenOver.contains(gameType);" and the set's
// source line is asserted to hold neither '36_questions' nor 'this_or_that'. It keeps what it names: a cancelled
// 36 Questions invitation does not stay openable from chat.
```

- [ ] **Step 3: Run and watch them fail.** `flutter test test/features/games/platform/chat_entry_test.dart test/features/games/game_card_opens_test.dart test/features/games/game_card_label_test.dart` — Expected: the no-session test fails on `opened:snakesGame`; the card tests fail on `false` and on "You won!".
- [ ] **Step 4: Make the edits.**
- [ ] **Step 5: Run** the command from Step 1 and `flutter test test/features/games` — Expected: the same three failures and no other; all Games tests pass. If `games_untouched_test.dart` fails on the chat case, change the one line it pins and say so. `git diff --stat 0647b2cf -- lib/features/chat` — Expected: one file, a handful of lines.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): a Snakes and Ladders chat card opens its game; a finished one says who reached 100 and opens the result (platform phase 4b, task 9)"`

**Review this task for:**
- Any other game's card changed: what opens, what it says.
- A line of `chat_screen.dart` or the bubble touched beyond those named, or reflowed by a formatter.

---

### Task 10: The fit, the pictures and the count

Test-only, and the phase's last task.

**Files:**
- Create: `T/snakes_fit_test.dart`, `T/snakes_golden_test.dart`, `T/support/shell_screens.dart`

- [ ] **Step 1: The list of screens, derived.** `snakesPlayScreens()` in the support file, each a `GameShellScreen` through the real router, and a test that it covers: every value of `SnakesStepKind` (iterate the enum; a step with no screen fails); the gate's loading, sign-in and error; each invitation with a failure line and with its working ring; the play screen on my roll, on their roll, before any roll, from 94, mid-walk, mid-slide, during a replay, with a failed roll, with a game that cannot move, while leaving and with a failed leave, and with the tutorial showing; the result for each headline and with a failed Play again; the two ended screens; the End this game dialog; the Past games sheet with rows, empty and failed; the landing page in each of its states.
- [ ] **Step 2: Fit.** For the two invitations (with a failure), the play screen (my roll with the exact-number line; with a failed roll; with the tutorial showing), the result and the two ended screens, with `expectFits` under both themes in `fitThemes` (the map asserted non-empty): at 320×568 and at 360×640, the partner name "Bartholomew-James", text 1.0, and 1.3 as a margin (a case that breaks only at 1.3 is skipped with what breaks in its name — expected: at 320×568 and 1.3 the board falls under 280). On the play screen: the board is whole, square and at least 280 wide at 320×568 and text 1.0; the positions, both lines and the die are on screen below it; with the longest sentence ("Bartholomew-James rolled 6, turned back from 100 and slid down to 75.") nothing overflows and the board does not change size when it appears. The board's numerals and the die do not scale with text.
- [ ] **Step 3: Readability, on every screen of Step 1,** under `ThemeData.light()` and `AppTheme.lightTheme`: `inkWhereItSits(tester, theme: snakesTheme)` is non-empty and nothing is below its bar — the header on the blue, both lines and the positions among them. A `GamePrimaryButton` that takes no tap is held to 3:1 by the widget, not by matching its words. The End this game dialog and the Past games sheet pass `expectDialogReadable`.
- [ ] **Step 4: The unknown partner.** Every screen of Step 1 that names the partner, pumped with no name: "your partner" or "Your partner" is found, and `find.textContaining('Partner ')` with a capital after a space, "both" and "null" are not. The control: with "Ama", "Ama" is found.
- [ ] **Step 5: Reduce motion.** Every screen of Step 1, pumped with reduce motion on: `tester.binding.hasScheduledFrame` is false after one pump, and on the play screen after a roll and after a partner's roll the sentence is found.
- [ ] **Step 6: Pictures.** Phone-pinned, one each: both invitations; the play screen on my roll, on their roll, mid-walk, with a failed roll, and with the tutorial; the result (mine; the partner's); the ended screen; the landing page (Play; Your turn with its caption; Play again with its rows); the Past games sheet (dates built from local noon). Under the app's own light theme: the play screen and the result (`*.app_light.phone.png`). The play screen also at 320×568, at 430 wide and in a tablet width. Regenerate and **open every one**. Write down, plainly, what falls short; fix what is a defect, with a test; list what is a matter of art.
- [ ] **Step 7: Whole-suite check,** one command at a time.
  - `flutter test test/features/games test/core/ui` — Expected: all pass; record the count against 3108.
  - `flutter test test/features/chat test/architecture test/accessibility` — Expected: the three known failures only.
  - `flutter analyze lib/features/games test/features/games` — Expected: `24 issues found.` or fewer.
  - `git diff --stat 0647b2cf -- . ':!lib/features/games' ':!test/features/games' ':!docs' ':!.superpowers'` — Expected: `lib/features/chat/presentation/screens/chat_screen.dart` only (and `test/architecture/games_untouched_test.dart` if Task 9 needed it).
  - `git diff --stat 0647b2cf -- lib/features/games/this_or_that lib/features/games/truth_or_dare lib/features/games/thirty_six_questions lib/features/games/word_hunt lib/features/games/paint_ball lib/features/games/presentation/widgets/round_handoff.dart supabase` — Expected: no output.
  - `git diff --stat 0647b2cf -- lib/features/games/platform` — Expected: `feel/game_feedback.dart` and `games_catalogue.dart` only.
  - `grep -rnE "[0-9)]\.(w|h|r|sp)\b" lib/features/games/snakes_and_ladders; grep -rnE "MaskFilter|saveLayer|BackdropFilter|ImageFilter|Opacity\(|HapticFeedback" lib/features/games/snakes_and_ladders` — Expected: no output.
  - `grep -rnE "'Partner'|both of you|you both|You both|Back to chat|withOpacity\(|Colors\.(red|green)|Spacing\.|error\.message|DateTime\.now" lib/features/games/snakes_and_ladders` — Expected: no output.
- [ ] **Step 8: Report** the matters of art, what a device must settle, and this plan's "For the owner" and "Before this reaches users". The controller writes the phase notes.
- [ ] **Step 9: Commit.** `git commit -m "test(games): Snakes and Ladders pictures and fit; phase 4b complete (platform phase 4b, task 10)"`

**Review this task for:**
- A screen of Step 1 that is listed and never pumped, or a loop over an empty list.
- A picture committed unopened; a fit case skipped at 1.0.

---

## For the owner

**To decide** (each stands as written until reversed): decisions 1–13 as taken; and of this plan's own, the ones a player would notice — 14 (an ended card opens), 23 (no pause after a move: the die is live as soon as the partner's token stops), 24 (only the partner's move can be cut short), 25 (the last move, a 900 ms beat, then the result — and a finished game opened later goes straight to the result), 26 (the die is the player's own: it rests while a move plays and gives way to the waiting mark on the partner's roll), 27 (a disc and a diamond), 28 (which squares are numbered), 29 (no board on the invitation), 30 (Past games as a sheet, by date only), 31 (How to play opens the rules, not the tutorial), 32 (a vibration per step), 34 (the result's one shared line). Every sentence in "The words".

**To look at on a phone:**
- The board at the narrowest phone: tiles of about 25 px, nineteen ladders and snakes, 8.5 px numerals. Task 2's pictures are the first look; its top-row picture shows a ladder and a snake across the blue (the plate is the fallback).
- Whether the disc and the diamond, and a ladder and a snake, can be told apart at arm's length and in greyscale.
- The walk: 90 ms a square, a vibration per square, the die's 600 ms; the slide down a snake; the burst (green at a ladder's top, blue on 100) over white tiles.
- The partner's move arriving while the phone is in hand, and tapping to end it.
- The die resting dark while a move plays, and the waiting mark in its place on the partner's roll.
- The ending: the walk to 100, the beat, then "You reached 100" with `HOME` in tiles — and what the other phone shows.
- "Leave game" in the settings menu against "End this game?" in the question.
- "Back to games" returns to the chat when the game was opened from a chat card. The completion sound plays each time a result is opened, old ones included.
- Fonts: the fit is proven in Roboto; an iPhone's system font is a little wider.

**Known limits this plan leaves** (none needs a decision before the build):
- The partner who is elsewhere is not told that it is their roll, or that the game is over: phase 5's push. Until then: the chat card (it moves to the bottom of the chat on every roll), the hub's In play row, the landing page.
- A Cancel invitation or Not now sent in the same instant as the partner's Join can still end the game they have just joined: only the server can close it (phase 5). The app no longer sends one from a stale screen.
- A game with no board can still exist on the server (the app cannot make one today); the app says so only after the first roll, and Leave game ends it. A couple can start five games an hour, counting every game. Both are phase 5's migration.
- After a game that was left or lapsed, the landing page shows Play and keeps no row for it: the chat card is the way back to where it stopped. An ended card says only "Ended".
- Each roll costs each phone up to four reads (one per row the server changes). The first opening of a session costs two (every game).
- A create whose reply was lost keeps its key for the app run; if that game is then played out through chat, the next Play can open the finished game once.
- Opened with nothing behind it (a deep link or a push, neither of which exists yet), Back to games and the header arrow do nothing, as in the other four games: phase 5's one fallback.
- The hub's own account id is still remembered for the app run (`games_hub_providers.dart:13`): after switching accounts on the test device, restart before judging the hub. Snakes and Ladders itself needs no restart.
- The old picker sheet (reached only from Paint Ball's exit) still lists the game; `round_handoff.dart` and its test have no user left; `SnakesSession.copyWith` and `lastTurn` have no reader; the comment above the `snakesGame` route in `app_router.dart` still says the screen "finds or starts the game" (the file is pinned); `SNAKES_AND_LADDERS_SPEC.md` describes the old screen. All phase 5's.

## Before this reaches users

- **Nothing to deploy for this phase:** no migration, no function. Truth or Dare's `20261201100000` and 36 Questions' `20261201100010` are still undeployed and go before, or with, the app, as their phase notes say.
- Whether `expire-snakes-sessions` is scheduled on the hosted project cannot be known from the repository. The app does not depend on it (every create, open-game read, accept and roll sweeps), only for clearing games nobody opens.
- No feature flag guards Games (owner decision, 2026-11-23).
- With this phase all five launch games are on the shell. Phase 5 is next: the push when it becomes your move (and at a game's end), the sound and haptic pass, every other game to coming soon, the old sheet deleted, and the server items this plan and Word Hunt's left — the decline that refuses an accepted game, the generic invite, the hourly limit.


---

## Phase notes (written 2026-11-29, after the final review)

### Where the work stands

- All 10 tasks are built, reviewed and committed on `feat/games-advance`, from `2878e795` to `452e9808` (23 commits after the plan). Nothing was pushed, merged or deployed.
- Tests at `452e9808`: Games and core UI 3971 passing, 14 skipped on purpose (4 are the earlier games' 1.3× text margin cases; 10 are this game's board-at-least-280 bar at 320×568 and 1.3× text). The phase began at 3108. Chat, architecture and accessibility 1849 passing and 3 failing; the 3 are the healing journal's large-text pictures, which fail the same way before this work. The analyzer reports 23 issues under Games and its tests (24 when the phase began; one went with the old screen).
- Outside Games two files changed: one case of `openGameRoute` in `chat_screen.dart`, and two assertions of `test/features/chat/game_card_viewer_test.dart` (its fixture is a finished Snakes and Ladders card, which now says who reached 100). `app_router.dart` is unchanged; the existing `snakesGame` route is now the session route. This or That, Truth or Dare, 36 Questions, Word Hunt and Paint Ball have no diff. The platform changed in two files: four new events in `feel/game_feedback.dart` (roll, step, climb, slide) and the catalogue entry.
- **No server change.** No migration, no function.
- The work ran one task at a time. Planning was done with Fable; every builder and every reviewer ran on Opus 5.5 (owner, 2026-11-28). The whole-phase review found no Critical defect; its two Important findings and the small ones ruled in were fixed in one wave of two commits and re-reviewed; one ordering that wave missed was fixed in a one-line follow-up.

### What changed for a player

1. Snakes and Ladders has a landing page: Play (or Join, Your turn, Waiting for {name}, Play again), with where each token is; See the last game; Past games. The tagline is "No questions, just a die".
2. Every screen is on the games shell, in blue: the invitation, the board in play, the result, and three plain screens for a game that cannot be found, one that ended before it was played, and one that ended before anyone reached 100.
3. The board is white tiles with green ladders and red snakes on one canvas. You are a yellow disc, your partner a blue diamond. The numbers that matter (1, the tens, and each end of a ladder or snake) are drawn last, each on a small white label, so a ladder never cuts a number in two. Two tokens on one square sit side by side.
4. **The board stays open.** It no longer closes itself after a roll. A roll is: tap the die, it tumbles for at least 600 ms, lands on the server's number, the token walks square by square (a vibration and a tick per square), then climbs a ladder or slides down a snake.
5. The partner's move plays on your phone when it arrives, and once more when you open the game after they rolled. A tap ends it. Your own last roll is never replayed.
6. Under the positions, one line says what the last roll did ("Ama rolled 5 and moved to 5.") — once the die has landed, not before — and one says whose roll it is. From 94 on it gives the exact number needed.
7. A roll whose reply was lost is looked up, never rolled twice. A roll that failed says so under the positions and the die works again. Two quick taps roll once.
8. The game ends on the walk to 100, a short beat, then a shared result: "You reached 100" or "{Name} reached 100" — the same to each partner but for the name, with no won or lost — HOME in tiles, what the last roll did, how many rolls the game took, and the final board. A finished game opened later goes straight to the result.
9. Play again starts a new game in the result's place. If your partner already started the next one, it opens that.
10. **Leave game ends the game for the couple,** asks first, and is offered only while the game is in play. It is not sent if the game finished while the question was open.
11. **Cancel invitation and Not now are sent only for a game still waiting.** A stale invitation screen can no longer end a game the partner has just joined and rolled in; it shows the game as it is.
12. Opening the game reads it again. A game reopened in the same app run shows where it stands now.
13. A second account on the same phone sees its own token, its own side of an invitation and the partner's last move, with no restart.
14. A chat card opens its game. A finished card says who reached 100 and opens the result. An ended card opens too, and says how far the game got.
15. With a screen reader: the board is one item that says where each token is; each move is said once; the result is read once, after the partner's name has loaded. With reduce motion on, a move is at its end at once and the sentence says what happened.
16. The old Snakes and Ladders screen, board, die and state holder are deleted. Of the old file's 36 tests, 16 were moved word for word and 20 have a named successor; the reviewer broke the behaviour behind five of the replaced ones and each successor failed.

### Before this reaches users

- **Nothing to deploy for this phase.** Truth or Dare's `20261201100000` and 36 Questions' `20261201100010` are still undeployed and go before, or with, the app.
- Whether `expire-snakes-sessions` is scheduled on the hosted project cannot be known from the repository. The app does not depend on it (every create, open-game read, accept and roll sweeps), only for clearing games nobody opens.
- On the test device, the Games hub still remembers the first account after a switch (`games_hub_providers.dart:13`): restart before judging the hub. Snakes and Ladders itself needs no restart.
- No feature flag guards Games (owner decision, 2026-11-23).

### To look at on a phone

- **The board at the narrowest phone.** It is busy: the server's one layout has 9 ladders and 10 snakes, on tiles of about 25 px. Strokes and tokens cover parts of some numbers (the token on 100 in the result).
- The header title wraps onto two lines at 320 wide ("Snakes and / Ladders"). It reads cleanly and the board keeps its size; an iPhone's wider system font may wrap it on larger phones too. The header is the shell's.
- A band of empty blue above the board: about 100 px on a 375-wide phone, more on larger ones and on a tablet.
- A long partner name on the narrowest phone is cut with an ellipsis in the positions row ("Bartholomew-J…: start"); the square is always shown.
- While your own token walks, the positions row still says where it started until it arrives, while the line under it already says where the roll ends.
- The walk: 90 ms a square with a vibration per square; the die's 600 ms; the slide down a snake; the burst (green at a ladder's top, blue on 100).
- The roll-failed line is bold, nearly edge to edge, and reads louder than the lines around it.
- The tutorial's pointing hand is about 6 px below the screen at 320×568 (the shell's tutorial; the same in Word Hunt).
- Coming back from the background mid-move, several step sounds and vibrations can fire at once. The your-turn sound plays after the replay when the game is opened.
- "Leave game" in the settings menu against "End this game?" in the question.
- At 1.3× text on the narrowest phone the board would be about 205 px wide with numbers about 6 px tall. Games screens are held at 1.0× text today, so this matters only if that changes.
- Fonts: the fit is proven in Roboto. An iPhone's system font is a little wider.

### Known limits, recorded for the owner

- **A Cancel invitation or Not now sent in the same instant as the partner's Join** can still end the game they have just joined: only the server can close that (phase 5). The app no longer sends one from a stale screen, and awaits nothing between its check and the write.
- The partner who is elsewhere is not told it is their roll, or that the game is over: phase 5's push. Until then: the chat card, the hub's In play row, the landing page.
- **Opened with nothing behind it** (a deep link or a push, neither of which exists yet), "Back to games" and the header arrow do nothing, as in the other four games. Phase 5 gives the shell one fallback.
- A game with no board can still exist on the server (the app cannot make one today); the app says so only after the first roll, and End this game ends it. A couple can start five games an hour, counting every game. Both are phase 5's migration.
- After a game that was left or lapsed, the landing page shows Play and keeps no row for it: the chat card is the way back to where it stopped.
- A create whose reply was lost keeps its key for the app run; if that game is then played out through chat, the next Play can open the finished game once.
- Each roll costs each phone up to four reads (one per row the server changes). The first opening of a session costs two (every game). A reading made for another account costs one extra read.
- Left in place for phase 5's removals: `SnakesSession.isInitiator`, `copyWith` and `lastTurn` have no reader; the old picker sheet (reached only from Paint Ball's exit) still lists the game; two stale comments in `app_router.dart` (the route "finds or starts the game"; the picker opens `snakesGame` with no session); `SNAKES_AND_LADDERS_SPEC.md` describes the old screen.
- **`round_handoff.dart` is still used.** This plan's "For the owner" says it has no user left: that is wrong. Snakes and Ladders no longer uses it, but Paint Ball's battle screen does (`paint_ball_battle_screen.dart:11`, `:453`). Phase 5 must not delete it with the old sheet.
- If the game finishes or is ended by the partner while "End this game?" is open, the question stays over the last move and the result until it is answered. Either answer then ends nothing.
- If the partner's winning roll lands between Leave game's check and its write, the server would mark a finished game as ended: the server's decline takes a game in any state (phase 5's migration closes it; the app sends nothing between the check and the write).
- The landing page's caption gives the start square as a number ("YOU 0 · AMA 6") while the board's positions row says "start".
- With a screen reader the partner's name is said twice in the positions row ("Ama's token, Ama: 5").
- A partner's display name is read once per app run: a rename shows after a restart.
- Word Hunt's Past games sheet can leave "PM" alone on a line (fixed here for Snakes and Ladders only; Word Hunt's file was not this phase's).

### Before the platform's last phase

Lessons this phase paid for, on top of the earlier phases':

- **A screen that takes "a new object" as news makes its host part of its contract.** The play screen opens its roll gate when it is handed a new reading object; a router that built a copy per build would have re-armed the die early, and no test said so until the review wrote one. When a child reads meaning into identity, pin it from the host's side.
- **A plan's named mutation is a claim to check, not a fact.** The plan said which change would fail the folded-roll test; it did not, because the reply is installed before the gate settles. The builder kept the test and added the one that does fail.
- **An ellipsis cuts the end of a text, and the end may be the point.** The first one-line fix cut the square a token is on and kept the name. Split the text so only what can give way does.
- **Say a thing when it is true on screen, not when it is known.** The sentence naming a roll appeared while the die was still tumbling.
- **A check that settles before it looks cannot see a short animation.** The per-screen reduce-motion check passed with reduce motion ignored. Measure the settle.
- **A line no test can fail is not a guard.** One copied "guard" cost a read on every return and protected nothing here; it went.
- **What is read aloud once must wait for what it names.** The result announced "Your partner reached 100" before the name had loaded. Draw at once; announce when the name read is over.
- **A test outside the feature can pin the feature's words.** A chat test's fixture was a finished Snakes and Ladders card; search the whole test tree for a sentence before changing it.
- **A failure line must know what would make it stale.** "The roll did not go through" stayed on the board after the roll had been shown by its own live event, and hid every later move's sentence; so did a failed End game. Tie a failure to the state it was true of — and take that state at the tap, not when the failure returns.
- **A fix wave is reviewed like a task.** The first latch was taken when the failure came back; the roll's live event can arrive before that. The scoped re-review found it with one probe.

### Appendix A: decisions made during the build

Each was made by the controller on the owner's behalf and can be reversed. "If wrong" is what it costs.

- **Task 1.** I1 — "could not be set up" is marked only when a roll is refused twice for the same round with a DIFFERENT reading in between (decision 33's "with a read in between" was not checked: a second roll on the stale value marked a healthy game unplayable for the app run, offering "End this game") *If wrong:* a board-less game takes one more refusal to be named.
- **Task 1.** I2 — the fake's wait advances its clock, so the server's limiter can be waited out as on the real server (1,100 ms), with a fakes test of that path (Tasks 6 and 8 test fast play against it). I3 — the account guard (a read held for another account is not folded) gets a test that fails without it.
- **Task 1.** Minors joining (the calls file is frozen after this task): the standing stamped with the family's account, not whoever is signed in now (the implementer's deviation named the wrong person after a switch — probe B); snakesWriteLanded(reply:) gets the "behind" check; verifyAllUsed() reports leftover dice; the malformed-reply path as it really happens (a roll the server made whose reply cannot be parsed); snakesMoveSentence does not leave "mine" to each caller.
- **Task 1.** the round touched the fold, the refusal rule and the standing in the file nine tasks build on — a scoped re-review by the task's reviewer (opus) before Task 2 *If wrong:* one more review seat.
- **Task 2.** I1 — numerals are painted AFTER the ladders and snakes, each on a small tile-white plate (its ink plus 1 px, radius 2): painted first, as the plan drew them, a feature cut them into other numbers at every width (91 read "9", 71 "7", 21 "2"; 36 and 6 hidden) — and these are the numerals the plan chose so a player can see where each feature ends. This amends the plan's drawing order in "The board" *If wrong:* a small white patch over a feature at its end square.
- **Task 2.** I2 — on a shared square both tokens are drawn at 0.8× and placed diagonally (the disc low-left, the diamond high-right), kept inside the board by the existing pair clamp: the plan's ±0.55r rule left the partner's diamond half hidden — a blue sliver on the start square, the opening frame of every game. This amends "The board" *If wrong:* smaller tokens while they share a square.
- **Task 2.** Minors joining: "shared" decided from the resting squares alone (no 8 px jump when the other token leaves); the measurement test quiet and macOS-only; a test that the canvas recorder catches a forbidden call. M3 (the sample's disc touching a ladder's rail) left as taste.
- **Task 2.** the controller opened the regenerated board.small and board_start pictures (every numeral whole on its white label with the feature passing under it; on the start square the disc and the diamond both whole, side by side on a diagonal) and read the lib diff (the numerals' loop moved after the features with one drawRRect each; the shared layout and scale; `shared` from the resting squares) — as ruled, pinned by pixel tests and six mutations — instead of the scoped re-review first planned, keeping to one heavy job at a time; the phase's final review looks at the board again *If wrong:* a painting detail not seen by a fresh reviewer until the final review.
- **Task 3.** one tidy round: the ticker-driven "onDone moves the resting square and starts the next move" test committed (the path Task 6 uses on every move); the player notifies only when its value changes (it repainted the token layer every frame of the die's tumble); a `ready` die asserts it has an action; the move_climb pictures catch the token clear of the crossing snake *If wrong:* a slightly larger commit.
- **Task 3.** the controller read the lib diff of 5ac8d583 (the die's assert; the player's two guarded notifies) and ran the whole suite and the analyzer itself (games + core UI +3318 ~4 all passing; analyzer 24; logs controller-suite-5ac8d583.log, controller-analyze-5ac8d583.log) instead of a scoped re-review — the round is small, asked for word for word by the review, and pinned by its tests; the phase's final review reads the player again *If wrong:* a defect in the notify guard reaches Task 6, whose tests drive the player on every move.
- **Task 4.** one fix round — I1: a test that Play again (status finished, sessionId = the last finished game) creates a new game and opens IT; M2: the couple drop in onResume is deleted (measured: 3 couple reads on resume with it, 2 without; snakesCoupleOf already drops a failed read; the test, which checks real behaviour, stays) — this departs from the brief's "keep each guard", because a line no test can fail that costs a read is not a guard *If wrong:* if snakesCoupleOf ever stops dropping a failed read the existing resume test fails and says so; M3: a test that a Play failing after its page is gone throws nothing (the messenger taken before the first await); M4: the Past games test's dates built from local noon as the brief says; M5: the UNAUTHORIZED Join test named for what it asserts.
- **Task 4.** the controller read the whole fix diff (one line and its comment in lib; two new tests, a title and four dates in tests) instead of a scoped re-review — every item is what the review asked, word for word, with the two mutations reported *If wrong:* a test weaker than it reads; the final review reads the controller again.
- **Task 5.** one tidy round before the play screen is built on this — M1: `navigator.mounted` checked before `navigator.context` (as Word Hunt does); M3: the wrong comment at :288 corrected, the reopen check made on the SAME scope so it fails without the flag's clear, and a test for a decline whose check read fails (offline Not now / Cancel invitation: said in place, nothing sent, works again). M2 (rule 4 for a decline) left: the server's decline cannot bring the same screen back, and Join's test covers the same settle code *If wrong:* a slightly larger commit.
- **Task 5.** the controller read the lib diff (eight lines: the mounted check) and accepts the round without a re-review — approved task, test-only otherwise *If wrong:* the offline-decline test, never seen failing, could be weaker than it reads; the final review is asked to break it.
- **Task 6.** I1 — the positions row is ONE line always: the two readouts share the row, the partner's name ellipsized when it does not fit, the full name kept in the node's label; tested at start/start and 100/99 with the long name under both themes (board ≥ 280 at 320×568, 1.0×). This amends the brief's "a centred Wrap" *If wrong:* a long name cut short on the narrowest phone (the label still says it whole).
- **Task 6.** I2 — line A's sentence becomes a roll's when its DIE HAS LANDED (the wrapped fire's GameEvent.roll; at once for a jump, a replay's zero lead and under reduce motion), not when its showing begins: until then line A keeps what it said. D26 (the number is not known before the die lands) outranks the brief's "a roll has begun to be shown"; the announcement moves with it. This amends the brief's line A table *If wrong:* the sentence arrives up to 600 ms later than the plan drew it.
- **Task 6.** I3 — "my own roll's live event before my reply…" asserts the turn line and the waiting mark straight after the reply, and the report names the failure with `if (ok) _roll.settle();` deleted. M3 joins (the leaving test tries the replay tap). M1 — measure first: if line B never wraps at 320×568, 1.0×, with its longest sentences (yourRollExact, partnersRoll with the long name) under both themes, pin the board's side as constant across the states of a game with a test; if it does wrap, the board stays ≥ 280 and the jump on that turn is reported for the owner (a true two-line reserve costs ~14 px and takes the board under the 280 bar) *If wrong:* a board that changes size by ~14 px on a rare turn.
- **Task 6.** the controller read fix round 2's whole lib diff (the readout's words become a widget; the partner's a min-size Row of a Flexible ellipsized name and a whole square under Semantics(label, excludeSemantics)) and its added test lines instead of a third review pass — one row's layout, pinned by assertions on what is painted and on the node's label *If wrong:* a readout that reads oddly to a screen reader on a device; the final review and the device gate look again.
- **Task 7.** the late name (M5) — the result is DRAWN at once, as every screen is (the name is never waited for), but its one announcement waits until the name read has settled: SnakesResultScreen gains `partnerNameSettled` (default true) and announces once on the first build where it is true; Task 8's router passes whether the name read is no longer loading (data or error). Chosen over holding the whole result behind the name read (the reviewer's suggestion), which would break "the partner's name is never waited for" and delay the result for every player on a cold open *If wrong:* a name read that never settles means no announcement (the headline is still on screen and readable).
- **Task 7.** one tidy round — M3: the rolls line in onGround (as mutedOnGround it is ~3.3:1 where it sits once scrolled to the board; text needs 4.5:1 against its backdrop); M1: "both" joins the ranking test's banned words; M4: the announcement test proves the new name reached the screen; M5 as ruled above. M2 left (the same key across a failure is already held in snakes_calls_test and snakes_controller_test) *If wrong:* a slightly larger commit.
- **Task 7.** the controller read the tidy round's lib diff (the parameter, the _announced latch called from build with a post-frame callback, one colour) instead of a re-review — approved task; the change is what was ruled, pinned by three tests *If wrong:* an announcement mistimed for a screen reader; the device gate listens.
- **Task 8.** one fix round, tests and two small lines — I1: the reviewer's probe joins snakes_router_test.dart; I2: a router test holding the name read, then one announcement with the name; M1: a test for the account-signed-in-now check (:516-517); M2: "a game played through" holds a roll's re-read too and its hand-set state is one the server could produce; M3: a leave with nowhere to go back to whose re-read fails → the gate's error with Try again; M4: the looped test names its case in `reason`; M5: the stale doc comment in snakes_geometry.dart:8; M6: partnerNameSettled `required` in snakesStepScreen *If wrong:* a larger test file.
- **Task 8.** the controller read the round's lib diff (one `required`, one doc comment) and accepts the tests on the implementer's three reported mutations instead of a re-review — the round is test-only by construction, and the stop-rule case was a Timer that pumpAndSettle does not wait for, not the router *If wrong:* a new test weaker than it reads; the final review is pointed at the router again.
- **Task 9.** a plan miss — a chat test pins a Snakes and Ladders card's old words. In test/features/chat/game_card_viewer_test.dart ONLY: the two tests assert SnakesStrings.headlineMine where they asserted 'You won!' and SnakesStrings.headlineTheirs(null) where they asserted 'You lost', plus one import; fixture, names and everything else unchanged. Chosen over moving the fixture to paint_ball: the tests keep guarding what they name (the card phrased for its reader; kept through a stream error) for the game whose card they were written on, and now also pin the new words from chat's side. This adds one file outside Games to the plan's list *If wrong:* a few lines to merge if main edits that test.
- **Task 10.** the tutorial hand cut by the bottom edge at 320×568 is the platform's (GameCoach), the same limit Word Hunt's phase notes record ("the tutorial hand on its third step is cut by the screen edge"); nothing changes in this phase — it joins phase 5's platform list and the owner's device list *If wrong:* a pointing hand 6 px short on the smallest phone for a first-time player.
- **Task 10.** one test-only fix round — I1: the settle is measured (fake-clock time or the frame count) and a still screen needs about none; the GameMotion.of mutation must then fail play_my_roll, play_replay and result_mine; M1: sign_in and result_over prove the state they show; M2: at 320×568 and 1.3× only the 280 line is skipped — square, inside the screen and "words and die below the board" still run; M4: the readability loop's backdrop-luminance control becomes one that can fail, or goes. M3 (a never-completed Completer shared at group level) left *If wrong:* none for a player.
- **Task 10.** result_mine cannot fail under the GameMotion.of mutation because the result screen has no animation of its own (its one GameMotion.of is the scroll after a failed Play again, inside the screen's own actions) — the review's expectation was wrong there, not the check; accepted as built. Motion started by a screen's own actions is settled inside those actions and not measured by this check (the roll is covered by the two after-roll tests) — recorded *If wrong:* an animation added later to a tap's result would not be caught by this file.
- **Final.** ONE fix wave — I-1(a): the play screen shows rollFailed only while no move has begun showing since the failure (`_seen` noted at the failure); I-1(b): rollSnakesDie does what its comment says — an unreadable reply followed by a resend that throws marks the write and answers `rereading` (Task 1's deferred minor is fixed in the code, not the comment); I-2: the same latch for leaveFailed, in the play screen (the router untouched for it); m-1: a non-breaking space before AM/PM in the Past games row; m-2: the stale comment in game_message_bubble.dart (comment only); m-4: the invitation reads the join-failed flag only on the received face, and the router resets its leave/board flags when the account changes as well as the session *If wrong:* a failure line that clears one move sooner than a player would expect.
- **Final.** m-5 ("End this game?" stays open over the ending when the game finishes under the question) is NOT fixed — either answer then ends nothing and closes the question, and closing another route from the router after a frame is the kind of change that broke things in 3b (N1); it joins the owner's device list *If wrong:* a question about a game that is already over stays on screen until answered.
- **Final.** m-3 — the plan's "For the owner" says round_handoff.dart has no user left: FALSE, Paint Ball's battle screen still uses it (paint_ball_battle_screen.dart:11, :453); the phase notes say so, so phase 5 does not delete a widget Paint Ball draws *If wrong:* none (a note).
- **Final.** the server's decline abandons a game in any state, so a winning roll landing between Leave's check read and its decline would leave a finished game abandoned (phase 5's migration; the app does not widen it); the landing caption shows square 0 as a number ("YOU 0 · AMA 6") while the board's readout says "start" (the plan's wording); the partner's name is said twice in one readout node ("Ama's token, Ama: 5" — a screen-reader pass on a device); a partner's renamed display name is not re-read during an app run (platform, phase 5) *If wrong:* each is a small thing a player may notice.
- **Final.** a narrow follow-up beyond the one fix wave — N-1: in _onRoll `_seen` is taken at the tap, before the write, and the failure is latched to THAT; probe D becomes the regression test. The reviewer applied the change in the scratch copy: probe D, snakes_play_test (+49) and snakes_router_test (+52) pass. The controller reads the diff; no third review pass *If wrong:* the same line outliving its failure in one more ordering.
- **Final.** the controller read 452e9808's lib diff (the captured `_seen` and the latch's right-hand side, with their comments — nothing else) and accepts it without a third review pass: the reviewer had already applied the same line in the scratch copy against its probe and the play and router files *If wrong:* none found; the controller's own whole-suite run follows.

### Appendix B: small findings left open

Found by reviews and left on purpose. None blocks the device gate.

- **Task 1.** an unreadable reply followed by a resend LOST on the way still fails in place although the server rolled (snakes_calls.dart:361-366 — against its own comment); harmless (the next tap is answered `existing` → rereading, still one roll; the roll's live event re-reads too) — for the final review
- **Task 2.** a token drawn on a numbered square covers part of that numeral (tokens are the top layer, by design); the hero sample's disc on 7 touches the 3→14 ladder's rail (taste); the board is busy at 320 wide (the server's one layout: 9 ladders, 10 snakes) — LIST FOR THE GATE
- **Task 3.** when the app returns from the background mid-move, one frame can fire up to eight clips and haptics at once (each event exactly once, also under long jumps — by requirement) — FOR THE OWNER / a device
- **Task 4.** the hero test checks size and no exception, not "whole in its box" — the reviewer looked at both sizes; Task 10's pictures cover the landing page
- **Task 6.** the brief's folded-roll test cannot fail under any realistic change to the folded path (a folded reply is installed before the gate settles); the sibling and I3's assertion carry the lesson — for the final review
- **Task 6.** GameEvent.turn sounds after the replay on opening (the partner's move ended and the die is mine) — FOR THE OWNER / a device
- **Task 6.** at 1.3× text on 320×568 the board is ~202–212 px wide (175–184 with a three-line sentence) and its numerals ~6 px tall; nothing overflows; Games routes are clamped to 1.0× today — FOR THE OWNER / LIST FOR THE GATE
- **Task 8.** SnakesSession.isInitiator has no caller and no test now (the plan forbids model edits) — phase 5's removals
- **Task 9.** a stale comment at game_message_bubble.dart:184–185 ("except a Word Hunt's" — Snakes and Ladders cards open too; the brief forbade that line) — for the final review / phase 5
- **Task 9.** a stale comment at lib/app/routing/app_router.dart:1826–1827 (the picker opens snakesGame with no session; it goes to gameLanding now) — lib/app is pinned: phase 5 / FOR THE OWNER
- **Task 9.** gameCardLabel's `partnerName == 'your partner'` relies on its one caller's fallback string (the plan's shape; a shared constant would remove the coupling); two server-impossible cases read differently on the card and the result (a completed game with no winner: "Finished" vs "The game is over") — for the final review
- **Task 10.** the header title "Snakes and Ladders" wraps onto two lines at 320 wide (cleanly; the board keeps 296 px) — the shell's header; an iPhone's wider font to check — FOR THE OWNER / a device
- **Task 10.** matters of art — an empty blue band above the board (~100 px at 375, 130 at 430, more on a tablet); strokes and tokens over numerals (most on the tablet; the token on 100 in the result); mid-walk the readout still says "You: start" while line A already gives the roll's result; the bold roll-failed line runs nearly edge to edge and reads louder than the other lines — FOR THE OWNER / LIST FOR THE GATE
- **Final.** Word Hunt's Past games sheet wraps "PM" alone on a line too (word_hunt_past_games_sheet.dart:173-175, the same code) — not this phase's file: phase 5
- **Final.** "End this game?" stays open over the last move and the result when the game finishes or ends under the question; either answer ends nothing — FOR THE OWNER / a device
