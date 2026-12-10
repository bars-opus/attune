# Subscriptions phase 1 — deploy notes (owner runs these)

Nothing here has been run. Phase 1 is server-only; with `subscriptions_enabled` off (as seeded) the app behaves exactly as today. These deploy when `feat/payments` merges, or earlier against a dev project if you want to test the webhook.

## 1. Migrations (8 files, in order)

```
20270110100000_subscriptions_flags_fair_use.sql
20270110100010_subscriptions_flags_fair_use_grants.sql
20270110100020_subscription_entitlements.sql
20270110100030_subscription_entitlements_grants.sql
20270110100040_subscription_trials.sql
20270110100050_subscription_trials_grants.sql
20270110100060_subscription_sync.sql
20270110100070_subscription_sync_grants.sql
```

```bash
supabase db push
```

## 2. Edge functions

```bash
supabase functions deploy revenuecat-webhook
supabase functions deploy generate-healing-portrait
supabase functions deploy generate-healing-post-mortem
```

`revenuecat-webhook` has `verify_jwt = false` in `supabase/config.toml` (RevenueCat is the caller; the function checks the header itself).

## 3. Secrets (you choose/fetch the values)

```bash
supabase secrets set REVENUECAT_WEBHOOK_AUTH='Bearer <a long random string you make up>'
supabase secrets set REVENUECAT_SECRET_API_KEY='<RevenueCat secret API key (v1), project settings → API keys>'
```

## 4. RevenueCat dashboard → Integrations → Webhooks

- URL: `https://<project-ref>.supabase.co/functions/v1/revenuecat-webhook`
- Authorization header value: exactly the `REVENUECAT_WEBHOOK_AUTH` value above (including `Bearer `).
- Send a test event: it should answer 200 and a row with type `TEST` appears in `public.revenuecat_webhook_events`.
- App user IDs: the app (phase 2) logs in to RevenueCat with the Supabase user id.

## 5. Turning it on (when phases 2–3 are in)

```sql
-- dev: count sandbox purchases too
update public.feature_flags set enabled = true where key = 'subscriptions_accept_sandbox';
-- switch subscriptions on
update public.feature_flags set enabled = true where key = 'subscriptions_enabled';
-- immediately after: give couples already linked their 30-day trial (safe to re-run)
select public.backfill_relationship_trials();
```

Production: leave `subscriptions_accept_sandbox` off.

## 6. Tuning the daily AI allowance (any time, no release)

```sql
select * from public.ai_fair_use_limits;
update public.ai_fair_use_limits set daily_limit = 15, updated_at = now() where feature = 'healing_portrait';
```

Seeded: ask_attune 50, ai_session 20, ai_together 30, journal_reflection 30, thirty_six_reflection 10, healing_portrait 10, healing_post_mortem 10. Only the two Healing ones are wired in phase 1; the rest are wired in phase 3.
