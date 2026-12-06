# Games Platform — Phase 5: The Finish — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Finish the Games platform: a push when a move passes to a player, when a partner joins and when a game ends, and a tap that opens that game; one way out of a game opened with nothing behind it; the sounds that are missing or play too often; Snakes and Ladders' and Word Hunt's server rules; a caller check on two 36 Questions functions; the server saying whose move it is between moves, and the hub and the chat card saying only that; the game routes out of the chat screen; the old picker sheet, the old hubs and lobbies and their routes removed; the user manual brought up to the five games.

**Architecture:** The push is one SQL helper (`game_queue_turn_push`) called by triggers on the tables the moves are written to, never by lines inside the RPCs: three of the five games write their moves straight to tables from the phone, and a function written out again later keeps its trigger. A push is queued a minute ahead and cancelled when its recipient plays first, so nobody is pushed about a game they are in. On the phone a tap reads the session's type and opens the game through `openGameRoute`, which moves out of the chat screen into Games with the enum and maps the chat's cards route by. Everything else is a small lift into the platform, each with the five games' existing suites as its check, then the removals, each with its old tests mapped to a living successor first. The server's read of whose move it is (`session_game_round_state`) is restated under its ungated name, with the wrapper proven untouched, and the hub row, the landing button and the chat card then say "Your turn" or "Waiting" only when the server names a player, so the app is right or silent on a server of either age.

**Tech stack:** Flutter 3.29.1, Riverpod 2, GoRouter 10.2.0, Supabase Postgres. Five migrations. No new dependency, no edge function change.

**Spec:** `docs/superpowers/specs/2026-11-19-games-platform-design.md` — §1.1, §1.3, §3.3, §3.4, §5, §6 (phase 5), §7, §9. The map of today's code, with file and line for every statement, is `.superpowers/sdd/research/phase5-finish.md` ("the research"; its S-numbers and Q-numbers are used below). The plan this one follows in shape, and its phase notes: `docs/superpowers/plans/2026-11-28-games-platform-phase-4b-snakes-and-ladders.md`. The platform contract is in the doc comments of `lib/features/games/platform/game_definition.dart`, `shell/game_session_gate.dart`, `shell/game_write_gate.dart` and `shell/game_leave.dart`.

This is **phase 5 of 5**, the last.

**Tasks:** 21. The research proposed fifteen. Its task 1 (the push on the server) is two here: the helper with the session's own moves, then the answer tables and the reminder. Its task 2 (the rules on the server) is three, each in a migration file of its own: Snakes and Ladders' and Word Hunt's rules, 36 Questions' caller check, and whose move between moves. Its task 5 is two: the tap, then the two phone-side sends. Its task 6 is two: Snakes and Ladders, then Word Hunt with 36 Questions' filter. Its task 7 is two: whose move in words, then the hub's account and the partner's name. Its task 12 is two: the router's removals, then unread code with the documents (its task 14).

Names used below:

