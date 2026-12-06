# Games inside the chat: post-merge review (2026-12-06)

Scope: main at `7202854b` (merge of the Games platform phases 3a–5 into `3c08b3f6`). Read-only review. Code, SQL and pushes were traced end to end. SQL was checked against the live definitions in the local `attune_spec3a` database, which has the migrations through `20261213100070` applied. Only read-only queries were run.

**Headline:** the merge did not regress any of the 43 chat robustness fixes. The merge's chat changes were three:
- it removed the dead picker code from `chat_screen.dart`;
- it added one OR clause to the OneSignal foreground listener;
- it added one tap case to `notification_config.dart`.

The problems are where Games and chat meet on the server. None of them comes from the merge. All of them predate it or arrived with the games branch:
- game cards and card moves also fire ordinary chat pushes;
- the invite push ignores the push-off switch;
- Truth or Dare can create duplicate sessions.

Counts: **0 Critical, 3 Important, 10 Minor.**

Targeted tests run, all passing:
- 104 tests: games card, push, destinations and routes; chat game cards and the move ledger; staged composer; in-chat large text; the games-untouched architecture test.
- 148 tests: notification tap routing; the OneSignal service and click routing; router sign-in and conversation extras; chat screen overlay clearance, scroll to latest, draft limit and send feedback.
- `flutter analyze` on the chat, routing, notifications and games platform folders: no errors. The warnings are all old ones in `chat_couples_locked_screen.dart` and `notification_provider.dart`.

---

## Important

### I-1. Every game card and every move that changes sides also sends a chat push and adds an inbox entry. The player who just moved is pushed about their own move.

**Where:**
- `enqueue_message_downstream_work` (the AFTER INSERT trigger on `messages`, live definition) queues a `message_notification_outbox` row for every `source='native'` insert. It has no exclusion for `media_type IN ('game','game_trail')`.
- `post_game_message` and `leave_game_trail` (`supabase/migrations/20260932180000_game_card_moves_sides.sql:47`) insert exactly such rows.
- The worker's only filter is `messagePushable` (`supabase/functions/process-chat-notification-outbox/index.ts:326-328`: not deleted, not a system notice). It also inserts an `in_app_notifications` row (`:230-240`).

**What happens on a move:** `move_game_card` first calls `leave_game_trail`. The trail row's `sender_id` is the *previous* holder of the card, so the outbox recipient is the player who just acted.

**What a user sees:**
- **Invite:** Ama sends Snakes and Ladders. Kofi gets two pushes: "A game is waiting" (`game_invite`) and "New message in Attune". With message preview on, the second push's body is "Snakes and Ladders".
- **Move:** Kofi rolls and the turn passes to Ama. A few seconds later *Kofi* gets "New message in Attune" and an inbox entry. Nothing new was said to him; it is the trail of his own move.
- **Why presence doesn't stop it:** the game page covers the chat, so `setViewActive(false)` has already cleared presence, and `is_actively_viewing` does not suppress the push.
- **Over a whole game:** one spurious push per side change, which defeats phase 5's careful one-push-per-turn design.

**Fix:** in `enqueue_message_downstream_work`, skip the notification outbox insert when `NEW.media_type IN ('game','game_trail')`. The games already push through `game_queue_turn_push` and `notify_game_invite`. Optionally, belt and braces: `messagePushable` also returns false for those two media types. Keep the safety outbox and the counter as they are.

### I-2. The invite push ignores "push notifications off" and the quiet state, and is never cancelled.

**Where:**
- `notify_game_invite` (live; latest file `20260935160000_snakes_final_hardening.sql:530-570`) inserts the `game_invite` row with no `push_enabled` check and no `user_is_quiet` check.
- None of the four triggers on `scheduled_notifications` (chat_job_once, quiet_guard, copy_guard, dating_read_guard) checks `push_enabled`. Neither does `process-scheduled-notifications`.
- Compare the turn push, which checks both (`20261213100020_game_turn_push.sql:189-197`), and the chat worker, which checks `push_enabled` (`process-chat-notification-outbox/index.ts:186-200`).
- `game_cancel_turn_push` matches only `metadata->>'type' = 'game_turn'` (`20261213100020_game_turn_push.sql:118-122`), so invite rows are never cancelled.

**What a user sees:**
- **Push off:** a user who switched pushes off in Settings still gets "A game is waiting — your turn to play."
- **Cancelled overnight:** Ama invites at 23:00. The quiet guard holds the push to 08:00, because the game is not live yet. She cancels at 23:05, or the invite expires. Kofi still gets "A game is waiting" at 08:00, taps it, and lands on an ended invitation.

