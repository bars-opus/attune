# Subscriptions Phase 4 — Trial Reminders and Lifecycle Messages Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans (owner: native build, one Opus final review, re-grade, one test-first fix pass). Steps use checkbox (`- [ ]`) syntax.

**Goal:** The couple gets two warm reminders about the free month (day 25 and the last day). Each one names the premium features they actually used, by name only. People get quiet, plain notes when a plan or cover ends. Copy and accessibility are checked across every subscription surface, and the owner has one checklist.

**Architecture:**
- **Usage during the trial.** The server records which premium features were used during the trial in `subscription_trial_uses`:
  - the SQL locks write it directly;
  - the AI edge functions write it through `premium_allows_noting`;
  - two read-only screens (Pulse history, insights) write it through an allow-listed client RPC.
- **Reminders.** A 15-minute cron, `enqueue_trial_reminders`, writes one push per person per stage into `scheduled_notifications`. The existing guards handle quiet hours, and delivery handles opt-out.
- **Notes.** The same SQL builds the in-app note text, returned in a new `notes` array on `my_subscription_state`. The push and the note share one source of copy.
- **Cover ending.** Only "cover ended with the relationship" can't be worked out when it's read. A trigger on the relationship's status change stores it in `subscription_notes`. That one trigger covers ending, unlinking and account deletion, since `prepare_account_deletion` → `relationship_end_internal` runs before the entitlement rows cascade away.

**Tech Stack:** Flutter 3.29 / Riverpod 2.6, Supabase SQL (plpgsql, SECURITY DEFINER, `search_path=''`), pg_cron, Deno edge functions.

**Spec:** `docs/superpowers/specs/2026-12-09-subscriptions-design.md` §6, §7, §8, §11, §12 item 4, §14. Phase 1–3 plans and their ledger rulings.

## Global Constraints

- Phase 2/3 constraints apply in full:
  - no `dart format` on existing files;
  - reuse shared widgets;
  - `MyDateFormat`, `coupleNameProvider`;
  - accessibility: large text, semantic labels, reduced motion;
  - migrations use `2027…` timestamps with `_grants` siblings;
  - SQL tests run only on `attune_spec3a`;
  - ask before commits; never push or deploy.
- Don't edit `chat_screen.dart`, `chat_moments_row.dart` or `chat_settings_static_rows.dart` (the owner has uncommitted edits to them on main).
- **Reminder copy (§7):**
  - warm, no urgency words ("hurry", "last chance", "don't miss", "only"), no countdown ("N days left");
  - names only, never counts;
  - with no premium use, say what premium includes instead.
- **Privacy (§11):**
  - Each reminder names the shared features (used by either partner, visible to both by nature) plus the features *this* person used.
  - A partner's own-use features are never named to the other.
  - Personal journal AI and Solo-only features are never named.
- **Proactive surfaces (§8):** only the two trial reminders and the lifecycle notes. No pop-ups, interstitials or sheets opened unasked. The pushes are the two trial reminders only; lifecycle notes are in-app only (Spec 3a: no push on an ending).
- **Flag:** `subscriptions_enabled` off → no uses recorded, no reminders, `notes` = `[]`.
- **Dates in copy:**
  - server: `to_char(ts AT TIME ZONE tz, 'FMDay, FMMonth FMDD, YYYY')`, matching `MyDateFormat.toDate` (`yMMMMEEEEd`), in `notification_recipient_tz(user)` (UTC when null);
  - app: `MyDateFormat`.

## Feature keys and labels (decided here)

| key | class | in-app label | push label |
|---|---|---|---|
| `ai_sessions` | shared | AI sessions | AI sessions |
| `thirty_six` | shared | 36 Questions | 36 Questions |
| `game_tones` | shared | Spicy and Intimate games | more game tones |
| `planning_templates` | shared | Planning templates | Planning templates |
| `ask_attune` | own | Ask Attune | Ask Attune |
| `ai_ideas` | own | AI ideas | AI ideas |
| `insights` | own | AI insights | AI insights |
| `pulse_history` | own | Pulse history | Pulse history |

- **Order:** the table's order, then joined as "A", "A and B" or "A, B and C".
- **Why a separate push label:** the push label for tones is neutral because a lock screen is not private.
- **Nothing used:** "It includes AI sessions, 36 Questions, Pulse history and more."

## Copy (decided here; only `trial_note_body` holds it)

