// supabase/functions/_shared/premium_gate.test.ts
import { assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { premiumDenied } from "./premium_gate.ts";

Deno.test("gate_allows", async () => {
  const res = await premiumDenied({ premiumAllows: () => Promise.resolve(true) }, "u1", "couples");
  assertEquals(res, null);
});

Deno.test("gate_402_shape", async () => {
  const seen: string[] = [];
  const res = await premiumDenied({
    premiumAllows: (u, need) => {
      seen.push(`${u}:${need}`);
      return Promise.resolve(false);
    },
  }, "u1", "solo");
  assertEquals(seen, ["u1:solo"]);
  assertEquals(res?.status, 402);
  assertEquals(await res?.json(), { error: true, code: "PREMIUM_REQUIRED", need: "solo" });
});

Deno.test("gate_fails_open", async () => {
  const res = await premiumDenied({ premiumAllows: () => Promise.reject(new Error("db down")) }, "u1", "couples");
  assertEquals(res, null);
});

Deno.test("gate_without_dep_and_env_fails_open", async () => {
  // No dep and no service-role env (tests): allowed, as today.
  const res = await premiumDenied({}, "u1", "couples");
  assertEquals(res, null);
});

Deno.test("gate_reads_scalar_and_row_shapes", async () => {
  const client = (data: unknown) => ({ rpc: () => Promise.resolve({ data, error: null }) });
  assertEquals(await premiumDenied({ premiumClient: client(true) }, "u1", "couples"), null);
  assertEquals(await premiumDenied({ premiumClient: client([{ premium_allows: true }]) }, "u1", "couples"), null);
  assertEquals((await premiumDenied({ premiumClient: client(false) }, "u1", "couples"))?.status, 402);
  assertEquals((await premiumDenied({ premiumClient: client([{ premium_allows: false }]) }, "u1", "couples"))?.status, 402);
});

// Subscriptions phase 4: a start with a feature asks premium_allows_noting,
// which notes the use during the free month (names for the reminders).
Deno.test("feature_calls_allows_noting", async () => {
  const calls: Array<[string, Record<string, unknown>]> = [];
  const client = {
    rpc: (fn: string, args: Record<string, unknown>) => {
      calls.push([fn, args]);
      return Promise.resolve({ data: true, error: null });
    },
  };
  assertEquals(await premiumDenied({ premiumClient: client }, "u1", "couples", "ask_attune"), null);
  assertEquals(calls, [["premium_allows_noting", { p_user: "u1", p_need: "couples", p_feature: "ask_attune" }]]);
});

Deno.test("no_feature_calls_premium_allows", async () => {
  const calls: string[] = [];
  const client = {
    rpc: (fn: string) => {
      calls.push(fn);
      return Promise.resolve({ data: [{ premium_allows: false }], error: null });
    },
  };
  assertEquals((await premiumDenied({ premiumClient: client }, "u1", "solo"))?.status, 402);
  assertEquals(calls, ["premium_allows"]);
});

Deno.test("noting_failure_fails_open", async () => {
  const client = { rpc: () => Promise.resolve({ data: null, error: { message: "boom" } }) };
  assertEquals(await premiumDenied({ premiumClient: client }, "u1", "couples", "ai_sessions"), null);
});

Deno.test("injected_check_receives_feature", async () => {
  const seen: string[] = [];
  await premiumDenied({
    premiumAllows: (u, need, feature) => {
      seen.push(`${u}:${need}:${feature}`);
      return Promise.resolve(true);
    },
  }, "u1", "couples", "ai_ideas");
  assertEquals(seen, ["u1:couples:ai_ideas"]);
});
