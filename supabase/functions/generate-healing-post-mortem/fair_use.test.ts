// Subscriptions phase 1 (design §9): Healing stays free but sits on the
// daily AI allowance (healing_post_mortem). Reserved only right before a real
// provider call; a limit hit answers 429 with the kind line; an error
// reading the allowance lets the person through (a hard moment, and free).
import { assert, assertEquals, assertStringIncludes } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { handlePostMortem } from "./post_mortem_handler.ts";
import { fakeClient } from "../_shared/test_support/fake_supabase.ts";
import { journey, ORDINARY, spyDeps, userWith } from "../_shared/test_support/healing_fakes.ts";
import { FAIR_USE_MESSAGE } from "../_shared/healing_ai_gate.ts";

const U = { id: "u1" };

Deno.test("limit_hit_returns_429_without_provider", async () => {
  const spy = spyDeps();
  const asked: string[] = [];
  const admin = fakeClient();
  const res = await handlePostMortem(userWith(journey({ reflection_answers: ORDINARY })).client, admin.client, U, "j1", {
    ...spy.deps,
    reserveAiUse: (userId, feature) => {
      asked.push(`${userId}:${feature}`);
      return Promise.resolve(false);
    },
  });
  assertEquals(res.status, 429);
  assertEquals(await res.json(), { error: true, code: "RATE_LIMITED", message: FAIR_USE_MESSAGE });
  assertEquals(FAIR_USE_MESSAGE, "That's a lot for today — more tomorrow.");
  assertEquals(asked, ["u1:healing_post_mortem"]);
  assertEquals(spy.prompts.length, 0, "the provider was called");
  assert(!admin.calls.some((c) => c.op === "upsert"), "a job row was written");
});

Deno.test("cache_hit_does_not_reserve", async () => {
  const spy = spyDeps();
  let reserved = 0;
  const admin = fakeClient((call) =>
    call.table === "healing_generation_jobs" && call.op === "select"
      ? { data: { output_observation: "Cached.", output_confidence: "low", output_reflection_prompt: "P" }, error: null }
      : { data: null, error: null }
  );
  const res = await handlePostMortem(userWith(journey({ reflection_answers: ORDINARY })).client, admin.client, U, "j1", {
    ...spy.deps,
    reserveAiUse: () => {
      reserved++;
      return Promise.resolve(false);
    },
  });
  assertEquals(res.status, 200);
  assertEquals(reserved, 0);
  assertEquals(spy.prompts.length, 0);
});

Deno.test("reserve_error_allows", async () => {
  const spy = spyDeps();
  const res = await handlePostMortem(userWith(journey({ reflection_answers: ORDINARY })).client, fakeClient().client, U, "j1", {
    ...spy.deps,
    reserveAiUse: () => Promise.reject(new Error("rpc down")),
  });
  assertEquals(res.status, 200);
  assertEquals((await res.json()).status, "completed");
  assertEquals(spy.prompts.length, 1);
});

Deno.test("index_wires_reserve", async () => {
  const src = await Deno.readTextFile(new URL("./index.ts", import.meta.url));
  assertStringIncludes(src, "reserveAiUse");
  assertStringIncludes(src, "reserve_ai_use");
  assertStringIncludes(src, "healing_post_mortem");
});