- **Day 25 (stage `d25`, from `started_at + 24 days`):** "Your free month of Couples runs until {date}. You've been using {features}."
- **Last day (stage `last`, from `ends_at - 12 hours`):** "Your free month of Couples ends on {date}. You've been using {features}. Everything you made stays."
- **Push title:** "Your free month".
- **Trial ended (in-app only, 14 days after, while not covered):** "Your free month ended on {date}. Everything you made stays."
- **Plan ended (in-app only, own entitlement lapsed ≤ 30 days ago, no active plan, not covered):** "Your {Solo|Couples} plan ended on {date}. Everything you made stays."
- **Cover ended (in-app only):**
  - partner side, also used when the payer deleted their account: "The Couples plan that covered you ended with the relationship. Everything you made stays. Solo is there if you'd like your own extras."
  - payer side (`payer_alone`): "Your Couples plan is for two. You can switch to Solo or cancel in your store settings."

## Review Focus

1. **Partner privacy:** A used Ask Attune during the trial; B's reminder and note must not say "Ask Attune". *Test:* `partner_own_use_not_named` (Task 3).
2. **Cron overlap or re-run:** each person gets exactly one push per stage. *Test:* `reminder_once_per_stage` (Task 3).
3. **Last-day push inside quiet hours:** it is released before the trial ends, never after. *Test:* `last_day_quiet_hours_before_end` (Task 3).
4. **The couple already pays:** a paid cover during the trial means no reminder and no trial note. *Test:* `covered_no_reminder` (Task 3).
5. **The payer deletes their account:** the partner gets the cover-ended note, and the payer's rows are gone. *Test:* `payer_deletion_notes_partner` (Task 4).

---

### Task 1: Trial usage log (SQL)

**Files:**
- Create: `supabase/migrations/20270110100300_subscription_trial_uses.sql`, `20270110100310_subscription_trial_uses_grants.sql`
- Test: `supabase/tests/subscription_trial_uses_contracts.sql`

**Interfaces:**
- Produces:
  - table `subscription_trial_uses(relationship_id uuid FK relationships ON DELETE CASCADE, user_id uuid FK auth.users ON DELETE CASCADE, feature text CHECK in the 8 keys, first_used_at timestamptz default now(), PK(relationship_id,user_id,feature))`, RLS on, no client policies;
  - `note_trial_use(p_user uuid, p_feature text) RETURNS void`, internal. It records only when the flag is on, the user's current relationship has a trial with `ends_at > now()`, and `couples_coverer` is null. It never raises: any error is a WARNING;
  - `premium_allows_noting(p_user uuid, p_need text, p_feature text) RETURNS boolean` = `premium_allows`, and it notes when allowed. Service role only;
  - `note_my_trial_use(p_feature text) RETURNS void` for authenticated callers. It accepts only `pulse_history` and `insights`; anything else is a silent no-op;
  - re-created `premium_game_session_start_lock` and `premium_journey_start_lock`, which call `note_trial_use(auth.uid(),'game_tones'|'thirty_six')` after `require_premium`;
  - re-created wrappers `create_planning_entry`, which notes `planning_templates` when `p_use_template` is set and the category's `seed_key IS DISTINCT FROM 'notes'`, after the core returns, and `create_planning_category_from_gallery`, which notes `planning_templates`.

- [ ] **Step 1: Write the failing contracts** (one DO block each, same harness as `premium_start_locks_contracts.sql`):
  - `uses_recorded_in_trial`: a Spicy ToT insert by A during the trial → a row (rel, A, `game_tones`).
  - `uses_not_recorded_when_paid`: with a Couples entitlement covering → no row.
  - `uses_not_recorded_flag_off`.
  - `journey_use_recorded`.
  - `template_use_recorded_notes_exempt`: a template entry in `trip` → row; in `notes` → none.
  - `client_note_allowlist`: `note_my_trial_use('pulse_history')` → row; `('ask_attune')` → none.
  - `allows_noting_matches_allows`: same boolean as `premium_allows` for none/solo/couples users.
  - `note_never_raises`: an unknown feature → WARNING, no exception, no row.
- [ ] **Step 2: Run**
  - Command: `psql -d attune_spec3a -v ON_ERROR_STOP=1 -f supabase/tests/subscription_trial_uses_contracts.sql`
  - Expected: FAIL (missing relation).
- [ ] **Step 3: Write the two migrations.** Grants:
  - revoke all on the table and on `note_trial_use` from PUBLIC/anon/authenticated;
  - `premium_allows_noting`: execute to service_role only;
  - `note_my_trial_use`: execute to authenticated;
  - re-state the grants of the two re-created wrappers as in `20270110100230`.
