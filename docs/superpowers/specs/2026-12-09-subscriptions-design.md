# Attune subscriptions — design

**Date:** 2026-12-09 · **Branch:** `feat/payments` (worktree `.worktrees/payments`, cut from main `1ddb26c5`) · **Status:** draft for owner approval
**Inputs:** `docs/superpowers/handoffs/2026-12-06-payments-kickoff.md`; research `06-synthesis-roadmap.md` §7 and Q8; owner decisions in the brainstorming session of 2026-12-06 → 2026-12-09 (recorded below as **decided**). Calls the designer made that the owner did not explicitly rule on are marked **(designer's call)**.

---

## 1. Intent

Attune becomes a subscription app. Couples pay for **depth, AI and extra content**, never for **writing, connecting or safety**. The everyday habits (chat, journal, check-ins, quick actions, light games) stay free because they are what make a couple want to pay. One subscription covers both partners. Nothing either partner has made or answered is ever locked.

**Success:** a couple can use Attune fully together for free, meets premium only when they reach for something deeper, gets a full no-card month to try everything, and is never charged by surprise — including after a pause, an ending or account deletion.

## 2. Goals, non-goals, anti-goals

**Goals**
- Two plans: **Solo** (personal premium) and **Couples** (shared premium for both partners), each monthly and annual, bought through Apple IAP / Google Play Billing via RevenueCat.
- Server-authoritative entitlement: every lock is enforced on the server (RPC, RLS, edge function), not only by hiding UI.
- A 30-day no-card trial granted by our server when a couple links.
- A fair-use daily AI allowance for anyone with premium, tunable on the server.
- The whole system behind one flag; flag off = everything unlocked, exactly as today.

**Non-goals (not in this build)**
- Lifetime plan (later, once cost per couple is measured).
- Web checkout (Stripe/Paystack, mobile money) — possible later addition.
- Regional prices (owner chose one global price; revisit is a store setting).
- A store intro offer / store trial (the trial is ours). A store intro *discount* on the first paid period is an optional later experiment.
- A monthly free AI "taste" for non-premium couples (revisit only if post-trial conversion data asks for it).
- Dating monetisation of any kind.

**Anti-goals — the build fails even if it "works" if:**
- anything in §4.3 (never paywalled) is ever locked, rate-capped by plan, or shows a paywall;
- something a partner already made or answered becomes unreadable or uneditable when premium ends;
- a person is charged after an ending, a pause, or account deletion without being told plainly and given a one-tap way to cancel or switch down;
- two Solo plans can unlock anything that Couples unlocks;
- a paywall appears in the entry flow, at launch, as a pop-up, or before the couple has linked;
- the copy uses guilt, urgency, countdowns, counters ("3 uses left"), or "both of you" instead of the couple's chosen name.

## 3. Plans and prices (decided)

| Plan | Monthly | Annual | Covers |
|---|---|---|---|
| Solo | $3.99 | $29.99 | the buyer's own personal premium only |
| Couples | $9.99 | $69.99 | all premium (Solo's included) for **both** partners of the buyer's current relationship |

- **One global price** in every country, Ghana included. The stores convert to local currency with their own price steps; the owner re-checks the cedi amounts every few months (owner checklist).
- **One subscription group** in each store holding both plans, so a Solo → Couples upgrade is a store upgrade, prorated per day by the store.
- **Apple Family Sharing: off** for both products.
- **Paywall order:** annual first, monthly always visible beside it. No auto-selected annual, no trial that converts to annual.

## 4. What is free and what is premium (decided)

### 4.1 Couples premium (shared, unlocks for both partners)
- **AI:** Ask Attune (assist / understand modes), AI sessions (shared), AI insights about the relationship, AI suggestions and ideas (including Planning AI ideas, `ai-together`), the 36 Questions AI reflection.
- **Games:** 36 Questions; the "get to know each other" games as they ship (Love Map, Scenario, Sliding Scale); the **Spicy and Intimate tones** of This or That and Truth or Dare (decided), and any new packs added later.
- **Pulse:** history, trends, longer views.
- **Planning extras:** AI ideas, templates, bills v2, richer views. **No cap on plans.**
- Everything in Solo, for both partners.

### 4.2 Solo premium (strictly personal)
- Personal Reflection Journal AI (reflections, patterns) — exists today (`analyse-journal-entry`).
- **A new personal Pulse history view**: the buyer's own scores over time, built from `pulse_private_scores` (today it only feeds "Your week"). Small new build, in Phase 3. (decided)
- **Not at launch:** a standalone private Ask Attune (today's Ask Attune works on a chat message inside a relationship, after both consent). It comes later with its own consent and safety review. (decided)
- **Dropped:** "deeper journal search" — journal search shipped free (3c08b3f6), so locking it would be a retroactive lock. **(designer's call)**
- **Rule:** nothing shared, couple-level, or about the partner. A Solo holder gets no shared premium, and a couple where each partner holds Solo still has no Couples features.

### 4.3 Never paywalled (decided; hard rule)
- Chat, and everything in it.
- Writing personal journal entries (unlimited).
- The couples journal (Planning) core: making, opening and editing plans, unlimited.
- Quick actions except Ask Attune: "In a hard moment", "Ask for support", "I noticed", "Share a win".
- The Pulse check-in itself.
- Light games with unlimited plays: This or That and Truth or Dare in the **Connecting, Romantic and Playful** tones (decided), Word Hunt, Snakes and Ladders.
- Journal search as it exists today.
- Seeing your partner's side: their answers, shared notes, calendar, reveals, Stories, check-in reveals.
- **Conflict translator** (free, keeps its existing 30/day limit).
- **Healing** portrait and post-mortem (free, rate-limited like the translator; see §9).
- All safety: quick exit, Safety PIN, crisis resources, safety notifications, the conflict safety check, account deletion, data export, read receipts, quiet hours.
- **Dating Mode**, all of it (its design forbids paywalls of any kind). Daters may buy Solo for personal extras.

### 4.4 The covenant
- **Started finishes:** a game session, AI session or Planning item started while premium was active can always be finished, and its results stay visible to both partners after premium ends. Locks apply only to **starting** new premium things.
- **Made stays:** anything made with premium (AI reflections, insights already generated, templates applied, bills v2 records) stays readable and editable after premium ends. Expiry turns off *new* premium actions, never access to existing data.
- **No retroactive locks:** a feature free at launch is never moved to premium later.
- **Classified when it ships:** a feature not live at launch (Mirror, Paint Ball, Never Have I Ever, Constellation, Dots and Boxes, the held Opinions verdict, a standalone Ask Attune) is ruled free or premium when it ships, by the same rule: deep or AI → premium, light → free. Opinions stays untouched by this build. **(designer's call)**

## 5. Who is covered

- Couples is stored **on the relationship**, Solo **on the person**. "Has Couples" = the person's current relationship (status `active` or `paused`) has an active Couples entitlement or an active trial.
- **One partner pays, both get it.** The other partner sees "Covered by {partner's name}" in the Plan row and is never offered Couples.
- **Linking while subscribed:**
  - one partner has Couples (e.g. from a previous relationship that ended — see §6): their Couples now covers the new relationship;
  - one partner has Solo, the other nothing: the Solo user gets a prorated upgrade offer to Couples that says plainly it covers both of them; no automatic upgrade;
  - both pay separately (two Solos, or two Couples, or Solo + Couples): one plan covers the couple (Couples beats Solo; if equal, the older subscription). The partner whose plan is no longer needed gets a kind message — "You're covered by {name} now" — with a one-tap link to the store's subscription settings and an honest line that their current period has already been paid and cannot be refunded by Attune. **(designer's call: which plan wins)**
- **Payments cannot be pooled or moved between people.** The app never claims to credit one person's payment to another, and cannot cancel anyone's subscription.

## 6. Lifecycle

| Event | What happens |
|---|---|
| **Link (partner accepts)** | Trial granted if eligible (§7). Entitlement re-evaluated as in §5. |
| **Pause** (`pause_relationship`) | Premium unchanged. Plan row: "Paused — your plan is still active", with a cancel link. **(designer's call)** |
| **Ending** (`end_relationship`) or unlink | Shared premium stops for both. The **payer** keeps Solo-level premium while their Couples subscription runs, and is offered a one-tap switch down to Solo or a cancel. The **other partner** gets a gentle explanation (not a lockout) and may buy Solo. Nothing made is locked (§4.4). |
| **Payer deletes account** | Before deletion, the delete screen says plainly that the store subscription keeps charging until cancelled, with a one-tap link to cancel (Apple requires this). After deletion the partner gets the same gentle message as an ending. |
| **Subscription expires / cancelled at period end** | Premium stops at the end of the paid period. Covenant §4.4 applies. Plan row says what ended and offers to resubscribe; no pop-up. |
| **Billing issue / grace period** | Premium continues through the store's grace period; the payer (only) sees a quiet note in the Plan row. **(designer's call)** |
| **Refund** | Premium stops when RevenueCat reports the refund. Covenant applies. |

## 7. Trial (decided)

- **No card.** Our server grants **30 days of Couples premium** the moment the partner accepts the invite. Nothing renews; nothing to cancel.
- **One trial per person, ever.** Relinking with a new partner does not restart it. A couple gets a trial if **at least one** partner has never had one; starting it uses it up for both. **(designer's call on "at least one")**
- **No store trial or intro offer** in App Store Connect / Play Console.
- **Reminders:** a push and an in-app note at **day 25** and on the **last day**, naming the premium features the couple actually used during the trial — names only, never counts ("You've been using AI sessions and Pulse history"). Warm, no urgency language, no countdown. Sent through the existing notification engine, respecting quiet hours. If they used no premium feature, the reminder says what premium includes instead.
- A couple already holding a paid Couples plan at link time gets no trial (nothing to try).
- Solo has no trial.
- **Couples already linked when the flag is turned on** get the 30-day trial once (one-time backfill at flip time, same eligibility rules), so existing and test couples see premium. **(designer's call)**
- **Buying during the trial** is allowed and never hidden. The sheet says plainly: "You're on your free month until {date}. Subscribing now starts your plan today." (There is no store trial to defer the charge.) **(designer's call)**

## 8. Where the paywall appears (decided)

- **Only when someone reaches for something premium.** Premium entry points carry a small **Plus** mark; tapping one opens the paywall sheet (`BottomSheetHeader`, liquid-glass kit): what it does, what Couples includes, "One plan covers {couple name}", annual then monthly, Restore purchases, Terms and Privacy.
- **Never:** in the entry flow, at launch, before linking, as a pop-up or interstitial. Nothing before linking says "AI" except the existing A5 consent line.
- **Settings → Plan row:** current plan, who covers it, trial end date (`MyDateFormat`), manage/cancel (opens the store), restore, switch to Solo where relevant.
- The two trial reminders (§7) and the lifecycle messages (§6) are the only proactive surfaces.
- A Solo holder tapping a Couples-only item sees the upgrade offer (prorated) instead of a fresh purchase.

```
┌───────────────────────────────┐
│ 36 Questions          ✦ Plus  │
└───────────────────────────────┘
        tap ↓
┌─ sheet ───────────────────────┐
│ Go deeper together            │
│ 36 Questions, AI insights,    │
│ Pulse history, more packs     │
│ One plan covers Ama and Kofi  │
│ [ $69.99 / year ]             │
│ [ $9.99 / month ]             │
│ Restore purchases · Terms     │
└───────────────────────────────┘
```

## 9. AI fair use (decided)

- Everyone with premium (paid or trial) gets a **generous daily allowance per AI feature**, which ordinary use never reaches. Same allowance during the trial.
- Pattern: `translator_daily_use` + `reserve_translator_use()` (migration `20261018150200`). Generalise to one per-person, per-feature daily counter with limits read from a server-side config row, so the owner tunes numbers without an app release.
- Hitting the limit: a kind message ("That's a lot for today — more tomorrow."). No counters shown anywhere.
- Healing portrait and post-mortem get a limit through the same mechanism if they don't already have one (none found in `generate-healing-portrait` / `generate-healing-post-mortem`; one Healing journey per relationship may already bound them — builder verifies).
- **Background AI keeps running for every couple** (decided). Message and session analysis (`analyse-message`, `analyse-session`) also feeds free features: the shared Pulse score's chat signals (`compute-pulse`, with its 50-message backlog gate), Ask-2 eligibility, Love Map prompt selection, and the chat safety outbox. So it is not gated; only the **premium screens that show AI output** (insights, AI reflections) are locked. Free couples therefore carry an ongoing analysis cost; the fair-use limits do not apply to background analysis.

## 10. Architecture (approach A, decided)

**Approaches considered**
- **A. Our server is the source of truth (chosen).** RevenueCat webhook → edge function → entitlement table; one SQL check used by every lock; app reads our table for display and uses RevenueCat only to buy, upgrade and restore. Chosen because sharing, the no-card trial, ending/pause rules and RLS are all relationship rules only our database knows, and RLS can't call RevenueCat.
- **B. RevenueCat is the source of truth.** Rejected: RevenueCat only knows the payer, so a mapping table is needed anyway; every AI call would wait on an outside request; RLS can't use it; the trial becomes per-person promotional grants.
- **C. Client-only gating.** Ruled out by kickoff decision 4.

**Shape**
- **RevenueCat app user ID = Supabase `auth.uid()`**, set at login (`Purchases.logIn`) and cleared at logout. RevenueCat transfer behaviour configured so a restore on a different Attune account does not silently move a subscription (owner setting; builder states the exact option).
- **Tables** (names are the builder's; shapes are the design):
  - store subscriptions per person, as reported by RevenueCat (product, period, status, expiry, store, original transaction id);
  - Couples coverage per relationship (which person's subscription covers it, since when);
  - trial grants per person (relationship, started, ends) — one row per person ever;
  - processed webhook events (idempotency).
- **One check**, e.g. `premium_tier(user) → none | solo | couples` (plus a relationship-scoped variant), `SECURITY DEFINER`, used by: locked RPCs, RLS where a table itself is premium, and edge functions via the service role. Returns `couples` for everyone while the flag is off.
- **Webhook edge function:** verifies RevenueCat's authorization header (secret is the owner's), is idempotent on event id, handles INITIAL_PURCHASE, RENEWAL, PRODUCT_CHANGE, CANCELLATION, UNCANCELLATION, EXPIRATION, BILLING_ISSUE, SUBSCRIPTION_PAUSED (Android), TRANSFER, REFUND-equivalent events. Writes state only; never trusts client claims.
- **Linking / ending / deletion hooks:** the accept-invite path (`accept_relationship_invite_v*`), `end_relationship`, `pause_relationship`, and the `delete-account` function re-evaluate coverage and enqueue the §6 messages.
- **App:** `purchases_flutter`; a Riverpod provider over our entitlement state (realtime or refresh on resume/purchase); the paywall sheet; Plan row in Settings; Plus marks on entry points; store-management deep links.
- **Flag:** one `subscriptions_enabled` row in `public.feature_flags`, server-read only (like `ai_capability_enabled`, not client-enumerable). Seeded **on** in development, **off** in production until the owner flips it. Off = everything unlocked as today.

## 11. Constraints

- Store rules: digital features must use store billing; no links to outside payment; Apple requires subscription-management guidance at account deletion; restore purchases must be offered.
- Kickoff standing rules apply in full: migrations get `_grants` siblings and `2027…` timestamps; SQL contracts only on local `attune_spec3a`; no deploys (owner runs them); no `dart format` on existing files; no reading `.env`/credentials; reuse shared widgets (`CircleAppBar`, `BottomSheetHeader`, liquid-glass kit); `MyDateFormat`; `coupleNameProvider`; accessibility (large text, screen-reader labels, reduced motion); Games/Opinions/Profile/`auth_exports.dart` touched only for agreed paywall hooks; shared-file edits (`app.dart`, `app_router.dart`, settings, `main.dart`) kept small and listed.
- **Merge reality:** this branch is cut from `1ddb26c5`; some premium surfaces (Planning bills v2, templates, richer views) exist only on main. Locks for those are wired after main is merged into this branch, or listed for the merge — the builder states which.
- Permanent product constraints: no couple report combining both partners' private insights; safety never depends on an LLM; safety notifications go to the at-risk user only. Paywall copy and reminders never reveal one partner's private use to the other ("features the couple used" means shared features only; personal journal AI use is never named to the partner).

## 12. Phases

Four phases, each through the standing per-phase workflow (plan → build → Opus final review → re-grade → one test-first fix pass → verify):

1. **Entitlement core (server).** Tables, webhook function, `premium_tier` check, trial grant on link, one-time trial backfill at flag flip, lifecycle hooks (link/pause/end/delete), fair-use counter generalised, flag, SQL contract tests.
2. **Purchase layer (app).** `purchases_flutter` setup, entitlement provider, paywall sheet, Settings Plan row, restore, upgrade, "covered by", cancel/switch-down guidance, delete-account notice.
3. **Locks.** Server checks + Plus marks on every §4.1/§4.2 entry point (including the Spicy/Intimate tones), covenant behaviour (started finishes, made stays), the new personal Pulse history view for Solo, user manual topics.
4. **Trial reminders and lifecycle messages.** Day-25 and last-day reminders, ending/expiry/billing-issue messages, copy pass, accessibility pass, owner checklist.

## 13. Left to the builder

Table and function names; webhook event mapping details; exact daily allowance numbers (sensible defaults, server-tunable); the exact list of RPCs/functions that need the check (from §4.1/§4.2); how the app refreshes entitlement state; Plus mark visual within the liquid-glass kit; manual topic wording.

## 14. Owner checklist (owner does these; listed, not done)

- App Store Connect: subscription group with Solo and Couples (monthly + annual each, prices per §3), Family Sharing off, **no intro offer**; Paid Apps agreement, tax, banking; Small Business Program.
- Play Console: the two subscriptions with monthly and annual base plans, **no free-trial offer**.
- RevenueCat: project with both apps; entitlements (`solo`, `couples`); an offering; public SDK keys; webhook URL + authorization header; transfer behaviour setting.
- Sandbox testers (iOS) and license testers (Android).
- Re-check store cedi prices every few months.
- Deploys: migrations, webhook function, updated AI functions, flag flip — commands provided per phase.
