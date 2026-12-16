# This or That: All at Once — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Each partner answers all ten This or That questions at their own pace and locks them in; the second lock-in reveals every answer and finishes the game, and each partner then watches a reveal reel.

**Architecture:** The server keeps per-player state in a new private table (`this_or_that_players`: locked_at, reveal_seen_at). Answers stay in the private `this_or_that_round_answers` until the second lock-in, which copies them onto the rounds, completes the session and works out the score in one transaction under the session lock. The app reads one new state RPC (`this_or_that_play_state`) for the router, the waiting screen and the chat card. The between-rounds chooser, the per-round reveal and the per-round push are removed.

**Tech Stack:** Flutter, Riverpod, GoRouter, Supabase (Postgres plpgsql, SECURITY DEFINER RPCs).

**Spec:** docs/superpowers/specs/2026-12-13-this-or-that-all-at-once-design.md

**Phases (told to the owner):** 1 = Task 1; 2 = Tasks 2–3; 3 = Tasks 4–5; 4 = Tasks 6–7.

## Global Constraints

- On main, on top of the owner's uncommitted edits; no commits, no stash, no reset. No deploys (the owner runs `supabase db push`).
- SQL is run only on local `attune_spec3a`: `psql -X -q -v ON_ERROR_STOP=1 -d attune_spec3a -f <file>`. Never `attune_test`, never the hosted database.
- Never `dart format` an existing file; new files may be formatted.
- Chapter gating: never CREATE or GRANT a gated function under its public name (`session_game_round_state`, `this_or_that_round_state`); replace its `__ungated` body.
- A partner's answer is never readable (screen, push, card, API) before both have locked in.
- Pushes use the existing neutral kinds only (`game_queue_turn_push(session, recipient, 'turn')`; the `ended` push comes from the session-change trigger). No push names the partner.
- Wording: the partner's name when known, "your partner" otherwise (`thisOrThatPartnerLabel`), never "Partner"; full sentences.
- Reuse: `ThisOrThatPickCards`, `ThisOrThatCard`, `ThisOrThatCardRow`, `ThisOrThatGameScaffold`, `GameRoundCount`, `GamePrimaryButton`/`GameSecondaryButton`, `GameCoach`. No second versions.
- Targeted tests per task; the This or That baseline has 31 known failures (scratchpad `tot_b`, normalised in `b1`); no new failures beyond it.
- Expiry: invite 48 hours (unchanged); active game 72 hours from `started_at` for both to lock in.
- Nudge: available 2 hours after the caller locked in, at most once every 4 hours, only while the partner has not locked in.

## Review Focus

1. Both partners lock in at the same moment: the reveal and the completion happen exactly once (the session row lock). Test: a second `lock_in_this_or_that_answers` call by either player after completion returns `revealed: true` and changes nothing (Task 1).
2. A pick still in the offline outbox when Lock in is tapped: the server refuses ("Answer every question first"); the app flushes the outbox first and, if the refusal still comes, says so and stays on the review (Task 3).
3. Reading the round state as the partner before the reveal returns no choice for the other player's side (Task 1).
4. A game started under the old rules, with round 1 already revealed: the answering flow shows that round's pick fixed (not changeable) and lets the rest be answered; lock-in works (Tasks 1 and 3).
5. The reveal opened again after it was first opened (another phone, or the app killed mid-reel): it goes to the end screen without the celebration (Task 5).

---

### Task 1: Server — all-at-once rules

**Files:**
- Create: `supabase/migrations/20270113100500_this_or_that_all_at_once.sql`
- Create: `supabase/tests/this_or_that_all_at_once_contracts.sql`
- Delete: `supabase/tests/this_or_that_chooser_alternates_contracts.sql` (its functions are dropped)
- Modify: `supabase/tests/this_or_that_game_hardening.sql` where it asserts the current-round-only rule or the per-round reveal (replace those assertions with the new rules; keep the rest)

