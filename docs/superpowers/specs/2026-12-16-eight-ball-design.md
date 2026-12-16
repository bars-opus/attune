# Pool (8-ball): design

**Date:** 2026-12-16 · **Owner decisions:** 2026-12-16 conversation · **Plan:** `docs/superpowers/plans/2026-12-16-eight-ball.md` · **Reads with:** `lib/architecture/CHESS.md` (the server-referee template), `lib/architecture/GAMES.md` §5, `docs/superpowers/specs/2026-11-19-games-platform-design.md`.

## Intent

The seventh two-player game: a couple plays one game of 8-ball pool at their own pace, each taking their shots whenever they open the game, as they do in Chess. What must be right before anything else is the feel: the balls slide, then roll, take spin, come off cushions and rattle in the jaws the way real balls do, and the stroke (aim, pull back, release) feels like a stroke.

## Goals

- Real ball behaviour from a small physical model (§3), tuned on a phone in isolation before any game code exists.
- One shot is simulated once, on the shooter's phone, and both phones show that same recording. The two screens can never disagree about where a ball stopped.
- The server is the referee: every rule of §6 is decided on the server from the recording's events and the table it holds.
- A partner who has never played is taught as they play: a short first-time coach, the rules in a sheet, and one plain sentence for every foul.
- 60 fps on a mid phone; fits 320×568; W10 accessibility (§10).
- The engine stays deterministic and its inputs are stored, so "the server re-simulates" (approach C) can be added later without a new data model.

## Non-goals

- Live play (both watching the same shot as it happens is a side effect of the live session event, not a feature with its own latency target).
- Jump shots, massé, an elevated cue, swerve, balls leaving the table (the model is flat).
- Calling every shot, safeties, push-out, re-rack choices, three-foul rules, frozen-ball rules, a shot clock.
- A practice mode against nobody, an engine opponent, cue or table shops, coins, ranks.
- Pool in the data export (Chess and Word Hunt are not exported either), a Remind button, taking a shot back.

## Anti-goals (a failure even if it "works")

- The two phones showing different tables, or a ball jumping at the end of a replay.
- A shot that waits on the network before anything moves.
- A ball passing through another ball or a cushion at any power.
- Anything recognisably Miniclip's 8 Ball Pool: its name, table art, cues, layout of meters, sounds, coins.
- A foul with no explanation, or an explanation in rule-book language.
- A game stuck because a reply was lost (every write is idempotent and re-read).

## 1. Approaches

| | What | Verdict |
|---|---|---|
| **A** | The shooter's phone runs the engine, records the shot (inputs, events, per-ball keyframes, final positions). The partner's phone replays the recording. The server referees the rules from the events and sanity-checks the recording. | **Chosen by the owner, 2026-12-16.** |
| B | Only the inputs are sent; each phone re-simulates. | Rejected: needs bit-identical floating point on every phone and every future engine build, and a single difference means two different tables. |
| C | The server re-simulates every shot and is the only truth. | Not now: the engine would have to exist twice (Dart and Deno) or run as compiled Dart on the server, and every shot would wait for it. Kept possible (§3.8). |

Accepted weakness of A: a tampered app can send a physically false recording that passes the sanity checks. For a couple's game this is fine.

## 2. Names and identity

