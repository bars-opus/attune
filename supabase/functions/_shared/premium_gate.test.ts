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
