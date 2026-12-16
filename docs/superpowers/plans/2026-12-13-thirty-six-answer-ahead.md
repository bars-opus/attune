# 36 Questions: answer ahead — implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans (owner: native, on main, no commits). Steps use checkbox (`- [ ]`) syntax.

**Goal:** a player can keep answering without waiting. Every revealed question is shown once on its own reveal screen, in order, even if it revealed while the player was away.

**Architecture:**
- Server: a private per-player record of which revealed rounds each player has seen, a gated read of the viewer's own state, and a mark-seen call that bumps `state_version`.
- App: the chapter snapshot carries seen-ness per round. `thirtySixStepFor` shows unseen reveals before the next question. The waiting screen gets "Next question". The landing caption and the chat card say "n answers to read".

**Tech stack:** Supabase plpgsql (SECURITY DEFINER, chapter gate), Flutter/Riverpod.

**Spec:** `docs/superpowers/specs/2026-12-13-thirty-six-answer-ahead-design.md`

## Global Constraints

- SQL runs only on local `attune_spec3a`, never `attune_test` or hosted. The owner deploys.
- Never `dart format` existing files; format only new ones. No commits unless asked.
- SECURITY DEFINER functions set `search_path`, check membership and `chapter_rpc_open('session', id)`, are revoked from PUBLIC and anon, and are granted to authenticated.
- Pushes: no change. Neutral wording, never naming the partner.
- Copy is exactly as written here: "Next question", "Chapter N · n answers to read" / "Chapter N · 1 answer to read".
- Baseline: record the 36 Questions test failures before Task 2 (`flutter test test/features/games/thirty_six_questions test/features/games/thirty_six_cancel_invite_test.dart`) and compare against them, never against zero.

## Review Focus

1. A partner must never read an answer to a round they have not answered, including through the new read (it returns round ids only, never text).
2. A reveal that happened while the player was on a later question is shown before their next question, exactly once (Task 2 test).
3. Rounds revealed before the migration count as seen (backfill) — no backlog for couples mid-chapter (Task 1 test).
4. A skip after the partner answered ahead is still refused with the kind message, never deleting their writing (existing `partner_answered`; Task 1 re-asserts it).
5. Removing an answer after the reveal does not bring the round back into the unseen queue (seen-ness is keyed on round and user, not on the answer).

---

### Task 1: Server — reveals seen

**Files:**
- Create: `supabase/migrations/20270113100600_thirty_six_answer_ahead.sql`
- Create: `supabase/tests/thirty_six_answer_ahead_contracts.sql`

**Interfaces — produces:**
- Table `thirty_six_reveals_seen(round_id uuid → game_session_rounds ON DELETE CASCADE, user_id uuid → auth.users ON DELETE CASCADE, seen_at timestamptz default now(), PRIMARY KEY (round_id, user_id))`. RLS on, all client privileges revoked.
- `thirty_six_play_state(p_session_id uuid) → jsonb`:
  - Returns `{"seen_round_ids": [uuid…], "unseen_reveals": int}`.
  - Counts only the viewer's own rows and only revealed rounds of a `36_questions` session.
  - Returns NULL when there is no user, the chapter is closed, or the caller is not a member.
- `mark_thirty_six_reveal_seen(p_round_id uuid) → boolean`:
  - Errors: 'Round not found' for non-members or rounds that are not `36_questions`; 'Round is not revealed' when `both_answered` is false.
  - Returns true only on the first insert, and then bumps the session's `state_version` (the session row is locked FOR UPDATE first).
  - Also gated by `chapter_rpc_open('session', session_id)`; when closed it raises 'Round not found'.
- Backfill: one row per member per round already `both_answered` in `36_questions` sessions.

- [ ] Step 1: write the contracts test. Use the seeding style of `supabase/tests/thirty_six_skip_contracts.sql`. Blocks:
  - `[not_revealed]`: refused.
  - `[outsider]`: refused; play_state is NULL.
  - `[first_only]`: true then false; `state_version` bumped once.
  - `[own_only]`: A's seen is not B's; play_state lists round ids only.
  - `[backfill]`: a revealed round inserted before the migration counts as seen. Do this by checking that the migration's backfill statement covers a round revealed in the test before mark-seen exists — practically: run the backfill `INSERT … SELECT` from the migration again in the test and assert idempotence plus rows for both members.
  - `[removed_stays_seen]`: removing an answer leaves the seen row.
  - `[skip_refused]`: `replace_thirty_six_question` after the partner answered raises `partner_answered`.
  - `[one_push]`: three answers in a row by A leave one pending game_turn push for B.
