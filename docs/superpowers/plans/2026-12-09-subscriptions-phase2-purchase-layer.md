# Subscriptions Phase 2 — Purchase layer (app) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans (owner chose: native build, one Opus final review, re-grade, one test-first fix pass). Steps use checkbox (`- [ ]`) syntax.

**Goal:** A person can see their plan, buy Solo or Couples (monthly or annual), restore, upgrade, and is told kindly when their plan is no longer needed or keeps charging — with the server's `my_subscription_state` as the only truth the app shows.

**Architecture:** RevenueCat's Flutter SDK sits behind a small `PurchasesSdk` interface (the `PushSdk` pattern), logged in as the Supabase user id whenever the signed-in person changes. The app never decides entitlement from the SDK: after any purchase or restore it calls a new `subscription-refresh` edge function (re-reads the caller from RevenueCat and runs `subscriptions_sync_user`, the same path as the webhook) and then re-reads `my_subscription_state`. One paywall sheet and one Plan screen read a single Riverpod provider. With `enabled = false` nothing in this phase is visible.

**Tech Stack:** Flutter 3.29 / Dart 3.7, Riverpod 2.6, `purchases_flutter` (RevenueCat), Supabase edge functions (Deno).

**Spec:** `docs/superpowers/specs/2026-12-09-subscriptions-design.md` (§3, §5, §6, §8). Phase 1 plan + ledger rulings in `docs/superpowers/plans/2026-12-09-subscriptions-phase1-entitlement-core.md`.

## Global Constraints

- Worktree `feat/payments`; ask the owner before each commit (one ask at the end of the phase); never push/merge/deploy.
- **No `dart format` on existing files**; format only new files.
- Reuse: `BottomSheetHeader`, `CircleAppBar`, `FlowPrimaryButton` / `FlowSecondaryButton` (`lib/features/auth/sign_up/presentation/widgets/flow_buttons.dart`), `showTermsSheet` / `showPrivacySheet` (same file), `MyDateFormat` (`lib/core/utils/date_formatter.dart`), `coupleNameProvider` + `coupleLabel`/`coupleInSentence` (`lib/core/providers/couple_name_provider.dart`). No second version of any of them.
- Shared-file edits kept to: `pubspec.yaml`/`pubspec.lock` (the dependency), `lib/core/config/env.dart` (2 keys), `lib/app/app.dart` (start the identity sync, one line), `lib/features/settings/screens/settings_screen.dart` + `settings_data.dart` (one Plan row), `lib/features/settings/widgets/delete_account_action.dart` (one notice), `lib/app/routing/app_router.dart` (one route). List them in the final report.
- Copy (exact where given): no urgency, no counters, no guilt; the couple's chosen name, never "both of you"; dates via `MyDateFormat.toDate`.
- Accessibility: large text (no fixed heights on text rows), every tappable has a semantic label, motion respects `MediaQuery.disableAnimations`.
- Keys: `REVENUECAT_IOS_KEY`, `REVENUECAT_ANDROID_KEY` via `--dart-define` (`Env`). Absent key ⇒ the SDK is never configured and purchase entry points say "Plans aren't available on this build." (exact).
- Product ids (owner creates in the stores; constants in one file): `attune_solo_monthly`, `attune_solo_annual`, `attune_couples_monthly`, `attune_couples_annual`; RevenueCat entitlements `solo`, `couples`; offering `default` with packages `$rc_monthly`/`$rc_annual` per plan is NOT assumed — the app finds packages by product id.

## Review Focus

1. **Flag off ⇒ nothing new appears** (no Plan row, no paywall, no SDK calls beyond configure/logIn). — Task 3 test `disabled_state_hides_everything`, Task 5 test `plan_row_hidden_when_disabled`.
2. **The SDK is logged in as the right person before any purchase.** Sign-out logs out; switching accounts never carries a purchase to the wrong account. — Task 1 tests `login_follows_user`, `logout_on_sign_out`; Task 4 test `purchase_waits_for_login`.
3. **A purchase the server hasn't seen yet still shows correctly** (webhook lag): after purchase the app refreshes through the server, never trusts the SDK alone. — Task 4 test `purchase_then_refresh_then_reread`.
4. **User cancels the store sheet** ⇒ no error message, sheet stays. — Task 4 test `cancelled_purchase_is_quiet`.
5. **Covered partner never sees prices as if they must pay**, and a redundant payer is told kindly with a manage link, never a lockout. — Task 5 tests `covered_partner_sees_no_buy`, `redundant_notice_has_manage_link`.

