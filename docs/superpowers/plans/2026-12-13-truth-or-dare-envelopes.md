# Truth or Dare: the envelope game — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild Truth or Dare's turn as the owner described it: the acceptor plays first, the turn player picks a Truth or Dare envelope that opens to a paper, the partner watches it live, and a dare ends only on the partner's Yes.

**Architecture:** In place on `game_sessions` / `game_session_rounds`. The server owns every rule: a guarded round insert (turn order, one round per number), Truth or Dare rows refuse client UPDATE/DELETE, and the moves go through SECURITY DEFINER RPCs (accept, leave, advance, dare done, dare confirm). The app replaces four screens with one envelope scene and two turn screens (player, watcher) inside the existing session router.

**Tech Stack:** Flutter, Riverpod, Supabase (Postgres plpgsql, realtime), flutter_test + goldens, psql contract tests.

**Spec:** `docs/superpowers/specs/2026-12-13-truth-or-dare-envelopes-design.md`

**Phases (4):** 1 server rules + lock (Tasks 1–3) · 2 envelope scene + motion (Tasks 4–5) · 3 data layer + turn screens (Tasks 6–8) · 4 router wiring, dare confirm, end, removals, copy (Tasks 9–10).

## Global Constraints

- Work on main. No commits, no pushes, no deploys: the owner runs `supabase db push`. Commit steps below are "stop and stage nothing".
- SQL runs only on the local `attune_spec3a` database. Apply a migration with `psql -d attune_spec3a -v ON_ERROR_STOP=1 -q -f <file>`; contract tests run the same way and wrap everything in `BEGIN … ROLLBACK`.
- Never `dart format` an existing file; format only files this plan creates.
- Never revert, stash or reset the owner's uncommitted edits. `lib/core` never imports `lib/features`.
- Scope: Truth or Dare only. Every guard trigger, policy change and RPC branch is scoped to `game_type = 'truth_or_dare'`. Shared functions (`session_game_round_state__ungated`, `move_game_card_for_new_round`, push triggers) keep every other game's branch byte-identical.
- Never CREATE or GRANT `session_game_round_state(uuid)` itself; replace only `session_game_round_state__ungated` (wrapper pattern, `20261213100060`).
- Pushes go through `public.game_queue_turn_push(session, recipient, kind)` with kind `'turn'` only (neutral copy rule; no question or dare text in a push). The helper already skips a push to the actor.
- Card moves: `public.move_game_card(p_session_id, p_actor_id)` puts the card on the actor's side (sender = actor).
- Reuse the games shell: `GameScaffold`, `GamePrimaryButton`, `GameSecondaryButton`, `GameWriteStatus`, `GameWaitingMark`, `gameFeedbackProvider` (`GameEvent.reveal` for the seal), the write → re-read pattern (`markTruthOrDareWriteLanded`, `refreshTruthOrDareRound`). No second version of a shell widget.
- Every new screen: fits 320×568 at 1.3× text and iPad (`expectFits`), light-theme ink test, Reduce Motion path, Semantics labels.
- Copy (verbatim): envelope buttons "Truth" / "Dare", hints "Opens a truth question" / "Opens a dare"; watcher "$name is choosing…"; Done button "Done"; confirm buttons "Yes, they did it" / "Not yet"; doer after Not yet "$name hasn't confirmed it yet"; confirmed moment "$name confirmed your dare"; end screen line "$name did the dare".
- TDD: red first, run it, see it fail for the right reason. A test written after its code is reported as such.
- Before Task 6, record the failing-test list of `test/features/games/truth_or_dare/` as the baseline (`flutter test test/features/games/truth_or_dare -r failures-only > $WS/baseline.txt`); later runs are compared to it, not to zero.

## Review Focus

1. **Double tap / both phones on an envelope** — the second insert for the same round must be refused by the database and the app must re-read and show the saved round, never a second paper. Test: Task 1 (`second insert for the same round fails 23505/P0001`), Task 7 (`a second tap while saving sends nothing`).
2. **Confirm racing Done again** — partner taps Yes while the doer re-taps Done after Not yet: confirm is valid only while `dare_done_at` is set; a stale Yes after Not yet must be refused, not complete the round. Test: Task 3 (`confirm after Not yet without a new Done is refused`).
3. **Late arrival / app reopened mid-turn** — whoever opens the game after the pick sees the paper already out, no replay, and for a dare sees the right state (Done pending, Not yet line, or confirm buttons). Test: Task 5 (`animate false shows the paper at once`), Task 8 (`watcher opening a done dare sees Yes / Not yet`).
4. **Save fails mid-flight** — the envelope settles back beside the other with Try again, nothing saved, no paper. Test: Task 5 (`failed returns both envelopes`), Task 7 (`insert error shows Try again and both envelopes`).
5. **Round 10 dare confirmed** — the confirm completes the session (status `completed`) and both phones go to the end screen; no round 11 row, no turn push. Test: Task 3 (`yes on round 10 completes the session`), Task 9 (`confirmed last dare shows the end screen`).

