# Pool (8-ball) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task (the owner's method for games: Claude Opus builds, one task at a time, then one whole-feature review by Opus). Steps use checkbox (`- [ ]`) syntax for tracking.

**Phases and tasks (told to the owner): 5 phases, 30 tasks.** Phase 1 = Tasks 1–7 (the physics engine, seen as film-strip pictures and a table of numbers). Phase 2 = Tasks 8–12 (the table on screen and the lab, felt on a phone; **the owner's feel gate**). Phase 3 = Tasks 13–18 (the server referee, seen as a scripted game refereed on the local database). Phase 4 = Tasks 19–25 (the game on the shell, playable on two phones once deployed). Phase 5 = Tasks 26–30 (teaching, sounds, artwork, accessibility, manual).

**Goal:** Pool as the seventh game on the games platform: a couple plays one game of 8-ball at their own pace, with ball behaviour that feels real, and a partner who has never played is told in one sentence why a shot was a foul.

**Architecture:** The shooter's phone runs a deterministic fixed-step engine in pure Dart (`lib/features/games/pool/engine/`) the moment they release, and records the shot: integer inputs, events, reduced per-ball keyframes. Both phones draw that recording with the same sampler; nobody re-simulates. The server is the referee: a Supabase Edge Function (`pool-shot`, Deno, no library) decodes the recording, sanity-checks it, applies the 8-ball rules from its events, and calls a SQL function only `service_role` may execute, which writes the shot and the game's head under the session's row lock. Everything else (invite, join, end, resign, read) is a `SECURITY DEFINER` RPC in Chess's shape, and the screens sit on the games shell.

**Tech Stack:** Flutter, Riverpod, GoRouter, CustomPainter, `dart:typed_data`, one isolate call; Supabase Postgres (plpgsql), one Edge Function (Deno 2, no npm dependency); no new Flutter package, no new native code.

**Spec:** `docs/superpowers/specs/2026-12-16-eight-ball-design.md` (cited below as "Spec §n"). Every constant, formula, rule, sentence and byte layout is there; this plan does not repeat them. Platform contracts: `lib/architecture/GAMES.md` §5, `lib/architecture/CHESS.md`.

**Template:** Chess, file for file, for everything that is not physics: `docs/superpowers/plans/2026-12-14-chess.md`, `lib/features/games/chess/**`, `supabase/functions/chess-move/**`, `supabase/migrations/20270113100800…100830`, `supabase/tests/chess_*`. Wherever a task says "as Chess", open the named Chess file and keep its structure, its guards and its comments' reasons; only what this plan and the spec name differs.

## Parallel map

At most **two heavy jobs at once** (a `flutter test` run, a `psql` contract run and a `deno test` run each count as one). "∥" = touches disjoint files and may run beside the named task; everything else is sequential in number order.

| Phase | Sequential spine | May run in parallel |
|---|---|---|
| 1 | 1 → (2, 3, 4, 5) → 6 → 7 | **2 ∥ 3**, then **4 ∥ 5** (each of 2–5 owns one source file and one test file; all four need only Task 1) |
| 2 | (8, 9) → (10, 11) → 12 | **8 ∥ 9**, then **10 ∥ 11** |
| 3 | 13, 14 → 15, 16 → 17 → 18 | **13 ∥ 14** (TypeScript beside SQL), then **15 ∥ 16**. **The whole of Phase 3 may run beside Phase 2** (`supabase/**` beside `lib/**`): one lane each. Task 15 needs only Task 7. |
| 4 | 19 → 20 → (21, 22) → (23, 24) → 25 | **21 ∥ 22**, then **23 ∥ 24** |
| 5 | (26, 27) → (28, 29) → 30 | **26 ∥ 27**, then **28 ∥ 29** |

Two rules keep the parallel tasks apart: `PoolStrings` is written whole in Task 20 and a parallel task never edits it (a missing sentence is added by the next sequential task); Task 21 is the only task that edits the platform's lists.

## Global Constraints

- Work on `main`, on top of the owner's uncommitted edits; never revert, stash or reset them. No commits (a task ends at "tests pass"). No deploys: the owner runs `supabase db push` and `supabase functions deploy`.
- SQL runs only on local `attune_spec3a`: `psql -X -q -v ON_ERROR_STOP=1 -d attune_spec3a -f <file>`. Never `attune_test`, never the hosted database. Concurrency scripts clone `attune_spec3a` into a throwaway database and drop it (as `supabase/tests/chess_move_concurrent_test.sh`).
- Migrations: `20270113100900` and `20270113100910`. Before Task 14 run `ls supabase/migrations | tail -3`: if anything now sorts at or after `20270113100900`, take the next free numbers after the newest file and use them everywhere below. Until the owner deploys, a migration under review is edited in place and re-applied; every statement is re-runnable.
- A restated function or policy is restated from the LIVE definition on `attune_spec3a` (`pg_get_functiondef`, `pg_policies`) after Chess's four migrations are applied there, with the diff in the migration's header. Never `CREATE` or `GRANT` under a chapter-gated public name.
- Lock order: every game write takes the session's `game_sessions` row first (`FOR UPDATE`), then anything else.
- Never `dart format` an existing file; format new files only.
- TDD, red first: write the test, run it and see it fail for the stated reason, then write the code.
- `lib/core` never imports `lib/features`. `lib/features/games/pool/engine/` imports only `dart:typed_data`, `dart:convert` and `package:flutter/foundation.dart show immutable`; it never imports `dart:math` except `sqrt`, and uses no `sin`, `cos`, `atan2`, `pow`, `Random` or clock (Spec §3.8; a source-scan test pins it).
- Physics constants exist once (`PoolPhysics.v1`, `PoolTable.sevenFoot`). After any change to either: regenerate the fixture (Task 7's command), re-run Task 15's Deno tests, and look at the film strips again.
- Reuse, never a second version: `GameScaffold`, `GameInviteScreen`, `GameCompleteScreen`, `GameSessionGate`, `GameWriteGates`, `GameLeaveScope`/`GameLeaveGate`, `GameCoach`/`GameCoachReplay`, `GamePrimaryButton`/`GameSecondaryButton`, `GameMessage`, `GameWaitingMark`, `GameContentWidth`, `GameFeedback`, `showGameHowToPlay`, `showGameInfoSheet`/`GameInfoSheet`, `GameSwitchCard`, `GameArtworkTile`. If a piece Pool needs is private to another game, make it shared and say so in the task's notes; do not copy it.
- Feature identity: shared plumbing, Pool's own look and pace (Spec §2, §9). Nothing from Miniclip's 8 Ball Pool: no name, art, layout of meters, or sound that copies it. Sounds are synthesised by our own tool.
- Pushes are the platform's neutral ones only; no push names the partner, the game, a ball or a result.
- Copy: full, plain, connected sentences that name the thing; the partner's first name when known, "your partner" otherwise; never "Partner", "opponent" or "both of you". Every sentence a player reads lives in `PoolStrings`.
- Logs carry no content: the function logs `pool_shot_failed <error name>` or `pool_lapse_failed <error name>` only; SQL warnings carry the SQLSTATE only; app `debugPrint`s carry an error's type or code only (source-scanned, as Chess).
- Accessibility (Spec §10): nothing by colour alone; every control at least 48 dp; Reduce Motion shows a shot at its end; fit proven at 320×568 and 360×640 with 1.3 as a margin.
- The five lessons: (1) never invalidate a read a session router watches after a FAILED write; (2) after a write that WORKED, keep that screen's controls quiet until the re-read has come back WITH DATA; (3) the router re-reads its session when it opens; (4) router tests control the live stream (`ControlledLive`); (5) check each fake field by field against the server's reply.
- Shared files this plan edits, each a regression risk named in its task: `lib/app/routing/app_router.dart`, `lib/core/ui/feedback/sound_service.dart`, `lib/features/games/platform/**` (lists, `game_theme.dart`, `game_feedback.dart`), `lib/features/games/presentation/widgets/game_message_bubble.dart`, `supabase/config.toml`, `test/architecture/games_untouched_test.dart`, the manual's registry. Each edit is the smallest that works, and the task runs the suites that pin the file before and after.
- Checklist v3.1 evidence (idempotency, timeouts, authorisation, concurrency, input limits, error leaks, logs without content) is recorded per server task in the phase notes (Task 30).
- Targeted tests per task; the full Games + core suite once, in Task 30.

## Review Focus

Failure modes a player would meet. Each has its test in the task named.

1. **A ball through a ball or a rail at full power**, or a ball left overlapping another after rounding (Task 6 properties; Task 15 sanity).
2. **The two phones showing different tables:** the shooter's screen plays its own recording through the same sampler, and after the reply the table shown is the server's `balls`, which must equal the recording's end (Tasks 5, 22).
3. **Two sends for one shot** (a resend racing the first, one account on two phones): exactly one row in `pool_shots`; the other answers `STALE_SHOT` and the app re-reads (Task 16 race script; Task 20).
4. **A reply lost after the server took the shot:** the same bytes at the same number answer `existing: true` with the stored verdict (Tasks 16, 20).
5. **A shot whose send failed:** the same recording is offered again ("Send again"); the player is never handed a second try at the shot (Task 22).
6. **The 8 falling with the shooter's last ball, on a foul, on the break, or in the wrong pocket:** four different outcomes (Task 13).
7. **Ball in hand placed on a ball, in a pocket, or outside the head area on the break:** refused on the phone and on the server (Tasks 9, 15).
8. **A member writing around the referee:** a direct write to a pool session or `pool_shots` changes nothing; `pool_apply_shot` cannot be executed by `authenticated` (Tasks 14, 16).
9. **A shot sent after a resignation or a lapse:** `GAME_OVER` / `SESSION_EXPIRED`, nothing written, the screen goes to the result (Tasks 16, 17, 25).
10. **Three unseen shots on opening:** all three play in order, once; a second opening plays none; a finished game opens silently (Task 23).
11. **Aiming on a 320-wide phone:** the loupe appears and the fine ruler moves the aim by 0.05° per dp (Task 11); with a screen reader the game is playable by buttons alone (Task 29).
12. **A break's worth of sound and haptics:** throttled, never a buzz; silent with the switches off (Task 27).

## File Structure

```
lib/features/games/pool/
  pool_game.dart                         GameDefinition + PoolController (as chess_game.dart)
  engine/                                pure Dart (Spec §3, §4)
    pool_types.dart                      units, ids, PoolBody, PoolBallAt, PoolShotInput, PoolEvent, PoolTrack, PoolRecording
    pool_table.dart                      PoolPhysics, PoolPocket, PoolTable (geometry, rack, placement)
    pool_motion.dart                     the stroke, the cloth
    pool_collisions.dart                 ball against ball
    pool_cushions.dart                   cushions, jaws, points, capture
    pool_recording.dart                  reduce, encode, decode, PoolReplay
    pool_engine.dart                     poolSimulate, poolPreview
    pool_scenarios.dart                  the golden scenarios, by name
  lab/pool_lab_main.dart, lab/pool_lab_screen.dart        the tuning app (its own main)
  models/pool_models.dart                PoolSession, PoolShotRecord, PoolVerdict, PoolShotReply, PoolApiError
  services/pool_service.dart             PoolGateway + PoolService
  domain/pool_aim.dart                   gestures to input, placement, aim-at (pure)
  domain/pool_state.dart                 reading, standing, landing state, what to replay
  domain/pool_strings.dart               every sentence
  presentation/pool_calls.dart, state/pool_provider.dart, state/pool_prefs.dart
  presentation/screens/pool_game_screen.dart, pool_invitation_screen.dart, pool_play_screen.dart, pool_result_screen.dart
  presentation/widgets/
    pool_viewport.dart, pool_table_painter.dart, pool_ball_painter.dart
    pool_table_view.dart                 the table that plays a recording
    pool_aim_overlay.dart, pool_cue_strip.dart, pool_spin_picker.dart, pool_placement.dart
    pool_step_controls.dart, pool_rules_sheet.dart, pool_settings.dart, pool_past_games_sheet.dart
    pool_game_ui.dart, pool_feel.dart, pool_artwork.dart
supabase/migrations/20270113100900_pool_schema_and_sessions.sql
supabase/migrations/20270113100910_pool_shots_referee.sql
supabase/functions/pool-shot/{index.ts,handler.ts,rules.ts,recording.ts,sanity.ts,table.ts}
supabase/functions/pool-shot/{rules.test.ts,recording.test.ts,sanity.test.ts,handler.test.ts}
supabase/functions/pool-shot/fixtures/shots.json         written by the Dart engine
supabase/tests/{pool_sessions_contracts.sql,pool_shots_contracts.sql,pool_shot_concurrent_test.sh}
tool/generate_pool_sounds.dart
test/features/games/pool/…               one test file per source file, plus support/pool_fakes.dart, support/shell_screens.dart
```

---

# Phase 1 — The engine

Ends with: the property tests green, a film strip of every golden scenario in `build/pool/`, the table of measured numbers, and the fixture written. The owner looks at the pictures while Phase 2 starts.

**Before Task 1 (no code):** record the baselines in the scratchpad for Task 30: the `flutter analyze` issue count, and the failures of `flutter test test/features/games test/core test/architecture test/app/documentations test/features/chat` as they stand. Tell the owner the count: 5 phases, 30 tasks.

### Task 1: Types, units, the table and the constants

**Files:**
- Create: `lib/features/games/pool/engine/pool_types.dart`, `lib/features/games/pool/engine/pool_table.dart`
- Test: `test/features/games/pool/engine/pool_table_test.dart`, `test/features/games/pool/engine/pool_engine_purity_test.dart`

**Interfaces — Produces:**
```dart
// pool_types.dart
const double poolUnit = 5e-5;                 // metres in one u
const double poolBallRadius = 0.028575;
const int poolCue = 0, poolEight = 8;
enum PoolGroup { solids, stripes }
PoolGroup? poolGroupOf(int ball);             // 1–7 solids, 9–15 stripes, else null
class PoolBody { PoolBody(this.id, this.x, this.y); final int id; double x, y, vx, vy, wx, wy, wz; bool onTable; }   // metres
@immutable class PoolBallAt { const PoolBallAt(this.id, this.x, this.y); final int id, x, y; }                      // u; ==, hashCode
@immutable class PoolShotInput { final (int, int)? place; final int aimX, aimY, power, spinA, spinB; final int? call;
  Map<String, Object?> toJson(); factory PoolShotInput.fromJson(Map<String, Object?> json); String? get problem; }   // Spec §4.1 ranges
enum PoolEventKind { ballBall, cushion, pocketed }          // wire 1, 2, 3
@immutable class PoolEvent { final int tMs; final PoolEventKind kind; final int a, b, force; }
@immutable class PoolKeyframe { final int tMs, x, y; }
@immutable class PoolTrack { final int ball; final List<PoolKeyframe> frames; }
@immutable class PoolRecording { final int format, engine, durationMs; final List<PoolEvent> events; final List<PoolTrack> tracks;
  List<PoolBallAt> ballsAfter(List<PoolBallAt> before); }   // by id; pocketed balls gone
// pool_table.dart
@immutable class PoolPhysics { const PoolPhysics({…every constant of Spec §3.9…}); static const PoolPhysics v1; PoolPhysics copyWith({…}); }
@immutable class PoolPocket { final int id; final (int, int) mouthA, mouthB, throatA, throatB, capture; final double captureRadius; }
@immutable class PoolTable { final int halfWidth, halfLength, headString; final (int, int) footSpot; final List<PoolPocket> pockets;
  static const PoolTable sevenFoot; static const PoolTable open;   // open: no cushions, no pockets (tests)
  List<PoolBallAt> rack();                                  // 15 object balls, Spec §3.1; no cue ball
  String? placementProblem((int, int) at, List<PoolBallAt> balls, {required bool headOnly});   // null = legal; 'off', 'pocket', 'ball', 'head'
  Map<String, Object> toJson(); }                           // every number in u, for the fixture
```

- [ ] **Step 1: Write the failing tests** in `pool_table_test.dart`:
  - `the rack is fifteen balls with the 8 in the middle` — 15 distinct ids 1–15; ball 8 at `(0, 9906 + 2·990)`; the apex is ball 1 on the foot spot; the last row's ends are 6 and 9.
  - `no two racked balls overlap` — every pair's distance in u is ≥ 1143.
  - `six pockets, mirrored` — pocket 0's numbers are Spec §3.6's corner column placed at `(−9906, −19812)`; pocket 1 is its mirror in x; pocket 3 is the side column at `(9906, 0)`.
  - `each throat lies inside its capture circle` — for all 12 throat points, distance to the capture centre < the radius.
  - `placement` — the head spot on an empty table is null; on another ball is `'ball'`; inside pocket 0's circle is `'pocket'`; `(0, 0)` with `headOnly` is `'head'`; `(9906, 0)` is `'off'`.
  - `the input says what is wrong with it` — power 0, power 1001, aim `(0, 0)`, spin `(400, 400)` each give a non-null `problem`; a legal input round-trips through JSON.
  - `groups` — `poolGroupOf(3)` solids, `(12)` stripes, `(8)` and `(0)` null.
  - `pool_engine_purity_test.dart`: `the engine uses no trigonometry, randomness or clock` — every file under `lib/features/games/pool/engine/` contains none of `sin(`, `cos(`, `tan(`, `atan`, `pow(`, `Random(`, `DateTime`, `Stopwatch`, `package:flutter/` other than `foundation.dart`.
- [ ] **Step 2: Run, fail** (no files). **Step 3: Implement. Step 4: Run, pass.** `flutter test test/features/games/pool/engine/pool_table_test.dart test/features/games/pool/engine/pool_engine_purity_test.dart` — Expected: `All tests passed!`

### Task 2: The stroke and the cloth  *(∥ Task 3)*

**Files:**
- Create: `lib/features/games/pool/engine/pool_motion.dart`
- Test: `test/features/games/pool/engine/pool_motion_test.dart`

**Interfaces — Consumes:** Task 1. **Produces:**
```dart
void poolStrike(PoolBody cue, PoolShotInput input, PoolPhysics p);   // Spec §3.2
void poolCloth(PoolBody b, PoolPhysics p, double dt);                // Spec §3.3, one step
double poolEnergy(PoolBody b);                                        // per unit mass: ½v² + ½·0.4R²·ω²
bool poolAtRest(PoolBody b);                                          // v == 0 and wz == 0, exactly
```

- [ ] **Step 1: Write the failing tests** (a helper steps one ball with `poolCloth` at `dt = 0.002` until rest, recording time and distance):
  - `full power is 8 m/s and the softest is just over a quarter` — power 1000, centre: `|v| == 8.0` within 1e-9; power 1: within 1e-3 of 0.25.
  - `an off-centre hit is a little slower` — spin `(500, 0)`: `|v|` is 0.95 of the centre hit's.
  - `b = 0.4 is natural roll` — after `poolStrike` with spin `(0, 400)`, slip `|u| < 1e-9`.
  - `a centre hit at 2 m/s rolls from 0.291 s at 1.429 m/s` — the first step with `|u| == 0` is at `0.290–0.294` s and `|v|` there is `1.4286 ± 0.005` (power 475 gives 2.0 m/s within 0.01; assert on a body set to exactly 2.0).
  - `draw comes off the cloth as backspin until it catches` — spin `(0, −400)` at 2 m/s: `wx, wy` oppose natural roll at t = 0 and the ball is rolling forwards by 1 s.
  - `a rolling ball slows by muRoll·g and stops exactly` — from rolling at 1 m/s: rest after `8.49 ± 0.05` s, `4.25 ± 0.05` m; the final `v` is exactly `0.0`.
  - `side spin dies on its own` — `wz = 60`: zero after `5.50 ± 0.05` s; a ball with only `wz` does not move.
  - `squirt` — spin `(500, 0)`, aim `(0, 1)`: `vx / vy` is `−0.020 ± 0.002`; with `squirt: 0` it is 0.
  - `energy never rises on the cloth` — 1,000 seeded random bodies (test-side `Random(7)`), each stepped to rest: `poolEnergy` never increases between steps.
- [ ] **Step 2: Run, fail. Step 3: Implement. Step 4: Run, pass.** `flutter test test/features/games/pool/engine/pool_motion_test.dart` — Expected: `All tests passed!`

### Task 3: Ball against ball  *(∥ Task 2)*

**Files:**
- Create: `lib/features/games/pool/engine/pool_collisions.dart`
- Test: `test/features/games/pool/engine/pool_collisions_test.dart`

**Interfaces — Consumes:** Task 1. **Produces:**
```dart
double? poolBallToi(PoolBody a, PoolBody b, double within);          // seconds to touching, 0 when touching and approaching, null otherwise
double poolBallCollide(PoolBody a, PoolBody b, PoolPhysics p);       // resolves; returns the closing speed (0 = nothing done)
```

- [ ] **Step 1: Write the failing tests:**
  - `time to touching` — A at the origin moving `(0, 1)`, B at `(0, 1)` still: `1 − 2R` seconds; moving away: null; beyond `within`: null; overlapping by 1e-6 and approaching: `0.0`; overlapping and parting: null.
  - `a full hit passes the speed on` — A at 1 m/s into B still, no spin: B leaves at `0.97 ± 0.001`, A keeps `0.03 ± 0.001`, both along the line.
  - `momentum is kept` — 500 seeded random pairs with spin: `Σv` before equals after within 1e-12.
  - `energy never rises` — the same 500: `Σ poolEnergy` after ≤ before + 1e-12.
  - `a half-ball hit throws the object ball` — A moving `(0, 1.5)` offset `R` in x, no spin: B's direction is `25–30°` from A's line (30° is the frictionless answer), on the side away from A.
  - `with muBall 0 there is no throw and no spin given` — the same: `30° ± 0.01`, and B's `wz == 0`.
  - `side spin throws the other way and is partly passed on` — full hit, A with `wz = +40`: B gets a sideways velocity and a `wz` of the opposite sign.
- [ ] **Step 2: Run, fail. Step 3: Implement** (Spec §3.4). **Step 4: Run, pass.** `flutter test test/features/games/pool/engine/pool_collisions_test.dart` — Expected: `All tests passed!`

### Task 4: Cushions, jaws and pockets  *(∥ Task 5)*

**Files:**
- Create: `lib/features/games/pool/engine/pool_cushions.dart`
- Test: `test/features/games/pool/engine/pool_cushions_test.dart`

**Interfaces — Consumes:** Task 1. **Produces:**
```dart
enum PoolEdgeKind { rail, jaw, pocket }
class PoolEdgeHit { final double t; final PoolEdgeKind kind; final int index; final double nx, ny; }   // index: rail 0–3 or pocket 0–5; n into the edge
PoolEdgeHit? poolEdgeToi(PoolBody b, PoolTable table, double within);     // the earliest of every segment, jaw, point and capture circle
double poolCushionCollide(PoolBody b, double nx, double ny, PoolPhysics p, {required bool jaw});   // returns the closing speed
```

- [ ] **Step 1: Write the failing tests** (a helper makes a ball rolling at a given speed and angle to the top rail):
  - `square on, a rolling ball returns at 0.55–0.72 of its speed` — at 1, 3 and 6 m/s; and the ratio at 6 is lower than at 1.
  - `at 45° with no side it leaves at 38–46°`; `running side leaves at least 8° wider`; `reverse side at least 12° narrower` — at 2 m/s, `wz = ±60` (the test names which sign is running for this rail; the mirror rail gives the mirror answer).
  - `energy never rises on a rail` — 2,000 seeded random rolling and sliding bodies against each of the four rails and a jaw.
  - `a ball moving away from a rail is not hit` — `poolCushionCollide` returns 0 and changes nothing.
  - `time to a rail` — from the centre moving `(1, 0)`: `(0.4953 − R)` s, kind `rail`, index the right rail.
  - `the mouth is open` — a ball aimed along pocket 0's diagonal from 0.3 m is `pocket` 0 before any rail or jaw.
  - `a mouth point is hard` — a ball aimed exactly at pocket 0's bottom mouth point from inside meets a `jaw` with the normal along the line from the ball's centre to the point.
  - `along the side rail past the middle pocket` — a ball rolling at `x = 0.4953 − R` in +y from `y = −0.3` to `+0.3`: no `pocket` hit on the way.
  - `the unbounded table has no edges` — `PoolTable.open`: always null.
- [ ] **Step 2: Run, fail. Step 3: Implement** (Spec §3.5, §3.6; trigonometric constants are literals). **Step 4: Run, pass.** `flutter test test/features/games/pool/engine/pool_cushions_test.dart` — Expected: `All tests passed!`

### Task 5: The recording: reduce, encode, decode, replay  *(∥ Task 4)*

**Files:**
- Create: `lib/features/games/pool/engine/pool_recording.dart`
- Test: `test/features/games/pool/engine/pool_recording_test.dart`

**Interfaces — Consumes:** Task 1. **Produces:**
```dart
List<PoolKeyframe> poolReduce(List<PoolKeyframe> dense, Set<int> keepAtMs, {int toleranceU = 10});   // 10 u = 0.5 mm
Uint8List poolEncode(PoolRecording recording);
PoolRecording poolDecode(Uint8List bytes);              // FormatException on anything Spec §4.2–4.3 does not allow
@immutable class PoolBallView { final int id; final double x, y; final double sunk; }   // metres; sunk 0…1 over 180 ms after capture
class PoolReplay { PoolReplay(List<PoolBallAt> before, PoolRecording recording);
  int get durationMs; List<PoolBallView> at(double tMs); Iterable<PoolEvent> eventsIn(double fromMs, double toMs);
  List<PoolBallAt> get after; }
```

- [ ] **Step 1: Write the failing tests:**
  - `a straight even run reduces to its two ends`; `a decelerating run keeps points so no step is more than 0.5 mm off the chord` (checked against every dense frame); `kept times are always kept`; `a ball that never moved has no frames`.
  - `encode then decode is the same recording`, and `decode then encode is the same bytes` — a hand-built recording with 3 events and 2 tracks; the header is `50 38 01 01` then the duration.
  - `decode refuses` — bad magic, format 2, a length that is short by one byte, 601 events, 2,401 keyframes, a time after the duration, times that go backwards, a ball id of 16, a pocket of 6: each a `FormatException`.
  - `replay` — at `t = 0` every ball is where `before` has it; halfway between two keyframes a ball is at their midpoint; a pocketed ball has `sunk > 0` after its event and is absent 180 ms later; after `durationMs`, `at` equals `after`; `after` equals `recording.ballsAfter(before)`.
  - `events in a window` — `(from, to]`, in order, each exactly once across consecutive windows.
- [ ] **Step 2: Run, fail. Step 3: Implement. Step 4: Run, pass.** `flutter test test/features/games/pool/engine/pool_recording_test.dart` — Expected: `All tests passed!`

### Task 6: The shot loop, the preview, the properties

**Files:**
- Create: `lib/features/games/pool/engine/pool_engine.dart`
- Test: `test/features/games/pool/engine/pool_engine_test.dart`, `test/features/games/pool/engine/pool_properties_test.dart`

**Interfaces — Consumes:** Tasks 1–5. **Produces:**
```dart
@immutable class PoolShot { final PoolRecording recording; final List<PoolBallAt> ballsAfter; final int steps; }
PoolShot poolSimulate({required List<PoolBallAt> balls, required PoolShotInput input,
    PoolTable table = PoolTable.sevenFoot, PoolPhysics physics = PoolPhysics.v1,
    void Function(double t, List<PoolBody> bodies)? probe});       // balls: the table before; input.place adds the cue ball
@immutable class PoolPreview { final List<(double, double)> cuePath; final (double, double)? ghost; final int? firstBall;
    final List<(double, double)> objectPath; final List<(double, double)> cueAfter; }   // metres
PoolPreview poolPreview({required List<PoolBallAt> balls, required PoolShotInput input, PoolTable table, PoolPhysics physics});
```
`poolSimulate` is Spec §3.7 exactly: bodies from integers, `poolStrike`, then steps of 0.002 s until every ball is at rest or 15,000 steps; balls in id order; ties to the lower ids; at most 64 contacts a step; dense frames every step for moving balls, reduced with the events' times kept; final positions rounded to u and written as each track's last keyframe. `poolPreview` runs the same loop and stops 0.25 s after the cue ball's first ball contact (or at its second cushion, or at rest); `objectPath` is the struck ball's first 0.30 m.

- [ ] **Step 1: Write the failing engine tests:**
  - `a shot at nothing ends at rest with one track` — only the cue ball; the recording has one track, its last keyframe equals `ballsAfter`, no `ballBall` event.
  - `the first event of a straight shot is cue on object` — `kind ballBall, a 0, b 3`, and its `force` is `round(32 × closing speed)`.
  - `the same integers give the same bytes` — `poolEncode` of two runs is identical, for 20 seeded inputs.
  - `the recording's end is the table after` — `recording.ballsAfter(before) == shot.ballsAfter`.
  - `place puts the cue ball there` — the cue track's first keyframe is `input.place`.
  - `the preview's ghost is where the full shot first touches` — within 0.1 mm of the cue ball's keyframe at the first event; `firstBall` equals that event's `b`.
  - `the preview is cheap` — at most 1,000 steps for any of 50 seeded aims (prints the worst time in ms; no time assertion).
- [ ] **Step 2: Write the failing property tests** in `pool_properties_test.dart` (seeded `Random(20261216)` in the test only; "a random legal table" = the rack broken at full power, then 0–5 balls removed):
  - `energy never rises from one step to the next` — 200 random shots, through `probe`.
  - `no two balls are ever closer than 2R − 1e-9 m, and no ball leaves the table except into a pocket` — the same 200.
  - `every shot ends in under 30 s of table time` — the same 200; prints the longest and the most events.
  - `nothing tunnels at full power` — the cue ball 5 mm from a rail aimed square at it, and 1 mm from another ball aimed at its centre, power 1000: a `cushion` event and a `ballBall` event respectively, and the property above holds.
  - `rounded tables are still legal` — after each of the 200, `ballsAfter` has no pair closer than 1,141 u and none inside a capture circle.
  - `a break is quick to compute` — prints the mean ms of 20 full-power breaks; asserts `steps ≤ 15000` and the recording ≤ 4,096 bytes.
- [ ] **Step 3: Run, fail. Step 4: Implement. Step 5: Run, pass.** `flutter test test/features/games/pool/engine/` — Expected: `All tests passed!` A failed property is a bug in the model or the loop: find it with the film strip of the failing seed (Task 7), never by loosening the bound.

### Task 7: The golden scenarios, the film strips, the fixture

**Files:**
- Create: `lib/features/games/pool/engine/pool_scenarios.dart`; generated: `supabase/functions/pool-shot/fixtures/shots.json`, `lib/features/games/pool/lab/pool_lab_expected.dart` (`const Map<String, int> poolExpectedHashes`: each fixture scenario's name and the FNV-1a hash of its recording's bytes)
- Test: `test/features/games/pool/engine/pool_scenarios_test.dart`, `test/features/games/pool/engine/pool_filmstrip_test.dart`, `test/features/games/pool/engine/pool_fixture_test.dart`

**Interfaces — Consumes:** Task 6. **Produces:**
```dart
@immutable class PoolScenario { final String name; final List<PoolBallAt> balls; final PoolShotInput input; final PoolTable table; }
const List<PoolScenario> poolScenarios;        // the twelve of Spec §12, by those names
PoolScenario poolScenario(String name);
```
The fixture: `{engine: 1, table: PoolTable.sevenFoot.toJson(), shots: [{name, balls, input, rec (base64), after}]}` for every scenario on `sevenFoot` (the ones on `PoolTable.open` are left out), keys in a fixed order, two-space indent.

- [ ] **Step 1: Write the failing scenario tests:** one `test` per row of Spec §12's table, asserting exactly that row's band (angles are measured in the test with `atan2`; the engine stays free of it). Each prints `name: measured values`.
- [ ] **Step 2: Write the film strip test:** for every scenario, draw to a `PictureRecorder` (800 px wide): the table's outline, pockets and jaws from `PoolTable`, each ball's track as a line in its colour, a dot every 100 ms, a ring at each event, the final balls, and the scenario's printed numbers; save `build/pool/<name>.png` (as `tool/game_art/render_test.dart` saves its pictures). Assert each file exists and is larger than 2 KB.
- [ ] **Step 3: Write the fixture test:** `the fixture is what this engine produces` — builds the JSON in memory and compares it with the file byte for byte; with `--dart-define=POOL_WRITE_FIXTURE=true` it writes the file first, and `pool_lab_expected.dart` with it; `the lab's hashes are this engine's` compares that file the same way.
- [ ] **Step 4: Run, fail. Step 5: Implement** the scenarios; write the fixture: `flutter test --dart-define=POOL_WRITE_FIXTURE=true test/features/games/pool/engine/pool_fixture_test.dart`.
- [ ] **Step 6: Run, pass.** `flutter test test/features/games/pool/engine/` — Expected: `All tests passed!`, twelve PNGs in `build/pool/`. A scenario outside its band is first a question about the model, then about a constant inside Spec §3.9's range; never widen a band without writing why in the phase notes.
- [ ] **Step 7: Hand over Phase 1.** Paste the printed numbers into the phase notes as one table; tell the owner the pictures are in `build/pool/` and nothing is on a phone yet.

---

# Phase 2 — The table on screen, and the lab

Ends with: the lab running on a phone with the real table, controls and replay; **the owner plays with it and tunes** (the feel gate). Phase 3 may run beside this phase.

### Task 8: The viewport, the table and the balls  *(∥ Task 9)*

**Files:**
- Create: `lib/features/games/pool/presentation/widgets/pool_viewport.dart`, `pool_table_painter.dart`, `pool_ball_painter.dart`
- Modify: `lib/features/games/platform/game_theme.dart` (`GameColors.pool = Color(0xFFA8741A)`, added to `all`)
- Test: `test/features/games/pool/pool_viewport_test.dart`, `pool_painters_golden_test.dart`; Modify: `test/features/games/platform/game_theme_test.dart` (six colours → seven; white on `pool` ≥ 3:1)

**Interfaces — Produces:**
```dart
@immutable class PoolViewport { const PoolViewport(this.size, this.table);     // the largest 2:1 table, rails included, centred in size
  Rect get cloth; double get ballRadius; Offset toScreen(double xM, double yM); (double, double) toTable(Offset at);
  Rect pocketTarget(int pocket); }                                              // at least 48×48, clamped inside size
class PoolTablePainter extends CustomPainter { PoolTablePainter(this.viewport, {this.headLit = false, this.calledPocket, this.pulse = 0}); }
abstract final class PoolLook { static const GameTheme theme = GameTheme(primary: GameColors.pool);   // Pool's colour on every screen (Tasks 21 and 22 both read it)
  static const Color cloth, clothLight, rail, railBevel, pocket, sight; static Color ball(int id); }
void paintPoolBall(Canvas canvas, Offset centre, double radius, int id, {required Float64List turn, double sunk = 0});   // turn: a 3×3 rotation
Float64List poolRolled(Float64List turn, double dxM, double dyM);              // the turn after rolling that far (UI code: trigonometry allowed)
```

- [ ] **Step 1: Write the failing tests:**
  - `the head is at the bottom` — `toScreen(0, −0.99)` is below `toScreen(0, 0.99)`; `toTable(toScreen(x, y))` is `(x, y)` within 1e-9.
  - `at 320×344 the ball is at least 8.5 px across, at 390×523 at least 13` (the spaces the play screen leaves on those phones).
  - `pocket targets are at least 48×48 and inside the box`, for all six, at both sizes.
  - `rolling a ball one circumference brings its face back` — `poolRolled(identity, 2πR, 0)` is the identity within 1e-9.
  - Goldens: `the empty table`, `the rack`, `every ball, large` (a 4×4 sheet at radius 40, also saved to `build/pool/balls.png`), `the table with the head area lit and a called pocket`.
  - `every ball has a rim that is 3:1 on the cloth` — the rim colour against `PoolLook.cloth`.
- [ ] **Step 2: Run, fail. Step 3: Implement** (Spec §2, §9: the table is one painter meant to sit in its own `RepaintBoundary`). **Step 4: Run, pass**, and `flutter test test/features/games/platform/game_theme_test.dart test/features/games/platform/games_catalogue_test.dart` — Expected: `All tests passed!` Open the goldens and look at them.

### Task 9: Aiming, as pure functions  *(∥ Task 8)*

**Files:**
- Create: `lib/features/games/pool/domain/pool_aim.dart`
- Test: `test/features/games/pool/pool_aim_test.dart`

**Interfaces — Consumes:** Tasks 1, 6. **Produces:**
```dart
@immutable class PoolAim { final double dirX, dirY; final double power; final int spinA, spinB; final (int, int)? place; final int? call;
  PoolAim turnedTo((double, double) cue, (double, double) finger);    // the aim points from the cue ball to the finger
  PoolAim turnedBy(double degrees);                                    // the ruler (0.05° per dp) and the nudges
  PoolAim withPull(double pulledDp, double stripDp);                   // power 0…1; under 0.03 is "not drawn"
  PoolAim withSpin(double a, double b);                                // clamped to the half-radius circle, thousandths
  PoolShotInput? toInput({required bool needsPlace, required bool needsCall}); }   // null until it may be sent; aim × 1e6, rounded
String? poolFirstBallProblem(int? firstBall, {required String phase, required PoolGroup? mine, required bool onEight});   // null, or a PoolRefusal name
PoolAim? poolAimAt(List<PoolBallAt> balls, int ball, int pocket, PoolTable table, {required PoolAim from});   // ghost-ball aim; null when blocked
int? poolBlocker(List<PoolBallAt> balls, int ball, int pocket, PoolTable table);
```

- [ ] **Step 1: Write the failing tests:** `the aim follows the finger around the cue ball`; `a finger on the cue ball changes nothing`; `the ruler turns by 0.05° per dp, both ways`; `a pull of the whole strip is full power, and less than 3% is not drawn`; `spin is held inside half the radius` (`withSpin(0.9, 0)` → `(500, 0)`); `the input waits for a pocket on the 8 and a place with ball in hand`; `the input's aim is an integer vector within 1e-6 of the direction`; `aiming a ball at a pocket puts the ghost one ball behind it on the pocket's line` (then `poolPreview` with that aim has `firstBall == ball`); `a ball in the way is named` (`poolBlocker`); `the first ball I may not hit is refused in words` — open table and 8; my group is solids and the ball is 12; on the 8 and the ball is 3; null for a legal one.
- [ ] **Step 2: Run, fail. Step 3: Implement. Step 4: Run, pass.** `flutter test test/features/games/pool/pool_aim_test.dart` — Expected: `All tests passed!`

### Task 10: The table that plays a recording  *(∥ Task 11)*

**Files:**
- Create: `lib/features/games/pool/presentation/widgets/pool_table_view.dart`
- Test: `test/features/games/pool/pool_table_view_test.dart`

**Interfaces — Consumes:** Tasks 5, 8. **Produces:**
```dart
class PoolTableController extends ChangeNotifier {
  void show(List<PoolBallAt> balls);                                    // at rest, no motion
  Future<void> play(List<PoolBallAt> before, PoolRecording recording, {int power = 0});  // completes when the last ball has stopped or on skip; power: the stroke's, for Task 27's strike
  void skip(); bool get playing; List<PoolBallView> get views;
  Stream<PoolEvent> get events; }                                       // each event once, as its time is passed
class PoolTableView extends StatefulWidget { const PoolTableView({required this.controller, this.overlay, this.headLit = false,
    this.calledPocket, this.onPocketTap, this.entrance = false, super.key}); }
```
The table painter sits in its own `RepaintBoundary`; the balls are a second painter that repaints from the controller. Under Reduce Motion (`reduceMotionOf`) `play` cross-fades before to after in 200 ms and emits only the pocketed events and the first event. Each ball's turn is kept by the view while it is mounted and advanced by `poolRolled` along its track.

- [ ] **Step 1: Write the failing tests:** `show draws every ball at rest`; `play ends with the table after` (`views` equal `PoolReplay.after`); `events arrive once each, in order` (pumped in 16 ms frames); `skip ends at once with the table after and no more events`; `a second play while one runs skips the first`; `under Reduce Motion no ball is ever drawn between its start and its end` (every pumped frame's `views` are the before or the after); `the table layer does not repaint while balls move` (a counting painter); `a pocket tap reports its id only when onPocketTap is given`; `the entrance runs once and not under Reduce Motion`.
- [ ] **Step 2: Run, fail. Step 3: Implement. Step 4: Run, pass.** `flutter test test/features/games/pool/pool_table_view_test.dart` — Expected: `All tests passed!`

### Task 11: The controls  *(∥ Task 10)*

**Files:**
- Create: `lib/features/games/pool/presentation/widgets/pool_aim_overlay.dart` (aim line, ghost ball, cue, loupe), `pool_cue_strip.dart` (cue strip, ruler, cue-ball button), `pool_spin_picker.dart`, `pool_placement.dart`
- Test: `test/features/games/pool/pool_controls_test.dart`, `pool_controls_golden_test.dart`

**Interfaces — Consumes:** Tasks 6, 8, 9. **Produces:**
```dart
class PoolAimOverlay extends StatelessWidget { const PoolAimOverlay({required this.viewport, required this.cue, required this.aim,
    required this.preview, required this.lines, required this.problem, this.finger, super.key}); }   // lines false: ghost only
class PoolAimSurface extends StatelessWidget { … onAim(PoolAim), onFinger(Offset?) }        // the drag on the table
class PoolCueStrip extends StatelessWidget { … onPull(double power), onRelease(), onCancel(), onRuler(double degrees), onSpinTap(); enabled; reason }
Future<(int, int)?> showPoolSpinPicker(BuildContext context, {required int a, required int b});
class PoolPlacement extends StatelessWidget { … onMoved((int, int) at), problem }           // the cue ball in its ring, drawn above the finger
```

- [ ] **Step 1: Write the failing tests:** `dragging on the table turns the aim` (the callback's direction points at the finger); `the ghost ball is at the preview's ghost`; `a first ball I may not hit draws the ghost crossed, with lines on or off`; `with lines off there are no paths`; `the loupe shows while a finger is down and the ball is under 14 px, in the corner farthest from the finger, and not under Reduce Motion's animation`; `pulling the cue reports power and ticks each tenth` (`FakeHaptics.selectionCount`); `letting go above 3% releases; sliding back cancels`; `a disabled strip does not pull and says its reason`; `the ruler reports 0.05° per dp`; `the spin dot cannot leave the half-radius circle; Centre puts it back; the picker fits 320×568`; `the placed ball follows the finger from above it, turns red over a ball, and is not dropped there`; `every control is at least 48 dp high and has a spoken name`. Goldens: aim with a legal ball, aim with a crossed ghost, the band at 320 and 390 wide, the spin picker.
- [ ] **Step 2: Run, fail. Step 3: Implement** (Spec §8.2; the spin picker on the shared sheet scaffold). **Step 4: Run, pass.** `flutter test test/features/games/pool/pool_controls_test.dart test/features/games/pool/pool_controls_golden_test.dart` — Expected: `All tests passed!`

### Task 12: The lab, and the owner's feel gate

**Files:**
- Create: `lib/features/games/pool/lab/pool_lab_main.dart`, `lib/features/games/pool/lab/pool_lab_screen.dart`
- Test: `test/features/games/pool/pool_lab_test.dart`

**Interfaces — Consumes:** Tasks 6–11. The lab is its own `main()` (a bare `MaterialApp` with the games' theme and a `ProviderScope`); nothing in the app imports it; no route, no server, no shared file.

Contents (Spec §11): the table with the real controls; **Shoot** simulates (`Isolate.run`) and plays; a drawer with one slider per `PoolPhysics` constant inside Spec §3.9's range and **Copy values** (the `PoolPhysics(...)` literal, to the clipboard); a button per scenario; **Rack**, **Clear**, drag any ball; a frame read-out (worst build and raster ms of the last shot, from `SchedulerBinding.addTimingsCallback`); **Determinism check** (simulates every fixture scenario with `v1` on this device and compares each recording's FNV-1a hash with `poolExpectedHashes`; shows a tick or the first name that differs).

- [ ] **Step 1: Write the failing tests:** `the lab opens with a rack and a cue ball`; `a slider changes the constant the next shot uses` (the same input ends elsewhere); `Shoot plays and ends at rest`; `a scenario button sets its table`; `the determinism check passes on this machine`; `Copy values holds every constant`.
- [ ] **Step 2: Run, fail. Step 3: Implement. Step 4: Run, pass.** `flutter test test/features/games/pool/pool_lab_test.dart` — Expected: `All tests passed!`
- [ ] **Step 5: Run it.** `flutter run -t lib/features/games/pool/lab/pool_lab_main.dart` on the simulator: shoot each scenario once, read the frame read-out, fix what is plainly wrong.
- [ ] **Step 6: The feel gate (owner).** Hand the owner the command and the "Feel" list from the Owner checklist. Their slider values come back as a `PoolPhysics(...)` literal: write them into `PoolPhysics.v1`, regenerate the fixture (Task 7 Step 5), re-run `flutter test test/features/games/pool/engine/` and, if Phase 3 has reached it, Task 15's Deno tests. **Phases 4 and 5 may start before the gate closes; the constants are frozen before the owner deploys.**

---

# Phase 3 — The referee

Ends with: two migrations applied to `attune_spec3a` only, their contracts green, and a scripted game (a legal break, an assignment, a foul with ball in hand, a called 8) refereed end to end by the function's handler and the SQL writer. May run beside Phase 2.

Server words. Error object `{"error": true, "code": "<CODE>", "message": "<sentence>"}` from `public.pool_error(p_code text)`, in the shape of `chess_error`. Codes: `UNAUTHORIZED`, `INVALID_INPUT`, `NOT_FOUND`, `FORBIDDEN`, `RATE_LIMITED`, `SESSION_EXPIRED`, `GAME_OVER`, `NOT_YOUR_TURN`, `STALE_SHOT`, `BAD_RECORDING`, `STATE_CHANGED`, `RESIGN_INSTEAD`, `INTERNAL_ERROR` (function), `METHOD_NOT_ALLOWED` (function). Messages are generic and never carry an id, a position or SQL text.

### Task 13: The rules, as a pure function  *(∥ Task 14)*

**Files:**
- Create: `supabase/functions/pool-shot/rules.ts`, `supabase/functions/pool-shot/rules.test.ts`

**Interfaces — Produces:**
```ts
export type Phase = "break" | "open" | "groups";
export interface Ball { id: number; x: number; y: number; }                       // u
export interface Ev { t: number; kind: 1 | 2 | 3; a: number; b: number; }
export interface Before { phase: Phase; balls: Ball[]; shooterGroup: "solids" | "stripes" | null; shotNo: number; }
export interface Verdict { fouls: string[]; first_contact: number | null; pocketed: [number, number][];
  assigned: "solids" | "stripes" | null; eight_spotted: boolean; turn: "same" | "other";
  result: null | "win" | "loss" | "draw"; reason: string | null; }
export interface Judged { verdict: Verdict; phase: Phase; ballInHand: boolean; balls: Ball[]; }   // balls: the table after, 8 put back, cue ball gone on a scratch
export function onEight(before: Before): boolean;
export function judge(before: Before, events: Ev[], after: Ball[], call: number | null, shotLimit: number): Judged;
export function spotEight(balls: Ball[]): Ball;       // the foot spot, else the nearest free place towards the foot rail in steps of 143 u
```

- [ ] **Step 1: Write the failing tests** (hand-built event lists; a helper `ev(t, kind, a, b)`), one `Deno.test` each, named for Spec §6:
  - Break: `a break that pockets a ball goes again on an open table`; `a break where four balls reach a cushion passes the turn with no foul`; `a soft break is a foul with ball in hand`; `a scratch on the break is a foul and the table is open`; `the 8 on the break is put back and the game goes on`; `the 8 and the cue ball on the break: put back, foul, ball in hand`; `a ball pocketed on the break assigns nothing`.
  - Open table: `the first ball to fall gives its group, and the shooter goes again`; `a solid then a stripe in one shot gives solids`; `touching the 8 first on an open table is a foul`; `a ball pocketed on a foul assigns nothing`; `a legal shot that pockets nothing passes the turn, no foul`.
  - Groups: `my own ball first, then a cushion: legal, turn passes`; `my own ball pocketed: I go again`; `only my partner's ball pocketed: legal, it stays down, turn passes`; `my partner's ball first is wrong_ball_first`; `no ball touched is no_contact`; `no cushion and no pocket after contact is no_rail`; `a cushion before contact does not count`; `a jaw counts as a cushion`; `a scratch lists scratch and removes the cue ball`; `two fouls are both listed`.
  - The 8: `called pocket, legal: win, eight_ball`; `wrong pocket: loss, eight_wrong_pocket`; `with a scratch: loss, eight_foul`; `with my last ball on the same shot: loss, eight_early`; `while I still have balls: loss, eight_early`; `on an open table after the break: loss, eight_early`; `a scratch while on the 8, the 8 still up: only a foul`; `on the 8, another ball first is wrong_ball_first`; `pocketing my partner's last ball puts them on the 8` (`onEight` for the next shooter).
  - `the shot limit ends the game as a draw` — `shotNo = shotLimit − 1`, no result otherwise → `draw`, `shot_limit`; a win on that shot is still a win.
  - `the 8 is put back beside a ball on the spot` — a ball on the foot spot: the 8 lands at least 1,143 u from every ball, on `x = 0`, towards the foot rail.
- [ ] **Step 2: Run, fail.** `cd /Users/user/attune/supabase/functions/pool-shot && deno test rules.test.ts` — fails: no module.
- [ ] **Step 3: Implement** (Spec §6, steps 1–7 in that order). **Step 4: Run, pass** — Expected: `ok | 33 passed | 0 failed`. `deno check rules.ts` is clean.

### Task 14: Migration 1 — schema, sessions, reads  *(∥ Task 13)*

**Files:**
- Create: `supabase/migrations/20270113100900_pool_schema_and_sessions.sql`, `supabase/tests/pool_sessions_contracts.sql`

**Interfaces — Produces (SQL):** the columns, the CHECK and the table `pool_shots` of Spec §5, and:
```sql
pool_rack() RETURNS jsonb IMMUTABLE            -- the fifteen object balls of Spec §3.1 as [[id,x,y],…]; no cue ball
pool_inactivity() RETURNS interval IMMUTABLE   -- '14 days'
pool_shot_limit() RETURNS integer IMMUTABLE    -- 200
pool_error(p_code text) RETURNS jsonb
pool_create_session(p_relationship_id uuid, p_idempotency_key text) RETURNS jsonb     -- {session_id, existing}
pool_accept_session(p_session_id uuid) RETURNS jsonb                                  -- {ok, existing}
pool_end_session(p_session_id uuid, p_expected_status text) RETURNS jsonb             -- {ok, existing}
get_pool_state(p_session_id uuid, p_after_shot integer DEFAULT 0) RETURNS jsonb       -- Spec §7
get_active_pool_session(p_relationship_id uuid) RETURNS jsonb
expire_pool_for_relationship(p_relationship_id uuid) RETURNS void     -- no client grant
expire_pool_sessions() RETURNS int     -- service_role; cron 'expire-pool-sessions', '37 * * * *'; also sets pool_shots.rec NULL for games ended over 7 days ago
```
Each function is its Chess twin in `20270113100800` with only these differences:
- `pool_create_session`: inserts `game_type 'pool'`, `pool_phase 'break'`, `pool_ball_in_hand true`, `pool_balls = pool_rack()`, `pool_shot_no 0`, and `pool_breaker_user_id` = the member who did not create it (as `20270113100830`).
- Trigger `pool_session_starts` (BEFORE UPDATE, `invited` → `active`, `game_type = 'pool'`): `current_turn_user_id := pool_breaker_user_id`, `started_at := COALESCE(started_at, now())`.
- `pool_end_session`: expected `'active'` with `pool_shot_no >= 2` answers `RESIGN_INSTEAD`.
- `get_pool_state`: Spec §7's reply; `shots` = the newest 12 with `shot_no > p_after_shot`, ascending; `p_after_shot` NULL or negative is `INVALID_INPUT`.
- Expiry: invitations after 48 hours (`invite_expired`); active with `COALESCE(newest pool_shots.created_at, started_at, created_at) < now() − pool_inactivity()` (`inactivity`).
- Restated from live, each with `'pool'` added beside `'chess'` and nothing else changed: `game_invite_type_allowed`, `game_invite_create` (hands pool to `pool_create_session`), `game_invite_accept` (hands pool to `pool_accept_session`), `abandon_session_game` (a no-op for pool), `increment_skip_count` (refuses pool), `game_queue_turn_push` (pool in its games list), and the five row policies on `game_sessions` and `game_session_rounds`.
- Not touched, and why (in the header): `game_type_display_name` (answers `Pool`), `abandon_session_games_on_relationship_change` (already ends it), `notify_game_invite` and the card insert trigger (generic).
- Grants as Chess: PUBLIC and anon nothing; `authenticated` on the member functions; `expire_pool_sessions` to `service_role`; the helpers and triggers to nobody.

- [ ] **Step 1: Write the failing contracts** in `pool_sessions_contracts.sql`, block for block as `supabase/tests/chess_sessions_contracts.sql` (`BEGIN; … ROLLBACK;`, its fixture users and `pg_temp.act`): `BLOCK create` (the row is `invited`, phase `break`, 15 balls, ball in hand, breaker = B; the same key is `existing`; C is `FORBIDDEN`), `card`, `accept` (turn = the breaker), `generic_accept`, `breaker_is_invitee` (whoever creates), `end` (ended at shot 0 and 1; `RESIGN_INSTEAD` at 2; `STATE_CHANGED`; `'bogus'` → `INVALID_INPUT`), `state` (every key of Spec §7, `shots = []`; C `FORBIDDEN`; random uuid `NOT_FOUND`; signed out `UNAUTHORIZED`), `state_after` (FIXTURE 14 shot rows: `after 0` returns shots 3–14; `after 13` returns one; `after −1` `INVALID_INPUT`), `closed_chapter`, `couple_leaves`, `lapse` (49 hours; 15 days; 13 days stays), `recording_trim` (FIXTURE a game completed 8 days ago: `rec` NULL after the sweep; 6 days ago: kept), `member_cannot_write` (UPDATE of `pool_balls`, INSERT of a pool session, INSERT and SELECT on `pool_shots`, a round row), `invite_path`, `grants`, `others_untouched` (`game_invite_type_allowed('chess')` still true; `chess_sessions_contracts.sql` re-run after the migration still holds).
- [ ] **Step 2: Run and see it fail.** `psql -X -q -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/pool_sessions_contracts.sql` — fails at `BLOCK create` (no function).
- [ ] **Step 3: Write the migration** (header: what it adds; each restated object with its source and its diff).
- [ ] **Step 4: Apply and pass.** `psql -X -q -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/migrations/20270113100900_pool_schema_and_sessions.sql && psql -X -q -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/pool_sessions_contracts.sql` — Expected: exit 0, the last line `pool_sessions_contracts: all held`. Then the neighbours, unchanged and exit 0: `chess_sessions_contracts.sql`, `chess_moves_contracts.sql`, `game_invite_contracts.sql`, `games_contracts.sql`, `snakes_word_hunt_rules_contracts.sql`, `game_turn_push_contracts.sql`.

### Task 15: Decoding and sanity on the server, against the engine's own recordings  *(∥ Task 16)*

**Files:**
- Create: `supabase/functions/pool-shot/recording.ts`, `sanity.ts`, `table.ts`, `recording.test.ts`, `sanity.test.ts`

**Interfaces — Consumes:** Task 7's fixture. **Produces:**
```ts
// table.ts — the geometry in u, by hand, equal to the fixture's `table`
export const TABLE: { halfWidth: number; halfLength: number; headString: number; ballDiameter: number;
  pockets: { id: number; capture: [number, number]; captureRadius: number }[] };
// recording.ts
export interface Recording { format: number; engine: number; durationMs: number; events: (Ev & { force: number })[];
  tracks: { ball: number; frames: { t: number; x: number; y: number }[] }[]; }
export function decode(base64: string): Recording | null;                 // null for anything Spec §4.2–4.3 does not allow
export function ballsAfter(before: Ball[], rec: Recording): Ball[];
// sanity.ts
export interface Input { place: [number, number] | null; aim: [number, number]; power: number; spin: [number, number]; call: number | null; }
export function parseInput(value: unknown): Input | null;                 // Spec §4.1 ranges; integers only
export function placeProblem(place: [number, number], balls: Ball[], headOnly: boolean): string | null;
export function sane(before: Ball[], input: Input, rec: Recording): string | null;   // null = sane; else a short reason name (tests only, never logged or returned)
```

- [ ] **Step 1: Write the failing tests:**
  - `recording.test.ts`: `every fixture recording decodes`, with the event and track counts the header states; `the table after is the fixture's after`, for every shot; `decode refuses` the same nine corruptions as Task 5, and a string that is not base64, and one over 16 KB.
  - `sanity.test.ts`: `the geometry is the engine's` — `TABLE` deep-equals the fixture's `table` (the fields it has); `every fixture shot is sane`; then one test per check of Spec §6's sanity list, each made by corrupting a fixture recording in memory: a ball that is not on the table; a ball pocketed twice; two tracks for one ball; a first keyframe 3 u off; a cue track that does not start at `place`; a 12 m/s hop; a pocketed ball that ends in the middle of the table; an event after its ball was pocketed; the cue ball leaving 10° off the aim; a ball ending 1,100 u from another; a ball ending outside the cushions; a ball ending inside a capture circle; an event time past the duration. `parseInput` refuses power 0 and 1001, aim `[0, 0]`, a float, spin outside the circle, pocket 6. `placeProblem`: on a ball, in a pocket, off the table, ahead of the head string when `headOnly`.
- [ ] **Step 2: Run, fail. Step 3: Implement. Step 4: Run, pass.** `deno test --allow-read recording.test.ts sanity.test.ts` — Expected: `ok | … passed | 0 failed`; `deno check sanity.ts recording.ts` clean.

### Task 16: Migration 2 — the shot writer only the server may call  *(∥ Task 15)*

**Files:**
- Create: `supabase/migrations/20270113100910_pool_shots_referee.sql`, `supabase/tests/pool_shots_contracts.sql`, `supabase/tests/pool_shot_concurrent_test.sh`

**Interfaces — Produces (SQL, `service_role` only):**
```sql
pool_shot_context(p_session_id uuid, p_actor uuid, p_expected_shot_no integer, p_rec_sha256 text) RETURNS jsonb   -- STABLE, reads only
  -- {ok, existing: false, phase, balls, ball_in_hand, shooter_group, shot_no, shot_limit}, or a stored shot's reply (existing: true), or an error
pool_apply_shot(p_session_id uuid, p_actor uuid, p_expected_shot_no integer, p_input jsonb, p_rec text, p_rec_sha256 text,
                p_verdict jsonb, p_phase text, p_ball_in_hand boolean, p_balls_after jsonb) RETURNS jsonb
  -- {ok, existing, shot_no, verdict, phase, ball_in_hand, balls, solids_user_id, current_turn_user_id, status, result_reason, winner_user_id}
pool_lapse_session(p_session_id uuid) RETURNS jsonb
```
The checks, in Chess's order (`chess_move_context` / `chess_apply_move`, `20270113100810`), in the context and again in the writer under the row lock: `INVALID_INPUT`; `NOT_FOUND`; `FORBIDDEN`; the same `rec_sha256` already stored at `expected + 1` by the actor → `existing: true` (even after the end); `SESSION_EXPIRED` (couple not active or chat archived); `GAME_OVER` / `SESSION_EXPIRED`; lapsed → the writer abandons and answers `SESSION_EXPIRED`; `STALE_SHOT` (`pool_shot_no <> expected`); `NOT_YOUR_TURN`. The writer then refuses (`INVALID_INPUT`): a verdict that is not an object with exactly Spec §5's keys and enums; a `p_phase` outside the three; `p_balls_after` that is not an array of at most 16 `[id, x, y]` integer triples with distinct ids 0–15 inside the table; a `p_rec` over 22,000 characters; a result without a reason or a reason outside the list. It writes the shot row (`balls_before` = the head's balls), then one session UPDATE: balls, phase, ball in hand, `pool_shot_no + 1`, `pool_solids_user_id` from `verdict.assigned` and the actor, the turn from `verdict.turn`, and on a result `status 'completed'`, `winner_user_id` (the actor on `win`, the partner on `loss`, NULL on `draw`), `pool_result_reason`, `completed_at`, the turn cleared. Trigger `move_game_card_for_pool` on the insert moves the chat card (as `move_game_card_for_chess`). Pushes as Chess's writer: cancel the actor's, queue `'turn'` for the partner only when the turn passes, `'ended'` at a result, inside `BEGIN … EXCEPTION WHEN OTHERS THEN RAISE WARNING` with the SQLSTATE only. `lock_timeout = '3s'`.

- [ ] **Step 1: Write the failing contracts** in `pool_shots_contracts.sql` (a helper `pg_temp.shot(session, actor, no, verdict jsonb, balls jsonb)` calls the writer as `service_role` with a fixed recording): `BLOCK grants` (`authenticated` and anon cannot execute the three; a member-role call is refused); `first_shot` (row 1 written with `balls_before` = the rack; head updated; phase `open`); `turn_same_keeps_the_turn_and_sends_no_push`; `turn_other_passes_and_queues_one_neutral_push` (the payload carries no name, ball or result); `assigned_sets_solids_user` (for `solids` the actor, for `stripes` the partner); `resend_is_existing` (same hash: `existing: true`, one row, even after the game ended); `different_bytes_is_stale`; `wrong_number_is_stale`; `not_your_turn`; `win_completes_with_the_actor`; `loss_completes_with_the_partner`; `draw_has_no_winner`; `after_the_end_is_game_over`; `lapsed_is_abandoned_then_expired`; `bad_verdict_shapes` (a missing key, an unknown foul code is accepted as text but an unknown `turn` is not, 17 balls, a duplicate id, a ball outside the table); `card_moves_to_the_shooter`; `stranger_forbidden`; `context_reads_only` (no row changes after a context call).
- [ ] **Step 2: Write the race script** `pool_shot_concurrent_test.sh` as `chess_move_concurrent_test.sh`: Case A two different shots at one number → one row, the other `STALE_SHOT`; Case B the same shot twice → one row, the other `existing: true`. (Case C is Task 17's.)
- [ ] **Step 3: Run, fail. Step 4: Write the migration. Step 5: Apply and pass.** `psql -X -q -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/migrations/20270113100910_pool_shots_referee.sql && psql -X -q -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/pool_shots_contracts.sql && bash supabase/tests/pool_shot_concurrent_test.sh` — Expected: `pool_shots_contracts: all held`, `Case A PASS`, `Case B PASS`. Remove the row lock in a scratch copy and see Case A fail, then put it back.

### Task 17: Resigning and the lapse (same migration)

**Files:**
- Modify: `supabase/migrations/20270113100910_pool_shots_referee.sql`, `supabase/tests/pool_shots_contracts.sql`, `supabase/tests/pool_shot_concurrent_test.sh`

**Interfaces — Produces:** `pool_resign(p_session_id uuid) RETURNS jsonb` (`authenticated`; `{ok}`; `STATE_CHANGED` when `pool_shot_no < 2`; the partner wins, `resignation`; one `'ended'` push through the session trigger, as `chess_resign`), and `pool_lapse_session` proven.

- [ ] **Step 1: Write the failing blocks:** `resign_before_two_shots_is_state_changed`; `resign_gives_the_partner_the_win_and_one_push`; `resign_twice_is_game_over`; `resign_on_a_lapsed_game_is_session_expired`; `a_stranger_cannot_resign`; `lapse_session_abandons_only_a_lapsed_active_game`; `the_result_shape_check_refuses_a_winner_on_a_draw`. Race Case C: a resign holding the row makes a concurrent shot wait, then `GAME_OVER` with nothing written.
- [ ] **Step 2: Run, fail. Step 3: Implement. Step 4: Re-apply and pass** (Task 16's command) — Expected: `all held`, `Case A PASS`, `Case B PASS`, `Case C PASS`; `pool_sessions_contracts.sql` still holds.

### Task 18: The edge function, and a scripted game

**Files:**
- Create: `supabase/functions/pool-shot/handler.ts`, `index.ts`, `handler.test.ts`
- Modify: `supabase/config.toml` (add `[functions.pool-shot]` with `verify_jwt = true`, beside chess-move's)

**Interfaces — Consumes:** Tasks 13, 15, 16, 17. **Produces:**
```ts
export interface PoolShotDeps {
  userId: () => Promise<string | null>;
  context: (a: { sessionId: string; actor: string; shotNo: number; recSha256: string }) => Promise<Record<string, unknown>>;
  apply: (a: { sessionId: string; actor: string; shotNo: number; input: Input; rec: string; recSha256: string; judged: Judged }) => Promise<Record<string, unknown>>;
  lapse: (sessionId: string) => Promise<void>;
}
export async function handlePoolShot(req: Request, deps: PoolShotDeps): Promise<Response>;
```
Order, as `chess-move/handler.ts`: `POST` only (405) → body read with a hard cap of 32,768 bytes, JSON `{session_id: uuid, shot_no: integer 0–10000, input, rec: string}`, `parseInput`, `decode` → `INVALID_INPUT` (200) → no user: 401 → `context` → on `SESSION_EXPIRED` call `lapse` (a failure is logged by name and the answer kept) → an error or `existing: true` is returned as it is → `place` given exactly when the context says ball in hand, and legal by `placeProblem` (`headOnly` in phase `break`), `call` present exactly when `onEight` → else `INVALID_INPUT` → `sane(before with the cue ball placed, input, rec)` → else `BAD_RECORDING` → `judge(…)` → `apply` → its answer. A thrown error → 500 `INTERNAL_ERROR` and one line `pool_shot_failed <error name>`. Each RPC aborted after 5 s. `index.ts` wires it as `chess-move/index.ts` (`requireUser`, `serviceRoleClient().rpc(…)`, an RPC `error` thrown).

- [ ] **Step 1: Write the failing handler tests** (fake deps recording calls; bodies built from the fixture): `GET` → 405; no user → 401, no dep called; a 40,000-byte body, a bad uuid, `shot_no: −1`, `1.5`, an input with power 0, a `rec` that does not decode → `INVALID_INPUT`, no dep called; a context error is returned and `apply` not called; `existing: true` is returned and `apply` not called; `SESSION_EXPIRED` calls `lapse` once; a missing `place` with ball in hand, a `place` on a ball, a `place` ahead of the head string on the break, a missing `call` on the 8 → `INVALID_INPUT`; a corrupted recording → `BAD_RECORDING`, `apply` not called; a sane shot → `apply` called once with the token's user (an `actor` in the body is ignored), the judged verdict and the table after; `apply` throwing → 500, and the captured `console.error` contains none of the session id, the user id, the recording or a coordinate.
- [ ] **Step 2: Run, fail. Step 3: Implement. Step 4: Run, pass.** `deno test --allow-read` in `supabase/functions/pool-shot` — Expected: `ok | … passed | 0 failed`; `deno check index.ts` clean.
- [ ] **Step 5: Referee a scripted game end to end, and hand over Phase 3.** A throwaway Deno script in the scratchpad (not in the repo) builds `PoolShotDeps` over a local `psql` connection to `attune_spec3a`, inside one transaction that is rolled back, and plays: the fixture's `break`; then hand-made recordings (straight tracks built by a small helper, sane by construction) for a shot that assigns solids, a scratch, a placed cue ball, and a called 8. It prints each reply; the game ends `eight_ball` for the right player, and a shot sent out of turn in the middle is refused with nothing written. Paste the output into the phase notes; tell the owner the referee is working on the local database and nothing is deployed.

---

# Phase 4 — The game on the shell

Ends with: Pool in the hub, the chat list and the router; a whole game playable against the fake referee in tests, and on two phones once the owner deploys.

### Task 19: Models, the gateway, and a fake referee for tests

**Files:**
- Create: `lib/features/games/pool/models/pool_models.dart`, `lib/features/games/pool/services/pool_service.dart`, `lib/features/games/pool/presentation/state/pool_provider.dart`
- Test: `test/features/games/pool/pool_models_test.dart`, `pool_service_test.dart`, `support/pool_fakes.dart`, `pool_fakes_test.dart`

**Interfaces — Produces** (each the shape of its Chess twin in `chess_models.dart` / `chess_service.dart`):
```dart
@immutable class PoolVerdict { fouls, firstContact, pocketed, assigned, eightSpotted, turnPasses, result, reason; factory PoolVerdict.fromJson }
@immutable class PoolShotRecord { shotNo, userId, input, recording (PoolRecording?), ballsBefore, ballsAfter, verdict }
@immutable class PoolSession { …every key of get_pool_state…; List<PoolShotRecord> shots; PoolGroup? groupOf(String userId); bool onEight(String userId); }
@immutable class PoolShotReply { existing, shotNo, verdict, session head fields }
class PoolApiError implements Exception { final String code; }
abstract class PoolGateway { create, accept, end, resign, state(sessionId, {afterShot}), active(relationshipId), sendShot({sessionId, shotNo, input, recording}) }
class PoolService { … 30 s timeout; sendShot resends the same bytes once on INTERNAL_ERROR or a timeout … }
```
`FakePoolReferee implements PoolGateway` (tests only): holds a session, answers from a queue of scripted `PoolVerdict`s, applies `recording.ballsAfter`, and reproduces `STALE_SHOT`, `NOT_YOUR_TURN`, `existing`, a lost reply and a failed send on demand.

- [ ] **Step 1: Write the failing tests:** `a state reply parses, key for key` (a JSON literal copied from `get_pool_state`'s output on `attune_spec3a`, lesson 5); `a shot with a trimmed recording parses with none`; `an error object becomes PoolApiError with its code`; `sendShot posts {session_id, shot_no, input, rec} and nothing else`; `a lost reply is resent once with the same bytes`; `the fake referee refuses what the server refuses` (out of turn, stale number, same bytes → existing).
- [ ] **Step 2: Run, fail. Step 3: Implement. Step 4: Run, pass.** `flutter test test/features/games/pool/pool_models_test.dart test/features/games/pool/pool_service_test.dart test/features/games/pool/pool_fakes_test.dart` — Expected: `All tests passed!`

### Task 20: State, every sentence, and the calls

**Files:**
- Create: `lib/features/games/pool/domain/pool_state.dart`, `lib/features/games/pool/domain/pool_strings.dart`, `lib/features/games/pool/presentation/pool_calls.dart`, `lib/features/games/pool/presentation/state/pool_prefs.dart`
- Test: `test/features/games/pool/pool_state_test.dart`, `pool_strings_test.dart`, `pool_calls_test.dart`

**Interfaces — Produces:** as `chess_state.dart` / `chess_calls.dart` (standing, landing state, the session read, the writes behind `GameWriteGates`), plus:
```dart
List<PoolShotRecord> poolUnseen(PoolSession session, int seenShotNo);          // the shots to replay, oldest first
abstract final class PoolStrings { … }                                          // every sentence of Spec §8, §10 and the result reasons
  static String shotSaid(PoolVerdict v, {required bool mine, String? name});   // "Ama pocketed the 3 ball and the 5 ball.", "You missed."
  static String foulSaid(String code, {…context…});                            // Spec §8.4
  static String consequence(PoolVerdict v, {required bool mine, String? name}); // ball in hand, group assigned, on the 8
  static String tableSaid(PoolSession s, String me, {String? name});           // the screen reader's summary, Spec §10
  static String resultSaid(String reason, {required bool won, String? name});
  static String serverRefusal(String code);
class PoolSeenShots { static String key(String sessionId) => 'games.pool.seen.$sessionId'; }   // per phone
final poolAimLineProvider, poolStepControlsProvider;                            // 'games.pool.aim_line' (true), 'games.pool.step_controls' (false)
```
The send, in `pool_calls.dart`: `Future<PoolSendOutcome> sendShot(…)` returns `judged(reply)`, `news` (a `STALE_SHOT` / `NOT_YOUR_TURN` / `GAME_OVER`: re-read, never shown as a failure), `expired`, or `failed(recording kept)`; after a write that worked the controls stay quiet until the re-read has come back with data.

- [ ] **Step 1: Write the failing tests:**
  - `pool_strings_test.dart`: every foul code has a sentence for each context; every result reason has a won and a lost sentence; every server code has a refusal; every sentence ends with a full stop, has no colon fragment, and none contains `opponent`, `Partner ` or `both of you`; `shotSaid` for nothing pocketed, one ball, two balls, the partner's ball, with and without a name; `tableSaid` names the group in words and counts the balls.
  - `pool_state_test.dart`: `unseen shots are those above the seen number, oldest first`; `the landing state` for no game, invited by me, invited by my partner, my shot, their shot, over (as `chess_state_test.dart`); `my group and whether I am on the 8` from the head.
  - `pool_calls_test.dart` (the fake referee): `a judged shot re-reads and wakes the controls only when the read has data`; `a stale shot re-reads and shows no failure`; `a failed send keeps the recording and re-reads nothing` (lesson 1); `Send again sends the same bytes`; `an expired game is drawn as ended for this app run`; `the seen number is kept for the phone`.
- [ ] **Step 2: Run, fail. Step 3: Implement. Step 4: Run, pass.** `flutter test test/features/games/pool/pool_state_test.dart test/features/games/pool/pool_strings_test.dart test/features/games/pool/pool_calls_test.dart` — Expected: `All tests passed!`

### Task 21: The game's definition, and Pool everywhere a game is listed  *(∥ Task 22)*

**Files:**
- Create: `lib/features/games/pool/pool_game.dart`, `lib/features/games/pool/presentation/widgets/pool_artwork.dart` (`PoolSample` and a `poolArtwork` that shows it for now), `pool_settings.dart` (an empty `PoolSettings` for now), `pool_past_games_sheet.dart`
- Modify (one entry each, nothing reordered; the list is Chess's Task 12 with `pool` after `chess`): `lib/features/games/platform/games_catalogue.dart`; `game_destinations.dart` (enum value `pool` last; both type lists; the icon map; `openGameRoute` pushing `'poolGame'`); `game_push.dart` (`_sessionInQuery` gains `'poolGame'`); `lib/features/games/invites/state/game_invite_provider.dart` (`kInvitableGameTypes`); `lib/features/games/presentation/widgets/game_icon.dart` (`'pool'`: the nearest Material glyph; `Icons.circle_outlined` if none is better); `game_palette.dart`; `lib/features/games/presentation/providers/games_hub_providers.dart` (`'pool': 'Pool'`); `lib/features/games/presentation/widgets/game_message_bubble.dart` (`_cardsOpenWhenOver` gains `'pool'`; a completed pool card with no winner says `PoolStrings.cardDraw`); `lib/features/games/platform/game_play_stats.dart` (the comment's pool line); `tool/game_art/render_test.dart` (`'pool': poolGame`)
- Test: `test/features/games/pool/pool_controller_test.dart`, `pool_past_games_test.dart`; Modify the tests that pin the lists (seven launch games, pool last): `games_catalogue_test.dart`, `game_registry_test.dart`, `game_destinations_test.dart`, `game_push_test.dart`, `test/core/notifications/game_push_tap_test.dart`, `game_icon_test.dart`, `game_card_label_test.dart`, `game_card_opens_test.dart`, `game_invite_composer_test.dart`

`poolGame`: `gameType 'pool'`, `collectionLabel 'Arcade'`, `theme: PoolLook.theme`, `heroBuilder` the sample, `artworkBuilder: poolArtwork`, `howToPlay: PoolStrings.howToPlay`, `settingsBuilder: (_) => const PoolSettings()`, `controller: const PoolController()` (as `ChessController`), `numberedRows: false`.

- [ ] **Step 1: Run the pinned list tests and record what passes now.** **Step 2: Write the failing tests** (as `chess_controller_test.dart`, `chess_past_games_test.dart`; the list tests updated to seven). **Step 3: Implement. Step 4: Run, pass.** `flutter test test/features/games/pool/pool_controller_test.dart test/features/games/pool/pool_past_games_test.dart test/features/games/platform test/core/notifications/game_push_tap_test.dart` — Expected: every test that passed in Step 1 passes, plus the new ones. **Regression risk:** every game's hub card, chat card and push tap goes through these lists; a list test that failed before Step 1 for the owner's in-flight edits is named in the notes, not fixed here.

### Task 22: The play screen: my shot  *(∥ Task 21)*

**Files:**
- Create: `lib/features/games/pool/presentation/screens/pool_play_screen.dart`, `lib/features/games/pool/presentation/widgets/pool_game_ui.dart`
- Test: `test/features/games/pool/pool_play_test.dart`, `test/features/games/pool/support/shell_screens.dart` (begun)

**Interfaces — Consumes:** Tasks 6, 9–11, 19, 20. The screen is Spec §8.1–8.2 laid out top to bottom; it holds a `PoolAim`, runs `poolPreview` on every aim change, and on release: `Isolate.run(() => poolSimulate(…))`, then in the same frame starts `controller.play` and `sendShot`.

- [ ] **Step 1: Write the failing tests** (the fake referee; `shell_screens.dart` pumps the screen inside the games shell as Chess's file of the same name began; the real router comes in Task 25):
  - `on my shot the band is awake and the status says so`; `on my partner's shot the band is asleep and says whose shot it is`.
  - `releasing the cue plays the shot and sends it once` — `sendShot` count 1, with the recording `poolSimulate` gives for that input.
  - `nothing waits for the network` — the fake's reply is held: the first ball frame moves within one pump of the release.
  - `the band stays quiet until the shot has stopped and the reply has come back with data` (both orders: reply first, replay first).
  - `after the reply the table is the server's` — the views equal the head's `balls`.
  - `a shot that keeps my turn wakes the band again; one that passes it does not`.
  - `with ball in hand the cue ball is placed before the cue will draw`; `on the break it stays behind the head string`.
  - `on the 8 the cue will not draw until a pocket is tapped, and the status says so`; `the called pocket is sent`.
  - `a first ball I may not hit shows the crossed ghost and its sentence before I shoot` (and the shot can still be taken).
  - `a failed send says so and offers Send again, which sends the same bytes; the balls are shown where they were before the shot`.
  - `a stale shot shows the game as it is and no failure`; `a game that ended meanwhile goes to the result`.
  - `the spin button shows the dot's place; the spin is sent`.
- [ ] **Step 2: Run, fail. Step 3: Implement. Step 4: Run, pass.** `flutter test test/features/games/pool/pool_play_test.dart` — Expected: `All tests passed!`

### Task 23: My partner's shots, replayed  *(∥ Task 24)*

**Files:**
- Modify: `lib/features/games/pool/presentation/screens/pool_play_screen.dart`
- Test: `test/features/games/pool/pool_replay_test.dart`

- [ ] **Step 1: Write the failing tests:** `three unseen shots play in order, each followed by its sentence, then it is my shot`; `the status counts them` ("Ama's second shot of three"); `Skip shows the table as it is now and marks all three seen`; `opening the game again plays none`; `a shot that arrives while I watch plays when the one before has ended` (the live event, `ControlledLive`); `a shot whose recording was trimmed shows its table after and its sentence, with no motion`; `a foul shows its sentence, what follows from it, and Why?`; `my own shots from another phone are replayed as mine` ("You pocketed…"); `a game already over when opened shows the result and replays nothing` (Review Focus 10); `the band is asleep while a replay runs`; `the seen number survives a new container`.
- [ ] **Step 2: Run, fail. Step 3: Implement** (as Chess's replay of the newest move in `chess_play_screen.dart`, a queue instead of one). **Step 4: Run, pass.** `flutter test test/features/games/pool/pool_replay_test.dart test/features/games/pool/pool_play_test.dart` — Expected: `All tests passed!`

### Task 24: The result, and Play again  *(∥ Task 23)*

**Files:**
- Create: `lib/features/games/pool/presentation/screens/pool_result_screen.dart`
- Test: `test/features/games/pool/pool_result_test.dart`

- [ ] **Step 1: Write the failing tests** (as `chess_result_test.dart`): one test per reason × won/lost with the exact `PoolStrings.resultSaid` sentence; `a draw by the shot limit has no winner`; `an abandoned game says why` (inactivity, ended by a partner, the couple paused); `the final table is shown, with no controls and excluded from taps`; `Play again creates one game and opens it; a second tap does nothing`; `the screen fits 320×568`.
- [ ] **Step 2: Run, fail. Step 3: Implement** on `GameCompleteScreen`. **Step 4: Run, pass.** `flutter test test/features/games/pool/pool_result_test.dart` — Expected: `All tests passed!`

### Task 25: The session route, the invitation, leaving and resigning

**Files:**
- Create: `lib/features/games/pool/presentation/screens/pool_game_screen.dart`, `pool_invitation_screen.dart`
- Modify: `lib/app/routing/app_router.dart` (one import; one `GoRoute` after the `chessGame` route: `path: '/games/pool/:relationshipId'`, `name: 'poolGame'`, building `PoolGameScreen(relationshipId:, sessionId: state.uri.queryParameters['session'])`); `test/architecture/games_untouched_test.dart` (the route and its source hash, added on purpose as that file's header says)
- Test: `test/features/games/pool/pool_router_test.dart`, `pool_invitation_test.dart`; Modify `test/features/games/platform/game_routes_test.dart`, `route_recorder_test.dart` if they list routes

- [ ] **Step 1: Write the failing tests** (as `chess_router_test.dart`, `chess_invitation_test.dart`): the router shows the invitation, the table or the result by status; it re-reads when it opens (lesson 3); a live event re-reads; a failed write does not invalidate the read (lesson 1); the invitation says who breaks and that there is no clock; Join, Not now, Cancel invitation; the gear offers End game before two shots and Resign after, each with its question; `RESIGN_INSTEAD` from a stale screen re-reads and offers Resign; a push tap on `poolGame` with `session` opens that game; `the route is under /games/ and so held at text scale 1.0` (`TextScalePolicy.capFor`).
- [ ] **Step 2: Run, fail. Step 3: Implement. Step 4: Run, pass.** `flutter test test/features/games/pool test/architecture/games_untouched_test.dart test/architecture/text_scale_routes_test.dart test/features/games/platform` — Expected: the pool tests pass; the architecture tests fail only where the Task 1 baseline failed. **Regression risk:** `app_router.dart` is shared by the whole app: one import and one route, nothing else on the diff.

---

# Phase 5 — Teaching and finish

### Task 26: Teaching: the rules sheet, Why?, the coach, the settings  *(∥ Task 27)*

**Files:**
- Create: `lib/features/games/pool/presentation/widgets/pool_rules_sheet.dart`
- Modify: `lib/features/games/pool/presentation/widgets/pool_settings.dart`, `lib/features/games/pool/presentation/screens/pool_play_screen.dart`
- Test: `test/features/games/pool/pool_teaching_test.dart`, `pool_rules_sheet_test.dart`

**Interfaces — Produces:** `Future<void> showPoolRules(BuildContext context, {String? openAt})` on `showGameInfoSheet` (Spec §8.5's eight entries; `openAt` a foul code or `'eight'` scrolls to and marks that entry); `PoolSettings` with two `GameSwitchCard`s (the aim line, step controls); `GameCoach(gameType: 'pool', steps: …)` around the play screen with `GameCoachReplay`, five steps (Spec §8.5), each with its target key.

- [ ] **Step 1: Write the failing tests:** `Why? after each foul opens the sheet at that foul's rule` (five codes); `the sheet has eight entries, fits 320×568 by scrolling, and its diagrams are excluded from semantics`; `the coach shows on a first game and not on the second, names whose shot it is, and can be replayed from settings`; `the coach never covers the band while the cue is drawn`; `with the aim line off there are no paths, the crossed ghost and its sentence stay`; `both switches are kept for the phone`; `the first time I am on the 8 the status explains calling a pocket`.
- [ ] **Step 2: Run, fail. Step 3: Implement. Step 4: Run, pass.** `flutter test test/features/games/pool/pool_teaching_test.dart test/features/games/pool/pool_rules_sheet_test.dart test/features/games/pool/pool_play_test.dart test/features/games/platform/game_settings_sheet_test.dart` — Expected: `All tests passed!`

### Task 27: Sounds and haptics  *(∥ Task 26)*

**Files:**
- Create: `tool/generate_pool_sounds.dart`; generated: `assets/sounds/game_pool_cue.wav`, `game_pool_click_soft.wav`, `game_pool_click_hard.wav`, `game_pool_rail.wav`, `game_pool_pocket.wav`; `lib/features/games/pool/presentation/widgets/pool_feel.dart`
- Modify: `lib/core/ui/feedback/sound_service.dart` (five `AppSound` values and their paths, where Chess's are); `lib/features/games/platform/feel/game_feedback.dart` (`GameEvent.cueStrike`, `ballClick`, `ballClickHard`, `railHit`, `pocketDrop`: the `sounds` map and the haptics switch); `assets/sounds/README.md` (five rows); `lib/features/games/pool/presentation/widgets/pool_table_view.dart` (the view makes its own `PoolFeel` from `gameFeedbackProvider`, calls `strike` when a `play` starts and `event` for each of `controller.events`; no screen is edited)
- Test: Create `test/features/games/pool/pool_feel_test.dart`; Modify `test/features/games/platform/game_feedback_test.dart`

**Interfaces — Produces:** `class PoolFeel { PoolFeel(GameFeedback feedback, {int Function()? nowMs}); void strike(double power); void event(PoolEvent e, {required bool cueFirstContact}); }` — Spec §9: `force ≥ 96` is the hard click; one of each clip per 45 ms; one haptic per 80 ms; rails make sound and no haptic. `SoundService`'s contract does not change (no volume, no new method): intensity is the choice of clip.

- [ ] **Step 1: Write the failing tests:** `every pool event has a clip` (the `sounds` map is still total); `a soft and a hard contact play different clips`; `sixty contacts in 200 ms play at most five clicks and buzz at most three times`; `a pocket is a medium haptic and its own clip`; `the strike is light under half power and medium above`; `with Sound off nothing plays and with Vibration off nothing buzzes` (`gamePrefsProvider`); `under Reduce Motion the strike and each pocketed ball still buzz once`; `a replayed shot sounds the same as the shot did` (the same events → the same calls); `the generator writes five 44.1 kHz mono files under 60 KB each, and writes the same bytes twice`.
- [ ] **Step 2: Run, fail. Step 3: Implement**; `dart run tool/generate_pool_sounds.dart`. **Step 4: Run, pass.** `flutter test test/features/games/pool/pool_feel_test.dart test/features/games/platform/game_feedback_test.dart test/core/ui/feedback` — Expected: `All tests passed!` **Regression risk:** `sound_service.dart` and `game_feedback.dart` serve every game and the chat: additions only.

### Task 28: The hub scene  *(∥ Task 29)*

**Files:**
- Modify: `lib/features/games/pool/presentation/widgets/pool_artwork.dart`
- Test: `test/features/games/pool/pool_artwork_test.dart`; the hub and landing goldens that now show the scene

- [ ] **Step 1: Write the failing tests** (as `chess_artwork_test.dart`): the scene fills any box from 120×160 to 400×520 with no overflow; it is decorative (no semantics); `animate: false` paints one still frame; white text over the scene's lower third is at least 4.5:1 through the hub's fade. **Step 2: Implement** the scene in the games' printed style (the artwork contract of `docs/superpowers/specs/2026-12-10-games-hub-art-design.md`): the rack seen from above on the cloth, the cue ball and a cue across one corner; when `animate`, the cue ball's highlight drifts on a slow loop. **Step 3: Run, pass**; `flutter test tool/game_art/render_test.dart` writes `build/game_art/pool.png`. Tell the owner where the picture is.

### Task 29: Step controls, the screen reader, Reduce Motion, small phones, pictures  *(∥ Task 28)*

**Files:**
- Create: `lib/features/games/pool/presentation/widgets/pool_step_controls.dart`; `test/features/games/pool/pool_a11y_test.dart`, `pool_fit_test.dart`, `pool_golden_test.dart`; complete `test/features/games/pool/support/shell_screens.dart` (every pool screen a player can reach, by name, through the real router)
- Modify: `lib/features/games/pool/presentation/screens/pool_play_screen.dart`, and whatever the tests find

**Interfaces — Produces:** `PoolStepControls` (Spec §10): Aim at… (a sheet of the balls I may hit, then the pockets, through `poolAimAt` / `poolBlocker`), nudges of 1° and 0.1°, five power buttons (power 150, 300, 475, 700, 1000), nine spin positions, Shoot, and for ball in hand the head spot, the centre, the foot spot and nudges of one ball's width. Shown in place of the band when `poolStepControlsProvider` is on or `MediaQuery.accessibleNavigation` is true.

- [ ] **Step 1: Write the failing tests:**
  - `pool_a11y_test.dart`: `the table is one node that says whose shot it is, my group in words, and the balls left`; `a whole shot can be taken with taps alone` (Aim at the 3, top-left pocket, Medium, Shoot → one `sendShot`); `a blocked line says which ball is in the way`; `the result of every shot is announced once` (mine and each replayed one); `a foul line is a live region`; `calling a pocket by button says the pocket's name`; `every tappable thing on every pool screen is at least 48×48 and has a label` (walks `shell_screens.dart`); `with a screen reader on the step controls are there without the switch`; `under Reduce Motion a shot shows its end at once, the pockets do not pulse, and there is no entrance`; `nothing on any pool screen is told by colour alone` (group marks and the called pocket have text or a shape).
  - `pool_fit_test.dart` (as `chess_fit_test.dart`): every screen in `shell_screens.dart` at 320×568 and 360×640, text scale 1.0 and 1.3, and at 820×1180: no overflow; the whole table and the whole band are on screen without scrolling at 1.0; the status sentence is never clipped.
  - `pool_golden_test.dart`: my shot, aiming with the loupe, ball in hand on the break, on the 8 with a called pocket, a foul line, the step controls, the result; each at phone and small sizes, also saved to `build/pool/`.
- [ ] **Step 2: Run, fail. Step 3: Implement and fix. Step 4: Run, pass.** `flutter test test/features/games/pool` — Expected: `All tests passed!` Open every picture in `build/pool/` and look at it.

### Task 30: The manual, the architecture note, the full suite, the owner's notes

**Files:**
- Create: `lib/app/documentations/user_manual/data/pool_docs.dart`, `lib/architecture/POOL.md`, `test/app/documentations/pool_docs_test.dart`
- Modify: `lib/app/documentations/user_manual/data/manual_documentation_registry.dart` (import; `PoolDocs()` after `ChessDocs()`; `'pool'` in the `games` related ids), `documentation_groups.dart` (`'pool': DocumentationGroup.together`), `games_docs.dart` (seven games; Pool's line), `plans_docs.dart` and `relationship_lifecycle_docs.dart` where they list games; `lib/features/relationships/presentation/widgets/pause_relationship_action.dart` and its test (the sentence that names the games a pause ends gains Pool); `lib/architecture/GAMES.md` (one row in "What actually shipped"); this plan (append "Phase notes"); the registry's guard tests

- [ ] **Step 1: Write the failing manual tests** (as `chess_docs_test.dart`): the topic exists, is in the Together group, is related to Games, says how to aim, pull and spin, lists every foul in the app's own sentences (compared with `PoolStrings`), and says a pause ends the game. **Step 2: Implement** the topic and `POOL.md` (as `CHESS.md`: as built, not as planned; the engine's frozen constants; how to regenerate the fixture; what approach C would need).
- [ ] **Step 3: The full suite.** `flutter test test/features/games test/core test/architecture test/app/documentations test/features/chat` and `flutter analyze` — Expected: by test name, no failure that the baseline before Task 1 did not have; no new analyzer issue in any file this plan created or touched. Then `flutter test test/features/games/pool/engine/` (the fixture still byte-equal), `deno test --allow-read` in `supabase/functions/pool-shot`, both migrations re-applied to `attune_spec3a`, both contracts `all held`, the race script `PASS` three times, and Chess's three contracts still holding.
- [ ] **Step 4: Write the phase notes** into this plan: what changed for a player; every file outside `lib/features/games/pool` and why; rulings made while building; open minors; Checklist v3.1 evidence for Tasks 14–18 (the table Chess's notes use); the measured numbers of Task 7 with the final constants; the verification of Step 3. Correct the Owner checklist below to what was built.
- [ ] **Step 5: Hand over** for the one whole-feature review (Opus), its fix wave and the verdict block.

---

## Owner checklist (superseded)

> **Superseded.** This is the list written before the build. Read "Owner checklist (corrected to what was built)" at the end of this plan instead; where the two differ, the corrected one is right (for example, there are eighteen film strips, not twelve, the push restates from Chess's four migrations, and Pool adds a dev dependency).

**Decisions to confirm (each has been built as recommended; each is small to reverse):**
1. Portrait table with a loupe on small phones, not a landscape screen (Spec §14.1).
2. The aim line shows the ghost ball, the object ball's start and the cue ball's path after contact, with a switch to hide it (Spec §14.2).
3. The name "Pool", tagline "8-ball, one shot at a time".
4. The rules' simplifications (Spec §6): call the pocket for the 8 only; ball in hand anywhere after every foul, the break included; the 8 on the break is put back; the invitee breaks; 14 days without a shot ends a game with no winner; 200 shots is a draw.

**Pictures to look at (no phone needed):** `build/pool/<scenario>.png` (twelve film strips, after Phase 1), `build/pool/balls.png` and the table goldens (Task 8), the screen pictures (Task 29), `build/game_art/pool.png` (the hub scene).

**Feel, in the lab, on your own phone and one mid-range Android** (`flutter run --profile -t lib/features/games/pool/lab/pool_lab_main.dart`):
1. A soft straight shot: the object ball rolls, it does not skate; it reaches about where you expect.
2. A firm centre hit on a close ball: the cue ball stops dead. With the dot high it follows; with the dot low it comes back.
3. A cut with a rolling cue ball: the cue ball leaves at a natural angle, not along a ruler line.
4. Side spin into a rail: it comes off wider with running side and shorter with reverse.
5. A bank off one rail and off two: the angle and the speed lost look right.
6. A ball hit firmly at a corner pocket's far jaw rattles and stays out; the same ball soft drops. Decide how forgiving the pockets should be (one slider).
7. A full break: the spread, how long it takes to settle (4 to 12 seconds), nothing passes through anything.
8. How far a medium shot runs: if shots feel long, raise `muRoll`.
9. The pull: the cue follows the finger, the ticks, the release; the aim does not jump when a finger lands; the ruler is fine enough for a long thin cut; the loupe helps on the small phone.
10. The frame read-out stays under 16 ms through a break on the mid-range phone.
11. **Determinism check** shows a tick on both phones.
12. **Copy values** and send the literal back; it becomes `PoolPhysics.v1`.

**Sounds, by ear** (`assets/sounds/game_pool_{cue,click_soft,click_hard,rail,pocket}.wav`): each on its own, then a break in the lab with sound on: a rattle, not a buzz; nothing that recalls another pool game.

**Deploy, in this order, before or with the app build (nothing here is run by the plan):**
1. Confirm the constants are final (the fixture test passes on the committed values).
2. `supabase db push`. It sends every pending migration in order, not only Pool's two: Chess's four and everything before them go first. Pool's `20270113100900` restates `game_invite_type_allowed`, `game_invite_create`, `game_invite_accept`, `abandon_session_game`, `increment_skip_count`, `game_queue_turn_push` and five row policies from the definitions Chess's migrations leave; if any of those is changed in an earlier pending migration before the push, re-derive Pool's restate from live and re-diff it.
3. `supabase functions deploy pool-shot`. No new secret, no npm dependency; `supabase/config.toml` sets `verify_jwt = true`. The migrations go first (the function calls `pool_lapse_session`).
4. No `pod install`, no new package, no new permission. Five new sound files ship in `assets/sounds/`.
5. On the hosted database after the push: `has_function_privilege('authenticated', …, 'EXECUTE')` is `false` for `pool_apply_shot`, `pool_shot_context` and `pool_lapse_session`; `select jobname from cron.job where jobname = 'expire-pool-sessions'` returns one row; `has_table_privilege('authenticated', 'public.pool_shots', 'SELECT')` is `false`.

**Two phones, one couple:**
1. Pool is in the Games hub (Arcade) and the chat's game list; inviting puts one card in the chat; the invitation says who breaks.
2. The first game shows the coach once; How to play replays it.
3. The break: the cue ball can be placed only behind the line; the shot plays at once on the shooter's phone with no wait.
4. The partner's phone, app closed: "Your move" arrives only when the turn passes, naming nothing; opening the game replays every shot of the turn in order, with sound, then says whose shot it is. Skip jumps to now. Opening again replays nothing.
5. Both phones show every ball in the same place after every shot (compare side by side after a break).
6. Each foul once: no ball touched, the wrong ball first, no cushion, the cue ball in a pocket, a soft break. Each says why in one sentence, gives the partner the cue ball in hand, and Why? opens the rule.
7. The first ball pocketed after the break gives solids or stripes; both phones say who has which, in words.
8. On the 8: the pockets ask to be called; the called pocket wins; another pocket loses; the 8 with the cue ball loses; the 8 too early loses; the 8 on the break is put back.
9. Aeroplane mode at the moment of release: the shot plays, then says it did not send; Send again sends the same shot when the connection is back; the balls do not get a second try.
10. The same account on two phones shooting at once: one shot stands, the other phone shows the game as it is.
11. Resign after two shots; End game before; Play again; a game left 14 days; pausing the couple mid-game.
12. The chat card follows whoever shot last and opens the result when the game is over. Past games lists finished games.
13. The smallest phone you have: the whole table and the cue strip are on screen; the loupe appears; a long cut can be aimed with the ruler.
14. Reduce Motion on: a shot shows its end at once. VoiceOver or TalkBack on: take a whole shot with Aim at…, a power button and Shoot; the result is read aloud.
15. Sound and Vibration switches silence the game; "Show the aim line" off hides the lines.
16. Help: the manual has a Pool topic and the Games topic says seven games.

**Known limits, by design:** a tampered app can send a false but plausible shot; no practice mode, no take-back, no clock, no Remind button, no Pool in the data export; a past game older than 7 days shows its result and last table but not its shots; a shot interrupted by the app being closed before it was sent is lost and can be taken again; a lapsed game reads as active until a write, the lobby read or the hourly sweep ends it.

---

## Phase notes (written at Task 30, 2026-12-16, from what was built)

The architecture note is `lib/architecture/POOL.md`. The ledger, with every ruling as it was made and its cost if wrong, is `.superpowers/sdd/2026-12-16-eight-ball/progress.md`.

### What changed for a player

- Pool is the seventh game in the Games hub, in the chat's game list and in the hub's Arcade row, with its brass colour, a drawn hub scene (a table seen from above) and five sounds (the cue's knock, a soft and a hard click, a rail thud and the pocket).
- One partner invites; the invitation says who breaks (the partner who accepts, every game) and that there is no clock. The partner joins or taps Not now; the inviter can cancel. An invitation lapses after 48 hours.
- The play screen is a portrait table with the status row above it and the control band under it. Drag anywhere on the table to aim, and use the ruler for fine aim; pull the cue to the right and let go to shoot, or slide it back to cancel; the cue ball button sets spin. The aim line shows the ghost ball, where the first ball goes and where the cue ball goes after it; a ball that may not be hit first is crossed out in red with an X, and the line under the table says why in the same words as the foul. A loupe shows the ghost ball close up on small phones.
- With the cue ball in hand, the ball starts where it may go down and can be dragged anywhere legal (behind the line on the break); the cue can be drawn at once.
- The shot plays on the shooter's phone at once and is sent while the balls roll. When the shot has stopped and the referee's answer has been read, the line under the table says what happened, then what follows (the groups, ball in hand, a run, the 8 put back, who is on the 8), and the controls wake.
- Fouls (no ball touched, the wrong ball first in three readings, no cushion after the first touch, the cue ball in a pocket, a soft break) each say why in one sentence and give the partner the cue ball in hand; Why? opens the rules sheet at that rule.
- On the 8, the pockets pulse and ask to be called; the first time on the 8 the line explains it once (per phone).
- My partner's shots replay in order when I open the game, each followed by its sentence, with a 600 ms pause between shots (none under Reduce Motion); the status row counts them ("This is Ama's second shot of three."); Skip jumps to now; opening again replays nothing.
- A shot that did not send plays to its end, then the balls go back and Send again sends the same bytes. A shot the referee could not check does not count and can be taken again.
- Endings: the 8 in the called pocket wins; the 8 too early, in another pocket or on a foul loses; 200 shots is a draw; Resign from the second shot (End game before it); 14 days with no shot ends it with no winner; pausing or ending the shared space ends it. The result says who won and how, shows the table as it was left, and offers Play again. Past games on Pool's page lists finished games.
- The game's settings hold "Show the aim line" (on) and "Step controls" (off), both per phone; How to play replays the coach, which a first game shows once.
- Notifications are the neutral ones only: "Your move" when the turn passes (one for a run of shots), "Game finished", and the usual invite and joined pushes.
- The manual has a Pool topic, the Games topic says seven games, the plans topic says Pool is free, and the pause topic and the pause dialog say a pause ends Pool.

### Files outside `lib/features/games/pool`, and why

Server and tooling (all new unless marked):
- `supabase/migrations/20270113100900_pool_schema_and_sessions.sql`, `…100910_pool_shots_referee.sql`: the referee.
- `supabase/functions/pool-shot/**`: the edge function, its tests and `fixtures/shots.json` (written by the engine).
- `supabase/config.toml` (modified): `[functions.pool-shot] verify_jwt = true`.
- `supabase/tests/pool_sessions_contracts.sql`, `pool_shots_contracts.sql`, `pool_shot_concurrent_test.sh`.
- `tool/generate_pool_sounds.dart`, `assets/sounds/game_pool_{cue,click_soft,click_hard,rail,pocket}.wav`, `assets/sounds/README.md` (modified: a Pool section).
- `tool/game_art/render_test.dart` (modified): `'pool': poolGame`, so the scene renders with the others.
- `pubspec.yaml` (modified): `fake_async: ^1.3.2` in dev_dependencies (the version the lock already resolved; `pubspec.lock` changes one line, transitive to direct dev).

Shared app files (each the smallest change):
- `lib/features/games/platform/game_theme.dart`: `GameColors.pool`, last in `GameColors.all` (Tasks 8 and 21).
- `lib/features/games/platform/games_catalogue.dart`, `game_destinations.dart`, `game_push.dart`, `lib/features/games/invites/state/game_invite_provider.dart`, `lib/features/games/presentation/widgets/game_icon.dart`, `game_palette.dart`, `lib/features/games/presentation/providers/games_hub_providers.dart`: pool in every list a game is in (Task 21).
- `lib/features/games/presentation/widgets/game_message_bubble.dart`: pool cards open when over; a completed pool game with no winner says Draw (`PoolStrings.cardDraw`).
- `lib/features/games/platform/game_play_stats.dart`: one comment (the trigger sets `started_at` for pool).
- `lib/features/games/platform/feel/game_feedback.dart`: five `GameEvent`s with sounds and haptics, and two additions, `play(event)` (sound only) and `buzz({medium})` (haptic only), because Pool spaces its clips and haptics apart (Task 27). `lib/core/ui/feedback/sound_service.dart`: five `AppSound` values and paths.
- `lib/app/routing/app_router.dart`: one import and one route, `/games/pool/:relationshipId` (`poolGame`), after `chessGame`.
- `test/architecture/games_untouched_test.dart`: the pool route's name, path and source hash.
- List tests updated in Task 21 (catalogue, destinations, push, push tap, card label, card opens, game icon, invite composer, theme), `game_routes_test.dart` (the pool route keeps text at 1.0) and `game_feedback_test.dart` (the five events, play and buzz).
- The manual (Task 30): `pool_docs.dart` (new), `manual_documentation_registry.dart`, `documentation_groups.dart`, `games_docs.dart` (seven games, Pool's line, its way out, Past games, the Coming soon answer), `plans_docs.dart` (Pool is free), `relationship_lifecycle_docs.dart` (a pause ends Pool). Tests: `pool_docs_test.dart` (new), `documentation_registry_related_modules_test.dart`.
- `lib/features/relationships/presentation/widgets/pause_relationship_action.dart` and `test/features/relationships/relationship_lifecycle_card_test.dart`: the pause dialog says "Paint Ball, Word Hunt, Snakes and Ladders, Chess and Pool end; other games wait."
- `lib/architecture/GAMES.md`: the Pool row; "eleven" shipped games is now twelve. `lib/architecture/POOL.md` (new).

### Rulings made while building

Every ruling is in `progress.md` with its cost if wrong. The ones that change behaviour, a contract or the spec:
- **Grouped near-simultaneous contacts** (Task 7, a deviation from Spec §3.7): balls within `poolGroupGap` = 1.5e-5 m of a colliding pair take the impact together. The break went from 5 to 14 of 15 balls moving. Every other scenario is byte-identical. The band is narrow and tied to the rack's pitch.
- Keyframes are the balls' true places at whole milliseconds and an event's time is the whole ms at or after the contact; reduction error is measured in time, not distance (Tasks 5 and 6).
- After Han's cushion impulse, a normal speed still into the cushion is set to 0 (Task 4, found by the energy test).
- Eighteen golden scenarios, not twelve (one per shot); seven run on `PoolTable.open` and are left out of the fixture, so the fixture holds 11 recordings (Task 7).
- Rail numbers 0 bottom, 1 right, 2 top, 3 left; jaws, mouth and throat points are all wire `b = 4` (Task 4); the server's `table.ts` uses the same order.
- The ghost ball aims at a pocket's capture point; the aim's ruler turns clockwise when dragged right; power is `round(power × 1000)` clamped 1–1000 (Tasks 9 and 11).
- The middle pockets fit after `PoolViewport.railMetres` 0.09 → 0.118 (Task 8 follow-up).
- Server: idempotency answers `existing: true` for the same bytes at the same number by the same player even when the head has moved on (unlike Chess); the writer enforces the shot limit itself; `place` must be sent exactly when the table has ball in hand; a `call` when not on the 8 is stored as null; body validation runs before the token (Tasks 16 and 18).
- `pool_resign` is allowed to either member whatever the turn, and checks the lapse before the shot count (Task 17).
- The recording trim drops `rec` for games completed or abandoned more than 7 days ago (Task 14).
- App: the gateway keeps Chess's method names; `sendShot` resends the same body once on a timeout, a transport failure or `INTERNAL_ERROR`; a judged shot is never folded into the read (the screen re-reads); `BAD_RECORDING` and `INVALID_INPUT` are `PoolRefused`, not kept for Send again, and the shot may be retaken at the same number (controller ruling); one turn sentence everywhere ("It's Ama's shot." / "It's your shot.") (Tasks 19 and 20).
- The cue may be drawn at once with ball in hand; a failed send plays to its end, then restores the table; a new shot keeps the aim's direction and resets power, spin, place and call (Task 22).
- Replays start after the first frame (a view must be mounted before play), with a 600 ms gap between shots (controller ruling) and the status counting the next shot during the gap (Task 23).
- A partner ending the game and the couple pausing both read the result's plain "ended" line (the server writes `user_initiated` for both; accepted, no server change) (Task 24).
- The router sends an ended game with shots to the result, and keeps `endedUnplayed` and `notFound` as status screens; End game or Resign refused as news ends nothing and says no failure (Task 25).
- Why? opens the rules sheet at the foul's rule, and the play screen wires its own gear (How to play replays the coach) (Task 26).
- Sounds are spaced by the shot's own time, so a replay sounds as the shot did (Task 27).
- Manual order 22 (the next unused after Chess's 20 and the 21 already taken); the Games topic's bullet for Pool keeps the list's existing "**Name:** line" form (Task 30).

### Open minors

1. Task 11's four control widgets were written before their tests (a TDD deviation logged in the ledger); a reviewer may want to read `pool_controls_test.dart` for strength.
2. The rules sheet's title, "The rules of pool", is a local constant (`PoolRulesSheet.title`), not in `PoolStrings` (Task 26 ruling: the final pass moves it).
3. The break's recording is 3,963 B centred and up to 4,041 B over 20 property breaks, against the spec's "< 4 KB" band for a break: a thin margin (the wire limit is 16 KB, so nothing is refused).
4. The jaw-rattle scenario holds in a narrow window (soft 200–320, firm 400–800, offset ±25 u flips it); retuning `jawScale` or the pockets in the lab can flip it.
5. The hub and landing goldens that would show Pool's scene and tile were not regenerated (they fail on the owner's in-flight shell edits); `build/game_art/pool.png` is the picture to judge.
6. `game_icon_test`'s `shippedGames` gained `'pool'` but never had `'chess'` (left as the owner's list).
7. The pocket targets' spoken labels and the step controls are Task 29's (in flight beside this task); the manual already describes Step controls from `PoolStrings`.
8. Not run: `supabase functions serve` (the edge function was tested by its handler tests and a rolled-back scripted game against `attune_spec3a`). The lab's Determinism check has not yet been run on a phone.

### Checklist v3.1 evidence, Tasks 14–18

| | Task 14 (schema, sessions) | Task 15 (decode, sanity) | Task 16 (shot writer) | Task 17 (resign, lapse) | Task 18 (edge function) |
|---|---|---|---|---|---|
| Idempotency | Create keyed (key table + advisory locks; same key → same session, `existing`); accept and end answer `existing`; end checks the expected status (`STATE_CHANGED`). Migration re-runnable, re-applied twice. | Pure; decode then re-encode gives the same base64 for all 11 fixture shots. | The same `rec_sha256` at `expected + 1` by the actor → `existing: true` with the stored verdict, even after the end (BLOCK `resend_is_existing`, race B). Different bytes at a taken number → `STALE_SHOT`. | Resign twice → `GAME_OVER` the second time, nothing written; lapse answers `{ok, lapsed}` and abandons only once. | No state; a resend is answered by the context's `existing`; the app resends only the same bytes at the same number. |
| Timeouts | 48 h invitation, 14 days in play (`pool_inactivity()`); lazy sweeps + hourly cron `expire-pool-sessions`; `lock_timeout 3s`. | Duration ≤ 30,000 ms; sizes bounded (§4.3). | 14-day lapse abandoned by the writer first; `lock_timeout 3s`; push functions inside an exception block. | `lock_timeout 3s` on resign and the lapse; the lapse is checked before the shot count. | Body read capped at 32 KB with a byte-limited reader; each RPC aborted after 5 s; `pool_lapse_session` ends a lapsed game at once. |
| Authorisation | Every member RPC checks the caller and membership; state needs an open chapter (BLOCK `closed_chapter`); members cannot write pool rows (BLOCK `member_cannot_write`, incl. `abandon_session_game`, `increment_skip_count`, `game_invite_accept`). | n/a (pure). | Context, writer and lapse executable by service_role only (BLOCK `grants`); `pool_shots` unreadable by clients. | `pool_resign` needs a signed-in member of an active couple (BLOCK `a_stranger_cannot_resign`). | `verify_jwt = true` + `requireUser`; the actor is the token's user; body ids ignored. |
| Concurrency | Accept and end lock the row first; create's advisory locks; one open game per couple and type. | n/a. | Row `FOR UPDATE` first, every check repeated under it; race A: two different shots → one row, the other `STALE_SHOT`; with `FOR UPDATE` removed in a scratch copy, case A fails (the mutation bites). | Race C: a resign holding the row makes a concurrent shot wait, then `GAME_OVER` with no row. | Read, then a writer that re-checks under the lock. |
| Input limits | Key 1–200; expected status enum; CHECKs on phase, reason, shot number and the result shape. | Format, engine, trailing bytes, ≤ 16 tracks, one track per ball, kinds 1–3, rail ≤ 4, ≤ 600 events, ≤ 2,400 keyframes, speeds ≤ 10 m/s, first keyframe at the ball's place ± 2 u, the cue's first run within 4° of `aim`, balls left inside the cushions and apart. | Verdict exactly Spec §5's eight keys and enums; phase enum; balls ≤ 16 distinct integer triples inside the noses; `rec` ≤ 22,000 chars; `input` ≤ 2,000 bytes; the shot limit. | Null session → `INVALID_INPUT`. | uuid; `shot_no` 0–10000; `input` exactly five keys, integers only, `place` within i16; `place` exactly with ball in hand (behind the line on the break); `call` exactly on the 8. |
| Error leaks | `pool_error` fixed sentences, no id, table or SQL. | Codes only (`BAD_RECORDING`, with a reason word for the tests). | Codes only; the push warning carries the SQLSTATE only. | Codes only. | Fixed codes; `INTERNAL_ERROR` on any throw; each RPC failure renamed (`pool_shot_context_failed`, `pool_apply_shot_failed`, `pool_lapse_session_failed`), never the database's message. |
| Logs without content | Nothing logged. | Nothing logged. | Only the SQLSTATE warning; pushes neutral, proven to carry no name, ball or result. | Nothing logged; one neutral 'ended' push for the partner. | One line, `pool_shot_failed <name>` / `pool_lapse_failed <name>`; tested to carry no body, id or position. |

Client side (Tasks 19–25): the app's own sentences only (`PoolStrings.serverRefusal`), debugPrints with an error's type or code only, one write gate per control, a 30 s gateway timeout and at most one resend of the same bytes.

### Task 7's measured numbers, with the final constants

`PoolPhysics.v1` as frozen (`muSlide` 0.20, `muRoll` 0.012, `spinDecel` 10.9, `eBall` 0.94, `muBall` 0.06, `eCushion` 0.85, `eCushionPerSpeed` 0.03 / floor 0.55, `muCushion` 0.20, `jawScale` 0.75, `squirt` 0.04, `vMin` 0.25, `vMax` 8.0) on `PoolTable.sevenFoot`, with `poolGroupGap` 1.5e-5 m. Film strips in `build/pool/<name>.png` (18).

| Scenario | Band (Spec §12) | Measured |
|---|---|---|
| slide_to_roll | rolls 0.29 ± 0.01 s at 1.43 ± 0.01 m/s | 0.292 s at 1.427 m/s |
| straight_in soft / medium / full | pocketed | pocketed in 5 / 5 / 5 |
| stop_shot | ends ≤ 5 cm from contact | 2.0 cm |
| follow | ≥ 30 cm past | 140 cm |
| draw | ≥ 10 cm behind | 34.5 cm |
| half_ball_roll | cue 30–38°, object 26–30° | cue 34.0°, object 28.3° |
| half_ball_stun | cue 52–62° | 56.3° |
| rail_square | 0.55–0.72 of speed | 0.676 (at 1.40 m/s) |
| bank_45 none / running / reverse | 38–46°; ≥ +8°; ≥ −12° | 41.2° / 61.4° / 2.6° |
| side_pocket_thin | not pocketed | not pocketed |
| jaw_rattle firm / soft | out / drops | out after 2 jaw hits / drops after 1 |
| squirt | 0.5–2° left | 1.15° left |
| break (centred) | ≥ 4 to a cushion, 4–12 s, < 4 KB | 14 of 15 moved > 10 cm, 9 to a cushion, 0 pocketed, 6.23 s, 62 events, 589 keyframes, 3,963 B |

Off-centre breaks: (−3000, −9906) 13 moved, (2500, −12000) 14, (6000, −15000) 13. Unit numbers: rail square 0.689 / 0.638 / 0.563 at 1 / 3 / 6 m/s; bank 45° at 2 m/s ±60 rad/s 41.5° / 53.5° / 22.6° (the spec prototype's numbers exactly). Properties over 200 random shots: longest 11.3 s, most events 46, largest recording 2,628 B. 20 property breaks: largest 4,041 B, mean 12.5 ms (JIT, desktop).

### Verification at Task 30

Not done in this step: the full suite, the analyzer and server re-runs (Step 3) and their baselines are the coordinator's, after Task 29 and the final review. The documentation part was verified with targeted runs only: `flutter test test/app/documentations` (all pass, including the new `pool_docs_test.dart`, seen failing first) and `flutter test test/features/relationships/relationship_lifecycle_card_test.dart` (the pause sentence, seen failing first, then passing).

## Owner checklist (corrected to what was built)

**Decisions to confirm (each is one constant or one branch to change):**
1. Portrait table with a loupe on small phones, not a landscape screen (Spec §14.1).
2. The aim line shows the ghost ball, the object ball's path and the cue ball's path after contact, with "Show the aim line" to hide it (Spec §14.2).
3. The name "Pool", tagline "8-ball, one shot at a time"; glyph `Icons.circle_outlined` (Material has no billiards glyph) and the brass colour.
4. The rules' simplifications (Spec §6): call the pocket for the 8 only; ball in hand anywhere after every foul, the break included; the 8 on the break is put back; the invitee breaks, every game; 14 days without a shot ends a game with no winner (`pool_inactivity()`); 200 shots is a draw (`pool_shot_limit()`).
5. A shot the referee could not check (`BAD_RECORDING`, `INVALID_INPUT`) does not count and may be taken again at the same number (built as the controller ruled).
6. Grouped contacts on the break (a deviation from Spec §3.7, the only way the rack spread): confirm the feel on a phone.
7. A partner ending the game and the couple pausing read the same plain "ended" line (no `couple_paused` reason on the server).

**Pictures to look at (no phone needed):** `build/pool/<scenario>.png` (eighteen film strips), `build/pool/balls.png` and the table and controls goldens under `test/features/games/pool/goldens/`, the lab pictures (`lab_break_*.png`, `lab_aim.png` there), the rules sheet (each rule's row of balls), the screen pictures from Task 29, and `build/game_art/pool.png` and `pool_moving.png` (the hub scene).

**Feel, in the lab, on your own phone and one mid-range Android** (`flutter run --profile -t lib/features/games/pool/lab/pool_lab_main.dart`):
1. A soft straight shot: the object ball rolls, it does not skate; it reaches about where you expect.
2. A firm centre hit on a close ball: the cue ball stops dead. With the dot high it follows; with the dot low it comes back.
3. A cut with a rolling cue ball: the cue ball leaves at a natural angle.
4. Side spin into a rail: it comes off wider with running side and shorter with reverse.
5. A bank off one rail and off two: the angle and the speed lost look right.
6. A ball hit firmly at a corner pocket's far jaw rattles and stays out; the same ball soft drops. Decide how forgiving the pockets should be (`jawScale`).
7. A full break: 14 or so of 15 balls spread, it settles in about 6 seconds, nothing passes through anything.
8. How far a medium shot runs: if shots feel long, raise `muRoll`.
9. The pull: the cue follows the finger, the release; the aim does not jump when a finger lands; the ruler is fine enough for a long thin cut; the loupe helps on the small phone.
10. The frame read-out stays under 16 ms through a break on the mid-range phone.
11. **Determinism check** shows a tick on both phones.
12. If any constant changes, **Copy values**, send the literal back, and the fixture is regenerated (`POOL.md` §9) before the deploy.

**Sounds, by ear** (`assets/sounds/game_pool_{cue,click_soft,click_hard,rail,pocket}.wav`, sine-wave placeholders like every game's): each on its own, then a break in the lab with sound on: a rattle, not a buzz.

**Deploy, in this order, before or with the app build (nothing here is run by the plan):**
1. Confirm the constants are final: `flutter test test/features/games/pool/engine/` passes (the fixture byte-equal) and `deno test --allow-read` in `supabase/functions/pool-shot` passes.
2. `supabase db push`. **It sends every pending migration in order, not only Pool's two**: everything undeployed before `20270113100900` goes first, including Chess's four (`20270113100800`–`100830`), the owner's Truth or Dare, This or That and 36 Questions migrations, and `20270113100840_share_a_win_chat_bubble.sql`. Pool's two files are `20270113100900_pool_schema_and_sessions.sql` and `20270113100910_pool_shots_referee.sql`. They add the seven `pool_*` columns and their CHECKs, the table `pool_shots`, the functions `pool_create_session`, `pool_accept_session`, `pool_end_session`, `get_pool_state`, `get_active_pool_session`, `pool_resign`, `pool_error` (members), `pool_shot_context`, `pool_apply_shot`, `pool_lapse_session`, `expire_pool_sessions` (service role), the internal helpers and two triggers (`pool_session_starts`, `move_game_card_for_pool`), and the hourly job `expire-pool-sessions` (`37 * * * *`). **Pinned to live definitions:** `20270113100900` restates `game_invite_type_allowed`, `game_invite_create`, `game_invite_accept`, `abandon_session_game`, `increment_skip_count`, `game_queue_turn_push` and five row policies from the definitions Chess's four migrations and the Truth or Dare and This or That migrations leave (read from `attune_spec3a`, 2026-12-16). If any of those is changed in an earlier pending migration before the push, re-derive Pool's restate and re-diff it, or the later Pool restate silently undoes the change.
3. `supabase functions deploy pool-shot`. No new secret (it uses the project's own `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY`), no npm dependency; `supabase/config.toml` sets `verify_jwt = true`. The migrations go first (the function calls `pool_shot_context`, `pool_apply_shot` and `pool_lapse_session`).
4. No `pod install`, no new runtime package, no new permission. Five new sound files ship in `assets/sounds/`, which is already listed in `pubspec.yaml`. `fake_async` is a dev dependency only (tests); run `flutter pub get` once.
5. On the hosted database after the push:
   - `select has_function_privilege('authenticated', 'public.pool_apply_shot(uuid, uuid, integer, jsonb, text, text, jsonb, text, boolean, jsonb)', 'EXECUTE')`, the same for `public.pool_shot_context(uuid, uuid, integer, text)` and `public.pool_lapse_session(uuid)`: all `false`.
   - `select jobname from cron.job where jobname = 'expire-pool-sessions'`: one row.
   - `select has_table_privilege('authenticated', 'public.pool_shots', 'SELECT')`: `false`.

**Two phones, one couple:**
1. Pool is in the Games hub (Arcade) and the chat's game list; inviting puts one card in the chat; the invitation says who breaks and that there is no clock. Cancel invitation and Not now each end it.
2. The first game shows the coach once; How to play in the gear replays it.
3. The break: the cue ball starts behind the line and can be dragged only behind it; the shot plays at once on the shooter's phone with no wait.
4. The partner's phone, app closed: "Your move" arrives only when the turn passes, naming nothing; opening the game replays every shot of the turn in order, with sound and a short pause between shots, then says whose shot it is. Skip jumps to now. Opening again replays nothing.
5. Both phones show every ball in the same place after every shot (compare side by side after a break).
6. Each foul once: no ball touched, the wrong ball first, no cushion, the cue ball in a pocket, a soft break. Each says why in one sentence, gives the partner the cue ball in hand, and Why? opens the rules at that rule.
7. The first ball pocketed after the break on a clean shot gives solids or stripes; both phones say who has which, in words.
8. On the 8: the pockets pulse and ask to be called, and the first time the line explains it; the called pocket wins; another pocket loses; the 8 with the cue ball loses; the 8 too early loses; the 8 on the break is put back.
9. Aeroplane mode at the moment of release: the shot plays, the balls go back, and the screen says it did not send; Send again sends the same shot when the connection is back; the balls do not get a second try.
10. The same account on two phones shooting at once: one shot stands, the other phone shows the game as it is.
11. End game before two shots; Resign after; Play again (the partner breaks); a game left 14 days says "Nobody shot for 14 days, so this game ended after N shots, with no winner."; pausing the couple mid-game ends it (the card says Ended).
12. The chat card follows whoever shot last and opens the result when the game is over; a draw says Draw. Past games lists finished games with how each ended; tapping one opens its result.
13. The smallest phone you have (or 320×568 in the simulator): the whole table and the cue strip are on screen; the loupe appears; a long cut can be aimed with the ruler.
14. Reduce Motion on: a shot shows its end at once and replays have no pause. VoiceOver or TalkBack on, with Step controls: take a whole shot with Aim at…, a power button and Shoot; the result is read aloud.
15. Sound and Vibration switches silence the game; "Show the aim line" off hides the lines.
16. Help: the manual has a Pool topic, the Games topic says seven games, and the pause dialog names Pool.

**Known limits, by design:** a tampered app can send a false but plausible shot; no practice mode, no take-back, no clock, no Remind button, no Pool in the data export; a past game older than 7 days shows its result and last table but not its shots; a shot interrupted by the app being closed before it was sent is lost and can be taken again; a lapsed game reads as active until a write, the lobby read, a shot sent to it or the hourly sweep ends it.
