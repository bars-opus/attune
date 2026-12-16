# Truth or Dare: the envelope game — design

**Date:** 2026-12-13 · **Owner decisions:** 2026-12-13 conversation · **Supersedes:** `lib/architecture/TRUTH_OR_DARE.md` v1.1 wherever they conflict (random type, face-down card flip, the private skip, who goes first).

## Why

The owner played the shipped Truth or Dare and found it is not the game they meant. The game's own artwork is two sealed envelopes (a blue one sealed "T", a red one sealed "D"); the game should be played with them. The shipped build instead deals a random Truth or Dare behind one face-down card that flips. Truth or Dare is rebuilt first and completely; once accepted, its pattern (a game that looks like its art, plays as the owner describes, with thoughtful motion) is applied to every other game. So this round must be done properly: the owner's words were "we are fixing things, don't repeat this mistake".

## The game, as the owner decided it

1. Partner A invites (invite screen as shipped 2026-12-12). Partner B accepts.
2. **The partner who accepted plays round 1.** Turns then alternate for 10 rounds (B, A, B, A …). Tones, the question bank and custom questions are unchanged.
3. **A turn:** the turn player sees two sealed envelopes, Truth and Dare, side by side, and **chooses one**. The chosen envelope comes forward, its seal cracks, the flap opens and a paper slides out and unfolds, showing the question (Truth) or the dare (Dare). There is no random type any more.
4. **Truth:** the player types an answer (as today: 1–200 chars shown, safety check and "stored in your game history" disclosure unchanged) and sends it. The partner reads it, then moves the game on (as today: the reader's Next round).
5. **Dare:** the player does the dare and taps **Done**. The partner must confirm: **Yes, they did it** or **Not yet**. Until the partner confirms, the dare is not done and the next round cannot start.
6. **The watching partner sees the turn live:** "Ama is choosing…" with the two envelopes, then the same envelope coming forward and opening to the same paper the moment the player picks, then the wait for the answer (Truth) or the Done (Dare).
7. **Removed:** the random 50/50 type, the face-down card flip, and the one private "swap this dare for a truth" skip.

## Decisions I made (owner can overrule)

- **Not yet:** the dare stays open. The player sees "Ama hasn't confirmed it yet" under the dare and can tap Done again. The partner sees the same Yes / Not yet when Done comes again. No limit, no penalty.
- **After Yes, they did it:** one tap completes the round and moves the game on (it plays the part of the truth's "Next round" — the confirmer has just seen it done and is the next player, straight to their envelopes). There is **no round result screen for a dare**: the player who did it sees a short "Ama confirmed your dare" moment (about 1.5 s, or until tapped), then the next turn's waiting screen. After round 10, both go to the end screen.
- **The watcher animates when the saved round arrives** (builder check, my call): the pick reaches the watcher as the round row over realtime, a beat after the player's tap. No separate "picked" signal, which could show an envelope opening for a save that then fails (anti-goal: screens disagreeing).
- **A late arrival sees no replay.** The opening animation plays for whoever is on the screen when the pick happens (player and watcher). Anyone who opens the game later, or comes back to it, sees the paper already out.
- **The tap is instant.** The envelope starts moving on tap; choosing the question and saving the round run while it moves. The seal holds (a small wobble) until the question is in, then the paper comes out. If the save fails, the envelope settles back into place beside the other, and a failure line with Try again appears; nothing is saved.

## How it is built (one approach)

Rebuild the turn in place on the existing `game_sessions` / `game_session_rounds` tables, the existing question selection (catalogue + partner's shared custom prompts) and the existing realtime round stream. A separate "v2" game is not worth it: the app is pre-launch and server and app ship together (no older builds to keep working).

### Server (Supabase migrations; local `attune_spec3a` only, owner deploys)

- **Turn order:** round N's turn player is the **non-initiator** on odd rounds and the initiator on even rounds. Enforced on the server, not only in the app.
- **Round creation is guarded.** Today the turn player's phone inserts the round row directly. A BEFORE INSERT check (or an RPC replacing the insert — builder's choice) refuses a Truth or Dare round unless: the caller is a member; the session is `active`; `round_number = current_round`; no round exists yet for that number; `active_partner_id` is the turn player above and is the caller; `chosen_type` is `truth` or `dare`.
- **Dare state:** new nullable columns on `game_session_rounds`: `dare_done_at`, `dare_confirmed_at`, `dare_not_yet_at`. New RPCs:
  - `mark_truth_or_dare_dare_done(p_round_id)`: turn player only, dare rounds only, open rounds only; sets `dare_done_at`, clears `dare_not_yet_at`. Idempotent.
  - `confirm_truth_or_dare_dare(p_round_id, p_did_it boolean)`: the other partner only, only while `dare_done_at` is set. Yes: sets `dare_confirmed_at`, completes the round (`both_answered`, `revealed_at`) and advances the session (as the reader's Next round does today, including completing the session after round 10). Not yet: clears `dare_done_at`, sets `dare_not_yet_at`. Idempotent per state.
  - `submit_truth_or_dare_answer` refuses dare rounds (code `DARE_NEEDS_CONFIRM`), so the old "completed" answer can no longer end a dare.
- **Turn state for the chat card and the landing page** (`session_game_round_state`): "Your turn" for the turn player from the moment the round is theirs, before a round row exists; a dare waiting on confirmation reads as the confirmer's turn ("Confirm the dare"), the doer's as waiting.
- **The chat card side** follows the rule fixed in `20270113100000` (with whoever acted last). Marking Done and confirming are actions and move the card accordingly.
- **Pushes:** Done tells the partner "Ama did a dare — confirm it"; Not yet tells the player. Wording to the existing game-push rules (no question text in pushes).
- **Truth or Dare's rows are server-written only (builder check, my call).** Today `authenticated` has plain UPDATE on `game_sessions` and `game_session_rounds`, so a phone could bump `current_round`, set `both_answered` or write `dare_confirmed_at` and end a dare without the partner's Yes. Guard triggers, **scoped to `game_type = 'truth_or_dare'` rows only**, refuse client UPDATEs of those rows' state columns; the moves go through RPCs: the truth's Next round (`advance_truth_or_dare_round`, the reader only, only after the round is complete; completes the session after round 10), leaving/ending the game, and accept. Every other game's rows and write paths are untouched (they share the tables; regression outside this game is a non-goal).
- **Skip:** stop using `increment_skip_count` and `skips_used_*`. The columns and function stay (non-goal to drop them now).

### App (Flutter, `lib/features/games/truth_or_dare`)

- **Envelope scene** (new widget): two envelopes drawn with the same painting as the game's artwork (`truth_or_dare_artwork.dart` `_EnvelopesPainter` — extract the single envelope with its seal so both use one painter), each an accessible button ("Truth" / "Dare", hint "Opens a truth question"). One controller drives the sequence for both player and watcher.
- **Motion** (all times are targets, tune on device):
  - idle: both envelopes drift ±4 px on a slow 3 s loop, out of phase;
  - pick: the other envelope slides off and fades (250 ms); the chosen one moves to the centre and grows to ~1.35× (400 ms, ease-out);
  - seal: cracks with a scale pulse (150 ms), medium haptic and a soft sound (the game's existing sound service);
  - flap opens (3D tilt about its top edge, 300 ms);
  - paper slides up out of the envelope (450 ms, slight overshoot), the envelope sinks and fades, the paper unfolds to the full card (300 ms) and the answer field or Done appears under it.
  - Reduce Motion: no drift, no flight; the chosen envelope cross-fades to the paper (200 ms). Haptic still fires.
- **Turn screens** replace `card_flip_screen.dart`, `truth_reveal_screen.dart`, `dare_reveal_screen.dart` and `partner_watching_screen.dart` with: the player's turn (envelopes → paper → answer / Done / "not confirmed yet" line) and the watcher's turn (envelopes with "Ama is choosing…" → same opening → waiting for the answer / Yes, they did it + Not yet). Both stay inside the session router as today (no navigation per state). The paper is the card the round's text sits on: question, "TRUTH" / "DARE" label in the envelope's colour, and for a partner's custom prompt the existing "from Ama" credit.
- **Results and end:** the truth result screen stays (the reader's Next round, now through the advance RPC). A confirmed dare has no result screen (see the confirm decision); the end screen lists it as "Ama did the dare". End screen tallies unchanged except no skip anything.
- **Removed from the app:** the skip/swap UI and calls, the random type, the card flip.
- **Kept:** the invite screen, settings and leave, how-to-play (its text updated to the new rules), tones, custom prompts, history, the write-gate / re-read patterns of the current screens (a write that lands re-reads; a failed re-read shows the error with Try again).

## Goals

- The game plays exactly as the owner described, on two phones, live.
- Every server rule is enforced on the server (turn order, who may confirm, a dare cannot end itself).
- The motion is calm and readable, and holds still under Reduce Motion.
- Fits 320×568 at 1.3× text and iPad, as every game screen must; readable in the app's light theme (existing fit/ink tests).

## Non-goals

- The other games (they follow once this is accepted).
- New questions or tones; changing the question selection.
- Dropping the old skip columns, or migrating finished games' history.
- Photo/video proof for dares.

## Anti-goals (a failure even if it "works")

- Any path where a dare ends without the partner's Yes.
- The watcher's screen and the player's screen disagreeing about which envelope was picked or what the paper says.
- A second round created for the same number (double taps, both phones, retries).
- Animation that blocks: a tap that waits on the network before anything moves; a spinner in place of the envelope.

## Left to the builder

- RPC vs guarded insert for round creation; exact column names; the push copy within the push rules.
- Exact easing curves and durations within the targets above; the paper's typography (match the game's existing card text styles).
- How the extracted envelope painter is parameterised (flap angle, seal state, colour).
- Test split, following the repo: SQL contract tests in `supabase/tests`, widget tests with the games' fit/ink/golden helpers.