**Fix:**
- In `notify_game_invite`, return early on `push_enabled = false` and on `user_is_quiet(v_recipient)`. This mirrors `game_queue_turn_push`.
- Cancel pending `game_invite` rows when the session leaves `invited`. Either widen `game_cancel_turn_push` to `type IN ('game_turn','game_invite')`, or cancel them in `game_push_on_session_change` on any `invited → *` transition.

### I-3. Truth or Dare (and 36 Questions) can create two open sessions: two cards in the chat, then Truth or Dare stops opening for both partners.

**Where:**
- **App side:** `lib/features/games/truth_or_dare/data/repositories/truth_or_dare_repository.dart:162-217` does an unlocked check-then-insert straight into `game_sessions`, which the RLS INSERT policy allows. It inserts the idempotency key *after* the session (`:214`).
- **Database side:** there is no partial unique index on `game_sessions (relationship_id, game_type) WHERE status IN ('invited','active')`.
- 36 Questions has the same shape (`thirty_six_question_repository.dart:83-100`).
- `game_invite_create` is safe: it takes an advisory lock. These paths don't go through it.

**What a user sees:**
- Both partners tap Start on Truth or Dare within the same second, or a slow first tap is retried. Two "Let's play!" cards appear in the chat and two invite pushes go out (four with I-1).
- After that, `getActiveSession` (`:266-275`) and the create's own check (`:168-175`) call `.maybeSingle()` on two rows, which throws. Truth or Dare shows an error to both partners until the 48-hour sweep expires one session.
- The direct path also skips the server's five-invites-an-hour limit.

