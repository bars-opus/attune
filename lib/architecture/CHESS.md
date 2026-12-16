# ATTUNE — CHESS (as built)

**Status:** Built 2026-12-14/15 on `main`, uncommitted, not deployed. This
document describes what was built, not what was planned; where the plan and
this differ, this is right.

**Reads with:** `docs/superpowers/plans/2026-12-14-chess.md` (the plan, its
Decisions and its Phase notes), `GAMES.md` §5 (session contracts),
`SNAKES_AND_LADDERS_SPEC.md` (the template chess follows for shape),
`CONTEXT.md`.

**Where it lives:**

| Part | Files |
|---|---|
| Dart engine (pure, no Flutter widgets) | `lib/features/games/chess/engine/` |
| App | `lib/features/games/chess/` (definition, models, service, domain, screens, widgets) |
| Schema and SQL referee | `supabase/migrations/20270113100800_chess_schema_and_sessions.sql`, `…100810_chess_moves_referee.sql`, `…100820_chess_resign_and_draws.sql` |
| Edge function | `supabase/functions/chess-move/` (`index.ts`, `handler.ts`, `rules.ts`, tests, `fixtures/`) |
| SQL tests | `supabase/tests/chess_sessions_contracts.sql`, `chess_moves_contracts.sql`, `chess_draws_contracts.sql`, `chess_move_concurrent_test.sh` |
| Dart tests | `test/features/games/chess/` (engine under `engine/`, goldens under `goldens/`) |
| Sounds | `assets/sounds/game_chess_{move,capture,castle,check}.wav`, made by `tool/generate_chess_sounds.dart` |
| Manual | `lib/app/documentations/user_manual/data/chess_docs.dart` |

---

## 1. Why this game exists

Chess is the sixth launch game and the second Arcade game with a real
board after Snakes and Ladders. It asks nothing of the couple to disclose.
It is a whole game of chess, played one move at a time over hours or days,
that teaches a beginner as they play: touch a piece and the board shows
where it can go, and a move that is not allowed says why.

## 2. The decisions, as built

1. **Two engines.** A hand-written Dart engine in the app (legal moves,
   check, verdict, position key, perft, and why a move is not allowed) and
   `chess.js` 1.4.0 (BSD-2-Clause, no dependencies, pinned exactly as
   `npm:chess.js@1.4.0`) on the server. The server is the referee; the app
   never sends a move its own engine does not allow.
2. **Agreement.** `supabase/functions/chess-move/fixtures/positions.json`
   (481 positions, 7 games) is generated from chess.js. `rules.test.ts`
   rebuilds it in memory and compares; `test/features/games/chess/engine/
   chess_agreement_test.dart` holds the Dart engine to every entry (legal
   moves, check, verdict, position key). See §9.
3. **Draws are automatic.** No claim button. Threefold repetition ends the
   game when the third occurrence is reached; the move rule is FIDE's
   automatic one, 150 half-moves (75 moves each) with no capture and no
   pawn move (`chess_move_rule_halfmoves()` = 150). Checkmate on the same
   move wins over any draw.
4. **Insufficient material** is chess.js's rule, on both sides.
5. **Position key:** FEN fields 1–3 plus the en passant square only when a
   legal en passant capture exists, else `-`. Same in Dart, in `rules.ts`,
   and checked by the SQL writer against `fen_after`.
6. **Who is White.** Whoever accepts the invitation, every game: the
   member who did not create it. White moves first, so the person who
   accepts goes first, as in the other games (owner 2026-12-15,
   `20270113100830`; before it, the inviter was White in a couple's first
   game and the colours then swapped by the last completed game). Decided in
   `chess_create_session`.
7. **Leaving.** The inviter cancels, the invitee answers Not now
   (`chess_end_session(…, 'invited')`). A game with `chess_ply < 2` can be
   ended with no result (`chess_end_session(…, 'active')`); from ply 2 that
   answers `RESIGN_INSTEAD` and the only ways out are `chess_resign` (the
   partner wins) and an agreed draw. The app shows End game or Resign in the
   gear's settings accordingly.