- [ ] **Step 4: Apply both to attune_spec3a and re-run the contracts.** Expected: "all held". Also re-run `premium_start_locks_contracts.sql`. Expected: still all held.
- [ ] **Step 5: Ledger** (commit at phase end, owner-approved).

### Task 2: Edge gate records the feature (Deno)

**Files:**
- Modify: `supabase/functions/_shared/premium_gate.ts`, and the call sites in `ai-sessions/index.ts` (prepare branch), `ai-assist/index.ts`, `ai-understand/index.ts`, `ai-together/handler.ts`
- Test: `supabase/functions/_shared/premium_gate.test.ts`

**Interfaces:**
- Consumes: `premium_allows_noting` (Task 1).
- Produces: `premiumDenied(deps, userId, need, feature?: TrialFeature)` and `premiumAllowed(…, feature?)`. With a feature, the default checker calls `premium_allows_noting` with `p_feature`; without one it calls `premium_allows` (unchanged). `export type TrialFeature = "ai_sessions" | "ask_attune" | "ai_ideas"`.
  - Call-site keys: ai-sessions → `ai_sessions`; ai-assist and ai-understand → `ask_attune`; ai-together → `ai_ideas`.
  - The journal gate is unchanged: personal AI is never recorded.

- [ ] **Step 1: Failing tests:**
  - `feature_calls_allows_noting`: a fake client records the rpc name and args → `premium_allows_noting` with `p_feature: "ask_attune"`.
  - `no_feature_calls_premium_allows`.
  - `noting_failure_fails_open`: an rpc error → allowed.
- [ ] **Step 2: Run**
  - Command: `cd supabase/functions && deno test --allow-env --allow-read _shared/premium_gate.test.ts`
  - Expected: FAIL.
- [ ] **Step 3: Implement, then pass the key at the four call sites.**
- [ ] **Step 4: Run**
  - Command: the gate test plus the touched functions' suites: `deno test --allow-all ai-assist ai-understand ai-together ai-sessions` (ai-sessions integration with `PGDATABASE=attune_spec3a`)
  - Expected: green, same counts as before plus the new tests.

### Task 3: Trial reminders: copy and cron (SQL)

**Files:**
- Create: `supabase/migrations/20270110100320_subscription_trial_reminders.sql`, `20270110100330_subscription_trial_reminders_grants.sql`
- Test: `supabase/tests/subscription_trial_reminders_contracts.sql`

**Interfaces:**
- Consumes: `subscription_trial_uses` (Task 1).
- Produces:
  - `trial_feature_labels(p_rel uuid, p_user uuid, p_for_push boolean) RETURNS text[]`: shared keys used by either partner, plus own keys used by `p_user`, in table order, mapped to labels;
  - `trial_note_body(p_rel uuid, p_user uuid, p_stage text, p_for_push boolean) RETURNS text`: stages `d25`, `last` and `ended`; copy as above; the date in the recipient's time zone;
  - `trial_stage(p_rel uuid, p_now timestamptz) RETURNS text`: `d25`, `last`, `ended` (≤ 14 days after) or null; null while a Couples coverer exists;
  - `enqueue_trial_reminders(p_now timestamptz DEFAULT now()) RETURNS integer`: for flag on, each trial relationship with status `active` (not paused; see the ruling below), stage `d25` or `last`, each partner with no open `account_holds`. It inserts a `scheduled_notifications` row: `notification_type 'immediate'`, `scheduled_for p_now`, `metadata {type:'trial_reminder', title:'Your free month', body: trial_note_body(…, true)}`, `source_key 'trial_reminder:<rel>:<user>:<stage>'`, `ON CONFLICT DO NOTHING`. It returns the count;
  - cron `enqueue-trial-reminders` every 15 minutes (unschedule first, as `20261026100000`).
- **Ruling (built in):** no push while the relationship is paused. Pause is space (Spec 3a), and the in-app note still shows.

- [ ] **Step 1: Failing contracts:**
  - `d25_stage_window`: 23d23h → null; 24d → `d25`; `ends_at` − 11h → `last`; `ends_at` + 1d → `ended`; +15d → null.
  - `labels_shared_and_own`: A used `ask_attune`, B used `thirty_six` → A gets `{36 Questions, Ask Attune}`; B gets `{36 Questions}`.
  - `partner_own_use_not_named`: B's body has no "Ask Attune".
  - `push_label_neutral_tones`: with `game_tones`, the push body says "more game tones" and has no "Spicy".
  - `nothing_used_says_includes`.
  - `reminder_once_per_stage`: two runs → 2 rows (one per partner), not 4.
  - `covered_no_reminder`.
  - `paused_no_reminder`.
  - `flag_off_no_reminder`.
  - `held_account_skipped`.
  - `last_day_quiet_hours_before_end`: tz `Europe/London`, `ends_at` 10:30 local → the queued row's `scheduled_for` after the quiet guard is < `ends_at`.
  - `no_urgency_words`: no body matches `(?i)hurry|last chance|don't miss|only|days? left`.