**Interfaces:**
- Produces (all `SECURITY DEFINER`, `SET search_path = public`, EXECUTE revoked from PUBLIC/anon, granted to authenticated unless noted):
  - table `public.this_or_that_players(session_id uuid REFERENCES game_sessions ON DELETE CASCADE, user_id uuid REFERENCES auth.users ON DELETE CASCADE, locked_at timestamptz, reveal_seen_at timestamptz, PRIMARY KEY (session_id, user_id))`, RLS on, all privileges revoked from clients.
  - `submit_this_or_that_answer(p_round_id uuid, p_choice text) RETURNS boolean` — same signature; any unrevealed round of an active session may be answered or changed, in any order; refused with `'Answers are locked in'` when the caller has locked in; still refused `'Round is already revealed'` on a revealed round; never reveals; returns false.
  - `lock_in_this_or_that_answers(p_session_id uuid) RETURNS jsonb` → `{"revealed": bool}`. Locks the session row `FOR UPDATE`; member, `game_type='this_or_that'`; a `completed` session returns `{"revealed": true}` unchanged; otherwise `status='active'` required; refused `'Answer every question first'` unless the caller has a row in `this_or_that_round_answers` for every round of the session. Idempotent for the caller. Sets the caller's `locked_at`, calls `public.move_game_card(p_session_id, auth.uid())`. If the partner has not locked in: `public.game_queue_turn_push(p_session_id, partner, 'turn')`, returns `{"revealed": false}`. If the partner has: for every round not yet `both_answered`, copies both answers and submitted times onto the round, `both_answered = true`, `reveal_triggered_at = now()`; upserts `game_questions_seen` as `submit_this_or_that_answer` did; updates the session `status='completed'`, `match_count` (rounds where answer_a = answer_b), `total_rounds_completed = total_rounds`, `current_round = total_rounds`, and the completion timestamp column `complete_this_or_that_session` sets; returns `{"revealed": true}`.
  - `mark_this_or_that_reveal_seen(p_session_id uuid) RETURNS boolean` — member, session `completed`, else refused `'Game is not finished'`; sets the caller's `reveal_seen_at` when null; returns true only for the call that set it.
  - `this_or_that_play_state(p_session_id uuid) RETURNS jsonb` → `{"my_answered_count": int, "partner_answered_count": int, "my_locked_at": ts|null, "partner_locked_at": ts|null, "my_reveal_seen_at": ts|null}`; NULL for a non-member or when `public.chapter_rpc_open('session', p_session_id)` is false (signed-in caller). Counts come from `this_or_that_round_answers` for the session's rounds.
  - `this_or_that_round_state__ungated` — body as 20270113100300 minus the `next_chooser_id` key.
  - `session_game_round_state__ungated` — the This or That branch becomes: active session → waited = caller if the caller has not locked in, else the partner if the partner has not; `RETURN QUERY SELECT (v_waited <> v_user), (v_waited = v_user)`. The Truth or Dare branch and the fall-through are kept verbatim from 20270113100300.
  - `game_push_on_round_complete` — body as 20270113100300 with `v_game_type = 'truth_or_dare'` only (the This or That branch and its cancel are removed).
  - `DROP TRIGGER` for `game_push_on_this_or_that_pick` on `this_or_that_round_answers` (no push per answer); keep the `bump_this_or_that_answer_version` trigger (it is what refreshes the partner's screen).
  - `request_this_or_that_reminder(uuid)` — rule becomes: caller locked in ≥ 2 hours ago, partner not locked in, existing 4-hour rate limit kept.
  - `expire_stale_session_games()` — the This or That active rule becomes `status='active' AND COALESCE(started_at, created_at) < now() - interval '72 hours'`; everything else verbatim from 20260934100000.
  - `DROP FUNCTION` `choose_this_or_that_next_question(...)`, `this_or_that_chooser(uuid, integer)`, `complete_this_or_that_session(uuid)` (after every replacement above no longer calls them; check with `grep` in the migration and `\df` locally).

- [ ] **Step 1: Write the contract test** `supabase/tests/this_or_that_all_at_once_contracts.sql`, in the style of the deleted chooser test (`BEGIN; … ROLLBACK;`, `pg_temp.as_user`, `pg_temp.expect_refused`, two users and a relationship, an active `this_or_that` session of 10 rounds with `started_at = now()`). Each block raises on failure:
  - `[any_order]` user A answers rounds 7, 2, 10 then changes round 2: no error, round rows untouched (`both_answered` false, `answer_a` null).
  - `[hidden]` A answers all 10, B answers all 10, neither locked: as B, `this_or_that_round_state` shows `answer_a` NULL on every row; as A, `answer_b` NULL.
  - `[lock_needs_all]` B with 9 answers: lock refused `'Answer every question first'`.
  - `[first_lock]` A locks: returns `{"revealed": false}`; session still active; `this_or_that_play_state` as B shows `partner_locked_at` not null and `partner_answered_count = 10`; a row for B exists in the turn-push queue table that `game_queue_turn_push` writes (read its name from 20261214100510).
  - `[locked_final]` A submitting again is refused `'Answers are locked in'`.
  - `[whose_move]` as A, `session_game_round_state__ungated` returns `(true, false)`; as B `(false, true)`.
  - `[no_push_per_answer]` B changing an answer queues nothing new for A.
  - `[second_lock]` B locks: `{"revealed": true}`; all 10 rounds `both_answered`; session `completed` with `match_count` equal to the count of equal picks set up in the test (make exactly 4 equal); calling lock again as A or B returns `{"revealed": true}` and leaves `match_count` unchanged.
  - `[seen]` as A `mark_this_or_that_reveal_seen` returns true, then false; as B returns true.
  - `[old_game]` a second session where round 1 was revealed under the old rules (round row `both_answered` true, both private answers present): both answer rounds 2–10 and lock in; completes with 10 rounds both_answered; submitting to round 1 before lock is refused `'Round is already revealed'`.
  - `[expiry]` an active session with `started_at = now() - 73 hours` is abandoned by `expire_stale_session_games()`; one at 71 hours is not.
  - `[outsider]` a third user calling lock, mark-seen and play-state is refused or gets NULL.
  - `[gone]` `to_regprocedure('public.choose_this_or_that_next_question(uuid,integer,text,uuid)')` (match the real signature) and `to_regprocedure('public.this_or_that_chooser(uuid,integer)')` are NULL.

- [ ] **Step 2: Run it to see it fail**
  Run: `psql -X -q -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/this_or_that_all_at_once_contracts.sql`
  Expected: error at `[any_order]` ("Only the current round can be answered").

- [ ] **Step 3: Write the migration** with the Interfaces above. Header comment states the owner decision (2026-12-13, all at once) and that it supersedes 20270113100300's chooser.

- [ ] **Step 4: Apply and run**
  Run: `psql -X -q -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/migrations/20270113100500_this_or_that_all_at_once.sql && psql -X -q -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/this_or_that_all_at_once_contracts.sql`
  Expected: no output, exit 0.

- [ ] **Step 5: Re-run the neighbouring contract tests** `this_or_that_game_hardening.sql` (after updating its per-round assertions), `whose_move_contracts.sql`, `game_turn_push_contracts.sql`, `game_turn_push_answers_contracts.sql`, `game_push_neutral_contracts.sql`, `game_message_contracts.sql`, `session_games_contracts.sql`. Expected: each exits 0, or fails only on an assertion of the removed This or That per-round behaviour, which is then rewritten to the new rule (note each in the ledger).

---

### Task 2: App data layer

**Files:**
- Create: `lib/features/games/this_or_that/data/models/this_or_that_play_state.dart`
- Modify: `lib/features/games/this_or_that/data/repositories/this_or_that_repository.dart` (add three methods; remove `prepareNextRound`, `advanceSession`)
- Modify: `lib/features/games/this_or_that/presentation/providers/this_or_that_providers.dart` (add providers; remove `chooseNextQuestionProvider`, `advanceSessionProvider`)
- Modify: `lib/features/games/this_or_that/data/models/game_round.dart` (remove `nextChooserId`)
- Test: `test/features/games/this_or_that/this_or_that_play_state_test.dart`

**Interfaces:**
- Produces:
  - `class ThisOrThatPlayState { final int myAnsweredCount; final int partnerAnsweredCount; final DateTime? myLockedAt; final DateTime? partnerLockedAt; final DateTime? myRevealSeenAt; bool get iLockedIn; bool get partnerLockedIn; bool get revealSeen; static ThisOrThatPlayState fromJson(Map<String, dynamic>); }`
  - `ThisOrThatRepository.lockIn(String sessionId) → Future<bool>` (revealed), `.markRevealSeen(String sessionId) → Future<bool>` (first time), `.getPlayState(String sessionId) → Future<ThisOrThatPlayState?>`.
  - `thisOrThatPlayStateProvider` = `FutureProvider.family<ThisOrThatPlayState?, String>` (session id); `lockInAnswersProvider` = `FutureProvider.autoDispose.family<bool, String>` that calls `lockIn` and invalidates `thisOrThatPlayStateProvider`, `sessionProvider`, `sessionRoundsProvider` for the session and `activeThisOrThatSessionProvider`.

- [ ] **Step 1: Failing test** `this_or_that_play_state_test.dart`: `fromJson` of `{"my_answered_count":4,"partner_answered_count":10,"my_locked_at":null,"partner_locked_at":"2026-12-13T10:00:00Z","my_reveal_seen_at":null}` gives counts 4/10, `iLockedIn` false, `partnerLockedIn` true, `revealSeen` false; missing counts read as 0.
- [ ] **Step 2: Run** `flutter test test/features/games/this_or_that/this_or_that_play_state_test.dart` → FAIL (file missing).
- [ ] **Step 3: Implement** the model, repository methods (`rpc('lock_in_this_or_that_answers', params: {'p_session_id': id})` reads `revealed`; `rpc('mark_this_or_that_reveal_seen', …)`; `rpc('this_or_that_play_state', …)`), providers; delete the chooser/advance code and every reference (`grep -rn "prepareNextRound\|advanceSession\|chooseNextQuestion\|nextChooserId" lib test`).
- [ ] **Step 4: Run** the test → PASS; `dart analyze lib/features/games/this_or_that` → errors only in files Tasks 3–5 rewrite (router, question source screen), listed in the ledger.

---

### Task 3: Answering all ten, and the review

**Files:**
- Create: `lib/features/games/this_or_that/presentation/screens/answer_flow_screen.dart` (`ThisOrThatAnswerFlow`)
- Create: `lib/features/games/this_or_that/presentation/screens/review_screen.dart` (`ThisOrThatReviewScreen`)
- Modify: `lib/features/games/this_or_that/presentation/screens/question_screen.dart` (one question of the flow: picks save at once, no per-question Lock in)
- Test: `test/features/games/this_or_that/this_or_that_answer_flow_test.dart`; update `test/features/games/this_or_that/this_or_that_question_test.dart` and `test/features/games/this_or_that_question_ui_test.dart` where they describe the per-question Lock in.

**Interfaces:**
- Consumes: `submitAnswerProvider`, `thisOrThatAnswerOutboxProvider` (existing), `lockInAnswersProvider` (Task 2).
- Produces:
  - `ThisOrThatAnswerFlow({required String sessionId, required List<GameRound> rounds, required bool isPartnerA, required String tone, required String partnerName, required ThisOrThatPlayState? playState, VoidCallback? onLockedIn})`.
  - `QuestionScreen` gains `required String? picked`, `required ValueChanged<String>? onPick`, `VoidCallback? onPrevious`, `required int partnerAnsweredCount`, `required bool partnerLockedIn`; loses `onAnswerSubmitted` and its bottom Lock in button.
  - `ThisOrThatReviewScreen({required List<GameRound> rounds, required Map<String, String> picks /* roundId → 'a'|'b' */, required ValueChanged<int> onEdit /* round index */, required Future<void> Function() onLockIn, required int totalRounds})`.

Behaviour (the flow owns the index; the header's `GameRoundCount` shows the question number):
- Opens at the first round with no own pick; at the review when all are picked.
- Tapping a card: it lifts (existing pick-card behaviour), the pick is written to the outbox and sent (the existing save-then-send logic in `QuestionScreen`, kept), and after 450 ms (0 under reduce motion) the flow moves to the next question, or to the review after the last.
- A round already revealed (an old-rules game) shows its pick with `onPick: null`.
- Bottom of a question: "Previous" (`GameSecondaryButton`) from question 2 on, and the line "Your answers stay hidden until you have both locked in." The offline banner stays as it is.
- The partner chip reads "`<Partner>` is answering" / "`<Partner>` is done" (`partnerLockedIn`).
- Coach steps: 1 "Tap the THIS card or the THAT card to choose." (heads); 2 "Answer all ten, then lock them in. `<Partner>` sees nothing until you have both locked in." (heads); 3 "When you have both locked in, every answer turns over." (heads).
- Review: title "Your ten answers"; each row is the question text and a small upright `ThisOrThatCard` of the pick (tap → `onEdit(index)`); primary "Lock in my answers" (`GamePrimaryButton`, busy while sending). Before sending, flush the outbox (retry any pending pick for this session); on a refusal show "Some answers have not reached us yet. Check your connection and try again." and stay.

- [ ] **Step 1: Failing tests** in `this_or_that_answer_flow_test.dart` (mock repository as the existing question tests do):
  - `opens at the first unanswered question` (rounds 1–3 picked → header count 4).
  - `a pick saves and moves on` (tap `tot-card-b` → `submitAnswer(roundId: r1, choice: 'b')` verified; after `pump(450ms)` the question text of round 2 shows).
  - `Previous goes back with the pick shown` (on round 2, tap Previous → round 1 with `tot-card-b` face in the THAT colour).
  - `after the tenth comes the review, and Lock in sends` (verify `lockIn('s1')` called once on tap; twice-tap guarded).
  - `a revealed round's pick cannot be changed` (round 1 `bothAnswered` → `tot-card-a` semantics enabled false).
  - `a refused lock-in says so and stays on the review`.
  - `the partner chip says done when they have locked in`.
- [ ] **Step 2: Run** `flutter test test/features/games/this_or_that/this_or_that_answer_flow_test.dart` → FAIL (missing files).
- [ ] **Step 3: Implement** the flow, review and question-screen changes; update the two older question test files to the new bottom (no "Choose your side"/"Lock in This").
- [ ] **Step 4: Run** the three test files → PASS; regenerate the `question*` shell goldens and add `review` to `this_or_that_shell_golden_test.dart`'s screens; look at them.

---

### Task 4: Waiting after lock-in

**Files:**
- Modify: `lib/features/games/this_or_that/presentation/screens/waiting_screen.dart`
- Modify: `test/features/games/this_or_that/support/shell_screens.dart` (`'waiting'` entry), `test/features/games/this_or_that/this_or_that_reveal_test.dart` (waiting group), `test/features/games/this_or_that_question_ui_test.dart` (waiting test)

**Interfaces:**
- Produces: `WaitingScreen({required String sessionId, required int totalRounds, required String partnerName, required int partnerAnsweredCount, DateTime? lockedAt})`. The per-question fields, the change-pick editor and `onRoundUpdated` go.

Behaviour: header without a round count; the lock seal (`Icons.lock_rounded` on `GameTheme.tile`) and "Your answers are locked in"; `ThisOrThatWaitingMark`; heading "`<Partner>` is answering"; body "`<Partner>` has answered `<n>` of `<total>`. The reveal opens as soon as they lock theirs in." (`n = 0`: "`<Partner>` has not started yet. …"). Nudge button exactly as today, timed from `lockedAt` (2 hours, then 4). The 20-second hand-off to chat and Leave for now? stay.

- [ ] **Step 1: Failing tests** (rewrite the waiting group): `says the partner's progress` ("Ama has answered 6 of 10."), `has no change-pick control`, `the nudge appears two hours after locking in`, `with no name known, says your partner`, `on the smallest phone it fits` (existing `expectNothingClipped`).
- [ ] **Step 2: Run** the waiting group → FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** → PASS; regenerate the `waiting` golden and look at it.

---

### Task 5: Reveal reel, end, and the router

**Files:**
- Modify: `lib/features/games/this_or_that/presentation/screens/reveal_screen.dart` (reel mode)
- Create: `lib/features/games/this_or_that/presentation/screens/reveal_reel.dart` (`ThisOrThatRevealReel`)
- Modify: `lib/features/games/this_or_that/presentation/screens/this_or_that_session_router_screen.dart`
- Delete: `lib/features/games/this_or_that/presentation/screens/question_source_screen.dart` and its tests (`grep -rln QuestionSourceScreen test`)
- Test: `test/features/games/this_or_that/this_or_that_reveal_reel_test.dart`; update `this_or_that_end_test.dart`, `this_or_that_router_reopen_test.dart`, `this_or_that_chooser_test.dart` (delete: the chooser is gone), `this_or_that_question_ui_test.dart` router tests.

**Interfaces:**
- Consumes: `thisOrThatPlayStateProvider`, `ThisOrThatRepository.markRevealSeen` (Task 2), `ThisOrThatAnswerFlow` (Task 3), `WaitingScreen` (Task 4).
- Produces:
  - `RevealScreen` gains `int matchesSoFar` and `VoidCallback? onSkip`; `hasPrevious`/`onPrevious` go; `nextLabel` stays. Reel line under the cards: "`<m>` matches so far" (`m` counts this question). "Skip to our result" (`GameSecondaryButton`) when `onSkip` is set.
  - `ThisOrThatRevealReel({required List<GameRound> rounds, required bool isPartnerA, required String partnerName, required bool celebrate, required VoidCallback onFinished})` — shows rounds in order; Next ("Next answer", last: "See our result") advances; `celebrate` passes to each `RevealScreen`.
- Router rules (`_buildActiveFlow` rewritten; invite/abandoned branches unchanged):
  - `active` and `!playState.iLockedIn` → `ThisOrThatAnswerFlow`.
  - `active` and `iLockedIn` → `WaitingScreen`.
  - `completed` and `!playState.revealSeen` (and not yet finished on this route) → `ThisOrThatRevealReel(celebrate: true)`; on its first build the router calls `markRevealSeen` once (fire-and-forget, errors ignored); `onFinished` → the end screen with the `GameEndWitness` armed (`note(finished: false)` then `note(finished: true)`), so the end celebrates once.
  - `completed` and `revealSeen` → the end screen as today, witness not armed.
  - Play state loading → `_GameLoadingScreen`; its error → the existing "Rounds could not sync" status screen with Try again.
  - The router also invalidates `thisOrThatPlayStateProvider(sessionId)` on every `gameSessionLiveProvider` event and in `initState`, like the other two reads.

- [ ] **Step 1: Failing tests:** reel — `turns over each question in order` (Next ×9 → "See our result"), `counts matches so far` (rounds with picks a/a, a/b, b/b → question 1 "1 match so far", question 2 "1 match so far", question 3 "2 matches so far"; "No matches so far" for 0), `Skip goes to the result`, `a match bursts once on that question when celebrating`, `nothing celebrates when celebrate is false`. Router — `active and not locked opens the answering`, `locked opens waiting`, `completed and unseen opens the reel and marks it seen once`, `completed and seen opens the end without celebration`.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement**; delete the question source screen and the chooser test.
- [ ] **Step 4: Run** the This or That test folder and `test/features/games/this_or_that_*.dart` → no failures beyond the baseline; regenerate `reveal*` and `end*` goldens and look at them.

---

### Task 6: Chat card and the hub

**Files:**
- Modify: `lib/features/games/presentation/providers/game_card_provider.dart`
- Modify: `lib/features/games/presentation/widgets/game_message_bubble.dart` (`gameCardLabel`, `gameCardOpensResult`)
- Test: `test/features/games/game_card_label_test.dart`, `test/features/games/game_card_opens_test.dart`, `test/features/games/game_card_provider_test.dart`

**Interfaces:**
- Consumes: the `this_or_that_play_state` RPC (Task 1).
- Produces: `GameCardState` gains `int? answeredCount`, `int? partnerAnsweredCount`, `bool? viewerLockedIn`, `bool? revealUnseen` (null for other games). The provider calls `this_or_that_play_state` for `game_type == 'this_or_that'` when the status is `active` or `completed` (in addition to `session_game_round_state` for active). `gameCardOpensResult` gains `bool revealUnseen = false`: a completed This or That with `revealUnseen` opens the session.

Labels (`totalRounds` from the session):
- active, not locked in: "Your turn · `<answered>` of `<total>`".
- active, locked in: "Waiting for `<partner>` · `<partnerAnswered>` of `<total>`".
- completed, reveal unseen: "Reveal ready".
- completed, seen: unchanged ("Finished").
- If the play state could not be read, the existing labels (unchanged fallback).

- [ ] **Step 1: Failing tests** for each label above and for `gameCardOpensResult(gameType: 'this_or_that', status: 'completed', revealUnseen: true) == true` (and false when seen).
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** the three files plus `test/features/games/platform/games_hub_test.dart` → no new failures beyond the baseline.

---

### Task 7: Docs and leftovers

**Files:**
- Modify: `lib/architecture/THIS_OR_THAT.md` (§2 flow, §3.3 timeouts, §4.5–4.8, §9 edge cases, §10 notifications: "As built 2026-12-13, all at once" notes, the chooser sections marked removed)
- Modify: `lib/app/documentations/user_manual/data/` This or That topic (How to play: answer all ten, lock in, the reveal)
- Modify: the game's How to play rules text (`grep -rn "This or That" lib/features/games/this_or_that/this_or_that_game.dart`)

- [ ] **Step 1:** `grep -rn "choose the next\|next card\|Choose next card\|chooser" lib test supabase/tests` → only historical comments in old migrations remain.
- [ ] **Step 2:** Update the docs and rules text; run the documentation guard test (`flutter test test/app/documentations`) → PASS.
- [ ] **Step 3:** Final This or That + games sweep against the baseline (as in earlier rounds), `dart analyze lib/features/games`.
