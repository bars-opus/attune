# This or That: all at once — design

Date: 2026-12-13. Owner decision: approach A ("all at once").

## Why

This or That stalls. Each round is a handshake: you answer, wait for your
partner, see the reveal, wait for whoever's turn it is to choose the next
question, then answer again. That is up to 30 waits on each other in a
10-round game. When one partner is busy, the game freezes after one
question and the other is sent back to chat.

Nothing in the game needs that handshake. Neither partner's answer
depends on the other's, and the 10 questions are already dealt when the
invitation is accepted.

## What it becomes

Each partner answers all 10 questions in one sitting, at their own pace,
then locks them in. When both have locked in, the reveal opens for both:
a reel that turns over each question's pair of cards one after the other,
with the match count rolling up, then the existing end screen.

```
Invite → accept (10 questions dealt, as today)
  │
  ├─ You: Q1 … Q10 → Lock in my answers → waiting ("Ama has answered 6 of 10")
  └─ Ama: Q1 … Q10 → Lock in my answers ─┐
                                          ▼
                   Both locked in → "Reveal ready" for both
                                          ▼
                   Reveal reel: Q1 … Q10, a pair of cards each
                                          ▼
                   End screen (score, most interesting pick)
```

## Goals

- No waiting on the partner between questions. One wait in the whole
  game, after you lock in.
- The reveal is the highlight: all ten pairs, turned over in order.
- A partner's answers stay private until both have locked in.
- Every pick is shown on the playing card (owner 2026-12-13).

## Non-goals

- Changing the question deck: how many questions, how they are picked,
  the up-to-3 shared custom questions, the tones and intimate consent all
  stay as they are.
- Changing invitations, the end screen's content, history or the recap.
- Live, synced play: each partner watches the reveal on their own phone,
  at their own pace.

## Anti-goals (a failure even if it works)

- Any way to see even one of the partner's answers before both have
  locked in: on screen, in a push, in the chat card, or readable through
  the API.
- Losing answers when the app is closed partway through the ten.
- A game that looks stuck: the waiting partner must always see that the
  other is progressing ("6 of 10"), or be able to nudge them.

## Decisions

Owner:
- All at once (approach A), not answer-ahead with per-question reveals.

Mine (correct me if wrong):
1. **Answering.** One question at a time on the pick cards. Tapping a card
   picks it and moves on to the next question after a short beat. A
   "Previous" control goes back to change an earlier answer. After
   question 10 comes a short review: all ten picks as small cards, each
   tappable to change, and one button, "Lock in my answers".
2. **Saved as you go.** Each pick is saved to the server as it is made
   (offline picks are queued and retried, as today), so closing the app
   loses nothing. Reopening resumes at the first unanswered question, or
   at the review if all ten are answered.
3. **Locking in is final.** After lock-in your answers cannot change. Why:
   the reveal fires the moment the second partner locks in, so there is
   no window in which a change could matter, and "Change my pick" would
   only create races. The review step is the place to change your mind.
4. **The partner's progress is visible, their answers are not.** The
   waiting screen and the chat card say "Ama has answered 6 of 10" or
   "Ama has locked in". A count reveals nothing about the choices.
5. **The reveal reel.** One question per screen: the question, YOU and the
   partner's card turning over (the reveal's current card row and turn),
   and a running "4 matches so far". Next moves on; a match still bursts
   and plays the match sound. "Skip to our result" jumps to the end
   screen. Opening the reveal again later starts at the first question,
   with the celebration effects off, as rounds looked back on are today.
6. **Expiry.** The 48-hour invitation window stays. Once active, the game
   gets 72 hours for both to lock in, counted from acceptance. This
   replaces the 24-hour per-round window and the post-reveal 24-hour
   window. A game finished by the second lock-in is `completed` and
   never expires, watched or not.
7. **Pushes.** They follow the owner's neutral game-push rule
   (`20261214100500_game_push_neutral_copy.sql`): lock screens are seen
   by whoever holds the phone, so no push names the partner or says what
   they did. The new events reuse the existing neutral kinds and text:
   - your partner locks in and you have not → the existing `turn` push
     ("Your move");
   - the second lock-in finishes the game → the existing `ended` push, to
     both;
   - no push per answer.
   The nudge stays: available two hours after you locked in, at most once
   every four hours, and only while the partner has not locked in.
