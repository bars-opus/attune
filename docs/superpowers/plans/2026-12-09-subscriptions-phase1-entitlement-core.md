# Subscriptions Phase 1 — Entitlement core (server) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The server knows, for any person, whether they have no premium, Solo or Couples — from RevenueCat purchases, the no-card trial, and their current relationship — and enforces a per-feature daily AI allowance, with Healing wired to it.

**Architecture:** RevenueCat calls a `revenuecat-webhook` edge function; it re-reads the affected person's current entitlements from RevenueCat's REST API (so out-of-order events can't corrupt state) and hands that snapshot to one SQL function that replaces the person's rows. Coverage is **computed at read time** (`premium_tier`) from the person's own entitlements, their partner's, the relationship's trial row and the relationship status — so linking, pausing, ending, unlinking and account deletion need no hooks of their own: they change the inputs and the answer follows. The only write-side hook is a trigger that grants the trial when a relationship turns `pending → active`.

**Tech Stack:** Postgres plpgsql (SECURITY DEFINER, RLS), Supabase edge functions (Deno, supabase-js), RevenueCat webhooks + REST API v1.

**Spec:** `docs/superpowers/specs/2026-12-09-subscriptions-design.md` (§3, §5, §6, §7, §9, §10). Read it first.

## Global Constraints

- Worktree `/Users/user/attune/.worktrees/payments`, branch `feat/payments`. Never touch main, never push, never merge. **Ask the owner before every commit** — the commit steps below are "stage and ask".
- Migrations: `2027…` timestamps, this phase uses `20270110100000`–`20270110100090`; every migration has a `_grants` sibling (`…10` after it); append each grants file's `\i` line to `scripts/local_pg_grants.sql`.
- SQL runs **only** on `attune_spec3a`: `psql -X -q -v ON_ERROR_STOP=1 -d attune_spec3a -f <file>`. Confirm first: `psql -X -d attune_spec3a -Atc 'select current_database()'` prints `attune_spec3a`. Never `attune_test`, never the hosted DB, never `scripts/local_pg_setup.sh` / `run_sql_contracts.sh` (it resets a Supabase stack).
- Contract files: `supabase/tests/<name>_contracts.sql`, top-level `BEGIN; … ROLLBACK;`, a violated contract raises `CONTRACT VIOLATED: …`, last line a `RAISE NOTICE '<name>: all held'`. Follow `supabase/tests/translator_limit_contracts.sql` (its `pg_temp.as_user` helper).
- Functions: `SECURITY DEFINER SET search_path = ''`, fully-qualified names; `REVOKE ALL … FROM PUBLIC, anon, authenticated` then grant exactly what the task says.
- No deploys. No reading `.env` or credentials. Secrets (`REVENUECAT_WEBHOOK_AUTH`, `REVENUECAT_SECRET_API_KEY`) are the owner's.
- Never `dart format` existing files (this phase touches no Dart).
- Values pinned by the spec: trial **30 days**; one trial per person ever; a couple is trial-eligible if **at least one** partner never had one; Couples beats Solo; between two Couples the **earliest `purchased_at`** covers; entitlement ids `solo`, `couples`; flag key `subscriptions_enabled`; flag off ⇒ everyone is `couples`.
- Limit-hit copy (exact): `That's a lot for today — more tomorrow.`

## Review Focus

1. **Flag off must change nothing.** With `subscriptions_enabled` off, `premium_tier` returns `couples` for everyone (signed-out excepted) and the trial trigger grants nothing. — Task 2 test `flag_off_everyone_couples`, Task 3 test `flag_off_no_trial`.
2. **A partner never sees the payer's billing.** `my_subscription_state()` for the covered partner says `covered_by_partner: true` and nothing about product, store, expiry or billing issues. — Task 2 test `partner_sees_no_billing`.
3. **Ended relationship ⇒ payer drops to Solo, partner to none,** with no hook (status change alone). Pause keeps Couples. — Task 2 tests `ended_payer_solo_partner_none`, `paused_keeps_couples`.
4. **A failure in the trial grant must never block linking.** The trigger swallows its own errors (WARNING), the accept still commits. — Task 3 test `trial_error_does_not_block_accept`.
5. **Webhook replays and out-of-order events are harmless.** The same event twice, or an old event after a new one, leaves the snapshot from the REST read. — Task 4 test `sync_is_idempotent`, Task 5 test `replayed_event_ok`.

---

### Task 1: Flags, fair-use limits and `reserve_ai_use`

**Files:**
- Create: `supabase/migrations/20270110100000_subscriptions_flags_fair_use.sql`, `supabase/migrations/20270110100010_subscriptions_flags_fair_use_grants.sql`
- Modify: `scripts/local_pg_grants.sql` (append `\i` line)
- Test: `supabase/tests/ai_fair_use_contracts.sql`

**Interfaces:**
- Produces:
  - `public.feature_flags` rows `('subscriptions_enabled', false)`, `('subscriptions_accept_sandbox', false)` (`ON CONFLICT (key) DO NOTHING`). Seeded **off**; the owner flips them (dev: both on).
  - `public.ai_fair_use_limits(feature text PRIMARY KEY, daily_limit int NOT NULL CHECK (daily_limit >= 0), updated_at timestamptz DEFAULT now())`, RLS on, no client grants. Seed: `ask_attune 50`, `ai_session 20`, `ai_together 30`, `journal_reflection 30`, `thirty_six_reflection 10`, `healing_portrait 10`, `healing_post_mortem 10`.
  - `public.ai_daily_use(user_id uuid REFERENCES auth.users ON DELETE CASCADE, feature text, day date, uses int DEFAULT 0, PRIMARY KEY (user_id, feature, day))`, RLS on, no client grants.
  - `public.reserve_ai_use(p_user uuid, p_feature text) RETURNS boolean` — **service_role only**. True and counted while today's (UTC) uses < the feature's limit; false for an unknown feature or null user; prunes that person's rows older than 30 days. Same upsert-with-`WHERE` shape as `reserve_translator_use()` (`20261018150200`).
- The translator keeps its own `reserve_translator_use()`; do not change it.

- [ ] **Step 1: Write the failing contract** `supabase/tests/ai_fair_use_contracts.sql`:
  - grants: `anon` and `authenticated` lack EXECUTE on `public.reserve_ai_use(uuid,text)`; `service_role` has it; `authenticated` lacks SELECT on both tables;
  - both flag rows exist with `enabled = false` (the seed — check `WHERE key IN (...)` count = 2 after the migration, values as seeded unless the local DB already had them on: assert existence only);
  - with `ai_fair_use_limits` row `healing_portrait` set to 3 inside the transaction: 4 calls for user A → exactly 3 true;
  - user B's first call true (counts are per person); feature `ask_attune` for A still true (per feature);
  - unknown feature `nope` → false; null user → false;
  - move A's rows to yesterday → next call true.
- [ ] **Step 2: Run, expect FAIL** — `psql -X -q -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/ai_fair_use_contracts.sql` → error (function does not exist).
- [ ] **Step 3: Write both migrations** as specified above; apply each with `psql … -f`; append the grants `\i` line.
- [ ] **Step 4: Run, expect PASS** — same command prints `ai_fair_use_contracts: all held`.
- [ ] **Step 5: Stage and ask the owner to commit** — `feat(payments): flags, AI fair-use limits and reserve_ai_use`.

---

### Task 2: Entitlements and the one check

**Files:**
- Create: `supabase/migrations/20270110100020_subscription_entitlements.sql`, `…100030_subscription_entitlements_grants.sql`
- Modify: `scripts/local_pg_grants.sql`
- Test: `supabase/tests/subscription_tier_contracts.sql`

**Interfaces:**
- Consumes: `public.feature_flag_on(text)` (existing), Task 1 flags.
- Produces:
  - `public.subscription_entitlements` — one row per person per entitlement:
    `user_id uuid REFERENCES auth.users ON DELETE CASCADE, entitlement text CHECK (entitlement IN ('solo','couples')), product_id text NOT NULL, store text NOT NULL, is_sandbox boolean NOT NULL, period_type text, purchased_at timestamptz NOT NULL, expires_at timestamptz, grace_expires_at timestamptz, will_renew boolean NOT NULL DEFAULT true, billing_issue_at timestamptz, synced_at timestamptz NOT NULL DEFAULT now(), PRIMARY KEY (user_id, entitlement)`. RLS on; **no client grants** (the app reads through `my_subscription_state`).
  - `public.relationship_trials(relationship_id uuid PRIMARY KEY REFERENCES public.relationships ON DELETE CASCADE, started_at timestamptz NOT NULL, ends_at timestamptz NOT NULL)` and `public.subscription_trial_used(user_id uuid PRIMARY KEY REFERENCES auth.users ON DELETE CASCADE, relationship_id uuid, used_at timestamptz NOT NULL DEFAULT now())` — created here (the check reads them), filled by Task 3. RLS on, no client grants.
  - `private`-style helpers in `public`, service/definer only (not granted to clients):
    - `public.entitlement_active(e public.subscription_entitlements) RETURNS boolean` — `(e.expires_at IS NULL OR e.expires_at > now() OR e.grace_expires_at > now()) AND (NOT e.is_sandbox OR public.feature_flag_on('subscriptions_accept_sandbox'))`. (`expires_at IS NULL` = non-expiring, reserved.)
    - `public.current_relationship_of(p_user uuid) RETURNS public.relationships` — the newest row with `p_user IN (user_a, user_b)` and `status IN ('active','paused')`, or null.
    - `public.couples_coverer(p_relationship uuid) RETURNS uuid` — the partner holding an active `couples` entitlement with the earliest `purchased_at` (tie: lower `user_id`), or null.
  - `public.premium_tier(p_user uuid) RETURNS text` — `'none' | 'solo' | 'couples'`, granted to **service_role** only:
    1. null user → `'none'`;
    2. flag `subscriptions_enabled` off → `'couples'`;
    3. current relationship exists AND (`couples_coverer` not null OR its `relationship_trials.ends_at > now()`) → `'couples'`;
    4. the person holds any active entitlement (`solo` or `couples`) → `'solo'`;
    5. else `'none'`.
  - `public.my_subscription_state() RETURNS jsonb` — granted to **authenticated**; uses `auth.uid()`; keys exactly:
    `enabled` (bool), `tier` (as above), `source` (`'own' | 'partner' | 'trial' | null` — `own` when tier comes from the caller's own entitlement or the caller is the coverer; `partner` when the partner is the coverer; `trial` when only the trial covers), `covered_by_partner` (bool), `trial_ends_at` (timestamptz|null, only while the relationship's trial is running), `relationship_paused` (bool), `redundant` (bool: the caller holds an active entitlement but the partner's paid Couples covers the couple), `upgrade_offer` (bool: caller holds active Solo only, is in a current relationship, and no paid Couples covers it), `mine` (object|null: the caller's own best active entitlement — `entitlement, product_id, store, expires_at, will_renew, billing_issue` (bool), `in_grace` (bool: expired but `grace_expires_at > now()`)). Nothing about the partner's subscription beyond `covered_by_partner`.

- [ ] **Step 1: Write the failing contract** `supabase/tests/subscription_tier_contracts.sql`. Set up auth/public users A, B (partners, relationship R `active`) and C (single); turn `subscriptions_enabled` on inside the transaction (`UPDATE public.feature_flags … ; INSERT … ON CONFLICT DO UPDATE`). Cases, each its own named block raising `CONTRACT VIOLATED: <name>`:
  - `grants`: `authenticated` lacks SELECT on the three tables and EXECUTE on `premium_tier`; has EXECUTE on `my_subscription_state`; `anon` has neither.
  - `flag_off_everyone_couples`: flag off → `premium_tier(C) = 'couples'`, and `my_subscription_state()->>'enabled' = 'false'` for C.
  - `none_by_default`: flag on, no rows → A, B, C all `'none'`.
  - `a_couples_covers_b`: A has active `couples` → A and B `'couples'`; for B `source = 'partner'`, `covered_by_partner = true`.
  - `partner_sees_no_billing`: B's state has `mine IS NULL` (jsonb null) and the text of B's whole state contains neither A's `product_id` nor `store`.
  - `solo_is_personal`: A active `solo`, B active `solo` → both `'solo'` (two Solos never make Couples); A's state `upgrade_offer = true`.
  - `expired_and_grace`: A `couples` with `expires_at` in the past → B `'none'`; set `grace_expires_at` in the future → B `'couples'` and A's `mine.in_grace = true`.
  - `sandbox_ignored_unless_flag`: A `couples` with `is_sandbox = true` → `'none'` while `subscriptions_accept_sandbox` off, `'couples'` when on.
  - `trial_covers`: no entitlements, `relationship_trials(R, now()-1d, now()+29d)` → A, B `'couples'`, `source = 'trial'`, `trial_ends_at` set; `ends_at` in the past → `'none'`.
  - `paused_keeps_couples`: A `couples`, R `paused` → B `'couples'`, B's `relationship_paused = true`.
  - `ended_payer_solo_partner_none`: A `couples`, R `ended` → A `'solo'`, B `'none'`.
  - `earliest_couples_covers`: A and B both active `couples`, A purchased earlier → for B `source = 'partner'`, `redundant = true`; for A `source = 'own'`, `redundant = false`.
  - `deleted_payer`: delete A from `auth.users` (cascade) → B `'none'` (FKs in place; if `relationships.user_a` FK blocks the delete, delete the relationship row first and assert B `'none'`).
- [ ] **Step 2: Run, expect FAIL** (missing tables/functions).
- [ ] **Step 3: Write both migrations**; apply; append grants line.
- [ ] **Step 4: Run, expect PASS** — `subscription_tier_contracts: all held`.
- [ ] **Step 5: Stage and ask the owner to commit** — `feat(payments): entitlements, premium_tier and my_subscription_state`.

---

### Task 3: The trial — grant on link, and the one-time backfill

**Files:**
- Create: `supabase/migrations/20270110100040_subscription_trials.sql`, `…100050_subscription_trials_grants.sql`
- Modify: `scripts/local_pg_grants.sql`
- Test: `supabase/tests/subscription_trial_contracts.sql`

**Interfaces:**
- Consumes: Task 2 tables and `couples_coverer`.
- Produces:
  - `public.grant_relationship_trial(p_relationship uuid) RETURNS boolean` — service_role only. Grants when **all** hold: flag `subscriptions_enabled` on; relationship `status IN ('active','paused')` and both partners set; no `relationship_trials` row for it; `couples_coverer(p_relationship)` is null; at least one partner has no `subscription_trial_used` row. Then inserts `relationship_trials(p_relationship, now(), now() + interval '30 days')` and `subscription_trial_used` for **both** partners `ON CONFLICT (user_id) DO NOTHING`. Returns whether it granted. Concurrency-safe via `INSERT … ON CONFLICT (relationship_id) DO NOTHING RETURNING`.
  - Trigger `relationships_grant_trial` `AFTER INSERT OR UPDATE OF status ON public.relationships FOR EACH ROW`, function `public.relationships_grant_trial_trg()`: fires the grant when `NEW.status = 'active'` and (`TG_OP = 'INSERT'` or `OLD.status = 'pending'`) — so resume from pause (`paused → active`) never grants. The body wraps the call in `BEGIN … EXCEPTION WHEN OTHERS THEN RAISE WARNING 'subscription_trial_grant_failed %', SQLSTATE; END` so linking never fails because of the trial.
  - `public.backfill_relationship_trials() RETURNS int` — service_role only; calls `grant_relationship_trial` for every relationship currently `active` or `paused`; returns the number granted. Idempotent. The owner runs it once right after flipping the flag (command in Task 6's deploy notes).

- [ ] **Step 1: Write the failing contract** `supabase/tests/subscription_trial_contracts.sql` (flag on inside the transaction unless the case says off):
  - `grants`: `authenticated`/`anon` lack EXECUTE on both functions.
  - `accept_grants_trial`: insert R `pending` (user_b null), then `UPDATE … SET user_b = B, status = 'active'` → one `relationship_trials` row, `ends_at - started_at = interval '30 days'`, both partners in `subscription_trial_used`.
  - `flag_off_no_trial`: flag off, same accept → no row.
  - `resume_does_not_grant`: delete R's trial row (keep the used rows), `active → paused → active` → still no trial row.
  - `one_trial_per_person`: A and B both already in `subscription_trial_used` → new relationship A–B accepted → no trial.
  - `at_least_one_new_partner`: A used, D new → A–D accepted → trial granted; D now used.
  - `paid_couples_no_trial`: A holds active `couples` → accept → no trial, and A/D's used rows unchanged.
  - `trial_error_does_not_block_accept`: inside a savepoint, temporarily `REVOKE`/rename so `grant_relationship_trial` raises (e.g. `ALTER TABLE public.relationship_trials RENAME TO relationship_trials_x`), run the accept UPDATE → the UPDATE succeeds and R is `active`; rename back.
  - `backfill_once`: two active relationships without trials and one ended → `backfill_relationship_trials()` returns 2; second call returns 0.
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Write both migrations**; apply; append grants line.
- [ ] **Step 4: Run, expect PASS** — `subscription_trial_contracts: all held`. Re-run Task 2's contract (still holds).
- [ ] **Step 5: Stage and ask the owner to commit** — `feat(payments): no-card trial on link, one per person, with backfill`.

---

### Task 4: `subscriptions_sync_user` — applying a RevenueCat snapshot

**Files:**
- Create: `supabase/migrations/20270110100060_subscription_sync.sql`, `…100070_subscription_sync_grants.sql`
- Modify: `scripts/local_pg_grants.sql`
- Test: `supabase/tests/subscription_sync_contracts.sql`

**Interfaces:**
- Consumes: Task 2 `subscription_entitlements`.
- Produces:
  - `public.revenuecat_webhook_events(event_id text PRIMARY KEY, event_type text NOT NULL, app_user_id text, received_at timestamptz NOT NULL DEFAULT now(), processed_at timestamptz)`, RLS on, no client grants. Rows older than 90 days pruned by `subscriptions_sync_user`.
  - `public.record_revenuecat_event(p_event_id text, p_event_type text, p_app_user_id text) RETURNS boolean` — service_role only; inserts `ON CONFLICT DO NOTHING`, returns true when new.
  - `public.subscriptions_sync_user(p_user uuid, p_entitlements jsonb, p_event_id text) RETURNS void` — service_role only. `p_entitlements` is the normalised snapshot the edge function builds (Task 5): an array of objects `{entitlement, product_id, store, is_sandbox, period_type, purchased_at, expires_at, grace_expires_at, will_renew, billing_issue_at}` (ISO timestamps or null). In one statement-set: delete the person's rows whose entitlement is absent from the snapshot; upsert the rest (`synced_at = now()`); ignore entries whose `entitlement` is not `solo`/`couples`; no-op (no error) when `p_user` has no `auth.users` row; set `processed_at` on `p_event_id`'s event row.

- [ ] **Step 1: Write the failing contract** `supabase/tests/subscription_sync_contracts.sql`:
  - `grants`: clients lack EXECUTE on both functions and SELECT on the events table.
  - `sync_inserts`: snapshot with one `couples` entry → one row with those values.
  - `sync_replaces`: then snapshot with only `solo` → the `couples` row is gone, `solo` present (upgrade/downgrade and expiry all arrive as "the current set").
  - `sync_empty_clears`: `[]` → no rows.
  - `sync_is_idempotent`: same snapshot twice → identical row (`synced_at` may move, nothing else).
  - `unknown_entitlement_ignored`: entry `{"entitlement":"gold",…}` → no row, no error.
  - `unknown_user_noop`: random uuid → no error, no row.
  - `event_recorded_once`: `record_revenuecat_event('e1',…)` true then false; after sync with `'e1'`, its `processed_at` is set.
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Write both migrations**; apply; append grants line.
- [ ] **Step 4: Run, expect PASS** — `subscription_sync_contracts: all held`.
- [ ] **Step 5: Stage and ask the owner to commit** — `feat(payments): apply RevenueCat snapshots and record webhook events`.

---

### Task 5: The `revenuecat-webhook` edge function

**Files:**
- Create: `supabase/functions/revenuecat-webhook/handler.ts`, `supabase/functions/revenuecat-webhook/index.ts`, `supabase/functions/revenuecat-webhook/handler.test.ts`
- Modify: `supabase/config.toml` (add `[functions.revenuecat-webhook]` `verify_jwt = false`, with a one-line comment: RevenueCat calls it; `handler.ts` checks the authorization header), `.github/workflows/tests.yml` (append `revenuecat-webhook/handler.test.ts` to the `deno-w9` `deno test` line and `revenuecat-webhook/index.ts` to its `deno check` line; refresh `.github/deno-w9.lock` only if the check demands it, and say so)

**Interfaces:**
- Consumes: Task 4 `record_revenuecat_event`, `subscriptions_sync_user`; `constantTimeEqual` from `../_shared/attune_auth.ts`.
- Produces: `export async function handleRevenueCatWebhook(req: Request, deps: WebhookDeps): Promise<Response>` and
  ```ts
  export interface WebhookDeps {
    authSecret: string | undefined;                       // REVENUECAT_WEBHOOK_AUTH
    fetchSubscriber: (appUserId: string) => Promise<unknown>; // GET https://api.revenuecat.com/v1/subscribers/{id}, Bearer REVENUECAT_SECRET_API_KEY
    recordEvent: (id: string, type: string, appUserId: string | null) => Promise<boolean>;
    syncUser: (userId: string, entitlements: NormalisedEntitlement[], eventId: string) => Promise<void>;
  }
  export function normaliseSubscriber(body: unknown): NormalisedEntitlement[];
  ```
  `NormalisedEntitlement` has exactly Task 4's keys. `normaliseSubscriber` reads `subscriber.entitlements[<id>]` (`expires_date`, `grace_period_expires_date`, `purchase_date`, `product_identifier`) joined with `subscriber.subscriptions[product_identifier]` (`store`, `is_sandbox`, `period_type`, `unsubscribe_detected_at` ⇒ `will_renew = false`, `billing_issues_detected_at`), keeping only ids `solo` and `couples`.

Behaviour:
- `POST` only (else 405). Missing/unset secret, or `Authorization` header not equal (constant time) to `authSecret` → 401, no work.
- Body `{event: {id, type, app_user_id, transferred_from?, transferred_to?}}`; malformed → 400.
- `type === "TEST"` → record, 200.
- Affected ids = `app_user_id` ∪ `transferred_from` ∪ `transferred_to`, keeping only UUIDs (anonymous `$RCAnonymousID:` ids are skipped with a log line naming the event type only).
- Order: for each affected id `fetchSubscriber` → `normaliseSubscriber` → `syncUser`; **then** `recordEvent`. Any failure → 500 and the event is not recorded, so RevenueCat's retry re-runs it. A duplicate or out-of-order event just re-syncs from the current REST snapshot, which is idempotent; `recordEvent`'s boolean is logged, never branched on.
- Logs never include tokens, product prices or receipts — event type and counts only.

- [ ] **Step 1: Write failing tests** in `handler.test.ts` (pure, fake deps, no DB):
  - `rejects_without_secret` (deps.authSecret undefined → 401, no dep called);
  - `rejects_wrong_header` (401);
  - `rejects_get` (405);
  - `bad_body_400`;
  - `test_event_recorded` (TEST → 200, recordEvent called, syncUser not);
  - `syncs_app_user` (INITIAL_PURCHASE for a UUID → fetchSubscriber(uuid), syncUser(uuid, [couples entry], id), then recordEvent);
  - `transfer_syncs_both` (TRANSFER with from/to UUIDs → both synced);
  - `skips_anonymous_id` (`$RCAnonymousID:x` → 200, no fetch);
  - `fetch_failure_500_and_not_recorded`;
  - `replayed_event_ok` (same event twice → 200 both times, syncUser twice with the same snapshot);
  - `normalise_maps_fields` (fixture subscriber with `couples` active and `unsubscribe_detected_at` set and a `pro_legacy` entitlement → one entry, `will_renew false`, store/is_sandbox/period_type copied, `pro_legacy` dropped);
  - `normalise_grace_and_billing` (`grace_period_expires_date` and `billing_issues_detected_at` carried).
- [ ] **Step 2: Run, expect FAIL** — `cd supabase/functions && deno test --allow-read --allow-env revenuecat-webhook/handler.test.ts` → module not found.
- [ ] **Step 3: Implement `handler.ts`; then `index.ts`** wiring real deps: service-role supabase-js client (`createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)`, as in `generate-healing-portrait/index.ts`) calling `.rpc('record_revenuecat_event', …)` / `.rpc('subscriptions_sync_user', …)`; `fetchSubscriber` via `fetch` with a 10 s timeout (`_shared/timed_fetch.ts`).
- [ ] **Step 4: Run, expect PASS**; then `deno check revenuecat-webhook/index.ts` clean; then the full `deno-w9` test line from `.github/workflows/tests.yml` passes (with the lock, frozen).
- [ ] **Step 5: Stage and ask the owner to commit** — `feat(payments): revenuecat-webhook edge function`.

---

### Task 6: Healing on the fair-use allowance, and the phase gate

**Files:**
- Modify: `supabase/functions/_shared/healing_ai_gate.ts` (add an optional dep), `supabase/functions/generate-healing-portrait/portrait_handler.ts`, `supabase/functions/generate-healing-portrait/index.ts`, `supabase/functions/generate-healing-post-mortem/post_mortem_handler.ts`, `supabase/functions/generate-healing-post-mortem/index.ts`
- Test: the two existing handler test files (add cases), plus a source check in each
- Create: `docs/superpowers/plans/2026-12-09-subscriptions-phase1-deploy-notes.md`

**Interfaces:**
- Consumes: Task 1 `reserve_ai_use(uuid, text)`, features `healing_portrait`, `healing_post_mortem`.
- Produces: `HealingDeps.reserveAiUse?: (userId: string, feature: "healing_portrait" | "healing_post_mortem") => Promise<boolean>`.

Behaviour: reserve **only immediately before a real provider call** (after the cached-job and insufficient-evidence returns, so cache hits never count). `false` → respond `429` `{ error: true, code: "RATE_LIMITED", message: "That's a lot for today — more tomorrow." }`, no provider call, no job row. The reserve call throwing → **allow** (fail open: Healing is used in a hard moment, and it is free). Dep absent → allow (keeps existing tests valid); each `index.ts` must wire it — enforced by a source test.

- [ ] **Step 1: Write failing tests** in each handler test file: `limit_hit_returns_429_without_provider` (reserve → false; model dep throws if called; status 429, exact message); `cache_hit_does_not_reserve` (existing completed job → reserve never called); `reserve_error_allows` (reserve throws → provider called, 200); `index_wires_reserve` (read `index.ts` source, assert it contains `reserveAiUse` and `reserve_ai_use`).
- [ ] **Step 2: Run, expect FAIL** — `cd supabase/functions && PGDATABASE=attune_spec3a deno test --allow-net --allow-env --allow-read --allow-sys generate-healing-portrait/ generate-healing-post-mortem/`.
- [ ] **Step 3: Implement** the dep, the two handler checks, and the two `index.ts` wirings (`adminClient.rpc('reserve_ai_use', { p_user: user.id, p_feature })`, `data === true`).
- [ ] **Step 4: Run, expect PASS**; then the full `deno-w9` line passes.
- [ ] **Step 5: Phase gate** (all must hold; record outputs in the final report):
  1. Every new contract file prints its `all held` line on `attune_spec3a`.
  2. The full wrapped SQL suite: run every `supabase/tests/*.sql` on `attune_spec3a` **before Task 1 (baseline) and now**; no file that passed before fails now. Report both PASS/FAIL counts.
  3. `deno-w9` test and check lines pass (frozen lock).
  4. `git diff --stat main...HEAD -- lib test` is empty (no Dart changed this phase).
- [ ] **Step 6: Write the deploy notes** (`…phase1-deploy-notes.md`) for the owner — commands only, nothing run: `supabase db push` (the eight migrations), `supabase functions deploy revenuecat-webhook generate-healing-portrait generate-healing-post-mortem`, `supabase secrets set REVENUECAT_WEBHOOK_AUTH=… REVENUECAT_SECRET_API_KEY=…` (owner fills values), the RevenueCat dashboard webhook URL `https://<project-ref>.supabase.co/functions/v1/revenuecat-webhook` with the same authorization value, the flag flip SQL (`subscriptions_enabled`, and in dev `subscriptions_accept_sandbox`), and **immediately after the flip** `select public.backfill_relationship_trials();` run as service role.
- [ ] **Step 7: Stage and ask the owner to commit** — `feat(payments): Healing on the fair-use allowance; phase 1 deploy notes`.
