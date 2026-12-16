# 36 Questions: answer ahead — design

Date: 2026-12-13. Owner: approved the answer-ahead approach ("yes") after
This or That moved to all at once.

## Intent

36 Questions should never feel stuck because one partner is slower, and it
should keep the one-question-at-a-time reveal that gives the game its
value. 36 Questions is not a quiz: each answer is a short piece of
writing, the chapters get deeper as they go, and the method depends on
taking turns opening up and reading. So the fix is to let a player keep
going, not to hold every answer back for a batch reveal.

## What the code does today (2026-12-13)

- A chapter is one `game_sessions` row with 12 `game_session_rounds`.
  Answers are rows in `thirty_six_question_answers`. The partner can read
  them only once the round has `both_answered` (RLS `answers_partner_read`),
  and `mark_thirty_six_round_complete` sets that flag.
- **Answering ahead already works, but is hidden.**
  - `thirtySixStepFor` (`domain/thirty_six_chapter_state.dart`) opens the
    first round the viewer has not answered (`openRound`), whether or not
    the partner has answered the earlier ones.
  - After answering, though, the player lands on the waiting screen for
    that round. It has no way forward: only "See answers so far" (once
    something is revealed) and the back arrow.
  - Only leaving and opening the game again shows the next question, so
    in practice the game looks like it waits for the partner.
- **Reveals that happen while you are away are never shown one at a time.**
  - The reveal screen shows only for the round this visit is "looking at".
  - A round your partner answers after you have moved on reveals
    silently. You can only find it in "See answers so far", or never see
    it before the chapter completion screen.
- Skips: two per chapter, shared between the partners.
  `replace_thirty_six_question` refuses (`partner_answered`) once the
  partner has answered that round. A skip deletes the skipper's own
  answer and swaps the question.

## Goals

1. After answering, the player can go straight on to their next question,
   without leaving the game.
2. Every revealed question is read on its own reveal screen, once per
   player, in question order, even if it revealed while they were away.
3. The landing page and the chat card say what is waiting, in this order:
   answers to read, then your next question, then waiting for the partner.
4. Pushes stay neutral, and answering several in a row still sends the
   partner one push (already true today: kept, and pinned by a test).

## Non-goals

- No batch or all-at-once reveal, and no lock-in step.
- No change to the chapters, the question choice, the 400-character
  limit, the safety check on answers, removing an answer, the chapter
  completion, reflections, or the invitation for the next chapter.
- No change to the skip budget (two per chapter).

## Anti-goals (a failure even if it works)

- Any way to read a partner's answer to a question before you have
  answered it yourself.
- A reveal the player never sees on its own screen, because it happened
  while they were elsewhere.
- A slow partner made to feel behind. The words count what is waiting
  for them; they never say "{Partner} is 6 ahead".
- A string of pushes to one partner because the other answered five
  questions in a row.

## Approaches considered

- **A. Only add a "Next question" button.** This is the cheapest option.
  But reveals that happen while you are away would still be lost, so it
  fixes the stall and keeps the hidden-reveal gap.
- **B. Answer ahead, plus a reveal queue (chosen).** Adds the "Next
  question" button and records which reveals each player has seen; any
  unseen reveal is shown first, in order.
- **C. All at once per chapter, like This or That.** Rejected: twelve
  pieces of writing all at once turn reading into skimming, and it breaks
  the take-turns-opening-up method the game is built on.

## Design

### Server

- **Record each player's reveal-seen per round.** Either a new table
  `thirty_six_reveals_seen(round_id, user_id, seen_at)` (primary key
  `round_id, user_id`, RLS on, no client access), or a column on a
  per-player row. This is the builder's call; keep it private to the
  player.
- **New `mark_thirty_six_reveal_seen(p_round_id uuid) → boolean`.**
  - SECURITY DEFINER, with `search_path` set.
  - Members only, behind the chapter gate. Follow the `__ungated` body
    pattern if the function is gated, and never replace a gated function
    under its public name.
  - It refuses a round that is not revealed. It returns true only the
    first time.
  - That first time it bumps `game_sessions.state_version`, so the chat
    card and the landing page hear about it. (This is the This or That
    fix of 2026-12-13: a write that touches only private rows never
    reaches anything that listens to `game_sessions`.)
