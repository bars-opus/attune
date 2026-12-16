# ATTUNE — POOL (as built)

**Status:** Built 2026-12-16 on `main`, uncommitted, not deployed. This
document describes what was built, not what was planned; where the plan and
this differ, this is right.

**Reads with:** `docs/superpowers/specs/2026-12-16-eight-ball-design.md` (the
spec), `docs/superpowers/plans/2026-12-16-eight-ball.md` (the plan, its Phase
notes and the Owner checklist), `CHESS.md` (the template Pool follows for the
session, the referee's shape and the app's write rules), `GAMES.md` §5
(session contracts), `CONTEXT.md`.

**Where it lives:**

| Part | Files |
|---|---|
| Dart engine (pure, no Flutter widgets, no `dart:io`) | `lib/features/games/pool/engine/` (`pool_types`, `pool_table`, `pool_motion`, `pool_collisions`, `pool_cushions`, `pool_engine`, `pool_recording`, `pool_scenarios`) |
| The lab (a tool, not shipped to players) | `lib/features/games/pool/lab/` (`pool_lab_main.dart`, `pool_lab_screen.dart`, `pool_lab_expected.dart`) |
| App | `lib/features/games/pool/` (`pool_game.dart`, `models/`, `services/`, `domain/`, `presentation/`) |
| Schema and SQL referee | `supabase/migrations/20270113100900_pool_schema_and_sessions.sql`, `…100910_pool_shots_referee.sql` |
| Edge function | `supabase/functions/pool-shot/` (`index.ts`, `handler.ts`, `rules.ts`, `sanity.ts`, `recording.ts`, `table.ts`, tests, `fixtures/shots.json`) |
| SQL tests | `supabase/tests/pool_sessions_contracts.sql`, `pool_shots_contracts.sql`, `pool_shot_concurrent_test.sh` |
| Dart tests | `test/features/games/pool/` (engine under `engine/`, goldens under `goldens/`, shell helpers under `support/`) |
| Sounds | `assets/sounds/game_pool_{cue,click_soft,click_hard,rail,pocket}.wav`, made by `tool/generate_pool_sounds.dart` |
| Manual | `lib/app/documentations/user_manual/data/pool_docs.dart` |

---

## 1. Why this game exists

Pool is the seventh launch game and the third Arcade game with a real table
after Snakes and Ladders and Chess. It asks nothing of the couple to
disclose. It is a whole game of 8-ball, one shot at a time over hours or
days, with real physics (slide, roll, spin, cushions and jaws), and it
teaches a beginner as they play: the aim line shows where the balls will go,
a ball that may not be hit first is crossed out before the shot, and a foul
says why in one sentence with a Why? that opens the rule.

## 2. The decisions, as built

1. **Approach A** (Spec §1). The shooter's phone simulates the whole shot at
   once on an isolate (`poolSimulateOnIsolate`, `Isolate.run`), plays it, and
   sends the integer input plus a binary recording in the same moment. The
   partner's phone replays the recording; it never re-simulates. The server
   decodes the recording, checks it is physically sane (`sanity.ts`) and
   referees the rules from its events (`rules.ts`); it never simulates.
   Accepted weakness: a tampered app can send a false but plausible shot.
