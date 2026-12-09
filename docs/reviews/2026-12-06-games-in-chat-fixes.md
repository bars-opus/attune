# Games inside the chat: fixes for the 2026-12-06 review

Review: `docs/reviews/2026-12-06-games-in-chat-review.md`. Worked on main, in the working tree. Nothing is committed and nothing is deployed.

SQL was run only against the local `attune_spec3a` database. The new migrations are applied there.

Every finding below was test-first: the test was written and seen failing (RED), then the fix was made and the test seen passing (GREEN).

How the SQL RED evidence was taken: the new contract file `supabase/tests/game_chat_fixes_contracts.sql` was run with `-v ON_ERROR_ROLLBACK=on` before the migrations were applied. Each block then reports its own violation. The log is at `/private/tmp/claude-501/s/121147581986/scratchpad/red_sql.log`. After the migrations, the same run printed nothing (all blocks pass).

## Per finding

### I-1. Game cards and trails sent ordinary chat pushes — FIXED
- **Server (`20261214100000`):** `enqueue_message_downstream_work` was restated from its live definition with one condition added: no `message_notification_outbox` row for `media_type IN ('game','game_trail')`. The counter and the safety outbox are unchanged.
- **Worker:** `messagePushable` in `process-chat-notification-outbox/index.ts` also returns false for those two types. This covers a row queued before the migration.
- **Unchanged:** game invite and turn pushes.
- **Tests:**
  - SQL block `I-1` (a card, a trail, and an ordinary message as the control).
    - RED: `CONTRACT VIOLATED (I-1): a game card queued an ordinary chat push`.
    - GREEN: passes.
  - Deno test "a game card or a game trail is never pushed as a chat message".
    - RED: `AssertionError: Values are not equal`.
    - GREEN: 18 passed.

### I-2. The invite push ignored push-off and quiet, and was never cancelled — FIXED
- **`20261214100100`, `notify_game_invite`:** returns early on `user_is_quiet(recipient)` and on `notification_settings.push_enabled = false`, the same as `game_queue_turn_push` step 5.
- **`20261214100100`, `game_push_on_session_change`:** on any change out of `invited` it cancels pending `game_invite` rows for the session. This covers accepted, cancelled, declined and expired, with or without a signed-in caller (the sweep has none). Rows are cancelled the same way turn rows are: `cancelled`, `source_key NULL`, `last_error 'game_moved'`. The rest of the function is unchanged from `20261213100020`.
- **Tests:**
  - SQL block `I-2` (push off, quiet, and the control).
    - RED: `an invitation push was queued for a person with pushes off`.
  - SQL block `I-2` (cancel, accept, expire).
    - RED: `a cancelled invitation's push is still pending`.
  - Both GREEN.

### I-3. Duplicate open sessions — FIXED (partial unique index plus graceful client)
- **`20261214100200`:**
  1. Resolves existing duplicates first. Per couple and game it keeps the session in play over an invitation, then the newest. The others become `abandoned` (`invite_expired` for an invitation, `inactivity` for a game in play).
  2. Adds a partial unique index `game_sessions_one_open_per_game ON (relationship_id, game_type) WHERE status IN ('invited','active')`.
  - The index covers every game. Every server create (`game_invite_create`, `create_this_or_that_session`, `paint_ball_create_session`, `snakes_create_session`, `word_hunt_create_session`) already keeps one open session per couple and game, so it adds no new rule for them.
  - Local data had no duplicates; the cleanup step is there for hosted.
- **App:**
  - Truth or Dare `createSession`, 36 Questions `createChapterSession` and the session games' `createSession` (Mirror, Sliding Scale, Scenario: the same unlocked check-then-insert) now catch `23505`. They re-read the couple's open session and return it, so the second tap opens the existing game. A session game that is still an invitation is opened the existing way.
  - Every "open session" read has `.order(created_at desc).limit(1)` before `.maybeSingle()`.
  - Truth or Dare no longer writes an idempotency key for a session it did not create.
