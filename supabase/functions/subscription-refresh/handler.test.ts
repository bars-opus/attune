// supabase/functions/subscription-refresh/handler.test.ts
import { assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import type { NormalisedEntitlement } from "../revenuecat-webhook/handler.ts";
import { handleSubscriptionRefresh, type RefreshDeps } from "./handler.ts";

const A = "11111111-1111-4111-8111-111111111111";
const B = "22222222-2222-4222-8222-222222222222";

function deps(over: Partial<RefreshDeps> = {}) {
  const fetched: string[] = [];
  const synced: { user: string; ents: NormalisedEntitlement[]; eventId: string; at: string }[] = [];
  const d: RefreshDeps = {
    userId: () => Promise.resolve(A),
    fetchSubscriber: (id) => {
      fetched.push(id);
      return Promise.resolve({
        request_date_ms: Date.UTC(2027, 0, 1),
        subscriber: {
          entitlements: { couples: { product_identifier: "attune_couples_annual", purchase_date: "2026-12-01T00:00:00Z" } },
          subscriptions: {},
        },
      });
    },
    syncUser: (user, ents, eventId, at) => {
      synced.push({ user, ents, eventId, at });
      return Promise.resolve();
    },
    ...over,
  };
  return { d, fetched, synced };
}

const post = (body: unknown = {}) =>
  new Request("http://x/subscription-refresh", { method: "POST", body: JSON.stringify(body) });

Deno.test("refresh_requires_user", async () => {
  const { d, fetched } = deps({ userId: () => Promise.resolve(null) });
  const res = await handleSubscriptionRefresh(post(), d);
  assertEquals(res.status, 401);
  assertEquals(fetched, []);
});

Deno.test("refresh_rejects_get", async () => {
  const { d } = deps();
  const res = await handleSubscriptionRefresh(new Request("http://x", { method: "GET" }), d);
  assertEquals(res.status, 405);
});

Deno.test("refresh_syncs_caller_only", async () => {
  const { d, fetched, synced } = deps();
  const res = await handleSubscriptionRefresh(post({ user_id: B, app_user_id: B }), d);
  assertEquals(res.status, 200);
  assertEquals(await res.json(), { ok: true });
  assertEquals(fetched, [A]);
  assertEquals(synced.length, 1);
  assertEquals(synced[0].user, A);
  assertEquals(synced[0].ents.map((e) => e.entitlement), ["couples"]);
  assertEquals(synced[0].at, new Date(Date.UTC(2027, 0, 1)).toISOString());
  assertEquals(synced[0].eventId, "app_refresh");
});

Deno.test("refresh_upstream_failure_502", async () => {
  const { d, synced } = deps({ fetchSubscriber: () => Promise.reject(new Error("revenuecat_500")) });
  const res = await handleSubscriptionRefresh(post(), d);
  assertEquals(res.status, 502);
  assertEquals(await res.json(), { ok: false });
  assertEquals(synced, []);
});