2. **Determinism is kept anyway** (Spec §3.8), so approach C stays possible
   (§10): integers in, `+ − × ÷`, `sqrt` and comparisons only (the purity
   test pins the engine's imports and words), balls in id order, ties to the
   lower pair.
3. **Grouped contacts on the break** (Task 7 ruling, a deviation from Spec
   §3.7's "resolve that one contact"). When a ball-on-ball contact is
   resolved, every ball within `poolGroupGap` = 1.5e-5 m of the pair,
   transitively, takes the impact together (`poolBallGroupCollide`: projected
   Gauss–Seidel on the normal impulses, pairs in id order, to 1e-13 m/s or
   2,000 passes, then each pair's friction from the same state). Without it
   the rack passed the momentum down straight chains like a Newton's cradle
   and only 5 of 15 balls moved. A lone pair still goes through
   `poolBallCollide`, so every non-break scenario is byte-identical. The gap
   is tuned to the rack's pitch; changing the rack means re-measuring it.
4. **The rules' simplifications** (Spec §6). Call the pocket for the 8 only;
   ball in hand anywhere after every foul, the break included; the break is
   taken with ball in hand behind the head string; the 8 on the break is put
   back on the foot spot; the invitee breaks, every game (decided in
   `pool_create_session`); 14 days with no shot ends a game with no winner;
   200 shots is a draw (`shot_limit`).
5. **Fouls** (`rules.ts`, in this order): `no_contact`, `wrong_ball_first`,
   `no_rail`, `scratch`, `soft_break`. Their sentences are
   `PoolStrings.foulSaid`; `wrong_ball_first` reads in three ways (open
   table and the 8, not your group, on the 8), the same words as the crossed
   ghost ball before the shot (`PoolRefusal`). When the cue ball's first
   contacts fall in the same ms on more than one ball, the hit is legal if
   any of them is a legal first ball (the shooter gets the benefit), and
   that ball is `first_contact`.
6. **Leaving.** The inviter cancels, the invitee answers Not now. With
   `pool_shot_no < 2`, End game ends the game with no result; from the
   second shot it answers `RESIGN_INSTEAD` and the only way out is
   `pool_resign` (the partner wins, `resignation`). The gear's settings show
   End game or Resign accordingly.
7. **Lapse.** An invitation lapses after 48 hours (`invite_expired`). An
   active game with no shot for `pool_inactivity()` = 14 days is abandoned
   (`inactivity`), no winner. Swept lazily (create, the active read, every
   write), hourly by cron (`expire-pool-sessions`, `37 * * * *`), and at once
   by the edge function through `pool_lapse_session`. Reads never write.
8. **A shot that does not send** is kept in `poolPendingShotProvider`, and on
   the phone (`games.pool.pending.<session>`: the account, the shot number,
   the input and the recording's bytes), written before the first send so it
   outlives the app being closed. Send again sends the very same bytes at the
   same number (answered `existing: true` or `STALE_SHOT`). Opened again with
   a kept shot at the head's number on the shooter's turn, the game shows
   Send again over the table as it stood, with the band asleep; a kept shot
   the game has moved past is dropped (`poolDropStalePending`). It is
   cleared once the shot is judged, is news, the game expired or the referee
   refused it. A shot the referee refuses as `BAD_RECORDING` or
   `INVALID_INPUT` is not kept: the table goes back, and the player may take
   the shot again at the same number (owner ruling 2026-12-16).
9. **Replays.** Opening the game reads the shots above the number this phone
   last showed (`games.pool.seen.<session>`, never lowered) and plays them in
   order, each followed by its sentence, with `poolReplayGap` = 600 ms
   between shots (none under Reduce Motion). Skip jumps to the table as it is
   now. A judged shot of my own marks itself seen.
10. **The table is portrait** with a loupe on small phones. The aim line (the
    ghost ball, the object ball's path, the cue ball's path after contact)
    has a switch, "Show the aim line" (`games.pool.aim_line`, on, per phone).
    "Step controls" (off, per phone) puts buttons in place of dragging.
11. **Look.** `GameColors.pool` (brass), glyph `Icons.circle_outlined`, the
    hub scene a table seen from above (`pool_artwork.dart`). Balls are drawn
    in code (`pool_ball_painter.dart`), with the number spot and the stripe
    band rolling with the ball.
12. **Feel.** Five sounds (cue knock, soft and hard click, rail thud,
    pocket) through `GameFeedback.play`, spaced 45 ms apart by the shot's own
    time; haptics through `GameFeedback.buzz`, 80 ms apart (strike by power,
    clicks light, pocket medium, rail none).
13. **Data model:** the head of the game on `game_sessions` (`pool_*`), the
    shot list in `pool_shots`, which no client role can read or write.
14. **Not built:** a practice mode, take-back, a clock, a Remind button,
    Pool in the data export, a re-simulating server.

## 3. Data model

### 3.1 `game_sessions` columns (NULL / default for every other game)

| Column | Meaning |
|---|---|
| `pool_breaker_user_id uuid` | Who breaks (the invitee). FK `auth.users` ON DELETE SET NULL. |
| `pool_shot_no integer NOT NULL DEFAULT 0` | Shots taken (CHECK ≥ 0). |
| `pool_phase text` | `break` / `open` / `groups` (CHECK). |
| `pool_solids_user_id uuid` | Who has the solids, once given (the other has the stripes). FK ON DELETE SET NULL. |
| `pool_ball_in_hand boolean NOT NULL DEFAULT false` | The shooter places the cue ball. |
| `pool_balls jsonb` | The table now, `[[id, x, y], …]` in u (0.05 mm). After a foul that was not a scratch, the cue ball (id 0) is still listed where it stopped while `pool_ball_in_hand` is true, although Spec §5 says it is off the table. Every reader ignores it: `pool-shot`'s handler and `placeProblem` replace id 0 with the placed ball, and the app's `_handStart` starts the ball in hand at a legal spot of its own. |
| `pool_result_reason text` | `eight_ball`, `eight_early`, `eight_wrong_pocket`, `eight_foul`, `resignation`, `shot_limit` (CHECK). |

`game_sessions_pool_result_shape`: a completed pool game has a reason, and
has a winner exactly when the reason is not `shot_limit`. Shared columns
used as every game uses them: `status`, `current_turn_user_id`,
`winner_user_id`, `abandon_reason` (`invite_expired`, `inactivity`,
`user_initiated`), `started_at`, `completed_at`, `total_rounds_completed` =
`pool_shot_no`.

### 3.2 `public.pool_shots`

`(session_id uuid FK game_sessions ON DELETE CASCADE, shot_no integer >= 1,
user_id uuid, input jsonb, rec text, rec_sha256 text, balls_before jsonb,
balls_after jsonb, verdict jsonb, created_at timestamptz)`, primary key
`(session_id, shot_no)`. RLS on, no policy. Every privilege revoked from
PUBLIC, anon, authenticated and service_role; service_role then gets SELECT
and INSERT only. The hourly sweep (as the owner) sets `rec` NULL for games
that ended more than 7 days ago, so a past game shows its result and its
last table but not its shots.

### 3.3 Restated objects (from the live definitions, `'pool'` added)

`game_invite_type_allowed`, `game_invite_create` (hands pool to
`pool_create_session`), `game_invite_accept` (hands pool to
`pool_accept_session`), `abandon_session_game` (a no-op for pool),
`increment_skip_count` (refuses pool, `skip_unavailable`),
`game_queue_turn_push` (pool in its games list), and the policies
`game_sessions_relationship_members_insert/_update`,
`game_rounds_relationship_members_insert/_update/_delete`. Each was read from
live `attune_spec3a` after Chess's four migrations and the Truth or Dare and
This or That migrations; each diff is in the migration's header.

### 3.4 Not touched, and why

`abandon_session_games_on_relationship_change` already ends pool when a
couple pauses, ends or is archived (it names only the three games it spares;
contract BLOCK `couple_leaves`). `notify_game_invite` and `post_game_message`
fire for the pool insert. `game_type_display_name` falls back to `Pool`.
`game_push_on_session_change`, `game_cancel_turn_push` and `move_game_card`
are called as they are.

## 4. Functions and grants

All SECURITY DEFINER unless marked. "auth" = `authenticated` may execute;
PUBLIC and anon may not.

| Function | Who may execute | Answers |
|---|---|---|
| `pool_create_session(p_relationship_id uuid, p_idempotency_key text)` | auth | `{session_id, existing}` or `pool_error`. Chess's create with the rack (`pool_rack()`), `pool_phase 'break'`, ball in hand, and the breaker = the member who did not create it. `RATE_LIMITED` as Chess's. |
| `pool_accept_session(p_session_id uuid)` | auth | `{ok, existing}`. Invitee only; a lapsed invitation answers `SESSION_EXPIRED`. Trigger `pool_session_starts` sets the turn to the breaker and `started_at`. |
| `pool_end_session(p_session_id uuid, p_expected_status text)` | auth | `{ok, existing}`; `STATE_CHANGED`; `RESIGN_INSTEAD` for `active` at shot ≥ 2. |
| `get_pool_state(p_session_id uuid, p_after_shot integer)` | auth | The head (`session_id, relationship_id, status, abandon_reason, initiator_id, user_a, user_b, breaker_user_id, phase, solids_user_id, stripes_user_id, ball_in_hand, balls, shot_no, current_turn_user_id, result_reason, winner_user_id, created_at, started_at, completed_at, last_shot_at`) and `shots` above `p_after_shot`, the newest 12 at most, ascending, each `{shot_no, user_id, input, rec, balls_before, balls_after, verdict}`. Member and open chapter required. Reads only. |
| `get_active_pool_session(p_relationship_id uuid)` | auth | Sweeps the couple, then `get_pool_state` of the open game, or `{session_id: null}`. |
| `pool_resign(p_session_id uuid)` | auth | `{ok}`; `STATE_CHANGED` at shot < 2; a lapsed game is abandoned and answers `SESSION_EXPIRED`. |
| `pool_error(p_code text)` | auth (plain SQL) | `{error: true, code, message}`, fixed sentences. |
| `pool_shot_context(session, actor, expected_shot_no, rec_sha256)` | service_role only | STABLE, reads only: `{ok, existing: false, phase, balls, ball_in_hand, shooter_group, shot_no, shot_limit}`, a stored shot's reply (`existing: true`), or an error. |
| `pool_apply_shot(session, actor, expected_shot_no, input, rec, rec_sha256, verdict, phase, ball_in_hand, balls_after)` | service_role only | The writer. Reply `{ok, existing, shot_no, verdict, phase, ball_in_hand, balls, solids_user_id, current_turn_user_id, status, result_reason, winner_user_id}`. |
| `pool_lapse_session(p_session_id uuid)` | service_role only | `{ok, lapsed}`: abandons that game (`inactivity`) when it is active and lapsed. |
| `expire_pool_sessions()` | service_role (cron runs it as owner) | The number of games ended; also trims `rec` (§3.2). |
| `pool_rack()`, `pool_inactivity()`, `pool_shot_limit()`, `expire_pool_for_relationship`, `pool_session_starts` (trigger), `move_game_card_for_pool` (trigger), `pool_int_between`, `pool_verdict_ok`, `pool_balls_ok`, `pool_shot_reply` | owner only | Internal. |

The checks, in order, in the context and again in the writer under the row
lock: 1 `INVALID_INPUT`; 2 `NOT_FOUND`; 3 `FORBIDDEN`; 4 a shot with the same
`rec_sha256` already stored at `expected + 1` by the actor → `existing: true`
(even after the game ended; unlike Chess, the head need not still be at
`expected + 1`); 5 `SESSION_EXPIRED` (couple not active or chat archived);
6 `GAME_OVER` / `SESSION_EXPIRED`; 7 `SESSION_EXPIRED` when lapsed (the
writer abandons first); 8 `STALE_SHOT` (`pool_shot_no <> expected`);
9 `NOT_YOUR_TURN`. The writer then refuses (`INVALID_INPUT`) a verdict not
in Spec §5's shape, a phase outside the three, balls that are not at most 16
distinct `[id, x, y]` integer triples inside the cushion noses (|x| ≤ 9906,
|y| ≤ 19812), `rec` over 22,000 characters, `input` over 2,000 bytes, and a
result that does not match the shot limit (a draw before shot 200, or no
result at it).

## 5. The edge function `pool-shot`

`POST`, `verify_jwt = true` (`supabase/config.toml`), plus `requireUser`.
The actor is always the token's user.

Request body (≤ 32 KB, read with a byte-limited reader): `{session_id:
uuid, shot_no: integer 0–10000, input: {place, aim, power, spin, call}, rec:
base64}`. `input` has exactly the five keys (`place` and `call` present, null
allowed), integers only. Order: 405 for another method → `INVALID_INPUT`
(200) for a bad body or a recording that does not decode → 401
`UNAUTHORIZED` → context.

Flow: `pool_shot_context` → on `SESSION_EXPIRED`, `pool_lapse_session` (a
failure is logged by name only and the answer kept) → an error or `existing:
true` is returned as it is → `place` must be sent exactly when the table has
ball in hand (behind the head string on the break) → `sanity.ts` (any
failure `BAD_RECORDING`) → `rules.ts` (the verdict, the phase, ball in hand,
the balls after; a `call` sent when not on the 8 is stored as null, a missing
one on the 8 is `INVALID_INPUT`) → `pool_apply_shot` → its reply. Every RPC
is aborted after 5 s; a thrown error answers 500 `INTERNAL_ERROR`. Logs: one
line, `pool_shot_failed <error name>` or `pool_lapse_failed <error name>`;
never the body, an id, a position or a message.

App side: `PoolService.sendShot` (30 s) resends the same body once on a
timeout, a transport failure or `INTERNAL_ERROR`, never on a refusal.
`sendPoolShot` answers a sealed `PoolSendOutcome` (`PoolJudged`, `PoolNews`,
`PoolExpired`, `PoolRefused`, `PoolFailed`) and never throws for a failed
send. A judged shot is not folded into the read: the screen re-reads, and the
controls wake only when both the replay has finished and the re-read has
data. The app shows only `PoolStrings` sentences, never the server's text.

## 6. Error codes

`UNAUTHORIZED`, `INVALID_INPUT`, `NOT_FOUND`, `FORBIDDEN`, `RATE_LIMITED`
(create only), `SESSION_EXPIRED`, `GAME_OVER`, `NOT_YOUR_TURN`,
`STALE_SHOT`, `BAD_RECORDING` (edge function), `STATE_CHANGED`,
`RESIGN_INSTEAD`, `INTERNAL_ERROR` (edge function), `METHOD_NOT_ALLOWED`
(edge function, 405). The app's sentence for each is
`PoolStrings.serverRefusal(code)`.

## 7. Lock order, time bounds and pushes

Every write takes the session's `game_sessions` row first (`FOR UPDATE`),
then the relationship and shots as plain reads, then the `pool_shots` insert
(its trigger moves the chat card), the one session UPDATE, then the push
functions. `pool_create_session` takes the couple's and the key's advisory
locks first. A refused shot writes nothing, except a lapsed game's
abandonment. `lock_timeout = '3s'` on every writer; no rate limit on shots.

Pushes are the platform's neutral ones only. The writer runs as the service
role, so it queues them itself: `game_cancel_turn_push(session, actor)`, then
`game_queue_turn_push(session, partner, 'ended')` at a result, or `'turn'`
only when the turn passes (a run of shots queues nothing), inside `BEGIN …
EXCEPTION WHEN OTHERS THEN RAISE WARNING` (SQLSTATE only). Resign is a
member's write, so `game_push_on_session_change` queues one `'ended'`. The
lapse and the sweep send nothing. No push names the partner, the game, a
ball or a result (pinned by `pool_shots_contracts.sql`).

## 8. The recording

`'P8'`, format 1, engine 1, then events (6 bytes: `t`, kind 1 ball on ball /
2 cushion or jaw / 3 pocketed, `a`, `b`, force) and one track per ball that
moved (keyframes `t, x, y`, reduced so a straight line between neighbours is
never more than 0.5 mm from the true path, measured in time). Limits: ≤ 16
KB binary, ≤ 600 events, ≤ 2,400 keyframes, ≤ 30,000 ms. Rail numbers 0
bottom, 1 right, 2 top, 3 left; 4 is a jaw or point. Pockets 0 bottom left,
1 bottom right, 2 middle left, 3 middle right, 4 top left, 5 top right.
`encode` / `decode` are `pool_recording.dart` and `recording.ts`; a decoded
recording re-encodes to the same bytes on both.

## 9. The engine's frozen constants, and the fixture

**Frozen once the game is live** (Spec §3.8). Any change is a new `engine`
number in the recording header, a regenerated fixture, and both sides
accepting both numbers for as long as old games exist.

`PoolPhysics.v1` (`pool_table.dart`): `g` 9.81, `muSlide` 0.20, `muRoll`
0.012, `spinDecel` 10.9, `eBall` 0.94, `muBall` 0.06, `eCushion` 0.85,
`eCushionPerSpeed` 0.03, `eCushionFloor` 0.55, `muCushion` 0.20, `jawScale`
0.75, `squirt` 0.04, `vMin` 0.25, `vMax` 8.0, nose geometry `noseSin` 0.4 /
`noseCos` √0.84. The step (`pool_engine.dart`): `poolDt` 0.002 s
(`poolStepMs` 2), `poolMaxSteps` 15,000, `poolMaxContactsPerStep` 64,
`poolGroupGap` 1.5e-5 m.

`PoolTable.sevenFoot`: cushion nose to nose 0.9906 × 1.9812 m (`halfWidth`
9906 u, `halfLength` 19812 u), head string y = −9906, foot spot (0, 9906),
ball 2R = 1143 u, rack row pitch 990, ball pitch 1144; corner capture radius
1300 u, middle 1260 u. `supabase/functions/pool-shot/table.ts` is written by
hand; `sanity.test.ts` holds it equal to the table the engine writes into the
fixture. `pool_rack()` in SQL lists the same rack in id order.

**The fixture.** `supabase/functions/pool-shot/fixtures/shots.json` holds 11
recordings of the golden scenarios on the real table (input, bytes, the
table after, `rails`, `table`), and `lib/features/games/pool/lab/
pool_lab_expected.dart` holds their hashes (`poolHash`, FNV-1a) for the lab's
Determinism check. Both are written by the engine; never edit them by hand.

Regenerate after any change to `PoolPhysics.v1` or `PoolTable.sevenFoot`:

```
flutter test --dart-define=POOL_WRITE_FIXTURE=true test/features/games/pool/engine/pool_fixture_test.dart
flutter test test/features/games/pool/engine/
cd supabase/functions/pool-shot && deno test --allow-read
```

Without the define, `pool_fixture_test.dart` checks the committed fixture is
byte-equal to what the engine writes now. The film strips
(`build/pool/<scenario>.png`, 18) are drawn by the scenario tests.

## 10. What approach C would need

The server re-simulating every shot and being the only truth (Spec §1 C).
What is already in place: every shot stores its integer `input` and its
`balls_before`, each recording carries its `engine` number, the engine is
pure and deterministic, and the fixture pins its bytes. What would be added:

1. The engine on the server: compiled Dart (to JS or Wasm for Deno, or an
   AOT service), or a TypeScript port held byte-equal to the fixture. Either
   must give the same doubles as the phones; the determinism rules (§2.2)
   are what make that possible, and the lab's Determinism check is the
   device-side proof.
2. `pool-shot` would simulate `input` from `balls_before`, compare its final
   positions (and events) with the recording, and answer `BAD_RECORDING` on
   any difference, or ignore the recording and judge its own.
3. Time: a break is up to about 3,600 steps and the grouped solve up to
   2,000 passes per group; measure the worst shot on the edge runtime before
   deciding to wait for it on every shot.
4. Old games: shots stored under an earlier `engine` number need that
   engine, or are judged as now (sanity only).

## 11. Known limits

- A tampered app can send a false but plausible shot (approach A).
- No practice mode, take-back, clock, Remind button, or Pool in the data
  export.
- A past game older than 7 days shows its result and its last table but not
  its shots (`rec` trimmed).
- A shot interrupted by the app being closed before it was sent is lost and
  can be taken again.
- A lapsed game reads as active until a write, the lobby read, a shot sent
  to it, or the hourly sweep ends it (reads never write).
- A partner ending the game and the couple pausing both arrive as
  `user_initiated`, so the result reads the same plain line for both
  (accepted, no server change).
- The break's spread depends on `poolGroupGap` and the rack's pitch, in a
  narrow band (≤ 7.5e-6 is dead again, ≥ 2e-5 makes the rack one lump).

## Changelog

- 2026-12-16 — Written from the code at the end of the build (plan Task 30).
