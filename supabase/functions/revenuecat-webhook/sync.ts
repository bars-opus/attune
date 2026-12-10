// supabase/functions/revenuecat-webhook/sync.ts
// One person's re-sync from RevenueCat, shared by the webhook and
// subscription-refresh (Subscriptions phase 2): read the subscriber fresh,
// date the snapshot by RevenueCat's request_date (else the moment before
// the read), and hand the whole set to subscriptions_sync_user.
import { normaliseSubscriber, type WebhookDeps } from "./handler.ts";

export type SyncDeps = Pick<WebhookDeps, "fetchSubscriber" | "syncUser">;

export async function syncFromRevenueCat(userId: string, deps: SyncDeps, eventId: string): Promise<void> {
  const readStarted = new Date().toISOString();
  const body = await deps.fetchSubscriber(userId);
  // deno-lint-ignore no-explicit-any
  const ms = (body !== null && typeof body === "object" ? (body as Record<string, any>).request_date_ms : undefined);
  const snapshotAt = typeof ms === "number" && Number.isFinite(ms) ? new Date(ms).toISOString() : readStarted;
  await deps.syncUser(userId, normaliseSubscriber(body, snapshotAt), eventId, snapshotAt);
}