- **Tests:**
  - SQL block `I-3` (Truth or Dare and 36 Questions; a new one is allowed once the first is over).
    - RED: `a second open truth_or_dare session was made for the couple`.
  - `test/features/games/one_open_session_test.dart`: four tests, using a PostgREST stand-in that answers 409/23505.
    - RED: four failures (the PostgrestException 23505 was thrown, and the reads had no `limit=1`).
    - GREEN: all pass.
- **Existing SQL fixtures adjusted.** Five contract files made several open sessions of one game in one couple, a state the database now refuses. Each now ends the earlier one first with `pg_temp.end_open(rel, type)`, run as no caller. This was added only before inserts of `invited`/`active` rows.
  - `game_message_contracts.sql`
  - `game_turn_push_answers_contracts.sql`
  - `thirty_six_skip_contracts.sql`
  - `whose_move_contracts.sql`
  - `this_or_that_game_hardening.sql`: its sweep block now makes its three sessions one at a time and sweeps after each. The same three assertions are kept.
  - `whose_move_contracts.sql [closed_chapter_silent]`: puts its Truth or Dare back in play by hand before its control. A later block had started another Truth or Dare in that couple.

### M-1. Own game card offered Edit and Delete — FIXED
- **App:** `Message.canEdit` and `Message.canDelete` return false for `isGame || isGameTrail`, so the long-press menu offers neither. Reply is unchanged.
- **Server (`20261214100400`):**
  - `edit_message` refuses `media_type IN ('game','game_trail')` with `not_editable`.
  - `delete_message` refuses them with `not_deletable`. Before, it failed with a 23514.
  - Both are restated verbatim from live, plus that one addition.
- **Tests:**
  - `message_test.dart`, group "game cards and trails" (2 tests).
    - RED: both failed.
    - GREEN: pass.
  - SQL block `M-1`.
    - RED: `edit_message on a game message answered success`.
    - GREEN: passes.

### M-2. Paused or ended couple: the card said "Your turn" — FIXED (server, following the existing lifecycle pattern)
- **What the existing behaviour is:** Snakes and Ladders, Word Hunt and Paint Ball are already abandoned by triggers on `relationships` whenever the couple leaves `active` or its chat is archived.
- **`20261214100300`:**
  - Adds the same kind of trigger (`abandon_session_games_on_relationship_change`) for every other game. Those three games are left to their own triggers.
  - Ends the open sessions that paused, ended or archived couples already hold.
- **Result:**
  - The card reads "Ended" and takes no tap.
  - The push trigger cancels the session's pending pushes.
  - The bare `lifecycle:not_active` error can no longer be reached from a card.
- **Tests:**
  - SQL block `M-2`.
    - RED: `a paused couple still has an open game`.
    - GREEN: passes.
- **Existing fixtures adjusted:**
  - `game_turn_push_contracts.sql` block 11 puts its Truth or Dare back to `active` by hand after pause and after archive. Its relationship checks therefore still test a game in play.
  - `whose_move_contracts.sql [closed_chapter_silent]` restores its two sessions' exact state after the end. This keeps the block's proof of the wrapper.
- **Behaviour change to note:** pausing a couple now ends an in-progress Truth or Dare, This or That, 36 Questions chapter or session game. Snakes, Word Hunt and Paint Ball already behaved this way.

### M-3. 36 Questions Cancel race — FIXED (the inviter is told plainly)
- `updateChapterStatus` now returns `Future<bool>`. With `whileStatus` it uses `.select('id')`, and an empty result means the chapter had moved on and nothing was written. The sweeps ignore the result.
- **Cancel invitation, when nothing was written:**
  - shows "‹Partner› had already joined. The chapter has started.";
  - reads the chapter again, so the router draws the chapter in play;
  - no longer sends the inviter back as if the invitation had been cancelled.
- **The "joined" push that follows is no longer silent:** the inviter has just been told, and is on that game's session route, where `gamePushIsForGameInFront` already suppresses the banner.
- **Test:** `thirty_six_invitation_test.dart`, "a Cancel that lost the race to Join says the chapter had already started, and shows it".
  - This replaces the old test that pinned the old behaviour.
  - RED: `Found 0 widgets with text "Ama had already joined…"`.
  - GREEN: passes.
- **Mocks updated for the new return type:** `cancelAnswers` answers `cancelWrote`; one `Completer<bool>` in `thirty_six_controller_test.dart`; the source check in `thirty_six_cancel_invite_test.dart`.

