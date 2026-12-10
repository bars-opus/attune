# Subscriptions Phase 2 — deploy notes (owner runs these)

Phase 2 adds the app's purchase layer. With `subscriptions_enabled` off, nothing new is visible: no Plan row, no paywall, no delete notice. RevenueCat is configured and logged in only when the build carries a key.

## Before the app build

1. **Database:** `supabase db push` applies `20270110100100_subscription_state_names.sql` and its `_grants` sibling. These come on top of Phase 1's 8 migrations, if those aren't pushed yet. `my_subscription_state` gains `relationship_id` and `coverer_name`.
2. **Functions:** `supabase functions deploy subscription-refresh revenuecat-webhook`. The webhook now uses the shared `sync.ts`; its behaviour is unchanged. `subscription-refresh` needs `REVENUECAT_SECRET_API_KEY`, the same secret the webhook uses.
3. **iOS pods:** `cd ios && pod install`. This picks up `purchases_flutter` 11.0.7.

## Store setup

4. **Products:** create the same four subscription products in App Store Connect and in Google Play, in one subscription group / one subscription:
   - `attune_solo_monthly` ($3.99)
   - `attune_solo_annual` ($29.99)
   - `attune_couples_monthly` ($9.99)
   - `attune_couples_annual` ($69.99)

   On iOS, put Couples at a higher level than Solo in the group so Solo→Couples is an upgrade. On Play, each product needs a base plan; the app strips the `:basePlan` suffix.
5. **RevenueCat restore behaviour (required, Spec §10):** Project settings → Restore behavior = **"Keep with original App User ID"**. The default ("Transfer to new App User ID") would let anyone tapping Restore on a shared Apple ID / Google account (an ex-partner, a shared iPad) silently take the payer's subscription. With this setting, the wrong account sees "No purchases found for this account."
6. **RevenueCat entitlements:** `solo` (both Solo products) and `couples` (both Couples products). The app looks up products by id, so offerings aren't needed.
7. **Family Sharing:** off. Turn off any store intro offer (the trial is our own).

## Build

8. Pass the public SDK keys with `--dart-define=REVENUECAT_IOS_KEY=appl_…` and `--dart-define=REVENUECAT_ANDROID_KEY=goog_…`. Without a key, the paywall says "Plans aren't available on this build."

## Sandbox test (flag on, `subscriptions_accept_sandbox` on)

9. **Fresh pair:** link two accounts. Each sees Settings → Plan: "Couples — free month until …".
10. **Buy Couples:** A buys Couples annual. The sheet closes with "You're all set." and A's Plan shows "Couples — yearly" and "Renews on …". B's Plan shows "A's plan covers {couple}." with no prices.
11. **Redundant plan:** B buys Couples too. B sees the redundant notice with a manage link; A stays "own".
12. **Cancel and restore:** cancelling the store sheet shows no message. Restore on a fresh install of the same store account shows "Restored.".
13. **Solo → Couples:** a Solo user's Couples purchase upgrades. On Play this is a replacement, with the Solo time credited.
14. **After ending:** end the relationship as the Couples payer. Plan shows "Your Couples plan is for two…" with "Switch to Solo".
15. **Delete account:** the payer's delete confirmation shows the store notice and "Manage subscription".
16. Turn `subscriptions_accept_sandbox` off again before release.
