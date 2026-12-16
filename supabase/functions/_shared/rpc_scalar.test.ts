// Run: deno test supabase/functions/_shared/rpc_scalar.test.ts
import { assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { rpcScalar } from "./rpc_scalar.ts";

Deno.test("production PostgREST: a scalar RPC answers with the bare value", () => {
  assertEquals(rpcScalar(true, "ai_capability_enabled"), true);
  assertEquals(rpcScalar(false, "ai_capability_enabled"), false);
  assertEquals(rpcScalar("v3", "ai_current_consent_policy_version"), "v3");
});

Deno.test("pg_rls_client (tests): the value wrapped in [{ fn: value }]", () => {
  assertEquals(
    rpcScalar([{ ai_capability_enabled: true }], "ai_capability_enabled"),
    true,
  );
  assertEquals(
    rpcScalar([{ ai_current_consent_policy_version: "v3" }], "ai_current_consent_policy_version"),
    "v3",
  );
});

Deno.test("anything else is no value, so callers fail closed", () => {
  for (const data of [null, undefined, [], [{}], [null], [{ other: true }]]) {
    assertEquals(rpcScalar(data, "ai_capability_enabled"), undefined);
  }
  // A wrapped value is never read off the wrong key.
  assertEquals(rpcScalar([{ other_fn: true }], "ai_capability_enabled"), undefined);
});
