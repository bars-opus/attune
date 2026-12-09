// supabase/functions/subscription-refresh/handler.ts
// Subscriptions phase 2: after a purchase or restore the app asks the
// server to re-read the caller from RevenueCat (the webhook's own path), so
// a purchase the webhook hasn't delivered yet still shows. Only the
// signed-in caller is ever synced; any id in the body is ignored. Logs
// carry outcomes only, never ids.
import { syncFromRevenueCat, type SyncDeps } from "../revenuecat-webhook/sync.ts";

export interface RefreshDeps extends SyncDeps {
  /// The JWT's user id; null when the token is missing or invalid.
  userId: () => Promise<string | null>;
}

function reply(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json" } });
}

export async function handleSubscriptionRefresh(req: Request, deps: RefreshDeps): Promise<Response> {
  if (req.method !== "POST") return reply({ ok: false }, 405);
  const userId = await deps.userId();
  if (!userId) return reply({ ok: false }, 401);
  try {
    await syncFromRevenueCat(userId, deps, "app_refresh");
    return reply({ ok: true });
  } catch (error) {
    console.error("subscription_refresh_failed", error instanceof Error ? error.name : typeof error);
    return reply({ ok: false }, 502);
  }
}
