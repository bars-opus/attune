# Subscriptions Phase 3 — Locks Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans (owner: native build, one Opus final review, re-grade, one test-first fix pass). Steps use checkbox (`- [ ]`) syntax.

**Goal:** Every §4.1/§4.2 premium feature asks for a plan only when someone **starts** something new. The server refuses the start for anyone without the tier. A Plus mark shows where a lock applies. Whatever is started finishes and whatever is made stays. Solo buyers get a personal Pulse history view.

**Architecture:**
- One server question, `premium_allows(user, need)`, built on Phase 1's `premium_tier`. It is used three ways:
  - by the AI edge functions, through `_shared/premium_gate.ts`;
  - by SQL triggers on the tables that are written directly from the app (36 Questions journeys, Truth or Dare tones);
  - by the RPCs that start things (This or That tones, Planning templates).
- In the app, one `premiumAccessProvider` comes from Phase 2's `SubscriptionState`. Each entry point uses it through one helper, `ensurePremium(context, ref, need)`: if allowed it returns true; otherwise it opens the paywall and returns false. A `PlusMark` chip sits on each locked entry.
- With `subscriptions_enabled` off, everything stays exactly as today. The server answers `couples` and the app's disabled state counts as Couples.

**Tech Stack:** Flutter 3.29 / Riverpod 2.6, Supabase SQL (plpgsql, SECURITY DEFINER, `search_path=''`), Deno edge functions.

**Spec:** `docs/superpowers/specs/2026-12-09-subscriptions-design.md` §4, §4.4, §8, §9, §12 item 3. Phase 1 and Phase 2 plans and their ledger rulings. Inventory: `.superpowers/sdd/2026-12-09-subscriptions-phase3-locks/entry-points-inventory.md`, read from main 3c68bd88a.

## Prerequisite (owner approval)

- **Merge `main` into `feat/payments`.** main is 5 commits ahead of the base. Ask Attune in the Quick actions tray, bills v2 and the calendar month view exist only there.
- **Ask the owner before the merge commit.** Resolve conflicts in favour of main's code. Our only edits to shared files are the Phase 2 list.
- **After the merge:** re-run the Phase 1/2 targeted suites, then record the merged HEAD as BASE.

## Global Constraints

- Phase 2's constraints apply in full:
  - no `dart format` on existing files;
  - reuse shared widgets;
  - `MyDateFormat`, `coupleNameProvider`;
  - accessibility: large text, semantic labels, reduced motion;
  - migrations use `2027…` timestamps with `_grants` siblings;
  - SQL tests run only on `attune_spec3a`;
  - ask before commits; never push or deploy.
- **The covenant:** locks apply only to starting new things. These stay open for everyone:
  - continue, read, finish, accept a partner's invite, and replay results;
  - existing reflections, insights already seen, templates already applied, bills v2 rows already made.
- **Never locked (§4.3):** chat, journal writing, the Planning core, Quick actions other than Ask Attune, the Pulse check-in, the light tones and games, the partner's side, the translator, Healing, safety, Dating.
- **Games / Opinions / Profile:** only the paywall hooks agreed here (tone rows, 36 Questions starts). No other changes. Opinions stays untouched.
- **Background AI keeps running for everyone** (`analyse-message`, `analyse-session`, `compute-pulse`, the `refresh-love-map` cron); only the screens that show its output are locked.
- **Server errors:** a premium check that errors is allowed (fail open, logged by kind). This matches Phase 1's fair-use gate and is not attacker-controllable.
- **Error contract:**
  - Edge functions answer HTTP 402 with `{error:true, code:"PREMIUM_REQUIRED", need:"couples"|"solo"}`.
  - SQL raises `subscriptions:premium_required:<need>`.
  - The app maps both to the paywall, never to an error message.
- **Copy:**
  - The Plus chip reads `Plus`, with the semantic label `{feature}, Plus feature`.
  - No urgency, no counts.
  - A lock never names a partner's private use.

## Review Focus

