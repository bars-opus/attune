# Games Platform — Phase 3b: 36 Questions on the Shell — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Move 36 Questions onto the shell — its own landing page with the three chapters, a session router that lands a player on the right screen from the data, every screen redrawn in purple — and fix what stops a couple finishing a journey today.

**Architecture:** The platform first takes what Truth or Dare proved and a third game would copy: a session gate, a write gate, Leave game, and the small widgets and test support around them, with Truth or Dare re-pointed onto each. Then 36 Questions gets one read of a chapter (`ThirtySixChapterSnapshot`), one pure function from that read to the screen to show, and a new session router on the gate that draws the existing screen classes; each screen stops navigating and instead re-reads the chapter. A `GameController` computes the landing state from the journey, the chapter in play and the viewer's own progress. One small migration makes a skip safe: today it can delete a partner's answer.

**Tech stack:** Flutter 3.29.1, Riverpod 2, GoRouter 10.2.0, Supabase (one PL/pgSQL function), the platform in `lib/features/games/platform/`. No new dependencies.

**Spec:** `docs/superpowers/specs/2026-11-19-games-platform-design.md` — §1.1, §1.3, §2, §3.2, §3.4, §4, §7, §9. Reference ports: Truth or Dare (`lib/features/games/truth_or_dare/`) and its plan with phase notes, `docs/superpowers/plans/2026-11-23-games-platform-phase-3a-truth-or-dare.md`. The platform contract is in the doc comments of `lib/features/games/platform/game_definition.dart`.

This is **phase 3b of 5**, in **13 tasks**.

## Global Constraints