- [ ] **Step 2: Run**
  - Command: `psql -d attune_spec3a -v ON_ERROR_STOP=1 -f supabase/tests/subscription_trial_reminders_contracts.sql`
  - Expected: FAIL.
- [ ] **Step 3: Write the migrations.** Grants: every function internal (revoke from PUBLIC/anon/authenticated); the cron runs as owner.
- [ ] **Step 4: Apply and run.** Expected: "all held". Also check that `select public.enqueue_trial_reminders()` on an empty local set returns 0.

### Task 4: Lifecycle notes (SQL)

**Files:**
- Create: `supabase/migrations/20270110100340_subscription_notes.sql`, `20270110100350_subscription_notes_grants.sql`
- Test: `supabase/tests/subscription_notes_contracts.sql`

**Interfaces:**
- Consumes: `trial_stage`, `trial_note_body` (Task 3).
- Produces:
  - table `subscription_notes(id uuid pk default gen_random_uuid(), user_id uuid FK auth.users ON DELETE CASCADE, kind text CHECK in ('cover_ended','payer_alone'), relationship_id uuid, created_at timestamptz default now(), dismissed_at timestamptz)`, RLS on, no client policies;
  - table `subscription_note_dismissals(user_id uuid, note_key text, dismissed_at timestamptz default now(), PK(user_id, note_key))`, RLS on, no client policies;
  - trigger `subscription_cover_end_notes` AFTER UPDATE OF status ON relationships. It fires when the status moves from `active`/`paused` to `ended`/`archived` and the flag is on. If `couples_coverer(NEW.id)` is not null, it inserts `cover_ended` for the other partner and `payer_alone` for the coverer. It never raises: any error is a WARNING;
  - `my_subscription_state()` re-created from `20270110100100` with one new key, `notes`: a jsonb array of `{key, kind, body, action}`, newest first, without dismissed keys:
    - trial (key `trial:<rel>:<stage>`): `kind` = the stage, `body` = `trial_note_body(…, false)`, `action` `plans`;
    - `plan_ended` (key `plan_ended:<entitlement>:<expires_at epoch>`): action `plans`;
    - stored notes (key `note:<id>`): `cover_ended` → action `solo`; `payer_alone` → action `manage`, only while the caller still has an active Couples entitlement and no current relationship;
    - `[]` when the flag is off;
  - `dismiss_plan_note(p_key text) RETURNS void` for authenticated callers. It upserts a dismissal for `auth.uid()`; for a `note:` key it also sets `dismissed_at` on the caller's own row only.

- [ ] **Step 1: Failing contracts:**
  - `end_notes_partner_and_payer`.
  - `end_without_cover_no_note`: trial only → none.
  - `payer_deletion_notes_partner`: `prepare_account_deletion(payer)` → partner `cover_ended`; then delete the payer user → partner note kept, payer rows gone.
  - `state_notes_trial_stage`.
  - `state_notes_plan_ended_window`: 29 days → present; 31 days → absent; active plan → absent.
  - `dismiss_hides_note`.
  - `dismiss_other_users_note_noop`.
  - `flag_off_notes_empty`.
  - `state_keys_unchanged`: every Phase 2 key is still present with the same values.
  - `trigger_never_blocks_end`: force an error inside the trigger → the ending still commits.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Write the migrations. Run the Phase 1/2 contracts** (`subscription_*_contracts.sql`) **plus the new ones.** Expected: all held. `relationship_lifecycle` contracts still pass (`supabase/tests/relationship_lifecycle*_contracts.sql`).

### Task 5: App: plan notes, placements and push routing