1. **Flag off: nothing changes.** No Plus marks; every start allowed on server and client. — test `flag_off_all_allowed` in Tasks 1, 2 and 3.
2. **Started finishes:** a partner's invite to a premium game can be accepted, and a started 36 Questions journey continues after premium ends. — Task 2 tests `accept_allowed_without_premium` and `journey_continues_after_lapse`.
3. **Solo never unlocks couple features, and Couples includes Solo.** — Task 1 `premium_allows_matrix`.
4. **A direct table write can't bypass a lock.** A client inserting a spicy Truth or Dare session, or a 36 Questions journey, without Couples is refused. — Task 2 tests.
5. **Made stays:** existing journal reflections and insights already seen stay readable without premium. — Task 4 tests `existing_reflection_still_shown` and `seen_insights_stay`.

---

### Task 1: The server check and the AI gate

**Files:**
- Create: migration `20270110100200_premium_allows.sql` and its `_grants` sibling.
- Create: `supabase/functions/_shared/premium_gate.ts` and its test.
- Modify the start handlers of: `ai-assist`, `ai-understand`, `ai-sessions` (command `prepare` only), `ai-together` (actions `ideas` and `capture`), `generate-thirty-six-reflection` (generation only; reading an existing reflection is never gated), and `analyse-journal-entry` (`analyse_entry` needs `solo`; `get_patterns` reads stay open).
- Modify: the CI deno-w9 lines.

**Interfaces:**
- `premium_allows(p_user uuid, p_need text) returns boolean`. Need `couples` means tier is `couples`. Need `solo` means tier is `solo` or `couples`. Flag off returns true. A null user or unknown need returns false. Grants: service_role, plus `authenticated` through the wrapper `my_premium_allows(p_need)`, which uses `auth.uid()`.
- `checkPremium(deps: {premiumAllows(userId, need): Promise<boolean>}, userId, need): Promise<Response | null>`. It returns null when allowed or when the check throws. Otherwise it returns the 402 response.
- `analyse-journal-entry`, not allowed: 200 `{status:"premium"}`, mirroring today's `paused` shape. Nothing is generated and existing analyses stay.

- [ ] Failing tests:
  - SQL `premium_allows_matrix`: none / solo / couples tier against need solo / couples; flag off; null user; unknown need; grants.
  - Deno `gate_allows`, `gate_402_shape`, `gate_fails_open`.
  - For each function: `<fn>_premium_required` (402, no provider call) and `<fn>_flag_off_allowed`.
  - `ai_sessions_continue_not_gated`: `generate`, `read` and `end` are not gated.
  - `reflection_read_not_gated`.
- [ ] Implement, apply the migration on `attune_spec3a`, and get PASS. The full deno-w9 line passes.

### Task 2: Locks for direct writes and start RPCs (SQL)

**Files:**
- Create: migration `20270110100220_premium_start_locks.sql` and its `_grants` sibling.
- Create: test `supabase/tests/premium_start_locks_contracts.sql`.

**Locks:**
- **36 Questions journeys:** a `BEFORE INSERT` trigger on `thirty_six_question_journeys` requires `couples` for `auth.uid()`. It is skipped when `auth.uid()` is null (service role).
- **Truth or Dare tones:** a `BEFORE INSERT` trigger on `game_sessions`: when `game_type='truth_or_dare'` and `tone IN ('spicy','intimate')`, it requires `couples`.
- **This or That tones:** re-create `create_this_or_that_session` from **main's latest definition** with one added check: a tone of `spicy` or `intimate` requires `couples`. `accept_this_or_that_session` stays unchanged.
- **Templates:** re-create `create_planning_category_from_gallery`, and `create_planning_entry` for `p_use_template=true`, from main's latest definitions, adding a `couples` check.
- **Chat-invite path:** if `game_invite_create` can create a new 36 Questions journey, the journey trigger covers it. If not, add the same check where it starts a journey. The builder verifies this and records the result in the ledger.