8. **Lapse.** An invitation lapses after 48 hours (`invite_expired`). An
   active game with no move for `chess_inactivity()` = 14 days is abandoned
   (`inactivity`), no winner. Swept lazily (create, the active read, every
   write), hourly by cron (`expire-chess-sessions`, `31 * * * *`), and at once
   by the edge function through `chess_lapse_session` when a move is sent to
   a lapsed game. Reads never write.
9. **Draw offers.** Either player, while active; one open offer; after an
   offer, two half-moves before the next (`DRAW_OFFER_TOO_SOON`); an offer
   carries the ply it was made on, and a different ply answers `STALE_MOVE`.
   A move by the partner declines it; a move by the offerer leaves it open.
10. **Pieces drawn in code** (`chess_piece_painter.dart`); the board frame is
    the shared `GameBoardFrame` lifted from Snakes.
11. **Touch:** tap a piece, then a square. No drag.
12. **Colour:** `GameColors.chess = 0xFF0E8F9E`; light squares `0xFFF3F6F6`,
    dark `0xFF7FBFC7`.
13. **"Show where pieces can go"**: the game's settings tab, on by default,
    per phone (`games.chess.show_moves`). It is visual only: the reasons and
    the screen reader's "Move knight to f3" labels stay when it is off.
14. **Data model:** the head of the game on `game_sessions` (`chess_*`), the
    move list in `chess_moves`, which no client role can read or write.
15. **Not built:** drag, take-back, hints or an engine, clocks, a Remind
    button, chess in the data export.

## 3. Data model

### 3.1 `game_sessions` columns (NULL / 0 for every other game)