---

### Task 1: The SDK seam and identity sync

**Files:**
- Modify: `pubspec.yaml` (`flutter pub add purchases_flutter` — latest compatible; record the version), `lib/core/config/env.dart` (`revenueCatIosKey`, `revenueCatAndroidKey`, nullable when empty, like `oneSignalAppId`)
- Create: `lib/features/subscriptions/data/purchases_sdk.dart`, `lib/features/subscriptions/data/subscription_products.dart`, `lib/features/subscriptions/data/purchases_identity.dart`
- Modify: `lib/app/app.dart` (one line: `ref.read(purchasesIdentityProvider)` where OneSignal is started)
- Test: `test/features/subscriptions/purchases_identity_test.dart`

**Interfaces:**
- `abstract class PurchasesSdk { bool get configured; Future<void> configure(String apiKey); Future<void> logIn(String appUserId); Future<void> logOut(); Future<String?> currentAppUserId(); Future<List<PlanPackage>> packages(); Future<PurchaseOutcome> purchase(PlanPackage p, {String? upgradeFromProductId}); Future<void> restore(); Future<String?> managementUrl(); }`
- `class PlanPackage { final String productId; final String priceString; final PlanKind kind; final PlanPeriod period; final Object raw; }`, `enum PlanKind { solo, couples }`, `enum PlanPeriod { monthly, annual }`.
- `enum PurchaseOutcome { purchased, cancelled, pending, failed }`.
- `RevenueCatPurchasesSdk implements PurchasesSdk` (all `purchases_flutter` calls live only here; `PlatformException` with `PurchasesErrorCode.purchaseCancelledError` ⇒ `cancelled`, `paymentPendingError` ⇒ `pending`; Android upgrade uses `GoogleProductChangeInfo(oldProductId, prorationMode: immediateWithTimeProration)`).
- `FakePurchasesSdk` in the test folder (records calls).
- `purchasesSdkProvider = Provider<PurchasesSdk>` (override in tests); `purchasesIdentityProvider = Provider<PurchasesIdentity>`; `PurchasesIdentity` configures once with the platform key (no key ⇒ stays unconfigured), then follows `currentUserProvider`: user ⇒ `logIn(user.id)`; null after a user ⇒ `logOut()`. Exposes `Future<void> ready` that completes after the current user's `logIn` (Task 4 awaits it).
- `subscription_products.dart`: the four product ids and `PlanKind`/`PlanPeriod` mapping (`kindOf(productId)`, `periodOf(productId)`).

- [ ] Step 1: failing tests — `login_follows_user` (provider container with fake sdk; set user A ⇒ `logIn(A)`; switch to B ⇒ `logIn(B)`), `logout_on_sign_out` (A then null ⇒ `logOut()` once), `no_key_never_configures` (key null ⇒ no configure/logIn), `ready_completes_after_login`, `product_mapping` (four ids map; unknown ⇒ null).
- [ ] Step 2: run, expect FAIL (`flutter test test/features/subscriptions/purchases_identity_test.dart`).
- [ ] Step 3: implement; add the dependency; `cd ios && pod install` is the **owner's** step (list it), do not run.
- [ ] Step 4: run, expect PASS; `flutter analyze --no-pub lib/features/subscriptions test/features/subscriptions` no issues.

---

### Task 2: `subscription-refresh` — the caller re-syncs themselves

**Files:**
- Create: `supabase/functions/subscription-refresh/handler.ts`, `index.ts`, `handler.test.ts`; Modify: `supabase/config.toml` (`verify_jwt = true`), `.github/workflows/tests.yml` (test + check lines)
- Create: `supabase/migrations/20270110100100_subscription_state_names.sql` + `…100110_…_grants.sql` (re-create `my_subscription_state` adding two keys)
- Modify: `supabase/tests/subscription_tier_contracts.sql` (new assertions)

