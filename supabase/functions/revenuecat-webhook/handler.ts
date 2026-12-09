// supabase/functions/revenuecat-webhook/handler.ts
// Subscriptions phase 1 (design §10): RevenueCat tells us something changed
// for a person; we read that person's current entitlements fresh from
// RevenueCat and hand the whole set to subscriptions_sync_user. The event's
// own fields are never trusted for state, so a late, repeated or
// out-of-order event can only re-sync the truth. Logs carry the event type
// and counts only: never tokens, receipts, prices or ids.
import { constantTimeEqual } from "../_shared/attune_auth.ts";

export interface NormalisedEntitlement {
  entitlement: "solo" | "couples";
  product_id: string;
  store: string;
  is_sandbox: boolean;
  period_type: string | null;
  purchased_at: string;
  expires_at: string | null;
  grace_expires_at: string | null;
  will_renew: boolean;
  billing_issue_at: string | null;
}

export interface WebhookDeps {
  /// REVENUECAT_WEBHOOK_AUTH: the exact Authorization header RevenueCat sends.
  authSecret: string | undefined;
  /// GET https://api.revenuecat.com/v1/subscribers/{id}; the parsed body.
  fetchSubscriber: (appUserId: string) => Promise<unknown>;
  recordEvent: (id: string, type: string, appUserId: string | null) => Promise<boolean>;
  /// snapshotAt: when RevenueCat produced the snapshot (its request_date),
  /// so an older read never overwrites a newer one (final review I-1).
  syncUser: (userId: string, entitlements: NormalisedEntitlement[], eventId: string, snapshotAt: string) => Promise<void>;
}

const OUR_ENTITLEMENTS = new Set(["solo", "couples"]);
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

function reply(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json" } });
}

// deno-lint-ignore no-explicit-any
function obj(v: unknown): Record<string, any> | null {
  return v !== null && typeof v === "object" && !Array.isArray(v) ? v as Record<string, unknown> : null;
}

function str(v: unknown): string | null {
  return typeof v === "string" && v.length > 0 ? v : null;
}

/// [fallbackTime] dates an entry RevenueCat sent without a purchase date:
/// keeping it (a paying couple stays covered) beats failing the event.
export function normaliseSubscriber(body: unknown, fallbackTime: string = new Date().toISOString()): NormalisedEntitlement[] {
  const subscriber = obj(obj(body)?.subscriber);
  const entitlements = obj(subscriber?.entitlements);
  if (!entitlements) return [];
  const subscriptions = obj(subscriber?.subscriptions) ?? {};
  const out: NormalisedEntitlement[] = [];
  for (const [id, raw] of Object.entries(entitlements)) {
    const e = obj(raw);
    const productId = str(e?.product_identifier);
    if (!OUR_ENTITLEMENTS.has(id) || !e || !productId) continue;
    const sub = obj(subscriptions[productId]);
    out.push({
      entitlement: id as "solo" | "couples",
      product_id: productId,
      store: str(sub?.store) ?? "UNKNOWN",
      is_sandbox: sub?.is_sandbox === true,
      period_type: str(sub?.period_type),
      // The first purchase, not the latest renewal: purchase_date resets at
      // each renewal, and "the older plan covers" must not swap monthly
      // (final review I-2).
      purchased_at: str(sub?.original_purchase_date) ?? str(e.purchase_date) ?? fallbackTime,
      expires_at: str(e.expires_date),
      grace_expires_at: str(e.grace_period_expires_date),
      will_renew: str(sub?.unsubscribe_detected_at) === null,
      billing_issue_at: str(sub?.billing_issues_detected_at),
    });
  }
  return out;
}

export async function handleRevenueCatWebhook(req: Request, deps: WebhookDeps): Promise<Response> {
  if (req.method !== "POST") return reply({ ok: false }, 405);
  const presented = req.headers.get("Authorization") ?? "";
  if (!deps.authSecret || !presented || !constantTimeEqual(presented, deps.authSecret)) {
    return reply({ ok: false }, 401);
  }

  let event: Record<string, unknown> | null;
  try {
    event = obj(obj(await req.json())?.event);
  } catch {
    event = null;
  }
  const eventId = str(event?.id);
  const eventType = str(event?.type);
  if (!event || !eventId || !eventType) return reply({ ok: false }, 400);
  const appUserId = str(event.app_user_id);

  if (eventType === "TEST") {
    await deps.recordEvent(eventId, eventType, appUserId);
    return reply({ ok: true });
  }

  const ids = new Set<string>();
  const add = (v: unknown) => {
    const s = str(v);
    if (s) ids.add(s);
  };
  add(appUserId);
  for (const key of ["transferred_from", "transferred_to"]) {
    const list = event[key];
    if (Array.isArray(list)) list.forEach(add);
  }
  const users = [...ids].filter((id) => UUID.test(id));
  if (users.length < ids.size) console.log("revenuecat_webhook_skipped_ids", eventType, ids.size - users.length);

  try {
    for (const user of users) {
      const readStarted = new Date().toISOString();
      const body = await deps.fetchSubscriber(user);
      const ms = obj(body)?.request_date_ms;
      const snapshotAt = typeof ms === "number" && Number.isFinite(ms) ? new Date(ms).toISOString() : readStarted;
      await deps.syncUser(user, normaliseSubscriber(body, snapshotAt), eventId, snapshotAt);
    }
    const fresh = await deps.recordEvent(eventId, eventType, appUserId);
    console.log("revenuecat_webhook_synced", eventType, users.length, fresh ? "new" : "replay");
    return reply({ ok: true });
  } catch (error) {
    // Not recorded, so RevenueCat's retry runs it again.
    console.error("revenuecat_webhook_failed", eventType, error instanceof Error ? error.name : typeof error);
    return reply({ ok: false }, 500);
  }
}