---

## Phase 1 — Server round rules and the lock

Migration for all of Phase 1: `supabase/migrations/20270113100100_truth_or_dare_envelopes.sql` (one file, sections per task). Contract test: `supabase/tests/truth_or_dare_envelopes_contracts.sql`. Pattern to copy for guards: `supabase/migrations/20260934100000_this_or_that_game_hardening.sql:71-125` (`current_user IN ('anon','authenticated')`).

### Task 1: Turn order, guarded round insert, client writes refused

**Files:**
- Create: `supabase/migrations/20270113100100_truth_or_dare_envelopes.sql` (section 1)
- Create: `supabase/tests/truth_or_dare_envelopes_contracts.sql`

**Interfaces:**
- Produces: `public.truth_or_dare_turn_player(p_session_id uuid, p_round integer) RETURNS uuid` (STABLE, SECURITY DEFINER, `search_path = ''`): non-initiator on odd rounds, initiator on even. Revoked from PUBLIC/anon/authenticated (server use only).
- Produces: triggers `guard_truth_or_dare_round_insert` (BEFORE INSERT on `game_session_rounds`), `guard_truth_or_dare_round_write` (BEFORE UPDATE OR DELETE on `game_session_rounds`), `guard_truth_or_dare_session_write` (BEFORE INSERT OR UPDATE OR DELETE on `game_sessions`). Each returns early unless the row's session is `truth_or_dare`.

- [ ] **Step 1: Write the failing contract tests** (seed a relationship A/B, a ToD session initiated by A, `status='active'`, `current_round=1`; switch with `SET LOCAL role authenticated` + `request.jwt.claims` as the existing `truth_or_dare_card_side_contracts.sql` does). Assertions:
  - `turn player of round 1 is the acceptor`: `truth_or_dare_turn_player(s, 1) = B`, `(s, 2) = A`.
  - `B inserts round 1 truth` succeeds.
  - `A inserting round 1 is refused` (SQLSTATE `P0001`, message contains `NOT_YOUR_TURN`).
  - `second insert for the same round fails` (B again → `unique_violation` or `ROUND_EXISTS`).
  - `round_number other than current_round is refused` (`WRONG_ROUND`).
  - `chosen_type other than truth/dare is refused` (`BAD_TYPE`).
  - `insert into an invited session is refused` (`NOT_ACTIVE`).
  - `client UPDATE of a ToD round is refused` (`UPDATE game_session_rounds SET both_answered = true` as B → `SERVER_ONLY`); `client DELETE of a ToD round is refused`.
  - `client UPDATE of a ToD session is refused` (`SET current_round = 5` as A → `SERVER_ONLY`); `client DELETE of a ToD session is refused`.
  - `client INSERT of a ToD session must be invited and own`: insert with `status='active'` refused; with `initiator_id = B` as A refused; `status='invited', initiator_id=A, current_round=1` succeeds.
  - `This or That rows are untouched`: as A, `UPDATE game_sessions SET tone = tone` on a `this_or_that` session raises nothing new (its own guard decides as before).

- [ ] **Step 2: Run, see it fail**
  Run: `psql -d attune_spec3a -v ON_ERROR_STOP=1 -q -f supabase/tests/truth_or_dare_envelopes_contracts.sql`
  Expected: ERROR, `function public.truth_or_dare_turn_player(uuid, integer) does not exist`.

- [ ] **Step 3: Write section 1 of the migration.** Checked while planning: outside `lib/features/games/truth_or_dare`, the app only reads Truth or Dare rows (chat bubble, hub, stats); server jobs run as `postgres`/`service_role`, which the guards let through. Error codes are raised as `RAISE EXCEPTION 'TRUTH_OR_DARE:<CODE>'` with `ERRCODE = 'P0001'`. The insert guard runs for every caller (also SECURITY DEFINER paths); the UPDATE/DELETE guards act only when `current_user IN ('anon','authenticated')`. The insert guard locks the session row `FOR UPDATE` before checking, so two phones serialise; `UNIQUE(session_id, round_number)` stays the last line of defence.

