// ai-assist edge function tests (Plan A, Task 6). Spec §4.1, §5.1-§5.3,
// §7.3, §9, §11.
//
// Follows this repo's established pattern (analyse-message/index.test.ts,
// ai_context_loader.test.ts): no HTTP-mocking framework -- test the
// exported functions directly, against a real Postgres connection to the
// throwaway attune_test database via test_support/pg_rls_client.ts's
// real-RLS adapter, with fake callGemini/searchMapbox injected through
// AssistDeps.
//
// processAssistRequest (not handleRequest) is the entry point under test:
// handleRequest's only extra responsibility is calling userScopedClient(),
// which needs a real signed JWT verified against a running GoTrue -- not
// available in this environment (see user_scoped_client.test.ts's own
// note). processAssistRequest receives the {client, user} context
// directly, exactly mirroring what userScopedClient would have produced.
//
// Requires: scripts/local_pg_setup.sh --no-tests
// Run: deno test --allow-net --allow-env --allow-read --allow-sys
//        supabase/functions/ai-assist/index.test.ts

import { assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import {
  processAssistRequest,
  validateAssistRequest,
  validateIdeasOutput,
  validateNearbyCategoryOutput,
  AssistDeps,
} from "./index.ts";
import {
  getSharedPgClient,
  makeRlsClientForUser,
  makeServiceRoleClient,
  serviceRoleQuery,
} from "../_shared/test_support/pg_rls_client.ts";

const REL_T6 = "a6100000-0000-0000-0000-000000000001";
const USER_T6_A = "a6100000-0000-0000-0000-00000000000a";
const USER_T6_B = "a6100000-0000-0000-0000-00000000000b";
const MSG_TARGET = "a6100000-0000-0000-0000-000000000101";

async function resetFixtures(): Promise<void> {
  await serviceRoleQuery(`DELETE FROM public.ai_assist_drafts WHERE relationship_id = $1`, [REL_T6]);
  await serviceRoleQuery(`DELETE FROM public.ai_assistant_usage WHERE relationship_id = $1`, [REL_T6]);
  await serviceRoleQuery(`DELETE FROM public.ai_processing_consent_events WHERE relationship_id = $1`, [REL_T6]);
  await serviceRoleQuery(`DELETE FROM public.messages WHERE relationship_id = $1`, [REL_T6]);
  await serviceRoleQuery(`DELETE FROM public.relationships WHERE id = $1`, [REL_T6]);
  await serviceRoleQuery(`DELETE FROM public.users WHERE id IN ($1, $2)`, [USER_T6_A, USER_T6_B]);
  await serviceRoleQuery(`DELETE FROM auth.users WHERE id IN ($1, $2)`, [USER_T6_A, USER_T6_B]);
  await serviceRoleQuery(
    `INSERT INTO auth.users (id, email) VALUES ($1, $2), ($3, $4)`,
    [USER_T6_A, "ai6_a@t.test", USER_T6_B, "ai6_b@t.test"],
  );
  await serviceRoleQuery(
    `INSERT INTO public.users (id, phone, display_name) VALUES
      ($1, '+15551116001', 'T6A'), ($2, '+15551116002', 'T6B')`,
    [USER_T6_A, USER_T6_B],
  );
  await serviceRoleQuery(
    `INSERT INTO public.relationships (id, user_a, user_b, status) VALUES ($1, $2, $3, 'active')`,
    [REL_T6, USER_T6_A, USER_T6_B],
  );
  await serviceRoleQuery(
    `INSERT INTO public.messages
      (id, relationship_id, sender_id, client_message_id, content, source)
     VALUES ($1, $2, $3, gen_random_uuid(), 'want to get dinner tonight?', 'native')`,
    [MSG_TARGET, REL_T6, USER_T6_B],
  );
}

async function grantDualConsent(): Promise<void> {
  const clientA = await makeRlsClientForUser(USER_T6_A);
  const clientB = await makeRlsClientForUser(USER_T6_B);
  await clientA.rpc("record_ai_processing_consent", {
    p_relationship_id: REL_T6,
    p_action: "granted",
    p_idempotency_key: crypto.randomUUID(),
  });
  await clientB.rpc("record_ai_processing_consent", {
    p_relationship_id: REL_T6,
    p_action: "granted",
    p_idempotency_key: crypto.randomUUID(),
  });
}

function makeReq(body: unknown): Request {
  return new Request("http://localhost/ai-assist", {
    method: "POST",
    body: JSON.stringify(body),
  });
}

function neverCalledGemini(): AssistDeps["callGemini"] {
  return () => {
    throw new Error("callGemini must not be called for this test case");
  };
}

function neverCalledMapbox(): AssistDeps["searchMapbox"] {
  return () => {
    throw new Error("searchMapbox must not be called for this test case");
  };
}

const validIdeasBody = () => ({
  request_id: crypto.randomUUID(),
  message_id: MSG_TARGET,
  assist_kind: "ideas",
  user_instruction: null,
  requester_location: null,
});

// ---------------------------------------------------------------------------
// Request validation -- fails before any DB/provider work.
// ---------------------------------------------------------------------------

Deno.test("a request missing message_id is rejected INVALID_INPUT before any DB/provider work", () => {
  const result = validateAssistRequest({
    request_id: crypto.randomUUID(),
    assist_kind: "ideas",
  });
  assertEquals(result.ok, false);
});

Deno.test("a request with an extra unknown field is rejected", () => {
  const result = validateAssistRequest({
    ...validIdeasBody(),
    unexpected_field: "hello",
  });
  assertEquals(result.ok, false);
});

Deno.test("a request with an unknown field inside requester_location is rejected", () => {
  const result = validateAssistRequest({
    request_id: crypto.randomUUID(),
    message_id: MSG_TARGET,
    assist_kind: "nearby",
    user_instruction: null,
    requester_location: { latitude: 1, longitude: 1, accuracy_m: 5, extra: "x" },
  });
  assertEquals(result.ok, false);
});

Deno.test({
  name: "assist_kind: 'nearby' with requester_location: null is rejected LOCATION_REQUIRED, no provider call",
  fn: async () => {
    await resetFixtures();
    await grantDualConsent();
    const client = await makeRlsClientForUser(USER_T6_A);
    const response = await processAssistRequest(
      makeReq({
        request_id: crypto.randomUUID(),
        message_id: MSG_TARGET,
        assist_kind: "nearby",
        user_instruction: null,
        requester_location: null,
      }),
      { client: client as never, user: { id: USER_T6_A } },
      { callGemini: neverCalledGemini(), searchMapbox: neverCalledMapbox() },
    );
    assertEquals(response.status, 400);
    const body = await response.json();
    assertEquals(body.code, "LOCATION_REQUIRED");
  },
});

// ---------------------------------------------------------------------------
// Consent gating -- before quota, before any provider call.
// ---------------------------------------------------------------------------

Deno.test({
  name: "consent not yet granted returns CONSENT_REQUIRED and performs no provider call, no usage row",
  fn: async () => {
    await resetFixtures();
    // Deliberately do NOT grant consent.
    const client = await makeRlsClientForUser(USER_T6_A);
    const response = await processAssistRequest(
      makeReq(validIdeasBody()),
      { client: client as never, user: { id: USER_T6_A } },
      { callGemini: neverCalledGemini(), searchMapbox: neverCalledMapbox() },
    );
    assertEquals(response.status, 403);
    const body = await response.json();
    assertEquals(body.code, "CONSENT_REQUIRED");

    const usageRows = await serviceRoleQuery(
      `SELECT * FROM public.ai_assistant_usage WHERE relationship_id = $1`,
      [REL_T6],
    );
    assertEquals(usageRows.length, 0);
  },
});

// ---------------------------------------------------------------------------
// Target load failure -- before quota is reserved.
// ---------------------------------------------------------------------------

Deno.test({
  name: "a target that fails loadAiAssistantTarget returns TARGET_UNAVAILABLE before quota is reserved",
  fn: async () => {
    await resetFixtures();
    await grantDualConsent();
    const client = await makeRlsClientForUser(USER_T6_A);
    const response = await processAssistRequest(
      makeReq({ ...validIdeasBody(), message_id: crypto.randomUUID() }),
      { client: client as never, user: { id: USER_T6_A } },
      { callGemini: neverCalledGemini(), searchMapbox: neverCalledMapbox() },
    );
    assertEquals(response.status, 404);
    const body = await response.json();
    assertEquals(body.code, "TARGET_UNAVAILABLE");

    const usageRows = await serviceRoleQuery(
      `SELECT * FROM public.ai_assistant_usage WHERE relationship_id = $1`,
      [REL_T6],
    );
    assertEquals(usageRows.length, 0);
  },
});

// ---------------------------------------------------------------------------
// Successful Ideas call.
// ---------------------------------------------------------------------------

Deno.test({
  name: "a successful Ideas call inserts exactly one ai_assist_drafts row and returns its contents, never auto-posting a message",
  fn: async () => {
    await resetFixtures();
    await grantDualConsent();
    const client = await makeRlsClientForUser(USER_T6_A);
    const serviceClient = await makeServiceRoleClient();

    const fakeGemini: AssistDeps["callGemini"] = () => Promise.resolve({
      reply_text: "How about that new ramen place downtown?",
      suggested_planning_item: null,
    });

    const response = await processAssistRequest(
      makeReq(validIdeasBody()),
      { client: client as never, user: { id: USER_T6_A } },
      { callGemini: fakeGemini, searchMapbox: neverCalledMapbox(), serviceClient: serviceClient as never },
    );

    assertEquals(response.status, 200);
    const body = await response.json();
    assertEquals(body.reply_text, "How about that new ramen place downtown?");
    assertEquals(body.suggested_planning_item, null);

    const draftRows = await serviceRoleQuery(
      `SELECT * FROM public.ai_assist_drafts WHERE relationship_id = $1`,
      [REL_T6],
    );
    assertEquals(draftRows.length, 1);
    assertEquals(draftRows[0].reply_text, "How about that new ramen place downtown?");

    const messageRows = await serviceRoleQuery(
      `SELECT * FROM public.messages WHERE relationship_id = $1 AND message_origin = 'attune_assist'`,
      [REL_T6],
    );
    assertEquals(messageRows.length, 0);
  },
});

// ---------------------------------------------------------------------------
// Nearby category allowlist enforcement -- the highest-priority mutation
// target. An out-of-allowlist category from Gemini must never reach
// Mapbox.
// ---------------------------------------------------------------------------

Deno.test({
  name: "a successful Nearby call with a fake Gemini response outside the allowlisted category set is rejected server-side, never forwarded to Mapbox",
  fn: async () => {
    await resetFixtures();
    await grantDualConsent();
    const client = await makeRlsClientForUser(USER_T6_A);
    const serviceClient = await makeServiceRoleClient();

    const fakeGemini: AssistDeps["callGemini"] = () => Promise.resolve({
      category: "bar_or_nightclub", // NOT in the fixed allowlist
    });

    const response = await processAssistRequest(
      makeReq({
        request_id: crypto.randomUUID(),
        message_id: MSG_TARGET,
        assist_kind: "nearby",
        user_instruction: null,
        requester_location: { latitude: 5.6, longitude: -0.19, accuracy_m: 20 },
      }),
      { client: client as never, user: { id: USER_T6_A } },
      { callGemini: fakeGemini, searchMapbox: neverCalledMapbox(), serviceClient: serviceClient as never },
    );

    assertEquals(response.status, 422);
    const body = await response.json();
    assertEquals(body.code, "UNSUPPORTED_REQUEST");
  },
});

Deno.test({
  name: "a successful Nearby call with an allowlisted category DOES call Mapbox and returns its sources",
  fn: async () => {
    await resetFixtures();
    await grantDualConsent();
    const client = await makeRlsClientForUser(USER_T6_A);
    const serviceClient = await makeServiceRoleClient();

    const fakeGemini: AssistDeps["callGemini"] = () => Promise.resolve({ category: "cafe" });
    let mapboxCalled = false;
    const fakeMapbox: AssistDeps["searchMapbox"] = (category) => {
      mapboxCalled = true;
      assertEquals(category, "cafe");
      return Promise.resolve([
        {
          provider_id: "mbx.place.1",
          name: "Third Place Coffee",
          formatted_address: "12 Liberation Rd",
          category: "cafe",
          map_url: "https://www.mapbox.com/search/mbx.place.1",
        },
      ]);
    };

    const response = await processAssistRequest(
      makeReq({
        request_id: crypto.randomUUID(),
        message_id: MSG_TARGET,
        assist_kind: "nearby",
        user_instruction: null,
        requester_location: { latitude: 5.6, longitude: -0.19, accuracy_m: 20 },
      }),
      { client: client as never, user: { id: USER_T6_A } },
      { callGemini: fakeGemini, searchMapbox: fakeMapbox, serviceClient: serviceClient as never },
    );

    assertEquals(mapboxCalled, true);
    assertEquals(response.status, 200);
    const body = await response.json();
    assertEquals(body.sources.length, 1);
    assertEquals(body.sources[0].name, "Third Place Coffee");
    // Never a coordinate/distance leak into the response.
    assertEquals("distance" in body.sources[0], false);
    assertEquals("latitude" in body.sources[0], false);
  },
});

// ---------------------------------------------------------------------------
// Provider-start marker -- a retry of an already-claimed request_id must
// never dispatch to Gemini/Mapbox again.
// ---------------------------------------------------------------------------

Deno.test({
  name: "handleIdeas claims the provider-start marker before calling Gemini, not after",
  fn: async () => {
    await resetFixtures();
    await grantDualConsent();
    const client = await makeRlsClientForUser(USER_T6_A);
    const serviceClient = await makeServiceRoleClient();
    const requestId = crypto.randomUUID();

    // A fake Gemini that reads the marker's own state at the moment it is
    // invoked: if handleIdeas claims before dispatching (as required),
    // provider_started_at must already be non-null by the time this
    // runs. This proves ORDERING, not just that the guard exists
    // somewhere -- a guard added after the callGemini call would pass a
    // "does it ever get called" test but fail this one.
    const orderCheckingGemini: AssistDeps["callGemini"] = async () => {
      const rows = await serviceRoleQuery(
        `SELECT provider_started_at FROM public.ai_assistant_usage WHERE request_id = $1`,
        [requestId],
      );
      assertEquals(rows.length, 1);
      assertEquals(rows[0].provider_started_at !== null, true);
      return { reply_text: "ordering check ok", suggested_planning_item: null };
    };

    const response = await processAssistRequest(
      makeReq({ ...validIdeasBody(), request_id: requestId }),
      { client: client as never, user: { id: USER_T6_A } },
      {
        callGemini: orderCheckingGemini,
        searchMapbox: neverCalledMapbox(),
        serviceClient: serviceClient as never,
      },
    );

    assertEquals(response.status, 200);
  },
});

Deno.test({
  name: "handleNearby's Gemini-then-Mapbox pair shares ONE provider-start claim, not two",
  fn: async () => {
    await resetFixtures();
    await grantDualConsent();
    const client = await makeRlsClientForUser(USER_T6_A);
    const serviceClient = await makeServiceRoleClient();
    const requestId = crypto.randomUUID();

    const fakeGemini: AssistDeps["callGemini"] = () => Promise.resolve({ category: "cafe" });
    const fakeMapbox: AssistDeps["searchMapbox"] = () =>
      Promise.resolve([
        {
          provider_id: "mbx.place.1",
          name: "Third Place Coffee",
          formatted_address: "12 Liberation Rd",
          category: "cafe",
          map_url: "https://www.mapbox.com/search/mbx.place.1",
        },
      ]);

    const response = await processAssistRequest(
      makeReq({
        request_id: requestId,
        message_id: MSG_TARGET,
        assist_kind: "nearby",
        user_instruction: null,
        requester_location: { latitude: 5.6, longitude: -0.19, accuracy_m: 20 },
      }),
      { client: client as never, user: { id: USER_T6_A } },
      { callGemini: fakeGemini, searchMapbox: fakeMapbox, serviceClient: serviceClient as never },
    );

    assertEquals(response.status, 200);

    // handleNearby's own request now sits in a terminal outcome
    // ('succeeded', written by mark_ai_assistant_usage_outcome after the
    // Mapbox call). Inspecting provider_started_at directly proves the
    // marker was set exactly once by the single claim before Gemini --
    // if handleNearby had claimed a second time before Mapbox, that
    // second claim would have raised "Cannot claim provider start on a
    // terminal reservation" and the whole request would have failed
    // before ever reaching Mapbox/the 200 response asserted above.
    const rows = await serviceRoleQuery(
      `SELECT provider_started_at FROM public.ai_assistant_usage WHERE request_id = $1`,
      [requestId],
    );
    assertEquals(rows.length, 1);
    assertEquals(rows[0].provider_started_at !== null, true);
  },
});

Deno.test({
  name: "a request whose provider-start marker is already set is never dispatched to Gemini again",
  fn: async () => {
    await resetFixtures();
    await grantDualConsent();
    const client = await makeRlsClientForUser(USER_T6_A);
    const serviceClient = await makeServiceRoleClient();
    const requestId = crypto.randomUUID();

    // Reserve, then claim the marker directly -- standing in for "the
    // first attempt already dispatched to Gemini, and this is a retry
    // of the same request_id arriving after a lost HTTP response."
    await serviceClient.rpc("reserve_ai_assistant_quota", {
      p_actor_id: USER_T6_A,
      p_request_id: requestId,
      p_relationship_id: REL_T6,
      p_mode: "assist",
    });
    const claimed = await serviceClient.rpc("claim_ai_assistant_provider_start", {
      p_actor_id: USER_T6_A,
      p_request_id: requestId,
    });
    assertEquals(claimed.data?.[0]?.claim_ai_assistant_provider_start ?? claimed.data?.[0], true);

    let geminiCalls = 0;
    const countingGemini: AssistDeps["callGemini"] = () => {
      geminiCalls++;
      return Promise.resolve(null);
    };

    const response = await processAssistRequest(
      makeReq({ ...validIdeasBody(), request_id: requestId }),
      { client: client as never, user: { id: USER_T6_A } },
      {
        callGemini: countingGemini,
        searchMapbox: neverCalledMapbox(),
        serviceClient: serviceClient as never,
      },
    );

    // The handler must recognize the marker is already set and refuse
    // to dispatch, rather than calling Gemini a second time for a
    // request that may already be in flight or already billed.
    assertEquals(geminiCalls, 0);
    assertEquals(response.status >= 400, true);
  },
});

// ---------------------------------------------------------------------------
// Rate limiting -- no provider call once rate-limited.
// ---------------------------------------------------------------------------

Deno.test({
  name: "rate-limited (fake reserve_ai_assistant_quota via 20 prior reservations) returns RATE_LIMITED with retry_after_seconds, no provider call",
  fn: async () => {
    await resetFixtures();
    await grantDualConsent();
    const client = await makeRlsClientForUser(USER_T6_A);
    const serviceClient = await makeServiceRoleClient();

    // Exhaust the real rolling-window quota (Task 4) for this user so the
    // 21st reservation attempt is genuinely rate_limited -- this proves
    // the ai-assist handler correctly surfaces reserve_ai_assistant_quota's
    // real outcome, not a fake bypassing the real RPC.
    //
    // Called via the service-role client with an explicit p_actor_id:
    // reserve_ai_assistant_quota is no longer granted to `authenticated`
    // (20260951030000) and no longer trusts auth.uid(), which is NULL
    // under a service-role connection.
    for (let i = 0; i < 20; i++) {
      await serviceClient.rpc("reserve_ai_assistant_quota", {
        p_actor_id: USER_T6_A,
        p_request_id: crypto.randomUUID(),
        p_relationship_id: REL_T6,
        p_mode: "assist",
      });
    }

    const response = await processAssistRequest(
      makeReq(validIdeasBody()),
      { client: client as never, user: { id: USER_T6_A } },
      {
        callGemini: neverCalledGemini(),
        searchMapbox: neverCalledMapbox(),
        serviceClient: serviceClient as never,
      },
    );

    assertEquals(response.status, 429);
    const body = await response.json();
    assertEquals(body.code, "RATE_LIMITED");
    assertEquals(typeof body.retry_after_seconds === "number" && body.retry_after_seconds > 0, true);
  },
});

// ---------------------------------------------------------------------------
// Model output validation -- direct unit tests, no DB/provider needed.
// ---------------------------------------------------------------------------

Deno.test("validateIdeasOutput accepts a well-formed IdeasModelOutput", () => {
  const result = validateIdeasOutput({
    reply_text: "Try a picnic in the park this weekend.",
    suggested_planning_item: { kind: "event", title: "Picnic", event_date: "2026-09-20" },
  });
  assertEquals(result?.reply_text, "Try a picnic in the park this weekend.");
  assertEquals(result?.suggested_planning_item?.kind, "event");
});

Deno.test("validateIdeasOutput rejects an event with a null event_date", () => {
  const result = validateIdeasOutput({
    reply_text: "Plan a trip",
    suggested_planning_item: { kind: "event", title: "Trip", event_date: null },
  });
  assertEquals(result, null);
});

Deno.test("validateIdeasOutput rejects an unknown top-level field", () => {
  const result = validateIdeasOutput({
    reply_text: "hello",
    suggested_planning_item: null,
    extra_field: "should not be here",
  });
  assertEquals(result, null);
});

Deno.test("validateIdeasOutput rejects a task with a non-null event_date", () => {
  const result = validateIdeasOutput({
    reply_text: "hello",
    suggested_planning_item: { kind: "task", title: "Book a table", event_date: "2026-09-20" },
  });
  assertEquals(result, null);
});

Deno.test("validateNearbyCategoryOutput accepts every allowlisted category", () => {
  for (const category of ["restaurant", "cafe", "park", "cinema", "museum", "recreation"]) {
    assertEquals(validateNearbyCategoryOutput({ category })?.category, category);
  }
});

Deno.test("validateNearbyCategoryOutput rejects any value outside the fixed allowlist", () => {
  for (const category of ["bar", "hotel", "hospital", "church", "Restaurant", "restaurant "]) {
    assertEquals(validateNearbyCategoryOutput({ category }), null);
  }
});

Deno.test("validateNearbyCategoryOutput rejects a free-text search string masquerading as category", () => {
  assertEquals(
    validateNearbyCategoryOutput({ category: "best ramen near Osu" }),
    null,
  );
});

Deno.test("validateNearbyCategoryOutput rejects an unknown extra field", () => {
  assertEquals(
    validateNearbyCategoryOutput({ category: "cafe", place_name: "injected" }),
    null,
  );
});


// ---------------------------------------------------------------------------
// Spec 8 (research 06 F15 (2); plan review C3): the deterministic pre-check
// runs before consent, quota and the provider, for ideas and nearby alike.
// ---------------------------------------------------------------------------
for (const [content, instruction, expected] of [
  ["Not tonight.", null, { status: "boundary" }],
  ["I want to kill myself", null, { status: "supporter" }],
  ["want to get dinner tonight?", "he hits me and I don't know what to say", { status: "writer_resources" }],
] as const) {
  Deno.test({
    name: `assist pre-check: "${content}" / ${instruction} -> ${expected.status}`,
    sanitizeResources: false,
    sanitizeOps: false,
    async fn() {
      await resetFixtures();
      await serviceRoleQuery(`UPDATE public.messages SET content = $1 WHERE id = $2`, [content, MSG_TARGET]);
      await grantDualConsent();
      // The draft victimisation list runs only with its flag (final review I-6).
      await serviceRoleQuery(`UPDATE public.feature_flags SET enabled = true WHERE key = 'private_safety_check'`);
      const client = await makeRlsClientForUser(USER_T6_A);
      let response: Response;
      try {
        response = await processAssistRequest(
          makeReq({ request_id: crypto.randomUUID(), message_id: MSG_TARGET, assist_kind: "ideas", user_instruction: instruction }),
          { client: client as never, user: { id: USER_T6_A } },
          { callGemini: neverCalledGemini(), searchMapbox: neverCalledMapbox(),
            serviceClient: { rpc: () => { throw new Error("no quota for a pre-check"); } } as never },
        );
      } finally {
        await serviceRoleQuery(`UPDATE public.feature_flags SET enabled = false WHERE key = 'private_safety_check'`);
      }
      assertEquals(await response.json(), expected);
      // Final review m-4: as Understand's.
      assertEquals(response.headers.get("cache-control"), "no-store");
      const usageRows = await serviceRoleQuery(`SELECT * FROM public.ai_assistant_usage WHERE relationship_id = $1`, [REL_T6]);
      assertEquals(usageRows.length, 0);
    },
  });
}

Deno.test({
  name: "assist pre-check: a threat in the partner's message is refused as the model's own failure would be",
  sanitizeResources: false,
  sanitizeOps: false,
  async fn() {
    await resetFixtures();
    await serviceRoleQuery(`UPDATE public.messages SET content = $1 WHERE id = $2`, ["I'll kill you", MSG_TARGET]);
    await grantDualConsent();
    const client = await makeRlsClientForUser(USER_T6_A);
    const response = await processAssistRequest(
      makeReq({ request_id: crypto.randomUUID(), message_id: MSG_TARGET, assist_kind: "ideas", user_instruction: null }),
      { client: client as never, user: { id: USER_T6_A } },
      { callGemini: neverCalledGemini(), searchMapbox: neverCalledMapbox(),
        serviceClient: { rpc: () => { throw new Error("no quota for a pre-check"); } } as never },
    );
    const body = await response.json();
    assertEquals(body.code, "RESULT_UNAVAILABLE");
  },
});

// ---------------------------------------------------------------------------
// Subscriptions phase 3: starting Ask Attune needs Couples.
// ---------------------------------------------------------------------------

Deno.test({
  name: "ai_assist_premium_required: no Couples -> 402 PREMIUM_REQUIRED, no quota, no provider call",
  fn: async () => {
    await resetFixtures();
    await grantDualConsent();
    const client = await makeRlsClientForUser(USER_T6_A);
    const serviceClient = await makeServiceRoleClient();
    const asked: string[] = [];
    const response = await processAssistRequest(
      makeReq(validIdeasBody()),
      { client: client as never, user: { id: USER_T6_A } },
      {
        callGemini: neverCalledGemini(),
        searchMapbox: neverCalledMapbox(),
        serviceClient: serviceClient as never,
        premiumAllows: (u, need, feature) => {
          asked.push(`${u}:${need}:${feature}`);
          return Promise.resolve(false);
        },
      },
    );
    assertEquals(response.status, 402);
    assertEquals(await response.json(), { error: true, code: "PREMIUM_REQUIRED", need: "couples" });
    assertEquals(asked, [`${USER_T6_A}:couples:ask_attune`]);
    const usage = await serviceRoleQuery(
      `SELECT 1 FROM public.ai_assistant_usage WHERE relationship_id = $1`,
      [REL_T6],
    );
    assertEquals(usage.length, 0);
  },
});

Deno.test({
  name: "ai_assist_flag_off_allowed: premium_allows true -> the Ideas call goes ahead",
  fn: async () => {
    await resetFixtures();
    await grantDualConsent();
    const client = await makeRlsClientForUser(USER_T6_A);
    const serviceClient = await makeServiceRoleClient();
    const response = await processAssistRequest(
      makeReq(validIdeasBody()),
      { client: client as never, user: { id: USER_T6_A } },
      {
        callGemini: () => Promise.resolve({ reply_text: "Ramen?", suggested_planning_item: null }),
        searchMapbox: neverCalledMapbox(),
        serviceClient: serviceClient as never,
        premiumAllows: () => Promise.resolve(true),
      },
    );
    assertEquals(response.status, 200);
  },
});

Deno.test({
  name: "teardown: close shared pg connection (ai-assist)",
  fn: async () => {
    const client = await getSharedPgClient();
    await client.end();
  },
});