| Column | Meaning |
|---|---|
| `chess_white_user_id uuid` | White. FK `auth.users` ON DELETE SET NULL. |
| `chess_fen text` | The position now (chess.js's FEN). |
| `chess_ply integer NOT NULL DEFAULT 0` | Half-moves played. |
| `chess_result text` | `white` / `black` / `draw` (CHECK). |
| `chess_result_reason text` | `checkmate`, `resignation`, `stalemate`, `agreement`, `repetition`, `seventy_five_moves`, `insufficient_material` (CHECK). |
| `chess_draw_offered_by uuid` | The open offer's maker, else NULL. |
| `chess_draw_offer_ply integer` | The ply of the last offer (kept after it closes, for the two-ply wait). |

`game_sessions_chess_result_shape`: a completed chess game has a result and
a reason, and has a winner exactly when it is not a draw. Shared columns
used as every game uses them: `status`, `current_turn_user_id`,
`winner_user_id`, `abandon_reason` (`invite_expired`, `inactivity`,
`user_initiated`), `started_at`, `completed_at`; `current_round` =
`chess_ply / 2 + 1`, `total_rounds_completed` = `chess_ply`.

### 3.2 `public.chess_moves`

`(session_id uuid FK game_sessions ON DELETE CASCADE, ply integer >= 1,
user_id uuid, uci text CHECK '^[a-h][1-8][a-h][1-8][qrbn]?$', san text 2–10
chars, fen_after text, position_key text, created_at timestamptz)`, primary
key `(session_id, ply)`, index `(session_id, position_key)`. RLS on, no
policy. Every privilege revoked from PUBLIC, anon, authenticated and
service_role; service_role then gets SELECT and INSERT only. A move is never
edited or deleted except by the session's cascade.

### 3.3 Restated objects (from the live definitions, `'chess'` added)

`game_invite_type_allowed`, `game_invite_create` (delegates chess to
`chess_create_session`), `game_invite_accept` (delegates chess to
`chess_accept_session`), `abandon_session_game` (a no-op for chess),
`increment_skip_count` (refuses chess, 22023 `skip_unavailable`),
`game_queue_turn_push` (chess in its games list), and the policies
`game_sessions_relationship_members_insert/_update`,
`game_rounds_relationship_members_insert/_update/_delete`. Each diff is in
its migration's header.

### 3.4 Not touched, and why

`abandon_session_games_on_relationship_change` already ends chess when a
couple pauses, ends or is archived (it names only the three games it
spares). `notify_game_invite` and `post_game_message` (the chat card) fire
for the chess insert. `game_type_display_name` falls back to `Chess`.
`game_invite_decline` can still withdraw or decline a chess invitation
(acts only on `invited`; accepted limit).

## 4. Functions and grants

All SECURITY DEFINER unless marked. "auth" = `authenticated` may execute;
PUBLIC and anon may not.

| Function | Who may execute | Answers |
|---|---|---|
| `chess_create_session(p_relationship_id uuid, p_idempotency_key text)` | auth | `{session_id, existing}` or `chess_error`. Key 1–200 chars; key table + couple and key advisory locks (Snakes' shape); one open game per couple and type (unique index); `RATE_LIMITED` once the couple has created 5 games (of any kind) in the last hour. Sweeps the couple first. |
| `chess_accept_session(p_session_id uuid)` | auth | `{ok, existing}`. Invitee only; a lapsed invitation is abandoned `invite_expired` and answers `SESSION_EXPIRED`. Sets status only; trigger `chess_session_starts` sets the turn to White and `started_at`. |
| `chess_end_session(p_session_id uuid, p_expected_status text)` | auth | `{ok, existing}`; `STATE_CHANGED` when the status moved on; `RESIGN_INSTEAD` for `active` at ply ≥ 2. |
| `get_chess_state(p_session_id uuid)` | auth | The game: `session_id, relationship_id, status, abandon_reason, initiator_id, user_a, user_b, white_user_id, black_user_id, fen, ply, current_turn_user_id, result, result_reason, winner_user_id, draw_offered_by, draw_offer_ply, created_at, started_at, completed_at, last_move_at, moves[{ply,user_id,uci,san,fen_after}]`. Member and `relationship_chat_open` required (a closed chapter is answered as a stranger). Reads only. |
| `get_active_chess_session(p_relationship_id uuid)` | auth | Sweeps the couple, then `get_chess_state` of the open game, or `{session_id: null}`. |
| `chess_resign(p_session_id uuid)` | auth | `{ok}`; `STATE_CHANGED` at ply < 2. |
| `chess_offer_draw(p_session_id uuid, p_ply integer)` | auth | `{ok, existing}`; `STALE_MOVE`, `DRAW_OFFER_OPEN`, `DRAW_OFFER_TOO_SOON`. |
| `chess_answer_draw(p_session_id uuid, p_accept boolean)` | auth | `{ok}`; `NO_DRAW_OFFER`. |
| `chess_error(p_code text)` | auth (plain SQL) | `{error: true, code, message}`, fixed sentences. |
| `chess_move_context(session, actor, expected_ply, uci)` | service_role only | STABLE, reads only: `{ok, existing: false, fen}`, a stored move's reply (`existing: true`), or an error. |
| `chess_apply_move(session, actor, expected_ply, uci, san, fen_after, position_key, outcome)` | service_role only | The move writer (§6). Reply `{ok, existing, ply, uci, san, fen, current_turn_user_id, status, result, result_reason, winner_user_id}`. |
| `chess_lapse_session(p_session_id uuid)` | service_role only | Abandons that game (`inactivity`) when it is active and lapsed; answers whether it did. |
| `chess_move_rule_halfmoves()` | service_role (plain SQL, IMMUTABLE) | 150. |
| `expire_chess_sessions()` | service_role (cron runs it as owner) | Count abandoned. |
| `chess_move_reply`, `expire_chess_for_relationship`, `chess_session_starts` (trigger), `move_game_card_for_chess` (trigger), `chess_start_fen()`, `chess_start_key()`, `chess_inactivity()` | owner only | Internal. |

The checks, in order, in the context and again in the writer under the row
lock: 1 `INVALID_INPUT`; 2 `NOT_FOUND`; 3 `FORBIDDEN` (not user_a/user_b);
4 the same move already stored at `expected_ply + 1` by the actor →
`existing: true` (even after the game ended); 5 `SESSION_EXPIRED` (couple not
active or chat archived); 6 `GAME_OVER` (completed) / `SESSION_EXPIRED` (not
active); 7 `SESSION_EXPIRED` when lapsed (the writer abandons first);
8 `STALE_MOVE` (`chess_ply <> expected_ply`); 9 `NOT_YOUR_TURN`. The writer
then refuses (`INVALID_INPUT`) a `fen_after` that is not a strict six-field
FEN (≤ 100 chars) or does not change the side to move, an outcome outside
NULL/checkmate/stalemate/insufficient_material, a SAN outside 2–10 chars,
and a `position_key` that is not `fen_after`'s fields 1–3 plus `-` or its
own en passant field. Resign, offer and answer make checks 2, 3, 5, 6 and 7.

The end, first match: outcome checkmate → the mover wins (colour from
`chess_fen`'s side to move); stalemate / insufficient_material → draw;
`fen_after` halfmove ≥ 150 → draw `seventy_five_moves`; this key seen ≥ 3
times in the session (counting the start position once when it is
`chess_start_key()`) → draw `repetition`.

## 5. The edge function `chess-move`

`POST`, `verify_jwt = true` (`supabase/config.toml`), plus `requireUser`.
The actor is always the token's user; any id in the body is ignored.

Request body (≤ 1024 bytes, read with a hard cap whatever Content-Length
says): `{session_id: uuid, from: "e2", to: "e4", promotion?: "q"|"r"|"b"|"n"
(null = absent), ply: integer 0–10000}`. Order: 405 for another method →
`INVALID_INPUT` (200) for a bad body → 401 `UNAUTHORIZED` → context.

Flow: `chess_move_context` → on `SESSION_EXPIRED`, `chess_lapse_session` (a
failure is logged by name only and the answer kept) → an error or
`existing: true` is returned as it is → `judgeMove(fen, proposal)` with
chess.js; not legal → `ILLEGAL_MOVE` → `chess_apply_move` → its reply.
Every RPC is aborted after 5 s; a thrown error answers 500 `{error: true,
code: "INTERNAL_ERROR"}`. Logs: one line, `chess_move_failed <error name>`
or `chess_lapse_failed <error name>`; never the body, a FEN, a move or an
id (tested).

App side: `ChessService.sendMove` (30 s), resends the same move once on
`INTERNAL_ERROR` (idempotent), re-reads on `STALE_MOVE` / `NOT_YOUR_TURN`,
and shows only `ChessStrings` sentences, never the server's text.

## 6. Error codes

`UNAUTHORIZED`, `INVALID_INPUT`, `NOT_FOUND`, `FORBIDDEN`, `RATE_LIMITED`
(create only), `SESSION_EXPIRED`, `GAME_OVER`, `NOT_YOUR_TURN`,
`STALE_MOVE`, `ILLEGAL_MOVE` (edge function), `STATE_CHANGED`,
`RESIGN_INSTEAD`, `NO_DRAW_OFFER`, `DRAW_OFFER_OPEN`,
`DRAW_OFFER_TOO_SOON`, `INTERNAL_ERROR` (edge function),
`METHOD_NOT_ALLOWED` (edge function, 405). The app's sentence for each is
`ChessStrings.serverRefusal(code)`; `INVALID_INPUT`, `INTERNAL_ERROR` and
anything unknown read "Something went wrong. Please try again."

## 7. Lock order and time bounds

Every write takes the session's `game_sessions` row first (`FOR UPDATE`,
20261213100020), then anything else: the relationship and moves are plain
reads; then the `chess_moves` insert (its trigger moves the chat card), the
one session UPDATE (its triggers queue pushes), then the push functions,
which take the session row already held. `chess_create_session` takes the
couple's and the key's advisory locks first, as Snakes' create. Refused
writes write nothing, except a lapsed game's abandonment.

`lock_timeout = '3s'` on create, accept, end, resign, offer, answer, the
writer and the lapse (55P03 instead of waiting; the edge function answers
`INTERNAL_ERROR` and the app resends idempotently). `statement_timeout` is
not set (a function's SET of it does not bound its caller). No rate limit on
moves: a call cannot change anything out of turn.

## 8. Pushes

Only the platform's neutral pushes: "Your move" / "A game is waiting for
you.", "Game finished", and the generic invite and joined pushes. No push
names the partner, the game, a move or a result (pinned by
`chess_moves_contracts.sql`).

- A move (service role, so the session trigger tells nobody): the writer
  calls `game_cancel_turn_push(session, actor)` then
  `game_queue_turn_push(session, partner, 'turn' | 'ended')`, inside
  `BEGIN … EXCEPTION WHEN OTHERS THEN RAISE WARNING` (SQLSTATE only): a push
  that cannot be queued never loses a move.
- Resign and an agreed draw (a member's write): `game_push_on_session_change`
  queues exactly one 'ended' for the partner and cancels the caller's.
- A draw offer queues 'turn' ("Your move") for the partner itself, wrapped
  the same way; a decline queues nothing and cancels the decliner's pending
  'turn' when it is not their move.
- Accept: the generic trigger tells the inviter ('joined').
- The lapse and the sweep send nothing.
- The chat card moves to whoever moved (trigger `move_game_card_for_chess`).

## 9. The agreement fixtures

`fixtures/generate.ts` builds `positions.json` from `rules.ts` (so from
chess.js): every FEN named in the Dart engine's tests under its test's name,
plus plies 5, 10, …, 120 of 20 seeded random games (mulberry32, seed
20261214), plus 7 named games with their keys and final verdicts. The file
records `library: "chess.js@1.4.0"`. Never edit it by hand.

Regenerate (from `supabase/functions/chess-move`):

```
deno run --allow-write fixtures/generate.ts
deno test --allow-read
flutter test test/features/games/chess/engine/chess_agreement_test.dart
```

The generator is deterministic: regenerating with the same chess.js gives a
byte-identical file.

## 10. Upgrading chess.js

1. Change the pin in `rules.ts` (`npm:chess.js@<new>`), `LIBRARY` in
   `fixtures/generate.ts`, and the `library` assertion in `rules.test.ts`.
   Pin exactly; never a range.
2. Regenerate `positions.json` (§9).
3. Run both suites: `deno test --allow-read` and the Dart agreement test,
   plus `flutter test test/features/games/chess/engine` and the deep perft
   (`--dart-define=CHESS_DEEP=true …/chess_perft_deep_test.dart`). If the
   Dart side disagrees, the library changed a rule: decide which is right
   before shipping either.
4. Check that the SAN length (2–10), the FEN shape and the position key
   still pass `chess_apply_move`'s argument checks (§4); run
   `chess_moves_contracts.sql` and the race script on a local database.
5. Redeploy `chess-move`.

## 11. Known limits

- No drag, no take-back, no clock, no Remind button, no chess in the data
  export (Word Hunt attempts are not exported either).
- `game_invite_decline` can still withdraw or decline a chess invitation
  with no result (the app never calls it for chess).
- A lapsed game reads as active until a write, the lobby read, a move sent
  to it, or the hourly sweep ends it (reads never write); the app treats
  `SESSION_EXPIRED` as ended at once.
- A resend after the partner has already replied answers `STALE_MOVE`, not
  `existing: true`; the app re-reads and shows the true game.
- Deleting a winner's auth user directly (not through the app's deletion
  path, which deletes games first) fails the result-shape CHECK.
- A refusal that is news (the partner moved, the game ended) is never a
  failure: the app reads the game again and shows it as it is, however
  often the same news repeats. Only `SESSION_EXPIRED` draws a game the
  server still holds active as ended, for that app run
  (`chessExpiredProvider`).

## Changelog

- 2026-12-15 — Written from the code at the end of the build (plan Task 22).
- 2026-12-15 — Final fix wave: the stuck rule (a refusal seen twice drew
  the game as ended) is gone; only `SESSION_EXPIRED` does that, and the
  unused `chessStuckProvider` was removed.
- 2026-12-15 — Look: the pieces redrawn as one set and the crowned-knight
  scene (straight cyan checks, cream mark). The play screen's board now has
  an entrance (`ChessBoardIntro` in `chess_board.dart`, 1,300 ms), on the
  same pattern as Snakes and Ladders' board landing: the frame settles,
  the squares are laid in a diagonal wave from the viewer's near-left
  corner, the pieces drop where they stand (pawns first, kings last, with a
  gold ring), and the move marks fade in last. Once per opening of the
  screen (started in `didChangeDependencies`), never on a move, a re-read or
  a sheet closing; skipped under Reduce Motion and for a game already over;
  a tap on the board ends it and still counts. A partner's move to replay
  waits for it. Only painting animates: the 64 squares' semantics are whole
  from the first frame.