- [ ] **Step 4: Apply and rerun**
  Run: `psql -d attune_spec3a -v ON_ERROR_STOP=1 -q -f supabase/migrations/20270113100100_truth_or_dare_envelopes.sql && psql -d attune_spec3a -v ON_ERROR_STOP=1 -q -f supabase/tests/truth_or_dare_envelopes_contracts.sql`
  Expected: no ERROR, every `ASSERT` passes.

- [ ] **Step 5: Regression contracts still pass**
  Run each of `truth_or_dare_card_side_contracts.sql`, `game_message_contracts.sql`, `truth_or_dare_answer_test.sql`, `this_or_that_game_hardening.sql`, `game_turn_push_answers_contracts.sql` with the same psql command.
  Expected: all pass, except tests that write ToD rows from `authenticated` the old way — each such failure is updated to the new rule (an RPC or the turn player), listed in the ledger with its reason.

### Task 2: Accept, leave and the truth's Next round as RPCs

**Files:**
- Modify: `supabase/migrations/20270113100100_truth_or_dare_envelopes.sql` (section 2)
- Modify: `supabase/tests/truth_or_dare_envelopes_contracts.sql`

**Interfaces:**
- Produces (all SECURITY DEFINER, `search_path = ''`, GRANT EXECUTE to authenticated, return `jsonb`; refusals return `{error: true, code: '<CODE>'}` like `submit_truth_or_dare_answer`):
  - `accept_truth_or_dare_session(p_session_id uuid, p_intimate_consent boolean, p_fallback_tone text DEFAULT NULL) → jsonb` — caller is the non-initiator member; session `invited`; sets `status='active'`, `current_round=1`, `tone = COALESCE(tone, p_fallback_tone)` (today's `acceptSession(fallbackTone:)`), `intimate_consent_b` (only meaningful when tone `intimate`; intimate with consent false → `{error, code:'CONSENT_REQUIRED'}`), `started_at=now()`. Returns `{ok:true, session: row_to_json}`. Idempotent: already active → `{ok:true, existing:true, session}`.
  - `leave_truth_or_dare_session(p_session_id uuid) → jsonb` — any member; `invited|active` → `abandoned`, `abandoned_at=now()`. Idempotent.
  - `advance_truth_or_dare_round(p_round_id uuid) → jsonb` — caller is the reader (member who is not `active_partner_id`); round `both_answered`; round is the session's `current_round`; `chosen_type='truth'` (a dare advances through confirm). Sets `current_round = n+1`, or on `n = total_rounds` sets `status='completed'`, `completed_at=now()`. Idempotent: session already past this round → `{ok:true, existing:true}`.

- [ ] **Step 1: Failing tests** — `B accepts an invited session` (status active, round 1, started_at set); `A cannot accept own invite` (`NOT_INVITEE`); `intimate accept without consent refused`; `accept twice is ok/existing`; `leave by either member abandons`; `advance by the answerer refused` (`NOT_READER`); `advance before the answer refused` (`NOT_DONE`); `advance on a dare refused` (`DARE_NEEDS_CONFIRM`); `advance of round 10 completes the session`; `advance twice does not skip a round` (second call `existing`, `current_round` unchanged).
- [ ] **Step 2: Run, see it fail** — same psql command. Expected: ERROR `function public.accept_truth_or_dare_session(uuid, boolean) does not exist`.
- [ ] **Step 3: Write section 2.** Each RPC locks the session row `FOR UPDATE` first (push lock order: session first, as `20261213100030` requires).
- [ ] **Step 4: Apply and rerun.** Expected: all pass.

### Task 3: Dare Done / confirm, answer refusal, turn state, pushes, card moves

**Files:**
- Modify: `supabase/migrations/20270113100100_truth_or_dare_envelopes.sql` (section 3)
- Modify: `supabase/tests/truth_or_dare_envelopes_contracts.sql`

**Interfaces:**
- Produces columns on `game_session_rounds`: `dare_done_at timestamptz`, `dare_confirmed_at timestamptz`, `dare_not_yet_at timestamptz` (nullable).
- Produces `mark_truth_or_dare_dare_done(p_round_id uuid) → jsonb` — caller = `active_partner_id`; `chosen_type='dare'`; round not `both_answered`. Sets `dare_done_at=now()`, `dare_not_yet_at=NULL`. Already done → `{ok:true, existing:true}`. Then `move_game_card(session, caller)` and `game_queue_turn_push(session, partner, 'turn')`.
- Produces `confirm_truth_or_dare_dare(p_round_id uuid, p_did_it boolean) → jsonb` — caller = the other member; `dare_done_at IS NOT NULL` else `{error, code:'NOT_DONE'}`. Yes: `dare_confirmed_at=now()`, `both_answered=true`, `revealed_at=COALESCE(revealed_at, now())`, then advance the session exactly as Task 2's advance does (round 10 completes). Not yet: `dare_done_at=NULL`, `dare_not_yet_at=now()`, `move_game_card(session, caller)`, `game_queue_turn_push(session, doer, 'turn')`. Already confirmed → `{ok:true, existing:true}`.
- Replaces `submit_truth_or_dare_answer` (latest body in `20261213100000_truth_or_dare_round_completes.sql`) with the same body plus: round `chosen_type='dare'` → `{error:true, code:'DARE_NEEDS_CONFIRM'}`.
- Replaces `session_game_round_state__ungated` (latest body in `20261213100060_whose_move_between_moves.sql`): only the `truth_or_dare` branch changes — no round row → waited = `truth_or_dare_turn_player(session, round)`; round not done and (`chosen_type='truth'` or `dare_done_at IS NULL`) → waited = `active_partner_id`; dare with `dare_done_at` set and not confirmed → waited = the other member; done (`both_answered`) → waited = reader (unchanged). Every other branch copied verbatim.

- [ ] **Step 1: Failing tests** — `Done by the doer sets dare_done_at`; `Done by the partner refused` (`NOT_YOUR_DARE`); `Done on a truth refused` (`NOT_A_DARE`); `confirm before Done refused` (`NOT_DONE`); `doer cannot confirm own dare` (`NOT_CONFIRMER`); `Not yet clears done and sets not_yet`; `confirm after Not yet without a new Done is refused`; `Done again after Not yet clears not_yet`; `Yes completes the round and moves current_round to 2`; `yes on round 10 completes the session`; `confirm twice is ok/existing and does not advance twice`; `submit answer on a dare refused DARE_NEEDS_CONFIRM`; `submit answer on a truth still completes the round`; turn state: `no round row → acceptor waited on`, `dare not done → doer`, `dare done → confirmer`, `This or That state unchanged` (compare against the value before the migration for a seeded This or That session); card: `Done moves the card to the doer`, `Not yet moves it to the confirmer`; push: `Done queues one 'turn' row for the confirmer in scheduled_notifications`, `Not yet queues one for the doer`.
- [ ] **Step 2: Run, see it fail.** Expected: ERROR `column "dare_done_at" does not exist`.
- [ ] **Step 3: Write section 3.** Lock order: session row `FOR UPDATE`, then the round row `FOR UPDATE`.
- [ ] **Step 4: Apply and rerun** the new contract file and every file listed in Task 1 Step 5. Expected: all pass.

---

## Phase 2 — The envelope scene and motion

### Task 4: One envelope painter shared with the artwork

**Files:**
- Create: `lib/features/games/truth_or_dare/presentation/widgets/truth_or_dare_envelope.dart`
- Modify: `lib/features/games/truth_or_dare/presentation/widgets/truth_or_dare_artwork.dart` (`_EnvelopesPainter`, lines 64+)
- Test: `test/features/games/truth_or_dare/truth_or_dare_envelope_test.dart`

**Interfaces:**
- Produces `enum TruthOrDareKind { truth, dare }` with `String get wire` (`'truth'|'dare'`) and `static TruthOrDareKind fromWire(String)`.
- Produces `void paintTruthOrDareEnvelope(Canvas canvas, Rect rect, {required TruthOrDareKind kind, double flapOpen = 0, double sealCrack = 0})` — the single envelope body, flap and "T"/"D" seal exactly as `_EnvelopesPainter` draws each today; `flapOpen` 0..1 rotates the flap about its top edge (perspective), `sealCrack` 0..1 splits the seal.
- Produces `class TruthOrDareEnvelope extends StatelessWidget { const TruthOrDareEnvelope({required TruthOrDareKind kind, double flapOpen = 0, double sealCrack = 0}); }` (a `CustomPaint`, aspect ratio of today's envelope).

- [ ] **Step 1: Failing tests** — `paints a truth envelope sealed T` (golden `goldens/truth_or_dare_envelope_truth.png`); `dare envelope with flap half open` (golden `..._dare_open.png`); `fromWire round-trips`.
- [ ] **Step 2: Run, see it fail.** Run: `flutter test test/features/games/truth_or_dare/truth_or_dare_envelope_test.dart -r failures-only`. Expected: compile error, `truth_or_dare_envelope.dart` not found.
- [ ] **Step 3: Extract.** `_EnvelopesPainter` calls `paintTruthOrDareEnvelope` for both envelopes; nothing else in the artwork changes.
- [ ] **Step 4: Generate the new goldens, view them, then rerun.** `--update-goldens --plain-name 'paints a truth envelope'` etc. Expected: PASS.
- [ ] **Step 5: Artwork unchanged.** Run every existing golden test that draws the ToD artwork (`truth_or_dare_shell_golden_test.dart`, `truth_or_dare_invite_look_test.dart`, `test/features/games/platform/` landing goldens that include ToD) without `--update-goldens`. Expected: no new failures against the baseline (pixels identical).

### Task 5: The envelope scene (one controller for player and watcher)

**Files:**
- Create: `lib/features/games/truth_or_dare/presentation/widgets/truth_or_dare_envelope_scene.dart`
- Test: `test/features/games/truth_or_dare/truth_or_dare_envelope_scene_test.dart`

**Interfaces:**
- Consumes: `TruthOrDareEnvelope`, `TruthOrDareKind` (Task 4); `gameFeedbackProvider` / `GameEvent.reveal`.
- Produces:
  ```dart
  class TruthOrDareEnvelopeScene extends ConsumerStatefulWidget {
    const TruthOrDareEnvelopeScene({
      super.key,
      required this.picked,     // null while choosing
      required this.paper,      // the paper's content; null until the question is in
      this.animate = true,      // false: a late arrival — show the end state at once
      this.failed = false,      // the save failed: settle back to both envelopes
      this.onPick,              // null for the watcher (envelopes not buttons)
    });
    final TruthOrDareKind? picked;
    final Widget? paper;
    final bool animate;
    final bool failed;
    final ValueChanged<TruthOrDareKind>? onPick;
  }
  ```
  Keys: `'tod-envelope-truth'`, `'tod-envelope-dare'`, `'tod-paper'`.
- Motion (targets from the spec): idle drift ±4 px, 3 s loop, out of phase; pick: other slides off + fades 250 ms, chosen to centre and ×1.35 over 400 ms `easeOutCubic`; holds sealed with a small wobble while `paper == null`; seal crack 150 ms (fires `GameEvent.reveal` once), flap 300 ms, paper up 450 ms `easeOutBack`, envelope sinks/fades, paper unfolds 300 ms. Reduce Motion (`MediaQuery.disableAnimations`): no drift, no flight; chosen envelope cross-fades to the paper in 200 ms; `GameEvent.reveal` still fires.

- [ ] **Step 1: Failing tests** (`gameHost(..., reduceMotion: false|true)`):
  - `both envelopes are buttons labelled Truth and Dare with hints` (semantics).
  - `tapping Dare calls onPick(dare) once; a second tap sends nothing`.
  - `watcher envelopes are not buttons` (`onPick: null` → no tap action in semantics).
  - `picked without paper holds the envelope sealed` (pump 2 s: `'tod-paper'` absent).
  - `paper arriving opens the envelope` (pump through 1.7 s: `'tod-paper'` visible, reveal feedback fired once).
  - `animate false shows the paper at once` (first frame: paper visible, no envelope).
  - `failed returns both envelopes` (after `failed: true` + settle: both envelope keys hit-testable, no paper).
  - `reduce motion: no drift, paper after 200 ms`.
  - `fits` — `expectFits` at 320×568, 1.3× text, and iPad, with a long paper.
- [ ] **Step 2: Run, see it fail.** Expected: compile error, file not found.
- [ ] **Step 3: Implement** with one `AnimationController` sequence (`TweenSequence`/`Interval`s) plus a separate repeating drift controller; `didUpdateWidget` advances the phase when `picked`/`paper`/`failed` change.
- [ ] **Step 4: Rerun.** Expected: PASS.

---

## Phase 3 — Data layer and the two turn screens

### Task 6: Model, repository, round calls and turn order in the app

**Files:**
- Modify: `lib/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart` (`TruthOrDareRound`)
- Modify: `lib/features/games/truth_or_dare/data/repositories/truth_or_dare_repository.dart` (`acceptSession`, `abandonSession`, `advanceSession`, `useSkip`)
- Modify: `lib/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart` (`advanceTruthOrDareSessionProvider`)
- Modify: `lib/features/games/truth_or_dare/presentation/truth_or_dare_round_calls.dart`
- Create: `lib/features/games/truth_or_dare/domain/truth_or_dare_turns.dart`
- Modify: `test/features/games/truth_or_dare/support/truth_or_dare_fakes.dart`
- Test: `test/features/games/truth_or_dare/truth_or_dare_turns_test.dart`, `test/features/games/truth_or_dare/truth_or_dare_repository_rpc_test.dart`

**Interfaces:**
- Produces on `TruthOrDareRound`: `final DateTime? dareDoneAt, dareConfirmedAt, dareNotYetAt;` parsed from `dare_done_at`, `dare_confirmed_at`, `dare_not_yet_at`; getters `TruthOrDareKind get kind`, `bool get dareAwaitingConfirm => kind == dare && dareDoneAt != null && dareConfirmedAt == null`.
- Produces `String truthOrDareTurnPlayer({required String initiatorId, required String userA, required String userB, required int round})` — non-initiator on odd rounds. The router's `_resolveActiveTurnUserId` calls it.
- Repository: `acceptSession(...)` keeps its signature but calls RPC `accept_truth_or_dare_session` (`p_session_id`, `p_intimate_consent`, `p_fallback_tone`) and builds `GameSession.fromJson(result['session'])`; a `{error:true}` result throws `TruthOrDareRefused(code)` (new small exception class in the repository file). `abandonSession(id)` → RPC `leave_truth_or_dare_session`. `advanceSession` is replaced by `Future<void> advanceRound(String roundId)` → RPC `advance_truth_or_dare_round`; `advanceTruthOrDareSessionProvider` becomes `FutureProvider.family<void, String /*roundId*/>`. `useSkip` deleted.
- Round calls: add `truthOrDareMarkDareDoneProvider = Provider<Future<Map<String, dynamic>> Function({required String roundId})>` (RPC `mark_truth_or_dare_dare_done`) and `truthOrDareConfirmDareProvider = Provider<Future<Map<String, dynamic>> Function({required String roundId, required bool didIt})>` (RPC `confirm_truth_or_dare_dare`). Delete `truthOrDareSwapRoundProvider` and `truthOrDareSkipsUsedProvider`. `FakeTruthOrDareRoundCalls` gains `doneResults`, `confirmResults` queues and `doneCalls`, `confirmCalls` recorders, and loses swap/skips.

- [ ] **Step 0: Baseline.** Run the Global Constraints baseline command; save the list.
- [ ] **Step 1: Failing tests** — `round 1 is the acceptor's` (initiator A → B), `round 2 is the initiator's`, `round 10 is the initiator's`; `fromJson reads the dare columns`; `dareAwaitingConfirm only between Done and Yes`; `acceptSession calls accept_truth_or_dare_session with consent` (mocked `SupabaseClient.rpc`, verify params); `a refusal throws TruthOrDareRefused with the code`; `abandonSession calls leave_truth_or_dare_session`; `advanceRound calls advance_truth_or_dare_round`.
- [ ] **Step 2: Run, see it fail.** Run: `flutter test test/features/games/truth_or_dare/truth_or_dare_turns_test.dart test/features/games/truth_or_dare/truth_or_dare_repository_rpc_test.dart -r failures-only`. Expected: compile errors (missing file / members).
- [ ] **Step 3: Implement.** Then `grep -rn "\.from('game_sessions')\|\.from('game_session_rounds')" lib/features/games/truth_or_dare | grep "update\|delete"` — Expected: no direct update/delete left; `createSession`'s invited insert and `createRoundForTurn`'s insert stay (both server-guarded now).
- [ ] **Step 4: Rerun the two files.** Expected: PASS. `flutter analyze lib/features/games/truth_or_dare test/features/games/truth_or_dare` — Expected: errors only in files Tasks 7–10 replace (record them; they close by Task 10).

### Task 7: The player's turn screen

**Files:**
- Create: `lib/features/games/truth_or_dare/presentation/screens/truth_or_dare_player_turn_screen.dart`
- Create: `lib/features/games/truth_or_dare/presentation/widgets/truth_or_dare_paper.dart`
- Test: `test/features/games/truth_or_dare/truth_or_dare_player_turn_test.dart` (+ goldens `truth_or_dare_player_choose.phone.png`, `truth_or_dare_player_truth.phone.png`, `truth_or_dare_player_dare_not_yet.phone.png`, `truth_or_dare_player_truth.app_light.phone.png`)

**Interfaces:**
- Consumes: Task 5 scene; Task 6 calls, `selectQuestionForRoundProvider`, `createTruthOrDareRoundProvider`, `truthOrDareSubmitAnswerProvider`, `truthOrDareMarkDareDoneProvider`.
- Produces `class TruthOrDarePaper extends StatelessWidget { const TruthOrDarePaper({required TruthOrDareKind kind, required String text, String? fromName}); }` — label "TRUTH"/"DARE" in the envelope colour, the text in the game's existing card text style, "from $fromName" credit for a partner's prompt.
- Produces `class TruthOrDarePlayerTurnScreen extends ConsumerStatefulWidget { const TruthOrDarePlayerTurnScreen({required GameSession session, required TruthOrDareRound? round, required String partnerName}); }`. Behaviour: `round == null` → scene choosing; on pick → scene `picked` at once, then select question + insert round (while it moves); success → `paper` set, write-landed re-read; failure → `failed: true` + `TruthOrDareRoundFailure` with Try again (move `TruthOrDareRoundFailure` out of `truth_reveal_screen.dart` into this file's widgets, same API). `round != null` → scene `animate: false` with the paper. Truth → the answer field (same rules as today's `TruthRevealScreen`: 200 max, safety check, history disclosure) and Send via `truthOrDareSubmitAnswerProvider`. Dare → "Done" (`GamePrimaryButton`) via `truthOrDareMarkDareDoneProvider`; while `dareDoneAt != null` shows `GameWaitingMark` "Waiting for $partnerName to confirm"; with `dareNotYetAt != null` shows "$partnerName hasn't confirmed it yet" and Done again.

- [ ] **Step 1: Failing tests** — `choosing shows both envelopes`; `tapping Truth inserts one round with chosen_type truth for this player`; `a second tap while saving sends nothing`; `insert error shows Try again and both envelopes`; `Try again picks again`; `truth paper shows the answer field and sends the answer`; `dare paper shows Done; Done calls mark_truth_or_dare_dare_done once`; `after Done shows waiting to confirm`; `after Not yet shows the not-yet line and Done again`; `partner prompt shows the from credit`; `reopened mid-turn shows the paper without replay`; fit (320×568 @1.3×, iPad) and light-theme ink; goldens listed above.
- [ ] **Step 2: Run, see it fail.** Run: `flutter test test/features/games/truth_or_dare/truth_or_dare_player_turn_test.dart -r failures-only`. Expected: compile error, screen not found.
- [ ] **Step 3: Implement.** Writes follow the existing gate: `GameWriteGate` per action, `markTruthOrDareWriteLanded` + `refreshTruthOrDareRound` after each landed write.
- [ ] **Step 4: Generate goldens, view each, rerun.** Expected: PASS.

### Task 8: The watcher's turn screen

**Files:**
- Create: `lib/features/games/truth_or_dare/presentation/screens/truth_or_dare_watcher_turn_screen.dart`
- Test: `test/features/games/truth_or_dare/truth_or_dare_watcher_turn_test.dart` (+ goldens `truth_or_dare_watcher_choosing.phone.png`, `truth_or_dare_watcher_confirm.phone.png`)

**Interfaces:**
- Consumes: Task 5 scene (`onPick: null`), `TruthOrDarePaper`, `truthOrDareRoundStreamProvider(sessionId)`, `truthOrDareConfirmDareProvider`.
- Produces `class TruthOrDareWatcherTurnScreen extends ConsumerStatefulWidget { const TruthOrDareWatcherTurnScreen({required GameSession session, required TruthOrDareRound? round, required String partnerName}); }`. Behaviour: no round → "$partnerName is choosing…" over idle envelopes; the round row arriving while on screen → `picked` then `paper` (animated); arriving before the screen opened → `animate: false`. Truth → `GameWaitingMark` "Waiting for $partnerName's answer". Dare not done → "Waiting for $partnerName to do the dare". Dare done → "Yes, they did it" (`GamePrimaryButton`) and "Not yet" (`GameSecondaryButton`) via `truthOrDareConfirmDareProvider`; both disabled while one is in flight.

- [ ] **Step 1: Failing tests** — `shows partner choosing with two envelopes that are not buttons`; `a round arriving animates to the paper` (`calls.roundChanged(row)`, pump through the sequence: paper visible); `watcher opening a done dare sees Yes / Not yet`; `Yes calls confirm with didIt true once`; `Not yet calls confirm with didIt false`; `buttons disabled while confirming`; `truth shows waiting for the answer`; fit + ink + goldens.
- [ ] **Step 2: Run, see it fail.** Expected: compile error.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Generate goldens, view, rerun.** Expected: PASS.

---

## Phase 4 — Router wiring, dare confirm, end, removals

### Task 9: Session router on the new screens; the confirmed-dare moment; the end

**Files:**
- Modify: `lib/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart` (`_buildActiveFlow`, `_resolveActiveTurnUserId` ~l.520, accept/abandon call sites ~l.174)
- Modify: `lib/features/games/truth_or_dare/presentation/screens/truth_or_dare_round_result_screen.dart` (Next round → `advanceTruthOrDareSessionProvider(roundId)`)
- Modify: `lib/features/games/truth_or_dare/presentation/screens/truth_or_dare_end_screen.dart`, `lib/features/games/truth_or_dare/domain/services/truth_or_dare_scoring_service.dart`
- Test: `test/features/games/truth_or_dare/truth_or_dare_router_flow_test.dart` (rewrite), `test/features/games/truth_or_dare/truth_or_dare_end_test.dart`

**Interfaces:**
- Consumes: Tasks 6–8.
- Router `_buildActiveFlow` becomes: no round or round open → turn player gets `TruthOrDarePlayerTurnScreen`, the other `TruthOrDareWatcherTurnScreen`; truth `bothAnswered` → `TruthOrDareRoundResultScreen` (unchanged look); a dare confirmed in the round the doer was on → doer sees the "$partnerName confirmed your dare" moment (`Key('tod-dare-confirmed')`, 1.5 s or tap) then the next turn's screen; session `completed` → end screen. Scoring counts a dare only when `dareConfirmedAt != null`; skip counting removed.

- [ ] **Step 1: Failing tests** — `acceptor plays round 1` (router for B on round 1 shows the player screen; for A the watcher); `round 2 flips`; `truth answered shows the result to the reader and Next calls advance with the round id`; `dare confirmed shows the doer the confirmed moment then the watcher screen of round n+1`; `confirmed last dare shows the end screen`; `end screen says "$name did the dare" for a confirmed dare`; `scoring ignores unconfirmed dares`.
- [ ] **Step 2: Run, see it fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Rerun** the two files. Expected: PASS.

### Task 10: Remove the old turn, update the words, close the folder

**Files:**
- Delete: `presentation/screens/card_flip_screen.dart`, `truth_reveal_screen.dart`, `dare_reveal_screen.dart`, `partner_watching_screen.dart`; tests `truth_or_dare_flip_test.dart`, `truth_or_dare_flip_golden_test.dart`, `truth_or_dare_swap_refused_test.dart`, and their goldens (`truth_or_dare_flip*.png`, `truth_or_dare_round_dare_swapped.phone.png`, `truth_or_dare_round_watching.phone.png`). Rewrite or delete `truth_or_dare_round_test.dart` / `truth_or_dare_round_golden_test.dart` / `truth_or_dare_write_reread_test.dart` cases that drove the old screens — each case either moves to Tasks 7–9's files (if it guards a behaviour still true: write → re-read, failed re-read Try again) or is deleted with a ledger line naming the removed behaviour.
- Modify: `lib/features/games/truth_or_dare/truth_or_dare_game.dart` (`howToPlay`)
- Modify: `lib/app/documentations/user_manual/data/truth_or_dare_docs.dart` (lines ~45, 132–142, 234, 240–242)
- Modify: `lib/architecture/TRUTH_OR_DARE.md` (header note: superseded by the spec for turn order, choice, dare confirm, no skip)

**Interfaces:** none new.

- [ ] **Step 1: Failing test** — in `truth_or_dare_shell_test.dart` (or the existing how-to-play test): `how to play describes envelopes and the partner's confirm` asserting the exact lines:
  ```
  'Take turns. Whoever accepted the invite goes first.'
  'On your turn, choose an envelope: Truth or Dare. It opens to your question or your dare.'
  'Answer the truth, or do the dare and tap Done. Your partner confirms it before the next round.'
  'Ten rounds. There is no score.'
  ```
  and a docs guard: the manual's Truth or Dare topic contains no "swap", "face-down" or "50/50".
- [ ] **Step 2: Run, see it fail.**
- [ ] **Step 3: Delete, update copy and docs** (manual: replace the random-pick paragraph, the swap section and the two FAQ answers with the envelope choice and the confirm rule, fluid full sentences).
- [ ] **Step 4: Whole-folder check.** Run: `flutter analyze lib/features/games/truth_or_dare lib/app/documentations test/features/games/truth_or_dare` — Expected: no issues. Run: `flutter test test/features/games/truth_or_dare test/features/games/platform -r failures-only > $WS/after.txt`; `comm -13 <(sort baseline) <(sort after)` — Expected: no failure that is not in the baseline. Run the documentation guard test (`grep -rl "DocumentationRegistry" test/app | head -1`). Expected: PASS.
- [ ] **Step 5: SQL suite once more** — every contract file from Tasks 1–3. Expected: all pass.