8. **When the game is finished.** The second lock-in completes the game
   on the server, in the same transaction that reveals the answers: the
   status becomes `completed`, the match count and the most interesting
   pick are worked out (by today's rules), and the game joins history.
   So a finished-but-unwatched game never blocks a new one (the
   one-open-game rule) and never needs an expiry. What is per person is
   whether you have **watched** the reveal: the server keeps, for each
   partner, when they first opened it, so the chat card, the hub and a
   second phone agree.
   - The first opening plays the reveal with its celebration (the match
     bursts and sounds, then the end screen's celebration), whether or
     not that partner was on screen when the game finished. The game's
     own end-of-game celebration therefore keys off "first time this
     player opens the reveal", not off seeing the status change.
   - Later openings play with the celebration off.
9. **The chat card.** "Your turn · 4 of 10" while you are answering;
   "Waiting for your partner's answers · 6 of 10" after you lock in
   (with the partner's name in the app, as the card does today);
   "Reveal ready" once the game is finished and you have not watched the
   reveal; the finished card once you have. It resurfaces (moves down in
   the chat) on lock-in and on finishing, not on every answer.
10. **Removed.** The between-rounds "choose the next question" step: its
   screen, its RPC, and the alternating-chooser rule from migration
   `20270113100300` (not yet deployed; the new migration supersedes it).
   The per-round waiting screen goes; the waiting screen after lock-in
   replaces it. The "Previous round / Next round" navigation in the
   reveal becomes the reel's Next.
11. **Games already in play.** The app has not launched, so there are no
    older app versions to support. A game already active when this ships
    keeps its dealt questions and any answers already saved, and carries
    on under the new rules (nobody has locked in yet).

## Constraints

- Answers live only in the private `this_or_that_round_answers` table
  until the reveal; the server copies them onto the readable rounds only
  when both partners have locked in, in one transaction, under the
  session row's lock (so two lock-ins at once reveal exactly once).
- The server, not the app, decides: who may answer, that all ten are
  answered before a lock-in is accepted, that a locked-in player cannot
  answer again, and when the reveal happens.
- Chapter gating: replace the body of a gated function's `__ungated`
  variant; never replace a gated function under its public name.
- Riverpod, GoRouter, Supabase, the games shell (GameScaffold, round
  counter, buttons, coach), and the playing card (`ThisOrThatCard`,
  `ThisOrThatCardRow`, `ThisOrThatPickCards`) are reused; no second
  versions.
- Copy follows the app's wording rules: the partner's name when known,
  "your partner" otherwise, never "Partner"; full sentences.
- Accessibility: every card readable by a screen reader with whose pick
  it is; large text fits; reduce motion shows everything at rest.

## Approaches considered

- **A. All at once** (chosen by the owner): answer all ten, lock in, one
  reveal when both are done. Simple to understand and to build; the
  reveal becomes one strong moment; one wait instead of ten. Loses the
  "why did you pick that?" after each question when sitting together.
- **B. Answer ahead**: answer at your own pace, each question's reveal
  unlocks once both have answered it. Keeps the per-question moment when
  together, but keeps two places in the game, and the reveal is
  piecemeal.
- **C. Today's handshake**: rejected; it is what stalls.

## Left to the builder

- Where lock-in is stored (a column per player on the session, or a small
  table), and the exact shape of the state the app reads.
- Whether the reveal reel is the existing reveal screen driven by an
  index, or a new screen around the same card row.
- The exact beat between picking and moving on, and the transitions.
- How the existing round-state and whose-move functions change, as long
  as the chat card, the hub's "In play" row and pushes all read the same
  state.
- Test strategy, following the repo's: SQL contract tests on the local
  database, widget tests and screenshots for the screens.

## Also update

- `lib/architecture/THIS_OR_THAT.md`: flow (§2), lifecycle and timeouts
  (§3), screens (§4.5–4.8), edge cases (§9), notifications (§10).
- The user manual's This or That topics and How to play.
- The game coach's steps on the question screen.
