# Payments kickoff: Attune subscription (handoff, 2026-12-06)

You are starting the subscription/paywall work for Attune in a separate worktree. A different session keeps working on `main` at the same time. This note is everything you need. Decisions in it can change during this session if the owner says so: treat them as the starting position, not as law.

## Where you are

- **Worktree:** `/Users/user/attune/.worktrees/payments`
- **Branch:** `feat/payments`, cut from main at `1ddb26c5` (2026-12-06).
- **Main repo:** `/Users/user/attune`. Main keeps moving; this branch is merged back later, the way Games was (`feat/games-advance`, merged as 7202854b).
- **Memory:** your Claude memory folder is separate from the main session's, so the standing rules are copied below.

## The product and stack

- Attune is a relationship app for couples: chat, Planning (a couples journal), a personal Reflection Journal, Games, AI insights, safety features, and Dating mode (off in production).
- It is pre-launch: there are no released builds to stay compatible with, and server and app ship together.
- Stack: Flutter 3.29 / Dart 3.7, Riverpod 2.6, Supabase (Postgres, plpgsql RPCs, RLS, edge functions, pg_cron), GoRouter, OneSignal.
- Architecture specs live in `lib/architecture/*.md`.

## Decisions so far (owner, 2026-12-06)

1. **Subscription-based app, about $9/month.** Store prices come from fixed price points, so confirm whether that means $8.99 or $9.99 in App Store Connect. Regional prices still to be decided (see the open tension below).
2. **Billing goes through Apple In-App Purchase and Google Play Billing, via RevenueCat** (the `purchases_flutter` package). Not Apple Pay, and not Stripe or Paystack inside the app:
   - store rules require store billing for digital features;
   - the owner's other app uses Stripe/Paystack because it books real-world services, and that code does not carry over;
   - a web checkout through Stripe or Paystack is a possible later addition, not part of launch.
3. **Free trial: one month,** set up as an introductory offer in App Store Connect and Play Console. The length is a store setting, changeable without code.
4. **Entitlement is checked on the server.**
   - A RevenueCat webhook goes to a Supabase edge function, which writes the subscription state into a table.
   - Locked RPCs and RLS policies check that table. Hiding a button in the app is not enough.
   - The app reads RevenueCat for showing the paywall and restoring purchases.
5. **Which features are locked is not decided yet.** Working that out with the owner is the first job of this session.

## Pricing principles already in the repo

These are in `docs/superpowers/research/2026-10-16-couples-research/06-synthesis-roadmap.md`, lines ~380–395 and Q8 at ~630. Read that section. In short:

- One subscription covers both partners, priced to the relationship. One person pays, both get it, and one cancellation cancels for both.
- Never paywall seeing your partner's side: their answers, shared notes, the shared calendar.
- No retroactive paywalls and no taking back features that were free.
- No surprise charges. Offer a monthly option, and the trial never silently converts to annual.
- Premium buys depth and permanence (packs, richer artefacts, backup), never access, the basics or safety.
- No ads, no data sales.
- Q8 recommends one couples plan (monthly + annual + lifetime), a free core, and a cheaper Personal-mode plan.
- **Open tension, raise it with the owner:** the research says "pricing that fits Ghana first", with reviewers naming $2–5/month as fair, and mentions local currency and mobile money. The owner chose about $9/month. Regional store pricing (a lower Ghana price point) may settle this; ask.

## Never paywalled (hard rules)

- Safety is never paywalled: quick exit, the Safety PIN, crisis resources, safety notifications, the conflict safety check, account deletion, and data export.
- The permanent product constraints apply as they always have. The main ones:
  - no couple report that combines both partners' private insights;
  - safety notifications go to the at-risk user only;
  - the safety system never depends on an LLM.

## Open questions for the owner (bring them one at a time)

- What is free and what is premium. Go feature by feature, using the principles above.
- What one subscription for two people means in practice:
  - who pays;
  - what happens when partners unlink, or the relationship ends or is paused (Spec 3a lifecycle);
  - Apple Family Sharing on or off.
- Expiry: features go read-only, never data loss.
- Plans: monthly only, or also annual and lifetime.
- Personal mode, for someone using Attune before their partner joins.
- Where the paywall appears, and how it fits the entry flow.
- Whether Dating mode is priced separately.
- AI cost per active couple during the trial: is a cap needed?

## How to work (standing rules from the owner)

- **Start with `superpowers:brainstorming`.** Get a written design approved before building, and tell the owner how many phases or waves there will be before building starts.
- **Per-phase workflow:**
  - an Opus builder plans (`writing-plans`) and builds;
  - an Opus final review;
  - re-grade the findings by their effect on users;
  - one fix pass, each fix test-first (RED → GREEN);
  - verify;
  - only then move on.
- **Commits:** ask before committing, even on this branch. Never push to `main` or merge; the owner decides.
- **Deploys:** none. The owner runs `supabase db push`, edge function deploys, and flag changes; you give the commands.
- **Migrations:**
  - every migration gets a `_grants` sibling;
  - use `2027…` timestamps so they sort after anything main adds, which avoids the rename Games needed at merge;
  - put the feature behind a flag, seeded as the owner decides.
- **SQL contracts:** run only on the local database `attune_spec3a`. Never `attune_test`, never the hosted database.
- **Formatting:** never `dart format` existing files (the repo uses an older formatter); format only new files.
- **Secrets:** don't read `.env` or credentials. The RevenueCat keys and webhook secret are the owner's to set.
- **Shared widgets:** search for and reuse them, never build a second version (`CircleAppBar`, `BottomSheetHeader`, `SearchFormField`, the liquid-glass kit). Every screen with a text field unfocuses when you tap outside it.
- **Copy:**
  - display dates with `MyDateFormat`;
  - refer to the couple by their chosen name (`coupleNameProvider`), not "both of you";
  - write plain, warm wording with no guilt mechanics.
- **Accessibility:** large text, screen-reader labels, and motion that respects reduced motion.
- **Off-limits:** don't touch Games, Opinions, Profile or `auth_exports.dart` beyond the paywall hooks the design agrees.
- **Merge risk:** keep edits to shared files small and listed (`lib/app/app.dart`, `lib/app/routing/app_router.dart`, settings, `main.dart`). Main is changing them too.
- **Known test failures that are not yours:**
  - `planning_recent_test` and `planning_list_actions_motion_test` fail between 00:00 and 03:00 local time;
  - a quiet-hours test fails at night;
  - a chat scroll test fails near midnight;
  - 3 healing goldens fail. Never update them.
- **Reading Flutter test output:** `tr '\r' '\n' < LOG | grep -E "\[E\]$|All tests passed|Some tests failed"`

## Owner-side setup (the owner does this, you list it)

- **App Store Connect:**
  - a subscription group and product;
  - the introductory offer (1-month free trial);
  - the Paid Apps agreement, tax and banking;
  - the Small Business Program (15%).
- **Play Console:** the subscription product, base plan and free-trial offer.
- **RevenueCat:**
  - a project with the iOS and Android apps;
  - an entitlement (e.g. `premium`) and an offering;
  - the public SDK keys;
  - the webhook URL and authorization header.
- Sandbox testers on iOS and license testers on Android.