**Interfaces:**
- `handleSubscriptionRefresh(req, deps: RefreshDeps)`; `RefreshDeps { userId: () => Promise<string | null>; fetchSubscriber; syncUser }` — the same `fetchSubscriber` / `syncUser` / snapshot-time logic as the webhook: **extract** `syncFromRevenueCat(userId, deps)` into `revenuecat-webhook/sync.ts` and use it from both (the webhook's tests must still pass unchanged).
- POST only; no user ⇒ 401; success ⇒ `200 {ok:true}`; RevenueCat failure ⇒ `502 {ok:false}`. Rate: at most one call per user per 10 s is not needed (RevenueCat rate limits suffice) — **no** limiter.
- `my_subscription_state()` gains `relationship_id` (caller's current relationship or null) and `coverer_name` (the covering partner's `public.users.display_name`, only when `covered_by_partner`; else null). Nothing else changes.

- [ ] Step 1: failing tests — Deno: `refresh_requires_user` (401), `refresh_syncs_caller_only` (fetch called with the JWT user id, never a body-supplied id), `refresh_upstream_failure_502`; webhook suite unchanged green. SQL: `state_names` (B covered by A: `coverer_name = 'A'`, `relationship_id = R`; A's own: `coverer_name` null).
- [ ] Step 2: run, expect FAIL. Step 3: implement + apply migration on `attune_spec3a`. Step 4: PASS; full `deno-w9` line green.

---

### Task 3: Subscription state in the app

**Files:**
- Create: `lib/features/subscriptions/data/subscription_state.dart`, `lib/features/subscriptions/data/subscription_repository.dart`, `lib/features/subscriptions/presentation/subscription_providers.dart`
- Test: `test/features/subscriptions/subscription_state_test.dart`

**Interfaces:**
- `class SubscriptionState { bool enabled; PremiumTier tier; PlanSource? source; bool coveredByPartner; String? covererName; DateTime? trialEndsAt; bool relationshipPaused; bool redundant; bool upgradeOffer; String? relationshipId; MyPlan? mine; factory fromJson(Map<String,dynamic>); static const disabled; }`, `enum PremiumTier { none, solo, couples }`, `enum PlanSource { own, partner, trial }`, `class MyPlan { PlanKind entitlement; String productId; String store; DateTime? expiresAt; bool willRenew; bool billingIssue; bool inGrace; }`. Unknown/absent values parse safely (unknown tier ⇒ `none`; malformed ⇒ `SubscriptionState.disabled` and the error is logged by kind only).
- `SubscriptionRepository { Future<SubscriptionState> fetch(); Future<void> refreshFromStore(); }` — `rpc('my_subscription_state')`; `functions.invoke('subscription-refresh')`.
- `subscriptionStateProvider = FutureProvider.autoDispose<SubscriptionState>` keyed implicitly on `currentUserProvider` (watch it); signed out ⇒ `disabled`. `subscriptionControllerProvider` with `Future<void> refresh()` = `refreshFromStore()` then `ref.invalidate(subscriptionStateProvider)`.
- [ ] Steps: failing tests `parses_full_state`, `parses_covered_partner`, `unknown_tier_is_none`, `malformed_is_disabled`, `disabled_state_hides_everything` (`SubscriptionState.disabled.enabled == false`), `signed_out_is_disabled` → implement → PASS.

---

### Task 4: The paywall sheet

**Files:**
- Create: `lib/features/subscriptions/presentation/paywall_sheet.dart`, `lib/features/subscriptions/presentation/paywall_copy.dart`
- Test: `test/features/subscriptions/paywall_sheet_test.dart`

**Interfaces:**
- `Future<void> showPaywallSheet(BuildContext context, {required PaywallTopic topic})`; `enum PaywallTopic { couples, solo }` — `couples` for any shared/couple premium entry (phase 3 passes it), `solo` for personal-only entries.
- Content (exact copy in `paywall_copy.dart`):
  - Title `Go deeper together` (couples) / `More for you` (solo).
  - Couples lines: `36 Questions, AI insights and sessions, Pulse history, more packs` and `One plan covers {coupleLabel}` (via `coupleNameProvider(relationshipId)`; no relationship ⇒ omit the line).
  - Solo lines: `Journal reflections and your own Pulse history` and `Just for you — {coupleInSentence} features need Couples` only when in a relationship.
  - Trial (source == trial): `You're on your free month until {MyDateFormat.toDate(trialEndsAt)}. Subscribing now starts your plan today.`
  - Buttons: annual first then monthly, each `"{price} / year"` / `"{price} / month"` from the store; `FlowPrimaryButton` for annual, `FlowSecondaryButton` for monthly.
  - Footer: `Restore purchases` · `Terms` (`showTermsSheet`) · `Privacy` (`showPrivacySheet`).
  - Covered by partner (topic couples): no buy buttons; `{covererName} already covers {coupleLabel}.`
  - Upgrade (upgradeOffer && topic couples): buttons are the Couples packages, purchase passes `upgradeFromProductId: mine.productId`, plus line `Your Solo time left counts toward it.`
  - SDK unconfigured: `Plans aren't available on this build.`; packages empty/failed: `Plans couldn't load. Try again in a moment.` with a retry `TextButton`.
- Purchase: await `purchasesIdentity.ready` → `sdk.purchase` → `purchased`/`pending` ⇒ `subscriptionController.refresh()` then close with a `SnackBar` `You're all set.` (purchased) / `We'll unlock it as soon as the store confirms.` (pending); `cancelled` ⇒ nothing; `failed` ⇒ inline `That didn't go through. Nothing was charged.`
- Restore: `sdk.restore()` → `refresh()` → SnackBar `Restored.` or, when tier stays `none`, `No purchases found for this account.`
- [ ] Steps: failing widget tests (fake sdk + overridden providers) `shows_annual_first`, `couples_line_uses_couple_name`, `trial_line_with_date`, `covered_partner_sees_no_buy`, `upgrade_passes_old_product`, `purchase_waits_for_login`, `purchase_then_refresh_then_reread`, `cancelled_purchase_is_quiet`, `failed_purchase_message`, `restore_none_found`, `unconfigured_message`, `large_text_no_overflow` (textScaler 2.0) → implement → PASS.

---

### Task 5: Plan row and Plan screen

**Files:**
- Create: `lib/features/subscriptions/presentation/plan_screen.dart`
- Modify: `settings_screen.dart` / `settings_data.dart` (one `SettingsConfig` row `Plan`, built by the screen like `howYouUse`, shown only when `state.enabled` and signed in), `app_router.dart` (route `/settings/plan`)
- Test: `test/features/subscriptions/plan_screen_test.dart`

**Content (exact copy):**
- Row subtitle: `Free` / `Solo` / `Couples` / `Couples — free month until {date}` / `Couples — covered by {name}`.
- Screen states:
  - none: `You're on the free plan.` + `See plans` (opens paywall couples) + `Restore purchases`.
  - trial: `Your free month runs until {date}.` + `See plans`.
  - own (mine != null): plan name + period, `Renews on {date}` or `Ends on {date}` (will_renew false), `Manage in the App Store` / `Manage in Google Play` (opens `managementUrl`), `Restore purchases`.
  - billing issue / in grace (payer only): `There's a problem with your payment. Your plan stays on while the store retries.` + manage link.
  - partner covers: `{name}'s plan covers {coupleLabel}.` — no prices.
  - redundant: `{name}'s plan already covers {coupleLabel}, so yours isn't needed right now. Attune can't cancel it for you — you can in your store settings. The time already paid can't be refunded by Attune.` + manage link.
  - paused (any source): extra line `Paused — your plan is still active.`
  - after an ending, payer still on Couples (mine.entitlement couples && relationshipId null): `Your Couples plan is for two. You can switch to Solo or cancel in your store settings.` + `Switch to Solo` (opens paywall solo) + manage link.
- [ ] Steps: failing tests `plan_row_hidden_when_disabled`, `row_subtitles` (each case), `free_state`, `trial_state_date`, `own_renews_and_manage`, `billing_issue_payer_only`, `covered_partner_sees_no_buy`, `redundant_notice_has_manage_link`, `paused_line`, `after_ending_switch_to_solo`, `large_text_no_overflow` → implement → PASS.

---

### Task 6: Delete-account notice, phase checks

**Files:**
- Modify: `lib/features/settings/widgets/delete_account_action.dart` (one notice block)
- Test: `test/features/subscriptions/delete_account_notice_test.dart`
- Create: `docs/superpowers/plans/2026-12-09-subscriptions-phase2-deploy-notes.md`

- Notice (shown in the delete confirmation only when `state.enabled && state.mine != null`): `Deleting your account doesn't cancel your {plan} plan — the store keeps charging until you cancel it.` + `Manage subscription` (opens `managementUrl`). Nothing else in deletion changes.
- [ ] Steps: failing tests `notice_when_paying`, `no_notice_when_not_paying`, `no_notice_when_disabled` → implement → PASS.
- [ ] Phase gate: targeted tests per task green; full `flutter test` — no failures beyond the known flakes (kickoff list); `flutter analyze --no-pub lib test` — no new issues vs. baseline count recorded before Task 1; SQL suite no new FAIL; `deno-w9` lines green.
- [ ] Deploy notes: migration push, `supabase functions deploy subscription-refresh revenuecat-webhook`, `--dart-define=REVENUECAT_IOS_KEY=… --dart-define=REVENUECAT_ANDROID_KEY=…`, `cd ios && pod install`, store product ids to create, sandbox testing steps.