| Short | Full path |
|---|---|
| `G/` | `lib/features/games/` |
| `P/` | `lib/features/games/platform/` |
| `S/`, `W/`, `Q/`, `TD/`, `TT/` | `G/snakes_and_ladders/`, `G/word_hunt/`, `G/thirty_six_questions/`, `G/truth_or_dare/`, `G/this_or_that/` |
| `TG/`, `TP/` | `test/features/games/`, `test/features/games/platform/` |
| `chat` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| `router` | `lib/app/routing/app_router.dart` |
| `tapcfg` | `lib/core/notifications/config/notification_config.dart` |
| `onesig` | `lib/core/notifications/services/onesignal_service.dart` |
| `untouched` | `test/architecture/games_untouched_test.dart` |
| `sheet` | `G/presentation/widgets/chat_games_sheet.dart` |
| `M/`, `ST/`, `F/` | `supabase/migrations/`, `supabase/tests/`, `supabase/functions/` |
| `WS/` | `.superpowers/sdd/2026-11-29-games-platform-phase-5-finish/` (this plan's workspace: logs and reports) |
| `tot` | `M/20260934100000_this_or_that_game_hardening.sql` |
| `snk`, `snk0` | `M/20260935160000_snakes_final_hardening.sql`, `M/20260935110000_snakes_and_ladders_rpcs.sql` |
| `wh0`, `wh1`, `wh2`, `whp` | `M/20260936120000_word_hunt_rpcs.sql`, `M/20260936190000_word_hunt_review_fixes.sql`, `M/20260936200000_word_hunt_review_fixes_2.sql`, `M/20260936210000_word_hunt_play_hardening.sql` |
| `inv` | `M/20260937140000_game_invite_36q_rounds.sql` |
| `quiet`, `qstate` | `M/20261017170000_quiet_hours.sql`, `M/20261018140000_quiet_states.sql` |
| `life`, `reads` | `M/20261018100000_relationship_lifecycle_v2.sql`, `M/20261018110200_chapter_reads.sql` |
| `tsq`, `state`, `lock` | `M/20260625120000_thirty_six_questions_journey.sql`, `M/20260932210000_thirty_six_card_moves.sql` (the last definition of `session_game_round_state`), `M/20261017195000_security_lockdown.sql` |
| **File A**, **File B**, **File C** | `M/20261201100020_game_turn_push.sql`, `M/20261201100030_game_turn_push_answers.sql`, `M/20261201100040_snakes_word_hunt_rules.sql` |
| **File D**, **File E** | `M/20261201100050_thirty_six_caller_checks.sql`, `M/20261201100060_whose_move_between_moves.sql` |

## Global Constraints

- **Worktree only.** `/Users/user/attune/.worktrees/games-v2`, branch `feat/games-advance`, from `a3851b0e`. Never read from, `cd` to, run commands in or edit `/Users/user/attune` (the main tree, another checkout holding the owner's uncommitted work). No push, merge, rebase or deploy: the owner deploys. No feature flag for Games (owner, 2026-11-23).
- **One task at a time** (owner, 2026-11-27): implementer, review, fix, re-review, then the next task. An implementer runs ONE test process at a time on this machine and redirects long output to a file under `WS/` (`flutter test … > WS/task-N-suite.log 2>&1`), reading the tail.
- **Model roles** (owner, 2026-11-28): this plan was written with Fable; every task is implemented and reviewed with Opus 5.5. A reviewer checks the task's brief and, beyond it, the task's own **Review this task for** list. A fix round that reworks more than its finding asked for gets a scoped re-review before the next task builds on it (Tasks 1 to 5, 7 and 18 above all).
- **Commits.** One commit per task with the message the task gives, path-limited (`git commit -m "…" -- <paths>`), ending with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Fix rounds add commits, never amend. **Never committed:** `backup-before-planning-p2.sql`, `supabase/.temp/cli-latest`.
- **Files outside `lib/features/games/` and `test/features/games/`.** The owner approved this list (2026-11-29), and nothing else: **anything NOT on it is raised to the owner first, not edited.** The approval covers every test outside Games that pins a line this plan moves or removes, beyond the five the research named (controller, 2026-11-29; decision 42): each is named in the task that moves the lines it pins and changes in the same commit.

| File | Task | What changes, and nothing else |
|---|---|---|
| `chat` | 7 | `:69` (one import line out), `:76` (one import line replaced) and `:5155-5366` (the blank line after the month list and everything under it, cut). No line between them. |
| `router` | 18 | Six `GoRoute` blocks, their six `RouteNames` constants and six imports removed; four comments corrected. |
| `lib/features/onboarding/presentation/screens/ask2_flow.dart` | 18 | `:215`, one line. |
| `tapcfg` | 8 | One `case` group of three labels and two imports (`dart:async`, the Games file). |
| `onesig` | 8 | One private method, one `||` clause and one import. |
| `lib/app/documentations/user_manual/data/` | 20 | `games_docs.dart`, `truth_or_dare_docs.dart`, `this_or_that_docs.dart`, `thirty_six_questions_docs.dart`, two new topic files, and `manual_documentation_registry.dart` (the list and the Games related ids). |
| `tool/generate_truth_or_dare_sounds.dart`, `assets/sounds/game_card_flip.wav` | 16 | One clip added to the tool; the file it writes. (`assets/sounds/README.md` already lists the file, and is not edited.) |
| `lib/architecture/GAMES.md`, `SNAKES_AND_LADDERS_SPEC.md`, `WORD_HUNT_GAME_SPEC.md` | 19 | The table at `GAMES.md:28-45` and one paragraph under it; one block quote at the top of each of the other two (owner, 2026-11-29; decision 41). |
| `M/`, `ST/` | 1 to 5 | Files A to E; five new contract files, one new script. No existing migration or contract file is edited. |
| Tests outside Games that pin those lines | | `untouched` (7, 18); `test/features/location/location_wiring_test.dart` (7); `test/accessibility/w10/in_chat_games_large_text_test.dart` (7); `test/accessibility/large_text_test.dart` (17); `test/app/routing/app_router_sign_in_test.dart` (18); `test/architecture/text_scale_routes_test.dart` (17: the sample import of one test; 18: one number and one title); `test/app/documentations/documentation_registry_related_modules_test.dart` (20); new `test/core/notifications/game_push_tap_test.dart` (8). |

  **Stale after this plan and NOT edited** (not on the list; recorded for the owner): the comment at `lib/app/text_scale_policy.dart:25-29` (it names the sheet and the tile) and the prefix `'/customQuestion'` at `:45` (it will match no route); the comment at `lib/core/ui/neon/neon_tokens.dart:17` (it names `GameHubTheme`); `test/app/text_scale_policy_test.dart:144-149` (path strings of removed routes; the policy is by prefix, so it passes); `F/process-scheduled-notifications/index.ts`; `lib/features/safety/`; `lib/core/ui/feedback/sound_service.dart`.
- **Shared files** (`chat`, `router`, `main.dart`, the notification files, shared providers, core widgets) are edited by the owner on `main`. Touch only the lines a task names, by hand; never reformat. `dart format` NEW files only: the repository uses an older formatter, and formatting an existing file reflows it. Each task that edits one states its regression risk and what it is NOT changing. A test that pins such a file's source changes in the SAME commit as the lines it pins, and the task says which pinned lines move.
- **Migrations.** Only in `20261201100000`–`20261201109999`. `…100000` and `…100010` are taken. This phase adds File A (`…100020`), File B (`…100030`), File C (`…100040`), File D (`…100050`) and File E (`…100060`), one per SQL task; a committed migration is never edited again. Never `supabase start`, `supabase db reset` or `supabase db push` (Docker is not running; the owner deploys).
- **The migration traps are rules:**
  1. Five game read functions (`session_game_round_state`, `this_or_that_round_state`, `get_snakes_session_state`, `get_word_hunt_state`, `get_revealed_round`) are wrappers since `reads:326-412`; the real bodies are named `…__ungated`. A plain `CREATE OR REPLACE` of a wrapper's name reopens a closed chapter's games to its former members. **One file of this plan restates one of the five: File E (Task 5) replaces `session_game_round_state__ungated(uuid)` — under that name, never the wrapper's.** It repeats the revoke `reads` put on that name (`FROM PUBLIC, anon, authenticated`) and grants nothing: the real body is callable by no client. Task 5 proves the wrapper is byte for byte what it was (`pg_get_functiondef` before and after) and that a closed chapter still answers nothing. No other file restates any of the five, under either name; a task that seems to need to: stop and report.
  2. A function written out again silently drops what it did on the side (that is how Paint Ball lost its push: `M/20260933220000_paint_ball_v3_take_turn.sql`). Every restated function is copied from its LAST definition, named below with file and lines, and diffed against it (`diff <(sed -n 'A,Bp' old.sql) <(sed -n 'C,Dp' new.sql)`); the migration's header lists each changed line and says the rest is identical. The diff's output goes in the task's report.
  3. No second overload of an existing function name: a changed contract gets a new name, and the old function stays for the old app.
  4. `scheduled_notifications.source_key` is unique across every row that has one, sent rows included (`M/20260705210000_dating_mode_v1_2_hardening.sql:618-621`). The game pushes of this plan carry no `source_key`.
  5. Triggers, not lines inside RPCs, for the push.
- **SQL contract tests run only on a private throwaway local Postgres database named `attune_games_p5`** — never `attune_test`, never another name. Postgres 17 at `/opt/homebrew/opt/postgresql@17/bin` (put it on the `PATH`).
  - Build: `ATTUNE_TEST_DB=attune_games_p5 scripts/local_pg_setup.sh --no-tests > WS/task-N-pg-build.log 2>&1`. **Expect it to stop (exit 3) at its platform-grants step:** two Dating grants migrations fail on a clean build (`20261106110010…`, `20261107120010…`; failing before this work, not this plan's). Finish the two steps it skipped by hand, without `ON_ERROR_STOP`, as the phase 3a and 3b implementers did: `psql -d attune_games_p5 -f scripts/local_pg_grants.sql`, then `python3 scripts/local_pg_table_privileges.py supabase/migrations | psql -q -d attune_games_p5`.
  - One file: `psql -q -d attune_games_p5 -v ON_ERROR_STOP=1 -f supabase/tests/<file>.sql`; exit 0 is a pass. Each file is `BEGIN; … ROLLBACK;`, callers set through `request.jwt.claims`, in the shape of `ST/thirty_six_skip_contracts.sql:1-40`.
  - The build applies every file in `M/`, so **a contract is shown to fail first by building the database BEFORE the migration file exists** (or with it moved aside), running the test and seeing it fail; then apply the migration alone (`psql -d attune_games_p5 -v ON_ERROR_STOP=1 -f supabase/migrations/<file>.sql`) and see it pass.
  - The whole suite is honest once per fresh database (about 14 AI test files keep their rows): rebuild before each whole-suite run. Phase 3a recorded three unrelated failures (`couple_profile`, `forum_retirement`, `together_rituals`); record the list before and after.
  - A race needs two connections: a script in the style of `ST/thirty_six_skip_concurrent_test.sh` (`ATTUNE_TEST_DB=attune_games_p5 supabase/tests/<script>.sh`), run by hand; `scripts/local_pg_setup.sh` runs a fixed list that does not include it.
  - If no local Postgres can be started: stop and report that plainly. Never claim a test ran.
- **What governs the push** (the product's permanent constraints; each is pinned by the named contract block of Task 1 or 2):

| Rule | Source | Pinned by |
|---|---|---|
| Ending never notifies: nothing is queued unless the relationship is active with its chat open, and every row carries `relationship_id` so the lifecycle cancels it | `lib/architecture/attune/ATTUNE_MASTER_SPEC.md:2925-2927` (constraint 11); `life:97-112` | T1 block 11 |
| No partner-facing counts: no time, score, count or "won" on a lock screen | `ATTUNE_MASTER_SPEC.md:2919-2923` (constraint 10); spec §1.3 | T1 block 5 (the body is the fixed sentence, exactly) |
| Sexual-content comfort is never shown on a lock screen: a push never names a game's tone | `ATTUNE_MASTER_SPEC.md:2934-2938` (constraint 13) | T1 block 8 (a Spicy This or That game: the same words) |
| A lock screen is read by whoever holds the phone: no partner name, no answer, no question | `M/20261017180000_push_copy.sql:3-11`; owner 2026-11-29 | T1 blocks 1, 5, 7; T2 block 1 |
| One notification per event, never a sequence for the same thing; neither partner is notified about what the other is doing | `lib/architecture/attune/ATTUNE_PRINCIPLES_CHECKLIST.md:129-146`, `:341-342` | T1 blocks 3, 4, 6 |
| Quiet hours: a push due 22:00–08:00 local waits for 08:00, unless the game is live | `quiet:25-55`, `:97-109` | T1 block 15 (through the real guard) |
| Quiet states: nothing to a person whose quiet state is on; the partner cannot tell | `qstate:1-25` | T1 block 12; T2 block 4 |
| Pushes switched off: nothing | `notification_settings.push_enabled` | T1 block 12 |
| The Safety lock: taps wait and banners are held, for every push type, with no work here | `onesig:83-128`, `lib/features/safety/presentation/safety_lock_controller.dart:89` | the existing `test/features/safety/safety_lock_gate_test.dart` ("notification taps wait while locked…", "foreground pushes are hidden while locked or on the decoy"); T6 keeps the lock check first and unedited |

- **Deletions.** A file is deleted only after every importer, route and test that reaches it is listed in the task. "A behaviour with no replacement test blocks the deletion" (spec §3.3): each removal task carries the old-tests table (old test → moved word for word, or its named successor), and the report gives each successor's file and line. **`G/presentation/widgets/round_handoff.dart` and `TG/round_handoff_test.dart` are NOT deleted and not edited:** Paint Ball's battle screen draws it (`G/paint_ball/presentation/screens/paint_ball_battle_screen.dart:11`, `:453`); the 4b plan's "For the owner" was wrong about it. Every file of Mirror, Sliding Scale, Scenario, Love Map and Paint Ball, their routes and `P/legacy/` stay. `G/invites/` (the composer bar, its provider, its service) stays.
- **The platform's rules, as they stand in the code:**
  - *The four write rules,* tested by name for every write a task introduces: (1) failed: said in place, nothing a session router watches is invalidated, the control works again; (2) worked: that screen's controls stay quiet until the game is back WITH DATA; (3) worked and the re-read fails: the gate's error with Try again, never the old screen with live buttons; (4) worked and the same screen is shown again: the control takes a tap again; and two taps write once. A write that worked and changed nothing never waits on a read.
  - Who am I is asked at the moment of each use; nothing reads an account id and keeps it.
  - Never invalidate and then watch the same read inside a build. A re-read on open or on resume is asked after the frame.
  - A start, an open and a row tap complete once navigation has BEGUN (`unawaited` pushes); coming back only calls `onResume`.
  - A guard reset by a pushed route's future also resets when the opener's route is in front again (go_router 10.2.0 completes a push only on a pop, never on a replace).
  - Writes go through the `GameWriteGates` mixin.
  - A child that reads meaning into a new object makes its host part of its contract: pin it from the host's side.
  - A failure line is tied to the state it was true of, taken at the tap.
  - What is read aloud once waits for what it names.
- **Text.** Every sentence a player sees comes from a strings file, word for word from "The words" below, non-breaking spaces included; an implementer never invents player-facing text (the one bounded exception is the user manual, Task 20). A partner with no name is "your partner" / "Your partner" through `GameStrings.partnerLabel`; never "Partner". Where text names the pair as a unit it uses the couple's chosen name (`coupleNameProvider`); a sentence about each person is left as it is, "until both of you answer" included (the owner's standing guidance, 2026-10-15). No sentence this plan adds names the pair as a unit, and no existing sentence is reworded for saying "both of you". No won, lost or beat. No raw exception, server sentence or code is shown. Displayed dates go through `MyDateFormat` (date and info joined with `MyDateFormat.join`). Every push sentence is in "The words" too. English only, no `.arb` edits. **Search the WHOLE test tree for a sentence before changing it** (`grep -rn "<the sentence>" test`): a test outside the feature can pin the feature's words.
- **In every file this plan creates or redraws:** no ScreenUtil units; no blur, `MaskFilter`, `saveLayer`, `BackdropFilter` or `Opacity` widget; no app-theme colour; movement through `GameMotion.of`; sound and vibration only through `gameFeedbackProvider`; a dialog or sheet in the game's dark theme; no `setState` after an await without a `mounted` check; the column is `GameContentWidth`.
- **UI is a first-class requirement.** Each task that changes a screen: it fits at 320×568 and 360×640 under both themes in `fitThemes` (`TP/support/game_test_support.dart:103`, asserted non-empty) with the partner name "Bartholomew-James"; it is readable where it sits (3:1 for shapes, 4.5:1 for text against the backdrop where it sits; never by hue alone); its changed pictures are regenerated on macOS and **opened**, and the report says what was seen.
- **Tests.** Screen tests call `useSurface`. A live event comes through `ControlledLive`, fired one pump AFTER mounting, and a live-event test first proves its event LANDED (a call count that moved). A "two taps" test calls the handler twice and names the guard's mutation (the report names the line removed and says the test then failed). An assertion of absence names its positive control. Anything iterating a collection asserts it non-empty first. A request held open is a `Completer` made in the test body. A test never overrides a cached provider with a reactive one when the caching is the bug under test. A fake is a second implementation of the server: checked field by field against the SQL it stands for, and the report gives the comparison. A plan's named mutation is a claim to check: if it does not fail the test, keep the test and add the one that does. A check that settles before it looks cannot see a short animation: measure the settle. A timing change under working code moves what the tests exercise, not only what they assert: after one (a read moved to after the frame, a sound moved to one a frame), say where each event now lands. Every new test has been seen to fail first.
- **Existing tests are the authority.** Every test that passes today passes at the end, or has a named successor in a task's table that fails when the behaviour it names is broken. Never delete or loosen one to get green.
- **Each task ends green:** `flutter test test/features/games test/core/ui`, and, when it touched anything outside Games, `flutter test test/features/chat test/architecture test/accessibility` plus the outside suites the task names. One command at a time.
- **Known, unrelated:** flaky `session_game_abandon`, `session_game_happy_path`, `session_game_invite`, `sound_service`, `audio_session_coordinator`, `chat_streak_retry_test` (re-run the file alone); three failing pictures in `test/accessibility/w10/healing_journal_large_text_test.dart`.
- **Baselines at `a3851b0e`:** `flutter test test/features/games test/core/ui` → `+3971 ~14`, all passing; `flutter test test/features/chat test/architecture test/accessibility` → `+1849 -3` (the three healing-journal pictures); `flutter analyze lib/features/games test/features/games` → `23 issues found.`
- **What "done" cannot mean here: the push delivered.** A contract test shows the right row queued for the right person with the right words. Delivery, the lock screen, quiet hours on a real clock and the tap from a closed app need a deploy and two phones. Task 21 writes what the owner checks on two phones after the deploy, and the deploy order for every server change of phases 3a, 3b and 5 together.

## What is wrong today, and where each item goes

Every item of the research's inventory (its section 1), in plain words. "Left" and "later plan" items are repeated under "For the owner".

| # | What is wrong or left today | Goes to |
|---|---|---|
| W1 | Nothing tells a partner who is elsewhere that it is their move, that the other joined, or that the game is over. The server queues a push only when a game is created. | Tasks 1, 2 |
| W2 | This or That's "Send a reminder" reads a device id from a column nothing writes, sends nothing and says it was sent; the four-hour hold then starts for a reminder nobody got. | Task 2 (the server queues it), Task 9 (the app stops calling the edge function) |
| W3 | 36 Questions' chapter invitation calls an edge function from the phone that refuses every caller but the server, after the chapter was made: the first tap may say the invitation could not be sent. | Task 9 |
| W4 | A tapped game push opens Home. | Task 8 |
| W5 | A "Your move" banner would drop over the board of the game it is about. | Task 8 |
| W6 | Opened with nothing behind it, the header's arrow and "Back to games" do nothing (25 calls of `maybePop()`), in all five games and the shell. | Task 6 |
| W7 | "Back to games" returns to the chat when the game was opened from a chat card. | Task 6 (decision 9) |
| W8 | The card's turn is silent: `assets/sounds/game_card_flip.wav` has never existed, and the README lists it. | Task 16 |
| W9 | The completion sound plays on every opening of a result, old ones included; twice at Chapter 3's end and again after an error and Try again. | Task 16 |
| W10 | Snakes and Ladders: coming back mid-move, one frame fires up to eight clips and vibrations; the your-turn sound plays after the replay on opening. | Task 16 |
| W11 | `GameEvent.turn` shares its clip with `place`. | Left (decision 37): a clip of its own needs `lib/core/ui/feedback/sound_service.dart`, which is not on the list; it goes with the licensed pack. |
| W12 | `openGameRoute`, the destination enum and its maps live in the chat screen and the sheet's file, so Games imports the chat screen. | Task 7 |
| W13 | The old picker sheet is reachable from one place (Paint Ball's exit), lists coming-soon games as startable, and holds the catalogue the chat's icons are read from. | Task 7 (Paint Ball's exit opens the hub; the icons get their own table), Task 17 (the file goes) |
| W14 | Staging a game in the chat's composer is unreachable, and its bar and provider are still wired into the chat screen. | Left for a chat-side cleanup on `main` (decision 7) |
| W15 | The old This or That hub, its tone screen, two unrouted-to custom-question screens, Truth or Dare's old lobby and its tone screen are registered and reached by nobody but onboarding. | Task 18 |
| W16 | Onboarding's "This or That" opens the old hub. | Task 18 |
| W17 | Unread code: five 36 Questions providers and one that is only invalidated, `ThirtySixJourneyHistoryScreen`, `SnakesSession.isInitiator` and `copyWith`, `WordHuntSession.isWaitingForPartner`. | Task 19 (the research also named `SnakesSession.lastTurn` and Word Hunt's `userA` / `userB`: each has a test reader, and stays) |
| W18 | Stale comments in `router` (four) and `chat` (two, inside the tail that is cut). | Task 18, Task 7 |
| W19 | `lib/architecture/GAMES.md`, `SNAKES_AND_LADDERS_SPEC.md` and `WORD_HUNT_GAME_SPEC.md` describe the old screens. | Task 19 |
| W20 | The shared card's two streams pass on no error: a failed stream is silence, and the landing page waits six seconds. | Task 12 |
| W21 | A finished Word Hunt player reads "Round 1 of 1". | Task 12 (no round label for a game of one round) |
| W22 | Between rounds of Truth or Dare, after a This or That reveal, and for a finished Word Hunt player, the hub row and the chat card say "Your turn" to a player with nothing to do. Found while checking, read and not run: the same for a This or That player who has picked while the partner has not. | Task 5 (the server names who is waited on), Task 12 (the hub row, the landing button and the card say only what the server names; on a server that names nobody they are silent) |
| W23 | The hub keeps the first account for the app run; the partner's name is read once per app run. | Task 13 |
| W24 | How to play, from a settings sheet that outlived its screen, runs on a gone context in 36 Questions, Truth or Dare and This or That. | Task 14 |
| W25 | The gear's Leave row always says "Leave game", beside "Stop looking", "End this game?" and "End this journey?". | Task 14 |
| W26 | Two reads on the first opening of a session. | Left, on purpose: the second read closes a real gap (a move made between the opening read and the subscription). Task 15 says so in the gate's doc comment. |
| W27 | The tutorial's hand is cut by the bottom edge at 320×568. | Task 15 |
| W28 | The tutorial covers what it points at in landscape. | Left: locking orientation is an app-wide setting outside Games. |
| W29 | The header's title wraps onto two lines at 320 wide. | Task 15 |
| W30 | Word Hunt's Past games can leave "PM" alone on a line. | Task 15 |
| W31 | "both of you" / "you both" in five This or That sentences. | Left as they are (decision 33): they are sentences about each person, which the owner's guidance of 2026-10-15 leaves alone. |
| W32 | Snakes and Ladders: the server's decline abandons a game in any state; a Cancel invitation, Not now or Leave game sent in the same instant as the partner's Join or winning roll ends that game. It writes no reason and has no behavioural SQL test. | Task 3 (server), Task 10 (app) |
| W33 | The server can hold a Snakes and Ladders game with no board and a Word Hunt with no puzzle, through the generic invite. | Task 3 |
| W34 | An accepted Word Hunt nobody has started cannot be left; it lapses a day later. | Task 3 (server), Task 11 (app) |
| W35 | Five new games an hour, counting every game. | Stays (owner, 2026-11-29). |
| W36 | 36 Questions: `updateChapterStatus` filters on the id alone, so a Cancel that lost the race to Join ends the chapter the partner just joined. | Task 11 (app only) |
| W37 | 36 Questions: the answer and its round mark are two calls (S10); an invitation lapses 48 hours after it was made whoever is answering (S11); a chapter with 1 to 11 rounds can never be closed (S12). Truth or Dare: no unique index on a couple's open game; the swapped-away dare in a JSON field (S14). | A separate, later plan (owner, 2026-11-29). |
| W38 | 36 Questions: `complete_thirty_six_chapter` and `mark_thirty_six_round_complete` never check the caller, and every signed-in user may execute them (S8). | Task 4 |
| W45 | 36 Questions: the generic invite always makes Chapter 1 (S6). | Not planned: its only caller is the chat's composer, which is unreachable, so no player meets it. Listed under "For the owner". |
| W39 | The user manual describes three games, a tone picker, a reminder for every game and a history in the hub; it has no topic for Word Hunt or Snakes and Ladders; Paint Ball's topic describes a game nobody can start. | Task 20 |
| W40 | The hub card growing into the landing page (spec D7). | Not in this phase (decision 14). |
| W41 | "End this game?" stays open over the ending when the game finishes under the question. | Left: closing another route from the router after a frame is what broke phase 3b. |
| W42 | Truth or Dare offers no Leave game on its error screen; "You & your partner" can show for a moment before the name on This or That's end screen; a 36 Questions inviter who can already answer reads "Waiting for {name}" on the hub row and the card. | Left: the first two were not labelled phase 5; the third is true, and the game's own page says more. |
| W43 | Already done before this plan: every other game shows as coming soon (`P/games_catalogue.dart:34-47`); `quietly` lives in the platform's test support (`TP/support/quietly.dart`). | — |
| W44 | Read, not run: every game card and trail line the server writes into the chat is an ordinary message, so it may already ring as a "New message" push, to the player who just moved. | One query on the hosted database, under "Before this reaches users". |

## Decisions

1–3 are the owner's (2026-11-29) and are decided. 4–15 are the owner's on the research's recommendation; each is marked "owner may reverse", with what reversing costs. 16–38 are this plan's. 39–41 are the owner's answers to the questions this plan raised (2026-11-29, later the same day) and are decided. 42 is the controller's ruling. 43–46 are this plan's, made to carry out 40.

**The owner's**

1. **The push: neutral words, design B.** Title "Your move", body "{Game} is waiting for you."; at Join, title "{Game}", body "Your partner has joined. Open Attune to play."; at the end, title "{Game}", body "Your game has finished. Open Attune to see it." No partner name, score, tone or time on a lock screen. Queued about a minute ahead and cancelled if the recipient plays first: one helper, trigger functions, at most one undelivered push per session, the actor's own pending push cancelled. Nothing to a person in a quiet state or with pushes switched off. No push when a game is left, declined or lapses. The two phone-side sends that cannot arrive (This or That's reminder; 36 Questions' chapter invitation) are fixed in this phase. A tapped push opens that game.
2. **Files outside Games: the list in Global Constraints is approved.** Anything not on it is raised first.
3. **The migration: Snakes and Ladders and Word Hunt rules only.** The decline refuses a game that moved on (closing the Cancel invitation / Not now / Leave game races); Word Hunt can be left before Start and cannot be created without a puzzle; the five-games-an-hour limit STAYS; 36 Questions' three server rules (S10–S12) and S14 go to a separate later plan. *(Widened later the same day by decisions 39 and 40: two more files, D and E.)*

**The owner's, on recommendation — owner may reverse**

4. **(Q5) Both phone-side sends are fixed now.** *Reversing:* drop Task 9 and Task 2's reminder block; "Send a reminder" keeps saying a nudge went when nothing did.
5. **(Q6) Five new games an hour stays.** *Reversing (per game, or a higher number):* four creates restated in a migration (`snk:199-206`, `wh0:316-322`, `inv:155-161`, `tot:710-716`), each a full copy of a long function.
6. **(Q10) Leaving an accepted Word Hunt before anyone starts: yes, after a question; it ends for the couple.** *Reversing:* drop File C's second function and Task 11's Word Hunt half; it waits out its day, as now.
7. **(Q7) The old picker sheet is deleted; Paint Ball's "games" exit opens the hub; a finished Paint Ball game has no recap way in until the game returns; the unreachable composer bar stays in the chat for a chat-side cleanup on `main`.** *Reversing (the composer goes too):* about ten more edits inside the chat screen and six chat tests re-pointed or retired.
8. **(Q8) The routes with no pusher are removed; the six 36 Questions doors, the entry route (`thirtySixQuestions`) and the two reveal routes stay for this release.** *Reversing (nothing removed):* drop Task 18; the old screens stay compiled and tested for nobody. *(Everything removed):* the notification case for old 36 Questions pushes (`tapcfg:162-173`) must change with it.
9. **(Q9) The header arrow goes back, or to the app's home when there is nowhere; "Back to games" opens the hub in the game's place when the hub is not under it** (so from a chat card it leads to Games, and Back from there to the chat). *Reversing ("back to where you came from"):* `backToGames` calls `leaveGameScreen` (one line), and the button's label is then untrue from a chat card.
10. **(Q11) 36 Questions' 48 hours counts from the inviter's last answer — in the later plan.** *Reversing (now):* an edge-function change and a second deploy in this phase.
11. **(Q12) The manual is rewritten in the worktree, last.** *Reversing (on `main` instead):* no merge by hand of `manual_documentation_registry.dart`, but the manual then describes games `main` does not have yet.
12. **(Q13) The card's flip sound is a generated placeholder** from the Truth or Dare tool; the licensed pack later swaps files. *Reversing:* drop Task 16's first step; the card stays silent.
13. **(Q14) Words and looks are as "The words" gives them, each reversible in a line:** the Leave row's label per game, the header on one line, every push sentence.
14. **(Q15) The hub card growing into the landing page is NOT in this phase;** decide after the device gate. *Reversing:* one more task, pictures for the owner, and a reduce-motion test.
15. **(Q2–Q4, inside decision 1) Timing, quiet people and unfinished endings are as decision 1 states.** *Reversing timing to "at once":* a look-back query per game, about 60 more lines of SQL and five more test blocks, and a push that can land while a player is typing.

**This plan's**

16. **Five migration files, one per SQL task** (A: the helper and the session's own moves; B: the answer tables and the reminder; C: Snakes and Ladders' and Word Hunt's rules; D: 36 Questions' caller check; E: whose move between moves), so each task's commit is whole and any one can be held back from a deploy. D and E depend on none of A to C, and none depends on them.
17. **No push at a Join that hands the turn to the joiner.** Snakes and Ladders gives the opening roll to whoever joins, so its Join tells the inviter nothing they can act on; the joiner's first roll brings "Your move" a minute later. In data: `joined` is queued only when the session's `current_turn_user_id` after the Join is null or the inviter. *Owner may reverse (one condition in File A).*
18. **A "Your move" push is queued only for a game that is `active`.** An inviter answering 36 Questions before the partner has joined queues nothing: the invitation's own push already went, and a second a minute later is a sequence about one thing. *Owner may reverse (one condition in the helper).*
19. **A write with no signed-in caller queues nothing.** A Word Hunt completed by the hourly sweep (both clocks ran out unattended) tells neither partner; the same sweep run under a member's own call tells the other. *Owner may reverse (it then needs a rule for which of two absent partners is told).*
20. **A game that becomes `abandoned` cancels its pending pushes.** A "Your move" queued thirty seconds before the partner ended the game does not arrive.
21. **A push never fails a move.** Each trigger function swallows any error of its own with a `WARNING` that names it; the move stands.
22. **The reminder says what a move says:** "Your move" / "This or That is waiting for you.", due at once. The sender's name is no longer on the lock screen. *Owner may reverse (the `reminder` words in the helper).*
23. **The invitation's own push is not touched.** `notify_game_invite` (`snk:530-570`) keeps its words ("A game is waiting" / "{Game} — your turn to play.") and still does not look at the quiet state or the switch. Restating it is a change to all ten game types' invitations and was not in the owner's answer. Listed under "For the owner".
24. **The tap reads the session's type from the server** (one read), because the push's data does not carry `game_type` (`F/process-scheduled-notifications/index.ts:95-124`, not on the list). A read that fails, a session this account cannot read, or a type this build does not know: the hub.
25. **"That game is already open" is decided from the router's top page** (its route name, and the session in its `extra` or `?session=`), for the tap and for the banner alike. Nothing is registered or kept.
26. **Games does not import the router.** `P/shell/game_back.dart` holds the home location as its own constant, and a test holds it equal to `RouteNames.home`.
27. **The moved file is `P/game_destinations.dart`,** and every name keeps its spelling (`ChatGameDestination`, `chatGameDestinationForType`, `chatGameTypeForDestination`, `chatGameIconForType`, `openGameRoute`), so a call site changes an import and nothing else. (`TP/game_routes_test.dart` already exists and tests something else.)
28. **Snakes and Ladders keeps its read before the write.** The decline goes on reading first (a stale screen is told without a write) and the write itself now carries the state it was drawn for; the server refuses under the row lock when the game moved inside that round trip. The gateway keeps the method name `declineSession`, with one named argument, so the game's sixty existing assertions on that call stand.
29. **A Word Hunt that could not be ended says one sentence that is true on either server:** "This hunt could not be ended. It may already have begun." The payload hides whether the partner has started (the game's disclosure rule), so the app cannot say more.
30. **A result celebrates once, and only when its game was seen unfinished by the same route** (`GameEndWitness`). A result opened later is silent; a result drawn again after an error and Try again is silent. 36 Questions' journey completion never sounds: Chapter 3's completion, which leads to it, already did. *Owner may reverse (the journey's screen is handed no witness: one line).*
31. **Snakes and Ladders fires one step sound for a frame that crosses several squares.** This reverses a phase 4b requirement ("each event exactly once, also under long jumps") and its test. *Owner may reverse.*
32. **The Leave row's label comes from the scope that offers the leave** (`GameLeaveScope.label`), not from the game's definition: Word Hunt's leave means "End this hunt" on Start and "Stop looking" during the hunt.
33. **This or That's sentences that say "both of you" or "you both" stay as they are** (controller, 2026-11-29). The owner's standing guidance (2026-10-15): when text names the pair as a unit it uses the couple's chosen name; sentences about each person are left alone, for example "removed for both of you" or "until both of you answer". The five sentences the earlier phase notes listed ("Your answers stay hidden until both of you pick.", "Their choice will appear here for both of you.", "What should you both choose between?", "You both reached for the same side.", "You both chose the same answer.") are of the second kind. No test of this plan forbids those words in This or That, and none licenses them in new text: the sentences this plan adds are as "The words" gives them. *Owner may reverse (five strings).*
34. **`game_grid_tile.dart` and `game_hub_theme.dart` go with the sheet** (their only user); the two accessibility tests that draw the tile are on the approved list.
35. **Six routes go, not eight.** The research's Q8 says eight; its own table (4.1) and the code give six with no pusher once onboarding is re-pointed: `thisOrThatGamesHub`, `thisOrThatToneSelector`, `customQuestionList`, `customQuestionCreate`, `truthOrDareGame`, `truthOrDareToneSelector`.
36. **The manual's sentences are drafted by Task 20's implementer inside a list of facts,** and printed whole in the report for the owner to read: the one place this plan does not give the words.
37. **`GameEvent.turn` keeps `place`'s clip** (W11).
38. **Research S6 is not planned** (W45): no player can reach it. S9 stays as it is (decision 5); S10–S12 and S14 are the later plan's (decision 3).

**The owner's answers to this plan's questions (2026-11-29)**

39. **S8 is IN: the caller check.** `complete_thirty_six_chapter(uuid)` and `mark_thirty_six_round_complete(uuid)` get a member check in this phase, as migration `20261201100050` (File D), with a contract test that an outsider and a member of another couple are refused and a member still succeeds: the pattern `20261201100010` used for the skip. The app does not change. (Task 4.)
40. **S3 is IN: whose move, on the server.** The hub row and the chat card stop saying "Your turn" wrongly between Truth or Dare rounds, after a This or That reveal, and to a Word Hunt player who has finished. The real body `session_game_round_state__ungated(uuid)` is restated in a migration of its own, `20261201100060` (File E); the wrapper is NOT overwritten. It is the riskiest SQL change of the phase: it restates a read every session game uses. (Tasks 5 and 12.)
41. **The three documents are approved** for this phase: `lib/architecture/GAMES.md`, `SNAKES_AND_LADDERS_SPEC.md` and `WORD_HUNT_GAME_SPEC.md`. (Task 19.)

**The controller's ruling (2026-11-29)**

42. **Tests outside Games beyond the five the research named are covered** by the owner's approval of the tests that pin those lines: `test/architecture/text_scale_routes_test.dart`, `test/app/documentations/documentation_registry_related_modules_test.dart`, and any other test that pins a line a task moves or removes — each named in that task and changed in the same commit. Anything that is not such a test (`lib/core/ui/feedback/sound_service.dart`, `lib/app/text_scale_policy.dart`, `lib/core/ui/neon/neon_tokens.dart`) stays untouched and listed for the owner.

**This plan's, to carry out decision 40**

43. **A This or That pick counts as "has done their part".** Found while checking: since This or That's picks moved to their own table (`tot`), the function reads neither partner's pick, so a player who has picked reads "Your turn" until the reveal. File E adds the fourth storage shape beside the Mirror truth and the 36 Questions answer. Read, not run: Task 5's contract block decides; if it passes before File E the addition is left out. *Owner may reverse.*
44. **Word Hunt's answer never says the partner has finished.** The game withholds a partner's status until both are done; the function says only whether the VIEWER has finished. A finished player reads "Waiting for {name}"; a player still hunting reads "Your turn" whether or not the partner is done.
45. **The app says "Your turn" or "Waiting" only when the server names one player** (`GameLandingState.moveKnown`). Where it names nobody the hub row shows no line, the landing button says "Open game" and stays enabled, and the card keeps its round label: right or silent on the new server and on an old one. This or That's `(false, false)` is treated as naming nobody, because an old server answers it in every This or That state; the cost is silence at the start of a This or That round on the new server. *Owner may reverse the exception once File E is deployed everywhere (one condition).*
46. **Truth or Dare's waited-on partner between moves is derived as the app derives the turn:** the inviter on odd rounds, the other on even (`TD/presentation/screens/truth_or_dare_session_router_screen.dart:490-501`), and, once a card is answered, the partner who did not answer it.

## The push, as the server will queue it

**The queue row.** One row in `public.scheduled_notifications`:

| Column | Value |
|---|---|
| `user_id` | the recipient |
| `notification_type` | `'immediate'` (as `notify_game_invite`) |
| `scheduled_for` | `now() + interval '60 seconds'`; `now()` for a reminder |
| `status` | `'pending'` |
| `delivery_channel` | the column's default, `'push'` |
| `source_key` | none |
| `metadata` | `type: 'game_turn'`, `kind` (`turn`, `joined`, `ended` or `reminder`; it is not on the worker's allowlist and never reaches a phone), `title`, `body`, `relationship_id`, `session_id`, `game_type` |

**The helper** (File A):

```sql
-- Cancels the pending game_turn pushes of one session: [p_user]'s, or everyone's when p_user is NULL.
CREATE FUNCTION public.game_cancel_turn_push(p_session_id uuid, p_user uuid) RETURNS void
  LANGUAGE sql SECURITY DEFINER SET search_path = '' AS $$
  UPDATE public.scheduled_notifications
     SET status = 'cancelled', source_key = NULL, last_error = 'game_moved', updated_at = now()
   WHERE status = 'pending'
     AND metadata->>'type' = 'game_turn'
     AND metadata->>'session_id' = p_session_id::text
     AND (p_user IS NULL OR user_id = p_user);
$$;

-- Queues one game_turn push for [p_recipient], or nothing.
CREATE FUNCTION public.game_queue_turn_push(p_session_id uuid, p_recipient uuid, p_kind text) RETURNS void
  LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$ … $$;

REVOKE ALL ON FUNCTION public.game_cancel_turn_push(uuid, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.game_queue_turn_push(uuid, uuid, text) FROM PUBLIC, anon, authenticated;
```

`game_queue_turn_push`, in this order (the actor is `auth.uid()`):

1. `p_kind` is not one of `turn`, `joined`, `ended`, `reminder`: `RAISE EXCEPTION 'game_push: unknown kind %'`.
2. The session and its relationship are read. Return when: there is no such session; its `game_type` is not one of `this_or_that`, `truth_or_dare`, `36_questions`, `word_hunt`, `snakes_and_ladders`; the relationship's `status` is not `'active'` or its `chat_archived_at` is not null; `p_recipient` is null or not one of the relationship's `user_a` / `user_b`; the session's `status` is not `'completed'` for `ended`, or not `'active'` for the other three kinds.
3. Return when `p_recipient` is the actor. (The actor's own pending push is cancelled by the trigger, before the helper is called.)
4. `PERFORM public.game_cancel_turn_push(p_session_id, p_recipient);` — a newer push replaces an older one.
5. Return when `public.user_is_quiet(p_recipient)` (`qstate:22-25`), or when a row of `public.notification_settings` for the recipient has `push_enabled = false` (no row: pushes are on).
6. Insert the row above. The game's name is `public.game_type_display_name(game_type)` (its last definition is `M/20260936140000_word_hunt_rpc_write_only.sql:139`; it is NOT restated).

**Which write queues what.** Every trigger function begins by cancelling the actor's own pending push for the session (`game_cancel_turn_push(session, auth.uid())` when `auth.uid()` is not null), then calls the helper at most once. Each wraps its whole body in `BEGIN … EXCEPTION WHEN OTHERS THEN RAISE WARNING '<trigger name>: %', SQLERRM; END;` and returns `NEW` (decision 21).

| Trigger (file) | Fires | Condition, first match | Helper call |
|---|---|---|---|
| `game_push_on_session_change` on `game_sessions` (A) | `AFTER UPDATE OF status, current_turn_user_id, current_round`, `FOR EACH ROW`, `WHEN (OLD.status IS DISTINCT FROM NEW.status OR OLD.current_turn_user_id IS DISTINCT FROM NEW.current_turn_user_id OR OLD.current_round IS DISTINCT FROM NEW.current_round)` | a. `NEW.status = 'abandoned'` and it was not | none; `game_cancel_turn_push(NEW.id, NULL)` (decision 20) |
| | | b. `NEW.status = 'completed'` and it was not | `ended` → the member who is not the actor (no actor: nobody, decision 19) |
| | | c. `OLD.status = 'invited'` and `NEW.status = 'active'`, and `NEW.current_turn_user_id` is null or equals `NEW.initiator_id` | `joined` → `NEW.initiator_id` |
| | | d. both `'active'`, `NEW.current_turn_user_id` is not null and differs from `OLD`'s | `turn` → `NEW.current_turn_user_id` (Snakes and Ladders' roll) |
| | | e. both `'active'`, `NEW.game_type = 'this_or_that'`, `NEW.current_round > OLD.current_round` | `turn` → the member who is not the actor (the next card was chosen) |
| | | f. anything else (Truth or Dare's Next; a version bump) | none — the actor's own push was still cancelled |
| `game_push_on_round_complete` on `game_session_rounds` (B) | `AFTER UPDATE OF both_answered`, `WHEN (NEW.both_answered IS TRUE AND OLD.both_answered IS DISTINCT FROM TRUE)` | a. the session's type is `truth_or_dare` and `NEW.active_partner_id` is not null | `turn` → the member who is not `NEW.active_partner_id` (the reader) |
| | | b. `this_or_that` and `NEW.round_number < ` the session's `total_rounds` | `turn` → the chooser of the next card: `user_a` when `(NEW.round_number + 1) % 2 = 0`, else `user_b` (`tot:481-486`) |
| | | c. anything else (the last round; another game) | none |
| `game_push_on_this_or_that_pick` on `this_or_that_round_answers` (B) | `AFTER INSERT` (a changed pick is an update of the same row and fires nothing) | the other member has no row for `NEW.round_id` | `turn` → the member who is not `NEW.user_id` |
| `game_push_on_thirty_six_answer` on `thirty_six_question_answers` (B) | `AFTER INSERT` | always | `turn` → the member who is not `NEW.user_id` (decision 18 holds it back before Join) |

`request_this_or_that_reminder` (restated in File B from `tot:1060-1168`, one line added after its `UPDATE … SET remind_last_sent_at`): `PERFORM public.game_queue_turn_push(p_session_id, v_recipient_id, 'reminder');`. Its checks, its two refusals, its stamp and its reply (`recipient_id`, `player_id`, `sender_name`) are unchanged; `player_id` goes on being null, so the old app sends nothing of its own.

**What a push does not do.** It is not queued for a game created (the invitation's own trigger does that), left, declined or lapsed; for Word Hunt's guesses (each hunts alone); for a move the recipient made; for any game outside the five.

**Quiet hours** apply with no code here: the queue's `BEFORE INSERT` guard (`quiet:57-178`) moves a row due between 22:00 and 08:00 local to 08:00, unless the game is live (`quiet:42-55`: the recipient was in the chat, or a row of `game_session_rounds` of that session moved, in the last 15 minutes). A deferred row is still `pending`, so a move still cancels it.

## The tap, as the phone will handle it

`P/game_push.dart` (Task 8). The tap handler of `tapcfg` hands the push's data to `openGameFromPush(context, data)`:

1. No `session_id`: the hub is pushed (`gamesHub`).
2. That session's route is in front already (`gameSessionInFront(router) == sessionId`): nothing.
3. The session is read through `gamePushSessionReadProvider` (its `game_type` and `relationship_id`). The read throws, or answers null (not a member — another account is signed in now —, no such game): the hub is pushed.
4. `chatGameDestinationForType(gameType)` is null (a type this build does not know): the hub is pushed.
5. Step 2 again (the read was awaited), then `unawaited(openGameRoute(context, destination, relationshipId: …, sessionId: …))`: the game is PUSHED, so whatever was open is under it, as a chat push does.

A game that has since ended opens on what its own router draws for an ended or finished game. Under the Safety lock the tap is held and replayed by `onesig` before it reaches this code. A tap from a closed app arrives the same way once the navigator is up, with the app's start route under it.

**The session in front — `String? gameSessionInFront(GoRouter router)`.** From `router.routerDelegate.currentConfiguration`: empty → null. The top match is `matches.last`; for a pushed page it is an `ImperativeRouteMatch`, whose own `matches` (a `RouteMatchList`) carries that page's `extra` and `uri` (GoRouter 10 leaves the outer `uri` on the last `go`; `lib/app/text_scale_policy.dart:152-159` reads the top page the same way). By the top route's name:

| Route name | The session is |
|---|---|
| `thisOrThatSessionRouter`, `truthOrDareSessionRouter`, `thirtySixSession` | its `extra`, when it is a `String` |
| `snakesGame`, `wordHuntGame` | its `uri.queryParameters['session']` (null when the route was opened with none) |
| anything else | null |

**The banner — `bool gamePushIsForGameInFront(Map<String, dynamic>? data, GoRouter router)`.** True when `data?['type'] == 'game_turn'`, `data['session_id']` is a non-empty `String`, and it equals `gameSessionInFront(router)`. `onesig` prevents the banner then. Every other push, and a game push about another session, shows as before.

## Whose move, as the server will say it

`session_game_round_state(p_session_id uuid)` answers at most one row, `(viewer_answered boolean, partner_answered boolean)`, to a member of the session's couple; nothing to anyone else, and nothing for a closed chapter. Its name, its shape, its wrapper and its grants do not change. File E changes what the real body (`session_game_round_state__ungated`) answers in four places. Every other answer is what it was.

Reading the row: `(true, false)` — the partner is waited on. `(false, true)` — the viewer is. `(false, false)` — neither has done their part of the open round. No row — the function has nothing to say.

| Game and state (the session is `active`) | Before File E | After File E |
|---|---|---|
| Truth or Dare: a card turned and not yet answered | the turn player `(false, true)`, the other `(true, false)` | the same |
| Truth or Dare: the round's card answered, Next not yet tapped | no row | the reader — the member who is not the round's `active_partner_id` — `(false, true)`; the answerer `(true, false)` |
| Truth or Dare: the card of round `current_round` not yet turned (just joined; just after Next) | no row | that round's turn player — the inviter on odd rounds, the other on even, as the app decides it (`TD/presentation/screens/truth_or_dare_session_router_screen.dart:490-501`) — `(false, true)`; the other `(true, false)` |
| Word Hunt | no row | `(the viewer's attempt is over, false)`. The partner's side is always false: the game does not tell a player whether the partner has finished (`get_word_hunt_state` withholds the partner's status until both are done) |
| This or That: one has picked, the other has not | `(false, false)` to both (read, not run: the picks moved to `this_or_that_round_answers` in `tot`, which the function never learned to read) | the picker `(true, false)`, the other `(false, true)` |
| This or That: the round revealed, and it is not the last | `(false, false)` to both | whoever chooses the next card — `user_a` when the next round's number is even, else `user_b` (`tot:481-486`) — `(false, true)`; the other `(true, false)` |
| This or That: a round nobody has picked in; the last round revealed | `(false, false)`; no row | the same |
| 36 Questions, Mirror, Sliding Scale, Scenario, Snakes and Ladders, Paint Ball; any session that is not `active` | — | the same, each pinned by a contract block |

**What the app makes of the row** (Task 12), for a game in play whose session row names no turn (`current_turn_user_id` is null):

| The server's row | `status` | `moveKnown` | The hub row's line; the landing button | The chat card |
|---|---|---|---|---|
| `(true, false)` | `waiting` | true | "Waiting for {name}" | "Waiting for {name}" |
| `(false, true)` | `yourTurn` | true | "Your turn" | "Your turn" |
| `(false, false)`, any game but This or That | `yourTurn` | true | "Your turn" | the round label when the game has more than one round, else "Tap to play" — as today |
| `(false, false)`, This or That | `yourTurn` | false | no line; "Open game" | the round label |
| no row; the read failed; a flag missing; `(true, true)` | `yourTurn` | false | no line; "Open game" | the round label, or "Tap to play" |

The status is `yourTurn` whenever the server names nobody: a wrong "waiting" would shut a player out of the game. What changes is that nothing SAYS "Your turn" unless the server named the viewer.

**Why This or That's `(false, false)` is not trusted.** An older server answers `(false, false)` for This or That in every state but the last, so the app cannot tell "nobody has picked yet" (true on the new server) from "you picked an hour ago" (an old server). The cost is on the new server: at the start of a This or That round the hub row says nothing and the landing button says "Open game". *Owner may reverse once File E is deployed everywhere: one condition in `landingStateFromCard`.*

**On each server** (the app is right or silent on both):

| | The new server | An old server (the app ahead of its migrations) |
|---|---|---|
| Truth or Dare between moves | the waited-on partner reads "Your turn", the other "Waiting for {name}" | no row: no line on the hub row, "Open game" on the landing page, the round label on the card |
| Word Hunt, the viewer has finished | "Waiting for {name}" | no row: silent, "Tap to play" |
| Word Hunt, the viewer has not finished | "Your turn" | no row: silent, "Tap to play" |
| This or That, one has picked; revealed | named, as the table above | `(false, false)`: silent, the round label |
| 36 Questions; a Truth or Dare card turned; the other session games | as today | as today |

## The words

**In these tables `~` stands for a non-breaking space (` `)**: it keeps a last short word from standing alone on a line, and is part of the string. A push's sentences have plain spaces only.

**The pushes** (Files A and B; `{Game}` is `public.game_type_display_name(game_type)`: This or That, Truth or Dare, 36 Questions, Word Hunt, Snakes and Ladders)

| `kind` | Title | Body |
|---|---|---|
| `turn` | Your move | {Game} is waiting for you. |
| `joined` | {Game} | Your partner has joined. Open Attune to play. |
| `ended` | {Game} | Your game has finished. Open Attune to see it. |
| `reminder` | Your move | This or That is waiting for you. |

**The gear's Leave row** (Task 14; `GameLeaveScope.label`, null meaning `GameStrings.leaveGame`, "Leave game")

| Where | Label | From |
|---|---|---|
| Snakes and Ladders, a game in play | End this game | `SnakesStrings.endThisGame` (exists) |
| Word Hunt, the hunt | Stop looking | `WordHuntStrings.stopLooking` (exists) |
| Word Hunt, Start | End this hunt | `WordHuntStrings.endThisHunt` (Task 11) |
| 36 Questions, a chapter in play | End journey | `thirtySixEndJourneyLabel` (Task 14; the question's own button already says it) |
| Truth or Dare | Leave game | unchanged |

**Word Hunt, leaving before Start** (Task 11; in `W/domain/word_hunt_strings.dart`; `{name}` is `GameStrings.partnerLabel(name)`)

| Name | Text |
|---|---|
| `endThisHunt` | End this hunt |
| `endHuntTitle` | End this~hunt? |
| `endHuntBody(name)` | It ends for you and {name}. Nobody has started~looking. |
| `keepHunt` | Keep it |
| `endHunt` | End hunt |
| `endRefused` | This hunt could not be ended. It may already have~begun. |

An End hunt that fails for any other reason says `GameStrings.notThrough`.

**Whose move, where the server names nobody** (Task 12): the landing button says `GameStrings.openGame` ("Open game", exists); the hub's In play row shows no line under the game's name; the chat card says what it says today (its round label, or "Tap to play").

**No other sentence of any game changes in this plan,** except the label of the gear's Leave row above, and "Open game" on a landing button where the server names nobody.

## Review Focus

What a person will meet that no existing test exercises. Each has a test in the task named.

1. **A push for a paused or ended relationship:** nothing is queued, and a row already queued is cancelled by the lifecycle. (Task 1, block 11.)
2. **A push to a quiet person, or one with pushes switched off:** nothing; the mover's move still lands; the partner cannot tell. (Task 1, block 12; Task 2, block 4.)
3. **Two moves inside the minute:** at every step at most one pending push for the session. (Task 1, block 4.)
4. **The actor's own pending push** is cancelled by their move, also by a move that queues nothing (Truth or Dare's Next). (Task 1, blocks 3 and 9.)
5. **A push tapped from a closed app, with the game already open, for a game that has since ended, for a session of an account no longer signed in, under the Safety lock.** (Task 8. A closed app is the same call once the navigator is up: the tap tests start from the app's first page with nothing else open. The lock is held by the existing safety tests, which Task 8 runs.)
6. **A banner over the game it is about:** none; over anything else, as before. (Task 8.)
7. **Back with nothing behind it,** in each of the five games, from the hub and a landing page, and with a sheet open over the screen. (Task 6.)
8. **A chat card tapped after `openGameRoute` moved:** every destination, with and without a session, opens what it opened before; nothing else about a card changes. (Task 7.)
9. **Onboarding's way into This or That** after the old hub is gone. (Task 18.)
10. **A deep link or a notification still pointing at a removed route:** no pusher is left in `lib/`, and the old 36 Questions push still opens its door. (Task 18.)
11. **The old app against the new server, and the new app against the old server,** for each changed function: `request_this_or_that_reminder` (Tasks 2, 9), `snakes_end_session` with `snakes_decline_session` kept (Tasks 3, 10), `word_hunt_decline_session` (Tasks 3, 11), `game_invite_create` (Task 3), the two 36 Questions functions (Task 4), `session_game_round_state` (Tasks 5, 12).
12. **A function restated without what it did on the side:** the diff against its last definition, in the migration's header and the report. (Tasks 2, 3, 4, 5.)
13. **A deleted file something still imports:** the analyzer and the whole suite after each deletion; the importer list in the task. (Tasks 17, 18, 19.)
14. **The settings sheet outliving its screen,** in each of the five games: How to play still opens the rules, and nothing runs on a gone context. (Task 14.)
15. **Each launch game's whole existing suite after a platform lift:** the back helper (Task 6), the settings opener (Task 14), the header and the coach (Task 15), the completion witness (Task 16).
16. **A decline that lost its race:** Snakes and Ladders' Cancel invitation, Not now and Leave game against the partner's Join and winning roll; Word Hunt's End hunt against the partner's Start; 36 Questions' Cancel against Join. (Tasks 3, 10, 11.)
17. **A result opened a second time, an old result, and a result after Try again:** silent. A result reached by playing: one sound. (Task 16.)
18. **A second account on the same phone opening the hub:** its own games, its own partner's name, with no restart. (Task 13.)
19. **320×568 after the header, the coach and the Leave row changed:** every reachable screen of the five games, and the hub with rows that have a line and rows that have none. (Tasks 12, 15, 21.)
20. **A push that fails:** the move it rode on stands. (Task 1, block 16.)
21. **An outsider, or a member of another couple, calling either 36 Questions function:** refused as if the round or the chapter were not there. (Task 4, blocks 1–3 and 7.)
22. **A member still marking a round and completing a chapter,** from either phone, with everything the completion did on the side. (Task 4, blocks 4 and 8.)
23. **The hub row, the landing button and the card for each game between moves, on the new server AND on an old one:** right, or silent. (Task 5, the blocks under WHAT MUST CHANGE; Task 12, over `whoseMoveRows`, and "on a server that names nobody, every In play row is silent and still opens its game".)
24. **A closed chapter's games still closed to its former members after the read function is restated,** and the wrapper byte for byte what it was. (Task 5: `wrapper_intact`, `closed_chapter_silent`, Step 4's diff, and `ST/chapter_canary_contracts.sql` unedited.)
25. **A game the whose-move change does not mean to touch:** 36 Questions, Mirror, Sliding Scale, a turned Truth or Dare card, Snakes and Ladders answer what they answered. (Task 5, the blocks under WHAT MUST NOT CHANGE, and each game's suite in its Step 5.)

---

## File map

```
supabase/migrations/
  20261201100020_game_turn_push.sql              NEW  File A (Task 1)
  20261201100030_game_turn_push_answers.sql      NEW  File B (Task 2)
  20261201100040_snakes_word_hunt_rules.sql      NEW  File C (Task 3)
  20261201100050_thirty_six_caller_checks.sql    NEW  File D (Task 4)
  20261201100060_whose_move_between_moves.sql    NEW  File E (Task 5)
supabase/tests/
  game_turn_push_contracts.sql                   NEW  (Task 1)
  game_turn_push_answers_contracts.sql           NEW  (Task 2)
  snakes_word_hunt_rules_contracts.sql           NEW  (Task 3)
  snakes_end_concurrent_test.sh                  NEW  (Task 3)
  thirty_six_caller_contracts.sql                NEW  (Task 4)
  whose_move_contracts.sql                       NEW  (Task 5)
  every existing contract file                   --   run, never edited

lib/features/games/platform/
  game_destinations.dart             NEW  the destination enum, its maps, the icon table, openGameRoute, Paint Ball's exits (Task 7)
  game_push.dart                     NEW  the tap, the session in front, the banner rule (Task 8)
  game_account.dart                  NEW  who is signed in now; drops what the hub keeps for another account (Task 13)
  game_strings.dart                  --   unchanged
  game_landing_state.dart            MOD  moveKnown; "Open game" when the move is not known (Task 12)
  game_session_status.dart           MOD  the rule for the server's row; no caption for a game of one round (Task 12)
  shell/game_back.dart               NEW  leaveGameScreen, backToGames (Task 6)
  shell/game_scaffold.dart           MOD  default back (Task 6); the title on one line (Task 15)
  shell/game_landing_screen.dart     MOD  default back (Task 6)
  shell/games_hub_screen.dart        MOD  back (Task 6); import (Task 7); no line when the move is not known (Task 12); account and name on open and resume (Task 13)
  shell/game_landing_page.dart       MOD  account and name on open and resume (Task 13)
  shell/game_leave.dart              MOD  GameLeaveScope.label (Task 14)
  shell/game_settings_sheet.dart     MOD  leaveLabel; openGameSettings (Task 14)
  shell/game_coach.dart              MOD  the hand kept inside its area (Task 15)
  shell/game_session_gate.dart       MOD  a doc comment (Task 15)
  shell/game_complete_screen.dart    MOD  GameEndWitness, witness (Task 16)
  legacy/legacy_game_opener.dart     MOD  imports (Task 7)

lib/features/games/presentation/
  providers/game_card_provider.dart      MOD  both streams pass errors on (Task 12)
  widgets/game_message_bubble.dart       MOD  no round label for a game of one round (Task 12)
  widgets/game_icon.dart, game_trail_line.dart   MOD  one import each (Task 7)
  widgets/chat_games_sheet.dart          MOD  its enum, maps and icon function move out (Task 7); DEL (Task 17)
  widgets/game_grid_tile.dart, game_hub_theme.dart   DEL  (Task 17)
  widgets/round_handoff.dart             --   NOT touched: Paint Ball's

lib/features/games/snakes_and_ladders/
  services/snakes_service.dart           MOD  declineSession(whileStatus), the fallback (Task 10)
  presentation/snakes_calls.dart         MOD  snakesDeclineWhile guards its write (Task 10)
  presentation/widgets/snakes_game_ui.dart       MOD  openGameSettings (Task 14)
  presentation/screens/snakes_game_screen.dart   MOD  back (Task 6); the scope's label (Task 14); the witness (Task 16)
  presentation/screens/snakes_result_screen.dart MOD  back (Task 6); the witness (Task 16)
  presentation/screens/snakes_play_screen.dart   MOD  no turn sound after an opening replay (Task 16)
  presentation/widgets/snakes_move_player.dart   MOD  one step a frame (Task 16)
  models/snakes_models.dart              MOD  isInitiator, copyWith go (Task 19)

lib/features/games/word_hunt/
  domain/word_hunt_strings.dart          MOD  six strings (Task 11)
  presentation/screens/word_hunt_game_screen.dart    MOD  back (Task 6); End hunt on Start (Task 11); the scope's label (Task 14); the witness (Task 16)
  presentation/screens/word_hunt_start_screen.dart   MOD  back (Task 6); leaving, leaveLine (Task 11)
  presentation/screens/word_hunt_wait_screen.dart, word_hunt_result_screen.dart   MOD  back (Task 6); the witness (Task 16)
  presentation/widgets/word_hunt_game_ui.dart        MOD  openGameSettings (Task 14)
  presentation/widgets/word_hunt_past_games_sheet.dart   MOD  the time's space (Task 15)
  models/word_hunt_models.dart           MOD  isWaitingForPartner goes (Task 19)

lib/features/games/thirty_six_questions/
  data/repositories/thirty_six_question_repository.dart   MOD  the phone-side send goes (Task 9); whileStatus (Task 11)
  presentation/screens/*                 MOD  back, seven sites (Task 6); the Cancel's filter (Task 11); the witness (Task 16)
  presentation/thirty_six_end_journey.dart   MOD  thirtySixEndJourneyLabel (Task 14)
  presentation/widgets/thirty_six_game_ui.dart   MOD  openGameSettings (Task 14)
  presentation/providers/thirty_six_question_providers.dart   MOD  six providers go (Task 19)
  presentation/screens/thirty_six_journey_history_screen.dart DEL  (Task 19)

lib/features/games/truth_or_dare/
  truth_or_dare_game.dart                                         MOD  moveKnown passed on (Task 12)
  presentation/screens/truth_or_dare_session_router_screen.dart   MOD  back, three sites (Task 6); the witness (Task 16)
  presentation/screens/truth_or_dare_end_screen.dart              MOD  the witness (Task 16)
  presentation/widgets/truth_or_dare_game_ui.dart                 MOD  openGameSettings (Task 14)
  presentation/screens/truth_or_dare_game_screen.dart, truth_or_dare_tone_selector_screen.dart   DEL  (Task 18)

lib/features/games/this_or_that/
  this_or_that_game.dart                           MOD  moveKnown passed on (Task 12)
  data/repositories/this_or_that_repository.dart   MOD  the phone-side send goes (Task 9)
  presentation/screens/this_or_that_session_router_screen.dart   MOD  back, four sites (Task 6); the witness (Task 16)
  presentation/screens/waiting_screen.dart         MOD  back, two sites (Task 6)
  presentation/screens/end_screen.dart             MOD  the witness (Task 16)
  presentation/widgets/this_or_that_game_ui.dart   MOD  openGameSettings (Task 14)
  presentation/screens/this_or_that_games_hub_screen.dart, tone_selector_screen.dart, custom_question_list_screen.dart, custom_question_create_screen.dart   DEL  (Task 18)

outside Games: see the table in Global Constraints.
```

## Pre-flight: what each task hands the next

| Produced by | Consumed by | What, exactly |
|---|---|---|
| Task 1 | 2, 3, 4, 21 | `public.game_cancel_turn_push(uuid, uuid)`, `public.game_queue_turn_push(uuid, uuid, text)` with the kinds `turn`, `joined`, `ended`, `reminder`; the trigger `game_push_on_session_change`; the row's shape; `ST/game_turn_push_contracts.sql` and its fixture helpers (`pg_temp.act(uuid)`, `pg_temp.pending(session uuid)`, `pg_temp.zone_at(int)`) |
| Task 2 | 9, 21 | `request_this_or_that_reminder` queues the reminder itself; its reply is unchanged |
| Task 3 | 10, 11, 21 | `public.snakes_end_session(p_session_id uuid, p_expected_status text) RETURNS jsonb` — `{ok: true, existing: false}`, `{ok: true, existing: true}` (already abandoned), or an error with `code` `STATE_CHANGED`, `INVALID_INPUT`, `UNAUTHORIZED`, `NOT_FOUND`, `FORBIDDEN`; `snakes_decline_session` unchanged; `word_hunt_decline_session` accepts an `active` hunt with no attempt row and still answers `GAME_IN_PROGRESS` once either partner has started |
| Task 4 | 21 | `mark_thirty_six_round_complete` and `complete_thirty_six_chapter` answer only one of the chapter's couple; signatures, replies and refusals unchanged; the app is not edited |
| Task 5 | 12, 21 | `session_game_round_state` answers as the first table of "Whose move, as the server will say it"; `ST/whose_move_contracts.sql` with its `-- BLOCK <id>` lines |
| Task 6 | 7, 8, 14, 16, 17, 18 | `leaveGameScreen(BuildContext)`, `backToGames(BuildContext)`, `gamesHomeLocation`, `gamesHubIsUnder(GoRouter)` in `P/shell/game_back.dart` |
| Task 7 | 8, 17, 18 | `P/game_destinations.dart`: `ChatGameDestination`, `chatGameTypeForDestination`, `chatGameDestinationForType`, `chatGameIconForType`, `openGameRoute` (same signatures as today); `chat` ends at its month list; `TP/game_destinations_test.dart` |
| Task 8 | 21 | `P/game_push.dart`: `GamePushSession`, `gamePushSessionReadProvider`, `gameSessionInFront`, `gamePushIsForGameInFront`, `openGameFromPush` |
| Task 10 | — | `SnakesGateway.declineSession(String sessionId, {String? whileStatus})`; `snakesEndMissing(Object error)`; `FakeSnakesGateway` implementing `snakes_end_session` |
| Task 11 | 14 | `WordHuntStrings.endThisHunt` and the five others; `wordHuntOffersLeave` true for `start` and `hunt`; `updateChapterStatus(…, whileStatus:)` |
| Task 12 | 13, 21 | `GameLandingState.moveKnown`; `landingAction` saying "Open game" when the move is not known; `whoseMoveRows` in `TP/support/whose_move_rows.dart` |
| Task 13 | 21 | `gamesSignedInNowProvider`, `followGamesAccount(WidgetRef)`, `rereadGamePartnerName(WidgetRef)` in `P/game_account.dart` |
| Task 14 | 16, 21 | `GameLeaveScope({required onLeave, label, required child})`; `showGameSettingsSheet(…, leaveLabel:)`; `openGameSettings(BuildContext, {required GameDefinition definition, VoidCallback? onHowToPlay, VoidCallback? onLeaveGame, String? leaveLabel})`; `thirtySixEndJourneyLabel` |
| Task 16 | 21 | `GameEndWitness`; `GameCompleteScreen.witness` |
| Tasks 6, 11, 14, 16 share | — | The five games' session routers and scaffolds: each task edits only the lines it names (back; the leave; the settings opener; the witness). |
| Tasks 7, 17 share | — | `sheet`: Task 7 takes its enum, maps and icon function out; Task 17 deletes the file. `untouched`: Task 7 takes out the sheet's import and two use sites; Task 17 nothing more; Task 18 the six routes. |
| Tasks 12, 13 share | — | `P/shell/games_hub_screen.dart`: Task 12 the In play row's line; Task 13 the calls on open and on resume. |

---

### Task 1: The push on the server — the helper, and the session's own moves

SQL only. The helper, the cancel, the trigger on `game_sessions` (Join, Snakes and Ladders' roll, This or That's next card, every game's end, and the cancel when a game is abandoned), and every rule that binds a push. Nothing here can be seen working on a phone.

**Files:**
- Create: File A (`M/20261201100020_game_turn_push.sql`), `ST/game_turn_push_contracts.sql`

**Interfaces:**
- Consumes: `public.scheduled_notifications` (`M/20260705162000_notification_engine_baseline.sql:1-18`) and its three `BEFORE INSERT` triggers; `public.user_is_quiet(uuid)` (`qstate:22-25`); `public.notification_settings.push_enabled`; `public.game_type_display_name(text)`; `public.relationship_cancel_pending_pushes(uuid)` (`life:97-112`); `notify_game_invite` (`snk:530-570`), unchanged.
- Produces: everything under "The push, as the server will queue it" marked (A): `game_cancel_turn_push`, `game_queue_turn_push`, the trigger function and trigger `game_push_on_session_change`, and:

```sql
CREATE INDEX IF NOT EXISTS idx_scheduled_notifications_pending_game_turn
  ON public.scheduled_notifications ((metadata->>'session_id'), user_id)
  WHERE status = 'pending' AND metadata->>'type' = 'game_turn';

CREATE FUNCTION public.game_push_on_session_change() RETURNS trigger
  LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$ … $$;
REVOKE ALL ON FUNCTION public.game_push_on_session_change() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS game_push_on_session_change ON public.game_sessions;
CREATE TRIGGER game_push_on_session_change
  AFTER UPDATE OF status, current_turn_user_id, current_round ON public.game_sessions
  FOR EACH ROW
  WHEN (OLD.status IS DISTINCT FROM NEW.status
     OR OLD.current_turn_user_id IS DISTINCT FROM NEW.current_turn_user_id
     OR OLD.current_round IS DISTINCT FROM NEW.current_round)
  EXECUTE FUNCTION public.game_push_on_session_change();
```

The header comment of File A says, in plain words: what was missing (nothing queued a push after a game's creation); that Paint Ball's `game_turn` push was lost when its function was written out again, which is why these are triggers; the row's shape; the helper's six rules in order; and that `notify_game_invite` and `game_type_display_name` are not restated. `search_path = ''` in all three functions: every name is schema-qualified (`public.`, `auth.uid()`).

- [ ] **Step 1: Build the database before File A exists, and record the before.** The build commands of Global Constraints. Then every file in `ST/*.sql` once, each as its one-file command, the pass/fail list to `WS/task-1-sql-before.txt`.
- [ ] **Step 2: Write the contract file first.** `BEGIN; … ROLLBACK;`. Two users who are a couple (a and b) with an active relationship whose chat is open, and an outsider (c). `pg_temp.act(uuid)` sets `request.jwt.claims` for a caller and `pg_temp.act(NULL)` clears it (as `ST/word_hunt_test.sql` does); `pg_temp.pending(p_session uuid)` returns the pending `game_turn` rows of a session; `pg_temp.zone_at(int)` is copied from `ST/quiet_hours_contracts.sql:27-34`. Snakes and Ladders, Word Hunt and This or That are driven through their own RPCs (read `ST/snakes_and_ladders_test.sql`, `ST/word_hunt_test.sql` and `ST/this_or_that_game_hardening.sql` for how each makes a game and several moves inside one transaction); Truth or Dare's Join and Next and 36 Questions' Join are table `UPDATE`s made as the caller, as the phone makes them (`TD/data/repositories/truth_or_dare_repository.dart:222-250`, `:288-300`). Every row is read as the table owner. Each `RAISE EXCEPTION` names the contract it protects. The blocks, numbered as Global Constraints cites them:

```sql
-- 1  A ROLL TELLS THE PARTNER. Snakes and Ladders: a creates, b joins, b rolls.
--    -> exactly one pending row for the session; user_id = a; delivery_channel 'push'; source_key IS NULL;
--       scheduled_for = now() + interval '60 seconds'; metadata: type 'game_turn', kind 'turn',
--       title 'Your move', body 'Snakes and Ladders is waiting for you.', relationship_id, session_id,
--       game_type 'snakes_and_ladders'. The body holds no display_name of either user and no digit.
-- 2  Snakes and Ladders' Join queues nothing (the joiner has the opening roll).
--    Control: block 7's Word Hunt Join does.
-- 3  THE ACTOR'S OWN PUSH GOES. After block 1, a rolls.
--    -> a's row is 'cancelled' with last_error 'game_moved'; one pending row, for b.
-- 4  NEVER TWO. b rolls, a rolls, b rolls: after each, count(pending rows of the session) = 1.
-- 5  THE END. Positions set so the next roll can reach 100 (as the existing test does); the winning roll.
--    -> one pending row, kind 'ended', for the partner; title 'Snakes and Ladders';
--       body = 'Your game has finished. Open Attune to see it.' exactly; no 'turn' row was added by that update.
-- 6  LEFT, DECLINED, LAPSED: NOTHING, AND WHAT WAS PENDING GOES.
--    A game with a pending row; snakes_decline_session -> no pending row, none added.
--    Another, its last round backdated 25 hours; expire_snakes_for_relationship -> the same.
--    An invitation declined -> no game_turn row at all.
-- 7  Word Hunt. Join -> one row, kind 'joined', for the inviter; title 'Word Hunt';
--    body 'Your partner has joined. Open Attune to play.'. Both start; a gives up; b gives up
--    -> one pending row, kind 'ended', for a (b made the write).
--    A completion with no caller (pg_temp.act(NULL); both attempts made terminal by hand;
--    word_hunt_maybe_complete) -> no row (decision 19). Control: the completion above queued one.
-- 8  This or That, tone 'spicy'. Join -> 'joined' for the inviter, title 'This or That'; neither title nor body
--    contains 'spicy' in any case. Both pick round 1 (their rows are File B's business: none is asserted here);
--    the chooser of round 2 chooses -> one pending row, kind 'turn', for the chooser's partner.
--    complete_this_or_that_session on a game played through -> 'ended' for the other.
--    UPDATE game_sessions SET remind_last_sent_at = now() -> no row, and no pending row cancelled.
-- 9  Truth or Dare. Join (UPDATE status = 'active' as b) -> 'joined' for a.
--    A pending 'turn' row for b is inserted by hand; b taps Next (UPDATE current_round = 2 as b)
--    -> b's row is cancelled; no row is added. Next on the last round (UPDATE status = 'completed' as b)
--    -> 'ended' for a.
-- 10 36 Questions. Join -> 'joined' for the inviter. complete_thirty_six_chapter as a -> 'ended' for b.
-- 11 ENDING NEVER NOTIFIES. (a) A pending row; relationship_cancel_pending_pushes(rel) -> it is 'cancelled'.
--    (b) The relationship set to a status other than 'active' as the table owner; game_queue_turn_push called
--    directly -> no row. (c) chat_archived_at set -> no row. Control: with neither, the same call queues one.
-- 12 A QUIET PERSON, AND PUSHES SWITCHED OFF. a has a quiet_states row (until > now()); b rolls
--    -> the roll answered ok and the turn passed; no row for a. The row deleted; the next roll for a queues.
--    notification_settings(a).push_enabled = false -> nothing. No settings row -> queued (the control).
-- 13 A paint_ball session whose current_turn_user_id changes -> no row.
--    game_queue_turn_push(session, a, 'score') raises.
-- 14 game_queue_turn_push(session, c, 'turn') -> no row. A NULL recipient -> no row.
--    has_function_privilege is false for anon and authenticated on all three functions.
-- 15 QUIET HOURS, THROUGH THE REAL GUARD. users.timezone of the inviter = pg_temp.zone_at(23).
--    A Word Hunt Join (no rounds, no chat_presence row: not live) -> the row's scheduled_for, in that zone,
--    is 08:00 of the next day, and metadata.quiet_deferred is true.
--    A Snakes and Ladders roll for the same person (its round row is seconds old: live) -> not deferred.
--    The deferred row is still cancelled by its recipient's own move.
-- 16 A PUSH THAT FAILS NEVER FAILS A MOVE. Inside this transaction game_queue_turn_push is replaced by a
--    function that raises; a roll -> answers ok, the turn passed, no row. (The replacement is rolled back.)
-- 17 THE INVITATION IS AS IT WAS. A game created -> exactly one row of type 'game_invite' with title
--    'A game is waiting', and no 'game_turn' row.
```

- [ ] **Step 3: Run it and watch it fail.** The one-file command — Expected: block 1 raises (no row was queued).
- [ ] **Step 4: Write File A.** Before writing, read every trigger on `game_sessions` and on `scheduled_notifications` (`grep -n -A3 "CREATE TRIGGER" supabase/migrations/*.sql | grep -B1 -A2 "ON public.game_sessions\|ON public.scheduled_notifications"`) and say in the report what fires on a session `UPDATE` and on the helper's `INSERT`; after File A it must be what fired before, plus `game_push_on_session_change`. Note `bump_this_or_that_session_version` (`tot:157-159`): it updates `game_sessions` on every round change, which is why the trigger has both a column list and a `WHEN`.
- [ ] **Step 5: Run.** Apply File A to the same database, then the contract file — Expected: exit 0. Then, each alone and each exit 0 as before: `ST/games_contracts.sql`, `ST/game_invite_contracts.sql`, `ST/game_message_contracts.sql`, `ST/session_games_contracts.sql`, `ST/snakes_and_ladders_test.sql`, `ST/word_hunt_test.sql`, `ST/this_or_that_game_hardening.sql`, `ST/truth_or_dare_answer_test.sql`, `ST/thirty_six_skip_contracts.sql`, `ST/quiet_hours_contracts.sql`. Then `scripts/concurrency/word_hunt_races.sh attune_games_p5` — Expected: as before File A (the trigger now takes a lock on queue rows inside Word Hunt's transactions). Then rebuild from nothing and run every `ST/*.sql` once — Expected: the new file passes and the list matches `WS/task-1-sql-before.txt`.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): a push when a move passes, a partner joins and a game ends: one helper, a trigger on the session, queued a minute ahead and cancelled by the recipient's own move (platform phase 5, task 1)" -- supabase/migrations/20261201100020_game_turn_push.sql supabase/tests/game_turn_push_contracts.sql`

**Review this task for:**
- A push to the actor, or two pending rows for one session after any sequence of moves.
- A row queued for a relationship that is not active, a quiet person, or with a name, a tone, a number or a time in its words.
- The trigger firing on an update that moved nothing (the version bump, `remind_last_sent_at`), or failing a move when the helper fails.
- A contract block that reads its rows as a player (row security would hide them) or iterates nothing.

---

### Task 2: The push on the server — the answer tables, and the reminder

SQL only. Three of the games write a move to a table that is not `game_sessions`: these are their triggers. And This or That's reminder is queued by the server.

**Files:**
- Create: File B (`M/20261201100030_game_turn_push_answers.sql`), `ST/game_turn_push_answers_contracts.sql`

**Interfaces:**
- Consumes: Task 1's two functions and `ST/game_turn_push_contracts.sql`'s fixture helpers (copied into the new file: a contract file stands alone). `game_session_rounds.both_answered`, `active_partner_id`, `round_number`; `this_or_that_round_answers(round_id, user_id)`; `thirty_six_question_answers(round_id, user_id)`. `public.request_this_or_that_reminder(p_session_id uuid) RETURNS jsonb`: its one definition is `tot:1060-1168`, its grants `tot:1170-1173`.
- Produces: the three triggers of "The push, as the server will queue it" marked (B), each a `SECURITY DEFINER` function with `search_path = ''`, revoked from `PUBLIC, anon, authenticated`, created with `DROP TRIGGER IF EXISTS` first:

```sql
CREATE TRIGGER game_push_on_round_complete
  AFTER UPDATE OF both_answered ON public.game_session_rounds
  FOR EACH ROW WHEN (NEW.both_answered IS TRUE AND OLD.both_answered IS DISTINCT FROM TRUE)
  EXECUTE FUNCTION public.game_push_on_round_complete();
CREATE TRIGGER game_push_on_this_or_that_pick
  AFTER INSERT ON public.this_or_that_round_answers
  FOR EACH ROW EXECUTE FUNCTION public.game_push_on_this_or_that_pick();
CREATE TRIGGER game_push_on_thirty_six_answer
  AFTER INSERT ON public.thirty_six_question_answers
  FOR EACH ROW EXECUTE FUNCTION public.game_push_on_thirty_six_answer();
```

  and `request_this_or_that_reminder`, same signature, return shape, `SECURITY DEFINER`, `search_path = public` and grants, with ONE line added after its `UPDATE public.game_sessions SET remind_last_sent_at = now() …;`:

```sql
  PERFORM public.game_queue_turn_push(p_session_id, v_recipient_id, 'reminder');
```

  Nothing else in the function changes: the read of `profiles.onesignal_player_id` stays (it answers null; the old app reads it). The `REVOKE` / `GRANT` lines of `tot:1170-1173` are repeated after it. File B's header says which file and lines the function was copied from, gives the diff's one added line, and says the rest is identical (trap 2).

- [ ] **Step 1: Write the contract file first** (the database of Task 1, with File A applied and File B not yet written).

```sql
-- 1  This or That, a game in play, round 1. a picks -> one pending row, kind 'turn', for b,
--    body 'This or That is waiting for you.'. a changes the pick (the same call again)
--    -> still one pending row, the same id (an update of a pick fires nothing).
-- 2  b picks (the round is complete). Round 2's card is chosen by user_a when 2 % 2 = 0:
--    the chooser is not the one who just picked -> one pending row, kind 'turn', for the chooser;
--    b's own row is cancelled. Then a game where the chooser IS the one who just picked
--    -> no row for anyone; that player's own pending row is cancelled. (Both orders are built: which of a and b
--    is user_a is read from the relationship, never assumed.)
-- 3  The last round's second pick -> no 'turn' row (the end is complete_this_or_that_session's, Task 1 block 8).
-- 4  THE REMINDER. A round a answered more than two hours ago, b has not.
--    request_this_or_that_reminder as a -> the reply has recipient_id = b, the key player_id, and sender_name;
--    one pending row for b: kind 'reminder', title 'Your move', body 'This or That is waiting for you.',
--    scheduled_for = now(). A second call -> raises 'A reminder was sent recently'; still one row.
--    With b in a quiet state (a fresh game): the reply is the same three keys with the same values but for the
--    session, the stamp is written, and there is no row -- nothing tells a.
--    Called when it is not available ('A reminder is not available for this round'): raises, no row, no stamp.
-- 5  Truth or Dare, round 1, active_partner_id = a. a submits ('Done.') -> both_answered; one pending row,
--    kind 'turn', for b (the reader). A round with no active_partner_id whose second answer lands -> no row.
--    A round left open by the old rule (answer_a filled, both_answered false) that a sends again
--    (submit_truth_or_dare_answer's second change) -> a row for b.
-- 6  36 Questions, a chapter in play. a's answer (an INSERT as a) -> one pending row, kind 'turn', for b.
--    a edits it (an UPDATE) -> the same row, nothing new. b answers -> b's row cancelled; one pending row, for a.
--    A chapter still 'invited': the inviter's answer -> no row (decision 18).
--    Control: the first line of this block queued one.
-- 7  A mirror session's round becoming both_answered -> no row.
-- 8  Each of the three trigger functions: with game_queue_turn_push replaced by one that raises,
--    the pick, the answer and the submit still land.
-- 9  The existing reminder checks still hold: ST/this_or_that_game_hardening.sql passes unchanged (run in Step 4).
```

- [ ] **Step 2: Run it and watch it fail.** Expected: block 1 raises.
- [ ] **Step 3: Write File B.** Before writing, read every trigger on the three tables (`grep -n -A3 "CREATE TRIGGER" supabase/migrations/*.sql | grep -B1 -A2 "ON public.game_session_rounds\|ON public.this_or_that_round_answers\|ON public.thirty_six_question_answers"`) and say in the report what fires on each write before and after. Produce the reminder's diff: `diff <(sed -n '1060,1168p' supabase/migrations/20260934100000_this_or_that_game_hardening.sql) <(sed -n '<first>,<last>p' supabase/migrations/20261201100030_game_turn_push_answers.sql)` — Expected: one added line. The output goes in the report and the header.
- [ ] **Step 4: Run.** Apply File B, then the contract file — Expected: exit 0. Then `ST/game_turn_push_contracts.sql`, `ST/this_or_that_game_hardening.sql`, `ST/truth_or_dare_answer_test.sql`, `ST/thirty_six_skip_contracts.sql`, `ST/game_message_contracts.sql`, each alone — Expected: exit 0. `ATTUNE_TEST_DB=attune_games_p5 supabase/tests/thirty_six_skip_concurrent_test.sh` — Expected: as before (the answer table now has one more trigger inside the transactions it races). Then rebuild from nothing and every `ST/*.sql` once against Task 1's list.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): a push when an answer passes the move in This or That, Truth or Dare and 36 Questions; This or That's reminder is queued by the server (platform phase 5, task 2)" -- supabase/migrations/20261201100030_game_turn_push_answers.sql supabase/tests/game_turn_push_answers_contracts.sql`

**Review this task for:**
- The reminder restated with anything but the one line changed (run the diff yourself).
- A push to the player who made the write; a push for a changed pick or an edited answer.
- The chooser rule read from an assumption about who is `user_a`.
- A quiet partner's reminder that answers differently from a sent one.

---

### Task 3: The rules on the server — Snakes and Ladders ends only the game it was asked about; Word Hunt can be left before Start; neither can be made without its board or puzzle

SQL only. One new function and two restated ones. No wrapped function is touched (trap 1).

**Files:**
- Create: File C (`M/20261201100040_snakes_word_hunt_rules.sql`), `ST/snakes_word_hunt_rules_contracts.sql`, `ST/snakes_end_concurrent_test.sh` (mode 755)
- Modify: nothing existing. (`ST/word_hunt_test.sql` and `ST/game_invite_contracts.sql` are run, unedited: each must pass as it is.)

**Interfaces:**
- Consumes: `public.snakes_decline_session(uuid)` (`snk0:253-292`, grants `snk0:596`, `:606`) — read, NOT restated; `public.snakes_error(text)` (`snk0:12-32`) — not restated: an unknown code answers its fallback sentence, which no app shows. `public.word_hunt_decline_session(p_session_id uuid) RETURNS jsonb`: its last definition is `wh1:30-89`, grants `wh1:281-282`. `public.game_invite_create(p_relationship_id uuid, p_game_type text, p_idempotency_key text, p_tone text DEFAULT 'connecting') RETURNS jsonb`: its last definition is `inv:80-212`, grants `inv:214-217`. `public.snakes_create_session(uuid, text)` (`snk:133-230`) and `public.word_hunt_create_session(uuid, text)` (`wh0:238-382`): each answers `{session_id, existing}` or an error, the reply shape `game_invite_create` has (`inv:141`).
- Produces:

```sql
-- NEW. The old function stays, unchanged, for the old app (trap 3).
CREATE FUNCTION public.snakes_end_session(p_session_id uuid, p_expected_status text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_user uuid := auth.uid();
  v_session public.game_sessions%ROWTYPE;
  v_rel public.relationships%ROWTYPE;
BEGIN
  IF v_user IS NULL THEN RETURN public.snakes_error('UNAUTHORIZED'); END IF;
  IF p_expected_status IS NULL OR p_expected_status NOT IN ('invited', 'active') THEN
    RETURN public.snakes_error('INVALID_INPUT');
  END IF;
  SELECT * INTO v_session FROM public.game_sessions
   WHERE id = p_session_id AND game_type = 'snakes_and_ladders' FOR UPDATE;
  IF NOT FOUND THEN RETURN public.snakes_error('NOT_FOUND'); END IF;
  SELECT * INTO v_rel FROM public.relationships WHERE id = v_session.relationship_id;
  IF NOT FOUND OR (v_rel.user_a <> v_user AND v_rel.user_b <> v_user) THEN
    RETURN public.snakes_error('FORBIDDEN');
  END IF;
  IF v_session.status = 'abandoned' THEN
    RETURN jsonb_build_object('ok', true, 'existing', true);
  END IF;
  IF v_session.status <> p_expected_status THEN
    RETURN public.snakes_error('STATE_CHANGED');
  END IF;
  UPDATE public.game_sessions
     SET status = 'abandoned', abandoned_at = now(),
         abandon_reason = 'user_initiated', current_turn_user_id = NULL
   WHERE id = p_session_id;
  RETURN jsonb_build_object('ok', true, 'existing', false);
END; $$;
REVOKE ALL ON FUNCTION public.snakes_end_session(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.snakes_end_session(uuid, text) TO authenticated;

-- RESTATED from wh1:30-89, one condition changed. In place of
--   IF v_session.status <> 'invited' THEN          (wh1:70)
IF v_session.status <> 'invited'
   AND (v_session.status <> 'active'
        OR EXISTS (SELECT 1 FROM public.word_hunt_attempts a WHERE a.session_id = p_session_id)) THEN
  RETURN public.word_hunt_error('GAME_IN_PROGRESS');
END IF;

-- RESTATED from inv:80-212, one block added, directly after the INVALID_INPUT block (inv:105-115)
-- and before the relationship check:
IF p_game_type = 'snakes_and_ladders' THEN
  RETURN public.snakes_create_session(p_relationship_id, p_idempotency_key);
END IF;
IF p_game_type = 'word_hunt' THEN
  RETURN public.word_hunt_create_session(p_relationship_id, p_idempotency_key);
END IF;
```

  Why the Word Hunt change is safe, for File C's header: `word_hunt_start` takes the session's row lock before it writes an attempt (`whp:198-250`) and the decline takes the same lock, so "active with no attempt row" is decided under the lock; once either partner has an attempt row — in progress or over — the decline is refused as before (the griefing case of `wh1:9-27`). An abandoned hunt shows its placement to both: here nobody had looked. Why the generic invite delegates rather than copies: each game's own create holds its membership check, its locks, its sweep, its limiter and its board or puzzle; `game_invite_type_allowed` is not touched, so `TG/game_invite_allowlist_test.dart` stands. The `REVOKE` / `GRANT` lines of `wh1:281-282` and `inv:214-217` are repeated after each restated function. The header gives each restated function's source file and lines and its diff (trap 2).

**Old app, new server; new app, old server** (the report repeats this table with what the contract file showed):

| | Old app, new server | New app, old server |
|---|---|---|
| `snakes_end_session` | Not called; `snakes_decline_session` answers as before | The call is missing: Task 10's app sends the old decline after its read, as today |
| `word_hunt_decline_session` | The old app sends it only for an invitation: unchanged | End hunt on Start is refused `GAME_IN_PROGRESS`: Task 11 says "This hunt could not be ended. It may already have begun." |
| `game_invite_create` | Nothing in the app calls it for these two games (the composer is unreachable) | The same |

- [ ] **Step 1: Write the contract file first** (the database with Files A and B applied).

```sql
-- SNAKES AND LADDERS: snakes_end_session
-- 1  The matrix. For each expected status (invited, active) against each real one:
--      real invited,   expected invited -> ok, existing false; status 'abandoned', abandon_reason 'user_initiated'
--      real active,    expected invited -> code 'STATE_CHANGED'; still active, its turn unchanged
--      real completed, expected invited -> 'STATE_CHANGED'; still completed, its winner unchanged
--      real abandoned, expected invited -> ok, existing true
--      real invited,   expected active  -> 'STATE_CHANGED'; still invited
--      real active,    expected active  -> ok, existing false; abandoned, 'user_initiated'
--      real completed, expected active  -> 'STATE_CHANGED'; still completed, its winner unchanged
--      real abandoned, expected active  -> ok, existing true
--    The eight cases are a table the block loops over; the table is asserted to have eight rows.
-- 2  p_expected_status NULL, 'completed', 'x' -> 'INVALID_INPUT'; nothing changed.
-- 3  No user -> 'UNAUTHORIZED'. The outsider -> 'FORBIDDEN'. An unknown id, and a word_hunt session's id
--    -> 'NOT_FOUND'. Nothing changed in any.
-- 4  has_function_privilege: anon false, authenticated true.
-- 5  THE OLD FUNCTION IS AS IT WAS: snakes_decline_session on an active game -> ok, abandoned,
--    abandon_reason IS NULL (it never wrote one).
-- 6  After a roll (a pending push, Task 1), snakes_end_session(.., 'active') -> no pending game_turn row.
-- WORD HUNT: word_hunt_decline_session
-- 7  An accepted hunt, nobody has started: the inviter declines -> ok; abandoned, 'user_initiated'.
--    A second hunt: the invitee declines -> the same.
-- 8  The caller has started and the partner has not -> 'GAME_IN_PROGRESS'; still active; the attempt
--    still in_progress. An attempt already over (the caller gave up) -> 'GAME_IN_PROGRESS'.
--    (The partner started, the caller did not: ST/word_hunt_test.sql:1380-1425, unedited.)
-- 9  An invitation -> ok, as before. A completed and an abandoned hunt -> ok, existing true.
-- THE GENERIC INVITE: game_invite_create
-- 10 'snakes_and_ladders' -> session_id, existing false; the session's board_version is a version of
--    snakes_boards; after Join a roll answers ok (never 'NOT_FOUND').
-- 11 'word_hunt' -> a row of word_hunt_puzzles for the session.
-- 12 The same key again -> existing true, the same session. The same key with another game type -> an error.
-- 13 game_invite_type_allowed is true for both, as before.
```

- [ ] **Step 2: Run it and watch it fail.** Expected: block 1 raises (the function does not exist).
- [ ] **Step 3: Write File C,** producing each restated function's diff against its source lines as in Task 2 — Expected: the Word Hunt diff shows one condition replaced; the invite diff shows one block added.
- [ ] **Step 4: Write the race script,** in the shape of `ST/thirty_six_skip_concurrent_test.sh` (fixture rows committed and deleted again on exit; each case waits for the other connection to be in the state it needs by polling `pg_stat_activity` on `application_name`, never a fixed sleep). `SNAKES_END_FN` names the function under test (default `public.snakes_end_session`), so a mutation check can point it at the old one.

```
# Case A: the partner's Join is in flight (uncommitted, holding the session row) when
#         snakes_end_session(.., 'invited') runs -> it waits on the row, then answers STATE_CHANGED;
#         the game is active.
# Case B: the end holds the row when the Join starts -> the Join waits, then is refused;
#         the game is abandoned.
# Case C: a winning roll's own session update (status 'completed', winner_user_id, made by hand under
#         SELECT … FOR UPDATE, as snakes_roll_die makes it) is in flight when
#         snakes_end_session(.., 'active') runs -> it waits, then answers STATE_CHANGED; the game is
#         completed with its winner.
# Mutation: with the old snakes_decline_session in case C, the finished game ends up abandoned
#         (the script fails): the report says it was seen.
```

- [ ] **Step 5: Run.** Apply File C; the contract file — Expected: exit 0. `ST/word_hunt_test.sql`, `ST/game_invite_contracts.sql`, `ST/snakes_and_ladders_test.sql`, `ST/games_contracts.sql`, `ST/game_turn_push_contracts.sql`, each alone and unedited — Expected: exit 0 (in `game_invite_contracts.sql` the fourth invite of the hour, `rl-4`, is now made by Word Hunt's own create: it must still be accepted, and the sixth still refused). `ATTUNE_TEST_DB=attune_games_p5 supabase/tests/snakes_end_concurrent_test.sh` — Expected: three cases pass. `scripts/concurrency/word_hunt_races.sh attune_games_p5` — Expected: as before. Then rebuild from nothing and every `ST/*.sql` once against Task 1's list.
- [ ] **Step 6: Commit.** `git commit -m "fix(games): Snakes and Ladders ends only the game it was asked about; a Word Hunt nobody has started can be left; a generic invitation has its board or its puzzle (platform phase 5, task 3)" -- supabase/migrations/20261201100040_snakes_word_hunt_rules.sql supabase/tests/snakes_word_hunt_rules_contracts.sql supabase/tests/snakes_end_concurrent_test.sh`

**Review this task for:**
- A restated function that lost a line of its last definition (run both diffs yourself).
- A second overload of an existing name; `snakes_decline_session` or `snakes_error` changed.
- A Word Hunt decline that goes through once either partner has an attempt row, in progress or over.
- A race case that passes on timing (a sleep) instead of on the lock.

---

### Task 4: 36 Questions' two functions check who is calling

SQL only (owner, 2026-11-29; decision 39). Two functions every signed-in user may execute answer only one of the chapter's couple. The app does not change.

**Files:**
- Create: File D (`M/20261201100050_thirty_six_caller_checks.sql`), `ST/thirty_six_caller_contracts.sql`

**Interfaces:**
- Consumes: `public.mark_thirty_six_round_complete(p_round_id uuid) RETURNS boolean`, its one definition `tsq:374-427`; `public.complete_thirty_six_chapter(p_session_id uuid) RETURNS TABLE(journey_id uuid, chapter int, journey_completed boolean)`, its one definition `tsq:546-618`. Their grants: `lock:22-23` (revoked from `PUBLIC, anon`) and `lock:27-28` (`EXECUTE` to `authenticated`). **Neither is wrapped:** the nine wrapped functions are listed at `reads:338-342` and these are not among them; confirm on the built database (`select proname from pg_proc where proname like '%thirty_six%ungated';` — Expected: `get_thirty_six_seen_map__ungated` alone). Their callers are the app alone (`Q/data/repositories/thirty_six_question_repository.dart:252`, `:306`; `Q/presentation/providers/thirty_six_round_mark.dart:19`), always as a member: no job, no edge function and no other SQL function calls either (`grep -rn "mark_thirty_six_round_complete\|complete_thirty_six_chapter" supabase lib`). The pattern is the member check `M/20261201100010_thirty_six_skip_keeps_partner_answer.sql` gave the skip.
- Produces: the same two functions — same signatures, return shapes, `SECURITY DEFINER`, `search_path`, refusals and side effects — each with two changes, and nothing else:

```sql
-- Both: the caller.
v_user uuid := auth.uid();

-- mark_thirty_six_round_complete: the round is found only for one of its couple.
-- Its first SELECT (tsq:388-392) ends
WHERE r.id = p_round_id
  AND EXISTS (SELECT 1 FROM public.relationships rel
               WHERE rel.id = s.relationship_id
                 AND (rel.user_a = v_user OR rel.user_b = v_user));

-- complete_thirty_six_chapter: the chapter is found only for one of its couple.
-- Its first SELECT (tsq:560-565) ends
WHERE s.id = p_session_id
  AND s.game_type = '36_questions'
  AND EXISTS (SELECT 1 FROM public.relationships rel
               WHERE rel.id = s.relationship_id
                 AND (rel.user_a = v_user OR rel.user_b = v_user))
FOR UPDATE;        -- still locks the session row alone
```

  An outsider, a member of another couple and a call with no user get the refusal a missing row gets (`'Round not found'`, `'36 Questions chapter not found'`), so the answer says nothing about whether the round or the chapter exists. The `REVOKE` / `GRANT` lines of `lock:22-23` and `:27-28` are repeated after the functions. File D's header says what was wrong, names each function's source file and lines, gives each diff (two changed places each) and says the rest is identical (trap 2). No overload (trap 3): the argument lists are unchanged.

**Old app, new server:** the old app calls both as a member of the chapter's couple; each answers as before. **New app, old server:** the app is unchanged; as today.

- [ ] **Step 1: Write the contract file first** (the database with Files A, B and C applied). `BEGIN; … ROLLBACK;`, in the shape of `ST/thirty_six_skip_contracts.sql`: a couple (a, b) with a journey and a Chapter 1 session whose twelve rounds are on real Chapter 1 questions; an outsider (c); a second couple (d, e). Rows are read as the table owner.

```sql
-- 1  THE ONE THAT MATTERS. Round 1 has an answer from a and from b. The outsider c marks it.
--    -> raises 'Round not found'; the round's both_answered is still not true.
-- 2  d, a member of another couple, marks it -> the same.
-- 3  No user at all (the claim cleared) -> the same.
-- 4  A MEMBER STILL SUCCEEDS. a marks it -> true; both_answered is true; reveal_triggered_at is set.
--    b marks it again -> true, nothing else changed.
-- 5  A round only a has answered: a marks it -> false, as before; both_answered still not true.
-- 6  An unknown round id, as a -> 'Round not found', as before.
-- 7  COMPLETION. All twelve rounds marked. c completes the chapter -> raises '36 Questions chapter not found';
--    the session is still 'active'; the journey's chapter_1_completed_at IS NULL.
--    d -> the same. No user -> the same.
-- 8  A MEMBER STILL COMPLETES. b completes it -> one row (the journey, chapter 1, journey_completed false);
--    the session is 'completed'; chapter_1_completed_at is set; thirty_six_questions_seen has the twelve questions.
--    And what the completion did on the side still happens: one pending game_turn row, kind 'ended', for a (Task 1).
-- 9  A chapter with eleven rounds marked, as a -> raises 'Chapter is not complete', as before.
-- 10 has_function_privilege: anon false and authenticated true, for both functions.
```

- [ ] **Step 2: Run it and watch it fail.** Expected: block 1 raises — the outsider marked the round.
- [ ] **Step 3: Write File D.** Before writing, read every trigger on `game_session_rounds`, `game_sessions` and `thirty_six_question_journeys` and say in the report what fires on the mark's `UPDATE` and on the completion's; it must be what fired before. Produce each diff: `diff <(sed -n '374,427p' supabase/migrations/20260625120000_thirty_six_questions_journey.sql) <(sed -n '<first>,<last>p' supabase/migrations/20261201100050_thirty_six_caller_checks.sql)` and the same for `546,618` — Expected: one declaration added and one `WHERE` widened, in each.
- [ ] **Step 4: Run.** Apply File D, then the contract file — Expected: exit 0. Then, each alone and unedited: `ST/chapter_canary_contracts.sql` (it calls the mark at `:223`), `ST/thirty_six_skip_contracts.sql`, `ST/game_turn_push_contracts.sql` (its block 10 completes a chapter as a member), `ST/game_turn_push_answers_contracts.sql`, `ST/game_message_contracts.sql` — Expected: exit 0. `ATTUNE_TEST_DB=attune_games_p5 supabase/tests/thirty_six_skip_concurrent_test.sh` — Expected: as before. Then rebuild from nothing and every `ST/*.sql` once against Task 1's list. Then `flutter test test/features/games/thirty_six_questions > WS/task-4-thirty-six.log 2>&1` — Expected: all pass (no Dart file changed; the suite is run because its fakes stand for these two calls, and the report says each fake calls them as a member, as the app does).
- [ ] **Step 5: Commit.** `git commit -m "fix(games): 36 Questions' round mark and chapter completion answer only one of the chapter's couple (platform phase 5, task 4)" -- supabase/migrations/20261201100050_thirty_six_caller_checks.sql supabase/tests/thirty_six_caller_contracts.sql`

**Review this task for:**
- A restated function that lost a line of its definition, or a side effect (run both diffs yourself; block 8).
- A refusal that tells an outsider the round or the chapter exists (a different message, a different error class).
- A member refused: either partner, on either function.
- Grants wider or narrower than `lock:22-28` leaves them.

---

### Task 5: Whose move, on the server

SQL only (owner, 2026-11-29; decision 40). **The riskiest SQL change of the phase:** it restates the read every session game's card asks, and that read is wrapped. What it must answer, before and after, is the first table of "Whose move, as the server will say it".

**Files:**
- Create: File E (`M/20261201100060_whose_move_between_moves.sql`), `ST/whose_move_contracts.sql`

**Interfaces:**
- Consumes: the real body `public.session_game_round_state__ungated(p_session_id uuid) RETURNS TABLE (viewer_answered boolean, partner_answered boolean)`. Its last definition was written under the name `session_game_round_state` at `state:41-130` (`LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public`); `reads:326-412` renamed it to `…__ungated`, revoked it from `PUBLIC, anon, authenticated`, and created the wrapper `public.session_game_round_state(uuid)` that clients call. `public.word_hunt_attempts(session_id, user_id, status)`; `public.this_or_that_round_answers(round_id, user_id)`; `game_sessions.game_type`, `status`, `current_round`, `total_rounds`, `initiator_id`.
- Produces: `CREATE OR REPLACE FUNCTION public.session_game_round_state__ungated(p_session_id uuid)` — that name, that argument name (the wrapper passes it by position and `CREATE OR REPLACE` cannot rename it), that return type and those attributes — with the body of `state:41-130` and four additions, followed by:

```sql
REVOKE ALL ON FUNCTION public.session_game_round_state__ungated(uuid) FROM PUBLIC, anon, authenticated;
-- No GRANT. The GRANT at state:134-135 belonged to the name clients call, which is the wrapper's now.
```

```sql
-- 0. Declared, and read by the function's first SELECT (state:60-66), which gains these columns:
--    gs.game_type, gs.status, GREATEST(COALESCE(gs.current_round, 1), 1), gs.total_rounds,
--    gs.initiator_id, r.user_a, r.user_b
v_type text;  v_status text;  v_round int;  v_total int;  v_initiator uuid;
v_user_a uuid;  v_user_b uuid;  v_waited uuid;  v_round_active uuid;  v_round_done boolean;

-- 1. TRUTH OR DARE BETWEEN MOVES. Directly after the open-turn block (state:72-91), which is unchanged.
IF v_type = 'truth_or_dare' AND v_status = 'active' THEN
  SELECT gsr.active_partner_id, gsr.both_answered INTO v_round_active, v_round_done
    FROM public.game_session_rounds gsr
   WHERE gsr.session_id = p_session_id AND gsr.round_number = v_round;
  IF NOT FOUND THEN
    -- This round's card has not been turned: it is its turn player's, the inviter's on odd rounds.
    v_waited := CASE WHEN v_round % 2 = 1 THEN v_initiator
                     WHEN v_initiator = v_user_a THEN v_user_b
                     ELSE v_user_a END;
  ELSIF v_round_done IS TRUE AND v_round_active IS NOT NULL THEN
    -- Answered: the other partner reads it and taps Next.
    v_waited := CASE WHEN v_round_active = v_user_a THEN v_user_b ELSE v_user_a END;
  END IF;
  IF v_waited IS NOT NULL THEN
    RETURN QUERY SELECT (v_waited <> v_user_id), (v_waited = v_user_id);
    RETURN;
  END IF;
END IF;

-- 2. WORD HUNT. It has no rounds. The partner's side is never said (decision 44).
IF v_type = 'word_hunt' AND v_status = 'active' THEN
  RETURN QUERY SELECT EXISTS (
    SELECT 1 FROM public.word_hunt_attempts a
     WHERE a.session_id = p_session_id AND a.user_id = v_user_id AND a.status <> 'in_progress'), false;
  RETURN;
END IF;

-- 3. THIS OR THAT AFTER A REVEAL: whoever chooses the next card is waited on.
IF v_type = 'this_or_that' AND v_status = 'active' AND v_round < COALESCE(v_total, 0)
   AND EXISTS (SELECT 1 FROM public.game_session_rounds gsr
                WHERE gsr.session_id = p_session_id AND gsr.round_number = v_round
                  AND gsr.both_answered IS TRUE) THEN
  v_waited := CASE WHEN (v_round + 1) % 2 = 0 THEN v_user_a ELSE v_user_b END;
  RETURN QUERY SELECT (v_waited <> v_user_id), (v_waited = v_user_id);
  RETURN;
END IF;

-- 4. In the last query (state:96-128), each side's "has done their part" gains a fourth shape, beside the
--    Mirror truth and the 36 Questions answer -- for the viewer, and with v_partner for the partner:
OR EXISTS (SELECT 1 FROM public.this_or_that_round_answers pa
            WHERE pa.round_id = gsr.id AND pa.user_id = v_user_id)
```

  That a partner has picked is already told to the other by This or That's own read (`has_answer_a` / `has_answer_b`, `tot:226-237`); which side they picked is not, and is not here. File E's header says what was wrong in each of the four places, names `state:41-130` as the source, gives the diff (the declarations, the widened first `SELECT`, three blocks and two `OR EXISTS` clauses added; nothing removed) and says, as its first line after the title: **this file replaces `session_game_round_state__ungated` and must never name `public.session_game_round_state(uuid)` in a `CREATE` or a `GRANT`.**

**Old app, new server:** the old app reads the same two flags by its old rule (waiting only on `(true, false)`, otherwise "Your turn"): it becomes right in the four places, and nothing else moves; its card still says "Round 1 of 1" for Word Hunt. **New app, old server:** silent, as the last table of "Whose move, as the server will say it" gives it (Task 12).

**The contract file.** `BEGIN; … ROLLBACK;`, every call made through the PUBLIC name `public.session_game_round_state(…)` as a member (that is what a client can call), every block named by a `-- BLOCK <id>` comment line (Task 12's fixture table carries the same ids). In every block the two partners' rows are read and compared: where one is waited on, the other reads the opposite row. **The blocks for what must NOT change come first, so that before File E the file fails exactly at the first block for what must change.**

```sql
-- WHAT MUST NOT CHANGE -- each passes before File E and after it
-- BLOCK wrapper_intact            pg_get_functiondef('public.session_game_round_state(uuid)'::regprocedure) contains
--                                 'chapter_rpc_open' and 'session_game_round_state__ungated';
--                                 has_function_privilege: authenticated true on the wrapper and FALSE on __ungated;
--                                 anon false on both
-- BLOCK thirty_six_nobody         a chapter in play, nobody has answered the open round -> (false, false) to both
-- BLOCK thirty_six_one_answered   a has answered -> a (true, false), b (false, true); with a's answer removed
--                                 (is_removed) -> (false, false) to both
-- BLOCK mirror_subject            as ST/game_message_contracts.sql asserts it today (copy its fixture)
-- BLOCK slots_one_answered        a sliding_scale round, answer_a_submitted_at set -> the a-side (true, false),
--                                 the b-side (false, true)
-- BLOCK tod_open_turn             a card turned by a, not answered -> a (false, true), b (true, false)
-- BLOCK snakes_as_before          a Snakes and Ladders game with one roll -> (false, false) to both
-- BLOCK not_active_as_before      an 'invited' Truth or Dare, Word Hunt and This or That session, and a 'completed'
--                                 one of each -> no row
-- BLOCK outsider_no_row           the outsider, and no user at all -> no row, for a session of every block above
-- WHAT MUST CHANGE -- each fails before File E
-- BLOCK tod_card_not_turned_first   just joined, no round, current_round 1 -> the inviter (false, true),
--                                   the other (true, false)
-- BLOCK tod_answered                round 1 turned and answered by the inviter, current_round still 1
--                                   -> the other (false, true), the inviter (true, false)
-- BLOCK tod_card_not_turned_next    Next tapped: current_round 2, no round 2 -> the member who is NOT the inviter
--                                   (false, true), the inviter (true, false); built with the inviter as user_a
--                                   and again as user_b
-- BLOCK tod_last_answered           the last round answered, Next not tapped -> the reader (false, true)
-- BLOCK word_hunt_nobody_finished   accepted; then both started -> (false, false) to both, each time
-- BLOCK word_hunt_one_finished      a gave up -> a (true, false); b's row is (false, false), THE SAME ROW b read
--                                   before a finished (nothing tells b)
-- BLOCK this_or_that_one_picked     a picked in round 1 -> a (true, false), b (false, true)
-- BLOCK this_or_that_revealed       both picked, round 1 of 10 revealed -> the chooser of round 2 (user_a: 2 is even)
--                                   (false, true), the other (true, false); and round 2 revealed -> user_b
-- BLOCK this_or_that_round_begun    the next card chosen, nobody has picked -> (false, false) to both
-- BLOCK this_or_that_last_revealed  the last round revealed -> no row for either
-- BLOCK closed_chapter_silent       the relationship's chat closed to its former members (as
--                                   ST/chapter_canary_contracts.sql closes one): for the sessions of
--                                   tod_answered, word_hunt_one_finished and this_or_that_revealed the public
--                                   function answers NO row. Control: before the chapter closed, each answered one.
```

- [ ] **Step 1: Record the wrapper and the body as they are.** On the database with Files A to D applied: `psql -At -d attune_games_p5 -c "select pg_get_functiondef('public.session_game_round_state(uuid)'::regprocedure)" > WS/task-5-wrapper-before.sql` and the same for `'public.session_game_round_state__ungated(uuid)'` into `WS/task-5-ungated-before.sql`. The second file's body must be `state:41-130`'s (compare them; say so in the report): it is the definition File E is copied from.
- [ ] **Step 2: Write the contract file and run it before File E.** Expected: every `WHAT MUST NOT CHANGE` block passes and the file stops at `tod_card_not_turned_first`. If a block of the first group fails before File E, the block is wrong about today, not the function: correct the block to what the function answers today, and say so in the report. If `this_or_that_one_picked` would pass before File E (comment the earlier failing blocks out once to see), addition 4 is not needed: leave it out of File E and say so.
- [ ] **Step 3: Write File E.** `diff <(sed -n '41,130p' supabase/migrations/20260932210000_thirty_six_card_moves.sql) <(sed -n '<first>,<last>p' supabase/migrations/20261201100060_whose_move_between_moves.sql)` — Expected: the function's name line, and additions only. `grep -n "session_game_round_state" supabase/migrations/20261201100060_whose_move_between_moves.sql | grep -v "__ungated" | grep -iv "^[0-9]*:--"` — Expected: no output (the wrapper's name appears in comments only).
- [ ] **Step 4: Run.** Apply File E; the contract file — Expected: exit 0. The wrapper again into `WS/task-5-wrapper-after.sql`; `diff WS/task-5-wrapper-before.sql WS/task-5-wrapper-after.sql` — Expected: no output. Then, each alone and **unedited** — these are the contract files of the games this change does not mean to touch, and of the wrapper:
  - `ST/chapter_canary_contracts.sql` (a closed chapter answers a former member exactly what it answers an outsider, for all nine wrapped reads, `:185-200`);
  - `ST/game_message_contracts.sql` (the card's move and label for the session games, Mirror at `:240-275`, 36 Questions at `:285-330`, Truth or Dare's open turn at `:500-545`);
  - `ST/session_games_contracts.sql`, `ST/games_contracts.sql`;
  - `ST/this_or_that_game_hardening.sql`, `ST/truth_or_dare_answer_test.sql`, `ST/thirty_six_skip_contracts.sql`, `ST/thirty_six_caller_contracts.sql`, `ST/word_hunt_test.sql`, `ST/snakes_and_ladders_test.sql`;
  - `ST/game_turn_push_contracts.sql`, `ST/game_turn_push_answers_contracts.sql`.

  Expected: each exit 0. Then rebuild from nothing and every `ST/*.sql` once against Task 1's list.
- [ ] **Step 5: The games' own suites, one at a time** (no Dart file changed; they are run because 36 Questions reads this function itself, through `thirtySixPartnerAnsweredProvider`, and each game's tests carry rows that stand for it):
  - `flutter test test/features/games/thirty_six_questions` — Expected: all pass. The report sets `TG/thirty_six_questions/thirty_six_calls_test.dart:256-294` ("what session_game_round_state says of the partner, row by row") and the fake at `TG/thirty_six_questions/support/thirty_six_fakes.dart:144` beside blocks `thirty_six_nobody` and `thirty_six_one_answered`, row by row: 36 Questions' rows are the unchanged ones.
  - `flutter test test/features/games/truth_or_dare`, `…/this_or_that`, `…/word_hunt`, `…/snakes_and_ladders`, `…/platform` — Expected: all pass.
  - `flutter test test/features/chat/game_card_viewer_test.dart test/features/chat/game_move_motion_test.dart` — Expected: all pass.
- [ ] **Step 6: Commit.** `git commit -m "fix(games): the server names who is waited on between Truth or Dare rounds, after a This or That pick or reveal, and for a Word Hunt player who has finished (platform phase 5, task 5)" -- supabase/migrations/20261201100060_whose_move_between_moves.sql supabase/tests/whose_move_contracts.sql`

**Review this task for:**
- **Trap 1: the wrapper overwritten, or the ungated body granted to a client.** Read File E for any `CREATE` or `GRANT` on `public.session_game_round_state(uuid)`; run the wrapper diff of Step 4 and `closed_chapter_silent` yourself.
- An answer that changed for a game this task does not mean to change: 36 Questions above all (it reads the function in play), Mirror, a turned Truth or Dare card.
- Two partners reading the same decisive row (both told to act, or both told to wait).
- Word Hunt's answer telling a player that the partner has finished.
- A block of the first group weakened to make it pass after File E.

---

### Task 6: One way out

The platform gets the two functions every back control calls. Nothing looks different; with nothing behind a game, its buttons work.

**Files:**
- Create: `P/shell/game_back.dart`
- Modify: the 25 call sites in the table below (`P/shell/game_how_to_play_sheet.dart:86` and `P/shell/game_settings_sheet.dart:122` are NOT changed: each closes its own sheet)
- Test: `TP/game_back_test.dart`; one test added to each of `TG/snakes_and_ladders/snakes_router_test.dart`, `TG/word_hunt/word_hunt_router_test.dart`, `TG/thirty_six_questions/thirty_six_router_test.dart`, `TG/truth_or_dare/truth_or_dare_router_flow_test.dart`, `TG/this_or_that/this_or_that_shell_test.dart`

**Interfaces:**
- Consumes: `closeRoutesAbove` (`P/shell/game_route_resume.dart`); `leaveGameByItsRoute` (`P/shell/game_leave.dart:99-116`), the model for deciding from the route; GoRouter's `maybeOf`, `go`, `pushReplacementNamed`, `routerDelegate.currentConfiguration`.
- Produces:

```dart
// P/shell/game_back.dart
/// Where a game opened with nothing behind it leads. Equal to RouteNames.home;
/// Games does not import the router (a test holds the two together).
const String gamesHomeLocation = '/home';

/// The header's arrow, and every "leave this screen" that is not Back to games.
/// Closes what is open over [context]'s route, then pops that route. When it is
/// the first route, the app's home takes its place instead. Decided from the
/// route, with nothing awaited: a sheet closing is never taken for "went back".
/// With no GoRouter above (a plain test host) and nothing to pop: nothing.
void leaveGameScreen(BuildContext context);

/// "Back to games": the hub. Closes what is open over [context]'s route; when
/// the hub is the page directly under it, pops to it; otherwise the hub takes
/// this route's place, so Back from there leads to where the game was opened
/// from. With no GoRouter above: as [leaveGameScreen].
void backToGames(BuildContext context);

/// Whether the page directly under the router's top page is the hub.
@visibleForTesting
bool gamesHubIsUnder(GoRouter router);
```

`gamesHubIsUnder`: `router.routerDelegate.currentConfiguration.matches`, at least two long, whose second-to-last entry's `route` is a `GoRoute` named `'gamesHub'`. Neither function awaits anything or returns a future. Neither is called from a sheet's own Close button.

**The rule for a call site:** a control whose label is `GameStrings.backToGames` (or the literal "Back to games"), and the `onBackToGames` / `onTryAnotherGame` of a completion screen, calls `backToGames`; everything else calls `leaveGameScreen`. Where one handler serves both today, it becomes two.

| File and line today | Serves | Becomes |
|---|---|---|
| `P/shell/game_scaffold.dart:63` (the default when `onBack` is null) | the header | `leaveGameScreen(context)` |
| `P/shell/game_landing_screen.dart:71` (the default) | the header | `leaveGameScreen(context)` |
| `P/shell/games_hub_screen.dart:127` | the header | `leaveGameScreen(context)` |
| `S/presentation/screens/snakes_game_screen.dart:306` (`_back`) | the header, and the router's own status screens' Back to games (`:89`) | `_back` → `leaveGameScreen`; a new `_toGames` → `backToGames`, handed to the status screens |
| `S/presentation/screens/snakes_result_screen.dart:143` | Back to games | `backToGames` |
| `W/presentation/screens/word_hunt_game_screen.dart:315` (`_back`) | the header, and the status screens' Back to games (`:85`) | as Snakes and Ladders |
| `W/presentation/screens/word_hunt_result_screen.dart:145`, `word_hunt_start_screen.dart:172`, `word_hunt_wait_screen.dart:98` | Back to games | `backToGames` |
| `Q/presentation/screens/thirty_six_session_router_screen.dart:241` (`_back`) | the header, and the status screens' Back to games (`:62`, `:79`) | as Snakes and Ladders |
| `Q/…/thirty_six_chapter_completion_screen.dart:340`, `thirty_six_journey_completion_screen.dart:104`, `thirty_six_chapter_history_screen.dart:194`, `thirty_six_journey_overview_screen.dart:269` | Back to games | `backToGames` |
| `Q/…/thirty_six_chapter_invitation_screen.dart:196` | Not now | `leaveGameScreen` |
| `Q/…/thirty_six_waiting_screen.dart:265` | Leave, in a dialog (the dialog is popped on the line before, which stays) | `leaveGameScreen(<the screen's own context>)` in place of `navigator.maybePop()` |
| `TD/presentation/screens/truth_or_dare_session_router_screen.dart:186-192` | after Cancel invitation: `maybePop`, and a re-read when nothing was popped | `leaveGameByItsRoute(context, reread: () { markTruthOrDareWriteLanded(container, session.id); container.invalidate(sessionRead); })` — the same re-read, decided from the route |
| `TD/…/truth_or_dare_session_router_screen.dart:259` | Back to games | `backToGames` |
| `TD/…/truth_or_dare_session_router_screen.dart:603` (`onTryAnotherGame`) | Back to games | `backToGames` |
| `TT/presentation/screens/this_or_that_session_router_screen.dart:95`, `:194` | Back to games | `backToGames` |
| `TT/…/this_or_that_session_router_screen.dart:143` | after Cancel | `leaveGameScreen` |
| `TT/…/this_or_that_session_router_screen.dart:611` (`onTryAnotherGame`) | Back to games | `backToGames` |
| `TT/presentation/screens/waiting_screen.dart:104`, `:387` | leaving the wait | `leaveGameScreen` |

That is 25 sites; the report gives `grep -rn "maybePop()" lib/features/games` before (31 lines) and after (the two sheet buttons, the doc comment at `P/shell/game_leave.dart:96`, and whatever belongs to Paint Ball, the session games and the prototypes, which are not this plan's).

- [ ] **Step 1: Write the failing tests.**

```dart
// TP/game_back_test.dart -- on gameRouterHost, whose '/' is the page under and whose gamesHub is a stand-in
test('the home location is the router\'s', …);                       // gamesHomeLocation == RouteNames.home
testWidgets('the header\'s back pops to what is under it', …);
testWidgets('with nothing under it, the header\'s back opens the app\'s home', …);
// a router whose ONLY route is a GameScaffold, plus a stand-in at /home; the tap -> 'HOME' is found.
// Mutation: maybePop() restored -> still the game.
testWidgets('with a sheet open over it and nothing under it, back closes the sheet and opens home', …);
// leaveGameScreen called with the screen's context while showGameSettingsSheet is open
testWidgets('with a sheet open over it and a page under it, back goes to that page, not just the sheet', …);
testWidgets('Back to games with the hub under it goes back to the hub', …);        // home -> hub -> game; the hub's State is the same one
testWidgets('Back to games opened from elsewhere puts the hub in the game\'s place', …);
// '/' -> game; the tap -> 'opened:gamesHub'; the system back from there -> the page that opened the game
testWidgets('Back to games with nothing under it puts the hub there, and back from the hub is home', …);
testWidgets('the landing page\'s and the hub\'s own back, as the only route, open home', …);   // GameLandingScreen, GamesHubScreen
testWidgets('neither function throws on a context that has gone, or with no router above', …);
test('no shell or game screen pops with maybePop but a sheet\'s own Close', …);
// a scan of lib/features/games/{platform,snakes_and_ladders,word_hunt,thirty_six_questions,truth_or_dare,this_or_that}
// (the file list asserted non-empty): 'maybePop(' only in game_how_to_play_sheet.dart, game_settings_sheet.dart and
// the doc comment of game_leave.dart. Control: the scan finds 'leaveGameScreen(' in game_scaffold.dart.

// one per game, through its real router, opened as the ONLY route (no page under it):
testWidgets('opened with nothing behind it, the header\'s back opens home and Back to games opens the hub', …);
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/platform/game_back_test.dart` — Expected: compile failure, then (after the file exists with empty bodies) the "nothing under it" tests fail.
- [ ] **Step 3: Write `game_back.dart`; re-point the three shell defaults.** `dart format` the new file only.
- [ ] **Step 4: Re-point the games' sites,** one game at a time, running that game's folder after each (`flutter test test/features/games/<game>`). An existing router test that taps "Back to games" and then expects the page the game was opened from is re-pointed to decision 9 (the hub in the game's place), with nothing else changed in it; where the test opens the game from the hub, it keeps its expectation. The report lists every test re-pointed, by file and name. No test that does not tap "Back to games" may change.
- [ ] **Step 5: Run** `flutter test test/features/games test/core/ui` — Expected: all pass. `flutter analyze lib/features/games test/features/games` — Expected: `23 issues found.` or fewer. `git diff --stat a3851b0e -- . ':!lib/features/games' ':!test/features/games' ':!supabase' ':!docs' ':!.superpowers'` — Expected: no output.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): one way out: back goes home when there is nowhere to go back to, and Back to games opens the hub (platform phase 5, task 6)"`

**Review this task for:**
- A sheet's Close button, or a dialog's own pop, turned into a route pop.
- A "Back to games" still on `leaveGameScreen`, or a header on `backToGames`.
- Truth or Dare's cancel losing its re-read when nothing was popped.
- An existing test loosened rather than re-pointed; a "nothing under it" test whose host has a page under it.

---

### Task 7: Game routes into Games

`openGameRoute`, the destination enum, its maps and the icon table move into one platform file; the chat screen loses its tail and imports that file; Paint Ball's "games" exit opens the hub. **Nothing about a chat card changes: what it shows, what it opens, when it takes a tap.**

**Regression risk, stated:** `chat` is the owner's working file on `main`. This task deletes its last 212 lines and changes two import lines; it touches no chat logic, and any edit on `main` to those 212 lines will conflict at merge. It is NOT changing: `_openGames` (`chat:1392-1396`), the card's tap handler (`chat:4379-4399`, which keeps calling `chatGameDestinationForType` and `openGameRoute` by the same names), the composer bar and its provider, any other import.

**Files:**
- Create: `P/game_destinations.dart`
- Modify: `chat` (`:69`, `:76`, `:5155-5366`); `sheet` (its enum, `chatGameTypeForDestination`, `chatGameDestinationForType` and `chatGameIconForType` go; it imports the new file); `P/legacy/legacy_game_opener.dart` (`:3`, `:6`: two imports become one); `P/shell/games_hub_screen.dart:19`, `G/presentation/widgets/game_icon.dart:1`, `G/presentation/widgets/game_trail_line.dart:1` (one import each)
- Test: `TP/game_destinations_test.dart` (new); `TP/chat_entry_test.dart` (two imports, and the wiring test's last line); `TG/game_icon_test.dart`, `TG/prototype_hub_test.dart`, `TG/chat_games_sheet_test.dart` (imports); `TG/love_map_routing_test.dart`, `TG/community_entry_test.dart`, `TG/snakes_and_ladders/snakes_kept_test.dart`, `TG/game_invite_allowlist_test.dart`, `TG/game_sessions_realtime_test.dart` (the source they read)
- Outside Games, in the same commit: `untouched`, `test/features/location/location_wiring_test.dart`, `test/accessibility/w10/in_chat_games_large_text_test.dart`

**Interfaces:**
- Consumes: Task 6's nothing (the hub is pushed by name). `PaintBallExitAction` (`G/paint_ball/models/paint_ball_models.dart`).
- Produces, in `P/game_destinations.dart`, each moved word for word unless said:

```dart
enum ChatGameDestination { … }                      // sheet:11-27, the same values in the same order
String? chatGameTypeForDestination(ChatGameDestination destination);   // sheet:47-63
ChatGameDestination? chatGameDestinationForType(String gameType);      // sheet:65-80
/// The small icon for a game type, where the chat names a game without its tile art.
IconData? chatGameIconForType(String gameType);     // same answers as sheet:747-757, from its own table
Future<void> openGameRoute(BuildContext context, ChatGameDestination destination,
    {required String relationshipId, String? sessionId, bool autoAccept = false});   // chat:5266-5366
```

`chatGameIconForType` no longer reads the sheet's catalogue: it reads a `const Map<ChatGameDestination, IconData>` in this file, holding the icon each destination has in `sheet:313-460` today:

| Destination | Icon | Destination | Icon |
|---|---|---|---|
| `thirtySixQuestions` | `Icons.favorite_border_rounded` | `neverHaveIEver` | `Icons.waving_hand_outlined` |
| `thisOrThat` | `Icons.compare_arrows_rounded` | `paintBall` | `Icons.sports_esports_outlined` |
| `mirror` | `Icons.psychology_outlined` | `snakesAndLadders` | `Icons.casino_outlined` |
| `slidingScale` | `Icons.tune_rounded` | `wordHunt` | `Icons.grid_on_outlined` |
| `scenario` | `Icons.alt_route_rounded` | `dotsAndBoxesPrototype` | `Icons.grid_4x4_outlined` |
| `loveMap` | `Icons.explore_outlined` | `constellationPrototype` | `Icons.auto_awesome_outlined` |
| `truthOrDare` | `Icons.casino_outlined` | | |

(Check each against the sheet before deleting: the table is this plan's reading of it.) `chatGameDestinationsComingSoon` and `chatGameDestinationsInCatalogue` stay in the sheet's file until Task 17: only its tests read them.

`openGameRoute`'s body is `chat:5281-5365`, unchanged, with Paint Ball's two private helpers (`chat:5226-5264`) beside it. One behaviour changes: in `_handlePaintBallExit`, `PaintBallExitAction.openGames` no longer opens the sheet. It opens the hub, unless the hub is the page already in front:

```dart
if (action == PaintBallExitAction.openGames) {
  // Paint Ball has closed: the page in front is the one it was opened from.
  if (GoRouter.of(context).routerDelegate.currentConfiguration.last.route
      case GoRoute(name: 'gamesHub')) {
    return;
  }
  unawaited(context.pushNamed('gamesHub'));
  return;
}
```

Comments move with the code, except the two that name the picker (`chat:5156-5161` above the picker, which goes with it, and the parameter comment at `chat:5270-5272`, which becomes "The session a chat card, a notification or an In play row refers to. Null to open the game's landing page."). `showChatGamesPicker` (`chat:5162-5222`) is deleted with nothing in its place: its one caller was that line. `_openPaintBallRecap` (`chat:5226-5241`) loses its one caller with it and is deleted too. The file has no import of the chat screen, of `sheet`, or of `G/invites/`.

**What the tests outside Games pin, and how each line moves:**

| Test | Pins today | Becomes |
|---|---|---|
| `untouched:150-159` (`_chatGamesImports`) | eight import lines of `chat` | The lines for `paint_ball_models.dart` and `chat_games_sheet.dart` go; `"import 'package:attune/features/games/platform/game_destinations.dart';"` is added. Seven lines. |
| `untouched:166-175` (`_gamesUseSites`, the `chat` list) | `'showChatGamesPicker('` and `'widget: ChatGamesSheet('` among seven | Those two go; `'final destination = chatGameDestinationForType( gameType, );'` and `'openGameRoute('` are added (the card's tap, as code). |
| `untouched:281-283` | `expect(chat, contains('ChatGamesSheet'));` | `expect(chat, isNot(contains('ChatGamesSheet')));` — the sheet no longer opens from the chat. |
| `test/features/location/location_wiring_test.dart:98-105` | the end anchor `'Future<void> openGameRoute'` | The end anchor is `'Future<void> _onVoiceMessageRecorded('`, the method directly after `_sharePlace` (`chat:1459`); the comment above it is rewritten to say so; the two `reason:` strings name the new anchor. The assertion on `sendImageMessage` is unchanged, and now reads `_sharePlace`'s own body alone. |
| `test/accessibility/w10/in_chat_games_large_text_test.dart:118-127`, `:158-165`, `:14`, `:19` | a button that calls `showChatGamesPicker`, a tap on it, and `expect(find.byType(GameGridTile), findsWidgets)` | The button, the tap, the two `settle` calls and the comment that belong to the sheet, the tile expectation and the two imports (`chat_screen.dart`, `game_grid_tile.dart`) go. What it measures is what still opens over the chat: the two game cards, the trail line and the staged game. Its header comment loses "the games sheet from the composer". `:175-183` (the unit test of `newOrWorse`, which uses the tile's path as a string) is unchanged. The report gives "the measurement" group's printed lines before and after. |

- [ ] **Step 1: Record the before.** `flutter test test/features/chat test/architecture test/accessibility --reporter failures-only > WS/task-7-outside-before.log 2>&1` — Expected: `+1849 -3`. `flutter test test/features/location > WS/task-7-location-before.log 2>&1` — record its count.
- [ ] **Step 2: Write the characterisation test first, against the function where it is today** (import `chat_screen.dart` and `chat_games_sheet.dart`), and see it pass.

```dart
// TP/game_destinations_test.dart -- on gameRouterHost with a stand-in for every route name openGameRoute pushes
test('every destination is in the table below', …);
// ChatGameDestination.values (asserted non-empty) against the table's keys: a value with no row fails
testWidgets('every destination opens what it opened before, with a session and without', …);
// the table, one row per destination:
//   thisOrThat      s1 -> opened:thisOrThatSessionRouter:s1     none -> opened:gameLanding:this_or_that
//   truthOrDare     s1 -> opened:truthOrDareSessionRouter:s1    none -> opened:gameLanding:truth_or_dare
//   thirtySixQuestions s1 -> opened:thirtySixSession:s1         none -> opened:gameLanding:36_questions
//   snakesAndLadders s1 -> opened:snakesGame (relationship r1, ?session=s1)  none -> opened:gameLanding:snakes_and_ladders
//   wordHunt        s1 -> opened:wordHuntGame (r1, ?session=s1) none -> opened:gameLanding:word_hunt
//   mirror -> opened:mirrorGame; slidingScale -> opened:slidingScaleGame; scenario -> opened:scenarioGame;
//   loveMap -> opened:loveMap; paintBall -> opened:paintBallLobby (r1);
//   dotsAndBoxesPrototype -> opened:dotsBoxesPrototype; constellationPrototype -> opened:constellationPrototype;
//   neverHaveIEver -> nothing opened (the page under is still in front)
// autoAccept true and false open the same thing.
test('every game type has the icon it had', …);
// for each type in the list of chatGameTypeForDestination (asserted non-empty): chatGameIconForType(type) is the
// icon recorded here from the sheet's catalogue; an unknown type is null
```

- [ ] **Step 3: Write the tests that fail today.**

```dart
// TP/game_destinations_test.dart
testWidgets('Paint Ball\'s "games" exit opens the hub', …);
// the paintBallLobby stand-in pops with PaintBallExitAction.openGames -> opened:gamesHub. No bottom sheet is shown.
testWidgets('Paint Ball\'s "games" exit, opened from the hub, stays on the hub: one hub, not two', …);
testWidgets('Paint Ball\'s "play again" exit opens the lobby again', …);            // unchanged behaviour, kept
test('Games does not import the chat screen', …);
// a scan of lib/features/games (non-empty): no 'features/chat/presentation/screens/chat_screen.dart'.
// Control: the scan finds the import of game_destinations.dart in legacy_game_opener.dart.
test('the chat screen ends at its month list and opens no sheet', …);
// chat_screen.dart: contains neither 'showChatGamesPicker' nor 'ChatGamesSheet' nor 'Future<void> openGameRoute';
// contains 'openGameRoute(' and 'chatGameDestinationForType(' (the card's tap) and the new import.
```

- [ ] **Step 4: Move.** Create `game_destinations.dart` (`dart format` it; it is new). Cut the three functions and the enum from `sheet`; cut `chat:5155-5366`; change `chat:69` and `:76` by hand. Re-point the importers. In `chat`, nothing else: no reflow, no other import touched (`BottomSheetUtils` and `Spacing` come through `export_screens.dart`, which stays).
- [ ] **Step 5: Re-point the tests,** changing where they look and no assertion: `TP/chat_entry_test.dart` imports the new file in place of both (its fourteen tests are otherwise untouched; "the games button opens the hub" keeps both its expectations). `TG/love_map_routing_test.dart`: `pushNamed('loveMap')` and `ChatGameDestination.loveMap` are looked for in `game_destinations.dart`. `TG/community_entry_test.dart:45-63`: the 36 Questions case is sliced from `game_destinations.dart`. `TG/snakes_and_ladders/snakes_kept_test.dart:177-200`: `'snakesAndLadders'`, the map entry and `'snakesGame'` are looked for in `game_destinations.dart`. `TG/game_invite_allowlist_test.dart:47-61` and `TG/game_sessions_realtime_test.dart:65-75`: read each, and re-point at `game_destinations.dart` whatever it reads of the moved map; what it reads of the sheet itself stays until Task 17. Then the three tests outside Games, by the table above.
- [ ] **Step 6: Run,** one at a time: `flutter test test/features/games test/core/ui` — Expected: all pass. The command of Step 1 — Expected: `+1849 -3` adjusted by nothing (no test was added or removed outside Games) and the same three failures. `flutter test test/features/location` — Expected: its count from Step 1. `flutter analyze lib/features/games test/features/games lib/features/chat/presentation/screens/chat_screen.dart` — Expected: no new issue; in particular no unused import in `chat`. `git diff --stat a3851b0e -- lib/features/chat` — Expected: one file, about 214 deletions and 1 insertion. `git diff a3851b0e -- lib/features/chat | grep '^[-+]' | grep -v '^[-+][-+]' | head -5` — Expected: the two import lines first.
- [ ] **Step 7: Commit.** `git commit -m "refactor(games): the game routes live in Games: openGameRoute and the destinations move out of the chat screen; Paint Ball's exit opens the hub (platform phase 5, task 7)"`

**Review this task for:**
- A destination that opens something else than before (compare the moved body with `git show a3851b0e:lib/features/chat/presentation/screens/chat_screen.dart | sed -n '5266,5366p'`).
- A line of `chat` touched beyond the three places, or the file reflowed.
- An icon that changed for any game type.
- A test re-pointed AND weakened; the location test's slice no longer containing `sendImageMessage`.

---

### Task 8: The tap, and the banner

A tapped game push opens that game, once. A "Your move" push shows no banner over the game it is about.

**Regression risk, stated:** `tapcfg` and `onesig` are core files. In `tapcfg` one `case` group is added before `default:`; no existing case is touched. In `onesig` the Safety lock's check stays first and unedited; one clause is OR-ed after it. A mistake in the new clause can only hide a banner for a `game_turn` push, never show one over the lock. It is NOT changing: `shouldSuppressForegroundPush`, `shouldDeferNotificationTap`, the click listener, the worker's allowlist, `tapcfg:162-173` (the old 36 Questions push still opens its door).

**Files:**
- Create: `P/game_push.dart`
- Modify: `tapcfg` (two imports: `dart:async` for `unawaited`, and `game_push.dart`; one case group inserted directly above `default:` at `:239`); `onesig` (one import; a private method beside `_currentPath()` at `:720`; the condition at `:122-125`)
- Test: `TP/game_push_test.dart`; `test/core/notifications/game_push_tap_test.dart` (new, in the shape of `test/core/notifications/me_update_routing_test.dart`)

**Interfaces:**
- Consumes: Task 7's `openGameRoute`, `chatGameDestinationForType`; `supabaseClientProvider` (`G/presentation/providers/games_hub_providers.dart:8`); `appRouterProvider`.
- Produces:

```dart
// P/game_push.dart
/// What a tapped push needs to know of its game.
typedef GamePushSession = ({String gameType, String relationshipId});

/// Reads one session for whoever is signed in now. Null: no such game for this
/// account. Throws when the read fails. Overridden in tests.
final gamePushSessionReadProvider =
    Provider<Future<GamePushSession?> Function(String sessionId)>(…);
// the default: game_sessions, 'game_type, relationship_id', by id, maybeSingle()

String? gameSessionInFront(GoRouter router);
bool gamePushIsForGameInFront(Map<String, dynamic>? data, GoRouter router);

/// A tapped game push. Opens that game, once; the hub when the game cannot be
/// told. Never throws.
Future<void> openGameFromPush(BuildContext context, Map<String, dynamic>? data);
```

All three behave as "The tap, as the phone will handle it" gives them. `openGameFromPush` reads the provider through `ProviderScope.containerOf(context, listen: false)` before its first await, and checks `context.mounted` after it.

```dart
// tapcfg, above `default:`
        // A game's push (platform phase 5): that game, opened once.
        case 'game_invite':
        case 'game_turn':
        case 'game_reminder':
          unawaited(openGameFromPush(context, notification.data));
          return;

// onesig, beside _currentPath()
  /// A push about the game on screen shows no banner over it.
  bool _aboutGameInFront(Map<String, dynamic>? data) {
    try {
      return gamePushIsForGameInFront(data, _ref.read(appRouterProvider));
    } catch (_) {
      return false;
    }
  }

// onesig:122-125 becomes
      if (shouldSuppressForegroundPush(
            _ref.read(safetyLockProvider),
            _currentPath(),
          ) ||
          _aboutGameInFront(event.notification.additionalData)) {
        event.preventDefault();
      }
```

- [ ] **Step 1: Record the before.** `flutter test test/core/notifications test/features/safety > WS/task-8-core-before.log 2>&1` — record the count.
- [ ] **Step 2: Write the failing tests.**

```dart
// TP/game_push_test.dart -- on gameRouterHost with stand-ins for the five session routes, and the read overridden
group('the session in front', …);
// a table, each row pushed for real and then asked: thisOrThatSessionRouter with extra 's1' -> 's1'; the same for
// truthOrDareSessionRouter and thirtySixSession; snakesGame with ?session=s1 -> 's1'; wordHuntGame the same;
// snakesGame with no session -> null; gameLanding -> null; the home page -> null;
// a session route UNDER another page -> null (the top page decides). The table is asserted non-empty.
group('the banner', …);
// type game_turn, session s1, with s1 in front -> true; with s2 in front -> false; with the hub in front -> false;
// type new_message with s1 in front -> false; null data -> false; a session_id that is not a String -> false.
testWidgets('a tapped push opens that game over what was open', …);
// read answers (snakes_and_ladders, r1) -> opened:snakesGame with r1 and ?session=s1; the system back -> the page before
testWidgets('each of the five games opens on its session route', …);          // a loop over five types, non-empty
testWidgets('a push for the game already in front opens nothing', …);
// the stack is the same length before and after; the read was not asked. Control: for another session it was.
testWidgets('the game opened while the read was in flight is not opened twice', …);   // the read held on a Completer
testWidgets('a session this account cannot read opens the hub', …);           // read answers null (another account)
testWidgets('a read that fails opens the hub, and throws nothing', …);
testWidgets('a game type this build does not know opens the hub', …);
testWidgets('a push with no session opens the hub', …);
testWidgets('a game that has since ended still opens its own route', …);
// the read answers the type whatever the status: the game's router says how it ended (not this function)
testWidgets('a context that has gone by the time the read answers opens nothing and throws nothing', …);

// test/core/notifications/game_push_tap_test.dart -- buildNanoEmbryoNotificationConfig().onNotificationTap!, under a
// ProviderScope that overrides gamePushSessionReadProvider
for (final type in ['game_invite', 'game_turn', 'game_reminder'])
  testWidgets('$type opens the game, not Home', …);                           // read -> (word_hunt, r1): the wordHuntGame stand-in
testWidgets('an unknown type still opens Home', …);                           // the default case, as before
testWidgets('the old 36 Questions invitation push still opens its door', …);  // thirty_six_question_invite -> thirtySixChapterInvitation
test('the Safety lock\'s banner check is still asked first, and unchanged', …);
// onesignal_service.dart's source, whitespace squashed: contains
// 'if (shouldSuppressForegroundPush( _ref.read(safetyLockProvider), _currentPath(), ) || _aboutGameInFront('
```

- [ ] **Step 3: Run and watch them fail.** `flutter test test/features/games/platform/game_push_test.dart test/core/notifications/game_push_tap_test.dart` — Expected: compile failure; with the file stubbed, the three `$type` tests land on Home.
- [ ] **Step 4: Write `game_push.dart`** (`dart format` it), then the two core edits by hand.
- [ ] **Step 5: Run.** The command of Step 3 — Expected: pass. The command of Step 1 — Expected: its count plus the new file's tests, no failure. `flutter test test/features/games test/core/ui` — Expected: all pass. `flutter test test/features/chat test/architecture test/accessibility` — Expected: the three known failures only. `git diff --stat a3851b0e -- lib/core` — Expected: two files, about 6 and 12 lines.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): a tapped game push opens that game, once; no banner over the game it is about (platform phase 5, task 8)"`

**Review this task for:**
- The lock's check reordered, wrapped or edited; the new clause able to throw out of the listener.
- A second copy of an open game pushed (the check skipped after the await).
- The session in front read from the outer `uri` (it stays on the last `go` in GoRouter 10) instead of the top page.
- A tap that can leave the player on a blank or error page (every failure leads to the hub).

---

### Task 9: The two sends from the phone go

This or That's reminder and 36 Questions' chapter invitation stop calling an edge function that cannot answer them. The server tells the partner (Task 2; the invitation's own trigger).

**Files:**
- Modify: `TT/data/repositories/this_or_that_repository.dart` (`sendReminder`, `:315-337`); `Q/data/repositories/thirty_six_question_repository.dart` (the call at `:572-578` and the private method at `:707-734`)
- Test: `TG/games_no_phone_push_test.dart` (new)

**Interfaces:**
- Consumes: Task 2's reminder (the server queues it).
- Produces: `Future<bool> sendReminder(String sessionId, String userId)` — the same signature; it calls `request_this_or_that_reminder` and returns true; a refusal still throws as today. `sendContinuationInvite` returns the chapter it made with no call after it.

`sendReminder` becomes the RPC call and `return true;`: the `reminder` map, `playerId`, `senderName` and the `functions.invoke` block go. In the 36 Questions repository the `await _sendChapterInvitation(…);` statement and the method go; `getPartnerId` stays (other callers). Nothing else in either file. No screen changes: "Send a reminder" says what it said, and it is now true once the migrations are deployed.

**New app, old server:** the reminder says it was sent and nothing arrives, as today. **Old app, new server:** the old app reads `player_id`, finds null, sends nothing of its own; the server's push arrives.

- [ ] **Step 1: Write the failing tests.**

```dart
// TG/games_no_phone_push_test.dart
test('no Games file sends a push from the phone', …);
// every .dart under lib/features/games (the list asserted non-empty) contains no 'send-notification'.
// Control: the scan finds 'functions.invoke(' in thirty_six_question_repository.dart (its reflection calls stay).
test('This or That\'s reminder is one call to the server', …);
// the body of sendReminder (sliced from 'Future<bool> sendReminder(' to 'ThisOrThatSession _sessionFromRpc('):
// contains "'request_this_or_that_reminder'" and 'return true;'; contains neither 'functions' nor 'player_id'
test('a chapter invitation is made with no call after it', …);
// the body of sendContinuationInvite (from 'Future<ThirtySixQuestionChapter> sendContinuationInvite(' to
// 'Future<void> expireInvitations('): ends with 'return chapterSession;' and names no '_sendChapterInvitation'
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/games_no_phone_push_test.dart` — Expected: all three fail.
- [ ] **Step 3: Make the two edits.**
- [ ] **Step 4: Run** `flutter test test/features/games/this_or_that test/features/games/thirty_six_questions`, then `flutter test test/features/games test/core/ui` — Expected: all pass (the repositories are mocked in every screen test; a mock that stubs the removed private call does not exist). `flutter analyze lib/features/games test/features/games` — Expected: no unused element or import left by the cut.
- [ ] **Step 5: Commit.** `git commit -m "fix(games): This or That's reminder and 36 Questions' chapter invitation no longer call an edge function that refuses them; the server tells the partner (platform phase 5, task 9)"`

**Review this task for:**
- Anything else removed from either repository; `getPartnerId` or the reflection calls gone.
- A reminder that now reports failure where it reported success, or the reverse.

---

### Task 10: Snakes and Ladders ends only the game its button was drawn for

The app's decline carries the state it was drawn for, so the server can refuse it under the lock. The read before it stays.

**Files:**
- Modify: `S/services/snakes_service.dart`; `S/presentation/snakes_calls.dart` (`snakesDeclineWhile`, `:429-454`)
- Test: `TG/snakes_and_ladders/support/snakes_fakes.dart` (the fake's `declineSession`); `TG/snakes_and_ladders/snakes_fakes_test.dart`, `snakes_calls_test.dart`, `snakes_router_test.dart`, `snakes_invitation_test.dart` (tests added; none changed)

**Interfaces:**
- Consumes: Task 3's `snakes_end_session` and its replies; `snakes_decline_session`, unchanged.
- Produces:

```dart
// S/services/snakes_service.dart
abstract class SnakesGateway {
  /// Ends an invitation or a game for the couple. With [whileStatus]
  /// ('invited' or 'active') the server ends it only while it is in that state,
  /// and otherwise refuses with the code STATE_CHANGED.
  Future<void> declineSession(String sessionId, {String? whileStatus});
}

/// One call to the server by name. A seam for the service's own test.
typedef SnakesRpc = Future<Object?> Function(String function, Map<String, dynamic> params);

class SnakesService implements SnakesGateway {
  SnakesService(this._supabase, {SnakesRpc? rpc});     // rpc defaults to _supabase.rpc(function, params: params)
}

/// Whether [error] says the server has no such function: an app ahead of its server.
bool snakesEndMissing(Object error);
// true for a PostgrestException whose code is 'PGRST202', or whose message contains
// 'Could not find the function'; false for everything else
```

`SnakesService.declineSession`: with no `whileStatus`, as today (`snakes_decline_session`). With one: `snakes_end_session` with `p_session_id` and `p_expected_status`, under the same 30-second bound and through `_unwrap`; when that call throws an error for which `snakesEndMissing` is true, `snakes_decline_session` is called instead, once — the read `snakesDeclineWhile` made a moment ago is then the only guard, as today. Only this method uses the `rpc` seam; no other method of the service is touched.

`snakesDeclineWhile` keeps its read and its comparison (`:438-451`). Its last two lines become: the decline is sent with `whileStatus: status`; a `SnakesApiError` whose code is `STATE_CHANGED` is not a failure — the game is read again (the same read, with the same `NOT_FOUND` / `FORBIDDEN` answer) and that reading is returned, which is what the function already returns when its own read finds the game moved; any other error rethrows. Its doc comment (`:420-428`) is brought up to date: what only the server could close is closed by the write itself.

**The fake.** `FakeSnakesGateway.declineSession(sessionId, {whileStatus})` is a second implementation of `snakes_end_session`: with `whileStatus`, a game already `abandoned` answers; a status that differs throws `SnakesApiError` with code `STATE_CHANGED` and changes nothing; otherwise it abandons. With none, as today. Its recorded call name stays `'declineSession'`, so every existing count and call list stands. The report sets the fake's branches beside File C's function, line by line.

- [ ] **Step 1: Write the failing tests.**

```dart
// snakes_fakes_test.dart
test('the fake\'s guarded decline answers as the server\'s does', …);
// the eight cases of Task 3's matrix (asserted eight), each against the fake
// snakes_calls_test.dart
test('a decline carries the state its button was drawn for', …);              // the fake saw whileStatus 'invited' / 'active'
test('the partner\'s Join landing between the read and the write ends nothing: the game as it is now is returned', …);
// the decline held on a Completer made here; the fake's game joined; released -> STATE_CHANGED;
// the returned reading is active; the game is not abandoned. Mutation: whileStatus dropped -> the game is abandoned.
test('a refusal that is not STATE_CHANGED is a failure, as before', …);
test('STATE_CHANGED whose re-read fails is a failure: nothing is drawn from a read that was not made', …);
// the service, through the rpc seam -- no Supabase client is called
test('a server with snakes_end_session is asked once, with the session and the expected state', …);
test('a server without it is sent the old decline, once', …);
// the seam throws PostgrestException(code: 'PGRST202') for snakes_end_session -> the calls are
// [snakes_end_session, snakes_decline_session]
test('any other failure of snakes_end_session is not followed by the old decline', …);
test('which errors mean the function is missing', …);                         // a table for snakesEndMissing, non-empty
// snakes_invitation_test.dart
testWidgets('Cancel invitation sent as the partner joins: the board, their roll, and nothing ended', …);
testWidgets('Not now sent as the inviter cancels: it ended before it was played, and no failure line', …);
// snakes_router_test.dart
testWidgets('End game sent as the partner\'s winning roll lands: the last move, then the result; nothing ended', …);
// Review Focus 16. Control: answered on a game still in play, the game is ended (the existing test).
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/snakes_and_ladders/snakes_calls_test.dart test/features/games/snakes_and_ladders/snakes_fakes_test.dart` — Expected: compile failure on `whileStatus`.
- [ ] **Step 3: Change the gateway, the service, the fake and `snakesDeclineWhile`.**
- [ ] **Step 4: Run** `flutter test test/features/games/snakes_and_ladders` — Expected: all pass, with **no existing test edited** (`git diff --stat a3851b0e -- test/features/games/snakes_and_ladders` shows additions only in the four test files, and the fake). Then `flutter test test/features/games test/core/ui` — Expected: all pass.
- [ ] **Step 5: Commit.** `git commit -m "fix(games): Snakes and Ladders: Cancel invitation, Not now and Leave game end only the game they were drawn for; an older server is asked as before (platform phase 5, task 10)"`

**Review this task for:**
- The read before the write removed, or the write sent with no state.
- The fallback firing on an error that is not "no such function" (a timeout, a refusal).
- `STATE_CHANGED` shown to a player as a failure line.
- The fake differing from File C's function in any of the eight cases.

---

### Task 11: A Word Hunt nobody has started can be ended; a 36 Questions cancel is sent only for an invitation

Two small things in two games, each with its own tests. Do Word Hunt first and run its folder; then 36 Questions.

**Files:**
- Modify: `W/domain/word_hunt_strings.dart`; `W/presentation/screens/word_hunt_game_screen.dart`; `W/presentation/screens/word_hunt_start_screen.dart`; `Q/data/repositories/thirty_six_question_repository.dart` (`updateChapterStatus`, `:229-247`); `Q/presentation/screens/thirty_six_chapter_invitation_screen.dart` (`_cancel`, `:109-124`)
- Test: `TG/word_hunt/support/word_hunt_fakes.dart` (the fake's `declineSession`, `:748-756`); `TG/word_hunt/word_hunt_fakes_test.dart`, `word_hunt_router_test.dart`, `word_hunt_start_test.dart`, `word_hunt_fit_test.dart`; `TG/thirty_six_questions/thirty_six_invitation_test.dart`; `TG/thirty_six_cancel_invite_test.dart`

**Interfaces:**
- Consumes: Task 3's `word_hunt_decline_session`; `GameLeaveGate`, `GameLeaveScope`, `leaveGameByItsRoute`, `closeRoutesAbove`; `wordHuntWriteLanded`, `wordHuntReadingProvider`, `wordHuntStandingProvider` (`W/presentation/word_hunt_calls.dart`).
- Produces:

```dart
// word_hunt_game_screen.dart
/// Whether Leave game is offered on [kind]: Start (it ends the hunt for the
/// couple) and the hunt (it stops this player's looking).
bool wordHuntOffersLeave(WordHuntStepKind kind) =>
    kind == WordHuntStepKind.start || kind == WordHuntStepKind.hunt;

// word_hunt_start_screen.dart
const WordHuntStartScreen({super.key, required this.reading, this.leaving = false, this.leaveLine});
/// End hunt is being sent: nothing on the screen takes a touch, and a working sign shows.
final bool leaving;
/// What the last End hunt came to, said above the pinned button: null, GameStrings.notThrough
/// or WordHuntStrings.endRefused.
final String? leaveLine;

// thirty_six_question_repository.dart
Future<void> updateChapterStatus({required String sessionId, required String status,
    String? abandonReason, String? whileStatus});
// with whileStatus, the update also filters .eq('status', whileStatus): a chapter that has moved on is not touched
```

The six strings are in "The words".

**Word Hunt.** The router gains `_endBeforeStart`, built as `_stop` is (`word_hunt_game_screen.dart:322-…`: read it first) with these differences. The step it acts on is `start`. The question is `endHuntTitle`, `endHuntBody(name)`, `keepHunt`, `endHunt`. Inside `end`, after the same re-check of the step (not `start`, or the gate is no longer this router's: nothing is sent), `_ending` is set and `gateway.declineSession(sessionId)` is awaited:
- It answers: the standing is dropped, then `leaveGameByItsRoute(context, reread: () => wordHuntWriteLanded(container, sessionId))` — back by the game's own route, or, with nowhere to go back to, the hunt is read again and shows that it ended before it was played.
- It refuses `GAME_IN_PROGRESS`: not a failure of the connection. `_ending` is cleared, the line is `WordHuntStrings.endRefused`, and the hunt is read again (`wordHuntWriteLanded(container, sessionId)`): rule 2 holds the screen quiet until it is back with data.
- It refuses with a code `wordHuntRefusalIsNews` holds (the hunt lapsed or ended under the question): no line; read again.
- Anything else: `GameLeaveResult.failed` — `_ending` cleared, the line is `GameStrings.notThrough`, nothing invalidated.
`GameLeaveResult.stayed` changes nothing and never clears `_ending` (it also means "an end is already running"). The line is cleared when End hunt is asked again. The router puts `GameLeaveScope(onLeave: _endBeforeStart, …)` over the Start screen and keeps `_stopLooking` over the hunt; no other step has one. The gear's row still reads "Leave game" until Task 14.

The Start screen shows `leaveLine` through the `GameWriteStatus` it already draws its own start failure with, above the pinned button and never below the fold; while `leaving`, Start takes no tap.

**The fake.** `FakeWordHuntGateway.declineSession`: `invited` ends; `active` with no attempt by either partner ends, with the reason `user_initiated`; `active` with any attempt throws `GAME_IN_PROGRESS`; an ended hunt answers. Set beside File C's condition in the report.

**36 Questions.** `updateChapterStatus` gains `whileStatus`; its return type stays `Future<void>`. The invitation screen's Cancel passes `whileStatus: 'invited'`: a Cancel that lost the race to the partner's Join changes nothing, the inviter goes back as before, and the landing page reads the chapter again on resume and shows it in play. `expireInvitations` passes `'invited'` and `expireInactiveChapters` `'active'` (each already selected its rows by that status; the filter closes the gap between its read and its write). `abandonChapter` and `abandonJourney` pass none: they end a chapter in either state.

- [ ] **Step 1: Write the failing Word Hunt tests.**

```dart
// word_hunt_fakes_test.dart
test('the fake\'s decline answers as the server\'s does', …);
// invited; active with nobody started; active with me started; with the partner started; with an attempt over; ended
// word_hunt_router_test.dart
test('every step has a screen, and only Start and the hunt offer Leave game', …);
// the existing test, re-pointed: its last line becomes
//   expect(wordHuntOffersLeave(kind), kind == WordHuntStepKind.start || kind == WordHuntStepKind.hunt);
// and its name changes with it. WordHuntStepKind.values is asserted non-empty, as before.
testWidgets('Leave game on Start asks first, in a dialog readable in a light app, and names the partner', …);
testWidgets('Keep it changes nothing', …);
testWidgets('End hunt ends it for the couple and goes back by the game\'s own route', …);
testWidgets('End hunt with nowhere to go back to shows that the hunt ended before it was played', …);
testWidgets('End hunt refused because the hunt has begun: one sentence above Start, the hunt read again, Start works', …);
// the fake's partner has started; 'This hunt could not be ended. It may already have begun.' is found;
// 'did not go through' is not (control: the next test finds it)
testWidgets('End hunt that fails says so above Start, re-reads nothing, and can be asked again', …);     // rule 1
testWidgets('while it is sent the screen takes no touch and a working sign shows', …);                    // rule 2
testWidgets('two confirms end once', …);                    // the function called twice; mutation: without the leave gate, two
testWidgets('End hunt answered after I started under the question ends nothing', …);
testWidgets('Leave game tapped after the hunt moved on under the sheet closes the sheet and asks nothing', …);
testWidgets('during the hunt, Leave game still stops this player\'s looking and ends nothing for the partner', …);   // the existing behaviour, kept
// word_hunt_start_test.dart
testWidgets('the frame: Leave game is offered on Start and on the hunt, and nowhere else', …);
// the existing test at :388, re-pointed the same way
// word_hunt_fit_test.dart -- under both fitThemes, at 320x568 and 360x640, "Bartholomew-James", text 1.0
testWidgets('Start with the could-not-be-ended line fits, and the line is on screen', …);
testWidgets('the End this hunt question is readable on the dark ground', …);                             // expectDialogReadable
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/word_hunt/word_hunt_router_test.dart` — Expected: the re-pointed test fails on `start`; the new ones find no Leave row on Start.
- [ ] **Step 3: Write Word Hunt's half.** Regenerate and open the Start screen's picture with the line (`flutter test --update-goldens test/features/games/word_hunt/word_hunt_golden_test.dart` if the test adds one; say what was seen).
- [ ] **Step 4: Run** `flutter test test/features/games/word_hunt` — Expected: all pass.
- [ ] **Step 5: Write the failing 36 Questions tests.**

```dart
// thirty_six_invitation_test.dart
testWidgets('Cancel invitation is sent only for a chapter still invited', …);
// verify(() => repository.updateChapterStatus(sessionId: 's1', status: 'abandoned',
//     abandonReason: 'user_initiated', whileStatus: 'invited')).called(1);
// The helpers cancelAnswers() and verifyNoWrite() (:149-178) and the two verifies at :554-567 gain
// `whileStatus: any(named: 'whileStatus')` (or the literal 'invited'): mocktail matches a named argument
// that is left out only when it is null. No other line of an existing test changes.
// TG/thirty_six_cancel_invite_test.dart
test('the repository filters a status change by the state it was asked for', …);
// the body of updateChapterStatus: contains "if (whileStatus != null)" and ".eq('status', whileStatus)"
test('the two sweeps and the Cancel each say the state they act on', …);
// expireInvitations passes whileStatus: 'invited'; expireInactiveChapters 'active'; the invitation screen 'invited'
```

- [ ] **Step 6: Write 36 Questions' half.** Run `flutter test test/features/games/thirty_six_questions test/features/games/thirty_six_cancel_invite_test.dart`, then `flutter test test/features/games test/core/ui` — Expected: all pass.
- [ ] **Step 7: Commit.** `git commit -m "feat(games): a Word Hunt nobody has started can be ended for the couple, after a question; a 36 Questions cancel is sent only for an invitation (platform phase 5, task 11)"`

**Review this task for:**
- `_ending` cleared on `stayed`; an End hunt sent without its step re-check; no working sign.
- The refusal shown as "did not go through", or the screen left with live buttons on a hunt that is being read again.
- Stop looking (during the hunt) changed in any way.
- A 36 Questions test loosened beyond the one named argument; `abandonChapter` given a filter.

---

### Task 12: Whose move, in words

The hub row, the landing button and the chat card say "Your turn" or "Waiting" only when the server names one player; when it names nobody they say nothing about whose move it is, and the game still opens. The shared card passes its stream's errors on, and a game of one round is never labelled "Round 1 of 1". The chat's game cards share this card: run the chat's suite before and after.

**Files:**
- Modify: `P/game_landing_state.dart` (`GameLandingState`; `landingAction`'s `yourTurn` case, `:94-99`); `P/game_session_status.dart` (`landingStateFromCard`, `_status`, the `card == null` branch of `watchSessionLanding`, and `:29`); `P/shell/games_hub_screen.dart` (the In play row's line, `:340-342`); `TD/truth_or_dare_game.dart:84-90` and `TT/this_or_that_game.dart:99-…` (each rebuilds the state it gets from `watchSessionLanding`: one argument each); `G/presentation/providers/game_card_provider.dart` (the two `.listen` calls, `:155-166`); `G/presentation/widgets/game_message_bubble.dart:76`
- Test: `TP/support/whose_move_rows.dart` (new); `TP/game_session_status_test.dart`, `TP/game_landing_test.dart`, `TP/games_hub_test.dart`, `TG/game_card_label_test.dart`, `TG/game_card_provider_test.dart` (added); the tests named below, re-pointed

**Interfaces:**
- Consumes: Task 5's answers, as "Whose move, as the server will say it" gives them; `GameCardState.viewerAnswered`, `partnerAnswered` (unchanged: the card reads the same RPC and the same two fields, `G/presentation/providers/game_card_provider.dart:124-144`); `GameStrings.openGame` ("Open game", exists).
- Produces:

```dart
// P/game_landing_state.dart
const GameLandingState({required this.status, this.sessionId, this.partnerName, this.caption,
    this.canRemind = false, this.moveKnown = true});
/// False when a game is in play and the server has not named who is waited on.
/// The status is then yourTurn, so nobody is shut out, but nothing may SAY
/// "Your turn": the hub row shows no line and the button says "Open game".
final bool moveKnown;
// landingAction, yourTurn: the label is GameStrings.openGame when !state.moveKnown; enabled, the same icon

// TP/support/whose_move_rows.dart
/// What the server says in each state of ST/whose_move_contracts.sql, and what the app makes of it.
/// One entry per contract block that answers a member, by the block's id.
const whoseMoveRows = <({String block, String gameType, bool? viewer, bool? partner,
    GameLandingStatus status, bool moveKnown})>[ … ];
```

`landingStateFromCard` follows the second table of "Whose move, as the server will say it", row for row; a card whose session row names a turn (`currentTurnUserId`), an invitation and a finished game are as today, with `moveKnown` true. The `card == null` branch of `watchSessionLanding` (no row, a failed card, the wait over) answers `yourTurn` with `moveKnown: false`. The Truth or Dare and This or That controllers pass `moveKnown: live.moveKnown` where they rebuild the state. The hub's In play row draws no line under the game's name when `!state.moveKnown`, exactly as it does while the state is loading, and its screen-reader label is then the game's name alone.

The card: each of the two `.listen` calls gains `onError: (Object error, StackTrace stack) { if (!controller.isClosed) controller.addError(error, stack); }`. The chat card already draws that case ("Couldn't load right now", pinned by `test/features/chat/game_card_viewer_test.dart:93-123`), and the landing rule already ends its six-second wait on a card error with no earlier value.

The label: a caption or a card label of the form "Round n of m" is drawn only when `m > 1` — `total > 1` in place of `total > 0` at `P/game_session_status.dart:29` and `G/presentation/widgets/game_message_bubble.dart:76`. A Word Hunt card in play then says "Tap to play", "Waiting for {name}" once the viewer has finished (the new server), and never "Round 1 of 1".

**The fixture stands for the server.** `whoseMoveRows` has one entry for each block of `ST/whose_move_contracts.sql` that answers a member, both partners' rows, in the file's order. A test reads the SQL file's `-- BLOCK <id>` lines and holds the two lists together; the report sets each entry beside its block, field by field.

**Tests that expected "Your turn" from a card that names nobody.** Before editing, `grep -rn "'Your turn'\|GameStrings.yourTurn\|'Open game'" test/features/games`. Each hit is one of three kinds, and the report lists every hit with its kind: the card names the viewer or the session names a turn (unchanged); the card names nobody and the test is ABOUT naming nobody (it now expects no line, or "Open game", and keeps its status expectation); the card names nobody only because the fixture left the flags out (the fixture gains `viewerAnswered: false, partnerAnswered: true`, and the test's expectations stand). Known at `a3851b0e`: `TP/games_hub_test.dart:521` "says whose turn it is, live" (third kind: its first card gains the two flags); `TP/game_session_status_test.dart:89`, `:106`, `:134` (second kind: each keeps `yourTurn` and gains `moveKnown`).

- [ ] **Step 1: Record the before.** `flutter test test/features/chat --reporter failures-only > WS/task-12-chat-before.log 2>&1` — record the count.
- [ ] **Step 2: Write the failing tests.**

```dart
// TP/game_session_status_test.dart
test('the fixture has a row for every block of the contract file that answers a member', …);
// the ids after '-- BLOCK ' in supabase/tests/whose_move_contracts.sql (asserted non-empty), less the blocks
// that answer no row or no member (wrapper_intact, not_active_as_before, outsider_no_row,
// this_or_that_last_revealed, closed_chapter_silent), equal the ids in whoseMoveRows
test('what the app makes of each row the server can answer', …);
// for every entry of whoseMoveRows (asserted non-empty): landingStateFromCard gives its status and its moveKnown
test('a waiting status is given only on (true, false)', …);          // over whoseMoveRows and the nulls
test('where the server names nobody, the player is still let in', …);
// no row, a failed read, a missing flag, (true, true): status yourTurn, moveKnown false
test('This or That\'s (false, false) is not taken for your turn; 36 Questions\' is', …);
test('a session that names a turn, an invitation and a finished game are as before', …);     // moveKnown true
test('a game of one round has no round caption', …);       // total 1 -> null; control: 3 of 10 -> 'Round 3 of 10'
test('a card that fails with nothing before it ends the wait at once, and names nobody', …);
// TP/game_landing_test.dart
test('the button says Open game, and can be pressed, when the move is not known', …);
test('the button says Your turn when the server named the viewer', …);       // the control
// TP/games_hub_test.dart
testWidgets('an In play row says Your turn only when the server names the viewer', …);
// a live card: (false, true) -> 'Your turn'; then no flags -> no 'Your turn', no 'Waiting', the game's name still
// there and the row still opens the game
testWidgets('between Truth or Dare rounds the waited-on partner reads Your turn and the other Waiting for Ama', …);
// two hubs' worth of cards from whoseMoveRows: tod_answered, both sides
testWidgets('on a server that names nobody, every In play row is silent and still opens its game', …);
// a row per launch game (asserted five) whose card has no flags: no line under any name; a tap opens each
testWidgets('a row with no line is read as the game\'s name alone', …);      // through the semantics tree
// TG/game_card_label_test.dart
test('a Word Hunt card in play does not say Round 1 of 1', …);        // 'Tap to play'; with (true, false): 'Waiting for Ama'
test('a card says Your turn only on (false, true), and Waiting only on (true, false)', …);   // over whoseMoveRows
test('another game\'s card with several rounds keeps its round label', …);   // a This or That card: 'Round 2 of 10'
// TG/game_card_provider_test.dart -- a source pin, as that file's other tests are
test('both subscriptions pass an error on', …);            // two 'onError:' inside the provider, each adding to the controller
```

- [ ] **Step 3: Run and watch them fail,** then make the edits. No new file under `lib/`.
- [ ] **Step 4: Fit and look.** The hub with In play rows that have a line and rows that have none, at 320×568 and 360×640 under both `fitThemes`: no overflow, the rows the same height, a row with no line not left looking broken (its name centred on its icon). A landing page whose button says "Open game", the same. Regenerate the hub's and the landing page's pictures that change, open each, and say what was seen.
- [ ] **Step 5: Run** `flutter test test/features/games test/core/ui` — Expected: all pass (`grep -rn "of 1'" test` first, for a test that expects a caption for a one-round game). The command of Step 1 — Expected: its count, no new failure. `flutter test test/architecture test/accessibility` — Expected: the three known failures only.
- [ ] **Step 6: Commit.** `git commit -m "fix(games): Your turn and Waiting are said only when the server names a player; a failed card says so instead of waiting; no round label for a game of one round (platform phase 5, task 12)"`

**Review this task for:**
- A status of `waiting` on anything but `(true, false)`: a game shut to a player who can act.
- "Your turn" still said where the server named nobody: an old server's hub row, a failed read, This or That's `(false, false)`.
- The fixture differing from a contract block (set them side by side yourself); a block with no entry.
- A card of a game with several rounds that lost its label; a test's fixture changed where its card already named a player.

---

### Task 13: The hub follows the account signed in, and reads the partner's name again

The hub and a landing page ask who is signed in when they open and when they are in front again, and read the partner's name again when they are in front again.

**Files:**
- Create: `P/game_account.dart`
- Modify: `P/shell/games_hub_screen.dart` (`onRouteResumed`, `:43-46`, and a first-frame callback); `P/shell/game_landing_page.dart` (`onRouteResumed`, `:43-…`, and a first-frame callback)
- Test: `TP/game_account_test.dart`; `TP/games_hub_test.dart`, `TP/game_landing_page_test.dart` (added)

**Interfaces:**
- Consumes: `currentUserIdProvider`, `currentRelationshipIdProvider`, `activeGamesProvider`, `gameSessionEventsProvider`, `supabaseClientProvider` (`G/presentation/providers/games_hub_providers.dart`); `gamePartnerNameProvider`; `GameRouteResume`; `retryFailedRelationshipRead`.
- Produces:

```dart
// P/game_account.dart
/// Who is signed in at the moment of the call. Overridden in tests.
final gamesSignedInNowProvider = Provider<String? Function()>(
  (ref) => () => ref.read(supabaseClientProvider).auth.currentUser?.id,
);

/// When the account signed in now is not the one the hub's reads were made
/// for, drops them: the account id, the relationship, the partner's name, the
/// games in progress and the live channel. Does nothing when they agree, or
/// when the account id was never read. Call after a frame, never in a build.
void followGamesAccount(WidgetRef ref);

/// Reads the partner's name again. The name on screen stays until the new one
/// is in.
void rereadGamePartnerName(WidgetRef ref);
```

`followGamesAccount` compares `ref.read(gamesSignedInNowProvider)()` with `currentUserIdProvider` only when `ref.exists(currentUserIdProvider)`; on a difference it invalidates `currentUserIdProvider`, `currentRelationshipIdProvider`, `gamePartnerNameProvider`, `activeGamesProvider` and `gameSessionEventsProvider`. The providers' shapes do not change, so every test that overrides them stands. The hub and the landing page call `followGamesAccount(ref)` in a post-frame callback of `initState` and first thing in `onRouteResumed`; `onRouteResumed` also calls `rereadGamePartnerName(ref)`, after the account check (a rename shows when the page is in front again, not after a restart).

- [ ] **Step 1: Write the failing tests.**

```dart
// TP/game_account_test.dart -- gamesSignedInNowProvider overridden by a function the test changes
testWidgets('the same account: nothing is read again', …);
// control for the next: the relationship read's call count does not move
testWidgets('another account signed in: the id, the relationship, the name and the games are read again', …);
// each read's count moved by one; the hub shows the second account's partner name and its game in progress
testWidgets('an account id never read is not created by the check', …);
testWidgets('the name is read again and the old one stays on screen until the new one is in', …);
// the name read held on a Completer made here: 'Play with Ama' still found; completed with 'Amara': found
// TP/games_hub_test.dart, in 'coming back to the hub'
testWidgets('a second account on the same phone sees its own games when the hub opens', …);   // Review Focus 18
testWidgets('a partner renamed while a game was open is named anew when the hub is in front again', …);
testWidgets('the account check never runs inside a build', …);                // no "setState() or markNeedsBuild() called during build"
// TP/game_landing_page_test.dart
testWidgets('a landing page opened by a second account reads for that account', …);
```

- [ ] **Step 2: Run and watch them fail,** then write `game_account.dart` (`dart format` it) and the two pages' calls.
- [ ] **Step 3: Run** `flutter test test/features/games test/core/ui` — Expected: all pass. The check now runs a frame after each of the two pages opens: an existing hub or landing test that counted reads, or fired a live event in the frame the page opened, is checked for where its event now lands, and the report says which tests were looked at.
- [ ] **Step 4: Commit.** `git commit -m "fix(games): the hub follows the account signed in, and reads the partner's name again when it is in front (platform phase 5, task 13)"`

**Review this task for:**
- An invalidate followed by a watch inside one build; the check running during a build.
- A provider's shape changed (an override in an existing test no longer applies).
- The name flashing to "your partner" during the re-read.

---

### Task 14: Settings, from one place

One platform function opens a game's settings. It keeps the navigator from the tap, so How to play still opens the rules when the screen that was under the sheet has gone; and the gear's Leave row says what leaving does in that game.

**Files:**
- Modify: `P/shell/game_leave.dart` (`GameLeaveScope`, `:12-31`); `P/shell/game_settings_sheet.dart`; the five scaffolds: `W/presentation/widgets/word_hunt_game_ui.dart:58-88`, `S/presentation/widgets/snakes_game_ui.dart:54-80`, `Q/presentation/widgets/thirty_six_game_ui.dart:72-84`, `TD/presentation/widgets/truth_or_dare_game_ui.dart:200-209`, `TT/presentation/widgets/this_or_that_game_ui.dart:149-156`; where each router builds its `GameLeaveScope` (`S/presentation/screens/snakes_game_screen.dart`, `W/presentation/screens/word_hunt_game_screen.dart`, `Q/presentation/screens/thirty_six_session_router_screen.dart`); `Q/presentation/thirty_six_end_journey.dart` (`:54`)
- Test: `TP/game_settings_sheet_test.dart`, `TP/game_leave_test.dart`; one test added to each game's shell or router test file

**Interfaces:**
- Consumes: `showGameHowToPlay`; `GameLeaveScope.maybeOf`; `TruthOrDareLeaveGame.maybeOf` (Truth or Dare's own scope, unchanged); Task 11's `WordHuntStrings.endThisHunt`.
- Produces:

```dart
// P/shell/game_leave.dart
class GameLeaveScope extends InheritedWidget {
  const GameLeaveScope({super.key, required this.onLeave, this.label, required super.child});
  /// What the gear's Leave row says here. Null: GameStrings.leaveGame.
  final String? label;
}

// P/shell/game_settings_sheet.dart
Future<void> showGameSettingsSheet(BuildContext context, {required GameDefinition definition,
    VoidCallback? onHowToPlay, VoidCallback? onReportProblem, VoidCallback? onLeaveGame, String? leaveLabel});
// GameSettingsSheet gains `final String? leaveLabel;`; the row's label is leaveLabel ?? GameStrings.leaveGame

/// Opens [definition]'s settings from a screen's gear.
///
/// Read at the tap, from [context]: the leave scope above the screen and the
/// navigator. [onLeaveGame] and [leaveLabel], when given, are used in place of
/// the scope's. How to play runs [onHowToPlay] (or opens the rules) while the
/// screen is still there; when the sheet has outlived its screen it opens the
/// rules from the navigator; when the navigator has gone too, nothing.
void openGameSettings(BuildContext context, {required GameDefinition definition,
    VoidCallback? onHowToPlay, VoidCallback? onLeaveGame, String? leaveLabel});

// Q/presentation/thirty_six_end_journey.dart
const String thirtySixEndJourneyLabel = 'End journey';     // the question's own button reads it too
```

In `openGameSettings` the navigator's `mounted` is checked before its `context` is read (Word Hunt's fix, `word_hunt_game_ui.dart:68-80`, is the model; it and Snakes and Ladders' copy are replaced by the call). Each scaffold's `onSettings` becomes one call:

| Scaffold | Call |
|---|---|
| Word Hunt, 36 Questions, This or That | `openGameSettings(context, definition: <the game>, onHowToPlay: onHowToPlay)` |
| Snakes and Ladders | `openGameSettings(context, definition: snakesGame)` |
| Truth or Dare | `openGameSettings(context, definition: truthOrDareGame, onHowToPlay: onHowToPlay, onLeaveGame: TruthOrDareLeaveGame.maybeOf(context)?.onLeave)` |

Each router's `GameLeaveScope` gains the label "The words" gives: Snakes and Ladders `SnakesStrings.endThisGame`; Word Hunt `WordHuntStrings.endThisHunt` on Start and `WordHuntStrings.stopLooking` on the hunt; 36 Questions `thirtySixEndJourneyLabel`. Truth or Dare's row stays "Leave game"; This or That has none.

**Tests that name the old label.** Before changing a label, `grep -rn "'Leave game'\|GameStrings.leaveGame" test` (58 hits at `a3851b0e`). A finder for the gear's row in a Word Hunt, Snakes and Ladders or 36 Questions test is re-pointed at that game's label, and nothing else in the test changes. Hits that are not the gear's row stay (This or That's wait has its own "Leave game" button; Truth or Dare keeps the label; the platform's own sheet tests keep the default). The report lists every hit as re-pointed or left, with the reason.

- [ ] **Step 1: Write the failing tests.**

```dart
// TP/game_settings_sheet_test.dart
testWidgets('the Leave row says Leave game unless it is told otherwise', …);
testWidgets('the Leave row says what the scope above the screen says', …);         // GameLeaveScope(label: 'End this hunt')
testWidgets('a leave and a label handed in are used in place of the scope\'s', …);
testWidgets('no scope and nothing handed in: no Leave row', …);                     // control: with a scope, it is found
testWidgets('How to play runs the screen\'s own handler while the screen is there', …);
testWidgets('the sheet outliving its screen: How to play opens the rules, and the screen\'s handler is not called', …);
// the screen under the sheet is replaced by another (a ValueNotifier the host switches); then How to play is tapped
testWidgets('the sheet outliving its navigator: How to play does nothing and throws nothing', …);
testWidgets('the scope is read at the tap, not when the screen was built', …);
// one per game, on its real scaffold (Review Focus 14):
testWidgets('How to play from a settings sheet that outlived its screen opens the rules', …);
// 36 Questions, Truth or Dare and This or That are new; Word Hunt's and Snakes and Ladders' existing tests of
// this stay as they are and must pass unedited
// one per game with a label:
testWidgets('the gear\'s Leave row says End this game / Stop looking / End this hunt / End journey', …);
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/platform/game_settings_sheet_test.dart` — Expected: compile failure on `openGameSettings`.
- [ ] **Step 3: Change the platform, then the five scaffolds and the three routers,** one game at a time, running that game's folder after each.
- [ ] **Step 4: Fit and look.** The settings sheet at 320×568 and 360×640 under both `fitThemes` with each game's label: nothing overflows, and the row is one line. Regenerate the settings sheet's pictures that show a Leave row (`flutter test --update-goldens` on the files that fail on a picture, and only those), open each, and say what was seen.
- [ ] **Step 5: Run** `flutter test test/features/games test/core/ui` — Expected: all pass. `grep -rn "showGameSettingsSheet(" lib/features/games` — Expected: its definition and the one call inside `openGameSettings`.
- [ ] **Step 6: Commit.** `git commit -m "feat(games): settings open from one place: How to play survives its screen in every game, and the Leave row says what leaving does (platform phase 5, task 14)"`

**Review this task for:**
- A handler run on a context that has gone; the navigator's context read before its `mounted`.
- The leave scope read when the screen was built instead of at the tap.
- Truth or Dare's Leave row lost (it has its own scope); a Leave row appearing in This or That.
- A test's finder re-pointed where the label did not change.

---

### Task 15: Small platform fixes

Four small things, each with its own test, each a line or two. Pictures change: regenerate and open them.

**Files:**
- Modify: `P/shell/game_scaffold.dart` (the title, `:83-98`); `P/shell/game_coach.dart` (the hand, `:416-428`); `P/shell/game_session_gate.dart` (a doc comment); `W/presentation/widgets/word_hunt_past_games_sheet.dart:173-175`
- Test: `TP/game_scaffold_test.dart`, `TP/game_coach_test.dart`, `TG/word_hunt/word_hunt_past_games_test.dart` (added)

**Interfaces:**
- Consumes: nothing new.
- Produces: nothing a later task reads by name.

1. **The header's title is one line.** The title `Text` has `maxLines: 1` and `softWrap: false` inside a `FittedBox(fit: BoxFit.scaleDown)`, inside the `Semantics(header: true)` it already has: a title too long for its space is drawn smaller, never wrapped or cut. Its style (20 px, weight 800, `GameTheme.onGround`) is unchanged, so a title that fits looks as it did. The subtitle is unchanged.
2. **The tutorial's hand stays inside the tutorial's own area.** Its place is `left = min(rect.right - 18, areaWidth - 36)` and `top = min(rect.bottom - 18, areaHeight - 36)`, neither below 0, where the area is the size the coach lays itself out in. A target away from the edges keeps the hand exactly where it was.
3. **Word Hunt's Past games time stays on one line:** `MyDateFormat.toTime(local).replaceAll(' ', ' ')`, as `S/presentation/widgets/snakes_past_games_sheet.dart:174` does. The row's label reads the same.
4. **The gate says why it reads twice.** Added to `GameSessionGate`'s doc comment, as its own paragraph: "The first opening of a session reads twice, on purpose: once when the gate opens, and once when the live channel reports that it has subscribed. The second read closes a gap: a move made between the first read and the subscription would otherwise be missed until the next event." No code changes in that file.

No sentence of any game changes in this task: This or That's "both of you" sentences stay as they are (decision 33).

- [ ] **Step 1: Search before changing.** `grep -rn "maxLines: 2\|two lines" test/features/games/platform` — the report gives the output; a test that pins the title's two lines is re-pointed in this task, by name.
- [ ] **Step 2: Write the failing tests.**

```dart
// TP/game_scaffold_test.dart
testWidgets('a long title at 320 wide is one line, whole, and smaller', …);
// 'Snakes and Ladders' at 320x568: the title's painted height is one line's; its text is not cut
// (no ellipsis in the paragraph); its painted width is no more than the space between the two buttons
testWidgets('a short title is drawn at its own size', …);                  // 'Word Hunt': 20 px, as before (the control)
testWidgets('the title is still a header for a screen reader, and reads whole', …);
// TP/game_coach_test.dart
testWidgets('the hand is whole on screen when its target sits at the bottom edge', …);
// 320x568, a target whose bottom is 6 px from the bottom: the hand's rect is inside the screen
testWidgets('the hand is whole on screen when its target sits at the right edge', …);
testWidgets('a target away from the edges keeps the hand 18 px inside its corner', …);     // the control: unchanged
// word_hunt_past_games_test.dart
testWidgets('a past hunt\'s time never splits before AM or PM', …);
// the row's text holds ' ' between the time and its AM/PM; at 320 wide the row's date is one line
```

- [ ] **Step 3: Run and watch them fail,** then make the four changes. No new file.
- [ ] **Step 4: Pictures.** Every picture that shows a header or the tutorial's hand may change. Run `flutter test test/features/games test/core/ui` and list the picture tests that fail; for each, look at the failure image, regenerate that file's pictures (`flutter test --update-goldens <file>`), and **open** the new ones. Expected: only titles that wrapped before (Snakes and Ladders at 320 wide) and hands that were cut differ. A picture that changed anywhere else is a defect, not a regeneration. The report lists each changed picture and what was seen.
- [ ] **Step 5: Run** `flutter test test/features/games test/core/ui` — Expected: all pass. `flutter test test/features/chat test/architecture test/accessibility` — Expected: the three known failures only (nothing outside Games was edited; the suite is run because the scaffold is under every game).
- [ ] **Step 6: Commit.** `git commit -m "fix(games): the header's title on one line; the tutorial's hand whole on a small phone; a past hunt's time on one line (platform phase 5, task 15)"`

**Review this task for:**
- A title cut with an ellipsis, or shrunk when it would have fitted.
- A picture regenerated without being opened; a picture that changed for a reason other than the two named.
- A sentence of any game changed.

---

### Task 16: Sound

The card's turn gets its sound; a result celebrates once and only when it was reached by playing; Snakes and Ladders stops bursting on return and stops sounding "your turn" after the replay on opening.

**Files:**
- Modify: `tool/generate_truth_or_dare_sounds.dart`; `P/shell/game_complete_screen.dart`; the five result screens and the routers that build them (`S/…/snakes_result_screen.dart:137` from `snakes_game_screen.dart:146`; `W/…/word_hunt_result_screen.dart:139` from `word_hunt_game_screen.dart:143`; `TT/…/end_screen.dart:45` from `this_or_that_session_router_screen.dart:606`; `TD/…/truth_or_dare_end_screen.dart:70` from `truth_or_dare_session_router_screen.dart:594`; `Q/…/thirty_six_chapter_completion_screen.dart:331` from `thirty_six_session_router_screen.dart:127`); `Q/…/thirty_six_journey_completion_screen.dart:97`; `S/presentation/widgets/snakes_move_player.dart` (`:116-121`); `S/presentation/screens/snakes_play_screen.dart` (`:261-268`)
- Create: `assets/sounds/game_card_flip.wav` (written by the tool)
- Test: `TP/game_feedback_test.dart`, `TP/game_complete_test.dart`; `TG/snakes_and_ladders/snakes_move_player_test.dart`, `snakes_play_test.dart`; one test added to each game's end or router test file

**Interfaces:**
- Consumes: `GameFeedback.sounds`; `FakeSoundService` (`lib/core/ui/feedback/sound_service.dart:58-68`, read, not edited).
- Produces:

```dart
// P/shell/game_complete_screen.dart
/// Remembers, for one session's route, whether its game was seen before it
/// finished, and lets that ending be celebrated once.
class GameEndWitness {
  /// Told of every reading the route draws: whether the game is over in it.
  void note({required bool finished});
  /// True once, and only when the game was noted unfinished before finished.
  bool takeCelebration();
}

// GameCompleteScreen gains
this.witness,                    // GameEndWitness?
/// Null: the completion sound plays when the screen arrives, as before.
/// Given: it plays only when [GameEndWitness.takeCelebration] says so.
final GameEndWitness? witness;
```

`GameCompleteScreen` asks `widget.witness?.takeCelebration() ?? true` in the post-frame callback it already has (`:64-72`), and fires `GameEvent.complete` only on true. Each of the five result screens gains `this.witness` and hands it on. Each router holds one `GameEndWitness` per session (a new one when the session or the account changes), calls `note(finished: …)` with every reading at the point where it decides which screen to draw — `finished` is "the game reads as completed" — and hands the witness to the result screen. `ThirtySixJourneyCompletionScreen` is built by the route, not a router: it hands `GameCompleteScreen` a fresh `GameEndWitness()`, which never celebrates (decision 30).

**The flip clip.** One `_write` call added to the tool's `main`, after the answer clip, with the tool's own helpers:

```dart
  // The card beginning to turn: a short, dry double tick, quieter than
  // either landing sound, so the truth or the dare that follows is the event.
  _write('game_card_flip.wav', 0.16, (t, duration) {
    final first = _note(t, 0, 0.05, 1174.66);
    final second = _note(t, 0.05, 0.09, 880.0);
    return 0.18 * (first + second) * _envelope(t, duration, 0.003, 0.08);
  });
```

Run `dart run tool/generate_truth_or_dare_sounds.dart`. `git status --short assets/sounds` — Expected: one new file, and the three clips the tool also writes unchanged (it is deterministic). If one of them shows as modified, restore it (`git checkout -- assets/sounds/<file>`) and say so. `assets/sounds/` is already declared in `pubspec.yaml:269`.

**Snakes and Ladders.** In `_advance`, a frame that crosses several squares fires one step: the `while` becomes `if (_stepped < frame.stepsDone) { _stepped = frame.stepsDone; _fire(GameEvent.step); … }`. The roll, the climb and the slide still fire once each. In the play screen, the your-turn sound is not fired when the move that just ended was begun by the screen's opening consideration (`_consider(reading, opening: true)`): the screen keeps whether the move in play began at opening, and `_moveEnded` reads it.

- [ ] **Step 1: Write the failing tests.**

```dart
// TP/game_feedback_test.dart
test('every clip an event plays has a file on disk', …);
// GameFeedback.sounds.values.toSet() (asserted non-empty); each clip's path is read from the 'AppSound.x: 'sounds/…''
// lines of lib/core/ui/feedback/sound_service.dart (a clip with no line fails); File('assets/$path').existsSync()
// TP/game_complete_test.dart
testWidgets('with no witness the completion sounds once when the screen arrives', …);     // as today
testWidgets('a witness that saw the game unfinished: one completion sound', …);
testWidgets('a witness that only ever saw it finished: silent', …);                       // an old result
testWidgets('the screen built again with the same witness is silent', …);                 // after an error and Try again
test('a witness celebrates once', …);                       // note(false), note(true): true, then false
test('a witness told finished first never celebrates, whatever it is told later', …);
// one per game, through its real router (Review Focus 17):
testWidgets('a finished game opened later is silent; played to its end with the route open, it sounds once', …);
// FakeSoundService.played counts AppSound.gameComplete: 0, then (a second scenario) 1
// 36 Questions also:
testWidgets('Chapter 3\'s end sounds once: the chapter\'s, and the journey\'s screen is silent', …);
// snakes_move_player_test.dart -- the test at :345 is re-pointed (decision 31): its name becomes
// 'a slow frame that passes three squares steps once, and a frame on a boundary steps once', and its numbers:
// after the three-square frame 1 step; after the boundary frame 2; after the same moment twice more 2;
// at the end fired == [roll, step, step, step]. Mutation: the while restored -> 3 after the first frame.
testWidgets('a slow frame that also lands the die and reaches a ladder fires a roll, one step and a climb', …);
// snakes_play_test.dart
testWidgets('opening a game after the partner rolled replays their move and does not sound your turn', …);
testWidgets('the partner rolling while my board is open sounds my turn once', …);         // the control (add it if no test asserts it)
```

- [ ] **Step 2: Run and watch them fail.** `flutter test test/features/games/platform/game_feedback_test.dart` — Expected: the on-disk test fails on `game_card_flip.wav`.
- [ ] **Step 3: The clip, then the witness, then Snakes and Ladders,** running after each: the platform folder; each game's folder; Snakes and Ladders' folder. An existing Snakes and Ladders test that counted one step per square across frames longer than a square's 90 ms is re-pointed to pump square by square, and listed in the report with its name; no other assertion changes.
- [ ] **Step 4: Run** `flutter test test/features/games test/core/ui` — Expected: all pass. `flutter test test/features/chat test/architecture test/accessibility` — Expected: the three known failures only. `git status --short tool assets` — Expected: the tool modified, one new `.wav`.
- [ ] **Step 5: Commit.** `git commit -m "feat(games): the card's turn has its sound; a result celebrates once, and only when it was reached by playing; Snakes and Ladders steps once a frame and keeps quiet after its opening replay (platform phase 5, task 16)"`

**Review this task for:**
- A result reached by playing that is now silent (the witness never told "unfinished", or made anew on each build).
- A witness consumed in a build instead of in the screen's one callback.
- A roll, a climb or a slide lost with the extra steps.
- A committed clip that the tool does not reproduce.

---

### Task 17: The old picker sheet goes

The sheet has no way in since Task 7. Its tests guard behaviour; each is mapped below. The tile and its theme, used by nothing else, go with it.

**Files:**
- Delete: `sheet` (`G/presentation/widgets/chat_games_sheet.dart`), `G/presentation/widgets/game_grid_tile.dart`, `G/presentation/widgets/game_hub_theme.dart`; `TG/chat_games_sheet_test.dart`
- Test: `TP/games_hub_test.dart`, `TP/game_registry_test.dart` (added); `TG/game_invite_allowlist_test.dart`, `TG/game_sessions_realtime_test.dart`, `TG/love_map_routing_test.dart`, `TG/snakes_and_ladders/snakes_kept_test.dart` (what each still reads of the sheet, re-pointed)
- Outside Games, in the same commit: `test/accessibility/large_text_test.dart` (`:8`, `:76-92`); `test/architecture/text_scale_routes_test.dart` (`:222-230`)

**Every reader of the three files at the start of this task** (after Task 7; confirm with `grep -rn "chat_games_sheet\|game_grid_tile\|game_hub_theme\|ChatGamesSheet\|GameGridTile\|GameHubTheme" lib test`): in `lib/`, the three files themselves and two comments (`lib/app/text_scale_policy.dart:26-27`, `lib/core/ui/neon/neon_tokens.dart:17`: not on the list, left). In `test/`: `TG/chat_games_sheet_test.dart`; the source readers named above; `test/accessibility/large_text_test.dart`; `test/accessibility/w10/in_chat_games_large_text_test.dart:180` (the tile's path as a string inside a unit test of `newOrWorse`: it reads no file, and stays); `test/architecture/text_scale_routes_test.dart:226` (it reads the tile's FILE to find its class: it would throw once the file is gone). No route names any of them.

**The old tests, each with its successor.** Delete `TG/chat_games_sheet_test.dart` only once every line is green.

| Old test (`TG/chat_games_sheet_test.dart`) | Lives on as |
|---|---|
| `:43` every launchable destination is reachable from the catalogue | `TP/game_registry_test.dart` "every destination is a registered game, a prototype, or has no screens" (new: `ChatGameDestination.values`, asserted non-empty; each has a `GameDefinition` for its type, or is one of the two prototypes, or is `neverHaveIEver`) |
| `:60` the three session games are present | `TP/games_hub_test.dart:249` "a coming-soon game is labelled and takes no taps" |
| `:67` an unbuilt game is marked coming soon, not silently routed | `TP/games_hub_test.dart:249`, `:410` |
| `:79` every game that is NOT coming soon is genuinely reachable | `TP/games_hub_test.dart:239` "a launch game opens its landing page", `:424` |
| `:93` a coming-soon row is inert and labelled | `TP/games_hub_test.dart:249` |
| `:119` a built game still selects | `TP/games_hub_test.dart:239` |
| `:150` an active game is listed and resumes on tap | `TP/games_hub_test.dart:277`, `:299`, `:322`, `:346` |
| `:195` a completed game is shown but is not tappable | **Retired by design:** the hub lists no finished games; each launch game has "See the last game" or Past games. Written in the report. |
| `:231` a completed Paint Ball game opens its recap | **Retired, no successor** (decision 7): with the sheet gone a finished Paint Ball game has no way in until the game returns. Written in the report and under "For the owner". |
| `:265` neither section appears when both lists are empty | `TP/games_hub_test.dart:503` "In play is not shown when nothing is in progress" |
| `:277` searching hides the in-progress section | **Retired by design:** the hub has no search. |
| `:302` every game_type that can reach game_sessions resumes somewhere | `TP/games_hub_test.dart` "every game type the server can make opens from an In play row" (new: every type in `kInvitableGameTypes`, asserted non-empty, as an In play row; the tap opens that game's session route, its controller, or the legacy opener — never nothing) |
| `TG/game_sessions_realtime_test.dart:60-80` "the games sheet watches the events provider" (it reads the sheet's source) | The same test, re-pointed and renamed "the hub listens to the events provider": `P/shell/games_hub_screen.dart` holds `gameSessionEventsProvider` inside a `ref.listen`; by behaviour, `TP/games_hub_test.dart:521` "says whose turn it is, live" |
| the sheet grows with large text (spec §3.3; `test/accessibility/large_text_test.dart:76-92`, two tile tests) | `TP/games_hub_test.dart:584` "the largest text size scrolls and does not overflow", `:604` "at the largest text size cards go one to a row…", `:690` "every card can be activated by a screen reader" |

**Outside Games:** in `test/accessibility/large_text_test.dart` the import at `:8` and the two tile tests at `:76-92` are removed (their successors are in the last row). In `test/architecture/text_scale_routes_test.dart:222-230` the sample import becomes `"import 'package:attune/features/games/presentation/widgets/game_icon.dart' show GameIcon;"` and the expectation `contains('GameIcon')`: the test keeps what it names (an import with `show` is still read), on a file that exists.

- [ ] **Step 1: Record the before.** `flutter test test/features/chat test/architecture test/accessibility --reporter failures-only > WS/task-17-outside-before.log 2>&1`.
- [ ] **Step 2: Write the two new successor tests** and see them pass (they describe the hub as it is).
- [ ] **Step 3: Check each line of the table against a green test,** by file and line, into the report. For three of the successors, break the behaviour (make a coming-soon card tappable; drop an In play row's tap; remove a registered game's definition) and see the successor fail; say which line was changed and restored.
- [ ] **Step 4: Re-point the source readers** (each now looks only in `P/game_destinations.dart` or drops its sheet assertion with a successor named here: `love_map_routing_test`'s `ChatGameDestination.loveMap`, `snakes_kept_test`'s `snakesAndLadders` entry, the allowlist and realtime tests' reads). Then delete the four files and edit the two tests outside Games.
- [ ] **Step 5: Run** `flutter analyze lib test/features/games test/accessibility test/architecture` — Expected: no "target of URI doesn't exist", no new issue. `flutter test test/features/games test/core/ui` — Expected: all pass; the count is lower by the sheet's 12 and higher by the 2 new. The command of Step 1 — Expected: 2 fewer passing (the tile tests), the same three failures.
- [ ] **Step 6: Commit.** `git commit -m "refactor(games): the old picker sheet, its tile and its theme are removed; each of its tests lives on in the hub's (platform phase 5, task 17)"`

**Review this task for:**
- A successor that does not fail when the behaviour it names is broken.
- A reader of a deleted file left behind (run the grep yourself).
- `round_handoff.dart`, `game_icon.dart`, `game_palette.dart`, `game_trail_line.dart` or anything of Paint Ball touched.
- The accessibility test's cap check weakened beyond the two tile tests.

---

### Task 18: The old hubs, lobbies and their routes go

Onboarding's way into This or That is the landing page. Six routes nothing opens are removed from the router with their screens. Four comments in the router are corrected.

**Regression risk, stated:** `router` is the owner's working file on `main` and every Games route in it is pinned by a hash of its source. This task removes six whole `GoRoute` blocks, six constants and six imports, and rewrites four comments (two of them inside a block, so two hashes are recomputed). It is NOT changing: any other route's block, path, name or builder; the six 36 Questions doors (`router:1049-1177`), the entry route (`thirtySixQuestions`), the two reveal routes; the redirect logic; anything of Paint Ball, the session games or the prototypes.

**Files:**
- Modify: `router`; `lib/features/onboarding/presentation/screens/ask2_flow.dart:215`
- Delete: `TT/presentation/screens/this_or_that_games_hub_screen.dart`, `tone_selector_screen.dart`, `custom_question_list_screen.dart`, `custom_question_create_screen.dart`; `TD/presentation/screens/truth_or_dare_game_screen.dart`, `truth_or_dare_tone_selector_screen.dart`; `TG/tone_selector_navigation_test.dart`
- Test: `TP/game_destinations_test.dart` (added); `TG/community_entry_test.dart`, `TG/this_or_that_question_ui_test.dart` (one test and one import)
- Outside Games, in the same commit: `untouched`; `test/app/routing/app_router_sign_in_test.dart`; `test/architecture/text_scale_routes_test.dart`

**In `router`:**

| Remove | Where today |
|---|---|
| The blocks `truthOrDareGame`, `truthOrDareToneSelector` | `:1207-1216` |
| The blocks `thisOrThatGamesHub`, `thisOrThatToneSelector` | `:1364-1373` |
| The blocks `customQuestionList`, `customQuestionCreate` | `:1413-1422` |
| `RouteNames.truthOrDareGame`, `truthOrDareToneSelector`, `thisOrThatGamesHub`, `thisOrThatToneSelector`, `customQuestionList`, `customQuestionCreate` | `:329`, `:330`, `:341`, `:342`, `:344`, `:345` |
| The imports of the six screens | `:93`, `:96`, `:101`, `:102`, `:107`, `:109` |

Each removed route has no pusher left in `lib/` once onboarding is re-pointed: `truthOrDareGame` and `customQuestionList` have none today; `truthOrDareToneSelector` is pushed only by `truth_or_dare_game_screen.dart:59`, `thisOrThatToneSelector` only by `this_or_that_games_hub_screen.dart:85`, `customQuestionCreate` only by `custom_question_list_screen.dart:51`, `:91` — each by a screen deleted here. The routed pair in use is `thisOrThatCustomList` / `thisOrThatCustomCreate`, which stays.

| Comment | Today | Becomes |
|---|---|---|
| `router:1815-1818`, above `snakesGame` (not hashed) | "One Snakes route, not two. The lobby … lands on the board, which resolves the session itself." | `// One Snakes and Ladders route: the game's session route. A chat card,` / `// the hub and the landing page open it with ?session=. Opened with none,` / `// it shows the couple's open game or puts the landing page in its place;` / `// it never starts a game.` |
| `router:1826-1827`, inside `snakesGame` (**hashed**) | "Set by a tap on a chat card. Absent when the picker opened this, in which case the screen finds or starts the game." | `// The session to show. Absent: the screen looks for the couple's open` / `// game, and never starts one.` |
| `router:1852-1854`, above `wordHuntGame` (not hashed) | "One Word Hunt route, as with Snakes. The lobby is gone …" | `// One Word Hunt route, as with Snakes and Ladders: the game's session` / `// route, opened with ?session=. With none it shows the open hunt or the` / `// landing page, and never starts one.` |
| `router:1320-1323`, inside `thirtySixQuestions` (**hashed**) | "Resume-or-start. The chat sheet has no journey id …" | `// The old way into 36 Questions, kept for a stale link: the screen` / `// replaces itself with the game's landing page and creates nothing.` |

**In `ask2_flow.dart:215`:** `onThisOrThat: () => context.push(RouteNames.thisOrThatGamesHub),` becomes `onThisOrThat: () => context.pushNamed('gameLanding', pathParameters: const {'gameType': 'this_or_that'}),`. The Love Map line above it is unchanged. The file is not reformatted.

**What the tests outside Games pin, and how each line moves:**

| Test | Becomes |
|---|---|
| `untouched:17-60` (`_gamesRoutes`) | The six entries go. 36 entries. |
| `untouched:63-148` (`_gamesRouteSource`) | The six entries go; `snakesGame` and `thirtySixQuestions` get the hash of their new source. Take both from the test's own failure output, then check with `git diff a3851b0e -- lib/app/routing/app_router.dart` that inside those two blocks only the comment lines changed. |
| `test/app/routing/app_router_sign_in_test.dart:164`, `:165`, `:175`, `:176`, `:182`, `:183` | The six paths go from the list. |
| `test/architecture/text_scale_routes_test.dart:207-209` | The router has 42 Games routes at `a3851b0e` (print `gamesRouteNames.length` once to confirm) and 36 after: the test's name becomes "the Games routes are found (36 today)" and its floor `greaterThanOrEqualTo(36)`. |

**The old tests, each with its successor:**

| Old test | Lives on as |
|---|---|
| `TG/tone_selector_navigation_test.dart`, both: a tone selector starts its session through the router, never an imperative replace on a page route | `TG/this_or_that/start_this_or_that_test.dart:72` and `TG/truth_or_dare/start_truth_or_dare_test.dart:87` "starts a game in the tone asked for and returns its id", with the controller test of each game that asserts Play opens the session route by name (name it by file and line in the report; if a game has none, write "Play in a tone opens the session router by name" in its `*_controller_test.dart` first). The old screens are the only code that could replace a page imperatively; a scan in `TP/game_destinations_test.dart` holds that no file under `TT/` or `TD/` calls `Navigator.…pushReplacement(`. |
| `TG/this_or_that_question_ui_test.dart:948-967` "tone selection has no overflow on a phone viewport" | A fit test of This or That's landing page with its five tone rows at 320×568 and 360×640 under both `fitThemes`, finding "Connecting" and "Intimate": name the existing one by file and line, or write it in `TG/this_or_that/this_or_that_game_test.dart` first. The import at `:22` goes with the test. |
| `TG/community_entry_test.dart:22-43` "the games that have questions offer a community entry" | The same test, re-pointed: its two old screens become `TT/this_or_that_game.dart` and `TD/truth_or_dare_game.dart`, each containing `'communityFeed'`, as its 36 Questions line already does. |

- [ ] **Step 1: Record the before.** `flutter test test/features/chat test/architecture test/accessibility --reporter failures-only > WS/task-18-outside-before.log 2>&1`; `flutter test test/app test/features/onboarding > WS/task-18-app-before.log 2>&1` — record both counts and any failure that is there before this task.
- [ ] **Step 2: Write the failing tests.**

```dart
// TP/game_destinations_test.dart
test('onboarding\'s way into This or That is its landing page', …);        // Review Focus 9
// ask2_flow.dart: contains "pushNamed('gameLanding'" with 'this_or_that' on the onThisOrThat line, and no 'thisOrThatGamesHub'
test('no pusher is left for a removed route', …);                           // Review Focus 10
// every .dart under lib/ (non-empty): none of 'thisOrThatGamesHub', 'thisOrThatToneSelector', 'customQuestionList',
// 'customQuestionCreate', 'truthOrDareGame' as a quoted route name or RouteNames member, 'truthOrDareToneSelector'.
// (The GameDefinition variable `truthOrDareGame` is not a route name: the scan looks for "'truthOrDareGame'" and
// 'RouteNames.truthOrDareGame'.) Control: the scan finds "'thisOrThatSessionRouter'".
test('the doors that stay are still registered', …);
// createAppRouter: the six older 36 Questions routes, thirtySixQuestions, truthReveal, dareReveal,
// thisOrThatCustomList and thisOrThatCustomCreate each resolve by name
test('the old 36 Questions push still has its door', …);                    // tapcfg's case pushes thirtySixChapterInvitation, registered
test('no This or That or Truth or Dare screen replaces a page imperatively', …);
```

- [ ] **Step 3: Run and watch them fail,** then close the successor table: each line green, by file and line, into the report.
- [ ] **Step 4: Edit `ask2_flow.dart` and `router` by hand; delete the six screens and the old test; edit the three tests outside Games.**
- [ ] **Step 5: Run,** one at a time. `flutter analyze lib test/features/games test/architecture test/app` — Expected: no "target of URI doesn't exist", no undefined name, no new issue. `flutter test test/architecture/games_untouched_test.dart` — Expected: pass, with the two new hashes. `flutter test test/features/games test/core/ui` — Expected: all pass. The two commands of Step 1 — Expected: the same failures as before and no other. `git diff --stat a3851b0e -- lib/app lib/features/onboarding` — Expected: two files; in `app_router.dart` deletions only, but for the four comments.
- [ ] **Step 6: Commit.** `git commit -m "refactor(games): the old This or That hub, both old tone screens, the old Truth or Dare lobby and two unreached question screens are removed with their routes; onboarding opens This or That's landing page (platform phase 5, task 18)"`

**Review this task for:**
- A route block changed that is not one of the six removed or the two re-commented (compare every other hash in `untouched` with `a3851b0e`).
- A hash updated without looking at what changed in its block.
- A deleted screen something still reaches: a push by name, a deep link, a notification.
- A successor that does not hold what its old test held.

---

### Task 19: Unread code and stale documents

No player sees this. Code with no reader goes; three documents say they describe the old screens.

The three documents are under `lib/architecture/`, outside Games. The owner approved them for this task (2026-11-29; decision 41): only the lines Step 4 names.

**Files:**
- Delete: `Q/presentation/screens/thirty_six_journey_history_screen.dart`
- Modify: `Q/presentation/providers/thirty_six_question_providers.dart`; `S/models/snakes_models.dart`; `W/models/word_hunt_models.dart`; `TD/` (see below); `lib/architecture/GAMES.md`, `lib/architecture/SNAKES_AND_LADDERS_SPEC.md`, `lib/architecture/WORD_HUNT_GAME_SPEC.md`
- Test: none added; the whole suite and the analyzer are the check

**The rule:** a name goes only when `grep -rn "\b<name>\b" lib test` shows its declaration alone. The report gives each grep's output. A name with any reader stays, and the report says which.

| Candidate | Checked at `a3851b0e` |
|---|---|
| `ThirtySixJourneyHistoryScreen` (the file, 278 lines) | No reader. Goes. |
| `chapterReflectionProvider`, `journeyReflectionProvider`, `generateChapterReflectionProvider`, `generateJourneyReflectionProvider`, `isChapterActiveProvider` (`thirty_six_question_providers.dart:141-…`) | One hit each: the declaration. Go. |
| `activeThirtySixJourneyProvider` (`:50-59`) | Two hits: the declaration and one `ref.invalidate(activeThirtySixJourneyProvider);` at `:118`. Nothing reads it. It goes with that line. |
| `SnakesSession.isInitiator` (`snakes_models.dart:149`), `SnakesSession.copyWith` (`:160-…`) | No caller (`copyWith` has no call on a `SnakesSession`: check with `grep -rn "copyWith(" lib/features/games/snakes_and_ladders test/features/games/snakes_and_ladders`). Go. |
| `SnakesSession.lastTurn` (`:158`) | **Stays:** `TG/snakes_and_ladders/snakes_fakes_test.dart:94`, `:580` read it. |
| `WordHuntSession.isWaitingForPartner` (`word_hunt_models.dart:144`) | No caller. Goes. |
| `WordHuntSession.userA`, `userB` | **Stay:** `TG/word_hunt/word_hunt_fakes_test.dart:29-30` reads them. |
| Truth or Dare's `_roundAnswer`, `randomTypeProvider`, `partnerIdProvider`, `hasAnswered` (phase 3a's notes) | One hit each at `a3851b0e`. Each goes if its grep still shows the declaration alone. `customQuestionId` has readers and stays. |

- [ ] **Step 1: Run each grep; write the outputs to `WS/task-19-greps.txt`.**
- [ ] **Step 2: Delete what the rule allows.** Imports left unused by a deletion go with it.
- [ ] **Step 3: Run** `flutter analyze lib/features/games test/features/games` — Expected: `23 issues found.` or fewer, none new. `flutter test test/features/games test/core/ui` — Expected: all pass, the count unchanged.
- [ ] **Step 4: The documents.** `lib/architecture/GAMES.md:28-45`: the table's status column is brought to what a player can do — This or That, Truth or Dare, 36 Questions, Word Hunt, Snakes and Ladders "launch, on the games shell"; Mirror, Sliding Scale, Scenario, Love Map and Paint Ball "coming soon: listed, not startable; a game in progress still opens"; the prototypes and Never Have I Ever as they are; and one paragraph under it: "The launch games are specified by the platform design (`docs/superpowers/specs/2026-11-19-games-platform-design.md`) and the phase plans under `docs/superpowers/plans/`; where this document and those differ, those are right." At the top of `SNAKES_AND_LADDERS_SPEC.md` and of `WORD_HUNT_GAME_SPEC.md`, one block quote: "**The screens described here were replaced in November 2026.** The server contract in this document stands. For the screens, the words and the rules of play as built, see `docs/superpowers/plans/2026-11-28-games-platform-phase-4b-snakes-and-ladders.md`" (for Word Hunt: `…/2026-11-27-games-platform-phase-4a-word-hunt.md`). Nothing else in the three files. `git diff --stat a3851b0e -- lib/architecture` — Expected: three files.
- [ ] **Step 5: Commit.** `git commit -m "chore(games): code nothing reads is removed; the three architecture documents point at the plans that describe the games as built (platform phase 5, task 19)"`

**Review this task for:**
- A deleted name that a test, a `part` file or a string-built lookup still reads.
- A document edited beyond the lines named.

---

### Task 20: The user manual

Outside Games, and done last so it describes what was built. **This is the one task whose sentences are not given word for word** (decision 36): the implementer drafts them inside the facts and rules below, and the report prints every new or changed sentence for the owner to read.

**Regression risk, stated:** `manual_documentation_registry.dart` is edited by the owner on `main` (uncommitted manual work is recorded there); expect to merge it by hand. This task changes in it: the list in `initialize()` (`:149-192`: Paint Ball's line out, two lines in) and the `games` case of `getRelatedModuleIds` (`:113-114`). Nothing else.

**Files:**
- Modify: `lib/app/documentations/user_manual/data/games_docs.dart`, `truth_or_dare_docs.dart`, `this_or_that_docs.dart`, `thirty_six_questions_docs.dart`, `manual_documentation_registry.dart`
- Create: `lib/app/documentations/user_manual/data/word_hunt_docs.dart` (`WordHuntDocs`, id `wordHunt`, order 17), `snakes_and_ladders_docs.dart` (`SnakesAndLaddersDocs`, id `snakesAndLadders`, order 18), each in the shape of `truth_or_dare_docs.dart`
- Not changed: `paint_ball_docs.dart` (the file stays; its topic leaves the list while the game is coming soon: nobody reads about a feature they cannot find, `manual_documentation_registry.dart:42-45`)
- Test: `test/app/documentations/documentation_registry_related_modules_test.dart` (its first test); the guard `test/app/documentations/manual_content_guard_test.dart` runs unedited

**The facts a sentence may state.** Only what one of these says: the "What changed for a player" lists (`docs/superpowers/plans/2026-11-19-games-platform-phase-2.md:1013-1023`; `2026-11-23-…-3a-truth-or-dare.md:537-549`; `2026-11-24-…-3b-thirty-six-questions.md:1244-1259`; `2026-11-27-…-4a-word-hunt.md:1436-1462`; `2026-11-28-…-4b-snakes-and-ladders.md:1804-1821`); this plan's "The push, as the server will queue it", "The tap", "Whose move, as the server will say it", "The words" and decisions; each game's strings file and `howToPlay`. A fact found in none of them is left out and listed in the report.

**What each topic must say, and stop saying:**

| Topic | Must say | Must no longer say |
|---|---|---|
| `games` | There are five games, named; the others are coming soon. The games button in chat opens Games; In play lists the games in progress and, where the app knows it, says whose move it is. Each game has its own page: one button (Play, Join, Your turn, Waiting for your partner, Play again), rows under it, and "?" for how to play. Play makes the invitation, and a card appears in the chat. The gear holds Sound effects and Vibration, kept on this phone. What leaving does differs by game, and each game's topic says. Notifications: when it becomes your move, when your partner joins and when a game finishes, about a minute after it happens and not if you played in the meantime; none when a game is left or lapses; they wait for the morning during quiet hours unless the game is being played; they say the game's name and nothing about answers or who did what; tapping one opens that game; how to turn pushes off. | "Three games" (`:52-60`); choose a game, pick a tone, send an invite, and the partner asking for a gentler tone (`:105-110`); a remind button for every game (`:130-133`); a game ending after a day idle, as one rule for all (`:146-150`); a history in the hub that can be hidden (`:154-158`, `:208-214`). |
| `truthOrDare` | The landing page's tones and Your prompts; a card turns to a truth or a dare; only the player whose card it is answers, and the other reads it and taps Next; the swap rules as phase 3a's list gives them; the result names whoever answered; Leave game asks first. | One skip "per session", never shown (`:84-94`, `:172-182`), unless phase 3a's list says exactly that. |
| `thisOrThat` | The five tones and the Intimate question; both pick, then the reveal; who picks the next deck; Send a reminder: only here, two hours after your pick, once in four hours, and it arrives as a notification; Your questions; Past games. | Anything of the old hub or the old tone screen. |
| `thirtySixQuestions` | Three chapters of twelve; the invitation and joining; answering, waiting and the reveal; the two skips a chapter are shared by the couple and a question cannot be skipped once your partner has answered it; Your journey and the chapters' answers; End journey asks first and ends it for the couple. | Skip freely (`:86-90`, `:167-170`). |
| `wordHunt` (new) | From phase 4a's list: what a hunt is; each hunts alone against the same clock; Start; Stop looking stops your own looking; a hunt nobody has started can be ended for the couple (this plan, Task 11); the result; Past games. | — |
| `snakesAndLadders` (new) | From phase 4b's list: the board; a roll; the partner's move replays; exact number for 100; who reached 100, never won or lost; End this game ends it for the couple; Past games. | — |

**The rules for a sentence:** second person, plain words, as the existing topics are written. The partner is "your partner". No won, lost or beat. No number of hours or rounds that the sources above do not give. No `[DRAFT]`. Balanced `**`. Every section and FAQ id unique across the manual (the guard checks). Dates and times are not formatted in the manual.

**In the registry:** `PaintBallDocs(),` leaves the list; `WordHuntDocs(),` and `SnakesAndLaddersDocs(),` go in directly after `ThirtySixQuestionsDocs(),`. The `games` case returns `const ['thisOrThat', 'truthOrDare', 'thirtySixQuestions', 'wordHunt', 'snakesAndLadders']`.

- [ ] **Step 1: Record the before.** `flutter test test/app/documentations > WS/task-20-docs-before.log 2>&1`.
- [ ] **Step 2: Re-point the pinned test first.** In `documentation_registry_related_modules_test.dart`, "returns the 3 games for "games"" becomes "returns the five games for "games"" with the list above. Add, in the same file: "Word Hunt and Snakes and Ladders are topics, and Paint Ball is not listed while it is coming soon" (`getAllModules()` holds the two ids and not `paintBall`). See both fail.
- [ ] **Step 3: Write the two new topics and rewrite the four,** then the registry's two places. `dart format` the two new files only.
- [ ] **Step 4: Run** the command of Step 1 — Expected: all pass, the guard included (at least 33 topics: 37 now). `flutter analyze lib/app/documentations` — Expected: no issue. `flutter test test/features/games test/core/ui` — Expected: all pass (nothing in Games changed). `grep -rn "Three games\|\[DRAFT\]" lib/app/documentations/user_manual/data/{games,truth_or_dare,this_or_that,thirty_six_questions,word_hunt,snakes_and_ladders}_docs.dart` — Expected: no output.
- [ ] **Step 5: Report every new or changed sentence,** topic by topic, with the source of each fact, and the list of facts left out.
- [ ] **Step 6: Commit.** `git commit -m "docs(manual): Games as built: five games, a page each, the notifications; topics for Word Hunt and Snakes and Ladders; Paint Ball's topic waits with the game (platform phase 5, task 20)"`

**Review this task for:**
- A sentence that states what no source says (check five against their sources).
- A promise the app does not keep: a notification "at once", a reminder for a game that has none, a history that is not there.
- A line of the registry touched beyond the two places.

---

### Task 21: The fit, the pictures, the count, and what the owner does next

Test-only, then the notes. The phase's last task.

**Files:**
- Create: `TP/phase5_fit_test.dart`; `WS/for-the-owner.md` (a report, not part of the app)

- [ ] **Step 1: The list of screens, derived.** Every game already has its list (`pumpSnakesScreen`, `pumpWordHuntStep`, `pumpThirtySixScreen`, `pumpTruthOrDareScreen`, `pumpShellScreen` and each `support/shell_screens.dart`). The new test iterates all five lists (each asserted non-empty) plus: Word Hunt's Start with the could-not-be-ended line, with the End this hunt question, and while ending; each game's settings sheet at Support with its Leave row's label; the hub and a landing page as the only route; the hub with an In play row that has a line and one that has none; a landing page whose button says "Open game".
- [ ] **Step 2: Fit, after the header, the coach and the Leave row changed** (Review Focus 19). For every screen of Step 1 under both themes in `fitThemes` (asserted non-empty), at 320×568 and 360×640, the partner name "Bartholomew-James", text 1.0: no overflow; the header's title is one line and whole; a tutorial's hand, where one shows, is inside the screen. Each game's own fit file must still pass unedited.
- [ ] **Step 3: Readability.** On every screen of Step 1 under `ThemeData.light()` and `AppTheme.lightTheme`: `inkWhereItSits` is non-empty and nothing is below its bar; the End this hunt question passes `expectDialogReadable`.
- [ ] **Step 4: The unknown partner.** Every screen of Step 1 that names the partner, pumped with no name: "your partner" or "Your partner" is found; `find.textContaining('Partner ')` with a capital after a space and "null" are not. The control: with "Ama", "Ama" is found.
- [ ] **Step 5: Reduce motion.** Every screen of Step 1 with reduce motion on: the settle is measured (the frame count, or fake-clock time), and a still screen needs about none.
- [ ] **Step 6: Pictures.** Regenerate nothing here that Tasks 11, 12, 14 and 15 did not already; open every picture those tasks changed once more, side by side with its version at `a3851b0e` (`git show a3851b0e:<path> > /tmp/…`), and write down plainly what differs. Fix what is a defect, with a test; list what is a matter of art.
- [ ] **Step 7: Whole-suite check,** one command at a time, output under `WS/`.
  - `flutter test test/features/games test/core/ui` — Expected: all pass; record the count against 3971 and explain the difference (the sheet's 12, the tone selector's 2 and one question-UI test out; the new tests in). `flutter test` runs no SQL: the five contract files and the race script are run once more here, on a database rebuilt from nothing, against Task 1's list, and the wrapper diff of Task 5, Step 4 is repeated.
  - `flutter test test/features/chat test/architecture test/accessibility` — Expected: the three known failures only; record the count against 1849 (two tile tests out).
  - `flutter test test/app test/core/notifications test/features/location test/features/onboarding test/features/safety` — Expected: no failure that Tasks 7, 8, 18 and 20 did not record as there before.
  - `flutter analyze lib/features/games test/features/games` — Expected: `23 issues found.` or fewer.
  - `git diff --stat a3851b0e -- . ':!lib/features/games' ':!test/features/games' ':!docs' ':!.superpowers' ':!supabase'` — Expected: exactly the files of the table in Global Constraints, the three documents among them.
  - `git diff --stat a3851b0e -- lib/features/games/paint_ball lib/features/games/session_games lib/features/games/love_map lib/features/games/invites lib/features/games/presentation/widgets/round_handoff.dart` — Expected: no output.
  - `git diff --stat a3851b0e -- supabase` — Expected: five migrations, five contract files, one script, and no existing file.
  - `grep -rn "maybePop()\|send-notification\|chat_screen.dart\|ChatGamesSheet\|thisOrThatGamesHub" lib/features/games | grep -v "paint_ball\|session_games\|love_map\|constellation\|dots_and_boxes\|community"` — Expected: the two sheet Close buttons and the doc comment of `game_leave.dart`, and nothing else.
  - `grep -rnE "'Partner'|error\.message" lib/features/games/platform lib/features/games/word_hunt lib/features/games/snakes_and_ladders` — Expected: no output outside comments. (This or That's sentences are not scanned for "both of you": decision 33.)
- [ ] **Step 8: Write `WS/for-the-owner.md`:** this plan's "For the owner" and "Before this reaches users", brought up to what was built — every decision made during the build with what it costs if wrong; the deploy order; the two-phone list; the query. The controller writes the phase notes into this plan.
- [ ] **Step 9: Commit.** `git commit -m "test(games): every screen fits after the header, the tutorial and the Leave row changed; phase 5 complete (platform phase 5, task 21)"`

**Review this task for:**
- A list of Step 1 that is empty or never pumped; a fit case skipped at 1.0.
- A count explained by "about".
- A file outside the approved list in the final diff.

---

## For the owner

**To decide** (each stands as written until reversed): decisions 4–15 as taken on recommendation, each with its cost of reversing; and of this plan's and the controller's own, the ones a player would notice:
- 17 — no notification when a partner joins Snakes and Ladders: the joiner's first roll brings one.
- 18 — no "Your move" before a game is active, even if the inviter of a 36 Questions chapter is already answering.
- 19 — a Word Hunt whose clocks both ran out unattended, completed by the sweep, tells nobody.
- 22 — the reminder says "Your move" / "This or That is waiting for you.", without the sender's name.
- 29 — one sentence when a hunt could not be ended.
- 30 — the journey's last screen is silent.
- 31 — one step sound a frame.
- 33 — This or That's "both of you" sentences stay as they are.
- 44 — a Word Hunt player is never told that the partner has finished.
- 45 — "Your turn" and "Waiting" are said only when the server names a player; at the start of a This or That round the hub row says nothing and the landing button says "Open game".

Every sentence in "The words". Every sentence of the manual, printed in Task 20's report.

**Left for the owner, not planned** (none is built by this plan; each with what a player meets):
- **Research S6:** an invitation to 36 Questions made through the generic invite always makes Chapter 1. The only caller is the chat's composer, which is unreachable, so no player meets it today.
- **The invitation's own notification** (decision 23) is untouched: it still goes to a person in a quiet state or with pushes switched off, with its old words ("A game is waiting" / "{Game} — your turn to play."). Bringing it under decision 1's rules means restating `notify_game_invite` for all ten game types.
- **`GameEvent.turn` has no clip of its own** (decision 37): the move passing to a player sounds like an answer landing. A clip of its own needs one line in `lib/core/ui/feedback/sound_service.dart`.
- **Three comments outside Games are stale** after this plan and no player sees them: `lib/app/text_scale_policy.dart:25-29` and its prefix `'/customQuestion'` at `:45`; `lib/core/ui/neon/neon_tokens.dart:17`.
- **Research S9:** five new games an hour, counting every game, stays (decision 5): the sixth start in an hour is refused, in each game's own words.
- **Research S10, S11, S12 and S14 — the later plan "36 Questions server rules"** (decision 3): a 36 Questions answer sent in the same second as the partner's skip can be filed under the new question (S10); an invitation lapses 48 hours after it was made even while the inviter is answering (S11, an edge function); a chapter left with 1 to 11 rounds can never be closed (S12); two phones pressing Play again together in Truth or Dare make two invitations, and Play then fails until one is cancelled, and the swapped-away dare is kept in a JSON field (S14).

**Other later plans:** the composer bar's removal from the chat screen (a chat change, on `main`). The hub card growing into the landing page (after the device gate). The licensed sound pack (a purchase; files swap, no code).

**To look at on a phone:**
- The lock screen: "Your move" over "Snakes and Ladders is waiting for you."; "Word Hunt" over "Your partner has joined. Open Attune to play."; a game's name over "Your game has finished. Open Attune to see it." Whether a minute's wait feels right when you are away, and whether nothing arrives when you are playing.
- Tapping a notification with the app closed, in the background, and under the Safety lock: that game opens, once.
- No banner over the board of the game it is about; a banner about another game still shows.
- Games' In play rows between moves: after answering a Truth or Dare card, "Waiting for {name}" on your phone and "Your turn" on your partner's; the same after a This or That pick and after its reveal (the one who picks the next deck reads "Your turn"); "Waiting for {name}" on Word Hunt once you have finished. A row with no line under its name (the start of a This or That round): whether that reads as calm or as missing.
- The landing button saying "Open game" where the app cannot say whose move it is.
- The header's title on one line at the narrowest phone ("Snakes and Ladders", smaller); an iPhone's wider system font.
- "Back to games" from a game opened from a chat card: it leads to Games, and Back from there to the chat.
- The gear's Leave row in each game: End this game, Stop looking, End this hunt, End journey, Leave game.
- The card's flip sound, against the truth and the dare that follow it. A result opened from Past games: silent.
- Coming back to Snakes and Ladders mid-move: one step sound, not eight.
- The tutorial's hand on the smallest phone.

**Known limits this plan leaves** (none needs a decision before the build):
- A push arrives one to two minutes after the move (the queue's delay, then the worker's minute). A recipient who took their turn in a way that writes nothing the triggers see (Truth or Dare's card turned without an answer) can still get the push; the banner rule covers the app in front.
- A Snakes and Ladders or Word Hunt route opened with no session in its address is not recognised as "that game in front": a tap pushes a second copy, and a banner shows. Nothing in the app opens them that way.
- A finished Paint Ball game has no way in until the game returns.
- A Word Hunt attempt whose clock has run out but which no sweep has closed yet still reads as "Your turn" on the hub row until the game is opened or the hourly sweep runs.
- New app on the old server: no notifications; "Send a reminder" says sent and nothing arrives; End hunt on Start says the hunt could not be ended; Snakes and Ladders' three ends work as before this plan; the hub rows say nothing about whose move it is between Truth or Dare rounds, in This or That and in Word Hunt (silent, not wrong).
- "End this game?" stays open over the ending when the game finishes under the question; either answer then ends nothing.
- The tutorial covers what it points at in landscape.
- Two reads on the first opening of a session, on purpose.

## Before this reaches users

**Deploy order: the migrations first, or together with the app. No step needs the app first.** Seven migrations go in one push, in file order; this phase changes no edge function. Files `…100050` and `…100060` depend on none of the others of this phase and none depends on them (only the contract file of `…100050` reads a row `…100020` queues).

| # | File | Phase | Old app, new server | New app, old server |
|---|---|---|---|---|
| 1 | `20261201100000_truth_or_dare_round_completes.sql` | 3a | Rounds complete when the turn player answers | The turn player's "Send it" goes busy and comes back with no message, forever |
| 2 | `20261201100010_thirty_six_skip_keeps_partner_answer.sql` | 3b | A skip no longer deletes a partner's answer | A skip before the partner has joined says it could not be skipped; a skip can still delete a partner's answer |
| 3 | `20261201100020_game_turn_push.sql` | 5 | Notifications arrive; a tap opens Home, as every game push does in the old app | No notifications; nothing breaks |
| 4 | `20261201100030_game_turn_push_answers.sql` | 5 | The same; the reminder now arrives (the old app's own send is still a no-op) | "Sent" is said and nothing arrives, as today |
| 5 | `20261201100040_snakes_word_hunt_rules.sql` | 5 | Unchanged: the old functions answer as before | Snakes and Ladders' ends fall back to read-then-decline; End hunt on Start says it could not be ended |
| 6 | `20261201100050_thirty_six_caller_checks.sql` | 5 | Unchanged for a member: the old app calls both functions as one of the chapter's couple | The app is not changed by this file: as today, with the two functions still open to any signed-in caller |
| 7 | `20261201100060_whose_move_between_moves.sql` | 5 | The old app's hub rows and cards become right between Truth or Dare rounds, in This or That and for a finished Word Hunt player; its Word Hunt card still says "Round 1 of 1" | Rows and buttons say nothing about whose move it is in those states ("Open game", no line); nothing is said wrongly |

After the push, on the hosted database:
- **The grants:** `select has_function_privilege('anon', 'public.game_queue_turn_push(uuid, uuid, text)', 'execute'), has_function_privilege('authenticated', 'public.game_queue_turn_push(uuid, uuid, text)', 'execute'), has_function_privilege('authenticated', 'public.snakes_end_session(uuid, text)', 'execute'), has_function_privilege('anon', 'public.complete_thirty_six_chapter(uuid)', 'execute'), has_function_privilege('authenticated', 'public.complete_thirty_six_chapter(uuid)', 'execute');` — Expected: false, false, true, false, true.
- **The wrapper is still the wrapper, and its body is still closed to clients:** `select pg_get_functiondef('public.session_game_round_state(uuid)'::regprocedure) like '%chapter_rpc_open%', has_function_privilege('authenticated', 'public.session_game_round_state(uuid)', 'execute'), has_function_privilege('authenticated', 'public.session_game_round_state__ungated(uuid)', 'execute');` — Expected: true, true, false. Anything else: a closed chapter's games may be readable by its former members; stop the release.
- **The triggers:** `select tgname, tgrelid::regclass from pg_trigger where tgname like 'game_push_on_%';` — Expected: four rows.
- **The jobs** (the expiry sweeps and the notification worker are scheduled by migrations; whether the hosted project runs them cannot be known from the repository): `select jobname, schedule, active from cron.job order by jobname;` — Expected among them: `expire-snakes-sessions`, `expire-word-hunt-sessions`, the 36 Questions expiry, the session-games expiry, and the scheduled-notifications worker, each active.
- **The one query the research asks for — does a game card already ring as a "New message"?** Every game card and every trail line the server writes into the chat is an ordinary message, so it may already queue an ordinary chat push, and the person who gets one is the one who just moved.

```sql
select m.media_type, o.state, o.last_error_code, count(*)
from public.message_notification_outbox o
join public.messages m on m.id = o.message_id
where m.media_type in ('game', 'game_trail')
group by 1, 2, 3
order by 1, 2, 3;
```

  Rows in state `done` with no suppression code mean a card's move already rings as a chat push, and with this phase a move would ring twice, once for each partner. That is then a chat-side change on `main` (leave `game` and `game_trail` messages out of the chat push), not this plan's.

**Then, on two phones** (A and B, a couple; the delivery itself is the one thing no test here can show):
1. A starts Snakes and Ladders; B joins from the card and rolls; A, with the app closed, gets "Your move" within about two minutes. A taps it: the board opens, once, with B's move replayed.
2. A and B both in the game, rolling in turn: neither gets a notification.
3. B rolls and A opens the game within the minute and rolls: A gets nothing.
4. The game played to 100 by A with B's app closed: B gets "Snakes and Ladders" / "Your game has finished. Open Attune to see it."; tapping it opens the result.
5. A starts Word Hunt; B joins with A's app closed: A gets "Word Hunt" / "Your partner has joined. Open Attune to play."
6. This or That: A picks, waits two hours (or the row is backdated), sends a reminder: B gets "Your move" / "This or That is waiting for you." at once.
7. 36 Questions and Truth or Dare: one answer each way with the other phone closed.
8. B turns notifications off in Settings: A's move brings B nothing. B sets a quiet state: the same. Neither shows A anything.
9. A move made at 22:30 local with the game idle for more than 15 minutes: the notification arrives at 08:00. The same with both playing: it arrives.
10. The Safety lock on B: a notification tapped while locked opens the game only after the PIN; no banner shows over the lock.
11. B signed out and another account signed in on the same phone: tapping A's old notification opens Games, not A's game.
12. A leaves a Snakes and Ladders game while B has a "Your move" pending: B gets nothing.
13. The relationship paused with a notification pending: it never arrives.
14. Games, In play, on both phones at once: after A answers a Truth or Dare card, A reads "Waiting for {B}" and B "Your turn"; after B taps Next, B reads "Your turn" and A "Waiting"; the same pair after a This or That pick and after its reveal; A finishes a Word Hunt first: A reads "Waiting for {B}", and B's row does not change.
15. A 36 Questions chapter played to its end by the couple: it completes, as before (the caller check lets a member through).
16. A relationship ended with games in play: on the former partners' phones no game of that chapter says whose move it is, opens, or lists.

No feature flag guards Games (owner decision, 2026-11-23). With this phase the platform's five phases are built; what remains before a merge is the owner's device gate on the items above and the "Left for the owner" list.


---

## Phase notes (written 2026-12-06, after the final review)

### Where the work stands

- All 22 tasks (the plan's 21 and Task 13b, added during the build) are built, reviewed and committed on `feat/games-advance`, from `6c5dd29f` to `8abd4c3f`; a whole-phase Opus review ("ready after fixes": 0 Critical, 3 Important) was fixed in one wave (`c9d9e903`, `8abd4c3f`) and re-reviewed clean. Nothing was pushed, merged or deployed.
- Verified by the controller at `8abd4c3f`: `flutter test test/features/games test/core/ui` → `+5612 ~14`, all passing (3971 when the phase began; Task 21's 1346-case fit test and every task's tests in, the old sheet's 12, the tone selector's 2 and one question-UI test out). Reported by the builders: chat / architecture / accessibility `+1847 −3` (the three healing-journal pictures; two old tile tests removed); app / notifications / location / onboarding / safety all passing; `flutter analyze lib/features/games test/features/games` 10 issues (23 when the phase began; 13 went with a deleted screen). Two outside tests depend on the clock and fail at certain hours, neither this phase's: `supabase/tests/quiet_hours_contracts.sql` (22:00–08:00) and `test/features/chat/chat_screen_list_anchor_test.dart` (about 00:00–01:00).
- SQL, on the private local database `attune_games_p5` rebuilt from nothing: the six new contract files and five race scripts pass; the whole SQL suite matches its list; the privacy wrapper of the whose-move read is byte-identical.
- Outside Games, only the files the owner approved on 2026-11-29 and the tests that pin them; `round_handoff.dart` and Paint Ball untouched.
- Planned with Fable; built and reviewed with Opus 5.5; two design questions sent to Fable during the build (Task 13's account design; the final review's "game finished" push), as the owner asked on 2026-12-05. Paused by the owner after Task 7 (2026-11-29) and resumed on 2026-12-05.

### What changed for a player

1. A push when it becomes your move, when your partner joins, and when a game finishes — neutral words, about a minute after the move, not if you played in the meantime or already saw the result; none when a game is left, declined or lapses, nor to a person in a quiet state or with pushes off. Tapping one opens that game, once — never over quick exit's decoy.
2. The hub row, the landing button and the chat card say "Your turn" or "Waiting for …" only when the server names one player; a failed card says so; no "Round 1 of 1".
3. Ending a game can no longer end one that moved on: Snakes and Ladders and Word Hunt end only the game the screen was drawn for; a Word Hunt nobody has started can be ended; a 36 Questions cancel is sent only for an invitation; 36 Questions' completion and round mark answer only the chapter's couple.
4. One way out of every game; "Back to games" returns to the hub already under it; settings open from one place, and the Leave row says what leaving does.
5. Two accounts on one phone each see their own games, cards and partner's name.
6. The card's turn has a sound; a result celebrates once, when reached by playing; Snakes and Ladders no longer bursts clicks.
7. The header's title on one line; the tutorial's hand on screen; Word Hunt's Past games time on one line.
8. The old picker sheet, the old This or That hub, both old tone screens, the old Truth or Dare lobby and unread code are gone; onboarding opens This or That's landing page.
9. The user manual describes the five games as built.

### Before the platform's next work

Lessons this phase paid for:

- **Push code inside a player's write is a lock inside that write.** A Truth or Dare answer and the partner's Leave deadlocked once push triggers took the session lock late; the Leave failed. Lock the session row first on every path; a short `lock_timeout` only narrows what nobody traced.
- **Restating an old function under its old name changes the old app's contract.** Word Hunt's decline, widened for End hunt, would have let the old Cancel end a hunt the partner had just joined. Add a new function; leave the old one as it is.
- **A screen that awaits a read and then navigates must re-ask the safety rules after the read.** A tapped push opened a game over quick exit's decoy.
- **An account kept by one provider is kept by every game that copies it.** The hub's fix missed Truth or Dare's and This or That's own reads; one phone, two partners, found it.
- **A phone writes nothing when it only watches.** The "game finished" push reached the partner who had just watched the end.
- **A plan written before its reviews needs the reviews read into each later brief.** Several briefs here were amended at dispatch from the ledger's carries; the ledger is the only place that held them.

### For the owner

The notes below were written for the owner by Task 21 and corrected by the final review and its fix wave.

This is the plan's "For the owner" and "Before this reaches users", rewritten to match what was built (HEAD `1870a51a`, plus Task 21's test commit). Where the build changed the plan, this file follows the build. Each change is in the ledger (`progress.md`, the `Ruling:`, `FOR THE OWNER`, `minor (deferred)` and `carry →` lines).

With this phase, all five phases of the platform are built. Before a merge, two things are left: your device checks below, and the "Left for the owner" list.

---

## 1. Decisions to confirm

Each decision stands as written until you reverse it. For each one, this says what a player would notice, and what reversing it costs.

### Your standing rules, applied during the build

- **No backward compatibility** (your rule of 2026-12-04, applied from Task 8 on). The app has not launched, so there are no older builds to support. The server and the app ship together. So:
  - Snakes and Ladders' ends call `snakes_end_session`, with no fallback.
  - Word Hunt's Cancel invitation, Not now and End hunt call the new `word_hunt_end_session`, with no fallback.
  - The app reads only the new server's whose-move answers.
  - The old functions stay in the database, unused by this app: `snakes_decline_session`, and `word_hunt_decline_session`, which is exactly as it was.
  - *If wrong:* an older build would use the old declines, which still exist, and its This or That row would show no line at the start of a round. Both are harmless.
- **Decision 45 reversed** (same ruling). At the start of a This or That round, the hub row and the landing button now say "Your turn", as every other game does. Before, the row showed no line and the button said "Open game". *Reversing it:* one condition in `game_session_status.dart`, which is only worth doing if an old server could still answer.

### Your decisions 4–15, taken on the research's recommendation

These are unchanged from the plan, and each can still be reversed:

- **4.** Both phone-side sends are fixed (This or That's reminder; 36 Questions' chapter invitation now uses the server's own `game_invite` push).
- **5.** Five new games an hour stays.
- **6.** Word Hunt can be left after Join and before Start, after a question.
- **7.** The old picker sheet is gone. Paint Ball's exit opens the hub. A finished Paint Ball game has no way in. The composer bar stays in the chat.
- **8.** Six routes are removed. The 36 Questions doors stay.
- **9.** "Back to games" goes to the hub (see the Task 6 ruling below).
- **10.** 36 Questions' 48 hours: in the later plan.
- **11.** The manual was rewritten in the worktree, last.
- **12.** The card's flip sound is a generated placeholder.
- **13.** The words and looks follow the plan's "The words".
- **14.** The hub card does not grow into the landing page in this phase.
- **15.** The push timing: about a minute ahead, cancelled if the recipient plays first.

### This plan's own decisions that a player would notice

- **17.** No notification when a partner joins Snakes and Ladders. The joiner's first roll brings "Your move" a minute later.
- **18.** No "Your move" push before a game is `active`.
- **19, widened by the build.** A write with no signed-in caller queues nothing, for every kind of push, not only `ended`. So a Word Hunt finished by the hourly sweep tells nobody. A sweep still cancels pending pushes; it never queues one. *If wrong:* a rule for which of two absent partners is told.
- **22.** The reminder says "Your move" / "This or That is waiting for you.", without the sender's name.
- **29.** A hunt that could not be ended says one sentence: "This hunt could not be ended. It may already have begun."
- **30.** The journey's last screen is silent.
- **31.** One step sound a frame.
- **33.** This or That's "both of you" sentences stay as they are.
- **44.** A Word Hunt player is never told that the partner has finished.

### Decisions made during the build: what each costs if wrong

**The push and its locks (Tasks 1–2)**

- **Locks.** Push code locks the session row first, `FOR NO KEY UPDATE`. Every push function that can wait on a lock has its own `lock_timeout` of 250 ms.
  - **The guarantee is the lock order:** the session row comes first on every path.
  - **The timeout is not a guarantee.** It turns a deadlock nobody has traced into a lost push, as long as the other transaction had been waiting less than about (`deadlock_timeout` − the give-up time). On this Postgres, a 250 ms timeout fires at 350–400 ms and `deadlock_timeout` is 1 s.
  - *If wrong:* under contention lasting longer than the timeout, a push or a cancel is lost (a late or missing "Your move"). A move never fails because of push code.
  - **Measure the hosted project's timers** (query in section 4).
- **Triggers the brief did not name.** These were added and accepted:
  - two lock-only triggers: 36 Questions answers `BEFORE INSERT`, and Truth or Dare `game_session_rounds` `BEFORE UPDATE`;
  - two cancel-only triggers: Word Hunt's Start, and Truth or Dare's card drawn (`BEFORE INSERT`).

  Each takes one row lock, queues nothing and never fails a write. *If wrong:* four small triggers to drop.
- **A reminder can fail under lock contention.** The player sees "The reminder could not be sent yet.", the stamp rolls back, and a second tap works. *If wrong:* a reminder fails once under contention.
- **A Leave's cancel can be lost if a queue row is held longer than the timeout** (N1, not fixed). *If wrong:* a stale "Your move" for a game that was just left, in a rare overlap.
- **Push failures show only in the server log.** A push lost to contention is a `WARNING` there and nothing else.
- **One Truth or Dare answer can wait up to about 1 s** under contention: three push waits of 0.3–0.4 s each.

**Snakes and Ladders' and Word Hunt's rules (Task 3)**

- **Word Hunt.** `word_hunt_decline_session` is NOT restated. Restating it would have let the old Cancel end a hunt the partner had just joined. A NEW function, `word_hunt_end_session(uuid, text)`, ends a hunt only in the state the screen was drawn for. *If wrong:* one more function to deploy.
- **The two end functions answer a finished game differently.** `word_hunt_end_session` answers `existing:true` for a completed hunt. `snakes_end_session` answers `STATE_CHANGED`. Both are harmless: a completed hunt is reached only from a stale screen, and the re-read shows the result.
- **Generic invites.** A delegated generic invite for Snakes and Ladders or Word Hunt no longer stores `p_tone` or `intimate_consent_a`; the columns take their defaults. Neither game reads them.
- **Phase 4b's notes were wrong.** They said "a winning roll between Leave game's check and its write marks a finished game ended". The server does not do that: the old decline's own guard answers `existing:true`. What the old decline really got wrong was ending an `active` game from an invitation screen. That is closed now.
- **Migration files were edited in place during review.** Files A, B and C changed during review (D and E did not). This was accepted because nothing had been deployed. **Once you deploy, any change is a new file.**

**The phone (Tasks 6–16)**

- **"Back to games"** (Task 6 ruling) goes back to the hub wherever it sits under the game, closing the pages in between (the landing page included). If no hub is under the game, it replaces the game with the hub. So from a chat card, it leads to Games, and Back from there leads to the chat. *If wrong:* from a game, "Back to games" skips the landing page the player came through. Reversing it is one condition.
- **This or That's 20-second hand-off** does nothing while a sheet or dialog is open over the wait. Before, it closed the sheet.
- **A tapped game push opens nothing** in three cases (Task 8's safety fix):
  - while quick exit's decoy is showing;
  - while nobody is signed in;
  - on a cold start, while sign-in is still loading.

  *If wrong:* a tap that "does nothing" in those moments. That is the safe side.
- **A twice-tapped Mirror or Paint Ball invite push** stacks a second copy of that screen, as a chat card does. Only the older invite push reaches those screens.
- **The games follow the app's sign-in** (Task 13, designed by Fable; Task 13b for Truth or Dare's and This or That's own reads). The hub, the landing pages, the chat's game card and the partner's name all follow the account signed in. *If wrong:* every games provider depends on the auth state, and a change of user rebuilds them all once.
- **Word Hunt's card is read again** after a give-up, a find that ends the attempt, and a time-up. So the hub row and the chat card switch to "Waiting for {name}". *If wrong:* one extra card read per finished attempt.
- **The tutorial's hand** is kept whole inside the screen (Task 15 ruling), not inside the tutorial's narrower area.
- **The header's title** is always one line. A title that fits is drawn exactly as before; a long one is drawn smaller.
- **"End journey"** is also the Leave row on 36 Questions' Your journey screen (Task 14). Reversing it is one line.
- **The completion sound** plays only when a result is reached by playing (Task 16). **A 36 Questions chapter opened with every round already revealed now ends silently.**

---

## 2. Left for the owner, not built

Each item says what a player meets.

**Research items**

- **S6:** an invitation to 36 Questions made through the generic invite always makes Chapter 1. Its only caller is the unreachable composer, so no player meets it.
- **S9:** five new games an hour stays (decision 5).
- **S10–S12 and S14: the later plan "36 Questions server rules".**
  - S10: an answer sent in the same second as the partner's skip can be filed under the new question.
  - S11: an invitation lapses 48 hours after it was made.
  - S12: a chapter with 1 to 11 rounds can never be closed.
  - S14: two Play again taps in Truth or Dare make two invitations, and the swapped-away dare is kept in a JSON field.

**Pushes**

- **The invitation's own push** (`notify_game_invite`, decision 23) is untouched. It still goes to a person in a quiet state or with pushes off, with "A game is waiting" / "{Game} — your turn to play.". A declined or lapsed game cancels only its `game_turn` rows; its `game_invite` row is left, though it has almost always already been sent.
- **Quiet states and pushes-off are checked only when a row is queued.** Someone who goes quiet within the minute, or before 08:00 for a deferred row, still gets the push. Every other push type in the project works the same way.
- **The lifecycle race.** A move made in the same instant a relationship ends can queue a push that the lifecycle's cancel misses, and the worker never re-checks the relationship before sending. The lifecycle and the worker are outside Games.
- **A statement timeout inside push code would abort the move.** `WHEN OTHERS` does not catch `query_canceled`. This is theoretical: every lookup is indexed.
- **`GameEvent.turn` has no clip of its own** (decision 37). Giving it one needs one line in `lib/core/ui/feedback/sound_service.dart`.

**Inside the chat (on `main`, outside the approved lines)**

- `chat_screen.dart:610`, `:1629` and `:4078` read the partner's name themselves. After an account switch, the chat can show the first account's partner for one round trip. It is also unverified whether the chat's own message reads follow the account after a sign-out.
- The card tap's comment at `chat_screen.dart:4379-4383` still describes the old picker sheet.
- The composer bar's removal from the chat screen.

**Stale text outside Games (no player sees it)**

- `lib/app/text_scale_policy.dart:25-29` (the comment names the sheet and the tile) and its prefix `'/customQuestion'` at `:45`.
- `lib/core/ui/neon/neon_tokens.dart:17` (names `GameHubTheme`).
- `test/app/text_scale_policy_test.dart:144-149` (path strings of removed routes; it passes).
- `relationship_lifecycle_docs.dart:61` still mentions Paint Ball (a manual page outside the approved files).

**The manual (Task 20)**

- The Games topic does not say that a quiet state stops game notifications. Quiet states are behind a flag, and a flag-gated sentence would need a third registry edit.
- **Read the sentences listed in `task-20-review.md` before release.**
- Earlier sentences that give numbers were left as they were: Truth or Dare's 50/50 and "about 15 minutes"; This or That's "10 rounds, around 5 minutes"; 36 Questions' "400 characters" and "about 20 minutes".

**Words to read**

- **"End this hunt?"** now says "This ends the hunt for you and {name}. A hunt can be ended only while neither of you has started looking." (final review I2; it replaced "It ends for you and {name}. Nobody has started looking.", which could be untrue: the app cannot see whether the partner has started). When the partner already started, the server refuses the end and the screen says "This hunt could not be ended. It may already have begun." The words are reversible in a line.
- **The hub's "Play with {name}" line** is empty while no name is known (by design: "Play together" under it says what the section is). Task 21's unknown-partner test records this as the one screen that names the partner without saying "your partner".

**Paint Ball**

- A finished Paint Ball game has no way in until the game returns (decision 7). The old sheet's recap test was retired with no successor. `round_handoff.dart` is Paint Ball's and stays; the plan wrongly said it had no user.

**Other later plans**

- The hub card growing into the landing page (after the device gate).
- The licensed sound pack (a purchase; files swap, no code change).

### Small things for the final review

None of these needs your decision.

- No test pins that an outsider takes no lock in `complete_thirty_six_chapter`.
- `backToGames` finds a holding page only through `PopScope` widgets.
- The reminder test does not pin that the RPC is awaited before `return true`.
- Task 11's Minors:
  - the refusal line vanishes if the gear's Leave is tapped during the re-read (handed to Task 14, which cleared it only in `onAsk`);
  - a stale `GAME_IN_PROGRESS` comment;
  - raw non-breaking spaces where escapes would be clearer;
  - no test that back mid-end throws nothing.
- The hub's In play row is 71 px with a line and 68 px without one, under the app light theme. A loading row has the same gap.
- `game_message_bubble.dart` draws a card's old value while it re-reads: one round trip after a sign-in link replaces the account.
- `truthOrDareSessionHistoryProvider` still `ref.read`s the id. This is masked: the screen invalidates it on every open.
- This or That's landing "Nudge" check uses a kept read.
- The hand clamp's origin part is untested.
- Word Hunt's witness is keyed on the account signed in now.
- A "not found" reading counts as unfinished.
- The replace-scan allowance matches by line text.
- The onboarding re-point is checked by source only.
- `supabase/tests/quiet_hours_contracts.sql` depends on the time of day. It fails when run between 22:00 and 08:00: its claim of the collapsed chat push is itself sent back to 08:00. It is not a Games file. Task 21 saw it fail at 22:58 GMT, with and without phase 5's only object on that table.
- Word Hunt's lazy 10-minute deadline is not read by the whose-move function. A lapsed player who has not been swept reads "Your turn" until the hunt is next opened.

---

## 3. Before this reaches users

### Deploy order

**The eight migrations go out with the app, in one push.** This phase changes no edge function. File `…100050` and file `…100060` depend on none of the others, and none depends on them. File `…100070` depends on File A only.

**`supabase db push` will refuse them as they are.** All eight (`20261201100000` to `20261201100070`) sort BEFORE migrations already applied on the hosted project (for example `20261201120000_app_feedback` and the `20261204…` Planning files). `db push` stops at a local file older than the remote's last applied migration. Choose one:

1. **Push with `--include-all`.** The eight then run after `main`'s later files, not before them. That is safe today: none of `main`'s later migrations restates an object these eight touch. How it was checked (2026-12-05, `main` at `f2abe083`, read through `git show` from the worktree): every one of `main`'s 113 migration files named after `20261201100070` was searched for each function, trigger and index the eight create or restate (`game_cancel_turn_push`, `game_queue_turn_push`, `game_result_seen`, the eight `game_push_*` triggers and their functions, `idx_scheduled_notifications_pending_game_turn`, `request_this_or_that_reminder`, `snakes_end_session`, `word_hunt_end_session`, `game_invite_create`, `complete_thirty_six_chapter`, `mark_thirty_six_round_complete`, `replace_thirty_six_question`, `submit_truth_or_dare_answer`, `session_game_round_state__ungated`), for `game_type_display_name`, `user_is_quiet` and the quiet guard, and for any `ALTER`, trigger or write on the five tables the triggers sit on and on `scheduled_notifications`. No later file names any of the functions, triggers or the index. The only overlap: `20261207100300_planning_shop_fixes.sql` restates `scheduled_notifications_quiet_guard`, keeps its `quiet_hours_game_live` test, and changes nothing for a `game_turn` row; several Planning files insert their own rows into `scheduled_notifications`, and two call `user_is_quiet` without restating it. **This must be checked again at merge time,** against whatever `main` holds then (the same search over every `main` migration named after `20261201100070`).
2. **Rename the eight past `main`'s last migration at merge** (today `main`'s last is `20261211100410_planning_r7_fixes_grants.sql`), keeping their order. Renaming is allowed: none of the eight has been deployed. Then a plain `supabase db push` takes them in order, and no re-check of order is needed (a later `main` file that restates one of these objects would still need a look).

| # | File | Phase | What it does |
|---|---|---|---|
| 1 | `20261201100000_truth_or_dare_round_completes.sql` | 3a | A round completes when the turn player answers |
| 2 | `20261201100010_thirty_six_skip_keeps_partner_answer.sql` | 3b | A skip no longer deletes a partner's answer |
| 3 | `20261201100020_game_turn_push.sql` (File A) | 5 | The push helper, the cancel, and the session trigger |
| 4 | `20261201100030_game_turn_push_answers.sql` (File B) | 5 | The answer-table, lock-only and cancel-only triggers; the reminder queues the push |
| 5 | `20261201100040_snakes_word_hunt_rules.sql` (File C) | 5 | `snakes_end_session`, `word_hunt_end_session`, and `game_invite_create` refusing a game with no board or puzzle |
| 6 | `20261201100050_thirty_six_caller_checks.sql` (File D) | 5 | A member check on `complete_thirty_six_chapter` and `mark_thirty_six_round_complete` |
| 7 | `20261201100060_whose_move_between_moves.sql` (File E) | 5 | `session_game_round_state__ungated` says who is waited on between moves; the wrapper is untouched |
| 8 | `20261201100070_game_result_seen.sql` | 5 (final review) | `game_result_seen`: the phone says a finished game's result is on screen, and that account's pending "Your game has finished" is cancelled. Held back, the phone's call fails, is ignored, and the push goes as before |

There are no "old app, new server" or "new app, old server" columns, because there is no older build. **Files A, B and C were edited in place before any deploy.** After this push, any change is a new migration file.

### After the push, on the hosted database

Task 21 checked each expected answer on the private rebuilt database `attune_games_p5`.

- **The grants:**

  ```sql
  select has_function_privilege('anon', 'public.game_queue_turn_push(uuid, uuid, text)', 'execute'),
         has_function_privilege('authenticated', 'public.game_queue_turn_push(uuid, uuid, text)', 'execute'),
         has_function_privilege('authenticated', 'public.snakes_end_session(uuid, text)', 'execute'),
         has_function_privilege('anon', 'public.snakes_end_session(uuid, text)', 'execute'),
         has_function_privilege('authenticated', 'public.word_hunt_end_session(uuid, text)', 'execute'),
         has_function_privilege('anon', 'public.word_hunt_end_session(uuid, text)', 'execute'),
         has_function_privilege('anon', 'public.complete_thirty_six_chapter(uuid)', 'execute'),
         has_function_privilege('authenticated', 'public.complete_thirty_six_chapter(uuid)', 'execute'),
         has_function_privilege('authenticated', 'public.game_result_seen(uuid)', 'execute'),
         has_function_privilege('anon', 'public.game_result_seen(uuid)', 'execute');
  ```

  Expected: false, false, true, false, true, false, false, true, true, false.

- **The wrapper is still the wrapper, and its body is still closed to clients:**

  ```sql
  select pg_get_functiondef('public.session_game_round_state(uuid)'::regprocedure) like '%chapter_rpc_open%',
         has_function_privilege('authenticated', 'public.session_game_round_state(uuid)', 'execute'),
         has_function_privilege('authenticated', 'public.session_game_round_state__ungated(uuid)', 'execute');
  ```

  Expected: true, true, false. **Any other answer means a closed chapter's games may be readable by its former members: stop the release.**

- **The triggers:**

  ```sql
  select tgname, tgrelid::regclass from pg_trigger where tgname like 'game_push_%' order by 1;
  ```

  Expected: eight rows:
  - `game_push_cancel_on_round_drawn` (`game_session_rounds`)
  - `game_push_cancel_on_word_hunt_start` (`word_hunt_attempts`)
  - `game_push_lock_on_round_answer` (`game_session_rounds`)
  - `game_push_lock_on_thirty_six_answer` (`thirty_six_question_answers`)
  - `game_push_on_round_complete` (`game_session_rounds`)
  - `game_push_on_session_change` (`game_sessions`)
  - `game_push_on_thirty_six_answer` (`thirty_six_question_answers`)
  - `game_push_on_this_or_that_pick` (`this_or_that_round_answers`)

  The plan expected four, with `game_push_on_%`. The build added four lock-only and cancel-only triggers.

- **The timers** that the push code's 250 ms valve depends on:

  ```sql
  show lock_timeout;
  show deadlock_timeout;
  ```

  The valve assumes `deadlock_timeout` is 1 s. If the hosted value is lower, the margin shrinks.

- **The jobs:**

  ```sql
  select jobname, schedule, active from cron.job order by jobname;
  ```

  Expected among them, each active: `expire-snakes-sessions`, `expire-word-hunt-sessions`, the 36 Questions expiry, the session-games expiry, and the scheduled-notifications worker. The repository cannot show whether the hosted project runs them.

- **The one query the research asks for: does a game card already ring as a "New message"?**

  ```sql
  select m.media_type, o.state, o.last_error_code, count(*)
  from public.message_notification_outbox o
  join public.messages m on m.id = o.message_id
  where m.media_type in ('game', 'game_trail')
  group by 1, 2, 3
  order by 1, 2, 3;
  ```

  Rows in state `done` with no suppression code mean a card's move already rings as a chat push. With this phase, a move would then ring twice, once for each partner. The fix would be a chat-side change on `main` (leave `game` and `game_trail` messages out of the chat push), not this plan's.

### Then, on two phones

Use phones A and B, signed in as a couple. Delivery itself is the one thing no test here can show.

**Notifications**

1. A starts Snakes and Ladders. B joins from the card and rolls. A, with the app closed, gets "Your move" / "Snakes and Ladders is waiting for you." within about two minutes. A taps it: the board opens once, with B's move replayed, and the start route's redirect does not wipe it.
2. A and B are both in the game, rolling in turn: neither gets a notification.
3. B rolls, and A opens the game within the minute and rolls: A gets nothing.
4. A plays the game to 100 with B's app closed. B gets "Snakes and Ladders" / "Your game has finished. Open Attune to see it.". Tapping it opens the result.
   - B watches the win on the board, sees the result, then locks the phone: no notification.
   - B's app closed: the notification at about a minute, as above.
   - B opens the result from the hub or the chat card about thirty seconds after the end: no notification.
   - B in flight mode from just before the end: it arrives (expected: the phone could not say the result was seen).
5. A starts Word Hunt. B joins while A's app is closed. A gets "Word Hunt" / "Your partner has joined. Open Attune to play.". If A starts hunting within the minute, A gets nothing (the cancel on Start).
6. This or That: A picks and waits two hours (or the row is backdated), then sends a reminder. B gets "Your move" / "This or That is waiting for you." at once. Under contention the reminder may say "The reminder could not be sent yet."; a second tap sends it.
7. 36 Questions and Truth or Dare: one answer each way, with the other phone closed. A 36 Questions chapter invitation arrives as the server's invitation push and opens the chapter.
8. B turns notifications off in Settings: A's move brings B nothing. B sets a quiet state: the same. Neither phone shows A anything about it.
9. A move made at 22:30 local, with the game idle for more than 15 minutes: the notification arrives at 08:00. The same with both playing: it arrives.

**Taps, the Safety lock and accounts**

10. The Safety lock on B: a notification tapped while locked opens the game only after the PIN, and no banner shows over the lock.
11. **Quick exit while a tap is being read** (above all on iOS): only the decoy shows. Nothing opens over it.
12. **A cold start** with a notification tapped while sign-in is still loading: nothing opens. The tap is not replayed into a game.
13. B signs out and another account signs in on the same phone. Tapping A's old notification opens Games (the hub), and nothing of A's.
14. A tap for a game that has ended opens its result.
15. A Mirror or Paint Ball invite tap opens what its chat card opens. Tapped twice, it opens a second copy, as a card does.
16. A leaves a Snakes and Ladders game while B has a "Your move" pending: B gets nothing.
17. The relationship is paused with a notification pending: it never arrives.

**Banners**

18. No "Your move" banner shows over the board of the game it is about, even with that game's settings sheet open. A banner about another game still shows, over a game and elsewhere. No banner shows over the lock or the decoy.

**Whose move**

19. Games, In play, on both phones at once:
    - After A answers a Truth or Dare card, A reads "Waiting for {B}" and B reads "Your turn".
    - After B taps Next, B reads "Your turn" and A reads "Waiting for {B}".
    - The same pair after a This or That pick, and after its reveal (whoever picks the next deck reads "Your turn").
    - **At the start of a This or That round, both read "Your turn"** (decision 45 reversed).
    - When A finishes a Word Hunt first, A's row and A's chat card switch to "Waiting for {B}" on returning from the game, and B's row does not change.
20. A landing button says "Open game" only where the server names nobody: for example, This or That's last round once both have picked (it is revealed, and no next card is chosen). After any earlier round's reveal it says "Your turn" to whoever chooses the next card and "Waiting" to the other. The hub row shows no line where the button says "Open game".
21. **Account switch on one phone:** A opens Truth or Dare and This or That, signs out, and B signs in.
    - B sees B's own turn, B's partner's name, and B's own custom questions, never A's.
    - In the chat, B's partner name can be A's partner for one round trip (`chat_screen.dart`, outside Games).
22. A 36 Questions chapter played to its end by the couple completes, as before (the caller check lets a member through).
23. A relationship is ended with games in play: on the former partners' phones, no game of that chapter says whose move it is, opens, or lists.

**Look and sound**

24. The header's title is on one line on the narrowest phone ("Snakes and Ladders", drawn smaller). Check also with an iPhone's wider system font.
25. "Back to games" from a game opened from a chat card leads to Games, and Back from there leads to the chat. From hub → landing page → game, "Back to games" returns to that same hub, with no second hub on the stack.
26. The gear's Leave row in each game:
    - "End this game" in Snakes and Ladders;
    - "Stop looking" on the hunt, and "End this hunt" on Start, in Word Hunt;
    - "End journey" in 36 Questions, Your journey included;
    - "Leave game" in Truth or Dare.
27. Word Hunt's "End this hunt?" body ("…A hunt can be ended only while neither of you has started looking."), against a partner who already started: the end is refused and "This hunt could not be ended. It may already have begun." shows above Start.
28. The card's flip sound, against the truth and the dare that follow it. A result opened from Past games is silent. A 36 Questions chapter opened with every round already revealed is silent.
29. Coming back to Snakes and Ladders mid-move: one step sound, not eight.
30. The tutorial's hand on the smallest phone: whole, on the screen.

No feature flag guards Games (your decision of 2026-11-23).

### Appendix A: decisions made during the build

Each was made by the controller on the owner's behalf and can be reversed. "If wrong" is what it costs.

- **Build.** the research's other thirteen owner questions are answered with its recommended answers and written into the plan as decisions marked "owner may reverse" — as in phases 4a and 4b *If wrong:* each is named in the plan with what reversing costs.
- **Build.** the plan's rewording of five This or That "both of you" sentences is taken OUT (the owner's guidance of 2026-10-15: sentences about each person are left alone, e.g. "until both of you answer") *If wrong:* five sentences to reword later.
- **Build.** tests outside Games that pin moved or removed lines beyond the five the research named (text_scale_routes_test.dart, documentation_registry_related_modules_test.dart, and others the plan names) are covered by the owner's approval of "the tests outside Games that pin those lines"; any other file outside Games is raised first *If wrong:* a test file the owner did not expect in the diff.
- **Task 1.** one tidy round — M1: block 14 calls the helper as b for recipient b and asserts no row ("never the actor" was pinned by nothing); M3: the helper AND the cancel take the session row's lock first (`… FROM public.game_sessions WHERE id = … FOR UPDATE`), so "at most one pending push" no longer rests on every caller already holding it — done here, in File A before it is ever deployed, so Task 2 need not restate Task 1's functions; the header states the lock order (session, then queue) *If wrong:* a move's write waits on its own session row, which it already holds.
- **Task 1.** M2 (a recipient's own move that does not write game_sessions cancels nothing: Word Hunt's Start and guesses, Truth or Dare's card draw — an inviter who starts playing within the minute still gets "Your partner has joined") is a plan gap, closed in Task 2: cancel-only triggers for Word Hunt's attempt and Truth or Dare's new round (the spec: not to a player evidently in the game) *If wrong:* two small triggers more in File B.
- **Task 1.** the controller read the tidy round's migration diff (the header's lock-order lines; one locking SELECT in the sql-language cancel; FOR UPDATE on the helper's existing read) and accepts it without the scoped look first planned: it is the reviewer's own recommendation, word for word, proven by a rebuild; Task 2's review exercises the lock under two connections *If wrong:* a lock taken in the wrong place shows as a deadlock in Task 2's race script.
- **Task 2.** the lock stays a row lock on the session, taken FOR NO KEY UPDATE (File A edited in place at :99 and :138 — never deployed; File B's lock-only trigger at :229): push code still excludes other push code and every update of the session, but no longer waits behind an insert that only references it *If wrong:* none found; all three race scripts pass under it.
- **Task 2.** C1 is fixed by ORDER as the reviewer proved — a BEFORE UPDATE lock trigger on game_session_rounds, Truth or Dare only, takes the session before the statement touches the card message — AND by a safety valve of the controller's on top: every push function that can wait on a lock (the helper, the cancel, each trigger function, each lock-only trigger) runs with a short lock_timeout of its own (`SET lock_timeout` on the function), so a wait inside push code ends in a caught 55P03 (a WARNING, the push lost, the write lands) long before the deadlock detector (1 s) fails the OTHER transaction. The order closes the pairs we know; the valve closes the ones nobody has traced — a future function that takes the card message before the session cannot be made to fail by push code. Proven by a two-connection test of C1 with the order trigger REMOVED: both the answer and the Leave land *If wrong:* under real contention longer than the timeout a push or a cancel is lost (a late or missing "Your move"), which is the trade the owner's rule implies: a push lost is a small thing, a move that fails is not.
- **Task 2.** the lock-only triggers that were not in the brief (36 Questions' BEFORE INSERT; Truth or Dare's BEFORE UPDATE; the draw's cancel as BEFORE INSERT) are accepted without a question to the owner: they are inside the approved push, in the Games migration range, take one row lock each, queue nothing and never fail a write; the owner is told in the phase notes *If wrong:* two triggers to drop.
- **Task 2.** I1, m1, m2 join the round — block 3 lets user_a pick last; a contract or race case for each lock rule (the round trigger's restriction to Truth or Dare and This or That; the lock-only trigger's exception handler; Task 1's lock on its own); the header's lock order and "five refusals" corrected; race cases added for a Truth or Dare answer against Leave and against the expiry sweep. m3 is closed by FOR NO KEY UPDATE.
- **Task 2.** the valve's guarantee is worded as it is — "lock_timeout makes a wait inside push code give up after about 0.3–0.4 s; in a lock cycle it protects the other transaction only when that transaction had been waiting less than about (deadlock_timeout − that give-up, summed over the push triggers that wait); it narrows unknown deadlocks into lost pushes; it is not a guarantee. The guarantee for the known paths is the lock order: the session first." — in both headers (N2), and in the phase notes; the controller's own earlier wording ("long before the deadlock detector can fail the other transaction") was too strong *If wrong:* none, a comment.
- **Task 2.** the reminder is left failing on a lock timeout (A(v)): "could not be sent yet", the stamp rolled back, sent again by a second tap *If wrong:* a reminder that fails once under contention.
- **Task 2.** N1 is NOT fixed — on a Leave the session row is held, so no other push path of that session can be holding a queue row; the holders left are the worker's claim (commits at once) and the relationship lifecycle (which is cancelling the row anyway); exempting the abandon's cancel from the timeout means re-opening the valve's code for a case reproduced only by holding a row by hand *If wrong:* a stale "Your move" for a game that was just left, in a rare overlap; listed for the owner.
- **Task 2.** the controller checked ba4a82de's migration diff holds no changed line that is not a `--` comment (counted: 0) and accepts the round *If wrong:* none (comments and a script's output).
- **Task 3.** I-1 — a plan defect, fixed as the reviewer proposes: word_hunt_decline_session is NOT restated at all (File C drops it; the function stays exactly as wh1 left it, for the old app), and a NEW function word_hunt_end_session(p_session_id uuid, p_expected_status text) in the shape of snakes_end_session ends a hunt only in the state it was asked about: 'invited' → an invitation; 'active' → only while no attempt row exists (else GAME_IN_PROGRESS); another state → STATE_CHANGED; abandoned → ok, existing true. This amends the plan's Task 3 and what Task 11 calls *If wrong:* one more function to deploy; the old app is untouched either way.
- **Task 3.** the Minors join the round — a block pinning the delegated block's place (after INVALID_INPUT); outsider, paused and archived through game_invite_create for the two games; "the same key again → the same game" for Snakes and Ladders too; race cases for Word Hunt (Cancel against Join; End hunt against Start) and for two ends at once.
- **Task 3.** phase 4b's note ("if the partner's winning roll lands between Leave game's check and its write, the server would mark a finished game as ended") is WRONG of the server — the old decline's own guard answers existing:true for a completed game; phase 5's notes correct it *If wrong:* none (a note).
- **Task 3.** Files A, B and C were each edited IN PLACE during their review rounds, against the plan's "a committed migration is never edited again" — accepted for this phase because none of them has been pushed or deployed (the rule protects a database that has already applied a file); from the moment the owner deploys, a change is a new file *If wrong:* none while nothing is deployed.
- **Task 5.** one tidy round — M1: addition 1 gains `AND v_round <= v_total`; M3 + M5: addition 4's two OR EXISTS are each guarded by `v_type = 'this_or_that' AND v_status = 'active'`, so they cannot be true for another game's round or a session that is not in play (and the other types no longer pay the two probes), with a 36 Questions and a Mirror block run after a This or That pick exists; M4: the block's comment says what its Word Hunt part does and does not prove. M2 left: the app reads (f,f) as "Your turn" for Word Hunt and opening the hunt sweeps it *If wrong:* a lapsed player reads "Your turn" until the hunt is next read.
- **Task 6.** concern 1 — "Back to games" goes back TO the hub when the hub is ANYWHERE under the game (popping the landing page with the game), and puts the hub in the game's place only when no hub is under it. The plan's decision 9 looked only directly under the game, but the main way into a game is hub → landing page → Play, and a second hub on the stack is nobody's intent *If wrong:* from a game, "Back to games" skips the landing page the player came through; owner may reverse (one condition).
- **Task 6.** one fix round — the ruling on "Back to games" implemented as the reviewer probed it; I-1: the hand-off timer does nothing while its route is not the current one (a sheet or dialog is open over it), with a test; M-1: the scan also catches a route pop written as Navigator.pop / context.pop on a screen; M-2: a test holds 'gamesHub' to the router's name; M-3: the re-pointed tests' names and comments made true and one assertion each that the opener is under the hub; M-4: the Truth or Dare watching-screen Leave test; M-5: the pageless-route guard; M-7: the doc comment *If wrong:* a larger fix commit.
- **Task 6.** the plan's pre-flight table and Task 6's interface still name gamesHubIsUnder; the code's names are `@visibleForTesting LocalKey? gamesHubBelow(GoRouter)` and `@visibleForTesting const gamesHubRouteName = 'gamesHub'` — later tasks are told in their dispatches, the plan's text is not edited mid-build (the phase notes record it) *If wrong:* a later implementer trusting the plan's name gets a compile error and reads its dispatch.
- **Task 7.** one tidy round — M1: the characterisation test asserts WHERE each parameter travels (path, query or extra) for every destination; M2: the large-text test asserts the two game cards and the trail line are found before measuring; M3: the comment at games_untouched_test.dart:162-163; M4: the doc paragraph and the import's place. The literal 'gamesHub' stays (gamesHubRouteName is @visibleForTesting; a test holds the literal to the router) *If wrong:* a slightly larger commit.
- **Task 7.** the controller read c6fc2d68's lib diff (a doc paragraph moved and reworded; one import line moved; no behaviour) and accepts the round on the two reported mutations — test and comment changes to an approved task *If wrong:* a test weaker than it reads; the final review looks at the routes again.
- **Build.** the owner's rule of 2026-12-04 (memory no_backward_compat_prelaunch: "we haven't launched yet" — no older app builds exist; server and app ship together) applies to the rest of this phase. From Task 8 on, no task builds or tests a fallback for an OLDER SERVER or an OLDER APP: Task 10 calls snakes_end_session with no read-then-decline fallback; Task 11 calls word_hunt_end_session with no fallback to word_hunt_decline_session; Task 12's "an old server answers nothing" rows are dropped (the app reads the new server's answers); decision 45 (This or That's (false, false) treated as naming nobody because an old server answers it in every state) is REVERSED by its own condition ("owner may reverse once File E is deployed everywhere" — with server and app shipping together it always is): on the new server (false, false) at a round's start means nobody has picked, which the app reads as it reads every other game's (false, false). The old functions the SQL tasks deliberately kept (snakes_decline_session, word_hunt_decline_session) stay in the database: removing them is not this phase's and costs nothing to leave. Existing dev/test data is still migrated without loss *If wrong:* if an older build did exist, its Leave would use the old decline (still present) and its This or That card would be silent at a round's start; both acceptable.
- **Task 8.** C1 is a defect with a clear fix and a precedent in the app (not a design question, so not sent to Fable): after the `mounted` check, openGameFromPush (and the hub fallback) returns without navigating when the Safety lock's own rule says the app must not show content — shouldSuppressForegroundPush(container.read(safetyLockProvider), the path of the router's top page) — and when nobody is signed in; both read through the container taken before the await; tests for both outcomes (the game, and null → hub) failing against the current code. M3: a test that game_invite and game_reminder about the game in front still show their banner. M2 accepted (it matches a chat card; reachable only from the older invite push) *If wrong:* a second copy of a non-launch game's screen on a double tap.
- **Task 10.** one tidy round — M2: an account switch inside onCall('declineSession') in the Join race test, asserting the returned reading's viewerId is the account signed in at the re-read; M1: the three comments say "nothing was ended" (comments only in the two screen files) *If wrong:* none.
- **Task 11.** the Minors are deferred, none affects a player beyond a moment: M1 (the refusal line vanishes if the gear's Leave game is tapped while the hunt is re-read after GAME_IN_PROGRESS; word_hunt_game_screen.dart:478) goes to Task 14, which edits that function; M2 (a 36 Questions test named for the Join race that cannot fail without whileStatus — the sibling and the source tests catch it), M3 (a stale GAME_IN_PROGRESS comment), M4 (raw non-breaking spaces instead of escapes), M5 (no test that back mid-end throws nothing; the code checks mounted after every await) → the final review. The 36 Questions landing page reading the chapter again on resume is phase 3b's unchanged controller (onResume) *If wrong:* none for a player.
- **Task 12.** I1 fixed as the reviewer recommends (a defect with a clear smallest fix, not a design question): after a give-up, a find that ends the attempt, and a time-up that ends it, Word Hunt's game screen invalidates gameCardProvider(sessionId), so the hub row and the chat card re-read and say "Waiting for {name}"; a test per write; no SQL, no shared file. The landing-path premise accepted as noted (no state writes it). M1 → the owner's list; M2 → the final review *If wrong:* one extra card read per finished attempt.
- **Task 12.** the controller read da2d2a90's lib diff (a 12-line helper, three calls, one ref.listen on the hunt's own reading that invalidates a DIFFERENT provider — the card — from a listener callback, never in build, only on the non-terminal → terminal edge while the clock reads zero) and accepts it without a re-review: it reworks nothing that existed, each path pinned by a test that fails alone *If wrong:* one extra card read per finished attempt.
- **Task 13.** a DESIGN question (how the games' account follows the app's sign-in across the hub, the landing pages, the chat's game card and the partner's name) — sent to Fable for analysis and a recommendation before the fix round, per the owner's instruction of 2026-12-05.
- **Task 13.** Fable's Option A adopted as written, including its eight-line remedy for the residual (a second account's failed first name read keeps the first account's partner name) if the design file's remedy stays inside Games; its successor table for the re-pointed Task 13 tests and its 13 pinning tests are the fix round's test list *If wrong:* every games provider now depends on the auth state; a change of user id rebuilds them all once.
- **Task 13b.** a NEW task, added before the phase closes (the reviewer graded it Important; not a design question — the design of Task 13 applies as is): Truth or Dare's and This or That's own account-id providers follow the app's sign-in through the same authStateProvider body (with the same fallback), and everything in those two games that reads them follows; no signature changes; inside Games only *If wrong:* one more task; the plan's count becomes 22.
- **Task 14.** "End journey" on Your journey too is accepted (the same leave and the same question; one label for one action) — owner may reverse in one line.
- **Task 15.** (1) option B — the hand is kept whole inside the SCREEN (the coach's own coordinate space clamped to what is visible), not inside the tutorial's narrower area: the three tutorial pictures stay as they are, cut hands are still fixed, and the new tests already check "inside the screen"; this amends the brief's formula. (2) Yes: regenerate Word Hunt's past_games.phone.png — the change IS fix 3, intended; open it and say what is seen. The title deviation accepted (titles that fit unchanged, pixel for pixel) *If wrong:* none for a player.
- **Task 17.** one tidy round — M2: the two tap-target guidelines added to the hub's accessibility test at the largest text size (a guarantee lost by the deletion; the owner treats accessibility as first-class); M1: the coming-soon tap aimed AT the card so it can fail; M4: the stale comments in Games test files (comments only). M3 recorded *If wrong:* none.
- **Task 19.** the controller fixed the Minor itself (documents only, approved files): the two Note cells read "Built; held back from launch (coming soon)." and §13 "built; coming soon at launch" — commit below.
- **Task 20.** one fix round, words only — I1: the two sentences say what the notifications really say (that it is your move, that your partner has joined, that a game finished — never what anyone answered, picked or rolled, and never a tone); M1: the reminder "is sent as a notification" without promising it reaches the partner; M2, M3, M5 corrected to the app as built; M4: the imports in order (helps the owner's merge). Facts only from the sources and the code *If wrong:* none.
- **Task 20.** the controller read the round (words only, as ruled, each before/after in the report) and accepts it without a re-review *If wrong:* a sentence to adjust after the owner reads the list.
- **Task 21.** Task 21 is test-only and adds no production code; its task review is folded into the whole-phase review, which is told to check it (the 1346-case test's lists and its controls; the count explanation; the SQL quiet_hours claim) *If wrong:* none, the final review reads it.
- **Final.** I1 is a DESIGN question — sent to Fable for a recommendation before the fix wave (owner's instruction of 2026-12-05).
- **Final.** Fable's Option 2 adopted as written; the extension of the owner's decision 1 ("you are not told a game has finished if its result has already been on your screen") is taken on the owner's behalf as within the spirit of decision 1 ("cancelled if the recipient plays") and of the push file's own rule — owner may reverse (drop the RPC call); an eighth migration (…100070) in the same push *If wrong:* a finished-game push not sent to someone whose result screen was shown but who did not look at it.
- **Final.** the fix wave (one dispatch, a fresh Opus implementer): I1 per the design; I2 — "End this hunt?" body replaced by a true sentence, owner may reverse the words: "This ends the hunt for you and {name}. A hunt can be ended only while neither of you has started looking." (or the strings file's equivalent with the name rule); I3 — for-the-owner.md's deploy section: the eight files sort before migrations already deployed, so `supabase db push` refuses them without --include-all; both choices written out (push with --include-all — safe today, none of main's later files restates an object they touch — or rename them past main's last migration at merge), with the check that nothing later restates them; M2 — check 20's example corrected; M3 — the manual's "when a game finishes" sentence true for a Word Hunt finished by the hourly sweep; M1 (a 36 Questions Cancel that lost to Join closes silently) → the owner's list (product).

### Appendix B: small findings left open

Found by reviews and left on purpose. None blocks the device gate.

- **Task 1.** a quiet state or pushes-off is checked only when the row is queued — a person who goes quiet within the minute (or before 08:00 for a deferred row) still gets the push; every other push type in the project works the same way — FOR THE OWNER
- **Task 1.** a declined or lapsed game cancels only its game_turn rows; its game_invite row is left (decision 23; almost always already sent); a statement timeout inside the push code would still abort the move (theoretical: every lookup is indexed) — FOR THE OWNER
- **Task 2.** a move made in the same instant a relationship ends can queue a push that the lifecycle's cancel misses, and the worker never re-checks the relationship before sending (Task 1's class; the lifecycle and the worker are outside Games) — FOR THE OWNER
- **Task 2.** a Leave's cancel of pending pushes is dropped if a queue row is held longer than the push timeout — a stale "Your move" for an abandoned game, rare; one Truth or Dare answer can wait up to ~1 s under contention on its session's row (three push waits of 0.3–0.4 s); push WARNINGs in the server log now also mean a push lost to contention; the valve's margin depends on the server's timers (measure lock_timeout and deadlock_timeout on the hosted project) — FOR THE OWNER
- **Task 4.** nothing pins that an outsider takes no lock in complete_thirty_six_chapter — a later edit moving the member check into an IF after the FOR UPDATE would pass all ten blocks (the current code is right: the check is inside the locking SELECT's WHERE); a two-connection test or a header line would pin it — for the final review
- **Task 5.** Word Hunt's lazy 10-minute deadline is not read by the whose-move function — a player whose time ran out but whose attempt has not been swept still reads "Your turn" on the card until the hunt is next opened — for the final review / FOR THE OWNER
- **Task 6.** backToGames finds a page that holds its pop only through PopScope widgets on pages kept built; no test pins that a holding page outside the pages between is ignored; the scan's file-wide allowances would let an identical new pop in that file through; the hold check walks the navigator's tree once per tap — for the final review
- **Task 7.** the card tap's comment at chat_screen.dart:4379-4383 still describes the old picker sheet (the chat screen may change in only three places in this phase) — FOR THE OWNER / a chat-side cleanup on main
- **Task 9.** the reminder test does not pin that the RPC is awaited before `return true` (a return moved above the call would pass and swallow refusals); the report miscounted the reminder's refusals (seven raises) — for the final review
- **Task 12.** under the app light theme a hub In play row with a line is 71 px and one without 68 px (a loading row has the same gap today) — FOR THE OWNER
- **Task 13.** game_message_bubble.dart draws a card's old value while it re-reads — a first account's label for one round trip only when a sign-in link replaces the account with a chat on screen — for the final review
- **Task 13b.** Truth or Dare's truthOrDareSessionHistoryProvider (truth_or_dare_providers.dart:275) still ref.reads the id (masked: the history screen invalidates it on every open); This or That's landing nudge check (this_or_that_game.dart:135) uses the kept sessionRoundsProvider, so a second account may not be offered "Nudge" until it opens the game once (can only hide a nudge); no test that a write does not run again on an account change, nor for This or That's partnerNameProvider / partnerCustomQuestionsProvider across a switch — for the final review
- **Task 15.** the origin part of the hand clamp is untested (every edge test has the coach at (0,0); dropping `- _origin` would pass while a padded tutorial's hand hung ~20 px off screen; one test with the coach inside EdgeInsets.only(left: 20, top: 20)); the hand is kept inside the screen, not the area left by the home indicator or the keyboard — for the final review
- **Task 16.** Word Hunt's witness keyed on the account signed in now, not the reading's viewer (one frame after a switch could make an old result sound, rarely); a "not found" reading counts as unfinished in all five routers (a transient not-found then completed could sound an old result); no router-level test of the gate's error then Try again on a finished game — for the final review
- **Task 18.** the replace-scan allowance matches file plus line text (a second identical replace in that file would pass — count and expect 1); the onboarding re-point is checked by source only (no widget test taps This or That in Ask2RevealStep under a real GoRouter and goes Back) — for the final review; old route strings in lib/app/text_scale_policy.dart:45 ('/customQuestion') and test/app/text_scale_policy_test.dart:144-149 (outside the approved files) — FOR THE OWNER