- [ ] Step 2: run → FAIL (functions missing).
- [ ] Step 3: write the migration; apply locally.
- [ ] Step 4: run the new test plus `thirty_six_skip_contracts.sql`, `thirty_six_caller_contracts.sql`, `chapter_canary_contracts.sql`, `game_turn_push_contracts.sql`, `games_contracts.sql` → PASS.

### Task 2: App — snapshot, step order, mark seen, Next question

**Files:**
- Modify: `lib/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart`. `ThirtySixRoundView` gains `bool revealSeen` (default false). `fromRows` gains `Set<String> seenRoundIds = const {}`. The snapshot gains `ThirtySixRoundView? get unseenReveal` (first round by number with `bothAnswered && !revealSeen`) and `int get unseenRevealCount`. `allRevealed` stays. `thirtySixStepFor` inserts the unseen-reveal step after `looking` and before completion.
- Modify: `lib/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart`. The reader calls `rpc('thirty_six_play_state', params: {'p_session_id': id})` and passes `seen_round_ids` (a failed or NULL read → treat every revealed round as seen, so nothing replays and nothing blocks).
- Modify: `lib/features/games/thirty_six_questions/presentation/screens/thirty_six_reveal_screen.dart`. On first show it calls `rpc('mark_thirty_six_reveal_seen', params: {'p_round_id': roundId})` through a repository method `markRevealSeen(roundId) → Future<bool>`, once per screen; errors are ignored (Future.sync). `_next` then invalidates the chapter snapshot as well as clearing `lookingAt`, so the step moves on.
- Modify: `lib/features/games/thirty_six_questions/data/repositories/thirty_six_question_repository.dart`: `markRevealSeen`.
- Modify: `lib/features/games/thirty_six_questions/presentation/screens/thirty_six_waiting_screen.dart`. When `chapter.openRound != null` and it is not this round, a `GamePrimaryButton(label: 'Next question')` clears `lookingAt` (the router then opens the open round). The existing "See the answers" / "See answers so far" stay below it as secondary.
- Tests: `test/features/games/thirty_six_questions/thirty_six_state_test.dart`, `thirty_six_wait_reveal_test.dart`, `thirty_six_router_test.dart` (or `thirty_six_flow_test.dart`).

- [ ] Step 1: failing tests:
  - State: unseen reveals come before the open question, in round order.
  - State: a seen reveal is skipped.
  - State: all revealed and seen → completion; all revealed with one unseen → that reveal.
  - State: a reveal the visit is looking at still wins.
  - Waiting: "Next question" shows only when another round is open, and tapping it opens that question.
  - Reveal: shown → `markRevealSeen` called once.
- [ ] Step 2: run → FAIL. Step 3: implement. Step 4: run the three files → PASS; the 36 suites → no failures beyond the baseline.
- [ ] Step 5: regenerate and look at the wait/reveal goldens that change.

### Task 3: Labels, chat card, docs

**Files:**
- Modify: `thirty_six_chapter_state.dart` landing caption. Before `openRound`: when `unseenRevealCount > 0` → `yourTurn`, "Chapter N · n answers to read" ("1 answer to read").
- Modify: `lib/features/games/presentation/providers/game_card_provider.dart`. For `game_type == '36_questions'` and status `active`/`invited`, read `thirty_six_play_state` → `GameCardState.unseenReveals` (int?). Modify `game_message_bubble.dart` `gameCardLabel`: a 36 Questions card with `unseenReveals > 0` reads "n answers to read" ("1 answer to read") before other active labels.
- Modify: user manual 36 Questions topic, the game's How to play list in `thirty_six_game.dart` (add "You can answer at your own pace; each answer opens once you have both answered it."), and `lib/architecture/36_QUESTIONS.md` ("As built 2026-12-13, answer ahead" note).
- Tests: the 36 caption tests in `thirty_six_state_test.dart` or `thirty_six_controller_test.dart`; `test/features/games/game_card_label_test.dart`; `test/features/games/game_card_provider_test.dart` (source check for the RPC name); `flutter test test/app/documentations`.

- [ ] Step 1: failing tests for both labels and the provider read. Step 2: FAIL. Step 3: implement. Step 4: PASS; `dart analyze lib/features/games`; final 36 + games sweep against the baseline.