- The game is called **Pool**; `game_type = 'pool'` (the server's `game_type_display_name` already answers `Pool`). The tagline is `8-ball, one shot at a time`. Collection: `Arcade`.
- Identity (feature identity rule): the shell, invite, result, coach and sheets are the shared ones. Pool's own look is **the table at night**: a pine-green cloth lit from above on the games' near-black ground, walnut rails, brass sights, flat-shaded balls in the games' printed style. Its own pace is **the hush before the shot**: nothing moves while you aim; the cue draws back with your finger; everything happens on release.
- Colours (starting values, owner may retune): `GameColors.pool = 0xFFA8741A` (brass; white on it is 4.06:1, the bar is 3:1). Cloth `0xFF1F6B52`, lighter at the centre `0xFF2A7A5E`; rails `0xFF7A4A24`, bevel `0xFF9A6233`; pockets `0xFF0A0A0A`; sights `0xFFC9A24A`. Ball colours are the generic numbered set (1 yellow, 2 blue, 3 red, 4 purple, 5 orange, 6 green, 7 maroon, 8 black, 9–15 the same with a white band). Several are under 3:1 on the cloth, so **every ball carries a light rim and a contact shadow**; no ball is found by hue alone, and solids against stripes is a pattern, not a colour.
- Drawn in code (`CustomPainter`), as Chess's pieces are. No image assets, nothing supplied by the owner.
- The table is drawn the same way up for both partners: the head (where the break is taken) at the bottom of the screen. Pockets are named as seen: top left, top right, middle left, middle right, bottom left, bottom right.
- Orientation: portrait, as the whole app (Android is locked to portrait in the manifest). The ball is about 14 dp across on a 390-wide phone and 9 dp at 320×568; an aim loupe (§8.2) covers the small sizes. See "Owner decisions".

## 3. Physics model

Pure Dart in `lib/features/games/pool/engine/`, no Flutter import except `foundation`'s `immutable`, no plugin. All constants live in one immutable `PoolPhysics` value (`PoolPhysics.v1`) and one `PoolTable` value, both passed to the engine, so the lab (§11) can vary them without a rebuild of the engine.

### 3.1 Units and state

- SI inside the engine: metres, seconds, radians. Gravity `g = 9.81`.
- On the wire and at rest, positions are integers in **units of 0.05 mm** (`u`); times are integer milliseconds. Origin at the table's centre, `x` across (right positive), `y` along (foot, the far end, positive).
- Ball: radius `R = 0.028575` m (571.5 u), all 16 the same mass (mass cancels everywhere). Ids: 0 cue, 1–7 solids, 8, 9–15 stripes.
- Per ball: position `(x, y)`, velocity `(vx, vy)`, angular velocity `(wx, wy, wz)`, `onTable`.
- Table (7-foot): playing surface, cushion nose to cushion nose, `0.9906 × 1.9812` m, so `|x| ≤ 9906 u`, `|y| ≤ 19812 u`. Head string `y = −9906 u`; foot spot `(0, +9906 u)`.
- Rack (fixed, no randomness): apex on the foot spot, rows towards the foot rail, row pitch 990 u, ball pitch 1144 u (a 0.05 mm gap, so no two balls overlap after rounding). Rows from the apex: `1` / `10 2` / `3 8 11` / `12 4 13 5` / `6 14 7 15 9`.

### 3.2 The stroke

Input (all integers, §4.1): aim vector `(ax, ay)`, power `1…1000`, tip offset `(a, b)` in thousandths of `R` (`a` right, `b` up), limited to `a² + b² ≤ 500²` (half the radius, the real miscue limit).

- `p = power / 1000`; launch speed `v0 = (0.25 + 7.75·p²) · (1 − 0.2·(a² + b²))` m/s with `a, b` in units of `R` here (8 m/s at full power, a real break; 5% lost at the tip limit).
- Direction `d` = the aim vector normalised (one `sqrt`). Squirt: `d ← normalise(d − 0.04·a·perp(d))` (about 1.1° at the limit). Set the constant to 0 to remove it.
- Velocity `v0·d`. Spin from a level cue: follow or draw `ω_roll = 2.5·v0·b / R` about the axis `ẑ × d` (so `b = 0.4` is natural roll, `b < 0` is draw), side `wz = −2.5·v0·a / R`.

### 3.3 Cloth (slide, roll, spin)

Slip at the contact point: `u = (vx − R·wy, vy + R·wx)`.

- **Sliding** (`|u| > 3.5·μs·g·dt`): `v̇ = −μs·g·û`; `ẇx = −2.5·μs·g·ûy / R`, `ẇy = +2.5·μs·g·ûx / R`. The direction `û` does not change during a slide, which is why a ball struck with follow or draw after a cut curves.
- **Reaching roll** (slip would end inside this step): set `v ← (5v + 2R·(wy, −wx)) / 7` exactly, then roll.
- **Rolling:** `|v|` falls by `μr·g·dt`; at or below that it is exactly 0. `wx = −vy/R`, `wy = vx/R`.
- **Side spin** decays on its own: `|wz|` falls by `spinDecel·dt`, to exactly 0.
- A ball is at rest when `v = 0` and `wz = 0`. Exact zeros end a shot; there is no "nearly stopped" threshold.

### 3.4 Ball against ball

Equal masses, per unit mass. Normal `n` from A to B, closing speed `vn`:

- Normal impulse `jn = ½(1 + e_bb)·vn` (A loses it along `n`, B gains it).
- Friction between the balls gives throw and spin transfer: slip `s` = the relative velocity of the two surfaces at the contact, tangential part only, **including the vertical part** from follow and draw; `jt = min(μ_bb·jn, |s| / 7)` against `s`. The in-plane part changes both velocities; the whole of it changes both spins (`Δω = −(jt / 0.4R)·(n × ŝ)` for both). The vertical push on the ball is dropped (the balls stay on the cloth).

### 3.5 Cushions

The cushion's nose touches the ball above its centre (nose height `0.7 × 2R`, so `sin θ = 0.4`, `cos θ = 0.9165`), which is what makes follow, draw and side spin change the rebound. The model is Han (2005), "Dynamics in carom and three cushion billiards", in the cushion's frame (`x'` into the cushion, `y'` along it), 2-D (no hop):

- `sx = vx'·sinθ + R·wy'`, `sy = −vy' − R·wz·cosθ + R·wx'·sinθ`, `c = vx'·cosθ`.
- `e = max(0.55, e_c − 0.03·vx')` (a hard hit comes off deader than a soft one).
- Sticking when `|s|/3.5 ≤ (1+e)·c`: `PX = −(sx/3.5)·sinθ − (1+e)·c·cosθ`, `PY = sy/3.5`, `PZ = (sx/3.5)·cosθ − (1+e)·c·sinθ`.
- Otherwise sliding, with `ŝ = s/|s|`: `PX = −μc·(1+e)·c·ŝx·sinθ − (1+e)·c·cosθ`, `PY = μc·(1+e)·c·ŝy`, `PZ = μc·(1+e)·c·ŝx·cosθ − (1+e)·c·sinθ`.
- `vx' += PX`, `vy' += PY`; `wx' −= 2.5·PY·sinθ / R`, `wy' += 2.5·(PX·sinθ − PZ·cosθ) / R`, `wz += 2.5·PY·cosθ / R`.

The signs are pinned by the tests of §12 (a rolling ball square on comes back at 0.55–0.72 of its speed; running side widens the angle, reverse side narrows it; energy never rises), not by this text: if a test and a sign disagree, the test is right.

### 3.6 Pockets and jaws

Each cushion is a segment between two **mouth points**. From each mouth point a **jaw** segment runs back into the pocket, narrowing it; the mouth point itself is a hard point. A ball touching a jaw or a point is a cushion contact with the same model and `e × jawScale`. A ball is **pocketed** the moment its centre is inside the pocket's capture circle; it leaves the collision set at once.

| | Corner (bottom left; the others by mirror) | Side (middle right; the other by mirror) |
|---|---|---|
| Mouth width | 0.1257 m (2.2 balls) | 0.1370 m (2.4 balls) |
| Mouth points, from the pocket's reference point | `(+1778, 0)` and `(0, +1778)` u from the corner of the nose lines | `(0, ±1370)` u from the nose line's midpoint |
| Jaw throat points | `(+1068, −554)` and `(−554, +1068)` u (each jaw 0.045 m, closing 7°) | `(+679, ±1201)` u (each jaw 0.035 m, closing 14°) |
| Capture circle | centre `(−160, −160)` u, radius 0.065 m | centre `(+1000, 0)` u, radius 0.063 m |

Both throat points lie inside their capture circle, so nothing passes a throat uncaught. A ball that meets a point or a jaw at an angle loses speed and may come back out: that is the rattle.

### 3.7 The step

Fixed step `dt = 0.002` s (500 Hz). Each step:

1. With velocities held, find the earliest contact in the time left of this step among: every pair of balls with at least one moving (solve `|Δp + Δv·t| = 2R`, approaching only; already touching and approaching is `t = 0`), every moving ball against every cushion segment, jaw, mouth point and capture circle.
2. Move every ball to that time, resolve that one contact (§3.4–3.6), record its event, and repeat with the time left; at most 64 contacts in a step (any time still left is dropped, the same way every run).
3. Apply the cloth (§3.3) to every moving ball for the whole `dt`.

Because contacts are found in continuous time, nothing tunnels at any speed. The shot ends when every ball on the table is at rest, or at 30 s (never reached: the longest of 160 random full-power shots in the prototype was 11.9 s).

### 3.8 Determinism rules (what keeps approach C possible)

1. A shot starts from **integers only**: the stored ball positions (u) and the integer input. Final positions are rounded to u before anything else uses them.
2. The engine uses only `+ − × ÷`, `sqrt` and comparisons on IEEE doubles: no `sin`, `cos`, `atan2`, `pow`, no `Random`, no clock. (Angles reach the engine as vectors.)
3. Balls are always visited in id order; ties in contact time go to the lower pair of ids.
4. `PoolPhysics.v1` and `PoolTable.sevenFoot` are frozen once the game is live; any change is a new `engine` number, which every recording carries.
5. A pinned fixture (§12) holds the bytes of twelve recordings; the lab can run it on a phone and show whether a real device produces the same bytes as the build machine.

### 3.9 Constants (`PoolPhysics.v1`, starting values)

| Constant | Value | Tune within | What it changes |
|---|---|---|---|
| `muSlide` μs | 0.20 | 0.15–0.25 | how soon a struck ball takes roll; how much draw survives the journey |
| `muRoll` μr | 0.012 | 0.008–0.020 | how far a ball runs (higher = shorter, quicker shots) |
| `spinDecel` | 10.9 rad/s² | 8–14 | how long side spin lives |
| `eBall` | 0.94 | 0.90–0.98 | liveliness of ball on ball; how dead a stop shot is |
| `muBall` | 0.06 | 0–0.08 | throw and spin transfer (0 = none) |
| `eCushion` | 0.85 | 0.75–0.90 | rail liveliness |
| `eCushionPerSpeed` / floor | 0.03 / 0.55 | 0–0.05 | how dead a hard hit comes off the rail |
| `muCushion` | 0.20 | 0.14–0.25 | how much side spin takes on a rail |
| `jawScale` | 0.75 | 0.5–1.0 | rattle: lower drops more balls |
| `squirt` | 0.04 | 0–0.06 | cue-ball deflection with side |
| `vMin`, `vMax` | 0.25, 8.0 m/s | 6–9 | soft touch and break power |
| pocket widths and circles | §3.6 | ±10% | how forgiving the pockets are |

**How they are tuned:** in the lab (§11), on a phone, one slider each, against the golden scenarios and the owner's hand; then the chosen values are written into `PoolPhysics.v1`, the fixture is regenerated, and the tolerance bands of §12 must still hold. They are tuned before the game is live and frozen after.

**Checked when this was written** (a scratch Python prototype of §3.2–3.5 and 3.7, simplified pockets): a centre hit at 2 m/s reaches roll at 0.291 s at 1.429 m/s (the analytic `2v/7μg` and `5v/7`); a rolling half-ball hit sends the cue ball off at 34.0° (the 30° rule) and throws the object ball 1.7°; a stunned one at 58°; a rolling ball square into a rail returns at 0.69 (1 m/s) to 0.56 (6 m/s) of its speed; at 45° with no side it leaves at 41.5°, with running side 53.5°, with reverse 22.6°; energy never rose in any step and no pair of balls ever overlapped across 160 random shots; a full break takes 5.5–7 s, about 3,000 steps, 50–160 contacts.

## 4. The shot recording

### 4.1 Input (JSON, integers)

`{place: [x, y] | null, aim: [ax, ay], power: 1…1000, spin: [a, b], call: 0…5 | null}`. `place` (u) is given exactly when the shooter has ball in hand; `aim` is any non-zero integer vector with `|ax|, |ay| ≤ 1 000 000`; `call` is the pocket for the 8 and is given exactly when the shooter is on the 8.

### 4.2 The recording (binary, little-endian, sent as base64 in `rec`)

- Header: `'P8'`, `format u8 = 1`, `engine u8 = 1`, `duration_ms u16`, `event_count u16`, `track_count u8`.
- Events, 6 bytes each, in time order: `t u16` ms, `kind u8`, `a u8`, `b u8`, `force u8`.
  - `kind 1` ball on ball (`a < b`; the cue ball is 0), `kind 2` cushion (`a` ball, `b` 0–3 rail, 4 jaw or point), `kind 3` pocketed (`a` ball, `b` pocket 0–5: bottom left, bottom right, middle left, middle right, top left, top right). `force = min(255, round(32 × closing speed in m/s))`, for the sound.
- Tracks, one per ball that moved: `ball u8`, `n u16`, then `n` keyframes of `t u16, x i16, y i16`.
  - Keyframes are reduced: one at the start, one at every event the ball takes part in, one at its end, and between them only where a straight line between neighbours would be more than 0.5 mm from the true path. A pocketed ball's track ends at its capture.
- Final positions are the last keyframe of each track and the starting position of every ball with no track.

Replay draws each ball on the straight line between its two neighbouring keyframes (0.5 mm is about a seventh of a dp). The two phones use the same sampler, so they draw the same thing.

### 4.3 Size budget

Measured in the prototype: a full break is about 250 keyframes and 60–160 events, 1.9–2.5 KB. An ordinary shot is under 400 bytes. Limits: recording ≤ 16 KB binary, ≤ 600 events, ≤ 2,400 keyframes, duration ≤ 30,000 ms; request body ≤ 32 KB.

## 5. Data model

Chess's shape: the head of the game on `game_sessions`, the history in a table no client can touch.

**`game_sessions`, new columns** (NULL / default for every other game): `pool_breaker_user_id uuid`, `pool_shot_no integer NOT NULL DEFAULT 0`, `pool_phase text` (`break`, `open`, `groups`), `pool_solids_user_id uuid`, `pool_ball_in_hand boolean NOT NULL DEFAULT false`, `pool_balls jsonb` (`[[id, x, y], …]`, the balls on the table; the cue ball is absent while it is in hand), `pool_result_reason text` (`eight_ball`, `eight_early`, `eight_wrong_pocket`, `eight_foul`, `resignation`, `shot_limit`). Shared columns as every game uses them: `status`, `current_turn_user_id`, `winner_user_id`, `abandon_reason`, `started_at`, `completed_at`; `total_rounds_completed = pool_shot_no`. CHECK `game_sessions_pool_result_shape`: a completed pool game has a reason, and has a winner exactly when the reason is not `shot_limit`.

**`public.pool_shots`**: `(session_id uuid FK ON DELETE CASCADE, shot_no integer ≥ 1, user_id uuid, input jsonb, rec text NULL, rec_sha256 text, balls_before jsonb, balls_after jsonb, verdict jsonb, created_at timestamptz)`, primary key `(session_id, shot_no)`. RLS on, no policy; every privilege revoked from PUBLIC, anon, authenticated; `service_role` gets SELECT and INSERT only. `rec` is set to NULL by the hourly sweep for games that ended more than 7 days ago (a past game shows its result and its last table, not its shots).

**Verdict** (written by the referee, shown by the app): `{fouls: [code…], first_contact: id | null, pocketed: [[ball, pocket]…], assigned: 'solids' | 'stripes' | null, eight_spotted: bool, turn: 'same' | 'other', result: null | 'win' | 'loss' | 'draw', reason: text | null}`. Foul codes: `no_contact`, `wrong_ball_first`, `no_rail`, `scratch`, `soft_break`.

## 6. The rules (server)

Decided in `supabase/functions/pool-shot/rules.ts` (pure, no I/O) from: the table before, the phase, whose group is which, the shooter, the input and the recording's events. Written by `pool_apply_shot` under the session's row lock.

**Simplifications, each chosen because a couple plays hours apart and nobody wants a choice that waits for the other:**

- **Call the pocket for the 8 only.** Calling every shot adds a step to every turn on a phone and a rule a beginner has to learn before their first shot. Calling the 8 keeps the one moment that should not be won by accident, and costs one tap in a whole game. Flukes on other balls count.
- **Every foul gives ball in hand anywhere**, including on the break. No "behind the line", no re-rack choice.
- **The 8 on the break is put back** on the foot spot (or the nearest free place along the centre line towards the foot rail). It is neither a win nor a loss.
- **Who breaks:** the partner who accepted the invitation, every game, as Chess's White.

**State:** `phase ∈ {break, open, groups}`, `turn`, `ball_in_hand`, `solids_user`, the balls. `on the 8(player)` = `phase = groups` and none of the player's group is on the table at the start of the shot.

**Per shot, in this order:**

1. Facts from the events: `first` = `b` of the first `kind 1` event with `a = 0` (none: no contact); `pocketed` = the `kind 3` events in order; `scratch` = ball 0 among them; `railAfter` = any `kind 2` event at or after the first contact's time; on the break, `railed` = the number of distinct object balls with a `kind 2` event.
2. Fouls (all that apply are listed):
   - `no_contact`: no first contact.
   - `wrong_ball_first`: phase `open` and `first = 8`; phase `groups` and `first` is not of the shooter's group, unless the shooter is on the 8 and `first = 8`; on the 8 and `first ≠ 8`. (Not judged on the break.)
   - `no_rail`: there was a first contact, nothing was pocketed, and `railAfter` is false. (Not judged on the break.)
   - `soft_break`: phase `break`, no object ball pocketed and `railed < 4`.
   - `scratch`: the cue ball was pocketed.
3. The 8, if pocketed:
   - phase `break`: put back (`eight_spotted`), the game goes on.
   - otherwise the game ends: any foul on this shot → the shooter loses (`eight_foul`); the shooter was not on the 8 at the start of the shot (open table, or own balls left, including when the last of them fell on this same shot) → loses (`eight_early`); the pocket is not the called one → loses (`eight_wrong_pocket`); else the shooter wins (`eight_ball`).
4. Groups: phase `break` always becomes `open` after the shot. In phase `open`, a shot with no foul that pockets at least one ball other than the 8 gives the shooter the group of the **first** such ball to fall, and the phase becomes `groups`. Balls pocketed on the break or on a foul never assign.
5. Turn: the shooter goes again exactly when there was no foul and, on the break, any ball was pocketed; in phase `open`, a ball other than the 8 was pocketed; in phase `groups`, a ball of the shooter's own group was pocketed. Otherwise the turn passes.
6. A foul passes the turn with `ball_in_hand = true`. A scratched cue ball is off the table until placed. Every other pocketed ball stays down, whoever's it was.
7. `pool_shot_no` reaching `pool_shot_limit()` = 200 without a result ends the game as a draw (`shot_limit`). This is the only stalemate rule: with ball in hand after every foul a real stalemate cannot be forced, and the limit bounds the table's size.

**Edge cases, decided:**

- The break is taken with ball in hand behind the head string (`place.y ≤ −9906 u`). A placement anywhere else answers `INVALID_INPUT`.
- A scratch while shooting at the 8, with the 8 still on the table, is only a foul.
- Pocketing the partner's last ball puts the partner on the 8; nothing else happens.
- A `call` sent when the shooter is not on the 8 is ignored and stored as null; a missing `call` when on the 8, a `place` without ball in hand, or a missing `place` with it, answers `INVALID_INPUT`.
- **Leaving:** the inviter cancels, the invitee answers Not now. With `pool_shot_no < 2`, End game ends it with no result. From the second shot the only way out is **Resign** (the partner wins, `resignation`). `RESIGN_INSTEAD` as Chess.
- **Lapse:** an invitation after 48 hours (`invite_expired`); a game with no shot for `pool_inactivity()` = 14 days is abandoned (`inactivity`), no winner. Swept lazily, hourly by cron, and at once when a shot is sent to a lapsed game, as Chess.
- Pausing, ending or archiving the couple ends the game (the existing `abandon_session_games_on_relationship_change`).

**Sanity checks on the recording** (`sanity.ts`; any failure answers `BAD_RECORDING`, nothing written): known `format` and `engine`; sizes within §4.3; times never decrease and none exceeds `duration_ms`; every ball named is on the table before the shot (after `place`); each ball has at most one track and at most one `kind 3` event; the first keyframe of a track is the ball's position before the shot (±2 u) and the cue ball's is `place` when given; between neighbouring keyframes no ball moves faster than 10 m/s; a pocketed ball's last keyframe is within 0.08 m of that pocket's capture centre, and it has no later event; the cue ball's first movement is within 4° of `aim` (by dot product); every ball left on the table ends inside the cushions, outside every capture circle, and at least `2R − 2 u` from every other; the first event is not before 0 and no `kind 1` event names a ball already pocketed. `place` must be on the table, outside every capture circle, and at least `2R` from every ball.

## 7. Server surface, turn and notification flow

- **RPCs for members** (SECURITY DEFINER, `authenticated` only), each the shape of its Chess twin: `pool_create_session(relationship, key)`, `pool_accept_session(session)` (a trigger sets the turn to the breaker and `started_at`, whichever accept wrote the status), `pool_end_session(session, expected_status)`, `pool_resign(session)`, `get_pool_state(session, after_shot)`, `get_active_pool_session(relationship)`, `pool_error(code)`.
- **`get_pool_state`** answers the head (`session_id, relationship_id, status, abandon_reason, initiator_id, user_a, user_b, breaker_user_id, phase, solids_user_id, stripes_user_id, ball_in_hand, balls, shot_no, current_turn_user_id, result_reason, winner_user_id, created_at, started_at, completed_at, last_shot_at`) and `shots`: the shots numbered above `after_shot`, the newest 12 at most, each `{shot_no, user_id, input, rec, balls_before, balls_after, verdict}`. Member and open chapter required; reads only.
- **Edge function `pool-shot`** (`verify_jwt = true`, `requireUser`; the actor is the token's user). Body `{session_id, shot_no, input, rec}`. Flow: validate the body → `pool_shot_context(session, actor, expected_shot_no, rec_sha256)` (the SHA-256 of `rec`, hex) (service role, read only: the state, a stored shot's reply as `existing: true`, or an error) → decode, sanity, rules → `pool_apply_shot(…)` (service role; repeats every check under the row lock, writes the shot and the head, ends the game, queues pushes) → its reply `{ok, existing, shot_no, verdict, state…}`.
- **Errors:** Chess's codes with `STALE_SHOT` for `STALE_MOVE`, plus `BAD_RECORDING`. No draw-offer codes.
- **Idempotency:** the same bytes resent for the same `shot_no` by the same player answer `existing: true` with the stored verdict, even after the game ended; anything else at a taken number answers `STALE_SHOT`.
- **Bounds:** `lock_timeout = '3s'` on every writer; each RPC aborted after 5 s in the function; the app waits 30 s and resends the same recording once.
- **Logs:** one line, `pool_shot_failed <error name>` or `pool_lapse_failed <error name>`; never the body, an id, a position or an error's message. The app shows only its own sentences (`PoolStrings.serverRefusal(code)`), never the server's text.
- **Pushes:** the platform's neutral ones only. "Your move" when the turn passes to the partner (not for each shot of a run), "Game finished" at the end, the generic invite and joined pushes. Resign queues one "Game finished". The lapse and the sweep send nothing. No push names the partner, the game, a ball or a result.
- **The chat card** moves to whoever shot last and says who is to play, as Chess's.

**A turn, end to end:** I aim and release → my phone simulates the whole shot at once (a few milliseconds, in an isolate), starts playing it, and sends it in the same moment → the verdict is usually back before the balls stop; when both the replay has finished and the reply has come back with data, the status line says what happened and the controls wake (mine, if I go again) → when my turn passes, my partner is pushed "Your move" → they open the game, the app reads the shots above the last one this phone has shown, and plays them in order, each followed by its sentence → then it is their shot.

## 8. Screens

All on the games shell (`GameScaffold`, `GameInviteScreen`, `GameCompleteScreen`, `GameSessionGate`, `GameWriteGates`, `GameLeaveScope`, `GameCoach`, `showGameInfoSheet`, `GameSwitchCard`, `GamePrimaryButton`). One session route, `/games/pool/:relationshipId?session=`, that shows the invitation, the table or the result.

### 8.1 The table (play screen), top to bottom

1. The shell's app bar (gear, back).
2. One status row: the sentence ("It is your shot.", "Ama is to play."), and on its right the group mark (a plain ball and "Solids", or a banded ball and "Stripes") and the balls each of us still needs, as small numbered balls.
3. The table, as large as the space allows at 2:1.
4. The control band (about 100 dp): the **fine-aim ruler** above, the **cue strip** below.

### 8.2 My shot

- **Aim:** drag anywhere on the table; the aim turns with the finger around the cue ball. The **ruler** turns it finely (0.05° per dp). While a finger is aiming and the ball is under 14 dp, a **loupe** (a 96 dp, 2× round inset in the corner farthest from the finger) shows the contact.
- **Aim line** (from the engine itself: `poolPreview` runs the real model to the first contact and 0.25 s past it, so it is honest about squirt, follow and draw): the cue ball's path to the first contact, the **ghost ball** (a ring where the cue ball will be at contact), the object ball's first 0.30 m, and the cue ball's own path after contact. If the first ball is not one I may hit, the ghost ball is drawn crossed and the status row says why before I shoot. A switch in the game's settings ("Show the aim line", on, per phone) hides the lines; the crossed ghost and its sentence stay.
- **Power:** the cue lies in the cue strip, its tip at a cue-ball button on the left. Drag the cue to the right to draw it back (the cue on the table draws back with it; a tick of haptic at each tenth); release to shoot; slide back to the start to cancel. The pull is the whole strip's width for full power.
- **Spin:** the cue-ball button opens the spin picker: a large cue ball with a dot to drag, held inside half the radius; "Centre" puts it back. The button shows the dot's place.
- **Ball in hand:** the cue ball sits in a ring; drag it (drawn lifted, a finger's width above the touch) anywhere legal. Over another ball or a pocket the ring turns red and it will not drop there. On the break the area behind the head string is lit and the ball stays inside it.
- **On the 8:** the six pockets pulse; tap one to call it (48 dp targets); the called pocket keeps a ring; the cue will not draw until one is called, and the status row says so.
- **Release:** the cue strikes (sound and haptic by power), the shot plays, the band is quiet until the shot is finished and judged.

### 8.3 My partner's shots (replay)

On opening, every shot this phone has not shown plays in order at real speed, with the same sounds and haptics. The status row counts ("Ama's second shot of three"); a **Skip** button jumps to the table as it is now. After each shot, one sentence ("Ama pocketed the 3 ball.", "Ama missed."), and after a foul the foul line. A game already over when it is opened shows its result silently, as Chess.

### 8.4 After a foul

The status row shows the foul's sentence and what follows from it ("The cue ball went into a pocket, so you can place it anywhere."). **Why?** opens the rules sheet at that rule. Sentences (the partner's name where "your partner's" stands):

- `no_contact`: "The cue ball did not touch any ball."
- `wrong_ball_first`: "The cue ball has to touch one of your own balls first." / on the 8: "You are on the 8 ball, so the cue ball has to touch it first." / open table: "While the table is open, the cue ball may not touch the 8 ball first."
- `no_rail`: "After the cue ball touched a ball, no ball went into a pocket or reached a cushion."
- `scratch`: "The cue ball went into a pocket."
- `soft_break`: "On the break, a ball has to go into a pocket or four balls have to reach a cushion."

### 8.5 Game over, invitation, sheets

- Result (`GameCompleteScreen`): who won and how in one sentence for each reason ("You pocketed the 8 ball in the pocket you called.", "Ama pocketed the 8 ball before clearing their own balls, so you win."), the final table, Play again.
- Invitation (`GameInviteScreen`): says who breaks and that there is no clock.
- **How to play** (`showGameInfoSheet`): the aim, the pull, the spin; then the rules in eight short entries (the break, the open table, solids and stripes, a legal shot, fouls, ball in hand, the 8 ball and calling its pocket, how a game ends).
- **Coach** (`GameCoach(gameType: 'pool')`, once, replayable from settings), five steps: the table and whose shot it is; drag on the table to aim, and what the ghost ball is; pull the cue back and let go; the spin button; your balls and the 8.
- Settings tab: "Show the aim line", "Step controls" (§10).
- Past games on Pool's page: finished games with how each ended.

## 9. Look, motion and sound

- **Table:** cloth with a soft pool of light at the centre, rails with one bevel, six dark pockets with a thin brass lip, brass sights on the rails, the head string faint. The static table is one cached layer; only balls, cue and lines repaint.
- **Balls:** flat colour, one soft highlight, a light rim, a contact shadow that leads the ball slightly. Each ball turns as it travels (its band and number spot roll by the distance moved over `R`), which is what makes rolling read as rolling. Orientation is cosmetic and lives on the phone.
- **Pocketing:** the ball shrinks to 0.6 and darkens over 180 ms, then appears in its owner's row in the status line.
- **Entrance, once per opening of a new game:** the rack's triangle lifts off the balls (600 ms).
- **Sounds** (synthesised by `tool/generate_pool_sounds.dart`, as every game's; nothing sampled): the cue's tap, a ball click soft and hard (chosen by the event's `force`), a cushion thud, a ball dropping into a pocket. At most one of each clip every 45 ms, so a break is a rattle and not a buzz. A foul uses the games' existing `wrong`; the end uses `complete`. The games' shared background music plays as in every game.
- **Haptics:** the pull's ticks (selection), the strike (light or medium by power), the cue ball's first contact (light), a pocket (medium); at most one every 80 ms. The Sound and Vibration switches silence them.

## 10. Accessibility (Spec 1 W10)

- **Text:** Games routes are held at text scale 1.0 by `TextScalePolicy`; the fit is proven at 320×568 and 360×640 with 1.3 run as a margin, and on a tablet width.
- **Reduce Motion:** no travel. A shot (mine or my partner's) cross-fades from the table before to the table after in 200 ms, then its sentence; no rack entrance, no pulsing pockets (a steady ring instead), no loupe animation. Haptics still fire once for the strike and once for a pocketed ball.
- **Step controls** (a switch in settings; on by itself when a screen reader is running): everything a drag does, as buttons of at least 48 dp. **Aim at…** lists the balls I may hit, then the pockets, and sets the aim so that ball goes towards that pocket (or says "The 7 ball is in the way."); nudge left and right (1° and 0.1°); power as five buttons (Soft touch … Break); spin as nine positions; **Shoot**. Placing the cue ball offers the head spot, the centre, the foot spot and nudges.
- **Screen reader:** the table is one node that says the state ("Your shot. You are solids. Four of your balls are left: 1, 3, 5 and 6. Ama has two left."). Each control is a named button. After every shot the result sentence is announced; a foul line is a live region. Called pocket and group are spoken, never colour alone.
- **Touch:** every button and each pocket target is at least 48 dp; the cue strip and the ruler are 48 dp high each.
- **Contrast:** text 4.5:1 on the ground; the aim line is white with a dark casing (6.4:1 on the cloth); every ball has its rim.

## 11. The lab (tuning in isolation)

- **Pictures:** a test renders every golden scenario as a top-down film strip (the paths, a mark every 100 ms, the events) to `build/pool/<scenario>.png`, with the numbers beside it. Reviewing feel on paper needs no phone.
- **On a phone:** `flutter run -t lib/features/games/pool/lab/pool_lab_main.dart` starts only the table, with the real controls and the real replay, a slider for every constant of §3.9, buttons to set up each scenario, a frame-time read-out, and **Determinism check** (runs the pinned fixture on that phone). It has no server, no account and no route in the app; it touches no shared file.

## 12. Testing the physics

**Properties** (seeded, 200 random shots from random legal tables, and at full power):

- Total kinetic energy (linear plus spin) never rises from one step to the next.
- No two balls are ever closer than `2R − 1e-9` m; no ball's centre is ever outside the cushions except inside a pocket mouth.
- Every shot ends (exact rest) in under 30 s of table time.
- Same integers in, same bytes out: a shot simulated twice gives identical recordings; a recording encoded, decoded and encoded again is identical.
- A full-power ball aimed straight at a rail from 5 mm away, and one at another ball from 1 mm away, bounce (the tunnelling cases).

**Golden scenarios** (named in `pool_scenarios.dart`; tolerance bands, so retuning inside §3.9's ranges keeps them green):

| Scenario | Holds |
|---|---|
| `slide_to_roll` | centre hit at 2 m/s: rolls from 0.29 s ± 0.01 at 1.43 m/s ± 0.01 |
| `straight_in` | object ball 0.5 m from a corner pocket, cue 0.4 m behind on the line: pocketed, at soft, medium and full power |
| `stop_shot` | 6 cm gap, centre hit: the cue ball ends within 5 cm of the contact point |
| `follow` / `draw` | 30 cm gap, `b = ±0.4`: the cue ball ends at least 30 cm past / at least 10 cm behind the contact point |
| `half_ball_roll` | rolling half-ball hit: the cue ball leaves at 30–38°, the object ball at 26–30° the other way |
| `half_ball_stun` | the cue ball leaves at 52–62° |
| `rail_square` | a rolling ball square on returns at 0.55–0.72 of its speed |
| `bank_45` | no side: leaves at 38–46°; running side: at least 8° wider; reverse side: at least 12° narrower |
| `side_pocket_thin` | a ball along the rail past the middle pocket is not pocketed |
| `jaw_rattle` | a firm ball into a corner's far point comes back out; the same ball soft drops |
| `squirt` | full right side: the cue ball's path leaves the aim by 0.5–2° to the left |
| `break` | full power, centre: at least 4 object balls reach a cushion, the shot lasts 4–12 s, the recording is under 4 KB |

**The fixture** (`supabase/functions/pool-shot/fixtures/shots.json`): the twelve scenarios' inputs, tables and recordings, plus the table's geometry in u, written by the Dart engine. A Dart test proves the engine still produces it byte for byte; Deno tests prove the server decodes every recording, accepts each as sane, and holds the same geometry. Rules tests use hand-built event lists, so they do not move when the physics is tuned.

## 13. Left to the builder

Exact easing and durations inside the targets above; how the band on a ball is painted (painter first; a shader only if the painter cannot hold 60 fps); the loupe's exact size; the cron minute; the hub scene's composition (shown to the owner as a picture).

## 14. Owner decisions (each has a recommendation; the plan builds the recommendation)

1. **Portrait table (recommended) or a landscape screen.** Portrait keeps the game inside the app's portrait shell and one-handed; landscape would make the balls about 20% larger on a modern phone and 30% at 320 wide, at the cost of unlocking rotation for one route and re-laying the shell for it.
2. **How much the aim line shows.** Recommended: the full line (ghost ball, object ball's start, cue ball's path after contact), with a switch to hide it. Less guidance is more "real" and harder.
3. **The name.** Recommended: "Pool", with "8-ball" in the tagline.