**Files:**
- Modify:
  - `lib/features/subscriptions/data/subscription_state.dart`: `PlanNote {key, kind, body, action}`, `PlanNoteAction {plans, solo, manage}`, `SubscriptionState.notes`; parsing drops unknown kinds and actions;
  - `lib/features/subscriptions/data/subscription_repository.dart`: `dismissNote(String key)` → rpc `dismiss_plan_note`; `noteTrialUse(String feature)` → rpc `note_my_trial_use`, fire-and-forget, errors logged by kind;
  - `lib/features/subscriptions/presentation/plan_screen.dart`: the note cards above the body;
  - `planRowSubtitle`: the newest note's first sentence while a note exists;
  - `lib/features/me/presentation/screens/me_home_screen.dart`: `PlanNotesSlot` after the lifecycle card;
  - `lib/core/notifications/config/notification_config.dart`: case `'trial_reminder'` → `push(RouteNames.planSettings)`;
  - `lib/features/pulse/presentation/screens/pulse_screen.dart` (where the TrendChart shows unlocked) and `lib/features/chat/presentation/screens/chat_insights_screen.dart` (when insights show unlocked): `noteTrialUse` once per screen visit while `state.source == PlanSource.trial`.
- Create: `lib/features/subscriptions/presentation/widgets/plan_note_card.dart`: `PlanNoteCard(note)` and `PlanNotesSlot`. It is a raised `CardInkWell` with no elevation override, body text, one action button and a dismiss icon button (label "Dismiss"). Its actions:
  - `plans` → `showPaywallSheet(topic: couples)` (Solo when there's no relationship);
  - `solo` → Solo topic;
  - `manage` → `openManageSubscription`.
  `PlanNotesSlot` shows only `cover_ended`/`payer_alone` (the Me home is for people without a partner) and refreshes state after a dismissal.
- Test: `test/features/subscriptions/plan_notes_test.dart`.

**Interfaces:**
- Consumes: the `notes` shape (Task 4); `subscriptionStateProvider`, `showPaywallSheet`, `openManageSubscription` (Phase 2).

- [ ] **Step 1: Failing tests:**
  - `parses_notes_drops_unknown`.
  - `plan_screen_shows_note_and_dismisses` (rpc called with the key; the card is gone).
  - `note_action_opens_paywall`.
  - `plan_row_subtitle_uses_note`.
  - `me_home_shows_cover_ended_only`.
  - `trial_reminder_push_opens_plan`.
  - `pulse_history_notes_use_in_trial`: called once; not called when the source is `own`; not called when the flag is off.
  - `flag_off_no_notes`.
  - `large_text_note_card` (scale 2.0, no overflow).
- [ ] **Step 2: Run**
  - Command: `flutter test test/features/subscriptions/plan_notes_test.dart`
  - Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the file plus `test/features/subscriptions/`, `test/features/me/`, `test/core/notifications/`.** Expected: green.

### Task 6: Copy and accessibility pass, manual, owner checklist

**Files:**
- Modify:
  - `lib/features/subscriptions/presentation/paywall_copy.dart` and the copy in `plan_screen.dart`/`premium_notice.dart`, only where the audit finds an urgency word, a count, or "both of you" where the couple name belongs;
  - `lib/app/documentations/user_manual/data/plans_docs.dart`: sections "Your free month" (the two reminders, names only, nothing changes on its own) and "If a plan or relationship ends" (made stays; cover-ended note);
  - `docs/superpowers/plans/2026-12-09-subscriptions-phase4-deploy-notes.md` (new): migrations 100300–100350, the four redeployed functions, cron check SQL;
  - `docs/superpowers/plans/2026-12-09-subscriptions-owner-checklist.md` (new): §14 in full, plus everything owner-side from Phases 1–4 deploy notes, in run order.
- Test:
  - `test/features/subscriptions/subscription_copy_test.dart`: every public copy constant/function in `paywall_copy.dart` and the note copy fixtures has no urgency word and no digits-with-"left";
  - `test/accessibility/subscriptions_large_text_test.dart`: paywall sheet, Plan screen (trial and redundant states), PremiumNotice and PlanNoteCard at text scale 1.0/1.3/2.0: no overflow, buttons ≥ 48dp, semantic labels on PlusMark and dismiss;
  - `test/app/documentations/subscription_docs_test.dart`: extend with the two new sections.

- [ ] **Step 1: Write the three tests. Run them.** Expected: the new doc sections FAIL; copy and large text either pass (no change needed; record that) or fail (fix).
- [ ] **Step 2: Fix what fails. Write the manual sections and both documents.**
- [ ] **Step 3: Run** `flutter test test/features/subscriptions test/accessibility/subscriptions_large_text_test.dart test/app/documentations`, then `flutter analyze` (issue count = baseline 457). Expected: green, 457.
- [ ] **Step 4: Phase gate:**
  - the full Flutter suite, run once;
  - all subscription SQL contracts plus `premium_start_locks_contracts`;
  - deno-w9.
  Then the final review.