- **Worktree only.** `/Users/user/attune/.worktrees/games-v2`, branch `feat/games-advance`. Never run commands in, or edit, `/Users/user/attune`. One commit per task; fix rounds add commits, never amend. No push, merge, rebase or deploy. Never commit `backup-before-planning-p2.sql` or `supabase/.temp/cli-latest`.
- **One server change,** approved by the owner on 2026-11-24: Task 3's migration and its SQL contract test. No other migration and no edge function; the agreed range is `20261201100000`–`20261201109999`, and `20261201100000` is Truth or Dare's. Nothing is deployed; the owner deploys.
- **Files outside Games.** Exactly these may change: `supabase/migrations/20261201100010_thirty_six_skip_keeps_partner_answer.sql` (new) and `supabase/tests/thirty_six_skip_contracts.sql` (new) (Task 3); `lib/app/routing/app_router.dart` (Task 5: one new route, one constant, one import — additive; no existing route edited, renamed or rebuilt, each one's source is pinned by hash), `test/architecture/games_untouched_test.dart` (Task 5, same change), `lib/features/chat/presentation/screens/chat_screen.dart` (Task 12: the `ChatGameDestination.thirtySixQuestions` case of `openGameRoute` only). `lib/app/text_scale_policy.dart` does not change: the new path is under `/thirtySix`.
- **Existing screens keep their class names and constructors exactly**, test seams included. New screens are allowed.
- **Repositories, models and existing providers of 36 Questions are not edited.** A screen may `ref.invalidate` an existing provider; new providers live in new files.
- **This or That is not touched.** It is on `main` and about to be played.
- **Existing tests are the authority.** Every test that passes today passes at the end. Where a test is tied to an old widget, sentence or source string, re-point the hook and keep the behaviour it names; a re-pointed test must fail when that behaviour is broken. Never delete or loosen one to get green.
- **Inside `platform/`:** no ScreenUtil units; the column is `GameContentWidth`; no blur, `MaskFilter`, `saveLayer`, `BackdropFilter` or `Opacity` widget; durations through `GameMotion.of`; hand-built controls carry `Semantics(container: true, excludeSemantics: true, onTap: …)`.
- **In every 36 Questions file this plan redraws:** no ScreenUtil units (plain logical pixels), no blur, no `Opacity` widget, no app-theme colour; durations through `GameMotion.of`; every animation is at its end state at once under reduce motion; white (`GameTheme.onGround`) for text on the purple top; a dialog, sheet or menu opened from a screen's own context is wrapped in `gameDarkTheme(context, thirtySixTheme, …)`; no `setState` after an await without a `mounted` check.
- **Text.** Shell words in `platform/game_strings.dart`; game text in the game's files, English only, no `.arb` edits. A partner with no name is "your partner" / "Your partner" through `GameStrings.partnerLabel`, never "Partner". Never "both of you", "you both" or "both ready". Raw exception text is never shown to a player. Displayed dates go through `MyDateFormat` (`lib/core/utils/date_formatter.dart`).
- **Formatting.** `dart format` new files only. Edit existing files by hand.
- **Tests.** Screen tests call `useSurface(tester, phone)` or another named surface. An assertion of absence names its positive control. A collection is asserted non-empty before it is iterated. Fit tests run under both themes in `fitThemes`. Goldens are phone-pinned, generated on macOS, and opened and looked at before commit. Every new test has been seen to fail first. A request held open in a test is a `Completer` made in the test body. A test through a session router drives the live-event stream with `ControlledLive` (Task 1); it never overrides it with an empty stream.
- **Every write goes through the platform's `GameWriteGate`** (Task 2), and the task that introduces a write tests rules 1 and 2 below for it by name: failed, in place, nothing re-read; worked, quiet until the re-read has data; worked and the re-read fails, the gate's error screen with Try again. The writes: Join, Cancel invitation, Submit, Skip, Start Chapter (invite), Play again (start), closing a chapter, Remove, End journey. The landing page's own taps run under its existing `GameTapGuard`.
- **The five rules phase 3a paid for** (each has a test in the task named in Review Focus): (1) after a write that FAILED, nothing a session router watches is invalidated; (2) after a write that WORKED, that screen's controls stay quiet until the re-read has come back with data — a re-read that fails is the error screen with Try again, never the old screen with live buttons; (3) a session screen re-reads its session when it opens; (4) a test with an empty live stream cannot see (3); (5) what the repository sends was read against the database's constraints and functions before the tasks were written — the findings are decisions 8–12.
- **Known, unrelated:** flaky `session_game_abandon`, `session_game_happy_path`, `session_game_invite`, `sound_service`, `audio_session_coordinator` (re-run the file alone); three failing pictures in `test/accessibility/w10/healing_journal_large_text_test.dart`.
- **Baseline at `840810a2`:** `flutter test test/features/games test/core/ui` → `+1743 ~4: All tests passed!`; `flutter test test/features/chat test/architecture test/accessibility` → `+1849 -3`; `flutter analyze lib/features/games test/features/games` → `81 issues found.`

## What is wrong today, and what this plan decides

Found by reading the game, its repository and the migrations it writes to. Each is a decision, recorded so it is not an accident.

**The shape**

1. **There is no session router.** Each screen replaces itself with the next and passes the question and answer along in `extra`, so a chat card cannot open a chapter, and leaving the wait loses that round's reveal for good. **Decision: a new `ThirtySixSessionRouterScreen` and route `thirtySixSession` (`/thirtySixSession`, extra: the session id). It reads the chapter once (`ThirtySixChapterSnapshot`) and shows the step `thirtySixStepFor` returns. Screens do not navigate between steps; they re-read the chapter.**
2. **What the database does not record lives for one visit.** That the player tapped Begin, and which round they have just answered and are waiting on, are held in `thirtySixVisitProvider` (auto-disposed when the chapter's screen closes). A chapter reopened starts from the data alone: the viewer's first unanswered question. So a player waits on a question only within the visit, which is today's behaviour (running ahead is kept); accepted by the owner.
3. **The six older routes stay registered and become doors.** A screen opened by its own route name (`thirtySixChapterInvitation` — the push notification still does this — and the five no navigation reaches any more) replaces that route with `thirtySixSession` for its session. The notification therefore still lands on the invitation, when the data says there is one, and on the truth when there is not (today an invitation opened after it was accepted shows a raw exception).
4. **The entry screen becomes a thin redirect to the landing page.** Left as it is, opening it creates a journey and sends an invitation with no question asked; nothing reaches it after Task 12, but a stale link would.
5. **The landing state is the controller's own** (Task 4's table), from the journey in progress, the chapter in play and the viewer's own answers. The shared card's rule stays in use for the hub's In play row and the chat card, which can therefore say "Waiting" to an inviter who can already answer. **Ruled: phase 5 fixes that at its source, with the server-side "whose move", as for Truth or Dare.**
6. **Play creates; a new journey and each next chapter ask first.** With no journey, Play creates one and invites to Chapter 1, as Play does in the other two games. After a completed journey (Play again), and for Chapter 2 and 3, the player is asked in a dialog before anything is created or sent. The first Play sending an invitation unasked is accepted: the invitation can be cancelled.
7. **The first to answer sees the reveal later through "See answers so far".** The question and waiting screens offer it once any round has both answers; it opens the chapter's answers (the redrawn chapter-history screen). Cost: it is a list, not the reveal moment, and nothing pushes it at the player.

**Found in the repository and the database (rule 5)**

8. **"Cancel invitation" always fails.** It writes `abandon_reason: 'cancelled_by_initiator'`; `game_sessions_abandon_reason_check` allows only `'inactivity'`, `'invite_expired'`, `'user_initiated'`. **Fix: the app sends `'user_initiated'`.**
9. **A chapter only becomes `active` for a partner who arrives by push.** **Fix: Join accepts, on the landing page and in the router.** A Join that fails on the landing page still opens the chapter: on its invitation, with the failure line showing above Join. A player may still answer before the partner joins (the inviter running ahead is existing behaviour, kept).
10. **The partner's answer is invisible until both have answered** (`answers_partner_read`, migration `20261018110200`), so the question screen's "{name} answered" has never shown and its skip guard has never fired. **Fix: the status is read from `session_game_round_state`, the RPC the chat card already uses.**
11. **A skip deletes every answer on the round, the partner's included; it is refused unless the chapter is `active`; and it checks nobody** — `replace_thirty_six_question` never reads `auth.uid()`, so any signed-in caller who knows the two ids can run it. **Fix (owner approved): Task 3's migration. The skip is refused when the other player has an answer on the round that is not removed, it is allowed while the chapter is `invited`, and the caller must be one of the couple** (the function has to know who is asking to know whose answer is the partner's). **The server is the guard and the app is the courtesy:** the app hides Skip once the partner is known to have answered, shows the server's refusal as "{Name} has already answered this one." and not as a failure, sends the app's language, and says any other failure in place. **The migration deploys before, or with, the app.**
12. **`game_invite_create` (the chat composer) always makes a Chapter 1 session, even in a journey that is on Chapter 2.** **Ruled: the server is left as it is — that composer path is no longer reached from the hub. The chapter in play is whichever session of the journey is invited or active, and the app plays it as it finds it.**

**Bugs fixed while redrawing** (each has a test)

13. `'Chapter $widget.chapter…'` prints the widget's name in three places (the invitation twice, the chapter completion once).
14. "Submit answer" never enables from typing.
15. A player who has answered all twelve while the partner has not meets a spinner with no back button. **Now: the waiting screen, from the data.**
16. "Play again" does nothing; "Done" goes to the app's home. **Now: Play again starts a journey (asking first); Back to games goes back.**
17. The completed chapter's "View" does nothing. **Now: it opens the chapter's answers.** "Previous" on the reveal leaves the game: removed.
18. Six screens are a `Column` that cannot scroll. **Now: every body scrolls, with its buttons pinned.**
19. The waiting screen can open the reveal twice; the reveal and both completions have no error handling; `setState` runs after awaits unguarded.
20. `inviteToChapterProvider`, `acceptChapterInvitationProvider`, `activeThirtySixJourneyProvider`, `thirtySixJourneyProvider` and `journeyChaptersProvider` are cached for the app run. **Every call site invalidates before it reads, and every screen that stands on one re-reads when it opens.**

**Words and feel**

21. The five "both" sentences are reworded (Tasks 8, 9, 11); "Level 2" in a chapter's description becomes "Chapter 2"; "{name} waiting" (which meant the opposite) becomes "{name} has not answered this one yet."
22. The game is silent today. `gameFeedbackProvider`: `tap` on Begin, Start answering and Next; `place` when an answer is sent; `reveal` when a reveal opens; `complete` from `GameCompleteScreen` at a chapter's and the journey's end.
23. **Leave game** is in the settings of a chapter in play and of Your journey, wired to the existing `abandonJourney`. The question: "End this journey?" / "The journey ends for you and {name}, and the chapter in play with it. A new journey starts again from Chapter 1." / **Keep going** / **End journey**. Wording accepted by the owner.
24. A three-step tutorial on the question screen, replayable from How to play.
25. The overview's `CommunityQuestionsEntry` moves to the landing page as **From the community**; `community_entry_test.dart`'s 36 Questions line is re-pointed to the game's file. `thirty_six_continuation_banner.dart` has no user left and is deleted.
26. **The journey-history screen stays unreachable and unedited, and Your journey does not list past journeys** in this phase. A journey that was ended cannot be re-read anywhere.

**Ruled, and left as they are**

27. **The server ends an invited chapter after 48 hours, even when its sender has been answering, and an active one 7 days after it was accepted, whatever the activity.** Not changed. Whether `expire-thirty-six-chapters` is scheduled in production is not known from the repository.
28. **There is no declining an invitation, and no withdrawing one after answering.** "Not now" only closes. Cancel invitation is offered until the sender starts answering; after that, only End journey.

**For the owner**

- Decision 12: `game_invite_create` still makes a Chapter 1 session inside a journey that is on Chapter 2 or 3.
- Decision 26: an ended journey's answers cannot be read anywhere.
- Decision 27: the 48-hour and 7-day endings, and whether the expiry function is scheduled in production.

## Before this reaches users

- **Deploy Task 3's migration before, or together with, the app,** as with Truth or Dare's. The new app on the old server: Skip before the partner has joined says "The question could not be skipped. Try again." every time, and a skip can still delete a partner's answer that the app had not yet heard of.

## Review Focus

What a person will meet that no existing test exercises. Each has a test in the task named.

1. **Reopening the game in the same app run** shows the chapter as it is now, not as it was left; a second journey after a finished one is a new journey. (Tasks 2, 5, 9, 11.)
2. **A write that works whose re-read fails** shows the error with Try again, never the old screen with live buttons. (Task 2 in the gate; Tasks 6, 8, 9, 10, 11 through the router.)
3. **A write that fails re-reads nothing**, says so in place, and can be tried again. (Tasks 6, 8, 9, 10, 11.)
4. **The partner acting while a screen is open:** an invitation accepted or cancelled, a waited-for answer arriving, a move while an answer is half typed (the words stay), an answer arriving while the chapter's answers are open. (Tasks 5, 6, 7, 8, 11.)
5. **The first to answer coming back for the reveal.** (Tasks 7, 8, 11.)
6. **Two quick taps on anything that writes** write once: Join, Cancel invitation, Submit, Skip, Remove, Start Chapter, Play. (Tasks 2, 6, 8, 9, 10, 11.)
7. **A skip when the partner has already answered,** on the server and in the app; and a skip before the partner has joined. (Tasks 3, 8.)
8. **A 400-character answer and a long partner name at 320×568,** with the keyboard up on the question. (Tasks 7, 13.)
9. **A light app theme:** the answer field and every dialog stay readable on the dark ground. (Tasks 1, 6–9, 11, 13.)
10. **An unknown partner name** is "your partner" in every sentence, button and dialog. (Tasks 4, 6–11, 13.)
11. **The notification's route** still lands on the invitation, and on the game when the invitation is already accepted. (Task 6.)

---

## File map

```
supabase/migrations/20261201100010_thirty_six_skip_keeps_partner_answer.sql   NEW
supabase/tests/thirty_six_skip_contracts.sql                                   NEW

lib/features/games/platform/
  game_strings.dart                  MOD  five shared sentences
  feel/game_motion.dart              MOD  GameMotion.breath
  feel/game_waiting_mark.dart        NEW
  shell/game_message.dart            NEW  the centred message block
  shell/game_write_status.dart       NEW  the failure line; the quiet "working" ring
  shell/game_answer_field.dart       NEW
  shell/game_material_theme.dart     MOD  gameDarkTheme
  shell/game_route_resume.dart       MOD  closeRoutesAbove
  shell/game_coach.dart              MOD  GameCoachReplay
  shell/game_session_gate.dart       NEW
  shell/game_write_gate.dart         NEW
  shell/game_leave.dart              NEW  GameLeaveScope, askToLeaveGame
  shell/game_complete_screen.dart    MOD  primaryLabel, primaryIcon
  games_catalogue.dart               MOD  36_questions -> thirtySixGame

lib/features/games/truth_or_dare/    MOD  re-pointed onto the lifted pieces (Tasks 1, 2)

lib/features/games/thirty_six_questions/
  thirty_six_game.dart                               NEW  theme, definition, controller
  domain/thirty_six_chapters.dart                    NEW  the three chapters, once
  domain/thirty_six_chapter_state.dart               NEW  snapshot, visit, step, standing, landing state
  presentation/thirty_six_session_calls.dart         NEW  the new reads, behind providers
  presentation/start_thirty_six.dart                 NEW  start a journey; invite to a chapter
  presentation/widgets/thirty_six_game_ui.dart       NEW  scaffold, cards, status screens, legacy-route mixin
  presentation/widgets/thirty_six_continuation_banner.dart   DEL
  presentation/screens/thirty_six_session_router_screen.dart NEW
  presentation/screens/ (ten of the eleven screens)  MOD  all but thirty_six_journey_history_screen.dart

lib/app/routing/app_router.dart                             MOD  + thirtySixSession
lib/features/chat/presentation/screens/chat_screen.dart     MOD  one case of openGameRoute

test/features/games/platform/support/   NEW  shell_screen.dart, ink_where_it_sits.dart, fit.dart, controlled_live.dart
test/features/games/thirty_six_questions/   NEW  support/, and a test file per task
```

Names used below: `S/` is `lib/features/games/thirty_six_questions/presentation/screens/`; `T/` is `test/features/games/thirty_six_questions/`; `providers` is `lib/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart`. That file declares its own `supabaseClientProvider`, `currentUserIdProvider`, `currentRelationshipIdProvider` and `partnerNameProvider`; the first three clash with `lib/features/games/presentation/providers/games_hub_providers.dart`, so a file importing both uses `hide`, as `truth_or_dare_game.dart` does. The platform reads the hub's; the game reads its own; a test overrides both.

---

### Task 1: The pieces three games share, and the test support

Moves, not rewrites: each piece is Truth or Dare's code as it is today, with the game's palette replaced by the `GameTheme` constants it already resolved to. Truth or Dare keeps every public name and delegates.

**Files:**
- Create: `lib/features/games/platform/feel/game_waiting_mark.dart`, `platform/shell/game_message.dart`, `platform/shell/game_write_status.dart`, `platform/shell/game_answer_field.dart`
- Modify: `platform/game_strings.dart`, `platform/feel/game_motion.dart`, `platform/shell/game_material_theme.dart`, `platform/shell/game_route_resume.dart`, `platform/shell/game_coach.dart`; in `lib/features/games/truth_or_dare/presentation/`: `widgets/truth_or_dare_game_ui.dart`, `screens/truth_or_dare_session_router_screen.dart`, `screens/truth_reveal_screen.dart`, `screens/card_flip_screen.dart`
- Create (tests): `test/features/games/platform/support/shell_screen.dart`, `ink_where_it_sits.dart`, `fit.dart`, `controlled_live.dart`; `test/features/games/platform/game_shared_pieces_test.dart`
- Modify (tests): `test/features/games/truth_or_dare/support/shell_screens.dart`, `truth_or_dare_fit_test.dart` (delegation only)

**Interfaces:**
- Consumes: `TruthOrDareWaitingMark`, `_Message`, `_WriteState`, `TruthOrDareRoundFailure`, `_AnswerField`, `_replayCoach`, `truthOrDareDarkTheme` as they stand; `truthOrDareInkWhereItSits`, `truthOrDareBackdropAt`, `expectDialogReadable`, `pumpTruthOrDareScreen`, `_TutorialSeen` and the fit loop's body in the tests.
- Produces:

```dart
// platform/game_strings.dart
static const String somethingWentWrong = 'Something went wrong.';
static const String tryAgain = 'Try again';
static const String signInToContinue = 'Please sign in to continue.';
static const String notThrough = 'That did not go through. Try again.';
static const String working = 'Working';

// platform/feel/game_motion.dart
/// One breath of a waiting mark: a loop's period. Never run under reduced motion.
static const Duration breath = Duration(milliseconds: 1800);

// platform/feel/game_waiting_mark.dart -- TruthOrDareWaitingMark, moved
class GameWaitingMark extends StatefulWidget { const GameWaitingMark({super.key, this.color = GameTheme.onGround}); }

// platform/shell/game_message.dart -- the router's _Message, moved
class GameMessage extends StatelessWidget {
  const GameMessage({super.key, required this.icon, required this.title, this.message, this.below});
}

// platform/shell/game_write_status.dart -- TruthOrDareRoundFailure and _WriteState, moved
class GameFailureLine extends StatelessWidget { const GameFailureLine({super.key, required this.text}); }
/// Above a screen's buttons: the failure in plain words, or a still ring
/// announced once as GameStrings.working, or nothing.
class GameWriteStatus extends StatelessWidget {
  const GameWriteStatus({super.key, required this.working, required this.failed, this.failureText = GameStrings.notThrough});
}

// platform/shell/game_answer_field.dart -- the truth screen's _AnswerField, moved
class GameAnswerField extends StatefulWidget {
  const GameAnswerField({super.key, required this.controller, required this.hint, required this.onChanged,
      this.readOnly = false, this.maxLength = 200, this.focusNode});
}

// platform/shell/game_material_theme.dart
/// The game's dark theme over [child]: for a dialog, sheet or menu opened from above the backdrop.
Widget gameDarkTheme(BuildContext context, GameTheme theme, {required Widget child});

// platform/shell/game_route_resume.dart
/// Closes whatever is open over [context]'s route: a settings sheet, a dialog.
void closeRoutesAbove(BuildContext context);

// platform/shell/game_coach.dart
/// For a screen whose How to play replays its tutorial: hand [coachReplay] to
/// GameCoach.replay and [replayCoach] to the settings sheet.
mixin GameCoachReplay<T extends StatefulWidget> on State<T> {
  int get coachReplay;
  /// Closes what is open over this screen, then shows the tutorial from step one.
  void replayCoach();
}

// test/features/games/platform/support/shell_screen.dart
typedef GameShellScreen = ({Widget Function() build, List<Override> Function() overrides,
    Future<void> Function(WidgetTester tester)? then});
Future<void> pumpGameScreen(WidgetTester tester, GameShellScreen screen,
    {Size size = phone, bool reduceMotion = true, double textScale = 1, ThemeData? theme});
/// A tutorial store that has seen every game's tutorial.
Override tutorialsSeen();

// .../support/ink_where_it_sits.dart
Color gameBackdropAt(GameTheme theme, double y, double height);
List<({String text, double contrast, double needed})> inkWhereItSits(WidgetTester tester, {required GameTheme theme});
void expectDialogReadable(WidgetTester tester, List<String> texts);

// .../support/fit.dart -- the body of truth_or_dare_fit_test's loop, after the pump
/// No overflow; each of [pinned] whole on screen, in order, its words inside it;
/// [lead] on screen with at least 24 px of it above the first pinned control.
void expectFits(WidgetTester tester, {required Size surface, required List<Finder> pinned, required Finder lead});

// .../support/controlled_live.dart
/// The live-event stream of a session, driven by the test.
class ControlledLive {
  Override get override;   // gameSessionLiveProvider, every session id
  void fire();             // a partner's move
  Future<void> close();
}
```

In Truth or Dare: `TruthOrDareWaitingMark` builds a `GameWaitingMark` with its tone colour; `TruthOrDareRoundFailure` builds a `GameFailureLine`; `truthOrDareDarkTheme` returns `gameDarkTheme(context, truthOrDareTheme, …)`; the router's `_Message` and `_WriteState` are replaced by `GameMessage` and `GameWriteStatus`; the truth screen's `_AnswerField` by `GameAnswerField`; the card flip's `_replayCoach` and counter by the mixin. In the tests, `TruthOrDareShellScreen` becomes `= GameShellScreen` and the four helpers delegate with `truthOrDareTheme`; the fit loop calls `expectFits`. No Truth or Dare test's assertions change.

- [ ] **Step 1: Write the failing tests** in `game_shared_pieces_test.dart`.

```dart
testWidgets('the waiting mark holds still under reduce motion', …);          // an Icon, no transient callbacks; control: without it, a CustomPaint
testWidgets('a message is white on the ground, with and without its line', …);
testWidgets('a failure is announced when it appears', …);                    // liveRegion; the text found
testWidgets('working is said once, and the ring is kept from a screen reader', …); // bySemanticsLabel('Working'); control: working false -> findsNothing
testWidgets('the answer field is readable in a light app', …);               // Review Focus 9: typed text and hint >= 4.5 on its panel under AppTheme.lightTheme
testWidgets('the answer field counts to its limit', …);                      // maxLength 400 -> '0/400', then '3/400'
testWidgets('gameDarkTheme makes a dialog dark in a light app', …);          // expectDialogReadable
testWidgets('replaying the tutorial closes the sheet over the screen first', …);   // a sheet open -> replayCoach -> sheet gone, coachReplay 1
testWidgets('the ink judge catches dark words on the ground', …);            // a Text in GameTheme.tileInk on GameScaffold -> a piece below its needed bar; control: white passes
testWidgets('expectFits fails a pinned button that is off the screen', …);   // expect(() => expectFits(…), throwsA(isA<TestFailure>())); control: on screen passes
testWidgets('a controlled live stream reaches a listener when fired', …);
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/platform/game_shared_pieces_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement the platform pieces,** then re-point Truth or Dare and its test support by hand.
- [ ] **Step 4: Run** `flutter test test/features/games test/core/ui` (no `--update-goldens`) — Expected: all pass, no Truth or Dare picture changed, no Truth or Dare assertion edited. `grep -rnE "[0-9)]\.(w|h|r|sp)\b" lib/features/games/platform; grep -rnE "MaskFilter|saveLayer|BackdropFilter|ImageFilter|Opacity\(" lib/features/games/platform` — Expected: no output. Analyzer: no new issue.
- [ ] **Step 5: Commit.** `git commit -m "refactor(games): the message, failure line, waiting mark, answer field and test support move into the platform (platform phase 3b, task 1)"`

---

### Task 2: The session gate, the write gate and Leave game

The three behaviours Truth or Dare's final review found by being wrong first. They are lifted as behaviour only: the gate draws no screen of its own, so Truth or Dare's pictures cannot move.

**Files:**
- Create: `lib/features/games/platform/shell/game_session_gate.dart`, `game_write_gate.dart`, `game_leave.dart`
- Modify: in `lib/features/games/truth_or_dare/presentation/`: `screens/truth_or_dare_session_router_screen.dart`, `screens/truth_reveal_screen.dart`, `screens/truth_or_dare_round_result_screen.dart`, `truth_or_dare_round_calls.dart`, `widgets/truth_or_dare_game_ui.dart`
- Test: `test/features/games/platform/game_session_gate_test.dart`, `game_write_gate_test.dart`, `game_leave_test.dart`; `test/features/games/game_session_live_test.dart` (re-pointed)

**Interfaces:**
- Consumes: `gameSessionLiveProvider`; `ControlledLive`; the router's four flags and two `when` calls, `truthOrDareWriteLandedProvider`, `_leaveGame` / `_askToLeave`, `TruthOrDareLeaveGame`, and the `_busy` / `_failed` / `_written` triples as they stand.
- Produces:

```dart
// platform/shell/game_session_gate.dart
/// Counts the writes in a session that worked, each followed by a re-read the player caused.
final gameWriteLandedProvider = StateProvider.family<int, String>((ref, sessionId) => 0);
/// Call before the re-read is asked for.
void markGameWriteLanded(ProviderContainer container, String sessionId);
/// Still being read again after a write: loading, or failed. Only data settles it.
bool gameRereading(AsyncValue<Object?> read);

class GameSessionGate extends ConsumerStatefulWidget {
  const GameSessionGate({super.key, required this.sessionId, required this.reads, this.retryAlso = const [],
      required this.signedIn, required this.loading, required this.signIn, required this.error, required this.builder});
  /// The cached reads the screen stands on: dropped when the gate opens, on
  /// every live event of the session, and by Try again.
  final List<ProviderOrFamily> reads;
  /// Dropped by Try again as well (the partner's name, the relationship).
  final List<ProviderOrFamily> retryAlso;
  final bool signedIn;
  final WidgetBuilder loading;
  final WidgetBuilder signIn;
  /// [busy] while what failed is being read again.
  final Widget Function(BuildContext context, VoidCallback retry, bool busy) error;
  final Widget Function(BuildContext context, GameGate gate) builder;
}

abstract class GameGate {
  /// [read] under the gate's rule. Loading until it has been read since the
  /// gate opened. Its last data stays through a refresh the player did not
  /// cause, even one that fails. After markGameWriteLanded, a re-read that
  /// fails is the error screen.
  Widget when<T>(ProviderListenable<AsyncValue<T>> read, {required Widget Function(T value) data});
  /// A read that does not change with the game: loading and error, no rule.
  Widget plain<T>(AsyncValue<T> read, {required Widget Function(T value) data});
  void retry();
}

// platform/shell/game_write_gate.dart
/// One write at a time from a session screen, and quiet afterwards until the game has been read again.
class GameWriteGate {
  GameWriteGate({required this.rereading, required this.onChanged});
  /// gameRereading of what the screen above re-reads. A screen that leaves
  /// once its write has worked passes `() => true`: it never opens again.
  final bool Function() rereading;
  final VoidCallback onChanged;          // the State's guarded setState
  Object? get busy;                      // the control whose write is running
  bool get failed;
  Object? get error;                     // what the last failed write threw
  bool get written;                      // a write worked; the re-read has not come back with data
  bool get quiet;                        // busy != null || written
  /// Refused while quiet. [busy] is set before the first await. A throw sets
  /// [failed] and [error], opens the gate and returns false; success sets
  /// [written]. A [GameWriteDeclined] opens the gate with nothing failed.
  Future<bool> run(Future<void> Function() write, {Object control = true});
  /// When the screen is drawn again from above (didUpdateWidget, or the build
  /// of the screen that holds the gate): opens it once [rereading] is false.
  void settle();
}
/// Thrown inside a write to say the player backed out (a dialog answered no)
/// and nothing was written. The question is asked inside `run`, so two taps
/// ask once.
class GameWriteDeclined implements Exception { const GameWriteDeclined(); }

// platform/shell/game_leave.dart
/// Around the screens of a game in play; a game's scaffold reads it when its gear is tapped.
class GameLeaveScope extends InheritedWidget {
  const GameLeaveScope({super.key, required this.onLeave, required super.child});
  final VoidCallback onLeave;
  static GameLeaveScope? maybeOf(BuildContext context);   // read, not depended on
}
/// Closes what is open over [context]'s route, then asks once, in the game's
/// dark theme. True to leave. A second tap on either answer does nothing.
Future<bool> askToLeaveGame(BuildContext context, {required GameTheme theme, required String title,
    required String message, String stayLabel = 'Stay', String leaveLabel = GameStrings.leaveGame});
```

The gate's rule is the router's, moved: per read, `settled` (read since the gate opened) and `shown` (data since the last write landed); `value.when(skipLoadingOnRefresh: settled, skipError: shown, …)`; a tick of `gameWriteLandedProvider(sessionId)` clears every `shown`; `initState` invalidates `reads` through the container; `build` listens to and watches `gameSessionLiveProvider(sessionId)` and invalidates `reads` on each event.

Truth or Dare, re-pointed: the router builds a `GameSessionGate` (reads: the session and the rounds; `retryAlso`: its relationship, partner-name and members providers; its own `_LoadingScreen`, sign-in `_StatusScreen` and `_ErrorScreen` as the three builders; `gate.when` for the session and the rounds, `gate.plain` for the partner's name and the members). `truthOrDareWriteLandedProvider` and `markTruthOrDareWriteLanded` keep their names and delegate. `TruthOrDareLeaveGame` becomes `typedef TruthOrDareLeaveGame = GameLeaveScope;`; `_askToLeave` calls `askToLeaveGame`. The truth screen, the result screen and the router's two invitation screens use a `GameWriteGate`. **The dare screen keeps its own flags:** its swap has a third outcome (refused, nothing written) the gate does not model.

`game_session_live_test.dart` requires both routers to contain `ref.watch(gameSessionLiveProvider(`. Re-point Truth or Dare's line: its router contains `GameSessionGate(`, and `game_session_gate.dart` contains `ref.watch(gameSessionLiveProvider(`. This or That's line is unchanged.

- [ ] **Step 1: Write the failing tests.** The gate tests use a counting `FutureProvider.family` of their own and a `ControlledLive`.

```dart
// game_session_gate_test.dart
testWidgets('opened a second time in one app run, it reads again and shows loading, not the last visit', …);
// Review Focus 1: one ProviderContainer; pump, remove, change the answer, pump -> loading first, then the new value; reads == 2
testWidgets('a live event reads again and keeps the screen meanwhile', …);          // fire(); held on a Completer -> the old value still drawn, no loading
testWidgets('a live refresh that fails keeps the screen and what was typed', …);    // a TextField in the data builder keeps its text
testWidgets('after a write that worked, a re-read that fails is the error', …);     // Review Focus 2: markGameWriteLanded + invalidate, the read throws -> error builder; control: without the mark, the data stays
testWidgets('Try again reads again, busy meanwhile, and drops retryAlso too', …);
testWidgets('signed out shows the sign-in screen and builds nothing else', …);
testWidgets('a second read has flags of its own', …);                               // nested when: the outer settled, the inner loading

// game_write_gate_test.dart (a probe State with one button)
testWidgets('two taps in one frame run one write', …);                              // Review Focus 6: tap, tap, no pump between -> calls == 1
testWidgets('a write that throws fails in place and can be run again', …);
testWidgets('a write that worked stays quiet until the re-read has data', …);       // rereading true -> quiet after settle(); false -> open
testWidgets('a re-read that failed keeps it shut', …);
testWidgets('a write the player backed out of opens the gate again, and nothing has failed', …);   // throws GameWriteDeclined -> run returns false, failed false, a second run goes ahead
testWidgets('a failed write keeps what it threw', …);                               // error is the exception; cleared when the next run starts

// game_leave_test.dart
testWidgets('asked with a sheet open, the sheet closes and the question shows over the game', …);
testWidgets('two taps on Leave answer once', …);
testWidgets('the question is readable in a light app', …);                          // expectDialogReadable
testWidgets('the scope hands its callback to a descendant, and none above reads null', …);
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/platform/game_session_gate_test.dart test/features/games/platform/game_write_gate_test.dart test/features/games/platform/game_leave_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement the three files.**
- [ ] **Step 4: Re-point Truth or Dare** by hand, one file at a time, running `flutter test test/features/games/truth_or_dare` after each. If a Truth or Dare test fails in a way that would need its assertion changed, stop and report it: that is the lift being wrong, not the test.
- [ ] **Step 5: Run** `flutter test test/features/games test/core/ui` — Expected: all pass; `truth_or_dare_write_reread_test.dart`, `truth_or_dare_router_flow_test.dart`, `truth_or_dare_leave_test.dart` and `this_or_that_router_reopen_test.dart` unedited. The platform greps of Task 1 — Expected: no output.
- [ ] **Step 6: Commit.** `git commit -m "refactor(games): the session gate, the write gate and Leave game move into the platform (platform phase 3b, task 2)"`

---

### Task 3: A skip never deletes a partner's answer

SQL only, and independent of the Dart work. Owner approved (decision 11).

**Files:**
- Create: `supabase/migrations/20261201100010_thirty_six_skip_keeps_partner_answer.sql`, `supabase/tests/thirty_six_skip_contracts.sql`

**Interfaces:**
- Consumes: `public.replace_thirty_six_question(p_session_id uuid, p_round_id uuid, p_locale text DEFAULT 'en') RETURNS TABLE(canonical_question_id uuid, question_text text, skips_used int)`. Its one definition is in `supabase/migrations/20260625120000_thirty_six_questions_journey.sql`; `20261017195000_security_lockdown.sql` sets its grants (revoked from `PUBLIC` and `anon`, `EXECUTE` to `authenticated`). Its refusals today are `RAISE EXCEPTION` with a sentence: 'Active 36 Questions chapter not found', 'No skips remaining', 'Round not found for chapter', 'No replacement question available'.
- Produces: the same function — same signature, return shape, `SECURITY DEFINER`, `search_path`, grants, skip limit (two a chapter) and choice of replacement — with the four changes below. The refusal a later task reads: **`RAISE EXCEPTION 'partner_answered' USING ERRCODE = '22023'`**, the shape `increment_skip_count` uses for `skip_unavailable` (`20260712125000_games_launch_hardening.sql`). The app tells it from every other refusal by `PostgrestException.message.contains('partner_answered')`, as Truth or Dare's repository tells `skip_unavailable`.

The migration is `CREATE OR REPLACE FUNCTION` with the body copied from the existing definition, and only this changed. Its header comment says what was wrong.

```sql
-- 1. The caller. There is no caller check today; the refusal in 3 needs one.
v_user uuid := auth.uid();
--    The session is found only for one of its couple. An outsider, and a call
--    with no user, get the refusal a missing session gets, so it says nothing
--    about whether the session exists. The test is an EXISTS on
--    public.relationships in that SELECT's WHERE; FOR UPDATE still locks the
--    session row alone.

-- 2. Allowed before the partner has joined:
AND status IN ('invited', 'active')        -- was: AND status = 'active'

-- 3. After the round is found, before a replacement is chosen -- and again as
--    the last statement before RETURN QUERY, so an answer that lands while the
--    function runs undoes the skip:
IF EXISTS (
  SELECT 1 FROM public.thirty_six_question_answers a
  WHERE a.round_id = p_round_id AND a.user_id <> v_user AND a.is_removed IS NOT TRUE
) THEN
  RAISE EXCEPTION 'partner_answered' USING ERRCODE = '22023';
END IF;

-- 4. Only the caller's own answer goes:
DELETE FROM public.thirty_six_question_answers
WHERE round_id = p_round_id AND user_id = v_user;      -- was: WHERE round_id = p_round_id
```

The `REVOKE` / `GRANT` lines of the lockdown migration are repeated after the function. Nothing else in the file.

**How it is run.** Docker is not running on this machine, so not `scripts/run_sql_contracts.sh`. A throwaway database on the local Postgres 17 (`/opt/homebrew/opt/postgresql@17/bin` on the `PATH`), **always named `attune_games_p3b`** — never the default name, never another database:

- Build: `ATTUNE_TEST_DB=attune_games_p3b scripts/local_pg_setup.sh --no-tests`. **Expect it to stop (exit 3) at its platform-grants step:** two Dating grants migrations fail on a clean build (`20261106110010…`, `20261107120010…`; they were failing before this work and are not this task's). Finish the two steps it skipped by hand, without `ON_ERROR_STOP`, as the phase 3a implementer did: `psql -d attune_games_p3b -f scripts/local_pg_grants.sql`, then `python3 scripts/local_pg_table_privileges.py supabase/migrations | psql -q -d attune_games_p3b`.
- One test: `psql -q -d attune_games_p3b -v ON_ERROR_STOP=1 -f supabase/tests/thirty_six_skip_contracts.sql` — exit 0 is a pass.
- The whole suite is honest once per fresh database (about 14 AI test files keep their rows): rebuild before each whole-suite run.

- [ ] **Step 1: Write the contract test first.** One file, `BEGIN; … ROLLBACK;`, in the shape of `supabase/tests/truth_or_dare_answer_test.sql`: three users (a and b a couple, c an outsider), a journey, a `36_questions` session of Chapter 1 with rounds on real Chapter 1 questions, callers set with `set_config('request.jwt.claims', …)`. Each `RAISE EXCEPTION` names the contract it protects.

```sql
-- THE ONE THAT MATTERS. b has answered round 1; a skips it.
--   -> raises SQLSTATE 22023 'partner_answered'; b's answer row is still there with its text;
--      the round's question and the session's skips_used are unchanged
-- Nobody else has answered. a has answered round 2; a skips it.
--   -> a new question (a different canonical id, the snapshot changed); a's answer on the round is gone; skips_used = 1
-- A partner's answer that was removed (is_removed) does not block.
-- Allowed while the session is 'invited'.                       (a second session, status 'invited')
-- The limit holds: with skips_used = 2 -> 'No skips remaining'.
-- An outsider (c) -> 'Active 36 Questions chapter not found'; nothing changed.
-- No user at all (the claim cleared) -> the same refusal.
-- A completed and an abandoned session -> the same refusal.
-- anon may not execute it.                                      (has_function_privilege)
```

- [ ] **Step 2: Run it and watch it fail.** Build the database (the migration does not exist yet), then the one test. Expected: the first assertion raises — the partner's answer was deleted. If no local Postgres can be started, stop and report that plainly; do not claim the test ran.
- [ ] **Step 3: Write the migration.** Before writing, read every trigger on `thirty_six_question_answers` and `game_session_rounds` (`grep -n "ON public.thirty_six_question_answers\|ON public.game_session_rounds" supabase/migrations/*.sql`) and say in the report what fires on the `DELETE` and the `UPDATE`; it must be what fired before.
- [ ] **Step 4: Run.** Apply the migration to the same database (`psql -d attune_games_p3b -v ON_ERROR_STOP=1 -f supabase/migrations/20261201100010_thirty_six_skip_keeps_partner_answer.sql`), then the one test — Expected: exit 0. Then rebuild from nothing and run every file in `supabase/tests/*.sql` once — Expected: the new file passes, the build applies one migration more with the same failures as before, and no test fails that did not fail before the migration (record both lists; phase 3a recorded three unrelated failures: `couple_profile`, `forum_retirement`, `together_rituals`).
- [ ] **Step 5: Commit.** `git commit -m "fix(games): a 36 Questions skip never deletes a partner's answer, and works before the partner has joined (platform phase 3b, task 3)"`

---

### Task 4: One read of a chapter, and what it means

No screen. The decisions every later task stands on, as pure functions with their tables tested.

**Files:**
- Create: `lib/features/games/thirty_six_questions/domain/thirty_six_chapters.dart`, `domain/thirty_six_chapter_state.dart`, `presentation/thirty_six_session_calls.dart`
- Test: `T/support/thirty_six_fakes.dart`, `T/thirty_six_state_test.dart`, `T/thirty_six_calls_test.dart`

**Interfaces:**
- Consumes: `ThirtySixQuestionJourney`, `ThirtySixQuestionChapter`, `ThirtySixQuestionRepository` (`getActiveJourney`, `getJourneyChapters`); `thirtySixQuestionRepositoryProvider`, `supabaseClientProvider`, `currentUserIdProvider`, `currentRelationshipIdProvider`, `thirtySixJourneysProvider` (all `providers`); `markGameWriteLanded`, `gameRereading`; `GameLandingState`, `GameStrings`.
- Produces:

```dart
// domain/thirty_six_chapters.dart
@immutable
class ThirtySixChapterInfo { const ThirtySixChapterInfo({required this.number, required this.name, required this.description}); }
const List<ThirtySixChapterInfo> thirtySixChapters;   // 1 Warm Up, 2 Deeper, 3 Vulnerable
String thirtySixChapterName(int chapter);              // 'Deeper'; 'Chapter 4' for a number not listed
String thirtySixChapterTitle(int chapter);             // 'Chapter 2: Deeper'
String thirtySixChapterDescription(int chapter);       // '' for a number not listed

// domain/thirty_six_chapter_state.dart
@immutable
class ThirtySixRoundView {
  const ThirtySixRoundView({required this.id, required this.number, required this.question, required this.bothAnswered,
      this.myAnswerId, this.myAnswer, this.myAnswerRemoved = false, this.partnerAnswer, this.partnerAnswerRemoved = false});
  /// The viewer has done their part: an answer of theirs not removed, or a round already revealed.
  bool get answeredByMe;
}

/// One chapter session as the signed-in player may see it.
@immutable
class ThirtySixChapterSnapshot {
  const ThirtySixChapterSnapshot({required this.sessionId, required this.journeyId, required this.chapter,
      required this.status, required this.viewerStarted, this.abandonReason, this.skipsUsed = 0, required this.rounds});
  /// From the three reads: the game_sessions row, its game_session_rounds rows
  /// and the thirty_six_question_answers rows the viewer may read.
  factory ThirtySixChapterSnapshot.fromRows({required Map<String, dynamic> session,
      required List<Map<String, dynamic>> rounds, required List<Map<String, dynamic>> answers, required String viewerId});
  final List<ThirtySixRoundView> rounds;   // by round_number
  ThirtySixRoundView? get openRound;       // the first not answeredByMe
  ThirtySixRoundView? get waitingRound;    // the first not bothAnswered
  ThirtySixRoundView? round(String? id);
  int get myAnswerCount;
  bool get anyRevealed;
  bool get allRevealed;                    // not empty, and every round bothAnswered
}

@immutable
class ThirtySixVisit {
  const ThirtySixVisit({this.begun = false, this.lookingAtRoundId});
  ThirtySixVisit began();
  ThirtySixVisit lookingAt(String? roundId);
}

enum ThirtySixStepKind { notFound, ended, invitation, invitationSent, introduction, question, waiting, reveal, completion }
@immutable
class ThirtySixStep { const ThirtySixStep(this.kind, [this.round]); }
ThirtySixStep thirtySixStepFor(ThirtySixChapterSnapshot? chapter, ThirtySixVisit visit);

@immutable
class ThirtySixStanding {
  const ThirtySixStanding({this.journey, this.chapters = const [], this.openSessionId, this.open, this.lastJourney});
  final ThirtySixQuestionJourney? journey;             // in progress
  final List<ThirtySixQuestionChapter> chapters;       // its newest session per chapter
  final String? openSessionId;                         // the chapter in play: invited or active
  final ThirtySixChapterSnapshot? open;                // null when its read failed
  final ThirtySixQuestionJourney? lastJourney;         // the newest journey, when none is in progress
}
GameLandingState thirtySixLandingState(ThirtySixStanding standing, {String? partnerName});

// presentation/thirty_six_session_calls.dart
/// Reads one chapter session whole. Null when there is none or nobody is signed in.
final thirtySixChapterReaderProvider = Provider<Future<ThirtySixChapterSnapshot?> Function(String sessionId)>(…);
final thirtySixChapterSnapshotProvider = FutureProvider.family<ThirtySixChapterSnapshot?, String>(…);   // through the reader
final thirtySixStandingProvider = FutureProvider<ThirtySixStanding>(…);
final thirtySixVisitProvider = StateProvider.autoDispose.family<ThirtySixVisit, String>((ref, sessionId) => const ThirtySixVisit());
/// session_game_round_state: true only when the partner has answered the first
/// round not answered by each, and the player has not. Null when it cannot be told.
final thirtySixPartnerAnsweredProvider = Provider<Future<bool?> Function(String sessionId)>(…);
/// The landing page's Join failed for this session: the invitation opens with
/// its failure line already showing, and clears this.
final thirtySixJoinFailedProvider = StateProvider.family<bool, String>((ref, sessionId) => false);
/// A write of the player's worked: the router is told, then the chapter is read again.
void refreshThirtySixChapter(ProviderContainer container, String sessionId);
bool thirtySixChapterRereading(ProviderContainer container, String sessionId);
```

The step, in this order (`reveal(x)` is `ThirtySixStep(ThirtySixStepKind.reveal, x)`, and so on):

```dart
if (chapter == null || chapter.rounds.isEmpty) return notFound;
if (chapter.status == 'abandoned') return ended;
if (chapter.status == 'invited' && !chapter.viewerStarted) return invitation;
final looking = chapter.round(visit.lookingAtRoundId);
if (looking != null && looking.bothAnswered) return reveal(looking);
if (looking != null && looking.answeredByMe) return waiting(looking);
if (chapter.status == 'completed' || chapter.allRevealed) return completion;
final open = chapter.openRound;
if (open == null) return waiting(chapter.waitingRound!);
if (chapter.myAnswerCount == 0 && !visit.begun) {
  return chapter.status == 'invited' ? invitationSent : introduction;
}
return question(open);
```

The landing state (N is the chapter; `sessionId` is `openSessionId`; `partnerName` is passed on only when `GameStrings.partnerKnown`):

| Standing | Status | Caption |
|---|---|---|
| No journey in progress; `lastJourney` is completed | `finished` | – |
| No journey in progress otherwise | `fresh` | – |
| A journey in progress, no chapter in play | `fresh` | `Chapter N is next` (N = `journey.nextChapter`) |
| A chapter in play whose read failed (`open == null`) | `yourTurn` | – |
| Invited, and the partner sent it | `invited` | `Chapter N · 12 questions` |
| The viewer has a question to answer | `yourTurn` | `Chapter N · Question q of 12` |
| The viewer has answered all; some are not yet revealed | `waiting` | `Chapter N · All 12 answered` |
| Every question revealed | `yourTurn` | `Chapter N · Ready to finish` |

The standing provider: the game's own relationship read (null → an empty standing); `getActiveJourney`; with none, `lastJourney` is the first of `ref.refresh(thirtySixJourneysProvider.future)`; with one, `getJourneyChapters`, the chapter in play is the invited or active one (preferring `journey.nextChapter`), read through `thirtySixChapterReaderProvider` inside a `try` (a failure leaves `open` null). The reader's three reads: `game_sessions` by id (`maybeSingle`), `game_session_rounds` by `session_id` ordered by `round_number`, `thirty_six_question_answers` with `round_id` in those rounds. Descriptions: 1 "The conversation starts here. Let's get comfortable together."; 2 "You have warmed up together. Chapter 2 goes deeper."; 3 "You have gone deeper than most couples do. Chapter 3 is the most vulnerable."

- [ ] **Step 1: Write the failing tests.** The fakes give a mocktail `ThirtySixQuestionRepository`, builders (`thirtySixJourney`, `thirtySixChapter`, `thirtySixRoundView`, `thirtySixSnapshot`), and `thirtySixOverrides(…)`, which overrides both sets of same-named providers, the reader and the partner's name.

```dart
// thirty_six_state_test.dart
test('the chapter names and titles', …);                                   // thirtySixChapterTitle(2) == 'Chapter 2: Deeper'; (4) == 'Chapter 4'
test('fromRows keeps the viewer\'s answers and the partner\'s revealed ones apart', …);
test('a removed answer on a revealed round is not asked again', …);        // answeredByMe true; control: removed on an open round -> false
test('the step, row by row', …);                                           // one expectation per line of the algorithm above, in its order
test('an inviter who has answered nothing sees the invitation sent, then the question once begun', …);
test('a round just answered is waited on, then revealed, then left', …);   // lookingAt set: not both -> waiting; both -> reveal; cleared -> question
test('all answered and the partner behind is the wait, not a dead end', …);// decision 15: waiting(waitingRound)
test('a chapter with no rounds is not found', …);
test('the landing state, row by row', …);                                  // every row of the table, status and caption
test('an inviter with a question to answer is your turn, not waiting', …); // status invited, viewerStarted -> yourTurn
test('an unknown partner is not named', …);                                // Review Focus 10: partnerName 'Partner' -> state.partnerName null

// thirty_six_calls_test.dart (ProviderContainer)
test('the standing: no relationship, no journey, between chapters, a chapter in play', …);
test('the standing prefers the journey\'s next chapter, and takes a replayed one when it is all there is', …);   // decision 12
test('a chapter in play whose read fails still names its session', …);
test('refreshing a chapter tells the router first, then reads again', …);  // gameWriteLandedProvider +1 before the reader's second call
test('a visit is forgotten when nobody is looking', …);                    // autoDispose: listen, set, close, read -> the default
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/thirty_six_questions` — Expected: compile errors.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test test/features/games` — Expected: all pass. Analyzer: no new issue.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): one read of a 36 Questions chapter, and the screen and landing state it means (platform phase 3b, task 4)"`

---

### Task 5: The game's frame, the session router and its route

**Files:**
- Create: `lib/features/games/thirty_six_questions/thirty_six_game.dart`, `presentation/widgets/thirty_six_game_ui.dart`, `S/thirty_six_session_router_screen.dart`
- Modify: `lib/app/routing/app_router.dart`, `test/architecture/games_untouched_test.dart`
- Test: `T/support/shell_screens.dart`, `T/thirty_six_router_test.dart`, `T/thirty_six_golden_test.dart`; `test/features/games/game_session_live_test.dart` (one path added)

**Interfaces:**
- Consumes: Tasks 1, 2 and 4's Produces; `GameScaffold`, `GameTile`, `GamePrimaryButton`, `showGameSettingsSheet`, `showGameHowToPlay`, `GameLetterTiles`, `gameGlyphFor`, `gameTypeDisplayName`; the six screen classes with their constructors as they are.
- Produces:

```dart
// thirty_six_game.dart
const GameTheme thirtySixTheme = GameTheme(primary: GameColors.thirtySixQuestions);
/// Task 10 adds its controller and puts it in the catalogue.
final GameDefinition thirtySixGame;

// presentation/widgets/thirty_six_game_ui.dart
/// With [question]: 'Question 5 of 12' over the chapter's title. With [chapter]
/// alone: [title] over the chapter's title. The body always scrolls, centred
/// when it fits; [bottom] is pinned. The gear opens the settings, with Leave
/// game when a GameLeaveScope is above.
class ThirtySixScaffold extends StatelessWidget {
  const ThirtySixScaffold({super.key, required this.child, this.title = '36 Questions', this.chapter,
      this.question, this.questions = 12, this.onBack, this.onHowToPlay, this.bottom});
}
/// The question, on a white tile in the tiles' dark ink.
class ThirtySixQuestionCard extends StatelessWidget { const ThirtySixQuestionCard({super.key, required this.question, this.compact = false}); }
/// One person's answer on a dark panel: [label] over [text]; [muted] for a line that is not an answer.
class ThirtySixAnswerPanel extends StatelessWidget { const ThirtySixAnswerPanel({super.key, required this.label, required this.text, this.muted = false, this.trailing}); }
class ThirtySixLoadingScreen extends StatelessWidget { const ThirtySixLoadingScreen({super.key}); }
class ThirtySixStatusScreen extends StatelessWidget {
  const ThirtySixStatusScreen({super.key, required this.icon, required this.title, this.message,
      this.actionLabel, this.onAction, this.busy = false});
}
/// thirtySixChapterInvitation, thirtySixChapterIntroduction, thirtySixQuestion,
/// thirtySixWaiting, thirtySixReveal, thirtySixChapterCompletion
const Set<String> thirtySixLegacyRouteNames;
/// For the six screens the router draws. Opened by its older route name, a
/// screen replaces that route with thirtySixSession for [legacySessionId]
/// after its first frame. Known from the first didChangeDependencies on; a
/// screen being replaced starts no write and plays no sound.
mixin ThirtySixLegacyRoute<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  String get legacySessionId;
  bool get openedByLegacyRoute;
}

// S/thirty_six_session_router_screen.dart
class ThirtySixSessionRouterScreen extends ConsumerStatefulWidget {
  const ThirtySixSessionRouterScreen({super.key, required this.sessionId});
  final String sessionId;
}

// lib/app/routing/app_router.dart
static const String thirtySixSession = '/thirtySixSession';   // in RouteNames
// name 'thirtySixSession', extra: the session id (String)
```

`thirtySixGame`: title from `gameTypeDisplayName('36_questions')`, collection label "Go deeper", tagline "A slow, guided way to feel closer", icon `gameGlyphFor('36_questions')`, hero `GameLetterTiles(word: '36', tileSize: 52)` — all as the catalogue has them today, so no hub picture changes.

```dart
howToPlay: [
  'Three chapters of twelve questions. Each chapter goes a little deeper.',
  'You each answer the same question, in your own words.',
  'Answers are shown once you have each answered, never before.',
  'A chapter has two skips between you.',
  'There is no clock. A chapter can wait for days.',
],
```

The router is a `GameSessionGate` (reads: `thirtySixChapterSnapshotProvider(sessionId)`; `retryAlso`: the game's `currentRelationshipIdProvider` and `partnerNameProvider`; `signedIn`: the game's `currentUserIdProvider` is not null; loading `ThirtySixLoadingScreen`; sign-in and error `ThirtySixStatusScreen` with `GameStrings.signInToContinue`, and `GameStrings.somethingWentWrong` with **Try again**). Inside, `thirtySixStepFor(chapter, ref.watch(thirtySixVisitProvider(sessionId)))` picks the screen. The partner's name is never waited for.

| Step | Draws |
|---|---|
| `notFound` | Status: "This chapter could not be found." / **Back to games** (`maybePop`) |
| `ended` | Status: "This invitation has ended" + "Invitations last 48 hours. Start the chapter again from 36 Questions." when `abandonReason == 'invite_expired'`; otherwise "This chapter has ended" + "Start again from 36 Questions whenever you like." / **Back to games** |
| `invitation` / `invitationSent` | `ThirtySixChapterInvitationScreen(sessionId, chapter, isInitiator: false / true)` |
| `introduction` | `ThirtySixChapterIntroductionScreen(sessionId, chapter)` |
| `question` | `ThirtySixQuestionScreen(key: ValueKey('thirty-six-question-${round.id}-${round.question}'), sessionId, chapter)` |
| `waiting` / `reveal` | `ThirtySixWaitingScreen` / `ThirtySixRevealScreen`, keyed by the round's id; `roundId`, `roundNumber`, `questionText` from the round, `totalRounds: chapter.rounds.length`, `answerText` / `userAnswer`: `round.myAnswer ?? ''` |
| `completion` | `ThirtySixChapterCompletionScreen(sessionId, chapter)` |

The six screens are redrawn in Tasks 6–9; until then the router embeds them as they are, and nothing in the app opens the router. **Only the steps the router draws itself are tested here**; each later task adds its step's tests through the router. The route is added now, not with the chat's edit in Task 12, because from Task 6 on a redrawn screen opened by its older route replaces itself with this one.

The route goes directly after the `thirtySixJourneyOverview` route, shaped like `truthOrDareSessionRouter`'s: `routeExtra<String>(state)`; null → `const Scaffold(body: Center(child: Text('Chapter unavailable.')))`.

- [ ] **Step 1: Write the failing tests.** `shell_screens.dart` gives `routerScreen(snapshot, {partnerName, live})` as a `GameShellScreen` and `pumpThirtySixScreen`.

```dart
// thirty_six_router_test.dart
testWidgets('the header reads the question over the chapter', …);                   // ThirtySixScaffold(chapter: 2, question: 5): 'Question 5 of 12', 'Chapter 2: Deeper'
testWidgets('a body taller than the phone scrolls, and its button stays pinned', …);// a 400-character child at 320x568: no overflow; the bottom's rect inside the screen
testWidgets('the gear opens settings, with Leave game only under a leave scope', …);// control: with a GameLeaveScope, GameStrings.leaveGame is found
testWidgets('a chapter that was ended says so, and Back to games goes back', …);
testWidgets('an invitation that ran out says it ran out', …);                       // 'This invitation has ended'
testWidgets('a session that is not there says so', …);
testWidgets('signed out, it asks to sign in', …);
testWidgets('a first read that fails shows the error; Try again reads again', …);   // no 'Exception' text; control: the plain sentence found
testWidgets('opened again in the same app run, it shows the chapter as it is now', …);
// Review Focus 1, rule 3: one container; an ended chapter (user_initiated), popped; the reader now answers invite_expired; opened again -> the new sentence; reads == 2
testWidgets('a partner\'s move reads the chapter again', …);                        // Review Focus 4, rule 4: ControlledLive.fire() -> reads + 1 and the new sentence
testWidgets('everything written on the router\'s own screens can be read, in a light app too', …);   // inkWhereItSits(theme: thirtySixTheme), the list of screens asserted non-empty
test('the route exists under the /thirtySix prefix and builds the router', …);      // namedLocation('thirtySixSession') == '/thirtySixSession'; the builder returns a ThirtySixSessionRouterScreen with the id; no extra -> 'Chapter unavailable.'
```

`game_session_live_test.dart`: add the 36 Questions router to the files that must contain `GameSessionGate(`. `games_untouched_test.dart`: add `'thirtySixSession': '/thirtySixSession'` to `_gamesRoutes` and to `_gamesRouteSource` with an empty hash.

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/thirty_six_questions test/architecture/games_untouched_test.dart` — Expected: compile errors, and "thirtySixSession changed".
- [ ] **Step 3: Implement.** Add the route, the constant and the import by hand; do not format `app_router.dart`. Put the hash the failing test reports into `_gamesRouteSource`.
- [ ] **Step 4: Run** `flutter test test/features/games test/core/ui` — Expected: all pass. Then `flutter test test/architecture test/app/routing test/app/text_scale_policy_test.dart`, which was run and recorded before the route was added — Expected: the same result, with `text_scale_routes_test.dart` and `app_router_sign_in_test.dart` unedited. `git diff --stat lib/app/routing/app_router.dart` — Expected: about fifteen added lines, none removed. Goldens `ended.phone.png`, `error.phone.png`, `loading.phone.png`, generated and **opened**: purple at the top fading to the dark ground; white words; the white pill.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): 36 Questions' frame, its session router and the route to it (platform phase 3b, task 5)"`

---

### Task 6: The invitation and the chapter's introduction

**Files:**
- Modify: `S/thirty_six_chapter_invitation_screen.dart`, `S/thirty_six_chapter_introduction_screen.dart`
- Test: `T/thirty_six_invitation_test.dart`; `test/features/games/thirty_six_cancel_invite_test.dart` (re-pointed); goldens added to `T/thirty_six_golden_test.dart`

**Interfaces:**
- Consumes: `ThirtySixScaffold`, `ThirtySixLegacyRoute`, `GameMessage`, `GameWaitingMark`, `GameWriteStatus`, `GameWriteGate`, `GamePrimaryButton`, `GameSecondaryButton`, `gameFeedbackProvider`; `acceptChapterInvitationProvider(sessionId)`, the repository's `updateChapterStatus`; `thirtySixVisitProvider`, `thirtySixJoinFailedProvider`, `refreshThirtySixChapter`, `thirtySixChapterRereading`; `thirtySixChapterTitle`, `thirtySixChapterDescription`.
- Produces: both screens keep their constructors exactly (the introduction becomes a `ConsumerStatefulWidget`; its constructor is not `const` today and stays so). Neither navigates forward.

| Screen | Header | Message | Buttons |
|---|---|---|---|
| Invitation, to the invited partner | "Game invite" | "{Name} invited you to Chapter 2: Deeper" / the chapter's description, then "12 questions · about 20 minutes" | **Join**; **Not now** (pops, writes nothing) |
| Invitation, to its sender | "Invitation sent" | "Invitation sent to {name}" / "Chapter 2: Deeper. This invitation expires in 48 hours. You can start answering now." / the waiting mark | **Start answering**; **Cancel invitation** |
| Introduction | "36 Questions" over the chapter | "Chapter 2: Deeper" / the description, then "12 questions · about 20 minutes" | **Begin** |

- **Both writes go through one `GameWriteGate`** (`rereading: () => thirtySixChapterRereading(container, sessionId)`; `control` names the button, so only that one shows busy; `settle()` in `didUpdateWidget`).
- **Join:** `ref.invalidate(acceptChapterInvitationProvider(sessionId))`, then read it, inside the gate; on success `refreshThirtySixChapter`. The router then shows the introduction.
- **Cancel invitation:** `updateChapterStatus(sessionId:, status: 'abandoned', abandonReason: 'user_initiated')` (decision 8) inside the gate; on success `Navigator.of(context).maybePop()`, and with nowhere to pop `refreshThirtySixChapter`, so the router shows the chapter has ended.
- **Start answering** and **Begin** write nothing: `GameEvent.tap`, then the visit's `began()`.
- A failed write shows `GameWriteStatus` (`GameStrings.notThrough`) and re-reads nothing. The container and the visit's notifier are read before the first await.
- Opened when `thirtySixJoinFailedProvider(sessionId)` is true (the landing page's Join failed, Task 10), the invitation shows that same failure line from its first frame, and sets the provider back to false after it.
- Both use `ThirtySixLegacyRoute` (decision 3).

- [ ] **Step 1: Write the failing tests.** Screen tests pump the screen alone; "through the router" means `ThirtySixSessionRouterScreen` over a reader the test answers, with a `ControlledLive`.

```dart
testWidgets('the chapter is named, not the widget', …);
// decision 13: find.textContaining('ThirtySixChapterInvitationScreen') findsNothing; control: 'Chapter 2: Deeper' found, on both faces
testWidgets('Join accepts, and through the router the introduction follows', …);    // acceptChapterInvitation called once with the id
testWidgets('two taps on Join accept once', …);                                     // Review Focus 6
testWidgets('a Join that fails says so, re-reads nothing, and can be tried again', …);
// Review Focus 3, rule 1: reader calls unchanged after the failure; control: after a success they rise
testWidgets('a Join that worked keeps both buttons quiet while the chapter is read again', …);   // rule 2: the re-read held on a Completer -> Join busy, Not now takes no tap
testWidgets('a Join that worked, read again and failing: the error, not the invitation', …);     // Review Focus 2, through the router
testWidgets('accepted a second time in the same app run, it asks the server again', …);          // decision 20: two sessions' worth of Join -> two calls
testWidgets('Not now goes back and writes nothing', …);
testWidgets('Cancel invitation ends it with a reason the database takes', …);       // decision 8: status 'abandoned', abandonReason 'user_initiated'
testWidgets('a cancel with nowhere to go back to shows the chapter has ended', …);  // through the router
testWidgets('two taps on Cancel invitation cancel once', …);                        // Review Focus 6
testWidgets('a cancel that fails says so, re-reads nothing, and can be tried again', …);        // rule 1
testWidgets('a cancel that worked, with nowhere to go back to, keeps both buttons quiet until the chapter is back', …);   // rule 2, the re-read held
testWidgets('a cancel that worked, read again and failing: the error, not the invitation', …);  // rule 2, through the router
testWidgets('opened after the landing page\'s Join failed, it shows the failure line, once, and Join tries again', …);
// thirtySixJoinFailedProvider true -> GameStrings.notThrough found and the provider false again; control: false -> not found
testWidgets('Start answering and Begin write nothing, and the step becomes the question', …);
// the visit (held by a listener in the test) has begun; thirtySixStepFor of the same chapter is `question`; verifyNever on every write.
// The question itself is not pumped until Task 8.
testWidgets('Begin answers with the tap sound, and respects the switch', …);
testWidgets('the partner joining while the sender looks on moves the sender to the introduction', …);   // Review Focus 4: live.fire() with status active, no answers
testWidgets('the partner cancelling while the invitation is open shows it has ended', …);        // Review Focus 4
testWidgets('opened by the notification\'s route, it becomes the game', …);
// Review Focus 11: gameRouterHost with the legacy route and a thirtySixSession stand-in -> 'opened:thirtySixSession:s1'; verifyNever(acceptChapterInvitation)
testWidgets('an unknown partner is "Your partner invited you"', …);                 // Review Focus 10; never 'Partner'
testWidgets('all three are readable in a light app', …);                            // Review Focus 9
```

`thirty_six_cancel_invite_test.dart` reads the invitation's source for `onPressed: _cancelling ? null : _cancelInvitation`, `status: 'abandoned'` and `updateChapterStatus`. Keep the last two; replace the first with `abandonReason: 'user_initiated'` present and `'cancelled_by_initiator'` absent (the behaviour is the Cancel test above). The game-card half of that file is unchanged.

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/thirty_six_questions/thirty_six_invitation_test.dart` — Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test test/features/games` — Expected: all pass. Goldens `invitation.phone.png`, `invitation_sent.phone.png`, `introduction.phone.png`, generated and **opened**.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): 36 Questions' invitation can be joined and cancelled, on the shell (platform phase 3b, task 6)"`

---

### Task 7: The wait and the reveal

**Files:**
- Modify: `S/thirty_six_waiting_screen.dart`, `S/thirty_six_reveal_screen.dart`
- Test: `T/thirty_six_wait_reveal_test.dart`; `test/features/games/waiting_screens_exit_test.dart` (one row re-pointed); `thirty_six_visibility_test.dart` stays green; goldens

**Interfaces:**
- Consumes: `ThirtySixScaffold`, `ThirtySixQuestionCard`, `ThirtySixAnswerPanel`, `ThirtySixLegacyRoute`, `GameWaitingMark`, `gameFeedbackProvider`, `gameDarkTheme`; `thirtySixChapterSnapshotProvider`, `thirtySixVisitProvider`, `refreshThirtySixChapter`; the game's `partnerNameProvider`.
- Produces: both keep their constructors exactly (the waiting screen's two seams included). Neither navigates forward, and neither reads Supabase for the partner any more.

**Waiting:** the question (compact), "Your answer" and the answer, the waiting mark, "Waiting for {name}", "{Name} sees your answer once they have answered.", and **See answers so far** when any round is revealed (a `GameSecondaryButton`; it pushes `thirtySixChapterHistory` with `(sessionId:, chapter:)`). After its first frame it names its round in the visit (`lookingAt(widget.roundId)`). Its 2-second poll and its watch stay as they are (an existing test counts the poll's reads). The first of them to see the round answered by each cancels the poll and calls `refreshThirtySixChapter` **once** (decision 19); the router then shows the reveal. From then a pinned **See the answers** does the same again, for a re-read that came back unchanged. Back is `onBack: _confirmExit`: "Leave for now?", word for word as today, in the dark theme; **Leave** pops the game.

**Reveal:** the question (compact); "You" over the viewer's answer; "{Name}" over the partner's, from the snapshot's round — "This answer was removed." when removed, "{Name} has not answered yet." when there is none. The two panels are stacked, each the full width, and rise in once (`GameMotion.enter`). Opening fires `GameEvent.reveal` once. **Next** (`GameStrings.next`) fires `GameEvent.tap` and clears the visit's round; the router shows what the data says: the next question, the wait, or the chapter's end. There is no "Previous".

- [ ] **Step 1: Write the failing tests.**

```dart
testWidgets('all answered and the partner behind: the wait, with a way out', …);
// decision 15, through the router: 12 answered by the viewer, round 6 open for the partner -> 'Waiting for Ama', the Back button found
testWidgets('the wait shows what was answered, however long, without overflowing', …);   // Review Focus 8: a 400-character answer at 320x568 scrolls
testWidgets('the partner answering shows the reveal, once', …);
// Review Focus 4, through the router: live.fire() with the round revealed -> ThirtySixRevealScreen; the reader was asked once more, not twice, when the poll also sees it
testWidgets('the poll alone is enough when the live event is missed', …);           // readRound answers both_answered after 2 s -> the reveal
testWidgets('leaving the wait asks first, readably in a light app', …);             // 'Stay' stays; 'Leave' pops the router
testWidgets('the reveal shows each answer under its owner, stacked', …);            // 'You' above 'Ama'; both panels the body's width
testWidgets('a removed answer says so', …);
testWidgets('the reveal sound plays once, and not again on a re-read', …);
testWidgets('Next clears the round being looked at, so the data decides what is next', …);       // the visit's round is null; the hops to the question and to the chapter's end are pumped in Tasks 8 and 9
testWidgets('Next leads to the wait when the viewer has no question left and the partner does', …);
testWidgets('there is no Previous', …);                                             // control: 'Next' found
testWidgets('under reduce motion the answers are there on the next frame', …);
testWidgets('opened by their older routes, both become the game', …);
testWidgets('an unknown partner is "your partner" on both', …);                     // Review Focus 10
```

`waiting_screens_exit_test.dart`: the 36 Questions row's exit becomes `'onBack: _confirmExit'`, as the other two rows' were; `showDialog` still required.

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/thirty_six_questions/thirty_six_wait_reveal_test.dart` — Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test test/features/games` — Expected: all pass, `thirty_six_visibility_test.dart`'s waiting test with its assertions unedited. Goldens `waiting.phone.png`, `reveal.phone.png`, `reveal_removed.phone.png`, generated and **opened**.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): 36 Questions' wait and reveal come from the chapter, not from the screen before (platform phase 3b, task 7)"`

---

### Task 8: The question

**Files:**
- Modify: `S/thirty_six_question_screen.dart`
- Test: `T/thirty_six_question_test.dart`; `test/features/games/thirty_six_question_layout_test.dart` and `thirty_six_visibility_test.dart` (hooks re-pointed); goldens

**Interfaces:**
- Consumes: `ThirtySixScaffold`, `ThirtySixQuestionCard`, `ThirtySixLegacyRoute`, `GameAnswerField`, `GameFailureLine`, `GameWriteGate`, `GameWriteDeclined`, Task 3's `partner_answered` refusal (a `PostgrestException` whose message contains it), `GameCoach` / `GameCoachStep`, `GameCoachReplay`, `gameFeedbackProvider`, `gameDarkTheme`; the repository's `submitAnswer` and `useSkip`; `thirtySixChapterSnapshotProvider`, `thirtySixPartnerAnsweredProvider`, `thirtySixVisitProvider`, `refreshThirtySixChapter`, `thirtySixChapterRereading`; `currentLocaleProvider` (`lib/core/providers/locale_provider.dart`); `appContentVisibleProvider`.
- Produces: `ThirtySixQuestionScreen` keeps its constructor and three seams exactly. It never navigates forward.

The open round comes from `loadOpenRound` when given, else from the snapshot's `openRound`. Whether the partner has answered comes from `readPartnerAnswered` when given, else from `thirtySixPartnerAnsweredProvider` (decision 10); it is read when the screen opens, when the app is on screen again (as today) and when `watchRound` fires.

The body, top to bottom: the question card; "Your answer"; `GameAnswerField(maxLength: 400, hint: 'A sentence or two is enough...')`; "{Name} sees your answer once you have each answered."; the status line, "{Name} has answered this one." or "{Name} has not answered this one yet."; **See answers so far**, as on the waiting screen (drawn only when the snapshot has `anyRevealed`). Pinned: the notice or failure line, then **Submit answer** (primary) over **Skip question** (secondary; not drawn once the partner is known to have answered). Both writes go through one `GameWriteGate` (`rereading: () => thirtySixChapterRereading(container, sessionId)`; `control` names the button; `settle()` in `didUpdateWidget`).

**Submit answer** enables as the player types (decision 14). Under 20 characters the "Short answer" dialog asks first, word for word as today, in the game's dark theme. Then, in the write gate: `submitAnswer`; on success `GameEvent.place`, the visit's `lookingAt(roundId)`, `refreshThirtySixChapter` — the router shows the wait or the reveal. A failure: "Your answer could not be sent. Try again."; nothing is re-read; what was typed stays.

**Skip question.** The server is the guard (Task 3); the app is the courtesy. It may be used before the partner has joined.
1. `skipsUsed >= 2` (from the snapshot) → the notice "No skips remaining (max 2 per chapter)", and nothing is written.
2. Inside the gate: the "Skip this question?" dialog, word for word as today, in the dark theme; **Cancel** throws `GameWriteDeclined`.
3. Then `useSkip(sessionId:, roundId:, locale: ref.read(currentLocaleProvider).languageCode)`.
   - It worked: `GameEvent.tap` and `refreshThirtySixChapter` (the router re-keys the screen on the new question, so the field is empty).
   - The server refused because the partner has answered (a `PostgrestException` whose message contains `partner_answered`): this is not a failure. The notice reads "{Name} has already answered this one.", the status line turns to answered, Skip goes, nothing is re-read, and the gate is open again (caught inside the write and turned into `GameWriteDeclined`).
   - Anything else: "The question could not be skipped. Try again."; nothing is re-read.

The tutorial: `GameCoach(gameType: '36_questions')` around the body, three steps — the question card, "Read the question. There is no clock."; the field, "Write your answer. A sentence or two is enough."; no target, "{Name} answers the same question. You see each other's answers once you have each answered." How to play from the gear replays it (`GameCoachReplay`).

- [ ] **Step 1: Write the failing tests.**

```dart
testWidgets('Submit answer enables as the player types', …);                        // decision 14: before typing onTap null (the control); after 'Yes, I would.' not null
testWidgets('a short answer asks first, readably in a light app', …);               // expectDialogReadable; 'Keep writing' sends nothing
testWidgets('sending saves the answer once and re-reads the chapter, without navigating', …);   // submitAnswer once with round, user and trimmed text; the route recorder saw nothing
testWidgets('two taps on Submit send once', …);                                     // Review Focus 6
testWidgets('a send that fails says so, re-reads nothing, keeps the words, and can be sent again', …);   // Review Focus 3
testWidgets('a send that worked keeps the field and both buttons quiet until the chapter is back', …);   // rule 2, through the router, the re-read held
testWidgets('a send that worked, read again and failing: the error, not the question', …);      // Review Focus 2
testWidgets('Begin, and Start answering, lead to the first question', …);                       // through the router, from Task 6's two screens
testWidgets('answering first leads to the wait; answering second leads to the reveal', …);      // through the router
testWidgets('after a reveal, Next shows the next question', …);
testWidgets('coming back after leaving the wait lands on the next question, with the answers one tap away', …);
// Review Focus 5: a fresh router, the round now revealed -> the question for the next round, 'See answers so far' found
testWidgets('a partner\'s move while an answer is half typed keeps the words', …);  // Review Focus 4: live.fire(), the same open round -> the field's text unchanged
testWidgets('the partner\'s answer is read from the round state, and re-read on return', …);    // decision 10: the provider called, not the answers table; 'Ama has answered this one.'
testWidgets('Skip is not offered once the partner is known to have answered', …);   // Review Focus 7; control: before that it is found
testWidgets('a skip the server refuses because the partner answered says so, and is not called a failure', …);
// Review Focus 7: useSkip throws PostgrestException(message: 'partner_answered', code: '22023') -> 'Ama has already answered this one.',
// the status line turns, Skip is gone, 'could not be skipped' is not found, the reader was not asked again, Submit still works
testWidgets('a skip works before the partner has joined', …);                       // Review Focus 7: status invited -> useSkip called once
testWidgets('two taps on Skip ask once and skip once', …);                          // Review Focus 6
testWidgets('Cancel in the skip question writes nothing, and both buttons stay live', …);
testWidgets('with no skips left it says so and asks nothing', …);
testWidgets('a skip sends the app\'s language', …);                                 // currentLocaleProvider 'fr' -> locale: 'fr'
testWidgets('a skip that fails says so, re-reads nothing, and can be tried again', …);          // rule 1
testWidgets('a skip that worked keeps the field and both buttons quiet until the chapter is back', …);   // rule 2, the re-read held
testWidgets('a skip that worked, read again and failing: the error, not the question', …);      // rule 2
testWidgets('a skipped question is replaced, and the field is empty', …);           // through the router
testWidgets('See answers so far shows once a round is revealed, and opens the chapter\'s answers', …);   // Review Focus 5; control: none revealed -> not found
testWidgets('a first-time player is shown how, and can still type', …);
testWidgets('How to play replays the tutorial', …);
testWidgets('sending plays the answer sound, and respects the switch', …);
testWidgets('opened by its older route, it becomes the game', …);
testWidgets('an unknown partner is "your partner" in every sentence here', …);      // Review Focus 10
```

The two existing files pump the screen in a bare container. Re-point their hosts only: add `sharedPreferencesProvider`, `tutorialsSeen()`, the silent sound and haptics, and an answer for `thirtySixChapterSnapshotProvider`; `find.byType(TextFormField)` becomes `find.byType(TextField)`; `'Sam waiting'` / `'Sam answered'` become the two new sentences. Every other assertion stays: Skip and Submit above the keyboard on both phones, `0/400` then `3/400`, the status re-read on return and not before.

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/thirty_six_questions/thirty_six_question_test.dart` — Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test test/features/games` — Expected: all pass. Goldens `question_empty.phone.png`, `question_typed.phone.png`, `question_coach.phone.png`, `question_failed.phone.png`, generated and **opened**: the question unmistakably the main thing; the field dark with light text; the tutorial bubble off the question.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): 36 Questions' question redrawn; it can be answered, skipped and retried (platform phase 3b, task 8)"`

---

### Task 9: Starting a journey, inviting to a chapter, and the two completions

**Files:**
- Create: `lib/features/games/thirty_six_questions/presentation/start_thirty_six.dart`
- Modify: `S/thirty_six_chapter_completion_screen.dart`, `S/thirty_six_journey_completion_screen.dart`, `lib/features/games/platform/shell/game_complete_screen.dart`
- Test: `T/start_thirty_six_test.dart`, `T/thirty_six_completion_test.dart`; `test/features/games/platform/game_complete_test.dart` (extended); goldens

**Interfaces:**
- Consumes: `thirtySixStandingProvider`, `inviteToChapterProvider((journeyId:, chapter:))`, the repository's `createJourney`, `completeChapter`, `getJourney`, `getChapterReflection`, `generateChapterReflection`, `getJourneyReflection`, `generateJourneyReflection`; the game's `currentRelationshipIdProvider` and `partnerNameProvider`; `GameCompleteScreen`, `GameTile`, `GameWriteGate`, `GameWriteDeclined`, `GameFailureLine`, `gameDarkTheme`, `ThirtySixStatusScreen`, `ThirtySixLegacyRoute`; `refreshThirtySixChapter`, `thirtySixChapterRereading`.
- Produces: both completion screens keep their constructors exactly, and:

```dart
// platform/shell/game_complete_screen.dart -- two optional fields; the defaults draw what is drawn today
this.primaryLabel = GameStrings.playAgain,
this.primaryIcon = Icons.replay_rounded,

// presentation/start_thirty_six.dart
/// Starts a journey and invites the partner to Chapter 1. Returns the chapter
/// session's id.
///
/// Reads where the couple stands again first, and never makes a second
/// journey: with a chapter in play it returns that chapter's id and writes
/// nothing; with a journey between chapters it is inviteToThirtySixChapter
/// for its next one. [confirmNewJourney] asks before a new journey is made.
///
/// Shows no message of its own; the caller says a failure where its failures
/// go. Throws GameWriteDeclined when the player said no,
/// ThirtySixNeedsRelationship when no relationship is active, and whatever a
/// read or a write threw.
Future<String> startThirtySixJourney(BuildContext context, WidgetRef ref, {required bool confirmNewJourney});

/// Asks, then invites the partner to [chapter]. Returns the session's id.
/// Throws as above.
Future<String> inviteToThirtySixChapter(BuildContext context, WidgetRef ref, {required String journeyId, required int chapter});

class ThirtySixNeedsRelationship implements Exception { const ThirtySixNeedsRelationship(); }

/// 'Games unlock only for an active relationship.' for ThirtySixNeedsRelationship;
/// otherwise 'The invitation could not be sent. Try again.'
String thirtySixStartFailureText(Object error);
```

The two starts: the container and the partner's name are read before the first await; a relationship read that fails is invalidated, then rethrown; the standing is `await ref.refresh(thirtySixStandingProvider.future)`; the invite is `ref.invalidate(inviteToChapterProvider(request))` then its `.future` (decision 20). They are called inside a `GameWriteGate.run` (on the landing page, under its tap guard), so the question is asked inside the write and two taps ask once. Both dialogs are in the game's dark theme:

| Dialog | Title | Body | Buttons |
|---|---|---|---|
| A new journey | "Start a new journey?" | "You and {name} begin again at Chapter 1. {Name} gets an invitation." | **Not now** / **Start** |
| A chapter | "Invite {name} to Chapter 2?" | "Chapter 2: Deeper. 12 questions, about 20 minutes." | **Not now** / **Send invitation** |

A new journey that was confirmed invites to Chapter 1 without the second dialog.

**Chapter completion** has two writes, each through its own `GameWriteGate`.

- *Closing the chapter* (`rereading: () => thirtySixChapterRereading(container, sessionId)`): on open, and not when being replaced as a legacy route, `completeChapter` runs inside the gate. While it runs, `ThirtySixLoadingScreen`. Failed: a status screen, "This chapter could not be closed.", with **Try again** (which runs it again); nothing is re-read. Worked: `refreshThirtySixChapter`, then `GameCompleteScreen(theme: thirtySixTheme, headline: thirtySixChapterTitle(chapter), word: 'COMPLETE', names: ['You', <partner label>], busy: <the gate is quiet>)` — its buttons take no tap until the chapter is back; a re-read that fails is the router's error screen.
- The summary: "You and {name} showed up for Deeper."; the reflection, when one arrives, as a tile headed "One thread in your answers" (read, then generated, best-effort, never blocking the screen); **View answers** (a `GameSecondaryButton` → `thirtySixChapterHistory`); and, last, a `GameFailureLine` when the invite failed.
- *The primary,* after Chapter 1 or 2: **Start Chapter 2** / **Start Chapter 3** (`Icons.arrow_forward_rounded`) → `inviteToThirtySixChapter` for the next chapter inside a gate whose `rereading` is `() => true` (the screen leaves) → `pushReplacementNamed('thirtySixSession', extra: id)`. Failed: `thirtySixStartFailureText(gate.error)` in the failure line; nothing is re-read; the button works again. When `completeChapter` says the journey is complete the primary is **See your journey** → `pushReplacementNamed('thirtySixJourneyCompletion', extra: sessionId)`.
- **Back to games** is `maybePop`.

**Journey completion.** `GameCompleteScreen(headline: '36 Questions', word: 'COMPLETE', names: …)`; the summary: "36 questions. 3 chapters.", "You and {name} showed up for all of it.", the journey's reflection as a tile headed "Your journey reflection" when there is one (best-effort; a failed read shows the screen without it), and the failure line. **Play again** → `startThirtySixJourney(confirmNewJourney: true)` inside a gate (`rereading: () => true`) → `pushReplacementNamed('thirtySixSession', extra: id)`; a failure as above. **Back to games** is `maybePop`.

- [ ] **Step 1: Write the failing tests.** In the completion tests the `thirtySixSession` route is the real `ThirtySixSessionRouterScreen`, so a new chapter that cannot be read is seen.

```dart
// game_complete_test.dart
testWidgets('the primary button can be named for what it does', …);                 // primaryLabel 'Start Chapter 3'; control: left out, 'Play again'

// start_thirty_six_test.dart
testWidgets('with no journey it creates one and invites to Chapter 1, without asking', …);       // createJourney once; sendContinuationInvite chapter 1; no dialog
testWidgets('asked to confirm, Not now throws GameWriteDeclined and creates nothing', …);        // verifyNever(createJourney), verifyNever(sendContinuationInvite)
testWidgets('a second journey in the same app run is a new journey', …);            // Review Focus 1, decision 20: two runs -> createJourney twice, two ids
testWidgets('with a chapter in play it returns that chapter and writes nothing', …);
testWidgets('between chapters it asks, then invites to the next one', …);           // 'Invite Ama to Chapter 2?'; Send invitation -> chapter 2
testWidgets('an invitation that fails throws, shows nothing itself, and the next try asks the server again', …);   // Review Focus 3
testWidgets('with no relationship it throws ThirtySixNeedsRelationship and starts nothing', …);
testWidgets('a failed relationship read is thrown, and read again next time', …);
test('the sentence for each failure', …);
testWidgets('both questions are readable in a light app, and name "your partner" when the name is unknown', …);   // Review Focus 9, 10

// thirty_six_completion_test.dart
testWidgets('after the last reveal, Next shows the chapter\'s end', …);             // through the router
testWidgets('the chapter is closed once, and named', …);                            // decision 13: 'Chapter 2: Deeper', never the widget's name; completeChapter once after a rebuild
testWidgets('a chapter that cannot be closed says so in place, re-reads nothing, and Try again closes it', …);   // rule 1; decision 19; no 'Exception' text
testWidgets('a chapter just closed keeps its buttons quiet until the chapter is back', …);       // rule 2: the re-read held -> GameCompleteScreen.busy
testWidgets('a chapter just closed, read again and failing: the error with Try again', …);       // rule 2, through the router
testWidgets('the reflection shows when there is one, and its absence breaks nothing', …);
testWidgets('View answers opens the chapter\'s answers', …);                        // decision 17
testWidgets('Start Chapter 3 asks, invites and opens the new chapter', …);
testWidgets('two taps on Start Chapter 3 ask once', …);                             // Review Focus 6
testWidgets('Not now leaves both buttons live, and nothing has failed', …);
testWidgets('an invitation that fails says so in place, re-reads nothing, and can be sent again', …);   // rule 1, Review Focus 3
testWidgets('an invitation that worked takes no second tap while the new chapter opens', …);    // rule 2
testWidgets('an invitation that worked, and the new chapter cannot be read: its error with Try again', …);   // rule 2
testWidgets('the last chapter leads to the journey\'s end', …);
testWidgets('Back to games goes back to where the player came from, from both', …); // decision 16: never goNamed('home')
testWidgets('Play again asks, then starts a journey and opens it', …);              // decision 16
testWidgets('a Play again that fails says so in place and can be tried again', …);  // rule 1
testWidgets('the win sound plays once on each', …);
testWidgets('neither ranks the players', …);                                        // none of 'won', 'lost', 'beat', 'more than'; control: the summary found
testWidgets('neither says "both"', …);                                              // decision 21; control: 'You and Ama showed up' found
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/thirty_six_questions/start_thirty_six_test.dart test/features/games/thirty_six_questions/thirty_six_completion_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter test test/features/games test/core/ui` — Expected: all pass, no existing picture changed. Goldens `chapter_complete.phone.png`, `chapter_complete_reflection.phone.png`, `journey_complete.phone.png`, generated and **opened**.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): 36 Questions' chapters and journey end on the shared completion screen, and lead somewhere (platform phase 3b, task 9)"`

---

### Task 10: The controller, the landing page and the catalogue

**Files:**
- Modify: `lib/features/games/thirty_six_questions/thirty_six_game.dart`, `lib/features/games/platform/games_catalogue.dart`, `S/thirty_six_entry_screen.dart`
- Test: `T/thirty_six_controller_test.dart`; `test/features/games/platform/games_hub_golden_test.dart` (one landing picture added); `games_hub_test.dart` (one test added)

**Interfaces:**
- Consumes: `thirtySixStandingProvider`, `thirtySixLandingState`, `startThirtySixJourney`, `inviteToThirtySixChapter`, `thirtySixStartFailureText`, `GameWriteDeclined`, `acceptChapterInvitationProvider`, `thirtySixJoinFailedProvider`; `gameSessionEventsProvider`, `gameSessionLiveProvider`; the game's `currentUserIdProvider` and `partnerNameProvider`; routes `thirtySixSession`, `thirtySixChapterHistory`, `thirtySixJourneyOverview`, `communityFeed`, `gameLanding`.
- Produces:

```dart
class ThirtySixController extends GameController { const ThirtySixController(); }
// thirtySixGame gains `controller: const ThirtySixController()`; the catalogue's 36_questions entry becomes thirtySixGame.
```

| Member | Behaviour |
|---|---|
| `watchLanding` | Listens to `gameSessionEventsProvider`, and to `gameSessionLiveProvider` of the chapter in play, and invalidates `thirtySixStandingProvider` on each. A read in flight with no value → `loading`. A failed read with no value → `fresh`. A value (kept through a re-read) → `thirtySixLandingState`. |
| `onPrimary` | The status decides, never the id. `fresh` → `startThirtySixJourney(confirmNewJourney: false)`, then `openSession`; `finished` → the same with `confirmNewJourney: true`. `GameWriteDeclined` ends it quietly; anything else it throws is said in a SnackBar on the page (`thirtySixStartFailureText`, the messenger taken before the first await), nothing is opened, and the standing is not invalidated. `invited` → accept (invalidate, then read `acceptChapterInvitationProvider`); when that fails, `thirtySixJoinFailedProvider(sessionId)` is set to true; then `openSession` **either way**, so after a failed accept the player is on the router's invitation with "That did not go through. Try again." showing above **Join** (Task 6). `yourTurn` / `waiting` → `openSession(state.sessionId)`. These run under the landing page's own `GameTapGuard`, which is the write gate of that page. |
| `entries` | **Chapter 1: Warm Up**, **Chapter 2: Deeper**, **Chapter 3: Vulnerable** (below), then **Your journey** → `thirtySixJourneyOverview` with the journey in progress, or the last one when it is completed (no row when there is neither), then **From the community** → `communityFeed`, no filter, as `CommunityQuestionsEntry()` does. |
| `openSession` | `unawaited(context.pushNamed('thirtySixSession', extra: sessionId))`. |
| `onResume` | Invalidates `thirtySixStandingProvider`. |

A chapter row, from the standing (N its number):

| The chapter | Subtitle | Tap |
|---|---|---|
| Completed in the journey in progress | "Completed" | `thirtySixChapterHistory` with that chapter's completed session |
| The chapter in play | "In progress" | `openSession` |
| The next one, with none in play | "Next" | `inviteToThirtySixChapter`, then `openSession`; a refusal or failure as for the button |
| Chapter 1 with no journey in progress | "Start here" | what the button does (`fresh` or `finished`) |
| Any later chapter | "After Chapter N−1" | none: the platform draws it inert |

While `loading`, every chapter row is drawn with `onTap: null`, and a chapter tap does nothing while the standing is being read again (as the other two games' rows do). A row that starts something uses the page's context, not the row's.

The entry screen becomes a redirect (decision 4): after its first frame, `pushReplacementNamed('gameLanding', pathParameters: {'gameType': '36_questions'})`; it draws `ThirtySixLoadingScreen` and creates nothing.

- [ ] **Step 1: Write the failing tests** (a probe widget in `gameRouterHost`, and through `GameLandingPage`, with a `ControlledLive` and a controlled session-events stream).

```dart
testWidgets('no journey: Play, with Chapter 1 to start and the others waiting', …);
// titles == ['Chapter 1: Warm Up','Chapter 2: Deeper','Chapter 3: Vulnerable','From the community']; rows 2 and 3 inert
testWidgets('Play starts a journey and opens its first chapter', …);                // 'opened:thirtySixSession:new-session'
testWidgets('two taps on Play start one journey', …);                               // Review Focus 6, through GameLandingPage
testWidgets('a question to answer is Your turn, with where it stands', …);          // caption 'CHAPTER 2 · QUESTION 5 OF 12' on the page
testWidgets('the inviter can answer before the partner joins', …);                  // status invited, viewerStarted -> Your turn opens the session, writes nothing
testWidgets('all answered and the partner behind: Waiting for Ama, and Open game opens it', …);
testWidgets('Join accepts, then opens the chapter', …);                             // decision 9
testWidgets('a Join that fails opens the chapter on its invitation, with the failure line showing, and Join there tries again', …);
// the thirtySixSession route is the real router: GameStrings.notThrough is found above Join; the second accept works and the introduction follows
testWidgets('a start that fails says so on the page, opens nothing, re-reads nothing, and Play works again', …);   // rule 1, Review Focus 3
testWidgets('a start that worked, and the new chapter cannot be read: the router\'s error with Try again', …);     // rule 2, the real router as the route
testWidgets('with no relationship, Play says so and starts nothing', …);            // 'Games unlock only for an active relationship.'
testWidgets('between chapters, Play asks before it invites', …);                    // decision 6: 'Invite Ama to Chapter 2?'; Not now -> nothing sent, nothing opened
testWidgets('after a finished journey, Play again asks before it starts another', …);            // decision 6
testWidgets('a completed chapter\'s row opens its answers; the one in play opens the game', …);
testWidgets('Your journey opens the journey; From the community opens the feed', …);
testWidgets('a re-read keeps the game on screen; with none known, the rows are inert', …);
testWidgets('coming back re-reads where the journey stands', …);                    // reads == 2
testWidgets('a partner\'s answer that completes a round refreshes the page', …);    // ControlledLive.fire() -> waiting becomes Your turn
testWidgets('opening the old entry route lands on the landing page and creates nothing', …);     // decision 4: verifyNever(createJourney); 'opened:gameLanding:36_questions'
testWidgets('an unknown partner is "Waiting for your partner"', …);                 // Review Focus 10
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/thirty_six_questions/thirty_six_controller_test.dart` — Expected: compile errors.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: The platform tests.** Add one hub test: a 36 Questions row in In play opens `thirtySixSession` with its id. Add `landing_thirty_six_questions` (a chapter in play, Your turn) to `games_hub_golden_test.dart` with the game's overrides; generate it and **open it**.
- [ ] **Step 5: Run** `flutter test test/features/games test/core/ui` — Expected: all pass; `games_catalogue_test.dart` unedited; no existing hub picture changed.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): 36 Questions' definition, controller and landing page (platform phase 3b, task 10)"`

---

### Task 11: The chapter's answers, Your journey, and ending the journey

**Files:**
- Modify: `S/thirty_six_chapter_history_screen.dart`, `S/thirty_six_journey_overview_screen.dart`, `S/thirty_six_session_router_screen.dart`
- Delete: `lib/features/games/thirty_six_questions/presentation/widgets/thirty_six_continuation_banner.dart`
- Test: `T/thirty_six_answers_journey_test.dart`, `T/thirty_six_leave_test.dart`; `test/features/games/community_entry_test.dart` (one path re-pointed); goldens

**Interfaces:**
- Consumes: `ThirtySixScaffold`, `ThirtySixAnswerPanel`, `ThirtySixStatusScreen`, `ThirtySixLoadingScreen`, `GameSessionGate`, `GameWriteGate`, `GameWriteDeclined`, `GameFailureLine`, `GameLeaveScope`, `askToLeaveGame`, `gameDarkTheme`, `thirtySixStartFailureText`; `thirtySixChapterSnapshotProvider`, `refreshThirtySixChapter`, `thirtySixChapterRereading`; `thirtySixJourneyProvider(journeyId)`, `journeyChaptersProvider(journeyId)`; the repository's `removeAnswer` and `abandonJourney`; `inviteToThirtySixChapter`; `MyDateFormat`.
- Produces: both screens keep their constructors exactly (the overview becomes a `ConsumerStatefulWidget`).

**The chapter's answers** (`ThirtySixChapterHistoryScreen`): header, the chapter's title. It is a `GameSessionGate` over `thirtySixChapterSnapshotProvider(sessionId)`, with the router's three status screens: so it re-reads when it opens (rule 3), hears the partner, and shows the error with **Try again** when a re-read after its own write fails. Each round: "Question n", the question, "You" and "{Name}" panels, stacked. In a panel: the answer; "This answer was removed."; "Not answered yet."; for a partner's answer not yet revealed, "Shown once you have each answered." The viewer's own answer carries a bin (tooltip "Remove your answer") → the dialog "Remove your answer?" / "It is removed from here. {Name} sees \"This answer was removed.\"" / **Cancel** / **Remove**, in the dark theme → `removeAnswer`, all inside a `GameWriteGate` (`rereading`: the chapter; **Cancel** throws `GameWriteDeclined`) → `refreshThirtySixChapter`. Every bin is quiet while the gate is. A failure: "Your answer could not be removed. Try again." With no rounds: "No answers yet."

**Your journey** (`ThirtySixJourneyOverviewScreen`): header "Your journey". Both of its providers are invalidated when it opens (rule 3); errors in plain words with **Try again**; "This journey could not be found." when there is none. One line, "Chapter N of 3" or "Journey complete", then three rows, each one control (`Semantics(container: true, button: true, excludeSemantics: true, onTap: …)`, at least 48 high):

| The chapter | Second line | Tap |
|---|---|---|
| Completed | `MyDateFormat.join(['Completed', MyDateFormat.toDate(completedAt)])` | its answers |
| In play | "In progress" | `thirtySixSession` |
| Next, none in play | "Invite {name}" | `inviteToThirtySixChapter` inside a `GameWriteGate` (`rereading: () => true`: the screen leaves), then `thirtySixSession`; busy meanwhile; a failure is a `GameFailureLine` under the rows (`thirtySixStartFailureText`), and nothing is re-read |
| Later | "After Chapter N−1" | none |

While the journey is in progress the body sits under a `GameLeaveScope`.

**Ending the journey** (decision 23). The router wraps the steps `invitationSent`, `introduction`, `question`, `waiting` and `reveal` in a `GameLeaveScope`; the overview does the same. Leave game → `askToLeaveGame(theme: thirtySixTheme, title: 'End this journey?', message: 'The journey ends for you and {name}, and the chapter in play with it. A new journey starts again from Chapter 1.', stayLabel: 'Keep going', leaveLabel: 'End journey')` → `abandonJourney(journeyId:)`, the question and the write both inside one `GameWriteGate.run` (**Keep going** throws `GameWriteDeclined`; `rereading`: the chapter in the router, the journey's two reads in the overview; `settle()` at the top of the holder's build) → `maybePop`; with nowhere to pop, `refreshThirtySixChapter` in the router (it shows the chapter has ended) and the two invalidations in the overview. A failure: a SnackBar, `GameStrings.notThrough`, and nothing is re-read.

`community_entry_test.dart`'s list of files that must contain `CommunityQuestionsEntry`: replace the overview's path with an assertion that `thirty_six_game.dart` contains `'communityFeed'` (decision 25; the behaviour is Task 10's row test).

- [ ] **Step 1: Write the failing tests.**

```dart
// thirty_six_answers_journey_test.dart
testWidgets('each round shows the question and the two answers, by name', …);       // 'You', 'Ama'; never 'Partner'
testWidgets('a partner\'s answer not yet revealed is not shown', …);                // Review Focus 5: 'Shown once you have each answered.'; control: a revealed round shows it
testWidgets('opened a second time in the same app run, it shows the answers as they are now', …);   // Review Focus 1
testWidgets('a failed load says so plainly, and Try again loads', …);
testWidgets('removing an answer asks first, readably in a light app', …);           // Review Focus 9
testWidgets('two taps on Remove remove once', …);                                   // Review Focus 6
testWidgets('a removal that fails says so and re-reads nothing', …);                // Review Focus 3
testWidgets('a removal that worked keeps the bins quiet until the chapter is back', …);          // rule 2
testWidgets('a removal that worked, read again and failing: the error with Try again, not the list with live bins', …);   // rule 2, Review Focus 2
testWidgets('a partner\'s answer arriving while the list is open shows up', …);     // ControlledLive.fire()
testWidgets('a 400-character answer and its neighbour both fit at 320 wide', …);
testWidgets('Your journey shows each chapter as it stands, with the date it was finished', …);   // MyDateFormat.toDate of the fixture's date
testWidgets('View opens a finished chapter\'s answers', …);                         // decision 17
testWidgets('the chapter in play opens the game; the next one asks before inviting', …);
testWidgets('two taps on Invite ask once', …);                                      // Review Focus 6
testWidgets('an invitation from Your journey that fails says so in place, re-reads nothing, and can be sent again', …);   // rule 1
testWidgets('an invitation that worked, and the new chapter cannot be read: its error with Try again', …);   // rule 2
testWidgets('a later chapter takes no tap', …);                                     // through the semantics tree; control: the first row's action is there
testWidgets('finished a chapter and come back: the journey has moved on', …);       // decision 20: both providers read again on open
testWidgets('everything on both can be read, in a light app too', …);

// thirty_six_leave_test.dart
testWidgets('Leave game is offered on every step of a chapter in play, and on no other', …);
// the steps list asserted non-empty; on ended, notFound, the invitation to the invited partner and the completion it is absent, with its presence on the question as the control
testWidgets('Keep going keeps the journey', …);
testWidgets('End journey ends it once and goes back', …);                           // abandonJourney once, tapped twice
testWidgets('with nowhere to go back to, the chapter shows it has ended', …);
testWidgets('an ending that fails says so, the game stays, nothing is re-read, and it can be tried again', …);   // rule 1
testWidgets('with nowhere to go back to, Leave game takes no second tap until the chapter is back', …);        // rule 2, the re-read held
testWidgets('with nowhere to go back to and the re-read failing: the error with Try again', …);              // rule 2
testWidgets('ended from Your journey with nowhere to go back to: the journey is read again and shown as ended', …);
testWidgets('the screen behind the sheet changes: Leave game still asks, over the new screen', …);   // live.fire() with the sheet open
testWidgets('the question names the partner, or "your partner", and reads in a light app', …);
testWidgets('Your journey offers it while the journey is in progress, and not once it is complete', …);
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/thirty_six_questions/thirty_six_answers_journey_test.dart test/features/games/thirty_six_questions/thirty_six_leave_test.dart` — Expected: failures.
- [ ] **Step 3: Implement.** `grep -rn "thirty_six_continuation_banner\|ThirtySixContinuationBanner" lib test` — Expected: no output — before the file is deleted.
- [ ] **Step 4: Run** `flutter test test/features/games` — Expected: all pass. Goldens `answers.phone.png`, `answers_mid_chapter.phone.png`, `journey.phone.png`, `journey_complete_list.phone.png`, generated and **opened**.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): a 36 Questions chapter can be re-read, the journey seen and ended (platform phase 3b, task 11)"`

---

### Task 12: The way in from chat

**Files:**
- Modify: `lib/features/chat/presentation/screens/chat_screen.dart` (the `ChatGameDestination.thirtySixQuestions` case of `openGameRoute` only)
- Test: `test/features/games/platform/chat_entry_test.dart` (add); `test/features/games/community_entry_test.dart` stays green unedited by this task

**Interfaces:**
- Consumes: routes `thirtySixSession` (extra: the session id) and `gameLanding`.
- Produces: a chat card for a chapter opens that chapter; with no session the game's landing page opens.

```dart
case ChatGameDestination.thirtySixQuestions:
  if (sessionId != null) {
    await context.pushNamed('thirtySixSession', extra: sessionId);
  } else {
    await context.pushNamed(
      'gameLanding',
      pathParameters: {'gameType': '36_questions'},
    );
  }
```

The three comment lines above the old `pushNamed('thirtySixQuestions')` go with it. Match the Truth or Dare case for shape; change nothing else in the file and do not format it. `community_entry_test.dart` reads the text between this case and `case ChatGameDestination.mirror:` and requires no `pushNamed('gamesHub')` in it: both labels stay, in that order.

- [ ] **Step 1: Record the before.** `flutter test test/features/chat test/architecture test/accessibility --reporter failures-only` — Expected: `+1849 -3` (the three healing-journal pictures).
- [ ] **Step 2: Write the failing tests** in `chat_entry_test.dart`, in the way that file tests Truth or Dare: the 36 Questions case pushes `thirtySixSession` with the id when there is one and `gameLanding` for `36_questions` when there is none, and never the old `thirtySixQuestions`.
- [ ] **Step 3: Run and watch them fail.** `flutter test test/features/games/platform/chat_entry_test.dart` — Expected: the two new tests fail on `opened:thirtySixQuestions`.
- [ ] **Step 4: Make the edit.**
- [ ] **Step 5: Run** the command from Step 1 and `flutter test test/features/games` — Expected: the same three failures and no other; all Games tests pass. `git diff --stat lib/features/chat/presentation/screens/chat_screen.dart` — Expected: a handful of lines.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): a 36 Questions chat card opens its chapter (platform phase 3b, task 12)"`

---

### Task 13: The fit, the pictures and the count

**Files:**
- Create: `T/thirty_six_fit_test.dart`
- Modify: `T/support/shell_screens.dart`, `T/thirty_six_golden_test.dart`

- [ ] **Step 1: The list of screens, derived.** `thirtySixPlayScreens()` in the support file, and a test that it covers: every value of `ThirtySixStepKind` (iterate the enum; a step with no screen fails); the gate's loading, sign-in and error; the question with a failure line, with a notice, and with nothing typed; the invitation with a failure; the reveal with a removed answer; the chapter's answers with rows, mid-chapter, and empty; Your journey in progress and complete; a chapter that could not be closed; both completions, with and without a reflection.
- [ ] **Step 2: Fit.** For each of the invitation (both faces, and with a failure), the introduction, the question, the wait, the reveal and both completions, with `expectFits` under both themes in `fitThemes` (assert the list non-empty): at 320×568 with a 400-character answer, a 200-character question and the partner name "Bartholomew-James"; at 360×640; each at text 1.0, and at 1.3 as a margin (a case that breaks only at 1.3 is skipped with what breaks in its name, as in `truth_or_dare_fit_test.dart`). **The question with the keyboard up** (`viewInsets` bottom 260 at 320×568): Submit answer and the field's caret line are on screen above it.
- [ ] **Step 3: Readability, on every screen of Step 1,** under `ThemeData.light()` and `AppTheme.lightTheme`: `inkWhereItSits(tester, theme: thirtySixTheme)` is non-empty and nothing is below its bar. A `GamePrimaryButton` that takes no tap is held to 3:1 **by the widget** (the label's `RichText` is under a button whose `onTap` is null or which is busy), not by matching its words. Lists are judged again at their end.
- [ ] **Step 4: Pictures under the app's own theme.** One `*.app_light.phone.png` each for the question with text typed, the reveal, the chapter's answers and the chapter completion; one frame each of the question at 430 wide and in a tablet width. Regenerate all pictures and **open every one**. Write down, plainly, what falls short; fix what is a defect, with a test; list what is a matter of art.
- [ ] **Step 5: Whole-suite check.**
  - `flutter test test/features/games test/core/ui` — Expected: all pass; record the count.
  - `flutter test test/features/chat test/architecture test/accessibility` — Expected: the three known failures only.
  - `flutter analyze lib/features/games test/features/games` — Expected: `81 issues found.` or fewer.
  - `git diff --stat 840810a2 -- . ':!lib/features/games' ':!test/features/games' ':!docs'` — Expected: exactly Task 3's migration and SQL test, `lib/app/routing/app_router.dart`, `test/architecture/games_untouched_test.dart` and `lib/features/chat/presentation/screens/chat_screen.dart`.
  - `git diff --stat 840810a2 -- lib/features/games/this_or_that` — Expected: no output.
  - `psql -q -d attune_games_p3b -v ON_ERROR_STOP=1 -f supabase/tests/thirty_six_skip_contracts.sql` (Task 3's database, rebuilt if it is gone) — Expected: exit 0.
  - `grep -rnE "[0-9)]\.(w|h|r|sp)\b" lib/features/games/platform; grep -rnE "MaskFilter|saveLayer|BackdropFilter|ImageFilter|Opacity\(" lib/features/games/platform` — Expected: no output.
  - `grep -rnE "'Partner'|both of you|you both|both ready|\\\$widget\.|goNamed\('home'\)|cancelled_by_initiator|withOpacity\(|Colors\.(red|green)|Spacing\." lib/features/games/thirty_six_questions/presentation lib/features/games/thirty_six_questions/thirty_six_game.dart` — Expected: output only from `thirty_six_journey_history_screen.dart`, which this phase leaves alone.
- [ ] **Step 6: Report** the matters of art (the two completion sounds in a row at the end of Chapter 3 among them), anything a device must settle, the plan's "For the owner" list, and its "Before this reaches users" line: Task 3's migration deploys before, or with, the app. The controller writes the phase notes.
- [ ] **Step 7: Commit.** `git commit -m "test(games): 36 Questions pictures and fit; phase 3b complete (platform phase 3b, task 13)"`

---

## Phase notes (written 2026-11-27, after the final review)

### Where the work stands

- All 13 tasks are built, reviewed and committed on `feat/games-advance`, from `de6d0bb7` to `e7c9fd65` (30 commits after the plan). Nothing was pushed, merged or deployed.
- Tests at `e7c9fd65`: Games and core UI 2475 passing, 4 skipped on purpose (1.3× text margin cases). Chat, architecture and accessibility 1849 passing and 3 failing; the 3 are the healing journal's large-text pictures, which fail the same way before this work. The analyzer reports 25 issues under Games and its tests (81 when the phase began). The SQL contract and the concurrency script for the skip function pass on a throwaway database.
- Outside Games, six files changed: `lib/app/routing/app_router.dart` (one route added, +15), one case of `openGameRoute` in `chat_screen.dart`, the migration `20261201100010_thirty_six_skip_keeps_partner_answer.sql`, its two tests, and one line of `test/architecture/games_untouched_test.dart`. This or That has no diff.
- The whole-phase review found no Critical defect. Its five Important findings and the small ones ruled in were fixed in one wave of three commits and re-reviewed; one defect that wave introduced was fixed in a narrow follow-up.

### What changed for a player

1. 36 Questions has a landing page: Play (or Your turn, Join, Waiting for {name}), the three chapters as they stand, Your journey, From the community. The old entry screen redirects to it.
2. Every screen is on the games shell: dark ground, purple at the top, the shared settings, a first-time tutorial on the question.
3. One screen stack plays a chapter. The invitation, the introduction, the question, the wait, the reveal and the chapter's end are steps of one route; nothing swaps routes between them. Opening the game reads the chapter again, so a game reopened in the same app run shows where it stands now.
4. A step that fails says so in plain words, in place, and can be tried again. After a step that works, the buttons stay quiet until the game has read the result back.
5. **A skip no longer deletes the partner's answer** (server). When the partner has already answered, the skip is refused and the screen says so. The two skips are shared by the couple, and the notice says that.
6. Words typed for an answer survive a partner's skip of the same question ("This question was swapped. Your words are still here."), are kept per question, belong to the account that typed them, and are dropped when the chapter or the journey ends.
7. The wait keeps asking by itself on a patchy connection. Once the partner has answered it says "{Name} has answered" and offers the answers. A round both answered that the server never marked now heals when either player opens the wait.
8. A chapter ends on the shared completion screen, and its button comes from the journey as it is now: Start Chapter N+1, Continue Chapter K, See your journey, or nothing when nothing fits. A finished chapter opened again is not closed a second time.
9. Starting a second journey always asks first. Inviting to the next chapter asks first.
10. The chapter's answers can be read during and after a chapter. A partner's answer shows only once each has answered. Your own answer can be removed, after a confirmation.
11. Your journey lists the three chapters with what each offers. **End journey** is in the settings of a chapter in play and on Your journey, after a confirmation that says what ends.
12. A chat card for a chapter opens that chapter. With no chapter it opens the landing page.
13. A second account signed in on the same phone can play without restarting the app. Before, the game read and wrote as the first account and every answer was refused.
14. Leaving a game (36 Questions **and Truth or Dare**) goes back by the game's own route. Before, a settings sheet reopened during the end could be taken for "gone back", leaving an ended game on screen.

### Before this reaches users

- **Deploy the migration `20261201100010_thirty_six_skip_keeps_partner_answer.sql` before, or together with, the app,** and check the function's grants on the hosted project. With the new app on the old server, a skip before the partner has joined says "The question could not be skipped. Try again." every time, and a skip can still delete a partner's answer.
- Truth or Dare's migration `20261201100000_truth_or_dare_round_completes.sql` (phase 3a) is still undeployed and goes in the same push.
- **On the test device, the Games hub still remembers the first account** (`games_hub_providers.dart:13`): after switching accounts, restart the app before judging the hub. 36 Questions itself no longer needs the restart.
- No feature flag guards Games (owner decision, 2026-11-23).

### To look at on a phone

- The landing page's rows now carry no row number for this game (the titles have their own chapter numbers). The owner may reverse this: one bool, `numberedRows`, on the game's definition.
- On phones up to about 390×740 the tutorial bubble sits over the answer field on step 1 and over the question on steps 2 and 3. Nothing is hidden behind a button, and with the keyboard up the tutorial waits.
- The question card moves up about 104 px when the tutorial ends, and 17 px when a failure line appears.
- The invitation's title wraps, leaving "Deeper" alone on its second line.
- Your journey's short list sits centred, a third of the way down the screen; its completed date wraps onto two lines.
- The question is drawn large on the question screen and small on the wait, the reveal and the answers.
- The wait's three dots are still drawn above "{Name} has answered".
- "You & Ama" sits directly above "You and Ama showed up for Deeper." on the chapter's end.
- The tutorial's "Skip" sits two buttons above "Skip question".
- Two completion sounds play in a row at the end of Chapter 3; the win sound plays again after an error screen and Try again.
- A legacy route (a notification) is replaced one frame after it is pushed: two transitions back to back.
- The keyboard at 320 wide with a failure line above Submit leaves one line of the answer in view. Real keyboards are taller than the test's 260 px.
- Two quick taps on View answers under iOS's slide transition; End journey on a slow connection (nothing on screen says it is under way; the sheet closes).
- Fonts: the fit is proven in Roboto. An iPhone's system font is a little wider.

### Known limits, recorded for the owner

Server and data (none editable under this plan):

- **The answer write should carry its question and mark the round in one server call.** Today a partner's skip that lands between a tap on Submit and the server taking the answer files the answer under the new question; and the answer and its "round complete" mark are two calls (the wait now heals a round left between them).
- `complete_thirty_six_chapter` and `mark_thirty_six_round_complete` never check who is calling. The skip did not either until this phase.
- A chapter expires 48 hours after its invitation, even while it is being answered: an inviter's twelve answers can be discarded, while the screen says "You can start answering now." Whether the expiry function is scheduled in production is unknown.
- A chapter left with 1 to 11 rounds can never be closed. A chapter with no rounds is repaired when it is opened.
- `updateChapterStatus` has no status filter: a Cancel racing the partner's Join abandons a chapter that has just become active. A Join after a missed cancel says "Try again" until the screen is reopened.
- `removeAnswer` is three writes; a later one failing leaves the old text until something re-reads.
- `game_invite_create` (the chat composer) still makes a Chapter 1 session inside a journey that is on Chapter 2 or 3 (decision 12).
- An ended journey's answers cannot be read anywhere (decision 26), and End journey's words do not say so.

In the app:

- The Games hub's own account id is remembered for the app run (above).
- Only the partner who makes the last tap meets a chapter's or the journey's end screen and its reflection. The other finds "Chapter 2 is next" or "Play again" on the landing page. A "See how it ended" row on Your journey is about ten lines.
- Every return from View answers blanks the chapter end's reflection and asks for it again.
- A partner's lone answer fires no live event: "{Name} has answered this one." appears on open, on return, or on any other re-read.
- "See your journey" on Chapter 3's end opens the journey's end screen, while "Your journey" on the landing page opens the chapter list. "Back to games" returns to chat when the chapter was opened from a chat card.
- Six providers in `thirty_six_question_providers.dart` have no reader, and `ThirtySixJourneyHistoryScreen` has no route. They are existing files this plan left alone: phase 5's removals.
- `scripts/local_pg_setup.sh` stops at its grants step on two Dating grants files, and runs a fixed list of shell contracts that does not include the new concurrency script.

### Before a fourth game is ported

The first task of phase 4a is a platform task, with Truth or Dare's and 36 Questions' suites as its check:

1. **`GameSessionGate` drops its reads after its first frame, not while it is being built,** and draws loading until that has been asked. Today a second gate opened over a read another mounted gate watches throws "markNeedsBuild called during build" in debug. 36 Questions worked round it with a second copy of the chapter read (`thirtySixChapterAnswersProvider`), which can then go.
2. Lift the "settle after the frame that drew data" helper (`_settleRepairLater`, `_settleLater`) into `GameWriteGates`.
3. Give a screen whose reads are keyed by something other than the session (Your journey) the gate's settled/shown rules, instead of a hand copy.

Lessons this phase paid for, on top of phase 3a's six rules:

- **A guard reset by a pushed route's future never resets when that route is replaced.** go_router 10.2.0 completes a push only on a pop. Reset when the opener's route is in front again.
- **A provider that reads the signed-in account once keeps it for the app run.** Ask who is signed in at the moment of the call for anything that decides "who am I".
- **A second tap in a widget test is absorbed by the Navigator for the rest of the frame after a pop.** A "two taps" test that taps twice can pass with the guard deleted; call the handler twice, and check the guard's mutation fails.
- **A live event fired before the screen subscribed is dropped.** A live-event test first proves the event landed (a read count that moved).
- **A test that overrides a cached provider with a reactive one hides the cache.** Keep the production body under test when the bug is the caching.
- **Never invalidate and then watch the same read inside a build.** Every other watcher is told to rebuild mid-build.
- **A screen that decides from a number it was given, not from the data as it is now, is wrong the second time it is opened.** The chapter's end was.
- From the build itself: up to five agents ran test suites at once and the machine swapped. From phase 4a on, tasks run one at a time (owner, 2026-11-27).

### Appendix A: decisions made during the build

Each was made by the controller on the owner's behalf and can be reversed. "If wrong" is what it costs.

- **Build.** the migration adds a caller check to replace_thirty_six_question (the caller must be one of the couple) — the function never read auth.uid(), so any signed-in user who knew the two ids could run it, and it needs the caller to know whose answer is the partner's *If wrong:* none for a real player; a tightening. FOR THE OWNER to know.
- **Build.** the planner's product decisions not in my brief stand as written in the plan's decisions 1–28 (the six older routes become doors into the session route; the entry screen redirects to the landing page; "See answers so far" for the first to answer; what the database does not record lives for one visit; first Play invites without asking, later chapters and Play again ask; Cancel invitation until the sender starts answering; Leave game = End journey with the accepted wording; answers stacked, not side by side) *If wrong:* each is one screen's behaviour, reversible.
- **Build.** the plan was written by a Fable planning agent rather than in the controller's own context (which was near its limit after phase 3a) — the owner's rule is "plan with Fable"; the controller set the decisions, answered its questions with the owner, and read the result *If wrong:* a plan defect surfaces in a task review instead of at planning.
- **Task 3.** the implementer's extra FOR UPDATE on the round read stands (reviewer: it is the only row lock that conflicts with the key-share lock an answer insert takes on the round, and the lock order is unchanged) *If wrong:* one line to remove.
- **Task 3.** one fix round, SQL only: (1) the two-connection race run becomes a committed concurrency contract (supabase/tests/thirty_six_skip_concurrent_test.sh, in the style of the repo's existing ones) — a third file outside Games, allowed because nothing else pins the lock or the second check; (2) the migration's header says what the lock does NOT stop; (4) the outsider case gains a member of a different couple *If wrong:* one more script under supabase/tests.
- **Task 3.** the residual case — an answer the partner submits AFTER the skip commits, while their screen still shows the old question, lands on the new question and pairs old words with a new question everywhere — is narrowed in the app in Task 8 (the question screen watches the round and holds an unsent draft when the question changes; the skipper re-reads after a skip) and its full closure (the answer write carrying the question it was written against, refused when it differs) is a second server change left FOR THE OWNER — it is not new (the old function had the same exposure and also deleted answers) *If wrong:* on a simultaneous skip-and-answer, one answer sits under the wrong question and cannot be corrected after the reveal.
- **Task 1.** a small fix round is queued until Task 2 has committed (Task 2 is editing truth_reveal_screen.dart and the platform files now; two builders never share a file): (1) ControlledLive's doc says the real provider emits on subscribe and on reconnect, and it stays silent on subscribe; (2) a test for the answer field's focus ring and a swapped focus node; (3) the light-dialog control first asserts the dialog opened; (4) GameMessage's doc says the caller centres it; (6) the working ring's spinning control, `below` on the message, expectFits' doc on an empty pinned list; (9) GameAnswerField.maxLength becomes REQUIRED (200 is Truth or Dare's number; a game that forgets would get it silently) with Truth or Dare passing 200 *If wrong:* one more small commit.
- **Task 3.** that fix round is SQL tests and comments only; the controller read the commit and ran both files instead of dispatching a re-review *If wrong:* one test-only change not seen by a fresh reviewer.
- **Task 1.** that round is tests, docs and one required parameter; the controller read the commit's production diff instead of dispatching a re-review *If wrong:* one small change not seen by a fresh reviewer.
- **Task 2.** fix round follows the reviewer, additively (no brief signature changes, so Task 4 continues): (1) a GameLeaveGate in the platform owns "asked once, ended once, reset when the question throws or the end fails", with Truth or Dare's router re-pointed — 36 Questions needs it in two places and would otherwise make three hand copies; (2) GameWriteGate.settle() redraws when it opens, a State mixin (GameWriteGates) builds gates with the guarded setState and settles them from didUpdateWidget, the four Truth or Dare users move onto it, and the platform tests "the screen gone before the write returns" and "settled from outside a build"; the doc states the two ordering rules; (3) GameGate.watch's doc says where a watch must sit (an auto-disposed read watched only inside gate.when is dropped whenever the gate draws loading or the error), with a source-scan test that no `ref.watch(` follows `GameSessionGate(` in a router file *If wrong:* the platform API grows by a class, a mixin and a helper.
- **Task 2.** these Minors join the round: tests for gate.plain and gate.watch; a debug assert that a read given to gate.when is among the gate's reads; docs on flags keyed by the listenable and "key the gate by session"; askToLeaveGame checks context.mounted; a "mark, then drop these reads" helper so the pair is the default *If wrong:* a larger fix commit.
- **Task 4.** fix round (tests and small hardening, in Task 4's own files): the partner-answered decision is lifted into a pure function and its table tested (Skip and "{name} answered" stand on it and no test reached it); the four unpinned table conditions get tests; the reader returns null for a session that is not 36 Questions; the landing treats a snapshot that reads completed or abandoned as no chapter in play; the two bare catches log in debug; the fakes become harder to misuse (calls required, a completed journey has its stamps, a partner answer only on a revealed round); verify controls; the doc on what `false` means *If wrong:* a slightly larger commit.
- **Task 4.** a chapter in play with NO rounds (a session whose twelve round inserts did not all happen — createChapterSession inserts them one at a time with no transaction — or a row older than the composer migration; NOT the composer, which builds its rounds, contrary to the implementer's report) is repaired by the router in Task 5: for a snapshot that is invited or active with no rounds it calls the existing sendContinuationInvite once (which builds the rounds) and re-reads; "not found" is kept for a session that does not exist *If wrong:* one extra existing call on a rare broken chapter.
- **Task 2.** a second, test-and-doc-only round before Task 5 is written against it: the source scan's rule is narrowed (ignore comment lines; forbid ref.watch( only from a GameSessionGate( to the end of its enclosing class) with three controls — as written it would fail legitimate code in a later 36 Questions file; a second scan that no GameWriteGate( is constructed under lib/features/games outside the mixin's file; the mixin's doc says to read widget.… inside `rereading` and that a screen which is its own route and stays must call settle() from a listener of the read; the inaccurate consequence in the ordering doc is corrected; markGameWriteLanded's doc points at the pair. The controller reads the diff instead of a third review *If wrong:* one doc-and-test commit not seen by a fresh reviewer.
- **Task 5.** the header order stands as built — the chapter small above, the question or title bold below — because that is how This or That and Truth or Dare draw theirs (context small above, the main line bold below); the brief's "over" was ambiguous; the comment and the test's name are corrected to say what is drawn *If wrong:* two lines swapped in one scaffold.
- **Task 5.** fix round: (1) the repair's missing rule-2 tests (re-read held → loading stays and "not found" is absent; re-read fails → the error with Try again, then Try again shows the chapter with one repair call) — two mutations pass every test today, one of them leaving a player on the loading screen for good; (2) Leave game is not offered once the chapter is no longer in play — today it is offered on the reveal of a chapter that is already completed, and End journey would turn a COMPLETED journey into an ended one whose answers cannot be read anywhere; plus Minors 1 (hold loading for the whole repair, not only while rounds are empty), 2 (settle the repair gate on any data), 3 (the comment names the race), 4 (the locale read is not swallowed silently, and a test pins the locale passed), 6 (absence controls), 9 (comment and test name) *If wrong:* a slightly larger commit.
- **Task 5.** race (c) — the chapter ending between the router's read and the repair's own check makes the existing method create a new invited chapter and notify the partner, once — is accepted for this phase (it needs a zero-round chapter in play that ends inside two or three round trips; the harm is one unasked invitation that can be cancelled); the real close is an "ensure rounds for THIS session" call that never creates a session *If wrong:* a rare stray invitation. FOR THE OWNER / a later task.
- **Task 6.** one small fix round: (1) Cancel's re-read no longer hangs on `maybePop()` returning true for something else (the settings sheet opened during the write) — a synchronous canPop branch; (2) a test for Cancel returning after the player has left; (3) Start answering's tap sound pinned, as Begin's is; (4) a test title that claims "plays nothing" asserts it. The controller reads the diff instead of a re-review *If wrong:* one small change not seen by a fresh reviewer.
- **Task 7.** Important 1 — the wait's own re-reads (the poll, the watch, "See the answers") are NOT a write: they invalidate the chapter read without the mark, so a re-read that fails keeps the wait on screen; the poll keeps asking for the chapter every tick once the round is seen (at most one read in flight) and ends only when the reveal replaces the wait. This changes the brief's "cancels the poll" to "stops reading the round and keeps asking for the chapter"; the test that pinned the poll stopping is re-pointed — a wait is the screen a player leaves open on a patchy connection *If wrong:* a chapter read every two seconds while a seen round has not yet drawn.
- **Task 7.** Important 2 — the reveal sounds and rises a second time when the chapter completes under it (the router's Leave wrapper goes, so the reveal's State is rebuilt): fixed in the ROUTER (the step screen's State survives the wrapper change, e.g. a key per step screen held in the router's State), with the probe as a router test — assign to Task 7's fix round, which may edit the router for exactly this.
- **Task 7.** Important 3 — "Leave" on "Leave for now?" throws if the partner answered while the dialog was open: take the navigator before the await; the probe becomes a test.
- **Task 7.** Minors 1 (the fake client gains a silent channel that records, and is used in the router host, so tests stop printing 19 lines and the watch's cancel is exercised), 2–4 (a test with no RED, a title that claims more than it tests, an assertion that cannot fail), 5 (the viewer's own removed answer: a test and no empty "You" panel), 6–7 (animation objects made in build / touched first in dispose), 10 (a channel left behind if subscribe throws) join the round; 8, 9, 11 deferred.
- **Build.** Task 9 runs beside Task 7's fix round and Task 8's review — its lib files (start_thirty_six.dart, the two completions, game_complete_screen.dart) overlap neither, and shared test support is kept apart by file ownership *If wrong:* a support-file collision to untangle by hand.
- **Task 8.** Important 1 — the kept draft carries the viewer's id and is restored only for that viewer on that round (the partner signing in on the same phone in the same app run saw the first partner's unsent words); it is also dropped when the journey is ended from this game *If wrong:* a draft lost in a case nobody meets.
- **Task 8.** Important 2 — after each dialog returns (Short answer; Skip this question?), a State that is no longer mounted declines the write (GameWriteDeclined): a partner's skip under an open dialog no longer sends old words under the new question or spends a skip on an unread question *If wrong:* one tap repeated after a rare swap.
- **Task 8.** Important 3 — the tutorial's room never pushes the answer field under the pinned buttons: the room shrinks to what the body has (or the step's target is scrolled into view), and the tutorial state joins the fit tests at 320×568 and 360×640 *If wrong:* a tighter bubble on small phones.
- **Task 8.** a `partner_answered` refusal re-reads NOTHING — the brief stands (rule 1: a write that did not land invalidates nothing the router watches); the controller's line to the reviewer ("re-reads the chapter") was wrong. But the refusal is itself knowledge: after it the screen shows what it would show for partner-answered (the sentence; Skip gone) without a read, if it does not already *If wrong:* Skip stays hidden on one question after a refusal.
- **Task 8.** Minors joining the round: the no-skips notice is drawn ahead of an old failure line; the keyboard in the fit test is 260; the comment that claims more than its assertion; one test that a live refresh which fails keeps the question, its words and both buttons. Deferred: the layout jumps (104 px when the tutorial's room goes; 17 px when the failure line appears) — LIST FOR THE GATE; the report's count; the wait's printed lines (Task 7's fix round is giving the poll fake a silent channel).
- **Task 8.** with the keyboard up the tutorial draws no bubble (at 320×568 the body left is about 104 px and the bubble's Next row needs about 93 px plus margins); it is back, and Next takes a tap, when the keyboard goes down — accepted in place of "Next takes a tap with the keyboard up": a tutorial hidden while a player types is better than one covering the field *If wrong:* a first-time player who opens the keyboard at once sees the tutorial a moment later.
- **Build.** Task 12 (the chat case) is dispatched now, ahead of Tasks 10 and 11 — its two files (chat_screen.dart, chat_entry_test.dart) overlap no other task and its tests assert only what the case pushes; between now and Task 10 a chat card with no session points at a landing page that is not registered yet, on a branch nobody runs *If wrong:* none once Task 10 lands.
- **Task 8.** fix round 2 (small): the draft asks who is signed in NOW at call time (a seam in the draft's own file; the cached provider is not edited), with the test switching the client's account; the tutorial is placed again when the screen's size, text scale or insets change (rotation put the field under Submit — probe R3); the stale comment in thirty_six_answers_so_far.dart corrected *If wrong:* one more small commit.
- **Task 8.** in the tutorial's body mode (phones up to about 390×740) the bubble sits over the answer field on step 1 and over the question on steps 2–3 (the top of the field on step 3); the field is never under the buttons and nothing is stuck — accepted as a matter of art, LIST FOR THE GATE (pictures in scratchpad/t8r/…/probe_out/) *If wrong:* a first-time player on a small phone reads "Write your answer" with the question covered until they tap Next.
- **Build.** Tasks 10 and 11 run side by side and beside Task 9's review, Task 8's fix round 2 and Task 12 — no two builders share a lib file; shared test support is append-only when unmodified, else a new support file *If wrong:* a collision to untangle by hand.
- **Task 9.** I-1 — the kept close lasts one visit of the route, not the app run (a Chapter 2 end reopened after the journey completed offered "Start Chapter 3", whose invite can only fail; reachable from a chat card once Task 12 lands); on a new visit the server is asked again (the function is safe to call twice) *If wrong:* one extra close call per reopening of a finished chapter.
- **Task 9.** Minors 1–9 join the round (the door closes nothing; Play again's quiet/two taps/Not now; the standing dropped after a close; the `ended` branch; the unknown partner on the journey's end; a journey with three stamps throws instead of asking for Chapter 4; a comment; the standing invalidated when a journey was made but its invite failed; !isLoading). Deferred: 10, 11. Deviations b–e accepted (e: the win sound again after the router's error and Try again).
- **Task 8.** that round is two small fixes with RED-first tests; the controller read the production diff (the account is asked at call time in both places; the placement cannot oscillate — the room is left out of the content it measures) instead of a third review; the whole-phase review reads the placement geometry again (it climbs to the nearest RenderPositionedBox and reads the scroll position) *If wrong:* one geometry bug on a resize mid-tutorial not seen by a fresh reviewer until the final review.
- **Task 12.** an eight-line edit that is the brief's code word for word, with two tests that fail on the old route; the controller read the diff (the case matches Truth or Dare's shape; both labels in order; nothing else in the file changed) instead of dispatching a reviewer; the whole-phase review reads it again *If wrong:* a chat-side mistake not seen by a fresh reviewer until the final review.
- **Task 9.** the fix round's production change is about 60 lines (the visit mark in the route's PageStorage; drop-and-ask-again when a kept result has come back; the three-stamps throw; the standing dropped after createJourney), each with a RED-first test and the suite green on a quiet tree; the controller read the diff instead of a scoped re-review, to keep to one heavy job at a time; the whole-phase review reads it again *If wrong:* a flaw in the visit mark not seen by a fresh reviewer until the final review.
- **Task 10.** I1 — the open-time invalidation moves after the frame and runs only when something is cached (inside build it threw "markNeedsBuild during build" when a second landing page was built over a first — debug only, but any second watcher of the standing would meet it) *If wrong:* the first frame of a reopened page shows the old standing.
- **Task 10.** I2 — startThirtySixJourney asks "Start a new journey?" when the caller says so OR its own re-read shows the last journey completed (a failed read is `fresh`, so Play started a second journey and invited the partner with no question asked — decision 6) — fixed in the start, one place *If wrong:* one extra question in a case nobody meets.
- **Task 10.** I3 — the "live event just after the opening read" test pumps until the page listens and asserts the event landed.
- **Task 10.** one seam for a completed chapter's session: Task 11's thirtySixCompletedChaptersProvider stays (one read for all three; Your journey needs them at draw time), Task 10's thirty_six_completed_chapter.dart is deleted, the controller refreshes the family, and the kept provider orders by created_at descending (matches the chapter list; never null) — done in this fix round, now that nobody else is in the tree *If wrong:* a tie-break between two completed sessions of one chapter that nobody chose.
- **Task 10.** Minors joining: failed reads of the game's relationship and partner-name providers dropped on open and resume (a couple mid-chapter saw Play until a second tap); three unpinned behaviours pinned. Deferred below.
- **Task 10.** the round's production change is about 50 lines, each as ruled, RED-first, on a green suite run alone; the controller read the diff instead of a scoped re-review (one heavy job at a time); the whole-phase review reads it again *If wrong:* a flaw not seen by a fresh reviewer until the final review.
- **Task 11.** one tidy round of Minors 1, 3+9, 4, 5, 6, 7, 8, 11 (tests that pin the second tap; ONE shared End journey function for the router and Your journey; a working sign during a removal; one Try again after both copies fail; test gaps; golden dates at 12:00 UTC; bin labels with the question number) *If wrong:* a slightly larger commit.
- **Task 11.** End journey's message says "and the chapter in play with it" only when a chapter is in play; between chapters on Your journey it is "The journey ends for you and {name}. A new journey starts again from Chapter 1." — the brief's sentence was untrue there *If wrong:* one sentence. FOR THE OWNER to confirm the wording.
- **Task 11.** a tidy round of Minors on an approved task, on a green suite run alone; the controller read the router, shared-function and provider diffs (the router's change is the shared call; the draft drop and the standing invalidation moved into the shared function) instead of a re-review; the whole-phase review reads it again *If wrong:* a flaw not seen by a fresh reviewer until the final review.
- **Task 13.** Task 13 is test-only and the phase's last task; its task review is folded into the whole-phase review (which is told to read its fit test, the support changes and the Truth or Dare fit test's re-pointing as a task review would), to keep to one heavy job at a time *If wrong:* Task 13's findings arrive with the final review's instead of before it.
- **Final review.** re-graded by what a player gets, the fix wave takes F1, F2 (inside the plan's rules), F3, F4 (the three push guards only), F5 (the heal), F6, F7, F8, F9, F10 (the wait's seen state; the no-skips words), F11, F14, F16 — one dispatch, three commits (platform; account; the game's screens), then one scoped re-review. F6 (an ended chapter left on screen with live buttons, a stuck sheet), F9 (a reflection still drawn from an answer removed for being too private) and F11 (typed words overwritten) are graded Important by effect; F7, F8, F10, F14, F16 are cheap and sit in files the wave already opens *If wrong:* a larger fix wave than the reviewer's minimum.
- **Final review.** F1 — the chapter's end chooses its primary from the JOURNEY as it is now (completed → See your journey; in progress, the next chapter is this one + 1 and nothing in play → Start Chapter; a chapter in play → "Continue Chapter K", opened with no dialog; anything else, or a failed read → no primary), and a chapter that already reads completed when the end opens is not closed again (this replaces the per-visit close's extra server call — F13) — amends the Task 9 I-1 ruling, which treated the symptom *If wrong:* a finished chapter's end with no primary where one would have worked.
- **Final review.** F2 — fixed inside the plan's rules, without editing an existing provider: the chapter reader, Submit, Remove and the repair ask who is signed in NOW; and when the signed-in account differs from the game's cached id, the game's cached id, relationship and partner-name reads and the standing are invalidated (invalidating an existing provider is allowed) at the landing page's open/resume and the session router's open — so a second account on the same phone can play without restarting. The hub's own cached id (games_hub_providers.dart:13) is outside this game: FOR THE OWNER *If wrong:* one comparison per open.
- **Final review.** F3 — a definition may opt out of row numbers (one bool on GameDefinition, default as today, so no other game's picture changes); 36 Questions opts out, since its rows carry their own chapter numbers ("3. Chapter 2: Deeper" read as a bug on the game's front page). The owner was told and may reverse it *If wrong:* one bool flipped and two pictures regenerated.
- **Final review.** F4 — in this wave only the three unguarded pushes are guarded against a second tap; the platform change (GameSessionGate invalidates after its first frame and draws loading until asked; thirtySixChapterAnswersProvider then goes; _settleLater lifted into GameWriteGates) is the FIRST task of phase 4a, with Truth or Dare's suite as its check *If wrong:* the next game's builder meets the same build-time throw before that task lands.
- **Final review.** F6 — fixed in the platform (game_leave.dart): `run` closes the routes above before returning `stayed` while an end is running or done, and one helper leaves by the game's own route (else re-reads), used by 36 Questions' router, Your journey and Truth or Dare's router — Truth or Dare's router is touched for exactly this call, its leave tests green unedited *If wrong:* a Truth or Dare leave regression (its suite is the check).
- **Final review.** F10 — once the round is seen answered the wait says "{Name} has answered" / "Your answers are ready." with "See the answers" alone (no "See answers so far" beside it); the no-skips notice says the two skips are shared. "See your journey" on Chapter 3's end and "Back to games" stay — FOR THE OWNER (words).
- **Final review.** a narrow follow-up fix, against "one fix wave": N1 is a regression the wave itself introduced on a main path (the same go_router trap the platform contract already documents — a replaced push never completes), so it is fixed now (reset the guard when Your journey's route is in front again), with N2 alongside (same wave's residue, one screen). No third review: the controller reads the diff and runs the covering tests and the whole suite *If wrong:* a two-line guard fix not seen by a fresh reviewer.

### Appendix B: small findings left open

Found by reviews and left on purpose. None blocks the device gate.

- **Task 3.** the partner re-answering over their own removed row takes no lock on the round; uncommitted at the second check, it commits onto the new question (migration:171-176) — covered by the owner's follow-up above
- **Task 3.** task-3 green and race logs are annotated transcripts, not raw captures; build logs carry the expected unrelated errors
- **Task 1.** a three-line reflow for a one-token change (truth_or_dare_session_router_screen.dart:99-101); the skip reason still names `_Message` (truth_or_dare_fit_test.dart:328); a literal that is now GameStrings.notThrough (truth_or_dare_round_result_screen.dart:158-159); This or That's question_screen.dart:227-231 is the last copy of the closeRoutesAbove code (untouchable this phase)
- **Task 2.** skipLoadingOnReload is not set, so a dependency-driven reload of a read draws loading and drops typed text (as the old router did) (game_session_gate.dart:163-171)
- **Task 2.** after a live refresh that failed and was kept, a write that works shows the error screen (busy) during its re-read, then the game — no one-line fix keeps rule 3 — FOR THE OWNER to know
- **Task 2.** three absence assertions have their control in another test (game_session_gate_test.dart:181, 207-208; game_write_gate_test.dart:186)
- **Task 4.** the game's own currentUserIdProvider / currentRelationshipIdProvider cache the first answer for the app run; after an account switch the viewer's answers would be filed as the partner's — existing, as in the hub — FOR THE OWNER
- **Task 2.** Truth or Dare's invite-sent screen has no "cancel works, the re-read still shows the invitation, Cancel invitation takes a tap again" test (a gap older than this task; the mixin's platform test covers the mechanism) — for the final review
- **Task 2.** Truth or Dare's advance marks "a write landed" after its provider has asked for the re-read, the reverse of the documented order; only microtasks separate them (router onNext) — the one Truth or Dare write not through gameWriteLanded
- **Task 4.** the two debugPrint lines are not pinned by a test and print in the test output (thirty_six_calls_test.dart:163, :386)
- **Task 4.** one brittle expectation, `round_number.asc.nullslast` — startsWith('round_number.asc') is enough (thirty_six_calls_test.dart:350)
- **Task 5.** the partner who loses a simultaneous repair fails on the unique index and sees "This chapter could not be found." until the winner's next insert fires a live event; with the socket down only Back (router repair)
- **Task 5.** the router's use of the visit has no behavioural test until Task 8 (a constant visit, or a gate.watch inside the data callback, passes everything here) — carry to Task 8
- **Task 5.** a ControlledLive is made per pump and never closed, and one held Completer is made in support, not in the test body (support/shell_screens.dart:54, :92) — Task 6 is appending to that file now; fix in Task 13
- **Task 5.** the ink tests run under two light themes only (thirty_six_router_test.dart:763-801); a wrong-typed `extra` on the new route is untested
- **Task 5.** RED evidence is one compile error for 35 tests, with six mutations covering the repair, the leave steps and the visit's position
- **Task 5.** the visit surviving an error screen and Try again has no test (the code watches it above the gate; a source scan guards the position)
- **Task 6.** ThirtySixChapterLength lives in the introduction's file and the invitation imports a sibling screen to get it; _begin and _startAnswering are the same three lines — both belong in the game's shared files
- **Task 6.** the invitation's title wraps leaving "Deeper" alone on its second line — LIST FOR THE GATE; the door is replaced one frame after it is pushed, so two page transitions start back to back (both draw loading) — FOR A DEVICE
- **Task 7.** system back on the wait goes round "Leave for now?" (no PopScope; the brief asked only for onBack) — FOR THE OWNER
- **Task 7.** the door test does not assert no poll started and no visit written; helpers copied from the router test (visitOn, host, router, pumpOpener); no picture of the "See the answers" state
- **Task 7.** Minors 8 (the door's no-poll/no-visit not asserted), 9 (host helpers copied from the router test — Task 13 hoists), 11 (no picture of "See the answers")
- **Task 7.** the watch's own both_answered check is driven only through the seam (the fake channel drops its callback) (support/thirty_six_fakes.dart:281-288)
- **Task 7.** after the gate's error and Try again a reveal is a new State and sounds again — reachable only after a marked write's re-read fails under a reveal
- **Task 9.** a completed chapter of a journey that was later ENDED still offers "Start Chapter N+1", which the server refuses ("The invitation could not be sent. Try again." each time) — needs the end screen to know the journey's state — FOR THE OWNER / the final review
- **Task 9.** in the start's `ended` branch a chapter the partner closes between the two reads is asked for again as a replay of N, not N+1 (a narrow race, the same one the landing caption has)
- **Task 8.** sending an answer still uses the game's cached account id (the owner note above); _roomDrawn and _coachFitFor are set during build (thirty_six_question_screen.dart)
- **Task 10.** the landing rows read "1. Chapter 1: Warm Up" — the platform's row number and the chapter's own; in `waiting` "Open game" is row 1 so the chapters become 2, 3, 4 — LIST FOR THE GATE (owner's call; a fix is in the platform's row or the titles)
- **Task 10.** thirtySixStartFailureText says "The invitation could not be sent. Try again." for failures where no invitation was tried (a failed read; three stamped chapters, where Try again can never work)
- **Task 10.** on a phone the first open with a chapter in play reads the standing twice (the live provider emits on subscribe); a stamped chapter with no completed session says "That did not go through" on every tap (inconsistent data only); three debugPrint lines in test output
- **Task 10.** the Chapter 1 row's own confirmNewJourney flag is now redundant (its pin fails only with the start's fix also reverted); the partner-name half of the failed-read drop is untested (the fakes cannot fail that read)
- **Task 11.** the chapter's end keeps a reflection drawn from an answer just removed (removeAnswer hides such reflections; the end asked once and keeps the text) — for the final review (the completion screen)
- **Task 11.** with a replay of a completed chapter in play, Your journey shows no "In progress" row (the landing page still offers it); removeAnswer is three writes — a later one failing leaves the old text until something re-reads (repository, not editable) — FOR THE OWNER
- **Task 11.** GameLeaveGate.run returns `stayed` before askToLeaveGame closes the sheet (platform, game_leave.dart:126) — a second Leave tap after an end that worked, with nowhere to pop, leaves the sheet open until the re-read lands (the router's case; Your journey's is fixed in this round) — for the final review
- **Final review.** F12 — only the partner who makes the last tap meets a chapter's or the journey's end screen and its reflection; the other finds "Chapter 2 is next" / "Play again" on the landing page (not a regression) — FOR THE OWNER (a "See how it ended" row on Your journey is about ten lines)
- **Final review.** F15 — six providers in thirty_six_question_providers.dart have no reader and ThirtySixJourneyHistoryScreen has no route (existing files the plan forbade editing) — phase 5 removals; Your journey hand-builds the gate's settled/shown rules (its reads are keyed by journey) — with the 4a platform task
- **Final review.** the tutorial's placement is tied to ThirtySixScaffold's structure only by a comment; content that grows more than the 48 px slack while the tutorial shows is not covered; a direct RPC call can skip a revealed round whose partner answer was removed (not reachable from the app); a partner's skip under typed words rebuilds the screen, so the keyboard closes
- **Final review.** N3 — every return from View answers blanks the chapter end's reflection and asks again (the generator is called again where none is stored); re-ask only when the answers changed
- **Final review.** the journey is read once per chapter-end State, so a partner who starts Chapter N+1 while this end is open still meets "Invite … Send invitation", which then opens their chapter; no sign on screen while End journey runs (the sheet now closes); two page pops in one frame (the answers, then the game) on leave has no test
