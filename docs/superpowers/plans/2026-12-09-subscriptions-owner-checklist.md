# Subscriptions — owner checklist (everything you run, in order)

These are all the owner-side steps for subscriptions, Phases 1–4, in the order to run them. The detail for each step is in the per-phase deploy notes (`2026-12-09-subscriptions-phase{1,2,3,4}-deploy-notes.md`). None of this has been run.

## A. Stores and RevenueCat (design §14), before any build that sells

1. **App Store Connect:**
   - one subscription group with Solo and Couples, each monthly and annual: `attune_solo_monthly` $3.99, `attune_solo_annual` $29.99, `attune_couples_monthly` $9.99, `attune_couples_annual` $69.99;
   - Couples ranked above Solo;
   - Family Sharing **off**;
   - **no intro offer**.
2. **App Store Connect agreements:** the Paid Apps agreement, tax and banking, and the Small Business Program.
3. **Play Console:** the two subscriptions with monthly and annual base plans, **no free-trial offer**.
4. **RevenueCat:**
   - one project with both apps;
   - entitlements `solo` and `couples`;
   - copy the public SDK keys (`appl_…`, `goog_…`);
   - Restore behavior = **"Keep with original App User ID"**.
5. **Testers:** sandbox testers (iOS) and license testers (Android).
6. **Prices:** re-check the cedi prices in both stores every few months.

## B. Server (in one push when `feat/payments` merges)

7. `supabase db push`. The 20 subscription migrations, `20270110100000` … `20270110100350`, apply in filename order with their `_grants` siblings.
8. Secrets:
   - `REVENUECAT_WEBHOOK_AUTH` ('Bearer <your long random string>');
   - `REVENUECAT_SECRET_API_KEY`.
9. Functions: `supabase functions deploy revenuecat-webhook subscription-refresh ai-assist ai-understand ai-sessions ai-together analyse-journal-entry generate-healing-portrait generate-healing-post-mortem`.
10. **RevenueCat → Integrations → Webhooks:**
    - URL `https://<project-ref>.supabase.co/functions/v1/revenuecat-webhook`;
    - the authorization header = the `REVENUECAT_WEBHOOK_AUTH` value;
    - send a test event and expect 200.
11. **Check the cron job:** `select jobname, schedule from cron.job where jobname = 'enqueue-trial-reminders';`

## C. App build

12. `cd ios && pod install` (`purchases_flutter`).
13. Build with `--dart-define=REVENUECAT_IOS_KEY=appl_…` and `--dart-define=REVENUECAT_ANDROID_KEY=goog_…`.

## D. Turning it on

14. **Development:**
    - `update public.feature_flags set enabled = true where key = 'subscriptions_accept_sandbox';`
    - `update public.feature_flags set enabled = true where key = 'subscriptions_enabled';`
    - immediately after: `select public.backfill_relationship_trials();` (gives couples already linked their free month; safe to re-run).
15. **Sandbox run-through:**
    - Phase 2 notes, items 9–15: purchase, covered by a partner, redundant plan, restore, upgrade, ending, delete;
    - Phase 3 notes, items 4–9: locks and marks;
    - Phase 4 notes, items 4–10: reminders and notes.
16. **Production:**
    - `subscriptions_accept_sandbox` **off**;
    - `subscriptions_enabled` on only when you're ready;
    - then the backfill once.

## E. Open decisions (yours)

- **Copy:**
  - the Plus lines (Phase 3 notes);
  - the reminder and note words (Phase 4 notes; one SQL function);
  - "more game tones" for the lock screen.
- **What's locked:**
  - "Richer views" / the calendar month: not locked;
  - date-idea plans: free;
  - the plan gallery: locked.
- **Chat follow-ups once your chat edits land:**
  - the Ask Attune tray mark;
  - the chat game picker's mark;
  - a one-line free-month note in the chat.
- **The AI allowance:** tune `public.ai_fair_use_limits` any time (Phase 1 notes, item 6).