**Fix:**
- Add the partial unique index (the plan's S14), at least for `truth_or_dare` and `36_questions`. Then catch 23505 in `createSession` and re-read.
- Better: route these creates through `game_invite_create`.
- Add `.limit(1)` before `.maybeSingle()` in both reads as a guard.

---

## Minor

### M-1. Your own game card offers Edit and Delete for 5 minutes. Delete always fails with a misleading message, and Edit rewrites the card.

**Where:**
- `Message.canDelete` and `canEdit` (`lib/features/chat/domain/entities/message.dart:585`, `:604`) have no `isGame` exclusion. The long-press menu (`message_actions_sheet.dart:69-76`) therefore offers both on the inviter's card.
- `delete_message` sets `media_type = NULL` but leaves `game_session_id`. That breaks `messages_game_session_shape_check`, so the server raises 23514. The user sees "Couldn't delete — try again." (`chat_screen.dart:4880`), every time.
- `edit_message` refuses appreciation and pause messages but not game cards. An edit replaces the card's fallback label and reply-quote text and shows "Edited".

**Fix:** return false from both getters for `isGame || isGameTrail`. Add `'game','game_trail'` to the refusals in `edit_message` and `delete_message`. Reply stays allowed; it works.

### M-2. In a paused or ended couple, a Truth or Dare, This or That or 36 Questions card can still say "Your turn", and the game then fails with a generic error.

**Why:** only Snakes and Ladders, Word Hunt and Paint Ball are abandoned on a lifecycle change. Session games stay `active`. During the ended chat's 30-day read window, `session_game_round_state` (gated on `relationship_chat_open`) still reports a turn.

**What breaks:** writes are correctly refused by `game_write_guard` (`status='active'`). But `game_invite_accept`/`decline`, `snakes_end_session`, `word_hunt_end_session` and `abandon_session_game` surface a bare `lifecycle:not_active` exception rather than their usual JSON error, so the user sees "Something went wrong".

**Fix:** abandon every open session in the same lifecycle hook that ends Snakes and Ladders and Word Hunt. Alternatively, have `gameCardLabel` read the conversation's `canSend` and show "Ended" when the chat is read-only.

### M-3. The known 36 Questions Cancel race, seen from the chat.

**Where:** `thirty_six_chapter_invitation_screen.dart:110-126` and `thirty_six_question_repository.dart:232-252`.

**What happens:** Ama taps Cancel on her chapter invitation just as Kofi taps Join. Join commits first, and Cancel's `UPDATE … WHERE status='invited'` matches 0 rows. No error is raised, so Ama is sent back as if the invitation were cancelled.

**What Ama sees in the chat:**
- The card she "cancelled" has moved to the bottom (`resurface_game_message`) and now reads as a chapter in play ("Waiting for Kofi" or "Your turn").
- About 60 seconds later she gets "36 Questions: Your partner has joined. Open Attune to play."
- Kofi answers alone until Ama opens the card or the inactivity sweep ends it.

**Data:** stays consistent. The cost is confusion only, and the live card corrects it.

**Fix:** `.select('id')` on the cancel update. Zero rows means "Kofi already joined": show that and re-read the chapter.

### M-4. A game card for an unknown or retired game type shows a chevron but does nothing. A card whose session is gone shows "…" forever.

**Where:**
- `gameCardOpens` (`lib/features/games/presentation/widgets/game_message_bubble.dart:98-103`) returns true for any active or invited session whatever its type. The chat's tap handler (`chat_screen.dart:4411-4415`) then returns silently when `chatGameDestinationForType` is null.
- `gameCardProvider` emits null when the session row is gone or RLS hides it. The bubble draws that as `'…'` (`:177`), the same as loading. It can happen to a message still in the Drift cache after its session was hard-deleted (see M-8), or after the read window closed.
- An offline cold start whose `.stream()` neither emits nor errors also stays on "…".

**Fix:**
- Make `gameCardOpens` also require `chatGameDestinationForType(gameType) != null`.
- Tell "no row" apart from loading: emit a sentinel instead of null and render "No longer available".

### M-5. The foreground banner is hidden only when the game itself is on screen. In the chat, a "Your move" banner drops over the card that already says it.

**Where:**
- `gamePushIsForGameInFront` (`lib/features/games/platform/game_push.dart:95-100`) suppresses only `game_turn` pushes, and only when the game's session route is on top.
- With the chat open, a turn push (sent 60 s after the move) and an invite push both show a banner over a live card that already updated.
- `case 'game_reminder'` (`lib/core/notifications/config/notification_config.dart:277`) is dead: the server sends reminders as `game_turn`.

**Fix:**
- Also suppress `game_turn` and `game_invite` when the top route is that relationship's `chatScreen` and the chat is not covered. The chat already tracks this for presence.
- Drop the dead case or document it.

### M-6. `openGameRoute`'s `autoAccept` parameter is accepted and ignored.

**Where:** `lib/features/games/platform/game_destinations.dart:151`. The card computes it (`game_message_bubble.dart:197`) and its doc comments promise a one-tap accept, but nothing reads it.

**Behaviour:** fine, because each session router draws its own "X invited you to play" step (This or That router `:150`, Truth or Dare router `:178`, the 36 Questions router). The dead parameter and the comments mislead the next person who edits this.

**Fix:** remove the parameter and the comments, or implement the accept.

### M-7. The unreachable staged-game composer is still wired into the chat screen.

This is known item W14 / decision 7. Nothing in `lib/` calls `gameComposerProvider(...).stage()` any more. The chat's games button pushes `gamesHub` (`chat_screen.dart:1396-1400`).

**Still wired anyway:**
- the `_send` branch (`:534-542`);
- `_sendStagedGame` and the flight animation (`:1325-1394`);
- the `GameComposerBar` (`:2014-2030`);
- the `gameStaged` flag.

**Also left behind:**
- A dormant bug comes with it: S6, where a 36 Questions invite through `game_invite_create` always makes Chapter 1.
- The card tap comment at `chat_screen.dart:4406-4410` still describes "the sheet's type -> destination map".

**User effect:** none today. The cost is maintenance and a trap if someone re-enables staging.

**Fix:** the planned chat-side cleanup on main.

### M-8. A member can hard-delete a session, which removes the card from the partner's chat too. Crafted client only.

**Where:**
- The RLS policy `game_sessions_relationship_members_delete` allows DELETE for Truth or Dare, 36 Questions and the legacy games.
- `messages_game_session_id_fkey ON DELETE CASCADE` takes the card with it.
- A pending game push survives the delete, and its tap falls back to the hub.

**Fix:** drop the DELETE policy. The app never deletes sessions.

### M-9. `game_invite_accept` and `game_invite_decline` accept any game type, and the inviter can accept their own invite. Crafted client only.

**Where:** `20260937100000_generic_game_invites.sql:213-243`. The only check is membership.

**Effect:** a self-accepted Snakes and Ladders invite becomes `active` with `current_turn_user_id` NULL. Every roll then refuses "not your turn" until the sweep expires it, and the chat card reads "Tap to play".

**Fix:** refuse when `auth.uid() = initiator_id`, and refuse non-generic types.

### M-10. `mark_thirty_six_questions_seen` has no caller check (security hygiene).

**Where:** latest definition `20260625120000_thirty_six_questions_journey.sql:356-371`. It is SECURITY DEFINER and executable by `authenticated`.

**Effect:** any signed-in user who knows a relationship id can mark that couple's questions as seen, which steers which questions their later chapters draw. That includes an ex-partner after the relationship has ended or been sealed. Phase 5's caller-checks migration fixed the two sibling functions but missed this one.

**Fix:** require `relationship_active_for_me(p_relationship_id)`.

### M-11. Game pushes name the game on the lock screen, and the scheduled-push worker doesn't re-check state when it sends.

**Where:**
- The titles are "Your move" plus "Truth or Dare is waiting for you." There is no game content, only fixed sentences plus the game's name (`20261213100020_game_turn_push.sql:200-210`). Chat uses the neutral "New message in Attune". Under Spec 2's discreet expectations the game name may be more than the owner wants on a lock screen.
- `process-scheduled-notifications` does not re-read `push_enabled`, the relationship status or session existence before sending. Lifecycle cancels cover most of this. The plan already lists the send-time race (line 2532).

**Fix:** owner decision on the copy. If neutral copy is wanted, use "Attune" plus "It's your move."

---

## Verified working

**1. The composer's games entry and Paint Ball**
- The chat's games button pushes `gamesHub` (`chat_screen.dart:1396-1400`). Starting a game from the hub or the landing page posts the card through the session-insert trigger.
- The picker sheet, `showChatGamesPicker` and `_openPaintBallRecap` have no remaining references in `lib/` or `test/`.
- Paint Ball:
  - A Paint Ball card opens `paintBallLobby`.
  - The lobby's exit "games" pushes the hub, unless the hub is already the page in front (`game_destinations.dart:110-136`).
  - "Play again" loops the lobby, and the knockout recap stays reachable from the lobby, the battle screen and history.
  - A *finished* Paint Ball card has no way in, by decision 7.

**2. Card routing**
- `openGameRoute` passes each game's session the way its route expects:
  - in `extra`: `thisOrThatSessionRouter`, `truthOrDareSessionRouter`, `thirtySixSession`;
  - as `?session=`: `snakesGame`, `wordHuntGame`.
- With no session, each game falls back to `gameLanding`.
- Every route named exists in `app_router.dart`, and the destinations and routes tests pass.

**3. Card rendering**
- `gameCardProvider` streams both `game_sessions` and `game_session_rounds` (autoDispose, 30 s keep-alive) and asks `session_game_round_state` for games with no turn column.
- Labels are correct from both sides: invited, active, whose move, completed with or without a winner, abandoned.
- Finished and ended Word Hunt and Snakes and Ladders cards open their results. Other finished cards are records.
- An invited card tapped by the invitee lands on that game's own accept step.
- The card is painted as the bubble, with no duplicate title.
- Semantics label "Game. Status". The large-text test passes up to 2.0.

**4. Chat integration**
- `_messageColumns` includes `sort_at`, `updated_at` and `game_session_id`. Pagination orders by `sort_at, id`.
- A card move bumps `updated_at` (trigger), so the sync cursor picks it up.
- `GameMoveLedger` re-keys moved cards and trails, game moves don't count toward the "N new" pill, and reply previews use the card's game type.
- Opening a game pushes over the chat on the same navigator, so the chat's RouteAware "covered" logic (chat fix #10, "read while away") still applies.

**5. Quick exit and device wipes**
- Games persist only device-level, non-personal flags in SharedPreferences: sound, haptics and coach-seen.
- Quick exit's `go` clears pushed game routes.
- A push tap opens nothing while the lock or the decoy is up, or when nobody is signed in. This is checked before and after the session read (`game_push.dart:162-180`). Taps are still deferred and replayed through `_pendingTap`.

**6. Turn pushes**
- At most one pending push per recipient per session. Each move cancels the mover's pending push.
- No push to the actor, to a paused, ended or archived couple, to a quiet recipient, or when push is off.
- The quiet-hours guard applies, with the live-game exception.
- The OneSignal idempotency key is the job id plus the targets, so retries don't double-send.
- Pause, end and archive cancel by `relationship_id`.
- `game_result_seen` acts only for the caller's own completed game.
- No answers, dares, words or questions ever reach a push. The data keys are `type`, `relationship_id` and `session_id`; the tap reads the game type from the server.

**7. Router**
- No chat route was touched by the merge: `chatScreen`, `chatChannel`, `chatMedia`, `chatMessageSearch`, `starredMessages` and `chatInsights` are intact.
- The six removed routes have no references left.
- Game routes sit behind the same global `appRedirect` (signed-out closed by allowlist) and the Safety lock gate as chat routes. Neither chat nor games has a per-route relationship guard; RLS carries that for both.

**8. Server gating**
- Every SECURITY DEFINER game function sets `search_path`.
- Game writes use `relationship_active_for_me` and reads use `relationship_chat_open`, the same functions chat uses. So no card can be posted into a paused or ended chat.
- Creates refuse an unlinked or pending relationship.
- `game_invite_create` serialises on an advisory lock and is idempotent.
- A card never outlives its session (FK cascade). Spec 3b's account deletion and purge remove sessions and cards together.

**9. Merge regressions**
- The OneSignal foreground listener still acks delivery first and keeps the Spec 2 suppression. The game check is an added OR inside a try/catch.
- The tap switch's new case sits before `default`.
- The chat screen diff is deletion only, plus one import swap.
- All re-pointed chat tests pass.