### M-4. Unknown game type and missing session — FIXED
- `gameCardOpens` now requires `chatGameDestinationForType(gameType) != null`. It opens only for `invited`/`active` (plus the two games' finished and ended cards).
- **Unknown game in play:** the card reads "Not available", with no arrow and no tap.
- **Session that is gone:** loaded as no row (`hasValue && value == null`), the card reads "No longer available".
- **Still loading:** still shows "…".
- The provider is unchanged, so the landing page's own null handling is unaffected.
- **Tests:** in `game_card_opens_test.dart`.
  - "a card of a game this app does not know takes no tap".
  - The group "a card with nothing to open (games review M-4)".
  - "which cards take a tap" was updated: Never Have I Ever, which has no destination, no longer opens.
  - RED: 4 failures.
  - GREEN: all pass.

### M-8. Client DELETE policy — FIXED
- **`20261214100200`:** drops `game_sessions_relationship_members_delete`.
- **Nothing legitimate used it:**
  - no client deletes a session;
  - account and chapter deletion and the purges run as SECURITY DEFINER;
  - the edge functions use the service role.
- **Tests:** SQL block `M-8`.
  - RED: `a member hard-deleted a game session`.
  - GREEN: passes.

### M-9. Invite acceptance — FIXED
- **`20261214100400`, `game_invite_accept`:**
  - It refuses a type that is not invitable, or that has its own accept (`this_or_that`, `paint_ball`, `snakes_and_ladders`, `word_hunt`), with `INVALID_INPUT`.
  - It refuses the inviter accepting their own invitation with `FORBIDDEN`. Accepting a game already in play stays idempotent.
  - `game_invite_decline` is unchanged, because it is also how the inviter withdraws an invitation.
  - The app already avoided self-accept (`session_game_flow_scaffold` shows "awaiting reply").
- **Tests:** SQL block `M-9` (self-accept, then the partner as control, a Snakes invitation, an unknown type).
  - RED: `the inviter accepted their own invitation`.
  - GREEN: passes.

### M-10. `mark_thirty_six_questions_seen` caller check — FIXED
- **`20261214100400`:** it now requires `relationship_active_for_me(p_relationship_id)` and raises `forbidden` (42501) otherwise. Nothing calls it today.
- **Tests:** SQL block `M-10`.
  - RED: `an outsider marked a couple's questions seen`.
  - GREEN: passes.

### Cleanup (M-6, M-7 comment) — DONE
- `chat_screen.dart`'s card-tap comment no longer describes the old picker.
- The `autoAccept` comments in `openGameRoute` and `GameMessageBubble` now say the flag is not acted on (each session route draws its own accept step).
- The parameter was kept, not removed. Its name appears in the use-site strings pinned by `test/architecture/games_untouched_test.dart`, and removing it would touch `chat_screen.dart`, `message_bubble.dart` and that test, for no behaviour change.

## Not fixed, by decision
- **M-5 "Your move" banner over the open chat:** left alone. It is not a small change: it needs the chat's covered/route state in `gamePushIsForGameInFront`.
- **M-7 unreachable staged composer (W14):** left alone, apart from the comment, as instructed.
- **M-11 game names on the lock screen:** left alone (owner's decision).
- **Noticed, not changed:** the INSERT policy on `game_sessions` still accepts any `game_type` outside the three RPC-only games. A crafted client could create a session of an unknown type, which now shows "Not available". Tightening it to `game_invite_type_allowed` is a one-line policy change, but outside this review's findings.
- **Not handled:** an offline cold start whose `.stream()` never emits still shows "…". That would need a timeout in the provider, which the landing page also watches.

## New migrations (in order)
- `supabase/migrations/20261214100000_game_cards_no_chat_push.sql`, with `_grants` `20261214100010`
- `supabase/migrations/20261214100100_game_invite_push_rules.sql`, with `_grants` `20261214100110`
- `supabase/migrations/20261214100200_game_sessions_one_open.sql`, with `_grants` `20261214100210`
- `supabase/migrations/20261214100300_games_end_with_couple.sql`, with `_grants` `20261214100310`
- `supabase/migrations/20261214100400_game_caller_checks.sql`, with `_grants` `20261214100410`

## Edge function to redeploy
- `process-chat-notification-outbox` (`messagePushable`).

## Verification
- **Games SQL contracts:** `bash .superpowers/sdd/2026-12-06-games-in-chat-fixes/contracts.sh` (new runner, attune_spec3a only).
  - Every games file passes, including the new `game_chat_fixes_contracts.sql`.
  - `quiet_hours_contracts.sql` fails at line 187 ("a message after the collapse row was claimed was mishandled"). It already failed the same way before any change in this work.
- **Whole `supabase/tests/*.sql` sweep:** the failures that remain are in unrelated areas: ai_*, together_*, couple_map, couple_profile, reminder_delivery, and dating_v2_device. The dating_v2_device failure flags only `game_queue_turn_push`, which this work did not change. `chat_message_counters` is reported only because the runner's grep matches its expected "mutation detected" notice. `relationship_lifecycle_contracts`, `chat_system_contracts` and `security_lockdown_contracts` pass.
- **Deno:** `process-chat-notification-outbox`: 18 passed.
- **Planning contracts** (`bash .superpowers/sdd/2026-12-04-planning-workspace-round1/contracts.sh`): `planning contracts: all PASS`.
- **Journal contracts** (`bash .superpowers/sdd/2026-12-05-journal-offline-search/contracts.sh`): `journal contracts: all PASS`.
- **`flutter analyze --no-fatal-infos`:** 531 issues. There are 8 errors, all of them the existing ones in `packages/video_compress/example`. No error or warning is in a file this work touched.
- **Full `flutter test`:** `47:46 +15820 ~14 -6: Some tests failed.` The six failures:
  - 3 known healing goldens (`healing_journal_large_text_test.dart`, text 1.0 / 1.3 / 2.0). Goldens were not updated.
  - `documentation_groups_test.dart` (the guides `wordHunt` and `snakesAndLadders` have no section).
  - `architecture/app_text_field_test.dart` (the raw text field allow-list).
  - `dating/device/app_icon_test.dart` ("quick exit and sign-out never touch the icon").
  - The last three also fail at HEAD (`1ddb26c5`, checked in a clean worktree), so they come from the merge, not from this work.

## Follow-up after verification (controller, 2026-12-06)

The three Flutter failures the fix pass traced to the merge, plus two SQL contracts, are now fixed:

- **`documentation_groups_test`:**
  - Word Hunt and Snakes and Ladders are added to `documentationGroupOf` under Together;
  - the stale `paintBall` entry is removed, because the Games branch unregistered the Paint Ball guide.
- **`app_text_field_test`:**
  - the allow-list follows the Games move: `truth_reveal_screen.dart` became `platform/shell/game_answer_field.dart`;
  - `custom_truth_or_dare_create_screen.dart` is added, matching This or That's create screen.
- **`dating/device/app_icon_test`:** the test timed out after 10 minutes. The journal outbox wipe (from 3c08b3f6) never answers on the widget test's fake clock. The test now uses `MemoryJournalOutboxBackend`, the same fix as `dating_device_wipe_test` in 1ddb26c5.
- **`dating_v2_device_contracts.sql`:**
  - **Why it flagged:** the static push audit reached `game_queue_turn_push`. Account deletion and invite withdrawal abandon or cancel game sessions, and that fires `game_push_on_session_change`.
  - **Why it's a false positive:** on that path the trigger only cancels pushes. Every branch that queues a push needs a signed-in player's game move.
  - **Fix:** the audit's walk skips that one trigger edge, with the reason written in the file.
- **`quiet_hours_contracts.sql`:** the fixture held two open Mirror sessions, which the one-open-session index now refuses. The second session is now `sliding_scale`.

**Verification:**
- Full suite: `+15823 ~14 -3`. The 3 failures are the known healing goldens; goldens were not updated.
- Contracts: games, journal, relationship_lifecycle(+hardening), chat_system, security_lockdown and dating_v2_device all PASS.
- The planning contracts PASS apart from `planning_date_surprise_log_contracts`, which depends on the time of day (line 23 checks whether a far-off time zone is a day behind).