- [ ] Failing tests:
  - `tod_spicy_refused_without_couples`, `tod_playful_allowed`;
  - `tot_intimate_refused`, `tot_connecting_allowed`;
  - `journey_insert_refused`, `journey_continues_after_lapse` (chapter sessions of an existing journey still insert);
  - `accept_allowed_without_premium`;
  - `template_refused`, `blank_plan_allowed`;
  - `flag_off_all_allowed`;
  - `service_role_unaffected`.
- [ ] Implement, apply locally, and get PASS. The rest of the SQL suite has no new FAIL.

### Task 3: App access, Plus mark, guard, refresh on resume

**Files:**
- Create: `lib/features/subscriptions/presentation/premium_access.dart` (provider and `ensurePremium`).
- Create: `lib/features/subscriptions/presentation/widgets/plus_mark.dart`.
- Create: `lib/features/subscriptions/data/premium_errors.dart`. It maps a `FunctionException` 402 or a `PostgrestException` whose message contains `subscriptions:premium_required` to a `PremiumNeed`.
- Modify: `lib/app/app.dart` (one line: invalidate `subscriptionStateProvider` on resume, next to the existing resume hooks).

**Interfaces:**
- `enum PremiumNeed { solo, couples }`.
- `premiumAccessProvider = Provider<PremiumAccess>`:
  - `bool allows(PremiumNeed)`;
  - `bool get showMarks` (true only when `enabled`).
  - While the state is loading or errored, everything is allowed and no marks show.
- `Future<bool> ensurePremium(BuildContext, WidgetRef, PremiumNeed, {String? feature})`. Allowed returns true. Otherwise it opens `showPaywallSheet` (topic `couples` or `solo`) and returns whether the plan allows it afterwards.
- `PremiumNeed? premiumNeedOf(Object error)`.
- `class PlusMark extends StatelessWidget { const PlusMark({required this.feature}); }`. A small chip with a ✦ glyph and `Plus`. It scales with text and has the semantic label `{feature}, Plus feature`. It renders nothing when `!showMarks` or when the access is allowed.

- [ ] Failing tests:
  - `flag_off_all_allowed`, `solo_allows_solo_only`, `couples_allows_both`, `loading_allows`;
  - `ensure_opens_paywall_when_locked`, `ensure_true_after_purchase`;
  - `plus_mark_hidden_when_allowed`, `plus_mark_semantics`;
  - `error_mapping_402_and_sql`;
  - `resume_rereads_state`.
- [ ] Implement and get PASS.

### Task 4: Wire the locks, AI and reading surfaces (couples, plus journal solo)

**Entry points** (file:line from the inventory; re-check after the merge). Each one calls `ensurePremium` before it starts anything and shows `PlusMark`:
- **Quick actions tray:** the `ask_attune` `ChatMoment` (chat_screen). Mark inside the moment tile.
- **Long-press menu:** "Ask Attune" (message_actions_sheet / `_buildAskAttuneOpener`).
- **Ask Attune mode sheet:** "Get ideas" and "Possible ways to read this" (ask_attune_mode_sheet).
- **`openAiSessionSheet`:** guarded once at the top (ai_session_entry.dart). Sessions already open are not affected.
- **ai-together:** free-window "Get ideas" and the event sheet's fill-in.
- **Insights** (Chat details Insights tab, ChatInsightsScreen):
  - Without Couples, the screen shows the insights already marked viewed (made stays).
  - Unseen ones are replaced by one card, `New insights are part of Plus.`, plus a `See plans` button.
- **Journal:**
  - A `{status:"premium"}` result shows on `_ReflectionCard` as `Reflections are part of Solo.` with `See plans` (solo topic).
  - Existing reflections and patterns stay shown.
  - The offline outbox treats `premium` as done; it does not retry.
- **402 mapping:** any 402 or `premium_required` that comes back from these calls opens the paywall instead of showing an error (`premiumNeedOf`).

- [ ] Failing widget tests:
  - `ask_attune_tray_locked_opens_paywall`;
  - `ask_attune_allowed_opens_sheet`;
  - `long_press_ask_attune_locked`;
  - `ai_session_entry_locked`;
  - `together_ideas_locked`;
  - `seen_insights_stay`;
  - `unseen_insights_card`;
  - `existing_reflection_still_shown`;
  - `journal_premium_status_card`;
  - `server_402_opens_paywall`;
  - `flag_off_no_marks`.