- **The viewer's reveal-seen state reaches the app** through a small
  `thirty_six_play_state(p_session_id)` RPC, or alongside the reads the
  chapter snapshot already makes. Either way it must say, for the viewer
  only, which revealed rounds they have not seen yet.
- **Existing chapters:** a round already revealed before this ships counts
  as seen by both, set by a backfill in the migration. Otherwise every
  couple mid-chapter gets a queue of old reveals.
- **Pushes: no change needed.** `game_push_on_thirty_six_answer` queues a
  turn push for every answer, but `game_queue_turn_push` first cancels the
  recipient's pending push and sends after 60 seconds. So answering several
  in a row ends in one "Your move" push (neutral, never names the partner).
  A contract test pins this.
- **Skips: unchanged.** A question cannot be skipped once the partner has
  answered it. That protects what they wrote: a skip would delete their
  answer.
  - With answering ahead, the faster partner's answers settle those
    questions. That is accepted.
  - The skip control already handles the `partner_answered` refusal. Its
    message must stay kind, for example: "{Partner} has already answered
    this one, so it can't be skipped."

### App

- **`thirtySixStepFor` order, after the existing invitation and ended
  checks:**
  1. The round this visit is looking at (unchanged: its reveal, or its
     waiting screen).
  2. **New:** the first revealed round the viewer has not seen yet, in
     question order → the reveal step for that round. Opening it calls
     `mark_thirty_six_reveal_seen`, once per visit; a failure is ignored
     and the reveal shows again next time.
  3. The chapter is completed, or every round is revealed and seen →
     completion.
  4. The open round (the first the viewer has not answered) → question.
     This includes the introduction or invitation the first time.
  5. Everything answered, something not revealed → waiting (unchanged).
- **Waiting screen:**
  - When the viewer still has an unanswered round, add a primary **"Next
    question"** button that opens it.
  - The partner line keeps today's wording ("{Partner} sees your answer
    once they have answered").
  - With nothing left to answer, the screen is as today.
- **Reveal screen:** "Next" keeps its meaning (go to whatever the router
  says next). When there are more unseen reveals, the label may say
  "Next answer"; otherwise "Next". This is the builder's call.
- **Landing page and chat card labels** (from the existing caption table
  in `thirty_six_chapter_state.dart`):
  - Unseen reveals → status `yourTurn`, caption "Chapter N · n answers to
    read" (1: "1 answer to read").
  - Otherwise, an open question → as today ("Question q of 12").
  - Otherwise, waiting → as today ("All 12 answered").
  - Every round revealed and seen → as today ("Ready to finish").
- **Manual, How to play, and `lib/architecture/36_QUESTIONS.md`:**
  - Say that you can answer at your own pace.
  - Say that each answer opens as soon as you have both answered it.
  - Say that answers you haven't read yet are shown first.

## Tests the builder must include

- **SQL contracts:**
  - Mark-seen refuses a round that is not revealed, and refuses a
    non-member.
  - It returns true only once, and bumps `state_version` only once.
  - The play state is the viewer's alone.
  - The backfill counts already-revealed rounds as seen.
  - Answering three in a row leaves one pending push for the partner.
  - A partner still cannot read an answer to a round they have not
    answered (existing RLS, re-asserted).
- **Dart, `thirtySixStepFor`:**
  - Unseen reveals come before the next question, in order.
  - A seen reveal is not shown again.
  - All revealed and seen → completion.
  - The waiting screen shows "Next question" only when a round is open.
- **Dart, labels:** "n answers to read" takes priority over "Question q of
  12".

## Left to the builder

- Where reveal-seen is stored, and whether the play state is its own RPC.
- The exact "Next" / "Next answer" label on the reveal screen.
- Any motion between consecutive reveals, which must respect reduce
  motion.

## Calls made in this spec (for the owner to check)

1. Skips stay refused once the partner has answered, even though answering
   ahead lets the faster partner settle questions first.
2. Rounds revealed before this ships count as already seen.
3. Unseen reveals are shown before your next question, never after.
4. Answering ahead stays inside the chapter, as today: the next chapter
   still needs this one completed and its invitation accepted.
