// Subscriptions phase 1 (design §10): the RevenueCat webhook. Pure tests
// with fake deps; no database or network.
// Run: deno test --allow-read --allow-env revenuecat-webhook/handler.test.ts
import { assert, assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { handleRevenueCatWebhook, normaliseSubscriber, type NormalisedEntitlement, type WebhookDeps } from "./handler.ts";

const SECRET = "Bearer rc-test-secret";
const U1 = "5b500000-0000-0000-0000-0000000000a1";
const U2 = "5b500000-0000-0000-0000-0000000000b2";

const SUBSCRIBER = {
  request_date_ms: 1797000000000,
  subscriber: {
    entitlements: {
      couples: {
        expires_date: "2027-01-10T10:00:00Z",
        grace_period_expires_date: null,
        purchase_date: "2026-12-10T10:00:00Z",
        product_identifier: "attune_couples_monthly",
      },
      pro_legacy: {
        expires_date: "2027-01-10T10:00:00Z",
        grace_period_expires_date: null,
        purchase_date: "2026-12-10T10:00:00Z",
        product_identifier: "legacy",
      },
    },
    subscriptions: {
      attune_couples_monthly: {
        original_purchase_date: "2026-11-10T10:00:00Z",
        store: "APP_STORE",
        is_sandbox: true,
        period_type: "normal",
        unsubscribe_detected_at: "2026-12-12T10:00:00Z",
        billing_issues_detected_at: null,
      },
    },
  },
};

interface Calls {
  fetched: string[];
  synced: Array<{ userId: string; entitlements: NormalisedEntitlement[]; eventId: string; snapshotAt: string }>;
  recorded: string[];
}

function fakeDeps(over: Partial<WebhookDeps> = {}): { deps: WebhookDeps; calls: Calls } {
  const calls: Calls = { fetched: [], synced: [], recorded: [] };
  const deps: WebhookDeps = {
    authSecret: SECRET,
    fetchSubscriber: (id) => {
      calls.fetched.push(id);
      return Promise.resolve(SUBSCRIBER);
    },
    recordEvent: (id) => {
      calls.recorded.push(id);
      return Promise.resolve(true);
    },
    syncUser: (userId, entitlements, eventId, snapshotAt) => {
      calls.synced.push({ userId, entitlements, eventId, snapshotAt });
      return Promise.resolve();
    },
    ...over,
  };
  return { deps, calls };
}

function post(body: unknown, auth: string | null = SECRET, method = "POST"): Request {
  const headers = new Headers({ "content-type": "application/json" });
  if (auth !== null) headers.set("Authorization", auth);
  return new Request("http://x/revenuecat-webhook", {
    method,
    headers,
    body: method === "GET" ? undefined : typeof body === "string" ? body : JSON.stringify(body),
  });
}

const event = (type: string, extra: Record<string, unknown> = {}) => ({
  api_version: "1.0",
  event: { id: `evt-${type}`, type, app_user_id: U1, ...extra },
});

Deno.test("rejects_without_secret", async () => {
  const { deps, calls } = fakeDeps({ authSecret: undefined });
  const res = await handleRevenueCatWebhook(post(event("INITIAL_PURCHASE")), deps);
  assertEquals(res.status, 401);
  assertEquals(calls.fetched.length + calls.synced.length + calls.recorded.length, 0);
});

Deno.test("rejects_empty_secret", async () => {
  const { deps, calls } = fakeDeps({ authSecret: "" });
  const res = await handleRevenueCatWebhook(post(event("INITIAL_PURCHASE"), ""), deps);
  assertEquals(res.status, 401);
  assertEquals(calls.fetched.length, 0);
});

Deno.test("rejects_wrong_header", async () => {
  const { deps, calls } = fakeDeps();
  const res = await handleRevenueCatWebhook(post(event("INITIAL_PURCHASE"), "Bearer nope"), deps);
  assertEquals(res.status, 401);
  assertEquals(calls.fetched.length, 0);
});

Deno.test("rejects_get", async () => {
  const { deps } = fakeDeps();
  const res = await handleRevenueCatWebhook(post(null, SECRET, "GET"), deps);
  assertEquals(res.status, 405);
});

Deno.test("bad_body_400", async () => {
  const { deps, calls } = fakeDeps();
  assertEquals((await handleRevenueCatWebhook(post("not json"), deps)).status, 400);
  assertEquals((await handleRevenueCatWebhook(post({ event: { type: "RENEWAL" } }), deps)).status, 400);
  assertEquals(calls.synced.length, 0);
});

Deno.test("test_event_recorded", async () => {
  const { deps, calls } = fakeDeps();
  const res = await handleRevenueCatWebhook(post(event("TEST")), deps);
  assertEquals(res.status, 200);
  assertEquals(calls.recorded, ["evt-TEST"]);
  assertEquals(calls.synced.length, 0);
});

Deno.test("syncs_app_user", async () => {
  const { deps, calls } = fakeDeps();
  const res = await handleRevenueCatWebhook(post(event("INITIAL_PURCHASE")), deps);
  assertEquals(res.status, 200);
  assertEquals(calls.fetched, [U1]);
  assertEquals(calls.synced.length, 1);
  assertEquals(calls.synced[0].userId, U1);
  assertEquals(calls.synced[0].eventId, "evt-INITIAL_PURCHASE");
  assertEquals(calls.synced[0].entitlements.map((e) => e.entitlement), ["couples"]);
  assertEquals(calls.recorded, ["evt-INITIAL_PURCHASE"]);
});

Deno.test("transfer_syncs_both", async () => {
  const { deps, calls } = fakeDeps();
  const res = await handleRevenueCatWebhook(
    post(event("TRANSFER", { app_user_id: undefined, transferred_from: [U1], transferred_to: [U2] })),
    deps,
  );
  assertEquals(res.status, 200);
  assertEquals(calls.synced.map((s) => s.userId).sort(), [U1, U2].sort());
});

Deno.test("skips_anonymous_id", async () => {
  const { deps, calls } = fakeDeps();
  const res = await handleRevenueCatWebhook(post(event("INITIAL_PURCHASE", { app_user_id: "$RCAnonymousID:abc" })), deps);
  assertEquals(res.status, 200);
  assertEquals(calls.fetched.length, 0);
});

Deno.test("fetch_failure_500_and_not_recorded", async () => {
  const { deps, calls } = fakeDeps({ fetchSubscriber: () => Promise.reject(new Error("down")) });
  const res = await handleRevenueCatWebhook(post(event("RENEWAL")), deps);
  assertEquals(res.status, 500);
  assertEquals(calls.recorded.length, 0);
  assertEquals(calls.synced.length, 0);
});

Deno.test("replayed_event_ok", async () => {
  const { deps, calls } = fakeDeps({ recordEvent: () => Promise.resolve(false) });
  const a = await handleRevenueCatWebhook(post(event("RENEWAL")), deps);
  const b = await handleRevenueCatWebhook(post(event("RENEWAL")), deps);
  assertEquals([a.status, b.status], [200, 200]);
  assertEquals(calls.synced.length, 2);
  assertEquals(calls.synced[0].entitlements, calls.synced[1].entitlements);
});

Deno.test("normalise_maps_fields", () => {
  const out = normaliseSubscriber(SUBSCRIBER);
  assertEquals(out.length, 1);
  const e = out[0];
  assertEquals(e.entitlement, "couples");
  assertEquals(e.product_id, "attune_couples_monthly");
  assertEquals(e.store, "APP_STORE");
  assertEquals(e.is_sandbox, true);
  assertEquals(e.period_type, "normal");
  assertEquals(e.purchased_at, "2026-11-10T10:00:00Z", "the first purchase, not the latest renewal (review I-2)");
  assertEquals(e.expires_at, "2027-01-10T10:00:00Z");
  assertEquals(e.will_renew, false);
  assertEquals(e.billing_issue_at, null);
});

Deno.test("normalise_grace_and_billing", () => {
  const s = structuredClone(SUBSCRIBER);
  s.subscriber.entitlements.couples.grace_period_expires_date = "2027-01-20T10:00:00Z" as unknown as null;
  s.subscriber.subscriptions.attune_couples_monthly.billing_issues_detected_at = "2027-01-10T11:00:00Z" as unknown as null;
  s.subscriber.subscriptions.attune_couples_monthly.unsubscribe_detected_at = null as unknown as string;
  const e = normaliseSubscriber(s)[0];
  assertEquals(e.grace_expires_at, "2027-01-20T10:00:00Z");
  assertEquals(e.billing_issue_at, "2027-01-10T11:00:00Z");
  assertEquals(e.will_renew, true);
});

Deno.test("normalise_tolerates_junk", () => {
  assertEquals(normaliseSubscriber(null), []);
  assertEquals(normaliseSubscriber({ subscriber: { entitlements: "x" } }), []);
  // An entitlement whose product has no subscription record still counts,
  // with the store unknown rather than dropped.
  const e = normaliseSubscriber({
    subscriber: {
      entitlements: { solo: { expires_date: null, purchase_date: "2026-12-01T00:00:00Z", product_identifier: "p" } },
      subscriptions: {},
    },
  });
  assertEquals(e.length, 1);
  assertEquals(e[0].store, "UNKNOWN");
  assert(e[0].expires_at === null);
});

Deno.test("snapshot_time_from_request_date", async () => {
  const { deps, calls } = fakeDeps();
  await handleRevenueCatWebhook(post(event("RENEWAL")), deps);
  assertEquals(calls.synced[0].snapshotAt, new Date(1797000000000).toISOString());
});

Deno.test("snapshot_time_falls_back_to_before_the_read", async () => {
  const before = Date.now();
  const { deps, calls } = fakeDeps({ fetchSubscriber: () => Promise.resolve({ subscriber: SUBSCRIBER.subscriber }) });
  await handleRevenueCatWebhook(post(event("RENEWAL")), deps);
  const t = Date.parse(calls.synced[0].snapshotAt);
  assert(t >= before - 1 && t <= Date.now(), "taken just before the REST read");
});

Deno.test("normalise_purchase_date_fallbacks", () => {
  const s = structuredClone(SUBSCRIBER);
  // No original_purchase_date: the entitlement's purchase_date.
  delete (s.subscriber.subscriptions.attune_couples_monthly as Record<string, unknown>).original_purchase_date;
  assertEquals(normaliseSubscriber(s)[0].purchased_at, "2026-12-10T10:00:00Z");
  // Neither: the entry is kept (a paying couple stays covered), dated by the fallback.
  (s.subscriber.entitlements.couples as Record<string, unknown>).purchase_date = null;
  const e = normaliseSubscriber(s, "2027-01-01T00:00:00.000Z");
  assertEquals(e.length, 1);
  assertEquals(e[0].purchased_at, "2027-01-01T00:00:00.000Z");
});
