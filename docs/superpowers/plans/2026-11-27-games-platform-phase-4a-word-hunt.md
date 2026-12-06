# Games Platform — Phase 4a: Word Hunt on the Shell — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Move Word Hunt onto the shell — its own landing page, a session router that lands a player on the right screen from one read of the hunt, a board of white tiles painted on one canvas, a result both partners can reach — and fix what stops a couple enjoying a hunt today.

**Architecture:** One platform task first: the session gate drops its reads after its first frame, so a second gate can open over a read another gate watches. Then Word Hunt gets one read of a hunt (`WordHuntReading`: the server's payload and when it landed), one pure function from that read to the screen to show (`wordHuntStepFor`), and a reply-handing rule so Start, a find and Stop looking show their own reply with no second round trip. The step screens are built standalone on that read, then `WordHuntGameScreen` — same class, same constructor, same route — becomes the router that draws them, and the old views, board, reveal and notifier go in that one move. No device-side account id decides anything: who sent an invitation is read from the payload.

**Tech stack:** Flutter 3.29.1, Riverpod 2, GoRouter 10.2.0, the platform in `lib/features/games/platform/`. No new dependency, no migration, no edge function.

**Spec:** `docs/superpowers/specs/2026-11-19-games-platform-design.md` — §1.1, §1.3, §2, §3.2, §3.4, §4, §7, §9. The map of today's code is `.superpowers/sdd/research/phase4a-word-hunt.md` (its D-numbers are used below). Reference ports and their phase notes: `docs/superpowers/plans/2026-11-24-games-platform-phase-3b-thirty-six-questions.md`, `docs/superpowers/plans/2026-11-23-games-platform-phase-3a-truth-or-dare.md`. The platform contract is in the doc comments of `lib/features/games/platform/game_definition.dart`.

This is **phase 4a of 5**, in **11 tasks**.

Names used below: `W/` is `lib/features/games/word_hunt/`; `T/` is `test/features/games/word_hunt/` (new); `P/` is `lib/features/games/platform/`; `X/` is `lib/features/games/thirty_six_questions/presentation/`.

## Global Constraints

- **Worktree only.** `/Users/user/attune/.worktrees/games-v2`, branch `feat/games-advance`, from `9b87b61a`. Never run commands in, or edit, `/Users/user/attune`. No push, merge, rebase or deploy.
- **One task at a time** (owner, 2026-11-27): implementer, review, fix, re-review, then the next task. No two agents run test suites at once, and an implementer runs one test process at a time. No task below needs another to be in flight.
- **Commits.** One commit per task with the message the task gives, path-limited (`git commit -m "…" -- <paths>`), ending with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Fix rounds add commits, never amend. Never stage `supabase/.temp/cli-latest` or `backup-before-planning-p2.sql`.
- **No server change.** No migration, no SQL, no edge function. If a task seems to need one, stop and report.
- **Files outside `lib/features/games/` and `test/features/games/`.** Exactly one may change: `lib/features/chat/presentation/screens/chat_screen.dart` (Task 10: the `ChatGameDestination.wordHunt` case of `openGameRoute` only). `test/architecture/games_untouched_test.dart` changes only if that edit fails it. `lib/app/routing/app_router.dart` is **not** edited: the route `wordHuntGame` (`/games/word-hunt/:relationshipId`, query `session`) stays as it is, its source is pinned by hash, and it becomes the session route. `test/flutter_test_config.dart` is not edited.
- **Other games.** This or That is not touched at all. Truth or Dare has no file edited (its suite is Task 1's check). 36 Questions is touched only by Task 1 and only as it says. Snakes and Ladders, Paint Ball and `presentation/widgets/round_handoff.dart` are not touched.
- **Word Hunt's existing files:**

| File | Rule |
|---|---|
| `W/models/word_hunt_models.dart`, `W/models/word_hunt_selection.dart`, `W/services/word_hunt_service.dart` | Not edited. `WordHuntGateway` stays the one seam every test stands in for. |
| `W/presentation/state/word_hunt_provider.dart` | Edited once, in Task 9: `wordHuntClientProvider` and `wordHuntGatewayProvider` stay; `wordHuntCurrentUserIdProvider` (the account read once per app run), `WordHuntUiState`, `WordHuntNotifier`, `wordHuntProvider`, `activeWordHuntSessionProvider` and `wordHuntCreateSessionProvider` are deleted. Until Task 9 nothing new reads any of the six. |
| `W/presentation/screens/word_hunt_game_screen.dart` | `WordHuntGameScreen` keeps its class name and `const WordHuntGameScreen({super.key, required this.relationshipId, this.sessionId})` exactly: the route builds it. Everything else in the file is replaced in Task 9. |
| `W/presentation/widgets/word_hunt_board.dart`, `word_hunt_reveal.dart` | Untouched until Task 9, which deletes them. The new board is a new file and a new class. |

- **Who am I.** Nothing in Word Hunt reads an account id and keeps it. The one identity read is `wordHuntSignedInNowProvider`, called at the moment of each use. `wordHuntCurrentUserIdProvider`, the hub's `currentUserIdProvider`, `gamePartnerNameProvider` and `partnerNameOr` are not read by any new file.
- **Existing tests are the authority.** Every test that passes today passes at the end, or has a named successor in Task 9's table that fails when the behaviour it names is broken. Never delete or loosen one to get green.
- **In every file this plan creates or redraws:** no ScreenUtil units (plain logical pixels); no blur, `MaskFilter`, `saveLayer`, `BackdropFilter` or `Opacity` widget; no app-theme colour; durations of movement through `GameMotion.of`; every animation at its end state at once under reduce motion; sound and vibration only through `gameFeedbackProvider` (never `HapticFeedback` directly); a dialog, sheet or menu in the game's dark theme (`gameDarkTheme` / `gameMaterialTheme` with `wordHuntTheme`); no `setState` after an await without a `mounted` check; a hand-built control carries `Semantics(container: true, excludeSemantics: true, onTap: …)`; the column is `GameContentWidth`.
- **Text.** Shell words in `P/game_strings.dart`; every Word Hunt sentence in `W/domain/word_hunt_strings.dart`, word for word as the tables below give it — an implementer never invents player-facing text. English only, no `.arb` edits. A partner with no name is "your partner" / "Your partner" through `GameStrings.partnerLabel`; never "Partner", never "both". No raw exception and no server sentence (`WordHuntApiError.message`) is shown. Displayed dates go through `MyDateFormat`.
- **Formatting.** `dart format` new files only. Existing files are edited by hand and never formatted.
- **The write rules,** tested by name for every write in the task that introduces it: (1) failed: said in place, nothing a session router watches is invalidated, the control works again; (2) worked: that screen's controls stay quiet until the hunt is back WITH DATA; (3) worked and the re-read fails: the gate's error with Try again, never the old screen with live buttons; (4) worked and the same screen is shown again: the control takes a tap again; and two taps write once. The writes: Play / Play again (create), Join, Not now, Cancel invitation, Start, a guess, Stop looking.
- **The platform contract.** A start, an open and a row tap complete once navigation has BEGUN (`unawaited` pushes); coming back only calls `onResume`; consumers branch on `GameLandingState.status`, never on `sessionId != null`.
- **Tests.** Screen tests call `useSurface`. A live event comes through `ControlledLive`, never an empty stream, and a live-event test first proves its event LANDED (a call count that moved). A "two taps" test calls the handler twice and is checked against the guard's mutation (the report says which line was removed and that the test then failed). An assertion of absence names its positive control. A collection is asserted non-empty before it is iterated. A request held open is a `Completer` made in the test body. A test never overrides a cached provider with a reactive one when the bug under test is the caching: the production provider body stays under test and the gateway is the fake. Nothing invalidates and then watches the same read inside a build. A guard reset by a pushed route's future also resets when the opener's route is in front again (go_router 10.2.0 completes a push only on a pop). A screen decides from the data as it is now, never from a number it was handed. Goldens are phone-pinned, generated on macOS, and opened and looked at before commit. Fit tests run under both themes in `fitThemes` (asserted non-empty) at 320×568 and 360×640 with the partner name "Bartholomew-James", at text 1.0, and 1.3 as margin. Every new test has been seen to fail first.
- **Known, unrelated:** flaky `session_game_abandon`, `session_game_happy_path`, `session_game_invite`, `sound_service`, `audio_session_coordinator` (re-run the file alone); three failing pictures in `test/accessibility/w10/healing_journal_large_text_test.dart`.
- **Baseline at `9b87b61a`:** `flutter test test/features/games test/core/ui` → `+2475 ~4: All tests passed!`; `flutter test test/features/chat test/architecture test/accessibility` → `+1849 -3`; `flutter analyze lib/features/games test/features/games` → `25 issues found.`

## What is wrong today, and what this plan decides

The research's defects, in its own numbering, in plain words. (The brief's "D8" for the dead board is the research's D10.) D21 and D22 were found while checking the research against the server.

| # | What a player gets today | Fixed by |
|---|---|---|
| D1 | The partner who finishes first is sent back to chat after seven seconds and almost never sees the result. | Task 8 (the wait stays); Task 5 (See the last hunt, Past games); Task 10 (a finished card opens its result). Telling them by push: phase 5. |
| D2 | An invitation that was cancelled, declined or lapsed is drawn as "Nobody found it / You: Didn't find it". | Task 3 (`endedUnplayed`), Task 9. |
| D3 | Reopened in the same app run, the hunt shows where it stood on the last visit. | Task 1 (the gate), Task 9. |
| D4 | Join, Not now and Cancel have no guard, can fail without a word, and Not now closes the screen whether or not it worked. | Task 6. |
| D5 | "Play again" only closes the screen. | Task 8. |
| D6 | The signed-in account is read once and kept: a second account on the phone is shown the inviter's side and cannot join. | Task 3 (who sent it is read from the payload; the standing is kept per account), Task 9 (the old provider goes; a source scan). |
| D7 | The server can hold a Word Hunt with no puzzle, and starts a clock on it. | Tasks 3, 9: the app tells before Start and says "This hunt could not be set up." The server fix is left for phase 5: the app cannot make such a hunt today. |
| D8 | Five new games an hour, counting every game; the sixth says "Slow down a moment." | Tasks 3, 5, 8: said in the game's words. The number is the server's: left for phase 5 / the owner. |
| D9 | The deadline is never shown; past ten minutes the board still takes drags. | Task 7. |
| D10 | The board goes dead for every guess's round trip, with the clock running. | Task 7 (the board stays live; one guess is held). |
| D11 | A guess whose reply is lost is not looked up; a find can go unnoticed. | Task 7. |
| D12 | "Your turn" and "Round 1 of 1" for a player who has finished. | Task 5 for the landing page. The hub's In play row and the chat card's label use the shared rule: left for phase 5, as for Truth or Dare. |
| D13 | Under reduce motion a wrong guess shows nothing at all. | Task 4 (a miss is a held state, not a movement). |
| D14 | Haptics ignore the Vibration switch. | Tasks 2, 4. |
| D15 | A right guess sent inside 300 ms of the last one is refused by the limiter and drawn as a miss. | Task 7 (guesses are spaced; the limiter's refusal is never a miss). |
| D16 | The display clock can fall behind while the phone sleeps. | Task 9 (read again when the app comes back to the front). |
| D17 | Dead code: two providers nothing reads, `myDeadlineAt`, `isTerminal`. | Task 9 removes the providers; the model's two members stay (the model is not edited; `myDeadlineAt` is now read). |
| D18 | One realtime channel and one notifier kept per opened session for the app run. | The notifier goes (Task 9). The channel is as in the other games: left. |
| D19 | A hundred `TextPainter`s laid out on every paint. | Task 4. |
| D20 | A one-second `setState` rebuilds the board to move one number. | Tasks 4, 7. |
| D21 | A drag shorter than the word is sent, refused as `INVALID_INPUT`, and shown in red as "Invalid value provided." (`20260936210000_word_hunt_play_hardening.sql:120-123`; `word_hunt_provider.dart:240-246`). | Task 7: it is a miss on the phone and is never sent. |
| D22 | A partner whose ten minutes run out with their app closed changes nothing until some call touches the hunt: no live event fires, so an open wait would wait for good. (`get_word_hunt_state` sweeps the deadline for either player: `20260936220000_word_hunt_state_expiry.sql:27-48`.) | Task 8: the wait asks again every 30 seconds. |

## Decisions

1–13 are the owner's, taken on recommendation; 14 on are this plan's. "Owner may reverse" marks a product choice.

1. **Leave game** is offered only while the clock is running and means Stop looking. On an invitation the screen's own Cancel invitation / Not now does the job; before Start there is nothing to leave. No server change. *Owner may reverse.*
2. **The wait does not close itself.** It stays, and becomes the result by itself. *Owner may reverse.*
3. **The first finisher reaches the result three ways:** the landing page's first row "See the last hunt"; Past games; a finished Word Hunt chat card. (A push is phase 5.) *Owner may reverse.*
4. **Play creates and invites with no question asked** (the invitation can be cancelled). The route opened with no session never creates: it resumes an open hunt or shows the landing page. Play again on the result creates and invites. *Owner may reverse.*
5. **The hourly limit** is the server's; the app says "That is enough new games for now. Try again in a little while." *Owner may reverse.*
6. **A hunt with no puzzle:** the app defends ("This hunt could not be set up."); the server fix waits for phase 5.
7. **Past games without a new RPC:** the last 20 finished hunts by date, each opening its full result. *Owner may reverse.*
8. **The words** are fixed in "The words" below. *Owner may reverse any sentence.*
9. **Tagline:** "One hidden word. Find it your own way." *Owner may reverse.*
10. **The tutorial sits on the Start step,** not over the running board. *Owner may reverse.*
11. **Every letter is a white tile, painted on one canvas,** with pictures at three widths for the owner to judge. The reversal, recorded: letters on the dark ground, tiles only for selected and found letters — the plain look alone changes (no face, no shadow, ink `GameTheme.onGround`), and the board must then sit below the colour fade. *Owner may reverse.*
12. **The deadline:** the clock is shown as it is until the last minute, then counts down; at zero the app re-reads and shows the wait or the result. Client only, from the server-kept start. *Owner may reverse.*
13. **No server change in this phase.**
14. **Who sent the invitation is read from the payload:** the viewer sent it when `initiator_id != partner_id` (`partner_id` is worked out by the server from `auth.uid()`: `20260936130000_word_hunt_play.sql:41-42`). No account id on the phone decides a step.
15. **A reply is the next read.** Start, a guess that ends the attempt and Stop looking hand their reply to the read (`wordHuntWriteLanded(…, reply:)`): the gate is marked, the reply is installed at once, and no second call is made. A reply never walks the hunt backwards (`wordHuntReplyIsBehind`): then the hunt is marked and read again instead. A reply handed while a read is in flight is followed by one more read.
16. **A refusal that says the hunt has moved is news, not a failure** (`wordHuntRefusalIsNews`: `GAME_IN_PROGRESS`, `SESSION_EXPIRED`, `GAME_OVER`, `NOT_STARTED`, `NOT_FOUND`, `FORBIDDEN`): the write counts as landed with no reply, the hunt is read again, and no failure line is shown. Cancel invitation after the partner joined therefore shows Start.
17. **While a guess is in flight the board stays live.** A new selection can be dragged; released, it is held (drawn selected) and sent when the reply to the one in flight is in. One guess is in flight at a time; the newest held guess replaces an older one; a held guess equal to the one in flight is dropped; a find or the end of the attempt drops it. *Owner may reverse (the minimum is an inert board with the selection left drawn).*
18. **A guess whose length is not the word's is a miss on the phone** and is never sent (D21).
19. **Guesses are spaced:** none is sent within 350 ms of the last reply (the server's limiter is 300 ms); a `RATE_LIMITED` reply is sent again after 350 ms, twice at most, and is never a miss (D15).
20. **A lost reply is looked up inside the write:** when a guess throws anything but a server refusal, the hunt is read once, directly. If it shows the attempt over, that is the reply; otherwise the guess failed in place (D11). Nothing the router watches is invalidated by a failure.
21. **A find is held for a beat:** the word's tiles turn green with the burst and `GameEvent.match` for 900 ms (`GameMotion.of`: nothing under reduce motion), then the reply is handed and the wait or the result is drawn. *Owner may reverse.*
22. **A miss is silent and stays marked for 700 ms** (grey tiles), with motion or without: a state, not a movement. No sound, no vibration, no red. *Owner may reverse.*
23. **The looks:** selected is yellow `#FFC53D` and pressed; the word (found, and "where it was" for either partner) is the game's green, raised; a miss is grey. One look for the word on the result, the same for both partners. *Owner may reverse.*
24. **At zero** the board takes no drag and the screen says "Time is up."; the hunt is read again at once and every 5 seconds while the hunt is still the step.
25. **The wait asks again every 30 seconds** while it is open, and the router reads again when the app comes back to the front (D22, D16).
26. **A visible Stop looking button** sits under the board; the gear's Leave game row does the same thing. *Owner may reverse.*
27. **Past games is a sheet over the landing page,** not a screen: a screen would need a route in `app_router.dart`. *Owner may reverse (one additive route).* It lists hunts whose session is `completed`; a hunt that lapsed after one partner played is not listed, and its chat card ("Ended") does not open: a row cannot tell it from a cancelled invitation.
28. **"See the last hunt" is offered whenever the couple has a finished hunt,** whatever the button says, so a partner who starts the next hunt at once does not take the last result away.
29. **Landing rows carry no numbers** (`numberedRows: false`): there are at most three. *Owner may reverse.*
30. **The result names nobody above its panels:** `GameCompleteScreen.names` is left empty; the headline and the two panels name the players. The tiles spell the hunt's word, or `HUNT` when the viewer never started (the server sends them no word).
31. **Tapping Start marks the tutorial seen,** as turning the card does in Truth or Dare. During a hunt, How to play opens the rules sheet only.
32. **A drag begins with `GameEvent.tap`; each further letter is a vibration only** (`GameFeedback.tick()`, new in the platform). *Owner may reverse.*
33. **A hunt with no puzzle is told before Start** (`word_length` is null for it), so no clock is started. While it is still an invitation the invitation is drawn as usual: Cancel invitation and Not now clear it.
34. **The tests that used `word_hunt` as "a game not yet redrawn" move to `paint_ball`,** which this programme never ports, instead of a new fixture game type in production code.
35. **The landing caption carries no time** (the shell prints captions in capitals: "24.3S").
36. **The partner's name is read by the partner's id** from the payload or the couple, never through the cached `gamePartnerNameProvider`.

## A hunt, as the app will show it

### The read

`wordHuntReadingProvider(sessionId)` answers a `WordHuntReading`: `session` (the payload of `get_word_hunt_state`, or null when the server answers `NOT_FOUND` or `FORBIDDEN` — an answer, not a failure) and `sinceArrival` (a clock started when the reply landed, which the display clock is advanced by). What the payload carries, and when (`20260936130000_word_hunt_play.sql:14-113`):

| Field | Sent |
|---|---|
| `status`, `initiator_id`, `partner_id`, `word_length`, `server_observed_at`, `both_terminal` | always |
| `grid`, `word`, `my_status`, `my_started_at`, `my_elapsed_ms`, `my_deadline_at` | once the viewer has started |
| `partner_status`, `partner_elapsed_ms`, `placement` | once both attempts are over, or the session is |

### The step — `WordHuntStepKind wordHuntStepFor(WordHuntSession? session)`

Pure. The first row that matches, top to bottom:

| # | Condition | `WordHuntStepKind` |
|---|---|---|
| 1 | `session == null` | `notFound` |
| 2 | `status == 'invited'` and `initiatorId != partnerId` | `invitationSent` |
| 3 | `status == 'invited'` | `invitation` |
| 4 | `bothTerminal`, `status == 'abandoned'`, `!hasStarted`, `partnerStatus == didNotPlay` | `endedUnplayed` |
| 5 | `bothTerminal` | `result` |
| 6 | `status != 'active'` | `notFound` |
| 7 | `!hasStarted` and `wordLength <= 0` | `notSetUp` |
| 8 | `!hasStarted` | `start` |
| 9 | `myStatus.isTerminal` | `waiting` |
| 10 | `grid == null` or `word == null` | `notSetUp` |
| 11 | otherwise | `hunt` |

The enum's order is: `notFound, invitationSent, invitation, endedUnplayed, start, notSetUp, hunt, waiting, result`.

### The steps, for each partner

| Step | This player sees | The partner sees | What moves it on | Live event |
|---|---|---|---|---|
| `invitationSent` | "Waiting for {name} to join" + Cancel invitation | `invitation` | The partner joins → `start`. Either declines, or 48 h → `endedUnplayed` | yes |
| `invitation` | "{Name} started a hunt" + Join the hunt / Not now | `invitationSent` | Join → `start`. Not now → leaves | yes |
| `start` | The sample, "A 5-letter word is hidden in the grid." + Start; the tutorial | their own step | Start → `hunt` (from Start's own reply) | no |
| `hunt` | The word, the clock, the board, Stop looking; Leave game in the gear | nothing of this player's | A find, Stop looking, or zero → `waiting`, or `result` if the partner is done | no |
| `waiting` | Their own outcome and time; "The result opens when {name} has finished." | their own step | The partner's attempt ending → `result` (live event; or the 30 s read after their time ran out) | on completion |
| `result` | Headline, the word in tiles, the two outcomes, where it was, Play again | the same | Play again → a new hunt's `invitationSent` | — |
| `endedUnplayed` | "This hunt ended before it was played." | the same | Back to games | — |
| `notSetUp`, `notFound` | A sentence and Back to games | — | — | — |

### The landing state — `GameLandingState wordHuntLandingState(WordHuntStanding standing, {String? partnerName})`

`WordHuntStanding` is one read: the couple, the open hunt (`get_active_word_hunt_session`, a read that also expires stale hunts) and the id of the newest `completed` hunt. An open hunt that reads over or both-terminal counts as no open hunt.

| Status | When | `sessionId` | Caption |
|---|---|---|---|
| `loading` | the read is in flight and nothing is known (decided by the controller) | — | — |
| `fresh` | no couple; the read failed; no open hunt and no finished one | — | — |
| `invited` | open, `invitation` | the open hunt | "{Name} started a hunt" |
| `waiting` | open, `invitationSent` | the open hunt | "Invitation sent" |
| `yourTurn` | open, `start` or `notSetUp` | the open hunt | "Start when you are ready" |
| `yourTurn` | open, `hunt` | the open hunt | "Your clock is running" |
| `waiting` | open, `waiting`, found | the open hunt | "You found it" |
| `waiting` | open, `waiting`, not found | the open hunt | "You did not find it this time" |
| `finished` | no open hunt; a finished one | the finished hunt | — |

## The words

Every sentence, in `W/domain/word_hunt_strings.dart` as `abstract final class WordHuntStrings`. `{name}` is `GameStrings.partnerLabel(name)`; `{Name}` is `GameStrings.partnerLabel(name, sentenceStart: true)`.

**The game**

| Name | Text |
|---|---|
| `tagline` | One hidden word. Find it your own way. |
| `howToPlay` (six) | One word is hidden in a grid of letters. · Drag across its letters to mark it. It can run in any direction, backwards and diagonally too. · Your clock starts when you tap Start, and you have 10 minutes. · You each hunt on your own, whenever you like. · When each of you has finished, the result opens: the two times and where the word was. · Nobody wins. A wrong guess costs nothing. |
| `coach` (three) | One word is hidden in a grid of letters. · Drag across its letters. Any direction counts, backwards and diagonally too. · Your clock starts when you tap Start. |

**The landing page**

| Name | Text |
|---|---|
| `captionInvited(name)` | {Name} started a hunt |
| `captionInvitationSent` | Invitation sent |
| `captionStart` | Start when you are ready |
| `captionHunting` | Your clock is running |
| `captionFound` | You found it |
| `captionNotFound` | You did not find it this time |
| `seeLastHunt` | See the last hunt |
| `pastGames` | Past games |
| `tooManyGames` | That is enough new games for now. Try again in a little while. |
| `pastGamesEmpty` | No finished hunts yet. |
| `pastGamesFailed` | Past games could not be loaded. |
| `pastHuntLabel(date)` | Hunt of {date} *(a row, for a screen reader; the row shows `MyDateFormat.join([toDate, toTime])` of the local time)* |

A start with no relationship says `GameStrings.needsRelationship`; any other failed start `GameStrings.couldNotStart`.

**The session**

| Name | Text |
|---|---|
| `invitationTitle(name)` | {Name} started a hunt |
| `invitationBody` | One word is hidden in a grid of letters. You each look for it on your own. Your clock starts when you tap Start, not now. |
| `join` | Join the hunt |
| `notNow` | Not now |
| `joinFailed` | You could not join. Try again. |
| `sentTitle(name)` | Waiting for {name} to join |
| `sentBody(name)` | The invitation is in your chat. Nothing starts until {name} joins. Your clock starts only when you tap Start. |
| `cancelInvitation` | Cancel invitation |
| `startTitle(n)` | A {n}-letter word is hidden in the grid. |
| `startBody` | It can run in any direction, backwards and diagonally too. Drag across its letters when you see it. |
| `startClock` | Your clock starts when you tap Start. You have 10 minutes. |
| `start` | Start |
| `startFailed` | The hunt could not start. Try again. |
| `find` | Find *(the header's small line; the bold line is the word)* |
| `time` / `timeLeft` | Time / Time left |
| `timeUp` | Time is up. |
| `guessFailed` | That guess did not go through. Try again. |
| `stopLooking` | Stop looking |
| `stopTitle` | Stop looking? |
| `stopBody(name)` | Your hunt ends here. You will see where the word was when {name} has finished too. Nothing is scored either way. |
| `keepLooking` | Keep looking |
| `waitFound` | You found it |
| `waitNotFound` | You did not find it this time |
| `waitLine(name)` | The result opens when {name} has finished. |
| `whereItWas` | Where it was |
| `withinASecond` | Within a second of each other. |
| `you` | You |
| `didNotFindIt` | Did not find it |
| `didNotPlay` | Did not play |
| `fallbackWord` | HUNT |
| `notFoundTitle` | This hunt could not be found. |
| `endedTitle` / `endedBody` | This hunt ended before it was played. / Start a new one from Word Hunt whenever you like. |
| `notSetUpTitle` / `notSetUpBody` | This hunt could not be set up. / It clears by itself within a day. Then you can start a new one. |

Not now, Cancel invitation and Stop looking that fail say `GameStrings.notThrough`. A failed Play again says `tooManyGames` or `GameStrings.couldNotStart`. Loading, sign-in and the read's error are the shell's (`GameStrings.signInToContinue`, `somethingWentWrong`, `tryAgain`); Back to games is `GameStrings.backToGames`.

**The headline — `String wordHuntHeadline(WordHuntSession session, {String? partnerName})`**

| The viewer | The partner | Headline |
|---|---|---|
| found | found | You and {name} found it |
| found | anything else | You found it |
| not found, or did not play | found | {Name} found it |
| not found, or did not play | not found, or did not play | Nobody found it this time |

"Not found" is gave up or timed out; the two read the same everywhere. A panel shows `wordHuntTimeLabel(ms)` for a find, `didNotFindIt` for a surrender or a timeout, `didNotPlay` for no attempt. `withinASecond` shows when each found it and the two times differ by less than 1,000 ms. No sentence ranks: the words "beat", "won", "lost", "quicker", "faster", "slower", "first" and "both" appear on no screen.

**For a screen reader**

| Name | Text |
|---|---|
| `gridLabel` | Letter grid, 10 by 10 |
| `cellLabel(letter, row, column)` | {letter}, row {row}, column {column} |
| `firstLetterHint` / `lastLetterHint` | Double tap the first letter of the word / Double tap the last letter of the word |
| `missAnnounced` | Not there. |
| `foundAnnounced` | You found it. |
| `placementLabel(word, cells)` | The word was {word}, from row {r1}, column {c1} to row {r2}, column {c2}. *(the first and the last cell, counted from 1)* |

**Numbers.** `wordHuntTimeLabel`: under a minute, tenths, never rounded up (`59999` → `59.9s`, `0` → `0.0s`); from a minute, `1m 00s`, `5m 24s`. The clock: `m:ss` (`0:07`, `9:00`).

## The board

`WordHuntTileBoard`, in `W/presentation/widgets/word_hunt_tile_board.dart`: one `GestureDetector` (pan only), one `CustomPaint` inside a `RepaintBoundary`, one `GameBurst` over it. No tile is a widget.

**Sizes.** The board is a square of side `min(maxWidth, maxHeight)`. With `p = side / 10`: `inset = p × 0.04`; shadow offset down `dy = p × 0.08`, right `dx = dy × GameTile.lean`; the face is a square of `p − 2 × inset − dy` at `(col × p + inset, row × p + inset)`, radius `p × 0.2`; the letter is `face × 0.62` px, `FontWeight.w800`, height 1.0, centred on the face, drawn without text scaling. Each tile is painted with the platform's `paintGameTile` (Task 2). On the hunt the board has 12 px on each side:

| Screen width | Side | Pitch `p` | Face | Letter |
|---|---|---|---|---|
| 320 | 296 | 29.6 | 24.9 | 15.4 |
| 375 | 351 | 35.1 | 29.5 | 18.3 |
| 430 | 406 | 40.6 | 34.1 | 21.1 |

**Looks — `WordHuntTileLook wordHuntTileLook(WordHuntCell cell, {dragging, sent, missed, word})`.** The first that holds: `word`, `selected` (in the drag under the finger, or in `sent`), `missed`, `plain`.

| Look | Face | Shadow | Pressed | Ink |
|---|---|---|---|---|
| `plain` | `GameTheme.tile` | `GameTheme.tileShadow` | no | `GameTheme.tileInk` |
| `selected` | `Color(0xFFFFC53D)` | none seen | yes: the face sits on its shadow | `GameTheme.tileInk` |
| `missed` | `GameTheme.mutedOnGround` | `GameTheme.tileShadow` | no | `GameTheme.tileInk` |
| `word` | `wordHuntTheme.primary` | `GameTheme.tileShadow` | no | `GameTheme.tileInk` |

The ink is at least 4.5:1 on each face (white 18.9, yellow 12.2, grey 9.7, green 5.9); a test holds that line. A lone first cell is drawn `selected`, as a longer selection is.

**A miss.** When `misses` goes up, `missed` is drawn grey for `WordHuntTiming.missShown` (700 ms, never through `GameMotion.of`), then returns to plain over `GameMotion.of(context, GameMotion.settle)` — at once under reduce motion. `WordHuntStrings.missAnnounced` is announced.

**A find.** `word` is drawn green at once; raising `celebrate` plays `GameBurst(color: Color(0xFFFFC53D), size: p × 4)` centred between the word's first and last cell. Under reduce motion the tiles are green and nothing moves.

**What is cached.** One laid-out `TextPainter` per distinct letter, made again only when `p` changes and disposed with the State; `WordHuntTileBoard.debugLetterLayouts` counts layouts for the test. The painter repaints only when the grid, `p`, a cell list or the miss fade changes. The clock is not the board's parent's concern: Task 7 keeps it in its own widget.

**A drag.** As today, and `word_hunt_selection.dart` is not edited: `col = (dx / p).floor().clamp(0, 9)`, the same for the row (the finger need not be on a face, and a drag past the edge holds the edge); the direction locks once the finger is two cells from the first and unlocks only back on it; `WordHuntSelection.extend(anchor:, target:, maxLength: wordLength, lockedDirection:)`; released with fewer than two cells, or cancelled, the selection is dropped; otherwise `onGuess(cells)`. With `onGuess` null the board takes no touch.

**A screen reader.** The painter's `semanticsBuilder` gives one node per cell (its `p`-square): `cellLabel`, `button: true`, `selected` for the first letter tapped, the first- or last-letter hint, and an `onTap` action — tap the first letter, then the last (the same cell again clears it). No widget and no gesture recogniser per cell, so the pan keeps every pointer. Around them one container labelled `gridLabel`. With `onGuess` null there are no cell nodes: one node labelled `placementLabel` when `word` is given, else `gridLabel`.

**Feedback.** `GameEvent.tap` when a selection begins (a drag's first cell, a first-letter tap); `GameFeedback.tick()` for each further letter, once per letter, not per frame. Nothing on a miss.

## Review Focus

What a person will meet that no existing test exercises. Each has a test in the task named.

1. **Reopening in the same app run** shows the hunt, the landing page and Past games as they are now. (Tasks 1, 5, 9.)
2. **A write that works whose re-read fails** is the error with Try again, never the old screen with live buttons. (Task 1 in the gate; Tasks 6, 7, 9.)
3. **The partner acting while a screen is open:** joining, declining or cancelling under an open invitation; finishing under an open wait. (Task 9.)
4. **The clock reaching zero in every state:** on the board; with the app closed and reopened after it; the partner's, under an open wait; a guess sent just after it. (Tasks 3, 7, 8, 9.)
5. **The app closed mid-hunt and reopened** before the deadline: the same board, the clock where the server says it is. (Task 9.)
6. **A second account on the same phone** sees its own side of an invitation, its own standing and its own partner's name, with no restart. (Tasks 3, 5, 9.)
7. **320×568 with the board:** nothing overflows, the board is whole, Stop looking is on screen. (Tasks 4, 7, 11.)
8. **An unknown partner name** is "your partner" in every sentence, caption and dialog. (Tasks 3, 6, 8, 9, 11.)
9. **A hunt with no puzzle** is told before Start, and after it. (Tasks 3, 9.)
10. **The hourly limit** is said in the game's words on the landing page and on the result. (Tasks 3, 5, 8.)
11. **A drag shorter than the word** is a miss and is never sent; a guess released while another is in flight is sent once, after it. (Task 7.)
12. **Two quick taps on anything that writes** write once: Play, Join, Not now, Cancel invitation, Start, a guess, Stop looking, Play again. (Tasks 5, 6, 7, 8, 9.)
13. **A light app theme:** the Stop looking dialog and the Past games sheet stay readable on the dark ground. (Tasks 5, 9, 11.)

---

## File map

```
lib/features/games/platform/
  shell/game_session_gate.dart      MOD  drops after its first frame; `live`
  shell/game_write_gate.dart        MOD  GameWriteGates.settleGatesAfterFrame
  feel/game_tile_paint.dart         NEW  paintGameTile
  feel/game_feedback.dart           MOD  GameFeedback.tick
  games_catalogue.dart              MOD  word_hunt -> wordHuntGame

lib/features/games/thirty_six_questions/presentation/        (Task 1 only)
  providers/thirty_six_chapter_answers.dart                  DEL
  screens/thirty_six_chapter_history_screen.dart             MOD  reads the router's provider
  screens/thirty_six_session_router_screen.dart              MOD  the lifted helper
  screens/thirty_six_journey_overview_screen.dart            MOD  onto the gate

lib/features/games/word_hunt/
  word_hunt_game.dart                                NEW  theme, definition, controller
  domain/word_hunt_state.dart                        NEW  reading, standing, step, landing state, clock, labels (pure)
  domain/word_hunt_strings.dart                      NEW  every sentence
  presentation/word_hunt_calls.dart                  NEW  the read, the handed reply, the standing, past hunts, create
  presentation/widgets/word_hunt_tile_board.dart     NEW  the board
  presentation/widgets/word_hunt_sample.dart         NEW  the 4x4 sample: hero art and the Start step
  presentation/widgets/word_hunt_game_ui.dart        NEW  scaffold, status and loading screens
  presentation/widgets/word_hunt_clock.dart          NEW
  presentation/widgets/word_hunt_past_games_sheet.dart   NEW
  presentation/screens/word_hunt_invitation_screen.dart  NEW
  presentation/screens/word_hunt_start_screen.dart       NEW
  presentation/screens/word_hunt_hunt_screen.dart        NEW
  presentation/screens/word_hunt_wait_screen.dart        NEW
  presentation/screens/word_hunt_result_screen.dart      NEW
  presentation/screens/word_hunt_game_screen.dart        MOD  resolve, then the router (Task 9)
  presentation/state/word_hunt_provider.dart             MOD  six members deleted (Task 9)
  presentation/widgets/word_hunt_board.dart              DEL  (Task 9)
  presentation/widgets/word_hunt_reveal.dart             DEL  (Task 9)

lib/features/games/presentation/widgets/game_message_bubble.dart   MOD  gameCardOpens (Task 10)
lib/features/chat/presentation/screens/chat_screen.dart            MOD  one case of openGameRoute (Task 10)

test/features/games/word_hunt/      NEW  support/, goldens/, and a test file per task
test/features/games/word_hunt_{provider,entry,screens,reveal,board,golden}_test.dart   DEL (Task 9, each test with a successor)
test/features/games/goldens/word_hunt_*.png                                              DEL (Task 9)
```

## Pre-flight: what each task hands the next

| Produced by | Consumed by | What, exactly |
|---|---|---|
| Task 1 | 6, 7, 8, 9 | `GameSessionGate` (unchanged constructor plus `live`), which may now open over a read another gate watches; `GameWriteGates.settleGatesAfterFrame()` |
| Task 2 | 4 | `paintGameTile(Canvas, Rect face, {color, shadowColor, radius, depth, pressed})`; `GameFeedback.tick()` |
| Task 3 | 5–9 | `WordHuntReading`, `WordHuntStanding`, `wordHuntStepFor`, `wordHuntLandingState`, the clock and label functions, `WordHuntStrings`, `WordHuntTiming`; `wordHuntReadingProvider`, `wordHuntWriteLanded`, `wordHuntRereading`, `wordHuntReadAgain`, `wordHuntStampProvider`, `wordHuntStandingProvider`, `wordHuntPartnerNameProvider`, `wordHuntJoinFailedProvider`, `createWordHunt`, `wordHuntStartFailureText`; the fakes in `T/support/word_hunt_fakes.dart` |
| Task 4 | 5, 6, 7, 8 | `WordHuntTileBoard(grid:, wordLength:, onGuess:, sent:, missed:, misses:, word:, wordText:, celebrate:)`; `WordHuntSample(side:)` |
| Task 5 | 6, 8, 9, 10 | `wordHuntTheme`, `wordHuntGame` (the scaffold's settings and rules sheet read it); `WordHuntController.openSession` pushing `wordHuntGame` with `session`; sets `wordHuntJoinFailedProvider` |
| Task 6 | 7, 8, 9, 11 | `WordHuntScaffold`, `WordHuntStatusScreen`, `WordHuntLoadingScreen`; `WordHuntInvitationScreen`, `WordHuntStartScreen`; `pumpWordHuntStep` in `T/support/word_hunt_host.dart` |
| Task 7 | 9 | `WordHuntHuntScreen(reading:, onStopLooking:, stopping:, stopFailed:)`; `WordHuntClock` |
| Task 8 | 9 | `WordHuntWaitScreen(reading:, partnerName:)`, `WordHuntResultScreen(reading:, partnerName:)` |
| Task 9 | 10, 11 | `WordHuntGameScreen` as the router; `wordHuntStepScreen(…)`; the route with no session creates nothing |
| Tasks 5, 9 share | — | `W/word_hunt_game.dart` is Task 5's; Task 9 does not edit it. `W/presentation/word_hunt_calls.dart` is Task 3's; later tasks only read it. |
| Tasks 6–9 share | — | `T/support/word_hunt_host.dart` (Task 6 creates; 7 and 8 use, unedited); Task 9's tests use the real router and do not use the host. |

---

### Task 1: The session gate drops its reads after its first frame

Ruled by phase 3b's final review (F4). Today the gate invalidates its reads in `initState`, while the tree is building: a second gate opened over a read another mounted gate watches marks that gate to build in the middle of a build ("markNeedsBuild called during build", debug only). 36 Questions worked round it with a second copy of the chapter read. Rule 3 — a session screen re-reads its session when it opens — still holds; what changes is when.

**Files:**
- Modify: `P/shell/game_session_gate.dart`, `P/shell/game_write_gate.dart`; `X/screens/thirty_six_session_router_screen.dart`, `X/screens/thirty_six_chapter_history_screen.dart`, `X/screens/thirty_six_journey_overview_screen.dart`
- Delete: `X/providers/thirty_six_chapter_answers.dart`
- Test: `test/features/games/platform/game_session_gate_test.dart`, `game_write_gate_test.dart` (add); `test/features/games/thirty_six_questions/thirty_six_answers_journey_test.dart` (one test re-pointed, below)

**Interfaces:**
- Consumes: the gate, the mixin, `_settleRepairLater` (router), `_settleLater` (answers), Your journey's `_settled` / `_shown`, `thirtySixChapterAnswersProvider`, as they stand.
- Produces:

```dart
// P/shell/game_session_gate.dart -- every existing parameter as it is, plus:
class GameSessionGate extends ConsumerStatefulWidget {
  const GameSessionGate({super.key, required this.sessionId, required this.reads, this.retryAlso = const [],
      this.live, required this.signedIn, required this.loading, required this.signIn,
      required this.error, required this.builder});
  /// What a write is marked under (markGameWriteLanded) and, by default, whose
  /// live events drop [reads]: a session's id -- or, for a screen whose reads
  /// are keyed by something else (a journey), that id, with [live] given.
  final String sessionId;
  /// What tells the gate the game has moved: each change drops [reads].
  /// Null: gameSessionLiveProvider(sessionId).
  final ProviderListenable<AsyncValue<void>>? live;
}

// P/shell/game_write_gate.dart
mixin GameWriteGates<T extends StatefulWidget> on State<T> {
  /// For a screen that is its own route and is never drawn again from above:
  /// call from the build that drew the re-read's data. Every gate of this
  /// screen is settled after that frame; called many times in a frame, it
  /// settles once; gone by then, nothing happens.
  void settleGatesAfterFrame();
}
```

**The gate's new rule.** `initState` invalidates nothing. It registers one post-frame callback which, if the gate is still mounted, drops `reads` and sets `_asked`. Until `_asked`, `build` draws `signIn` when signed out and otherwise `loading`, and does not call `builder`: no read is watched before it has been dropped, so a cold open asks once and a read is never `settled` before it was asked. The two `ref.listen` calls and the watch of the live stream stay in `build` from the first frame. The default branch keeps the literal `ref.watch(gameSessionLiveProvider(` in the file — `test/features/games/game_session_live_test.dart` requires it and is not edited; with `live` given, that is listened to and watched instead. Nothing else about `when`, `plain`, `watch`, `retry` or the flags changes.

**36 Questions, re-pointed.**
- The router: `_settleRepairLater` and `_settleScheduled` go; `if (_repair.written) settleGatesAfterFrame();`.
- The answers screen: `_settleLater` and `_settleScheduled` go the same way. It reads the router's provider again: `reads: [thirtySixChapterSnapshotProvider(sessionId)]`, `retryAlso: [currentRelationshipIdProvider, partnerNameProvider]`, `gate.when(thirtySixChapterSnapshotProvider(widget.sessionId), …)`, the removal's `rereading` is `thirtySixChapterRereading(container, widget.sessionId)`, and a removal that worked calls `refreshThirtySixChapter(container, sessionId)`. The file `thirty_six_chapter_answers.dart` is deleted.
- Your journey: builds `GameSessionGate(key: ValueKey(journeyId), sessionId: journeyId, live: gameSessionEventsProvider, reads: _readsOf(journeyId), retryAlso: [currentRelationshipIdProvider, partnerNameProvider], signedIn: true, …)` with its three reads nested in `gate.when`. `_settled`, `_shown`, the `initState` invalidation, its own `ref.listen(gameSessionEventsProvider, …)`, `_retry` and the hand-written loading and error branches go. `_ending`, `_away`, `_opening`, `onRouteResumed`, `_reread`, the two guards and Leave game stay; the end's re-read becomes `gameWriteLanded(container, journeyId, _readsOf(journeyId))`, and `_ending` clears in the innermost data callback once none of the three reads is `gameRereading`. Every `ref.watch(` stays above `GameSessionGate(` (the source scan in `game_session_live_test.dart` now covers this file). One accepted difference: the gate reads again on any change of the event stream, where the hand copy waited for a value.
- The three push guards added in 3b's final fix wave are not touched.

**Existing tests expected to move, and why.** No assertion about what is drawn or written changes anywhere.
1. `thirty_six_answers_journey_test.dart`, "a removal over the chapter's end whose re-reads both fail: one Try again, and the end is there to go back to": `stubRemove(then: () => calls.failReads = 2)` counted the answers' own read and the game's under it. There is now one read for both: `calls.failReads = 1`, and the title says "whose re-read fails". Every other line stands — one Try again, no second error screen on the way back, `closes.value == 1`.
2. A test that asserts, between opening a gate and the next pump, that a read has already been asked gains one `pump()`. Reading found none: both games' router tests open through helpers that settle (`pumpSession`, `pumpRouter`, `pumpOpener`), and `game_session_gate_test.dart`'s reopen test asserts `loading` after one pump, which still holds. If the run finds one, name it in the report with its line.
3. A count of chapter reads across "View answers" over a chapter's end, where one exists, moves by the copy that is gone (after a removal: one re-read, not two). Only the number moves.
4. No Truth or Dare test is expected to move. No test names `thirtySixChapterAnswersProvider`.

If any other Truth or Dare or 36 Questions test would need its assertion changed, stop and report it: that is the change being wrong. If Your journey cannot move onto the gate without that, leave Your journey as it is, keep the rest, and say why.

- [ ] **Step 1: Write the failing tests.**

```dart
// game_session_gate_test.dart
testWidgets('a second gate opened over a read another mounted gate watches builds with no exception', …);
// The probe that found it (3b final review, F4). Gate A settled on `first` (reads == 1). A second
// GameSessionGate over the same read is mounted beside it in the same scope. pump():
// tester.takeException() isNull; B draws 'loading'; A still draws 'one', never 'loading'.
// answer = 'two'; pumpAndSettle: each draws 'two'; reads == 2 (one read for the two gates).
testWidgets('the first frame asks for nothing: a cold open reads once', …);
// after pumpWidget and before any other pump: reads == 0 and 'loading' is drawn (the control);
// settled: 'one', reads == 1, builds > 0
testWidgets('a read is not settled before it was asked: the last visit\'s error is loading, not the error screen', …);
// visit 1 fails -> 'error'; away; fail = false; back -> first pump 'loading', 'error' findsNothing; settled -> 'one'
testWidgets('gone before its first frame ended: nothing is dropped and nothing throws', …);
// shown true then false with no pump between -> pump: takeException isNull, reads == 0
testWidgets('with a live stream of its own, its events drop the reads and the session\'s do not', …);
// live: a StreamProvider the test drives; add an event -> reads moves (the event landed);
// ControlledLive.fire() -> reads does not move

// game_write_gate_test.dart, in group('GameWriteGates')
testWidgets('settleGatesAfterFrame opens a written gate after the frame that drew the data', …);
// a probe State that is its own route: run -> written; rereading false; the build calls
// settleGatesAfterFrame() -> still quiet inside that build, open after the pump
testWidgets('called twice in one build it settles once', …);       // onChanged counted: 1
testWidgets('the screen gone before the frame ends: nothing throws', …);
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/platform/game_session_gate_test.dart test/features/games/platform/game_write_gate_test.dart` — Expected: the first test fails on the exception; the helper's tests do not compile. The third test passes before the change: show it failing against the mutation "the builder is called in the first frame".
- [ ] **Step 3: Change the gate and the mixin.**
- [ ] **Step 4: Run** `flutter test test/features/games/platform test/features/games/truth_or_dare test/features/games/game_session_live_test.dart` — Expected: all pass, no Truth or Dare test edited.
- [ ] **Step 5: Re-point 36 Questions,** one file at a time (the router, the answers screen, Your journey), running `flutter test test/features/games/thirty_six_questions` after each. Make the one edit of "Existing tests expected to move" 1 with the answers screen.
- [ ] **Step 6: Run** `flutter test test/features/games test/core/ui` — Expected: all pass; record the count (2475 plus the new tests). `grep -rn "thirtySixChapterAnswersProvider\|_settleRepairLater\|_settleLater" lib test` — Expected: no output. `git diff --stat 9b87b61a -- lib/features/games/truth_or_dare lib/features/games/this_or_that` — Expected: no output. Analyzer: no new issue. The report lists every existing test edited, with the reason.
- [ ] **Step 7: Commit.** `git commit -m "refactor(games): the session gate drops its reads after its first frame; the settle-after-frame helper and Your journey move onto the platform (platform phase 4a, task 1)"`

---

### Task 2: What a board game needs from the platform

Additive. Snakes and Ladders (phase 4b) uses both pieces.

**Files:**
- Create: `P/feel/game_tile_paint.dart`
- Modify: `P/feel/game_feedback.dart`
- Test: `test/features/games/platform/game_tile_test.dart`, `game_feedback_test.dart` (add)
- Modify (tests, moved off `word_hunt`): `test/features/games/platform/games_hub_test.dart` (the four tests at `:275`, `:415`, about `:505` — "landingAction would say…" — and `:819`), `legacy_game_controller_test.dart` (`:143`, `:162`), `legacy_game_opener_test.dart`

**Interfaces:**
- Consumes: `GameTile`'s defaults and `GameTile.lean`; `GameFeedback.fire`; `gamePrefsProvider`, `hapticsProvider`.
- Produces:

```dart
// P/feel/game_tile_paint.dart
/// A GameTile's two flat shapes, on a canvas: for a board of many tiles
/// drawn by one painter. [face] is where the face sits unpressed; the shadow
/// is [face] moved right by depth * GameTile.lean and down by depth.
/// [pressed] from 0 to 1 moves the face that share of the way onto its shadow.
void paintGameTile(Canvas canvas, Rect face, {Color color = GameTheme.tile,
    Color shadowColor = GameTheme.tileShadow, double radius = 12, double depth = 5, double pressed = 0});

// P/feel/game_feedback.dart
class GameFeedback {
  /// One step of something continuous under a finger: a letter crossed, a
  /// cell walked. Felt, never heard; follows the Vibration switch.
  void tick();          // haptics.selection() when prefs.haptics
}
```

The moved tests: `paint_ball` stands for "a game the shell has not redrawn" — this programme never ports it (spec §1), it keeps its `LegacyGameController`, and the chat's routing sends it to `paintBallLobby` with the relationship in the path, as it sent Word Hunt to `wordHuntGame`. In each named test `'word_hunt'` becomes `'paint_ball'`, `'Word Hunt'` becomes `'Paint Ball'`, the stand-in route becomes `paintBallLobby` (`/stand-in/paint-ball/:relationshipId`), and the comments say why. No assertion changes shape. If a hub test behaves differently for a coming-soon game with a session in progress, stop and report: such a session must stay reachable.

- [ ] **Step 1: Write the failing tests.**

```dart
// game_tile_test.dart
test('a painted tile is two flat rounded rectangles: the shadow, then the face', …);
// a recording of the canvas: shadow rrect at face.shift(Offset(depth * GameTile.lean, depth)) in
// shadowColor, then the face in color; nothing else is called (no saveLayer, no clip, no blur)
test('pressed, the face sits on its shadow', …);          // pressed 1 -> the face's rect is the shadow's
testWidgets('a painted tile and a GameTile of the same size put their face and shadow in the same places', …);
// rects compared, radius 12 depth 5

// game_feedback_test.dart
test('a tick is felt and not heard', …);                   // FakeHaptics.selectionCount 1; the recording sound service empty
test('a tick follows the Vibration switch', …);            // haptics off -> 0; control: on -> 1
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/platform/game_tile_test.dart test/features/games/platform/game_feedback_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement** the painter and `tick`.
- [ ] **Step 4: Move the tests** off `word_hunt`, by hand. `grep -n "word_hunt\|Word Hunt\|wordHunt" test/features/games/platform/games_hub_test.dart test/features/games/platform/legacy_game_controller_test.dart test/features/games/platform/legacy_game_opener_test.dart` — Expected: only `games_hub_test.dart`'s `opened:gameLanding:word_hunt` line (a launch card opening its landing page, which stays true).
- [ ] **Step 5: Run** `flutter test test/features/games/platform` then `flutter test test/features/games test/core/ui` — Expected: all pass. `grep -rnE "[0-9)]\.(w|h|r|sp)\b" lib/features/games/platform; grep -rnE "MaskFilter|saveLayer|BackdropFilter|ImageFilter|Opacity\(" lib/features/games/platform` — Expected: no output.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): a tile painted on a canvas and a vibration-only tick; the not-yet-redrawn tests stand on Paint Ball (platform phase 4a, task 2)"`

---

### Task 3: One read of a hunt, and what it means

No widget. Everything a screen decides is decided here, from data, and tested as tables.

**Files:**
- Create: `W/domain/word_hunt_state.dart`, `W/domain/word_hunt_strings.dart`, `W/presentation/word_hunt_calls.dart`
- Test: `T/word_hunt_state_test.dart`, `T/word_hunt_calls_test.dart`; `T/support/word_hunt_fakes.dart`

**Interfaces:**
- Consumes: `WordHuntSession`, `WordHuntStatus`, `WordHuntCell`, `WordHuntApiError` (models); `WordHuntGateway`, `wordHuntGatewayProvider`, `wordHuntClientProvider`; `GameLandingState`, `GameStrings`; `gameWriteLanded`, `gameRereading` (the gate's file).
- Produces:

```dart
// W/domain/word_hunt_state.dart
abstract final class WordHuntTiming {
  static const Duration attemptLimit = Duration(minutes: 10);    // only when the payload carries no deadline
  static const Duration lastMinute = Duration(seconds: 60);
  static const Duration missShown = Duration(milliseconds: 700); // a state: never through GameMotion.of
  static const Duration foundBeat = Duration(milliseconds: 900); // a movement: through GameMotion.of
  static const Duration guessSpacing = Duration(milliseconds: 350);
  static const int limiterResends = 2;
  static const Duration overRetry = Duration(seconds: 5);
  static const Duration waitPoll = Duration(seconds: 30);
  static const int tieMs = 1000;
  static const int pastHunts = 20;
}

@immutable
class WordHuntReading {
  const WordHuntReading({required this.session, required this.sinceArrival});
  /// Null: no such hunt for this player.
  final WordHuntSession? session;
  /// Time since this reply landed on the phone.
  final Duration Function() sinceArrival;
}

@immutable
class WordHuntStanding {
  const WordHuntStanding({this.relationshipId, this.partnerId, this.open, this.lastFinishedId});
  final String? relationshipId;
  final String? partnerId;
  final WordHuntReading? open;       // the couple's invited or active hunt
  final String? lastFinishedId;      // the newest completed hunt's session
}

@immutable
class WordHuntPastHunt {
  const WordHuntPastHunt({required this.sessionId, required this.completedAt});
  final String sessionId;
  final DateTime completedAt;
}

enum WordHuntStepKind { notFound, invitationSent, invitation, endedUnplayed, start, notSetUp, hunt, waiting, result }
WordHuntStepKind wordHuntStepFor(WordHuntSession? session);

/// The viewer's outcome: didNotPlay when they never started (the payload
/// then carries no my_status, which the model reads as inProgress).
WordHuntStatus wordHuntMyOutcome(WordHuntSession session);
/// partnerStatus, or didNotPlay when it is withheld on a finished hunt.
WordHuntStatus wordHuntPartnerOutcome(WordHuntSession session);

GameLandingState wordHuntLandingState(WordHuntStanding standing, {String? partnerName});
String wordHuntHeadline(WordHuntSession session, {String? partnerName});
String wordHuntOutcomeLabel(WordHuntStatus outcome, int? elapsedMs);
bool wordHuntWithinASecond(WordHuntSession session);
String wordHuntTimeLabel(int ms);

/// (serverObservedAt - myStartedAt, never negative) + sinceArrival. Null
/// before Start and once the attempt is over.
Duration? wordHuntElapsed(WordHuntSession session, Duration sinceArrival);
/// (myDeadlineAt, or myStartedAt + attemptLimit) - serverObservedAt -
/// sinceArrival, never negative. Null where wordHuntElapsed is.
Duration? wordHuntRemaining(WordHuntSession session, Duration sinceArrival);
/// What the clock shows: Time and the elapsed m:ss; in the last minute,
/// Time left and the remaining m:ss; over at zero. Null where there is no clock.
({String caption, String label, bool over})? wordHuntClockFace(WordHuntSession session, Duration sinceArrival);

/// [reply] would walk the hunt backwards from [current]: an attempt over
/// that it shows running, a hunt both-terminal or over that it shows open.
bool wordHuntReplyIsBehind(WordHuntSession current, WordHuntSession reply);
/// The server says the hunt is not where the screen thinks it is.
bool wordHuntRefusalIsNews(String code);

// W/domain/word_hunt_strings.dart
abstract final class WordHuntStrings { … }        // "The words", name for name

// W/presentation/word_hunt_calls.dart
/// Who is signed in at the moment it is called. The one identity read in Word Hunt.
final wordHuntSignedInNowProvider = Provider<String? Function()>(…);   // () => client.auth.currentUser?.id
/// Stamps a reply with when it landed: a clock started now.
final wordHuntStampProvider = Provider<WordHuntReading Function(WordHuntSession? session)>(…);

@immutable
class WordHuntCouple { const WordHuntCouple({required this.relationshipId, required this.partnerId}); … }
/// The active relationship of [userId] and the other member of it. Null: none.
final wordHuntCoupleProvider = FutureProvider.family<WordHuntCouple?, String>(…);
/// profiles.display_name of [partnerId], trimmed; null when empty or absent.
final wordHuntPartnerNameProvider = FutureProvider.family<String?, String>(…);

/// One hunt, as the server sends it to whoever is signed in. NOT_FOUND and
/// FORBIDDEN are a reading with no session; anything else that fails, fails.
/// A reply handed by wordHuntWriteLanded is returned instead of asking.
final wordHuntReadingProvider = FutureProvider.family<WordHuntReading, String>(…);

/// A write of the player's worked. The gate is told first. With [reply]: it
/// becomes the read's value at once, with no call -- unless the read
/// already shows a later state (wordHuntReplyIsBehind), when the hunt is read
/// again instead; and when a read was in flight, one more read follows the
/// reply. Without: the hunt is read again. The standing is dropped either way.
void wordHuntWriteLanded(ProviderContainer container, String sessionId, {WordHuntReading? reply});
/// Still being read again after a write: only data settles it.
bool wordHuntRereading(ProviderContainer container, String sessionId);
/// A refresh the player did not cause: drops the read, unless one is in
/// flight. Marks nothing, so one that fails keeps the screen.
void wordHuntReadAgain(ProviderContainer container, String sessionId);

/// The couple's completed hunts, newest first.
final wordHuntPastHuntsReaderProvider =
    Provider<Future<List<WordHuntPastHunt>> Function(String relationshipId, {int limit})>(…);
/// For the Past games sheet: read each time it opens.
final wordHuntPastHuntsProvider = FutureProvider.autoDispose<List<WordHuntPastHunt>>(…);
/// Where the couple stands, for [account] (wordHuntSignedInNowProvider at the
/// moment it is watched; null: nobody).
final wordHuntStandingProvider = FutureProvider.family<WordHuntStanding, String?>(…);
/// The landing page's Join failed for this session: its invitation opens
/// with the failure line showing, and clears this.
final wordHuntJoinFailedProvider = StateProvider.family<bool, String>((ref, sessionId) => false);

class WordHuntNeedsRelationship implements Exception { const WordHuntNeedsRelationship(); }
class WordHuntTooManyGames implements Exception { const WordHuntTooManyGames(); }      // RATE_LIMITED on create
/// Creates a hunt for the couple of whoever is signed in now -- or returns the
/// one already open: the server allows one. The idempotency key
/// ('word_hunt:<relationship>:<uuid>') is kept across a failure, dropped on
/// success, and made anew for another relationship. Drops the standing.
Future<({String relationshipId, String sessionId})> createWordHunt(ProviderContainer container);
/// tooManyGames, GameStrings.needsRelationship, or GameStrings.couldNotStart.
String wordHuntStartFailureText(Object error);
```

How the pieces work, where the signature leaves a choice:
- **The handed reply.** A plain holder behind a provider (a map by session id; not a `StateProvider`: a provider may not write another while it builds). `wordHuntWriteLanded` puts the reply in, calls `gameWriteLanded(container, sessionId, [wordHuntReadingProvider(sessionId)])`, then reads the provider through the container at once, so the holder is empty when it returns. The provider's body is not `async`: it returns the held reading as a value (the provider is then data with no loading in between) or the gateway's future.
- **The standing** reads the couple for its account, then `gateway.getActiveSession`, then one past hunt. `FORBIDDEN` from the server is no couple. The past-hunts reader asks `game_sessions` for `id, completed_at` where `relationship_id` is the couple's, `game_type` is `word_hunt` and `status` is `completed`, by `completed_at` descending, limited.
- **`wordHuntRefusalIsNews`** is true for `GAME_IN_PROGRESS`, `SESSION_EXPIRED`, `GAME_OVER`, `NOT_STARTED`, `NOT_FOUND`, `FORBIDDEN`; false for every other code, `RATE_LIMITED`, `UNAUTHORIZED`, `INVALID_INPUT`, `NO_PUZZLE` and `UNKNOWN` among them.

`T/support/word_hunt_fakes.dart`: `wordHuntPayload({…})` builds the server's JSON by what has happened (status, who sent it, whether the viewer started, each outcome and time, seconds since Start, whether there is a puzzle), with the keys ABSENT that the server withholds; `wordHuntSession({…})` parses it; `FakeWordHuntGateway implements WordHuntGateway` answers from a payload the test may change between calls, records every call by name in `calls`, holds a call on a `Completer` the test hands it, and fails the next call of a given name with a given error; `wordHuntOverrides({required gateway, String? signedIn = 'me', String? partnerName = 'Ama', ControlledLive? live, Duration Function()? clock})` gives the gateway, `wordHuntSignedInNowProvider` (a closure over a value the test may change), the couple, the partner's name, the stamp and the live stream. It does not override `wordHuntReadingProvider` or `wordHuntStandingProvider`: their bodies stay under test.

- [ ] **Step 1: Write the failing tests.**

```dart
// word_hunt_state_test.dart
test('the step, from the payload alone', …);
// one row per line of the step table, and: completed -> result; abandoned with my attempt -> result;
// abandoned, the partner played and I never started -> result; an unknown status -> notFound
test('who sent the invitation is read from the payload, never from the phone', …);
// initiator 'a', partner_id 'b' -> invitationSent; initiator 'a', partner_id 'a' -> invitation
test('an invitation that ended is not a lost game', …);
// abandoned, no attempts -> endedUnplayed; control: abandoned with my gave_up -> result
test('a hunt with no puzzle is told before Start, and after it', …);
// active, not started, no word_length -> notSetUp; started, in progress, no grid -> notSetUp;
// control: with a puzzle -> start, hunt
test('my outcome is did-not-play when I never started', …);
test('the landing state', …);                    // one row per line of the landing table
test('an open hunt that reads over is no open hunt', …);         // -> finished, its id
test('the captions and sentences name the partner, or say your partner', …);
// captionInvited(null) 'Your partner started a hunt'; sentBody(null) contains 'your partner';
// waitLine('Ama'); stopBody(null); never 'Partner ' at a sentence's start but 'Your partner'
test('the headline never ranks and never says both', …);
// the four rows, each with a named and an unknown partner; then for every pairing of outcomes and
// times (the list asserted non-empty): none of beat, won, lost, quicker, faster, slower, first, both
test('a surrender and a timeout read the same', …);                // label and headline equal
test('within a second, and only when each found it', …);          // 999 true; 1000 false; one null false
test('the time label', …);     // 0 '0.0s'; 24349 '24.3s'; 59999 '59.9s'; 60000 '1m 00s'; 324700 '5m 24s'
test('the clock is seeded from the server pair, never the device clock', …);
// started 12:00:00, observed 12:00:30, sinceArrival 5 s -> elapsed 35 s
test('a server_observed_at before started_at clamps to zero', …);
test('an attempt that is over has no clock', …);                   // elapsed, remaining, face all null
test('remaining counts down from the deadline and never below zero', …);
test('the clock\'s face', …);
// remaining 61 s -> (Time, '8:59', over false); 60 s -> (Time left, '1:00'); 0 -> (Time left, '0:00', over true)
test('a reply that would walk the hunt backwards is behind', …);
// current mine found / reply in progress -> true; current both-terminal / reply not -> true;
// current over / reply active -> true; control: reply further on, or equal -> false
test('a refusal that is news', …);                 // every code of word_hunt_error, each with its answer
test('where the word was, said for a screen reader', …);
```

```dart
// word_hunt_calls_test.dart -- a ProviderContainer, the fake gateway, the production providers
test('the read asks the server and stamps when the reply landed', …);
test('no such hunt, or no access, is an answer, not a failure', …);     // NOT_FOUND, FORBIDDEN -> session null; control: UNKNOWN throws
test('a handed reply is the next value, with no second read', …);       // gateway.calls unchanged; the value is data at once, never loading
test('a handed reply is taken at once: the next drop asks the server', …);
test('handing a reply tells the gate a write landed', …);               // gameWriteLandedProvider(sessionId) + 1
test('a read in flight when a reply is handed cannot replace it, and the hunt is asked for once more', …);
// a getState held; a reply handed -> the reply shows; the held read completes -> still the reply;
// then one more getState is made, and its answer is the value
test('a reply that is behind is not installed: the hunt is marked and read again', …);
test('a refresh nobody caused marks nothing, and asks nothing while a read is in flight', …);
test('the standing: the open hunt and the newest finished one', …);
test('the standing is kept per account: a second account never meets the first\'s', …);
// Review Focus 6: read for 'a'; the signed-in value becomes 'b'; the standing watched for 'b' is
// loading, then b's; the couple was asked for 'b'
test('nobody signed in, or no couple: an empty standing, and the server is not asked', …);   // control: with a couple it is
test('past hunts: finished Word Hunts of this couple, newest first, limited', …);   // the query's table, three filters, order and limit
test('the Past games read is made again each time it is listened to', …);
test('creating holds its key across a failure and drops it on success', …);   // same key twice, then a new one
test('the hourly limit is its own failure, in the game\'s words', …);          // RATE_LIMITED -> WordHuntTooManyGames -> tooManyGames
test('with no relationship nothing is created', …);
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/word_hunt` — Expected: compile errors.
- [ ] **Step 3: Implement** the three files.
- [ ] **Step 4: Run** `flutter test test/features/games/word_hunt` then `flutter test test/features/games test/core/ui` — Expected: all pass. `grep -rn "currentUser\b" lib/features/games/word_hunt/presentation/word_hunt_calls.dart` — Expected: one line, inside `wordHuntSignedInNowProvider`.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): one read of a Word Hunt and what it means: the step, the standing, the clock and the words (platform phase 4a, task 3)"`

---

### Task 4: The board in tiles

The game. Built to "The board" above, in a new file; the old board and its tests are not touched until Task 9.

**Files:**
- Create: `W/presentation/widgets/word_hunt_tile_board.dart`, `W/presentation/widgets/word_hunt_sample.dart`
- Test: `T/word_hunt_board_test.dart`, `T/word_hunt_board_golden_test.dart`; pictures in `T/goldens/`

**Interfaces:**
- Consumes: `paintGameTile`, `GameFeedback.tick`, `gameFeedbackProvider`, `GameBurst`, `GameMotion`; `WordHuntSelection`, `WordHuntCell`; `WordHuntTiming.missShown`; `WordHuntStrings`.
- Produces:

```dart
// word_hunt_tile_board.dart
enum WordHuntTileLook { plain, selected, missed, word }
WordHuntTileLook wordHuntTileLook(WordHuntCell cell, {List<WordHuntCell>? dragging,
    List<WordHuntCell>? sent, List<WordHuntCell>? missed, List<WordHuntCell>? word});

class WordHuntTileBoard extends ConsumerStatefulWidget {
  const WordHuntTileBoard({super.key, required this.grid, required this.wordLength, this.onGuess,
      this.sent, this.missed, this.misses = 0, this.word, this.wordText, this.celebrate = 0});
  final List<String> grid;                       // ten strings of ten letters
  final int wordLength;                          // a selection stops at this length
  /// A released selection of two cells or more. Null: no touch, no cell nodes.
  final ValueChanged<List<WordHuntCell>>? onGuess;
  final List<WordHuntCell>? sent;                // the last released guess not yet answered
  final List<WordHuntCell>? missed;              // marked each time [misses] goes up
  final int misses;
  final List<WordHuntCell>? word;                // the word's cells
  final String? wordText;                        // for placementLabel, with [word]
  final int celebrate;                           // raise to play the burst over [word]
  @visibleForTesting
  static int debugLetterLayouts = 0;
}

// word_hunt_sample.dart
/// A still 4x4 of tiles -- rows 'LQTA', 'BOKR', 'MSVP', 'DXNE' -- with LOVE on
/// the diagonal from the top left, in the selected look. Takes no touch; one
/// node for a screen reader, labelled 'A sample grid with the word LOVE marked.'
class WordHuntSample extends StatelessWidget { const WordHuntSample({super.key, this.side = 168}); }
```

- [ ] **Step 1: Write the failing tests.**

```dart
// word_hunt_board_test.dart
test('the look of a tile: the word, then the selection, then a miss', …);          // the precedence table
test('the ink is readable on every face', …);                                     // contrast(tileInk, each of the four) >= 4.5
testWidgets('a horizontal drag hands over the cells it crossed', …);
testWidgets('a diagonal drag makes a diagonal path', …);
testWidgets('a drag longer than the word stops at the word\'s length', …);
testWidgets('a single tap and release is not a guess', …);
testWidgets('with no onGuess the board ignores drags', …);                        // control: with one, the same drag is handed over
testWidgets('a drag in progress is drawn selected: yellow, and sitting on its shadow', …);
// paints: for a crossed cell an rrect of 0xFFFFC53D at the pressed place; for its neighbour, white at the raised place
testWidgets('the guess handed back as sent stays drawn selected', …);
testWidgets('a miss is marked grey for 700 ms and then plain, with motion', …);
// misses 0 -> 1: grey at once; pump 699 ms still grey; after 700 ms + GameMotion.settle: white; missAnnounced was announced
testWidgets('a miss still shows under reduce motion', …);
// D13: reduce motion; grey at once and at 699 ms; plain at 700 ms with no frame pending. Control: before misses moved, white
testWidgets('the same cells missed twice are marked twice', …);
testWidgets('the word is drawn green, and the burst plays once when asked', …);    // celebrate 0 -> 1: frames pending, then none
testWidgets('under reduce motion a find moves nothing', …);                       // green; hasRunningAnimations false
testWidgets('a selection begins with a tap sound; each further letter is a tick, once', …);
// a recording feedback: [tap] on the first cell; across four more cells: four ticks, however many moves were sent
testWidgets('with Vibration off nothing ticks', …);                               // control: on, it does
testWidgets('the letters are laid out once per size, not once per paint', …);
// D19: after the first frame debugLetterLayouts <= the grid's distinct letters; a five-cell drag: unchanged
testWidgets('every cell is a node with its letter, row and column, and can be tapped by a screen reader', …);
// 100 nodes (the count asserted); performAction(tap) on the first letter then the last of a word hands the cells over
testWidgets('tapping the first letter again clears it', …);
testWidgets('the board that takes no touch is one node that says where the word was', …);   // and no cell nodes
testWidgets('at 296 wide the board is whole and square', …);                      // Review Focus 7: no overflow; ten whole faces across
testWidgets('the sample is still, and says what it shows', …);
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/word_hunt/word_hunt_board_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement** the board and the sample to "The board".
- [ ] **Step 4: Run** the file — Expected: pass.
- [ ] **Step 5: The pictures.** `word_hunt_board_golden_test.dart`, the board on the game's backdrop under the header's height: `board.small.png` (320×568), `board.phone.png` (375×812), `board.wide.png` (430×932), each mid-drag across a five-letter diagonal; at phone also `board_miss.phone.png`, `board_found.phone.png`, `sample.phone.png`. Generate (`--update-goldens`, this file only) and **open every one**. Write down, plainly, what falls short at 320 — the tiles are 24.9 px with 15.4 px letters — for the owner to judge against decision 11's reversal.
- [ ] **Step 6: Run** `flutter test test/features/games test/core/ui` — Expected: all pass, the old `word_hunt_board_test.dart` and `word_hunt_golden_test.dart` among them, unedited. `grep -nE "HapticFeedback|MaskFilter|saveLayer|Opacity\(|[0-9)]\.(w|h|r|sp)\b" lib/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart lib/features/games/word_hunt/presentation/widgets/word_hunt_sample.dart` — Expected: no output.
- [ ] **Step 7: Commit.** `git commit -m "feat(games): Word Hunt's board in white tiles, on one canvas (platform phase 4a, task 4)"`

---

### Task 5: The controller, the landing page, the catalogue, and Past games

After this the hub opens Word Hunt's own landing page. Until Task 9, what it opens is still the old screen, on a branch nobody runs.

**Files:**
- Create: `W/word_hunt_game.dart`, `W/presentation/widgets/word_hunt_past_games_sheet.dart`
- Modify: `P/games_catalogue.dart` (the `word_hunt` entry becomes `wordHuntGame`; `_launch` stays for Snakes and Ladders)
- Test: `T/word_hunt_controller_test.dart`, `T/word_hunt_past_games_test.dart`; `T/support/word_hunt_landing_support.dart`; `test/features/games/platform/games_hub_golden_test.dart` (pictures regenerated: the tagline on Word Hunt's card)

**Interfaces:**
- Consumes: Task 3's providers and functions; `WordHuntSample`; `GameController`, `GameDefinition`, `GameEntry`; `gameSessionEventsProvider`, `gameSessionLiveProvider`; `gameMaterialTheme`; `MyDateFormat`.
- Produces:

```dart
// W/word_hunt_game.dart
const GameTheme wordHuntTheme = GameTheme(primary: GameColors.wordHunt);

final GameDefinition wordHuntGame = GameDefinition(
  gameType: 'word_hunt',
  title: gameTypeDisplayName('word_hunt'),
  collectionLabel: 'Arcade',
  tagline: WordHuntStrings.tagline,
  theme: wordHuntTheme,
  icon: gameGlyphFor('word_hunt'),
  heroBuilder: (context, theme) => const WordHuntSample(),
  howToPlay: WordHuntStrings.howToPlay,
  controller: const WordHuntController(),
  numberedRows: false,
);

class WordHuntController extends GameController {
  const WordHuntController();
  // watchLanding, onResume, onPrimary, entries, openSession
}

// word_hunt_past_games_sheet.dart
/// The couple's finished hunts, in the game's dark theme, over [context]'s
/// page. A row closes the sheet, then calls [onOpen] with its session.
Future<void> showWordHuntPastGames(BuildContext context, {required void Function(String sessionId) onOpen});
```

The controller, in 36 Questions' controller's shape (`thirty_six_game.dart:56-150`), with these differences:
- **`watchLanding`** watches `wordHuntStandingProvider(ref.read(wordHuntSignedInNowProvider)())`. Opened with a standing already cached, it drops the family after its first frame, never in build. A session event (`gameSessionEventsProvider`) and a live event of the open hunt drop it. A read in flight that knows nothing is `loading`; a failed read that knows nothing is `fresh` (Play then creates, and the server returns the open hunt if there is one). The partner's name is watched by the standing's `partnerId`, never waited for.
- **`onResume`** drops the standing, and a couple or name read that failed.
- **`onPrimary`** branches on the status, never the id. `fresh`, `finished`: `createWordHunt`, then open; a failure is a SnackBar of `wordHuntStartFailureText` through the messenger taken before the first await. `invited`: `gateway.acceptSession`, then open either way — a refusal that is news is not a failure; any other failure sets `wordHuntJoinFailedProvider(sessionId)`. `yourTurn`, `waiting`: open. `loading`, `comingSoon`: nothing.
- **`entries`**: `seeLastHunt` when the standing has a `lastFinishedId` (opens that session), then `pastGames` when it has one (the sheet; a row opens its session). Each tap uses the page's context, completes once the push has begun, and opens nothing while the standing is being read with nothing known.
- **`openSession`** reads the couple of whoever is signed in now, then `unawaited(context.pushNamed('wordHuntGame', pathParameters: {'relationshipId': …}, queryParameters: {'session': sessionId}))`. No couple: a SnackBar of `GameStrings.needsRelationship`; a read that fails: `GameStrings.couldNotStart`.

The sheet: `showModalBottomSheet` built as `showGameHowToPlay` builds its own (`gameMaterialTheme(context, wordHuntTheme)`, ground colour, the same shape), watching `wordHuntPastHuntsProvider`. Loading: a `GameWaitingMark`. Empty: `pastGamesEmpty`. Failed: `pastGamesFailed` with Try again, which reads again. Rows: at least 56 px high, the date line, a chevron, `Semantics(container: true, button: true, excludeSemantics: true, label: pastHuntLabel(date), onTap: …)`. Two taps on rows open one hunt.

- [ ] **Step 1: Write the failing tests.**

```dart
// word_hunt_controller_test.dart -- the landing page itself (GameLandingPage for 'word_hunt'), on a router host
testWidgets('nothing open and nothing finished: Play, and no rows', …);
testWidgets('their invitation: Join, and the caption names them', …);
testWidgets('an unknown partner: Your partner started a hunt', …);                 // Review Focus 8
testWidgets('my invitation: Waiting for Ama, Invitation sent, and Open game', …);
testWidgets('accepted and not started, or hunting: Your turn, with its caption', …);
testWidgets('finished first: Waiting for Ama, You found it, and Open game', …);
testWidgets('the last hunt finished: Play again, with See the last hunt first and Past games after', …);
testWidgets('See the last hunt is offered while a new hunt is open too', …);       // decision 28
testWidgets('Play creates a hunt and opens it, with no question asked', …);       // calls: createSession once; opened:wordHuntGame with ?session=
testWidgets('two taps on Play create one hunt', …);
// Review Focus 12: the page's onPrimary called twice in one frame; mutation: without the page's runOnce, two
testWidgets('Play at the hourly limit says so in the game\'s words, and the next tap asks again', …);   // Review Focus 10
testWidgets('a failed Play keeps its key: the next Play is the same request', …);
testWidgets('Join accepts and opens the hunt', …);
testWidgets('a Join that fails opens the invitation with its failure flagged', …); // wordHuntJoinFailedProvider(s) true
testWidgets('a Join the server refuses because the hunt moved opens it, with nothing flagged', …);
testWidgets('a start and an open complete once navigation has begun', …);          // the pushed route never pops; the future completes
testWidgets('opened a second time in the same app run, the page reads where the couple stands again', …);
// Review Focus 1: one container; getActiveSession calls 1 -> 2; the first page's state never shown as the second's final
testWidgets('coming back to the page reads again', …);
testWidgets('a session event that landed reads again', …);                         // first: the call count moved
testWidgets('a second account on the same phone meets its own standing', …);       // Review Focus 6
testWidgets('a failed read is Play, not a dead button, and Play then opens the open hunt', …);
testWidgets('rows open nothing while the standing is being read with nothing known', …);
test('the definition: the tagline, six rules, no row numbers, and a hero', …);

// word_hunt_past_games_test.dart
testWidgets('lists the finished hunts by date, newest first', …);                  // dates fixed at 12:00 UTC; the rows asserted non-empty
testWidgets('a row closes the sheet and opens that hunt', …);
testWidgets('two taps on rows open one hunt', …);                                  // the row handler called twice
testWidgets('opened a second time in the same app run, it reads again', …);        // Review Focus 1
testWidgets('nothing finished yet says so', …);
testWidgets('a read that fails says so, and Try again reads', …);
testWidgets('the sheet is readable in a light app', …);                            // Review Focus 13: expectDialogReadable under AppTheme.lightTheme
testWidgets('each row is one control for a screen reader, and can be activated', …);
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/word_hunt/word_hunt_controller_test.dart test/features/games/word_hunt/word_hunt_past_games_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement** the definition, the controller and the sheet; swap the catalogue entry.
- [ ] **Step 4: Run** the two files, then `flutter test test/features/games/platform`. Expected: all pass except hub pictures that show Word Hunt's card. Regenerate those (`--update-goldens`, `games_hub_golden_test.dart` only), **open each**, and confirm the only change is the tagline line.
- [ ] **Step 5: Run** `flutter test test/features/games test/core/ui` — Expected: all pass.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): Word Hunt's landing page, its controller and Past games (platform phase 4a, task 5)"`

---

### Task 6: The game's frame, the invitation and Start

The screens are built standalone, on a reading handed to them. A test host stands where the router will: a real `GameSessionGate` over the real `wordHuntReadingProvider`, with the fake gateway and a `ControlledLive`.

**Files:**
- Create: `W/presentation/widgets/word_hunt_game_ui.dart`, `W/presentation/screens/word_hunt_invitation_screen.dart`, `W/presentation/screens/word_hunt_start_screen.dart`
- Test: `T/word_hunt_invitation_test.dart`, `T/word_hunt_start_test.dart`; `T/support/word_hunt_host.dart`

**Interfaces:**
- Consumes: `wordHuntGame`, `wordHuntTheme`; `WordHuntReading`, `wordHuntWriteLanded`, `wordHuntRereading`, `wordHuntRefusalIsNews`, `wordHuntStampProvider`, `wordHuntJoinFailedProvider`; `WordHuntSample`; `GameScaffold`, `GameWriteGates`, `GameWriteStatus`, `GameMessage`, `GameWaitingMark`, `GamePrimaryButton`, `GameSecondaryButton`, `GameCoach`, `GameCoachReplay`, `gameCoachStoreProvider`, `GameLeaveScope`, `showGameSettingsSheet`, `showGameHowToPlay`, `leaveGameByItsRoute`.
- Produces:

```dart
// word_hunt_game_ui.dart
/// Every Word Hunt screen's frame: the shell, in green. The gear opens the
/// settings for wordHuntGame, with Leave game when a GameLeaveScope is above
/// (read when the gear is tapped, as ThirtySixScaffold does). [scrolls]: the
/// body scrolls, centred when it fits; false for the hunt, whose board must
/// not scroll under a drag.
class WordHuntScaffold extends StatelessWidget {
  const WordHuntScaffold({super.key, required this.child, this.title = 'Word Hunt', this.subtitle,
      this.onBack, this.onHowToPlay, this.bottom, this.scrolls = true});
}
class WordHuntStatusScreen extends StatelessWidget {
  const WordHuntStatusScreen({super.key, required this.icon, required this.title, this.message,
      this.actionLabel, this.onAction, this.busy = false});
}
class WordHuntLoadingScreen extends StatelessWidget { const WordHuntLoadingScreen({super.key}); }

// word_hunt_invitation_screen.dart
class WordHuntInvitationScreen extends ConsumerStatefulWidget {
  const WordHuntInvitationScreen({super.key, required this.reading, required this.sent, this.partnerName});
  final WordHuntReading reading;      // session is not null
  final bool sent;                    // true: the viewer sent it
  final String? partnerName;
}

// word_hunt_start_screen.dart
class WordHuntStartScreen extends ConsumerStatefulWidget {
  const WordHuntStartScreen({super.key, required this.reading});
}

// T/support/word_hunt_host.dart
/// A step screen under the gate, as the router will hold it: read, re-read
/// on the live stream, loading 'loading', error 'error' with Try again.
Future<void> pumpWordHuntStep(WidgetTester tester, {required List<Override> overrides,
    required Widget Function(WordHuntReading reading) step, String sessionId = 's1', Size size = phone,
    bool reduceMotion = true, double textScale = 1, ThemeData? theme});
```

**The invitation.** Sent: a `GameWaitingMark`, `sentTitle`, `sentBody`, and Cancel invitation (secondary). Received: `invitationTitle`, `invitationBody`, Join the hunt (primary), Not now (secondary). One `GameWriteGate` per write, `rereading: () => wordHuntRereading(container, sessionId)`; while either is quiet neither button takes a tap. Above the buttons, `GameWriteStatus` with `joinFailed` for Join and `GameStrings.notThrough` for the others. Opened with `wordHuntJoinFailedProvider(sessionId)` true, `joinFailed` shows from the first frame and the flag is cleared after it.
- Join: `gateway.acceptSession`; then `wordHuntWriteLanded(container, sessionId)`.
- Not now and Cancel invitation: `gateway.declineSession`; then `leaveGameByItsRoute(context, reread: () => wordHuntWriteLanded(container, sessionId))` — back by the game's own route, or with nowhere to go back to the hunt is read again and shows that it ended. The standing is dropped before leaving.
- In all three a refusal that is news is caught inside the write, which then counts as landed: the hunt is read again and nothing is said (Cancel after the partner joined shows Start).

**Start.** `startTitle(wordLength)`, the `WordHuntSample`, `startBody`, `startClock`, and Start (primary), under a `GameCoach(gameType: 'word_hunt', steps: …)` whose first two steps point at the sample and the third at Start. `GameCoachReplay`: How to play in the gear replays it. Start: `gateway.start`, the reply stamped as it lands, the tutorial marked seen, `GameEvent.tap`; then `wordHuntWriteLanded(container, sessionId, reply: reading)` — the hunt is drawn from Start's own reply. A refusal that is news: landed with no reply. Any other failure: `startFailed`.

- [ ] **Step 1: Write the failing tests.**

```dart
// word_hunt_invitation_test.dart
testWidgets('their invitation: who started it, Join the hunt and Not now', …);
testWidgets('my invitation: waiting for them, and Cancel invitation alone', …);     // Join findsNothing; control: on theirs it is found
testWidgets('an unknown partner is your partner in both', …);
testWidgets('Join that fails says so in place, re-reads nothing, and works again', …);        // rule 1: getState calls unchanged
testWidgets('Join that worked keeps the buttons quiet until the hunt is back with data', …);  // rule 2: the re-read held on a Completer
testWidgets('Join that worked, and the re-read fails: the error with Try again', …);          // rule 3
testWidgets('Join that worked and the invitation is shown again: Join takes a tap again', …); // rule 4
testWidgets('two taps on Join join once', …);              // the handler called twice; mutation: without the gate, two
testWidgets('Join when the hunt has moved reads it again and says nothing', …);               // SESSION_EXPIRED: no failure line
testWidgets('opened after a Join that failed on the landing page, the failure shows from the first frame, once', …);
testWidgets('Not now that fails says so, stays, and works again', …);                          // rule 1; the route is not popped
testWidgets('Not now that worked goes back by the game\'s own route', …);                      // a sheet open over it is closed, not taken for the way back
testWidgets('Not now with nowhere to go back to reads the hunt again; that read failing is the error', …);   // rules 2, 3
testWidgets('two taps on Not now decline once and pop once', …);
testWidgets('Cancel invitation: the same four, by name', …);
// 'Cancel invitation that fails …', '… that worked goes back …', '… with nowhere to go back to …', 'two taps on Cancel invitation …'
testWidgets('Cancel invitation after the partner joined shows what is true, with no failure', …);   // GAME_IN_PROGRESS -> a re-read
testWidgets('while one write runs the other button takes no tap', …);

// word_hunt_start_test.dart
testWidgets('before Start: the length, the sample and Start, never the grid', …);
testWidgets('the tutorial shows on Start the first time, pointing at the sample and at Start', …);
testWidgets('How to play replays the tutorial, over the screen', …);
testWidgets('Start asks the server and the hunt is its own reply: no second read', …);        // calls: [start]; getState count unchanged
testWidgets('Start marks the tutorial seen', …);
testWidgets('Start that fails says so in place, re-reads nothing, and works again', …);       // rule 1
testWidgets('Start in flight keeps Start quiet', …);                                          // rule 2: held
testWidgets('two taps on Start start once', …);
testWidgets('Start when the hunt has moved reads it again; that read failing is the error with Try again', …);   // rule 3
testWidgets('Start when the hunt has moved and Start is shown again: it takes a tap again', …);                  // rule 4
testWidgets('the frame: Leave game is offered only under a GameLeaveScope', …);               // control: with one above, the row is there
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/word_hunt/word_hunt_invitation_test.dart test/features/games/word_hunt/word_hunt_start_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement** the frame, the two screens and the host.
- [ ] **Step 4: Run** the two files, then `flutter test test/features/games test/core/ui` — Expected: all pass.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): Word Hunt's frame, its invitation and its Start, each write through a gate (platform phase 4a, task 6)"`

---

### Task 7: The hunt

The one screen with a running clock: every extra round trip and every dead moment is felt.

**Files:**
- Create: `W/presentation/screens/word_hunt_hunt_screen.dart`, `W/presentation/widgets/word_hunt_clock.dart`
- Test: `T/word_hunt_hunt_test.dart`

**Interfaces:**
- Consumes: `WordHuntTileBoard`; `WordHuntScaffold`; `WordHuntReading`, `wordHuntClockFace`, `WordHuntTiming`, `wordHuntWriteLanded`, `wordHuntRereading`, `wordHuntReadAgain`, `wordHuntRefusalIsNews`, `wordHuntStampProvider`; `GameWriteGates`; `gameFeedbackProvider`; `pumpWordHuntStep`.
- Produces:

```dart
// word_hunt_hunt_screen.dart
class WordHuntHuntScreen extends ConsumerStatefulWidget {
  const WordHuntHuntScreen({super.key, required this.reading, required this.onStopLooking,
      this.stopping = false, this.stopFailed = false});
  final WordHuntReading reading;         // session, grid and word are not null on this step
  final VoidCallback onStopLooking;      // the router asks and stops (Task 9)
  final bool stopping;                   // a stop is under way: nothing here takes a touch
  final bool stopFailed;                 // the last stop failed: said under the board
}

// word_hunt_clock.dart
/// The caption over the number, from wordHuntClockFace, redrawn once a
/// second by a timer of its own: nothing above it is rebuilt. [onOver] is
/// called once when the face first reads over. Not a live region.
class WordHuntClock extends StatefulWidget {
  const WordHuntClock({super.key, required this.reading, this.onOver});
}
```

**Layout.** `WordHuntScaffold(subtitle: find, title: the word, scrolls: false)`. Top to bottom: the clock, centred (caption 14 px w700, number 28 px w800 with tabular figures, both `GameTheme.onGround`); the board, in what is left, centred, 12 px each side; one line under it — `timeUp`, else `GameStrings.notThrough` when `stopFailed`, else `guessFailed` after a failed guess, else nothing; pinned, a `GameSecondaryButton` Stop looking, which calls `onStopLooking`. The clock keeps ticking under reduce motion: it is information.

**A guess** — `onGuess(cells)` from the board:
1. `cells.length != word.length`: a miss on the phone. Marked, announced, nothing sent (decision 18).
2. A guess is in flight: `cells` are held and drawn as `sent` — unless they equal the one in flight, which drops them. A newer held guess replaces an older one.
3. Otherwise sent, through one `GameWriteGate` (`rereading: () => wordHuntRereading(container, sessionId)`). The cells are drawn as `sent`. Inside the write: wait out what is left of `guessSpacing` since the last reply; `gateway.submit`; on `RATE_LIMITED`, wait `guessSpacing` and send again, `limiterResends` times at most, then fail; on anything that is not a `WordHuntApiError`, read the hunt once with `gateway.getState` — an attempt that is over there is the reply, anything else fails (decision 20); a refusal that is news is landed with no reply.
4. The reply:

| Reply | What happens |
|---|---|
| `hit`, the attempt found | The cells become `word`; `celebrate` goes up; `GameEvent.match`; `foundAnnounced`; the write waits `GameMotion.of(context, WordHuntTiming.foundBeat)`; then `wordHuntWriteLanded(container, sessionId, reply: reading)`. A held guess is dropped. Through the beat the board takes no touch. |
| not a hit, the attempt over (the deadline passed, the hunt lapsed) | `wordHuntWriteLanded(…, reply: reading)` at once, no line. A held guess is dropped. |
| not a hit, the attempt still running — **a miss** | A write that worked and changed nothing: there is nothing to read again, so the screen calls the gate's `settle()` in the same turn — it opens at once, or, if a live refresh is in flight, when the screen is next drawn from above. The cells are marked `missed`; the held guess, if any, is sent. |
| the write failed | `guessFailed` under the board; nothing is invalidated; the cells are no longer drawn; the held guess, if any, is sent. The line clears when the next guess is sent. |

A held guess is sent as soon as the gate is open: after a miss or a failure, and from `didUpdateWidget`.

**The deadline.** When the clock is over: the board takes no touch, a held guess is dropped, `timeUp` shows, and the hunt is read again (`wordHuntReadAgain`) at once and every `overRetry` while this screen is still drawn. A new reading that is not over (the server's clock was behind the phone's guess) gives the board back.

**Coming back.** A new `reading` from above reseeds the clock and keeps the selection, the held guess and the failure line.

- [ ] **Step 1: Write the failing tests.**

```dart
// word_hunt_hunt_test.dart
testWidgets('the word in the header, the clock, the board and Stop looking', …);
testWidgets('the clock starts where the server says it is, and ticks without rebuilding the board', …);
// D20: started 30 s ago -> 'Time' and '0:30'; a second later '0:31'; the board's build count is unchanged
testWidgets('in the last minute it says Time left and counts down', …);
testWidgets('at zero: Time is up, the board takes no drag, and the hunt is read again', …);
// Review Focus 4: getState calls move at zero; a drag hands nothing over (control: before zero it does);
// the read answers timed_out -> the host draws the next step
testWidgets('at zero with no connection it keeps asking, every five seconds, one read at a time', …);
testWidgets('a new reading that is not over gives the board back', …);
testWidgets('a guess as long as the word is sent with its cells, in order', …);
testWidgets('a drag shorter than the word is a miss and is never sent', …);        // Review Focus 11, D21: calls has no submit; the cells are marked missed
testWidgets('a miss marks the cells, says nothing, and gives the board back at once', …);   // rule 4: no line, no error; the next drag is sent
testWidgets('the same guess released twice in one frame is sent once', …);
// the handler called twice; after the first reply is in, still one submit. Mutation: without the equal-guess drop, two
testWidgets('a guess released while another is in flight is drawn, held, and sent once, after it', …);   // D10: the first held on a Completer
testWidgets('a newer held guess replaces an older one', …);
testWidgets('guesses are spaced: the second leaves 350 ms after the first reply', …);
testWidgets('the limiter\'s refusal is not a miss: the guess is sent again and can be the find', …);     // D15
testWidgets('refused three times it fails in place, and is not marked as a miss', …);
testWidgets('a guess that fails says so under the board, re-reads nothing the gate watches, and the next drag is sent', …);   // rule 1
testWidgets('a guess whose reply was lost is looked up: found on the server, it is the find', …);        // D11
testWidgets('looked up and still running, it failed in place', …);
testWidgets('a find: the tiles turn green, the burst and the match sound play, and the board is quiet through the beat', …);
// rule 2: during the 900 ms a drag hands nothing over; getState count unchanged throughout
testWidgets('after the beat the next step is drawn from the find\'s own reply, with no second read', …);
testWidgets('under reduce motion a find shows and moves on with no beat', …);
testWidgets('a find drops the held guess', …);
testWidgets('a find whose reply is behind what is on screen is read again; that read failing is the error with Try again', …);   // rule 3
testWidgets('a guess sent just after the deadline moves on, with no failure line', …);                   // Review Focus 4
testWidgets('a live refresh keeps the selection, the held guess and the failure line, and reseeds the clock', …);
// the event proven landed: getState calls moved
testWidgets('while a stop is under way nothing takes a touch; a stop that failed is said under the board', …);
testWidgets('Stop looking calls the router, once per tap', …);
testWidgets('at 320 by 568 the board is whole and Stop looking is on screen, with a failure line too', …);   // Review Focus 7
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/word_hunt/word_hunt_hunt_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement** the clock and the hunt.
- [ ] **Step 4: Run** the file, then `flutter test test/features/games test/core/ui` — Expected: all pass. The report says, for the two-taps test and the held-guess test, which guard was removed and that the test then failed.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): the hunt: a live board, one guess at a time, the deadline shown, a lost reply looked up (platform phase 4a, task 7)"`

---

### Task 8: The wait and the result

**Files:**
- Create: `W/presentation/screens/word_hunt_wait_screen.dart`, `W/presentation/screens/word_hunt_result_screen.dart`
- Test: `T/word_hunt_wait_result_test.dart`

**Interfaces:**
- Consumes: `WordHuntScaffold`, `WordHuntTileBoard`; `wordHuntHeadline`, `wordHuntMyOutcome`, `wordHuntPartnerOutcome`, `wordHuntOutcomeLabel`, `wordHuntWithinASecond`, `wordHuntTimeLabel`; `wordHuntReadAgain`, `createWordHunt`, `wordHuntStartFailureText`; `GameCompleteScreen`, `GameWriteGates`, `GameFailureLine`, `GameWaitingMark`; `pumpWordHuntStep`.
- Produces:

```dart
class WordHuntWaitScreen extends ConsumerStatefulWidget {
  const WordHuntWaitScreen({super.key, required this.reading, this.partnerName});
}
class WordHuntResultScreen extends ConsumerStatefulWidget {
  const WordHuntResultScreen({super.key, required this.reading, this.partnerName});
}
```

**The wait.** A `GameWaitingMark`; `waitFound` with the viewer's time below it in large type (`wordHuntTimeLabel`), or `waitNotFound` with no time; `waitLine(name)`; pinned, Back to games. Nothing of the partner's is drawn: nothing was sent. It does not close itself. While it is on screen it calls `wordHuntReadAgain` every `WordHuntTiming.waitPoll`; a read that fails keeps the wait.

**The result.** `GameCompleteScreen(theme: wordHuntTheme, headline: wordHuntHeadline(…), word: session.word ?? fallbackWord, names: const [], summary: …, onPlayAgain: …, onBackToGames: …, busy: …)`. The summary, top to bottom: two panels side by side on `GameTheme.raised` — `you` and {Name}, each with `wordHuntOutcomeLabel`; `withinASecond` when it holds; and, when the payload carries a grid and a placement, `whereItWas` over a `WordHuntTileBoard` that takes no touch, with the placement as `word` (the same for both partners); a `GameFailureLine` last when Play again failed. Play again, through a gate that never opens again once it worked (`rereading: () => true`): `createWordHunt`, then `context.pushReplacementNamed('wordHuntGame', pathParameters: {'relationshipId': …}, queryParameters: {'session': …})`. A failure says `wordHuntStartFailureText(error)` and Play again works again. Back to games pops.

- [ ] **Step 1: Write the failing tests.**

```dart
testWidgets('waiting: my own time, and nothing at all of theirs', …);          // no partner time, no grid; control: my time is found
testWidgets('waiting after stopping says so without calling it quitting', …);  // waitNotFound; 'gave up' and 'quit' findsNothing
testWidgets('the wait names the partner, or says your partner', …);
testWidgets('the wait does not close itself', …);                              // D1: after 10 s it is still there, nothing was popped
testWidgets('the wait asks again every 30 seconds, one read at a time, and a failed read keeps it', …);   // D22
testWidgets('the wait becomes the next step when the read says so', …);        // the host draws the result
testWidgets('the result: the headline, the word in tiles, the two outcomes side by side', …);
testWidgets('each headline, with a named and an unknown partner', …);          // the four rows through the screen
testWidgets('it never ranks, however the times fall', …);                      // 12 s against 40 s and reversed: the banned words findsNothing
testWidgets('times within a second are called level; a wider gap gets no such line', …);
testWidgets('a surrender and a timeout look the same', …);
testWidgets('an absent partner did not play, which is not did not find it', …);
testWidgets('where it was is shown to whoever did not find it too, on a board that takes no touch', …);
testWidgets('a viewer who never started sees HUNT in tiles, Did not play, and no board', …);
testWidgets('Play again creates a hunt and opens it in the result\'s place', …);       // D5: createSession once; the route replaced
testWidgets('Play again that fails says so in place and works again', …);              // rule 1
testWidgets('Play again at the hourly limit says so in the game\'s words', …);         // Review Focus 10
testWidgets('while Play again runs neither button takes a tap', …);                    // rule 2: held; busy
testWidgets('two taps on Play again create one hunt', …);
testWidgets('the result fits at 320 by 568: Play again and Back to games on screen, the board reached by scrolling', …);
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/word_hunt/word_hunt_wait_result_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement** the two screens.
- [ ] **Step 4: Run** the file, then `flutter test test/features/games test/core/ui` — Expected: all pass.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): the wait stays and the result is shared: Play again starts a hunt (platform phase 4a, task 8)"`

---

### Task 9: The session router and its route

`WordHuntGameScreen` becomes the router, and the old way goes in the same move: its private views, the old board, the reveal, the notifier and their tests.

**Files:**
- Modify: `W/presentation/screens/word_hunt_game_screen.dart` (rewritten; the class and constructor kept), `W/presentation/state/word_hunt_provider.dart` (six members deleted)
- Delete: `W/presentation/widgets/word_hunt_board.dart`, `W/presentation/widgets/word_hunt_reveal.dart`; `test/features/games/word_hunt_provider_test.dart`, `word_hunt_entry_test.dart`, `word_hunt_screens_test.dart`, `word_hunt_reveal_test.dart`, `word_hunt_board_test.dart`, `word_hunt_golden_test.dart`; `test/features/games/goldens/word_hunt_grid.png`, `word_hunt_found.png`, `word_hunt_diagonal.png`, `word_hunt_reveal.png`
- Test: `T/word_hunt_router_test.dart`

**Interfaces:**
- Consumes: every screen of Tasks 6–8; `GameSessionGate`; `GameLeaveGate`, `GameLeaveScope`, `closeRoutesAbove`; Task 3's providers; `ControlledLive`.
- Produces:

```dart
// word_hunt_game_screen.dart
class WordHuntGameScreen extends ConsumerStatefulWidget {
  const WordHuntGameScreen({super.key, required this.relationshipId, this.sessionId});   // as today
}
/// The screen for [kind] of [reading]. Back to games on the router's own screens is [onBack].
@visibleForTesting
Widget wordHuntStepScreen(WordHuntStepKind kind, WordHuntReading reading, {String? partnerName,
    required VoidCallback onBack, required VoidCallback onStopLooking, bool stopping = false, bool stopFailed = false});
/// Whether Leave game is offered on [kind]: the hunt alone.
@visibleForTesting
bool wordHuntOffersLeave(WordHuntStepKind kind);
```

**Which hunt.** With a `sessionId`: that one. With none, after the first frame: `gateway.getActiveSession(widget.relationshipId)`; an open hunt is shown; none — or the server's `FORBIDDEN` — replaces this route with `gameLanding` for `word_hunt`; any other failure is the status screen with Try again. Nothing is ever created from here (decision 4).

**The gate.** Above it, in `build`: `final signedIn = ref.watch(wordHuntSignedInNowProvider)() != null;`. Then `GameSessionGate(key: ValueKey(sessionId), sessionId: sessionId, reads: [wordHuntReadingProvider(sessionId)], retryAlso: [wordHuntCoupleProvider, wordHuntPartnerNameProvider], signedIn: signedIn, loading: WordHuntLoadingScreen, signIn / error: WordHuntStatusScreen, builder: …)`. Inside `gate.when`: the partner's name through `gate.watch(wordHuntPartnerNameProvider(session.partnerId))`, never waited for; `wordHuntStepFor(reading.session)`; `wordHuntStepScreen`. Each step's screen has a key of its own (`ValueKey('word-hunt-$kind-$sessionId')`), so a re-read keeps its State and a new step is a new screen. No `ref.watch(` follows `GameSessionGate(` in the class. The status screens: `notFound` — `Icons.search_off_rounded`, `notFoundTitle`; `endedUnplayed` — `Icons.hourglass_disabled_outlined`, `endedTitle`, `endedBody`; `notSetUp` — `Icons.extension_off_outlined`, `notSetUpTitle`, `notSetUpBody`; each with Back to games. Sign-in: `Icons.lock_outline_rounded`; the read's error: `Icons.cloud_off_rounded` with Try again, busy while it is read again.

**The app coming back to the front** (`AppLifecycleState.resumed`): `wordHuntReadAgain`.

**Stop looking — Leave game.** The hunt alone is wrapped in `GameLeaveScope(onLeave: _stopLooking)`, and the hunt's own button calls the same function. Asked from the router's own context through a `GameLeaveGate`: `stopTitle`, `stopBody(name)`, `keepLooking`, `stopLooking`, in the game's dark theme. Confirmed: `stopping` is true; `gateway.giveUp`, the reply stamped. Worked: `wordHuntWriteLanded(container, sessionId, reply: reading)` — the wait or the result is drawn from the reply. A refusal that is news: landed with no reply. Failed: `stopping` false, `stopFailed` true until it is asked again; nothing is invalidated. If the hunt is drawn again from data after a stop landed, the router makes a new `GameLeaveGate`, so Stop looking asks again. Tapped when the hunt is no longer the step (the deadline passed under the open sheet): what is open over the game is closed and nothing is asked.

**The old tests, each with its successor.** Delete a file only once every line of it below is green.

| Old test | Lives on as |
|---|---|
| provider: the clock seeds from the server pair; a terminal attempt stops it; a negative difference clamps | Task 3 `word_hunt_state_test`: the three clock tests |
| provider: a miss is recorded with no error; the same wrong guess twice animates twice; a hit clears the miss | Task 7 "a miss marks the cells, says nothing…"; Task 4 "the same cells missed twice…"; Task 7 "a find: the tiles turn green…" |
| provider: the limiter is silent | Task 7 "the limiter's refusal is not a miss…" (now also not a miss) |
| provider: any other server error IS shown | Task 7 "a guess that fails says so under the board…" (in the game's words, not the server's) |
| provider: a second submit is refused in flight | Task 7 "a guess released while another is in flight… sent once, after it" |
| provider: the cells reach the gateway unchanged | Task 7 "a guess as long as the word is sent with its cells, in order" |
| provider: a load failure leaves a message | this task "a hunt that cannot be read says so, and Try again reads" |
| provider: a slow refresh does not overwrite a finished submit; a stale refresh cannot reopen a completed session; a fresher refresh installs | Task 3 "a read in flight when a reply is handed cannot replace it…", "a reply that is behind is not installed…", "a handed reply is the next value…" |
| entry: nothing open starts a hunt | Task 5 "Play creates a hunt and opens it…"; this task "with no session and nothing open: the landing page…" |
| entry: a hunt already open is resumed, never duplicated | this task "with no session: the open hunt is resumed…" |
| entry: my pending invitation waits; theirs offers joining and declining; joining and declining tell the server | Task 6, the invitation's tests |
| entry: an accepted hunt opens the start gate | this task, the flow test |
| entry: a create failure is shown in the player's language; a retried start reuses its key | Task 5 "Play at the hourly limit…", "a failed Play keeps its key…"; Task 3 "creating holds its key…" |
| entry: the lobby is gone and must not come back | this task, kept as it is |
| screens: before Start no grid; Start asks the server; after Start the grid, word and clock | Task 6 "before Start…", "Start asks the server…"; Task 7 "the word in the header…" |
| screens: give-up offered while hunting, absent before Start and once over; asks first | this task "Leave game is offered only on the hunt"; "Stop looking asks first…" |
| screens: waiting shows my time and nothing of theirs; after giving up says so kindly | Task 8, the first two |
| screens: both terminal shows the reveal with the board | Task 8 "where it was is shown…"; this task, the flow test |
| screens: a load failure offers a way out; a grid that failed to parse says so | this task "a hunt that cannot be read…", "a started hunt with no grid…" |
| screens: no internal detail reaches the screen | this task "no server sentence, code or id is shown" |
| reveal: all eleven | Task 3 "the headline never ranks…", "within a second…", "a surrender and a timeout…"; Task 8, the result's tests |
| board: all seven | Task 4, by the same names (the controller's miss is "a miss is marked grey…") |
| golden: four pictures | Task 4's six; Task 11's set |

- [ ] **Step 1: Write the failing tests.** Through the real `WordHuntGameScreen` on a router host, with the fake gateway and a `ControlledLive`.

```dart
// word_hunt_router_test.dart
test('every step has a screen, and none but the hunt offers Leave game', …);
// WordHuntStepKind.values (asserted non-empty): wordHuntStepScreen builds for each; wordHuntOffersLeave true for hunt alone
testWidgets('a hunt played through: invitation, Join, Start, a find, the wait, the result', …);
// each write's re-read held in turn on a Completer made here: the buttons are quiet meanwhile (rule 2 through the router)
testWidgets('opened a second time in the same app run, it shows the hunt as it is now', …);
// Review Focus 1, D3: one container; my invitation; back; the partner joins; open again -> loading, then Start; getState 1 -> 2
testWidgets('the partner joining while my invitation is open shows Start', …);        // Review Focus 3: fire(); first the call count moved
testWidgets('the partner saying Not now while my invitation is open: it ended before it was played', …);   // D2: 'Nobody found it' findsNothing
testWidgets('the inviter cancelling while their invitation is open: the same', …);
testWidgets('the partner finishing while the wait is open shows the result', …);
testWidgets('the partner\'s time running out while the wait is open shows the result, with no event', …);   // Review Focus 4: 30 s
testWidgets('a live refresh that fails keeps the screen', …);
testWidgets('a write that worked whose re-read fails is the error, and Try again shows the hunt', …);       // Review Focus 2: Join
testWidgets('closed mid-hunt and reopened before the deadline: the same board, the clock where the server says', …);   // Review Focus 5
testWidgets('reopened after the deadline: the wait or the result, never the board', …);                    // Review Focus 4
testWidgets('the app coming back to the front reads the hunt again', …);                                   // D16
testWidgets('a hunt with no puzzle says so before Start, with no Start to tap', …);                        // Review Focus 9, D7: calls has no start
testWidgets('a started hunt with no grid says so, and offers no Try again', …);
testWidgets('a hunt that cannot be found says so', …);
testWidgets('a hunt that cannot be read says so, and Try again reads', …);
testWidgets('signed out: the sign-in screen, and nothing is read', …);
testWidgets('the invitee signed in second on the same phone sees Join', …);
// Review Focus 6, D6: the signed-in value changes; the gateway answers for whoever is signed in; the same session reopened
testWidgets('Stop looking asks first, in a dialog readable in a light app', …);                            // Review Focus 13
testWidgets('Keep looking changes nothing', …);
testWidgets('Stop looking that worked: the wait is drawn from its reply, with no second read', …);
testWidgets('Stop looking that fails says so on the hunt, re-reads nothing, and can be asked again', …);   // rule 1
testWidgets('while a stop is under way the board and the button take no touch', …);                        // rule 2: giveUp held
testWidgets('two confirms stop once', …);                    // _stopLooking called twice; mutation: without the leave gate, two
testWidgets('Stop looking refused because the hunt moved reads it again; that read failing is the error', …);   // rule 3
testWidgets('…and the hunt shown again: Stop looking asks again', …);                                       // rule 4
testWidgets('Leave game from the gear asks the same question, with the sheet closed first', …);
testWidgets('Leave game tapped after the deadline passed under the sheet closes the sheet and asks nothing', …);
testWidgets('with no session: the open hunt is resumed, and nothing is created', …);
testWidgets('with no session and nothing open: the landing page takes its place, and nothing is created', …);
// calls has no createSession; the control: getActiveSession was asked
testWidgets('with no session and a read that fails: Try again', …);
test('no account id is kept, and no server sentence, code or id is shown', …);
// source scans over lib/features/games/word_hunt: no 'wordHuntCurrentUserIdProvider', 'gamePartnerNameProvider',
// 'partnerNameOr', 'RoundHandoff', 'WordHuntPalette', "'Partner'", 'Back to chat'; 'currentUser' only in word_hunt_calls.dart;
// '.message' read from no WordHuntApiError under presentation/. Each scan first asserts its file list is non-empty.
test('the lobby is gone and must not come back', …);        // as word_hunt_entry_test has it
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/word_hunt/word_hunt_router_test.dart` — Expected: failures on the old screen's sentences and reads.
- [ ] **Step 3: Rewrite the screen** as the router; delete the six members of `word_hunt_provider.dart`, the old board and the reveal.
- [ ] **Step 4: Delete the six old test files and four pictures,** checking each line of the table against a green test first. The report gives the table with each successor's file and line.
- [ ] **Step 5: Run** `flutter test test/features/games/word_hunt` then `flutter test test/features/games test/core/ui` — Expected: all pass. `flutter test test/architecture` — Expected: pass (the route's source is unchanged). `grep -rn "wordHuntProvider\|WordHuntNotifier\|WordHuntReveal\|WordHuntPalette" lib test` — Expected: no output. `git diff --stat 9b87b61a -- lib/app` — Expected: no output.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): Word Hunt's session router: read again when opened, an ended invitation said as one, Leave game means Stop looking; the old screen's views and notifier go (platform phase 4a, task 9)"`

---

### Task 10: The way in from chat

**Files:**
- Modify: `lib/features/chat/presentation/screens/chat_screen.dart` (the `ChatGameDestination.wordHunt` case of `openGameRoute` only); `lib/features/games/presentation/widgets/game_message_bubble.dart`
- Test: `test/features/games/platform/chat_entry_test.dart` (add); `test/features/games/game_card_opens_test.dart` (new)

**Interfaces:**
- Consumes: routes `wordHuntGame` and `gameLanding`.
- Produces:

```dart
// chat_screen.dart
case ChatGameDestination.wordHunt:
  if (sessionId != null) {
    await context.pushNamed(
      'wordHuntGame',
      pathParameters: {'relationshipId': relationshipId},
      queryParameters: {'session': sessionId},
    );
  } else {
    await context.pushNamed(
      'gameLanding',
      pathParameters: {'gameType': 'word_hunt'},
    );
  }

// game_message_bubble.dart
/// Whether a card of [gameType] whose session reads [status] takes a tap.
/// A game in play does. A finished game is a record -- except a finished
/// Word Hunt, whose card opens its result: the partner who finished first
/// has not seen it. An ended game never does; nor one not read yet.
bool gameCardOpens({required String gameType, required String? status});
```

The two comment lines above the old `pushNamed('wordHuntGame'` go with it. Match the Truth or Dare case for shape; change nothing else in `chat_screen.dart` and do not format it. In the bubble, `isOpenable` becomes `gameCardOpens(gameType: gameType, status: state?.status)` and nothing else changes: `autoAccept` is already false for a finished card. The bubble is busy on `main`: the edit is the function and that one line.

- [ ] **Step 1: Record the before.** `flutter test test/features/chat test/architecture test/accessibility --reporter failures-only` — Expected: `+1849 -3` (the three healing-journal pictures).
- [ ] **Step 2: Write the failing tests.**

```dart
// chat_entry_test.dart, as it tests Truth or Dare
testWidgets('a Word Hunt card opens that hunt, not a landing page', …);       // opened:wordHuntGame with the relationship and ?session=
testWidgets('Word Hunt with no session opens its landing page', …);           // opened:gameLanding:word_hunt

// game_card_opens_test.dart
test('which cards take a tap', …);
// invited, active: true for every game type in the catalogue (asserted non-empty); completed: true for word_hunt alone;
// abandoned: false for all, word_hunt among them; a null status: false
testWidgets('a finished Word Hunt card opens its result, without accepting anything', …);   // onTap('word_hunt', id, false)
testWidgets('a finished This or That card still takes no tap', …);             // the control for the test above
```

- [ ] **Step 3: Run and watch them fail.** `flutter test test/features/games/platform/chat_entry_test.dart test/features/games/game_card_opens_test.dart` — Expected: the no-session test fails on `opened:wordHuntGame`; the others do not compile.
- [ ] **Step 4: Make the two edits.**
- [ ] **Step 5: Run** the command from Step 1 and `flutter test test/features/games` — Expected: the same three failures and no other; all Games tests pass. If `games_untouched_test.dart` fails on the chat case, change the one line it pins and say so. `git diff --stat 9b87b61a -- lib/features/chat` — Expected: one file, a handful of lines.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): a Word Hunt chat card opens its hunt, and a finished one its result (platform phase 4a, task 10)"`

---

### Task 11: The fit, the pictures and the count

Test-only, and the phase's last task.

**Files:**
- Create: `T/word_hunt_fit_test.dart`, `T/word_hunt_golden_test.dart`, `T/support/shell_screens.dart`

- [ ] **Step 1: The list of screens, derived.** `wordHuntPlayScreens()` in the support file, each a `GameShellScreen` through the real router, and a test that it covers: every value of `WordHuntStepKind` (iterate the enum; a step with no screen fails); the gate's loading, sign-in and error; each invitation with a failure line; Start with the tutorial showing and with a failure line; the hunt plain, mid-drag, with a miss marked, with a failure line, in the last minute and at zero; the wait found and not found; the result for each of the four headlines, with the level line, with no board, and with a failed Play again; the Past games sheet with rows, empty and failed; the landing page in each of its states.
- [ ] **Step 2: Fit.** For the two invitations (with a failure), Start (with a failure), the hunt (with a failure line), the wait and the result, with `expectFits` under both themes in `fitThemes` (the map asserted non-empty): at 320×568 and at 360×640, the partner name "Bartholomew-James", text 1.0, and 1.3 as a margin (a case that breaks only at 1.3 is skipped with what breaks in its name). On the hunt: the board is whole, square and at least 280 wide at 320×568, and Stop looking is on screen below it. The board's letters do not scale with text.
- [ ] **Step 3: Readability, on every screen of Step 1,** under `ThemeData.light()` and `AppTheme.lightTheme`: `inkWhereItSits(tester, theme: wordHuntTheme)` is non-empty and nothing is below its bar — the clock's caption and number on the green among them. A `GamePrimaryButton` that takes no tap is held to 3:1 by the widget, not by matching its words. The Stop looking dialog and the Past games sheet pass `expectDialogReadable`.
- [ ] **Step 4: The unknown partner.** Every screen of Step 1 that names the partner, pumped with no name: "your partner" or "Your partner" is found, and `find.textContaining('Partner ')` with a capital after a space, "both" and "null" are not. The control: with "Ama", "Ama" is found.
- [ ] **Step 5: Pictures.** Phone-pinned, one each: both invitations, Start with the tutorial, the hunt mid-drag, the hunt in its last minute, the wait, the result (each found; nobody found), the landing page (Play; Play again with its rows), the Past games sheet (dates at 12:00 UTC). Under the app's own light theme: the hunt and the result (`*.app_light.phone.png`). The hunt also at 320×568, at 430 wide and in a tablet width. Regenerate and **open every one**. Write down, plainly, what falls short; fix what is a defect, with a test; list what is a matter of art.
- [ ] **Step 6: Whole-suite check,** one command at a time.
  - `flutter test test/features/games test/core/ui` — Expected: all pass; record the count against 2475.
  - `flutter test test/features/chat test/architecture test/accessibility` — Expected: the three known failures only.
  - `flutter analyze lib/features/games test/features/games` — Expected: `25 issues found.` or fewer.
  - `git diff --stat 9b87b61a -- . ':!lib/features/games' ':!test/features/games' ':!docs' ':!.superpowers'` — Expected: `lib/features/chat/presentation/screens/chat_screen.dart` only (and `test/architecture/games_untouched_test.dart` if Task 10 needed it).
  - `git diff --stat 9b87b61a -- lib/features/games/this_or_that lib/features/games/truth_or_dare lib/features/games/snakes_and_ladders lib/features/games/paint_ball supabase` — Expected: no output.
  - `grep -rnE "[0-9)]\.(w|h|r|sp)\b" lib/features/games/platform lib/features/games/word_hunt; grep -rnE "MaskFilter|saveLayer|BackdropFilter|ImageFilter|Opacity\(|HapticFeedback" lib/features/games/platform lib/features/games/word_hunt` — Expected: no output.
  - `grep -rnE "'Partner'|both of you|you both|You both|Neither of you|Back to chat|withOpacity\(|Colors\.(red|green)|Spacing\.|error\.message" lib/features/games/word_hunt` — Expected: no output.
- [ ] **Step 7: Report** the matters of art, what a device must settle, and this plan's "For the owner" and "Before this reaches users". The controller writes the phase notes.
- [ ] **Step 8: Commit.** `git commit -m "test(games): Word Hunt pictures and fit; phase 4a complete (platform phase 4a, task 11)"`

---

## For the owner

**To decide** (each stands as written until reversed): decisions 1–13 as taken; and of this plan's own, the ones a player would notice — 17 (the board stays live while a guess is in flight), 21 (the 900 ms beat on a find), 22 and 23 (a silent grey miss; yellow, green and grey), 26 (a visible Stop looking button), 27 (Past games as a sheet; a lapsed hunt is not listed and its card does not open), 28 (See the last hunt always offered), 29 (no row numbers), 30 (no names line on the result), 32 (a vibration per letter, no sound). Every sentence in "The words".

**To look at on a phone:**
- The board at the narrowest phone: tiles of about 25 px with 15 px letters (decision 11 and its reversal). Task 4's three pictures are the first look.
- Whether a drag feels right on tiles that small, and the vibration per letter.
- The find: green tiles, the burst, the sound, the 900 ms before the next screen.
- The clock on the green, and the change to "Time left" in the last minute.
- The landing page's hero (the 4×4 sample) and "See the last hunt" above "Past games".
- "Back to games" returns to the chat when the hunt was opened from a chat card.
- The completion sound plays each time a result is opened, old ones from Past games included.
- Fonts: the fit is proven in Roboto; an iPhone's system font is a little wider.

**Known limits this plan leaves** (none needs a decision before the build):
- The hub's In play row says "Your turn" and the chat card "Round 1 of 1" for a player who has finished (D12): the shared rule, phase 5.
- The partner who finishes first is not told the result is in: phase 5's push. Until then: the landing page, Past games, the card.
- A couple can start five games an hour, counting every game (D8). A hunt with no puzzle can still exist on the server, and once joined it blocks a new hunt for up to a day (D7). Both are phase 5's migration.
- An accepted hunt cannot be left before Start; it lapses a day after it was accepted.
- The old picker sheet (reached only from Paint Ball's exit) still says "One hidden word, who spots it first"; phase 5 deletes the sheet.
- The hub's own account id is still remembered for the app run (`games_hub_providers.dart:13`): after switching accounts on the test device, restart before judging the hub. Word Hunt itself needs no restart.

## Before this reaches users

- **Nothing to deploy for this phase:** no migration, no function. Truth or Dare's `20261201100000` and 36 Questions' `20261201100010` are still undeployed and go before, or with, the app, as their phase notes say.
- Whether `expire-word-hunt-sessions` is scheduled on the hosted project cannot be known from the repository. The app does not depend on it for the ten-minute deadline (any read sweeps it), only for clearing day-old hunts nobody opens.
- No feature flag guards Games (owner decision, 2026-11-23).

---

## Phase notes (written 2026-11-28, after the final review)

### Where the work stands

- All 11 tasks are built, reviewed and committed on `feat/games-advance`, from `82fbc3e6` to `9ef98f16` (23 commits after the plan). Nothing was pushed, merged or deployed.
- Tests at `9ef98f16`: Games and core UI 3108 passing, 4 skipped on purpose (1.3× text margin cases). The phase began at 2475. Chat, architecture and accessibility 1849 passing and 3 failing; the 3 are the healing journal's large-text pictures, which fail the same way before this work. The analyzer reports 24 issues under Games and its tests (25 when the phase began).
- Outside Games one file changed: one case of `openGameRoute` in `chat_screen.dart`. `app_router.dart` is unchanged; the existing `wordHuntGame` route is now the session route. This or That, Snakes and Ladders and Paint Ball have no diff. Truth or Dare has no app code changed (two of its test files were re-pointed in Task 1). 36 Questions changed only in Task 1.
- **No server change.** No migration, no function.
- The work ran one task at a time, as the owner asked on 2026-11-27. The whole-phase review found no Critical defect; its two Important findings and the small ones ruled in were fixed in one wave of two commits and re-reviewed.

### What changed for a player

The platform (every game on the shell):

1. A game's session screen reads its session just after its first frame, not while it is being built. A second screen opened over the same game no longer trips a debug error, and 36 Questions' answers screen shares the game's own read again.
2. Your journey (36 Questions) asks for its three reads together again, and shows the error with Try again if a refresh fails just after End journey.

Word Hunt:

3. It has a landing page: Play (or Join, Your turn, Waiting for {name}, Play again), See the last hunt, Past games. The tagline is "One hidden word. Find it your own way."
4. Every screen is on the games shell, in green: the invitation, Start with a first-time tutorial, the hunt, the wait, the result.
5. The board is white letter tiles on one canvas. A drag is yellow, a miss grey for a moment, the found word green with a white rim. A second finger does not take a drag over; a touch the system cancels is dropped.
6. The board stays live while a guess is checked. One more guess is held and sent next. A drag shorter than the word is a miss on the phone and is never sent.
7. The clock is the server's. In the last minute it counts down. At zero the board locks, "Time is up." shows, and the game reads again until the next screen arrives.
8. A right guess whose reply was lost is looked up, not thrown away.
9. **The wait stays.** It no longer closes itself after seven seconds. It shows nothing of the partner's, checks again every 30 seconds, and becomes the result by itself.
10. The result is shared and unranked: the word in tiles, two panels side by side, "where it was" on the board for whoever did not find it too. Play again starts a new hunt in the result's place.
11. A cancelled, declined or lapsed invitation says "This hunt ended before it was played." Before, it was drawn as a lost game.
12. Opening a hunt reads it again. Before, a hunt reopened in the same app run showed where it stood on the last visit.
13. Leave game means Stop looking, is offered only on the hunt, asks first, and ends only the asker's attempt. While it is sent a working sign shows under the board.
14. Back, while the clock runs, asks the same question. At zero it leaves.
15. Join, Not now, Cancel invitation, Start and Play again each say a failure in place and can be tried again; none goes through twice on two taps.
16. A second account on the same phone sees its own side of the hunt.
17. A Word Hunt chat card opens its hunt. A finished card opens its result. **An ended card opens too** (final review, F1): the result of a hunt that lapsed after one partner played, or the "ended before it was played" screen.
18. With a screen reader: a guess is made by its first and last letter; a second letter that is not in line sends nothing; the arrival at the wait after a stop or time-up is announced.
19. The old Word Hunt screen, board, reveal and state holder are deleted, with their tests. Each old test has a named successor.

### Before this reaches users

- **Nothing to deploy for this phase.** Truth or Dare's `20261201100000` and 36 Questions' `20261201100010` are still undeployed and go before, or with, the app.
- Check that `expire-word-hunt-sessions` is scheduled on the hosted project. The app does not need it for the ten-minute deadline (any read sweeps it), only to clear day-old hunts nobody opens.
- On the test device, the Games hub still remembers the first account after a switch (`games_hub_providers.dart:13`): restart before judging the hub. Word Hunt itself needs no restart.
- No feature flag guards Games (owner decision, 2026-11-23).

### To look at on a phone

- **Leaving mid-hunt.** Back asks "Stop looking?", so a partner's message arriving mid-hunt cannot be answered without ending the attempt. Letting the header arrow leave while the swipe stays off is a small reversal.
- The board at the narrowest phone: tiles of about 25 px with 15 px letters. The fallback (letters on the dark ground, tiles only for selected and found letters) is recorded in decision 11.
- Whether a drag feels right on tiles that small; the vibration per letter; the left column against the back gestures (Android's edge swipe could not be tested).
- The find: green tiles with a white rim, the burst (faint over white tiles), the sound, the 900 ms before the next screen. With reduce motion on, the tiles are never drawn green: the wait's "You found it" is the first confirmation.
- The last minute: only the caption and the count's direction change. Easy to miss.
- "Leave game" in the settings menu against "Stop looking" on the button and in the question.
- Start says "A 5-letter word is hidden in the grid." above a sample that marks a 4-letter word.
- Past games rows are a long date and nothing else, and the longest wraps. "Past games" carries the same play glyph as rows that start something.
- The result for a viewer who never started spells HUNT in tiles.
- A wide empty band between the clock and the board on a tall phone and a tablet.
- A miss and a selection look alike in a phone's greyscale mode.
- The tutorial in landscape covers what it points at (any game's does); the tutorial hand on its third step is cut by the screen edge with no bottom inset.
- The clock after the phone sleeps: it is behind until the game reads again on waking.
- The completion sound plays each time a result is opened, old ones included.
- Fonts: the fit is proven in Roboto. An iPhone's system font is a little wider; look at O against Q at 320.

### Known limits, recorded for the owner

- **Opened with nothing behind it** (a deep link or a push, neither of which exists yet), "Back to games" and the header arrow do nothing, as in the other three games. Every way in today pushes the game over a screen. Phase 5 gives the shell one fallback for all games.
- The hub's In play row says "Your turn" and the chat card "Round 1 of 1" for a player who has finished: the shared rule, phase 5.
- The partner who finishes first is not told the result is in: phase 5's push. Until then: the landing page, Past games, the card.
- The landing page shows only Play after a hunt that lapsed with one partner having played; the chat card is the way back to that result.
- A couple can start five games an hour, counting every game. A hunt with no puzzle can still exist on the server and, once joined, blocks a new hunt for up to a day. Both are phase 5's migration. The app says the first in the game's own words and defends against the second.
- An accepted hunt cannot be left before Start; it lapses a day after it was accepted.
- A create whose reply was lost keeps its key for the app run; if that hunt is then played out through chat, the next Play can open the finished hunt once.
- On a slow connection a guess replaced by a newer one before it leaves is never checked and shows no miss.
- The first opening of a session nobody was listening to costs two reads (every game).
- The old picker sheet still says "One hidden word, who spots it first"; phase 5 deletes the sheet.
- 36 Questions' scaffold still throws, in debug, on How to play from a settings sheet that outlived its screen. Word Hunt's is fixed; phase 5 lifts the fix into the platform.

### Before a fifth game is ported

Lessons this phase paid for, on top of the earlier phases':

- **A timing change under working code moves what the tests exercise, not only what they assert.** After the gate began reading a frame later, about 25 tests still passed while their live event landed before the read instead of on it. Measure where events land, and say in the test support when to fire.
- **A fake is a second implementation of the server.** Check it field by field against the real payload: this one sent the wrong `user_a` to one side and forgot a finished hunt when the next was created.
- **Re-review a fix that reworks more than it was asked to.** The board's second-finger fix rewrote its pointer path and introduced a `setState` after dispose; the hunt's first miss fix left a second way into the same trap.
- **A write that worked and changed nothing must not wait on a read.** A miss behind two failed refreshes held every later guess for the rest of the clock.
- **Time a pause on something that cannot jump.** The pause between guesses ran on the phone's wall clock, which a network correction can step back.
- **A guard that answers "nothing happened" must tell "declined" from "already running".** Clearing a flag on the second meaning re-armed a hunt that was stopping.
- **What a plan places "last" may be below the fold.** A failure line under a ten-row board said nothing on a small phone. Bring it into view.
- **A promise on one screen needs a way to be kept on another.** The wait promised a result that a lapsed hunt could never show.
- **Say a failure where the player's eye is, and say that a write is under way.** Stop looking was the one write with no working sign.

### Appendix A: decisions made during the build

Each was made by the controller on the owner's behalf and can be reversed. "If wrong" is what it costs.

- **Build.** the research's twelve owner questions are answered with its recommended answers and written into the plan as decisions marked "owner may reverse" (Leave game = Stop looking, only while the clock runs; the wait stays; three ways to the result; Play invites unasked; the hourly limit said in the game's words; the app defends a puzzle-less hunt; Past games without a new RPC; the reworded sentences and tagline; the tutorial on Start; white tiles on one canvas with the fallback recorded; the last-minute countdown) — the owner has taken the recommended option at every earlier fork and asked for phases 3–5 to be built before the device gate *If wrong:* each is one screen's behaviour or wording, reversible; the tile look is the costliest (the board is Task 4, the hunt screen builds on it in Task 7).
- **Build.** no server change in 4a (the research found every defect a couple meets is in the app); the server findings (a puzzle-less hunt can be created by game_invite_create; the five-an-hour limit counts every game) go to phase 5's migration *If wrong:* none for the port.
- **Task 1.** Important 1 — Your journey watches its second and third reads at the top of the builder (gate.watch), so the three are asked together again (nested in gate.when, as the plan wrote it, each waited for the one before: three round trips in a row on every opening) — a plan defect *If wrong:* two lines.
- **Task 1.** Important 2 — while an end is settling, an error on any of Your journey's three reads draws the error with Try again (the plan's "_ending clears once none is rereading" left the journey quiet with dead rows when a session event's re-read failed inside the window) — a plan defect *If wrong:* an error screen where the journey could have stayed.
- **Task 1.** Important 3 — every test whose live event is meant to land "just after the opening read" gets one pump before the event (about 25 sites in 36 Questions' tests and support, and Truth or Dare's two TEST sites — no Truth or Dare lib file), so the event lands while the opening read is out, as it did before the gate's timing changed; this is re-pointing, not loosening (no assertion about what is drawn or written changes); controlled_live.dart's instruction is corrected before Word Hunt's router tests are written from it; a gate-level test carries the case for every game *If wrong:* a larger test diff, and Truth or Dare's tests edited in a phase that otherwise leaves them alone.
- **Task 1.** the round's lib change is the two watches, the error branch and a doc comment — as ruled, RED-first, suite green; the controller read the lib diff and Truth or Dare's test edits (no assertion changed) instead of a scoped re-review, keeping to one heavy job at a time; the phase's final review reads it again *If wrong:* a flaw in Your journey's error branch not seen by a fresh reviewer until the final review.
- **Task 2.** a low-risk additive task (33 lines of painter, 7 of feedback, test moves where only the game's name changed in each assertion); the controller read the lib diff and the moved tests' assertion lines instead of dispatching a reviewer, keeping to one heavy job at a time; the phase's final review reads it again *If wrong:* a painter detail not seen by a fresh reviewer until Task 4 draws a board with it.
- **Task 3.** fix round (tests and fakes, plus small hardening in the calls file, which is frozen after this task): I1 a test that fails when the identity read is cached; I2 tests for the two couple-drop rules (a fail switch on the fake); I3 the fake sends the relationship's own user_a/user_b to both partners, default viewer user_b; I4 the fake keeps ended hunts readable; M1 a skipped wordHuntReadAgain asks once more when the read in flight settles; M2 on FORBIDDEN the couple is read again once; M4 the fake refuses a non-straight guess, does not record the key for an already-open hunt, and reports unused / doubled holds; M5 an assert so a partner still hunting is never labelled with a result; M6 two untested branches; M7 the dead guard *If wrong:* a larger fix commit.
- **Task 3.** the round is tests, fakes and two small behaviours in the calls file, each RED-first on a green suite; the controller read the lib diff (the follow-up re-read; the couple read again on FORBIDDEN; the assert) instead of a scoped re-review, keeping to one heavy job at a time; the phase's final review reads it again *If wrong:* a flaw in the follow-up re-read not seen by a fresh reviewer until the final review.
- **Task 4.** fix round: I1 the burst is a fixed child of one Stack so it plays when the board is locked in the build that raises celebrate (the hunt screen's find does exactly that); I2 the "no widget per cell" assertion made able to fail; I3 a touch the system cancels after the drag began is dropped (a Listener for the pointer cancel); M1 letters centred by their capitals (pictures regenerated); M2 the letter cache keyed on the font family, a re-lay repaints; M3, M4 test holes; M5 the sample lays out once in a RepaintBoundary; M6 the sample's label moves to WordHuntStrings.sampleLabel (one line added to Task 3's strings file, allowed for this); M7 onGuess's doc; M9 a second finger is ignored; M10 a rename *If wrong:* a larger fix commit.
- **Task 4.** the second-finger fix reworked the drag's pointer path (the game's core input), which is more than the round was ruled to be — a scoped re-review by the task's reviewer, on the gesture path only, before Task 7 builds the hunt on it *If wrong:* one more review seat.
- **Task 4.** a second, small fix round: dispose forgets the followed finger (and the handlers do nothing once unmounted), with the removal test; the sample paints to its box. The controller reads the diff instead of a third review (a three-line fix already tried by the reviewer) *If wrong:* a small change not seen by a fresh reviewer until the final review.
- **Task 5.** one small round: the open-time drop pinned to after the frame (36 Questions' stacked-pages test ported — the in-build mutation passes all 37 tests today); the Join-failed flag set to what happened; the name-on-resume test; standing reads asserted after a failed Play; the three news codes looped *If wrong:* a slightly larger commit.
- **Task 6.** fix round: I1 both handlers return when quiet (Join and Not now in one frame both wrote); I2 How to play in a settings sheet that outlived its screen opens the rules instead of throwing (the scaffold captures the navigator when the gear is tapped; a mounted check in Start's handler); I3 the host really refuses a second override of the live stream, and its doc gaps are filled; M2 Start's quiet state on the news path; M3 the two unheld lines; M5 a non-breaking space in WordHuntStrings.startTitle so "grid." is not left alone (one character in Task 3's strings file, allowed; the wording unchanged; two pictures regenerated); M6 nits *If wrong:* a larger fix commit.
- **Task 6.** the round is a few lines in each of three screens plus the host's check, each RED-first on a green suite; the controller read the lib diff (the two quiet returns; the navigator captured at the gear's tap; the non-breaking space) instead of a scoped re-review; the phase's final review reads it again *If wrong:* a small change not seen by a fresh reviewer until the final review.
- **Task 7.** I1 — a miss never waits on a read (it changed nothing; the next guess's reply is authoritative): the gate is open at once after a miss whatever any read is doing, and the nudges go. This overrides the brief's sentence — a plan defect: after two failed reads every later drag was drawn and never sent until zero or a live event (probes P1a, P1b) *If wrong:* a guess sent while a refresh is still out, which the server answers correctly anyway.
- **Task 7.** I2 — guess spacing is measured from a monotonic source (the stamp) and clamped to [0, guessSpacing]: on the wall clock a step back of X held every guess for X + 350 ms (probe P11) *If wrong:* none.
- **Task 7.** Minors joining: tests for a news refusal on a guess, a held guess dropped at zero, a reading already over when handed in; in-flight cells cleared in every outcome; the clock calls onOver after the frame when it seeds on an over reading; a miss landing after zero is not marked; Stop looking is not drawn at zero (its height kept); the back comment; canPop false while stopping; a test's name.
- **Task 7.** the round changed how the hunt's commonest write (a miss) leaves the gate, on the phase's highest-risk screen — a scoped re-review by the task's reviewer on the guess path, before Task 9 wires the router to it *If wrong:* one more review seat.
- **Task 8.** I1 — a failed Play again's line is brought into view when it appears (Scrollable.ensureVisible after the frame the gate turns failed): the brief's placement (last in the summary, under the board) is below the fold at 320×568, 360×640 and iPhone-SE size, so the failure was said off screen — a plan defect; tests assert the line's rect inside the visible rect at 320×568 *If wrong:* a scroll the player did not ask for.
- **Task 8.** I2 — the two guards that survive removal are pinned (rereading: () => true through a redraw from above; the mounted check through a removal mid-create).
- **Task 8.** M3 — non-breaking spaces keep the last words together in seven strings ("found it" ×4, "this time" ×2, "find it") — the name's length decides the wrap, so some couple meets "Did not find / it" at every width (360, the commonest Android width, at text 1.0) — Task 3's strings file edited for this only, the words unchanged, every test that typed those sentences re-pointed at the constants *If wrong:* a wider edit across test files.
- **Task 8.** M4 the result labels an attempt that still reads inProgress on a finished hunt as a timeout instead of asserting; M5 the ranking test's control and a real panel comparison; M6 five small coverage tests; M7 the outcomes pinned to the bottom of their panels.
- **Task 8.** the round is one scroll call, a label mapping, a layout tweak and non-breaking spaces, each RED-first on a green suite; the controller read the lib diff instead of a scoped re-review; the phase's final review reads it again *If wrong:* a small change not seen by a fresh reviewer until the final review.
- **Task 9.** on a first route (nothing under the game) the step screens' Back to games and header arrow do nothing, as in the other three games; every opener today pushes the hunt over something, so no fallback is added in this phase — phase 5 (pushes and deep links) gives the shell one fallback for all games *If wrong:* a player who arrives by a deep link has only the system back. FOR THE OWNER.
- **Task 9.** at zero, while the step is still the hunt, Leave game stays offered from the gear and asks as usual — a stop on an expired attempt returns the timed-out state, which is the way forward (the hunt screen hides its own Stop looking at zero) *If wrong:* a question asked where the answer is already known.
- **Task 9.** on resume the router's re-read is asked again every overRetry until one lands, the screen goes, or the app is paused again — an addition to the brief's single wordHuntReadAgain: the hunt's clock and the wait's poll stand still while the phone sleeps, so one failed resume read would leave them stale (defect D16) *If wrong:* a read every five seconds while a returned phone has no connection.
- **Task 9.** I1 — the reset of `stopping` on GameLeaveResult.stayed is deleted (the gate answers `stayed` when an end is already running, so a second Leave game during a stop gave the board and the button back mid-write and a guess was sent during the stop; the line guarded nothing) *If wrong:* none.
- **Task 9.** M1 the step is re-checked at the top of the stop's `end` (a question answered after zero passed or a find landed under it sends nothing); M2 stopFailed is cleared when the question is asked again (the brief's words); M3 at zero stopFailed outranks timeUp in the hunt's line (a failed Leave at zero said nothing; one edit in Task 7's file, allowed); M5+M6 the gate's session key pinned and the router's State reset in didUpdateWidget when the session changes under the same element (not reachable in the app today — every opener pushes or replaces, so each gets a new State); M7 an exact count; M8 the old "no id on screen" assertion restored; M9 signed out with no session then signed in resolves again *If wrong:* a larger fix commit.
- **Task 9.** the round's lib change is about sixty lines in the router and two in the hunt screen, each as ruled, RED-first, on a green suite; the controller read the diff (the deleted reset; the stale check inside `end`; the didUpdateWidget reset; the line order) instead of a scoped re-review; the whole-phase review, which is next but two, reads the stop path end to end again *If wrong:* a flaw in the stale-answer path not seen by a fresh reviewer until the final review.
- **Task 10.** that re-point stands — the file tests the shared bubble's source, not the 36 Questions game; it keeps what it names (a cancelled invitation does not stay openable from chat), and the new behavioural test (game_card_opens_test: abandoned false for every game type) holds the same thing by behaviour *If wrong:* none.
- **Task 10.** an eight-line chat edit and a ten-line function, both the brief's code word for word, with tests that failed first; the controller read the diff instead of dispatching a reviewer; the whole-phase review reads it again *If wrong:* a chat-side mistake not seen by a fresh reviewer until the final review.
- **Task 11.** Task 11 is test-only and the phase's last task; its task review is folded into the whole-phase review (told to read its fit test, screen list and pictures as a task reviewer would), keeping to one heavy job at a time *If wrong:* Task 11's findings arrive with the final review's.
- **Final review.** F1 — an ENDED Word Hunt card opens (gameCardOpens: abandoned → true for word_hunt): a hunt that lapsed after one partner played left that partner no way back to their own time and "where it was" — the landing page showed only Play and the card took no tap, though the wait had promised "The result opens when {name} has finished" (one partner busy for a day is ordinary). The router already draws the right screen (the result; or "This hunt ended before it was played." for a cancelled or lapsed invitation). This reverses part of the plan's decision 27 — the owner may reverse it back in one line; if so the two promises must be reworded instead *If wrong:* a cancelled invitation's card gains a chevron and opens on a one-line screen.
- **Final review.** the fix wave takes F1, F2 (a working ring under the board while a stop is under way), F3 (a white rim on the found word's tiles — the green face inset on a white tile: 3.2:1 against the header green where the bare green was about 2.3:1; the controller had judged found_top_row.phone.png a real defect and the reviewer agrees, Minor by duration), F4 (no "Time is up." under a find's celebration), F5 (the Past games picture built from local noon), F6 (the screen-reader path hands nothing over for a last letter off the line or too far, keeps the first letter and says the existing hint), F7 (the wait announces "You did not find it this time" once on arrival after a stop or time-up), F9 (one couple helper), F10 (the bubble's comment), F11 (the result brings the word's row into view when the board does not fit), F14 (the clock named in the readability control; `quietly` hoisted to platform support), F15's formatting of word_hunt_strings.dart, F17 (a non-breaking space before "played.") — one dispatch, then one scoped re-review *If wrong:* a larger wave than the reviewer's minimum.
- **Final review.** a narrow follow-up, against "one fix wave": N1 is a side effect of the controller's own F11 ruling (a finder loses "You and Ama found it" to be shown a place they already know) — the opening scroll is skipped when the viewer found the word; N2 restores a test's strength. No third review: the controller reads the diff and runs the whole suite *If wrong:* a one-line condition not seen by a fresh reviewer.

### Appendix B: small findings left open

Found by reviews and left on purpose. None blocks the device gate.

- **Task 1.** Your journey's signIn builder can never be drawn (signedIn: true); opening the answers over the question makes the question screen ask session_game_round_state once more
- **Task 3.** M3 — a kept create key can answer an ENDED hunt (the server replays a known key whatever the hunt's status; a create whose reply was lost, the hunt then played out through chat, Play tapped later in the same app run) — one wrong screen, then the key is dropped; plan-mandated; carry → Tasks 5 and 9: route what createWordHunt returns by its step
- **Task 3.** `quietly` is imported from 36 Questions' test support (hoist to platform support in a later phase); wordHuntRereading is also true after a failed refresh nobody caused — fit only to be a write gate's `rereading`
- **Task 4.** M8 — on the screen-reader path a last letter off the line, or further than the word, is silently snapped, so the player hears "Not there." for a guess they did not make (carried from the old board; a proper fix needs a new spoken sentence the plan does not give) — FOR THE OWNER
- **Task 4.** the found word is weak in the top rows (its green against the ground behind it: 1.65:1 at row 0 at 320; passes 3:1 only from row 4 down at 320 and row 6 down on larger phones) — it reads as tiles gone dim, not as a win; the burst (2.5 px yellow rays) is faint over white tiles; in a phone's greyscale mode a miss and a selection read alike in the lower rows — LIST FOR THE GATE, the owner's eye (pictures: scratchpad/p4a-t4/pics/found_top.small.png, burst_140.phone.png, all_looks.small.grey.png)
- **Task 4.** while a finger the board is ignoring stays down, a new touch does nothing until every finger has lifted (narrower than the takeover it replaced; the pointer path is not reworked again)
- **Task 5.** the controller's _relationshipOf repeats Task 3's private _coupleOf (twelve lines; Task 3's file was read-only) — one public helper, for the whole-phase review
- **Task 5.** "Past games" carries the same play-arrow glyph as rows that start something (the shell's row, not this task's) — LIST FOR THE GATE; a partner's name that changed or read as null stays until the app restarts (as in 36 Questions); a hunt that lapsed after one partner played leaves that partner no way to their own result (decision 27); the old chat picker still says "One hidden word, who spots it first" (chat_games_sheet.dart:426 — phase 5)
- **Task 6.** a decline whose own live event beats its reply does not go back — the player stays on "This hunt ended before it was played" with Back to games (truthful; as 36 Questions)
- **Task 6.** the same How-to-play-in-an-outlived-sheet throw exists in ThirtySixScaffold (thirty_six_game_ui.dart:72-84) — for the whole-phase review; in landscape on iPhone any coach bubble covers its target (Android is locked to portrait); the coach's hand on step 3 is cut by the screen edge with no bottom inset (the platform's coach); Start's title says "A 5-letter word" over a sample showing a 4-letter word found (the plan's design) — LIST FOR THE GATE
- **Task 6.** the host's second-live-stream check catches an override of the whole live stream (what ControlledLive installs), not an override of one session's stream (Riverpod does not export the type; read through dynamic)
- **Task 7.** _lineRoom copies GameFailureLine's style (a change there moves the board by a fraction; the fit test catches it for guessFailed only)
- **Task 8.** at 320×568 with both times shown the pinned buttons cut the result's board exactly on a row boundary (it looks like a finished five-row board; a word in rows 6–10 leaves "Where it was" with no green in view until scrolled) — LIST FOR THE GATE; HUNT in tiles for a viewer who never started reads like a logo (decision 30); a 17-letter unbroken name at 320 and text 1.3 breaks mid-word in its panel; a go_router route pushed over the result during a create (a notification tap) would be the one replaced, leaving the result under it quiet for good
- **Task 9.** on a resume with no connection the router's retry runs beside the hunt's own at-zero loop (12 reads / 30 s against 6) and beside the wait's poll (7 / 30 s); it stops with the first read that lands
- **Task 10.** the comment above `isOpenable` in the bubble still says a finished game is a record, with no mention of the Word Hunt exception (the new function's doc says it; the bubble is busy on main, so the edit was kept to the function and one line)
- **Final review.** F8 — 36 Questions' scaffold still throws (debug) on How to play from a settings sheet that outlived its screen (thirty_six_game_ui.dart:72-84; 3b's code, outside this phase's file rule) — phase 5: lift Word Hunt's fix into one platform helper
- **Final review.** F12 — the gear says "Leave game" where the button and the question say "Stop looking" (the row's label is the platform's; a label parameter is phase 5) — FOR THE OWNER
- **Final review.** F13 — the first opening of a session nobody was listening to costs two reads (the channel's subscribe event restarts the opening read; pre-existing for every game) — phase 5 platform item
- **Final review.** F15 — the Start screen keeps its own "could not be set up" branch the router never reaches; four members of the unedited model are read by nothing (isWaitingForPartner, userA, userB, WordHuntApiError.isTerminal); F16 — two loops ask while offline at zero after a resume (accepted)
- **Final review.** on a small phone a viewer who did NOT find the word still loses the result's headline to the scroll that shows where it was (by design; the panels stay in view); an ended Word Hunt card says only "Ended", so a player may not guess a result is inside — FOR THE OWNER