- [ ] Implement and get PASS. Every existing chat, together and journal test still passes.

### Task 5: Wire the locks, games, Pulse and Planning

**Entry points:**
- **36 Questions:** every start (`startThirtySixJourney` callers; chat composer invite when it starts a journey). The chapter and continue paths stay open. Mark on the 36 Questions catalogue tile.
- **Tone rows:** This or That and Truth or Dare, `spicy` and `intimate`:
  - Mark on the row.
  - Tapping it runs `ensurePremium` before `_startAndOpen`.
  - The router "play again" uses the same guard.
  - The custom-question tone picker is not locked; writing a question is free and playing goes through a session.
- **Pulse:**
  - History (`TrendChart` / `VisualisationSwitcher` longer views) needs `couples`. A locked state shows `Pulse history is part of Plus.` with `See plans`.
  - The check-in and the current score stay free.
- **Planning:**
  - Gallery and template creation need `couples`. A blank plan stays free.
  - Bills v2 UI needs `couples` (`planningBillsV2OnProvider` AND access). Bills already made stay readable and editable in the v1 view, so data is never hidden.
- **Calendar month and richer views:** not locked at launch. Ruling: the spec's §4.3 Planning core and calendar are used by both partners every day, and "richer views" is undefined. This is listed for the owner.

- [ ] Failing tests:
  - `thirty_six_start_locked`, `thirty_six_continue_open`;
  - `tot_spicy_row_locked`, `tot_connecting_open`, `tod_intimate_row_locked`;
  - `pulse_history_locked_card`, `pulse_checkin_open`;
  - `template_locked`, `blank_plan_open`;
  - `bills_v2_locked_falls_back_v1`;
  - `flag_off_no_marks`.
- [ ] Implement and get PASS. The existing games, pulse and planning suites still pass.

### Task 6: Personal Pulse history (Solo)

**Files:**
- Create: `lib/features/pulse/presentation/screens/my_pulse_history_screen.dart`.
- Create: `lib/features/pulse/data/my_pulse_history_repository.dart`.
- Modify: `app_router.dart` (route `/pulse/mine`).
- Modify: `pulse_screen.dart` (one entry under `YourWeekCard`: `Your weeks` + `PlusMark`).

**Content:**
- The reader's own `pulse_private_scores` from the last 26 weeks, newest first, read through the existing self-only RLS.
- A simple line chart of `emotional_safety` by week, reusing `TrendChart` if it takes a plain series; otherwise a list of rows `{MyDateFormat.toDate(week_ending)} - {score}` (`MyDateFormat.join`).
- Header `Your weeks`. Empty state: `Your weeks show here after your first check-ins.`
- Solo need: Solo and Couples both open it. It never shows the partner's data.

- [ ] Failing tests:
  - `shows_only_own_rows` (the repository query filters by `user_id = auth uid` and RLS also enforces it);
  - `newest_first`, `empty_state`;
  - `locked_opens_solo_paywall`;
  - `large_text_no_overflow`.
- [ ] Implement and get PASS.

### Task 7: Manual topic, phase gate, deploy notes

- **Manual:**
  - A `Plans` topic (what's free, what Plus adds, one plan covers the couple, the trial, restore, manage). It is gated in `DocumentationRegistry._requiredFlags` on `subscriptions_enabled`.
  - One line each in the Pulse and Journal topics about what Plus adds there, through `_passageFlags`.
- **Phase gate:**
  - targeted tests;
  - full `flutter test`: no failures beyond the known list;
  - `flutter analyze`: no new issues compared with the post-merge baseline;
  - SQL suite: no new FAIL;
  - deno-w9 passes.
- **Deploy notes** `…phase3-deploy-notes.md`:
  - the migrations and the function redeploys (ai-assist, ai-understand, ai-sessions, ai-together, generate-thirty-six-reflection, analyse-journal-entry);
  - owner decisions: richer views, the Plus copy, the tone list.
