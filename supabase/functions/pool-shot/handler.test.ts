// supabase/functions/pool-shot/handler.test.ts
// The handler with fake dependencies: no Supabase, no network. Bodies are
// built from the engine's own recordings (fixtures/shots.json).
import { assert, assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { handlePoolShot, type PoolShotDeps } from "./handler.ts";

const USER = "11111111-1111-4111-8111-111111111111";
const OTHER = "22222222-2222-4222-8222-222222222222";
const SESSION = "33333333-3333-4333-8333-333333333333";

interface FixtureShot {
  name: string;
  balls: [number, number, number][];
  input: Record<string, unknown> & { place: [number, number] | null };
  rec: string;
  after: [number, number, number][];
}
const FIXTURE = JSON.parse(
  await Deno.readTextFile(new URL("./fixtures/shots.json", import.meta.url)),
) as { shots: FixtureShot[] };
const BREAK = FIXTURE.shots.find((s) => s.name === "break")!;
const SOFT = FIXTURE.shots.find((s) => s.name === "straight_in_soft")!;

/** The server's head before the break: the rack, cue ball in hand. */
const BREAK_CONTEXT = {
  ok: true, existing: false, phase: "break", balls: BREAK.balls, ball_in_hand: true,
  shooter_group: null, shot_no: 0, shot_limit: 200,
};
const BODY = { session_id: SESSION, shot_no: 0, input: BREAK.input, rec: BREAK.rec };

type ContextArgs = Parameters<PoolShotDeps["context"]>[0];
type ApplyArgs = Parameters<PoolShotDeps["apply"]>[0];

function fakes(over: {
  userId?: PoolShotDeps["userId"];
  context?: PoolShotDeps["context"];
  apply?: PoolShotDeps["apply"];
  lapse?: PoolShotDeps["lapse"];
} = {}) {
  const users: number[] = [];
  const contexts: ContextArgs[] = [];
  const applies: ApplyArgs[] = [];
  const lapses: string[] = [];
  const deps: PoolShotDeps = {
    userId: () => {
      users.push(1);
      return over.userId ? over.userId() : Promise.resolve(USER);
    },
    context: (a) => {
      contexts.push(a);
      return over.context ? over.context(a) : Promise.resolve(structuredClone(BREAK_CONTEXT));
    },
    apply: (a) => {
      applies.push(a);
      return over.apply ? over.apply(a) : Promise.resolve({ ok: true, existing: false, shot_no: a.shotNo + 1 });
    },
    lapse: (id) => {
      lapses.push(id);
      return over.lapse ? over.lapse(id) : Promise.resolve();
    },
  };
  return { deps, users, contexts, applies, lapses };
}

function post(body: unknown): Request {
  return new Request("http://local/pool-shot", {
    method: "POST",
    body: typeof body === "string" ? body : JSON.stringify(body),
  });
}

async function sha256Hex(text: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
  return [...new Uint8Array(digest)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

const INVALID = { error: true, code: "INVALID_INPUT", message: "Invalid value provided." };
const BAD_RECORDING = { error: true, code: "BAD_RECORDING", message: "That shot could not be checked." };

Deno.test("only POST", async () => {
  const { deps, users, contexts } = fakes();
  const res = await handlePoolShot(new Request("http://local/pool-shot"), deps);
  assertEquals(res.status, 405);
  await res.body?.cancel();
  assertEquals([users.length, contexts.length], [0, 0]);
});

Deno.test("no user is 401 and nothing is asked", async () => {
  const { deps, contexts, applies, lapses } = fakes({ userId: () => Promise.resolve(null) });
  const res = await handlePoolShot(post(BODY), deps);
  assertEquals(res.status, 401);
  assertEquals((await res.json()).code, "UNAUTHORIZED");
  assertEquals([contexts.length, applies.length, lapses.length], [0, 0, 0]);
});

const BAD_BODIES: [string, unknown][] = [
  ["a 40,000-byte body", JSON.stringify({ ...BODY, pad: "x".repeat(40_000) })],
  ["not JSON", "{"],
  ["an array", []],
  ["a bad uuid", { ...BODY, session_id: "not-a-uuid" }],
  ["shot_no -1", { ...BODY, shot_no: -1 }],
  ["shot_no 1.5", { ...BODY, shot_no: 1.5 }],
  ["shot_no 10001", { ...BODY, shot_no: 10001 }],
  ["an input with power 0", { ...BODY, input: { ...BREAK.input, power: 0 } }],
  ["a rec that does not decode", { ...BODY, rec: "UDgB" }],
  ["a rec that is not a string", { ...BODY, rec: 5 }],
  ["no input", { session_id: SESSION, shot_no: 0, rec: BREAK.rec }],
];
for (const [name, body] of BAD_BODIES) {
  Deno.test(`invalid input: ${name}`, async () => {
    const { deps, users, contexts, applies } = fakes();
    const res = await handlePoolShot(post(body), deps);
    assertEquals(res.status, 200);
    assertEquals(await res.json(), INVALID);
    assertEquals([users.length, contexts.length, applies.length], [0, 0, 0]);
  });
}

Deno.test("a context error is returned and apply is not called", async () => {
  const stale = { error: true, code: "STALE_SHOT", message: "x" };
  const { deps, applies, lapses } = fakes({ context: () => Promise.resolve(stale) });
  const res = await handlePoolShot(post(BODY), deps);
  assertEquals(await res.json(), stale);
  assertEquals([applies.length, lapses.length], [0, 0]);
});

Deno.test("a stored shot (existing: true) is returned as it is and apply is not called", async () => {
  const stored = { ok: true, existing: true, shot_no: 1, verdict: { turn: "other" } };
  const { deps, applies } = fakes({ context: () => Promise.resolve(stored) });
  const res = await handlePoolShot(post(BODY), deps);
  assertEquals(await res.json(), stored);
  assertEquals(applies.length, 0);
});

Deno.test("SESSION_EXPIRED calls lapse once and answers it", async () => {
  const expired = { error: true, code: "SESSION_EXPIRED", message: "x" };
  const { deps, applies, lapses } = fakes({ context: () => Promise.resolve(expired) });
  const res = await handlePoolShot(post(BODY), deps);
  assertEquals(await res.json(), expired);
  assertEquals(lapses, [SESSION]);
  assertEquals(applies.length, 0);
});

Deno.test("a failed lapse still answers SESSION_EXPIRED, logging the name only", async () => {
  const expired = { error: true, code: "SESSION_EXPIRED", message: "x" };
  const lines: string[] = [];
  const original = console.error;
  console.error = (...args: unknown[]) => lines.push(args.map(String).join(" "));
  try {
    const { deps } = fakes({
      context: () => Promise.resolve(expired),
      lapse: () => Promise.reject(new Error(`boom ${SESSION}`)),
    });
    const res = await handlePoolShot(post(BODY), deps);
    assertEquals(await res.json(), expired);
  } finally {
    console.error = original;
  }
  assertEquals(lines, ["pool_lapse_failed Error"]);
});

Deno.test("ball in hand: a missing place is refused", async () => {
  const { deps, applies } = fakes();
  const res = await handlePoolShot(post({ ...BODY, input: { ...BREAK.input, place: null } }), deps);
  assertEquals(await res.json(), INVALID);
  assertEquals(applies.length, 0);
});

Deno.test("ball in hand: a place on a ball is refused", async () => {
  const { deps, applies } = fakes({
    context: () => Promise.resolve({ ...BREAK_CONTEXT, phase: "open" }),
  });
  const res = await handlePoolShot(post({ ...BODY, input: { ...BREAK.input, place: [0, 9906] } }), deps);
  assertEquals(await res.json(), INVALID);
  assertEquals(applies.length, 0);
});

Deno.test("on the break, a place ahead of the head string is refused", async () => {
  const { deps, applies } = fakes();
  const res = await handlePoolShot(post({ ...BODY, input: { ...BREAK.input, place: [0, -9000] } }), deps);
  assertEquals(await res.json(), INVALID);
  assertEquals(applies.length, 0);
});

Deno.test("a place with no ball in hand is refused", async () => {
  const { deps, applies } = fakes({
    context: () => Promise.resolve({
      ...BREAK_CONTEXT, phase: "open", ball_in_hand: false,
      balls: [[0, 0, -12000], ...BREAK.balls],
    }),
  });
  const res = await handlePoolShot(post(BODY), deps);
  assertEquals(await res.json(), INVALID);
  assertEquals(applies.length, 0);
});

const ON_EIGHT_CONTEXT = {
  ok: true, existing: false, phase: "groups", ball_in_hand: false, shooter_group: "solids",
  balls: [[0, -2822, 7084], [8, 2835, 12741], [10, -5000, 0]], shot_no: 30, shot_limit: 200,
};

Deno.test("on the 8, a missing call is refused", async () => {
  const { deps, applies } = fakes({ context: () => Promise.resolve(ON_EIGHT_CONTEXT) });
  const res = await handlePoolShot(post({ ...BODY, shot_no: 30, input: { ...SOFT.input, place: null, call: null }, rec: SOFT.rec }), deps);
  assertEquals(await res.json(), INVALID);
  assertEquals(applies.length, 0);
});

Deno.test("a call sent when not on the 8 is ignored and stored as null", async () => {
  // straight_in_soft in a game of groups: the shooter (solids) still has the
  // 3, which falls in pocket 5; the call they sent does not count.
  const ctx = { ...ON_EIGHT_CONTEXT, balls: [[0, -2822, 7084], [3, 2835, 12741], [8, -5000, 0], [10, -5000, 3000]] };
  const { deps, applies } = fakes({ context: () => Promise.resolve(ctx) });
  const res = await handlePoolShot(post({ ...BODY, shot_no: 30, input: { ...SOFT.input, place: null, call: 5 }, rec: SOFT.rec }), deps);
  assertEquals((await res.json()).ok, true);
  assertEquals(applies.length, 1);
  assertEquals(applies[0].input.call, null);
  assertEquals(applies[0].judged.verdict.pocketed, [[3, 5]]);
  assertEquals(applies[0].judged.verdict.turn, "same");
  assertEquals(applies[0].judged.phase, "groups");
});

Deno.test("a corrupted recording is BAD_RECORDING and apply is not called", async () => {
  const { deps, applies } = fakes();
  // The break's recording sent with an aim 90° off.
  const res = await handlePoolShot(post({ ...BODY, input: { ...BREAK.input, aim: [1, 0] } }), deps);
  assertEquals(await res.json(), BAD_RECORDING);
  assertEquals(applies.length, 0);
});

Deno.test("a sane shot is applied once, as the token's user, with the judged verdict and the table after", async () => {
  const answer = { ok: true, existing: false, shot_no: 1, status: "active" };
  const { deps, contexts, applies } = fakes({ apply: () => Promise.resolve(answer) });
  const res = await handlePoolShot(post({ ...BODY, actor: OTHER, user_id: OTHER }), deps);
  assertEquals(res.status, 200);
  assertEquals(await res.json(), answer);
  const sha = await sha256Hex(BREAK.rec);
  assertEquals(contexts, [{ sessionId: SESSION, actor: USER, shotNo: 0, recSha256: sha }]);
  assertEquals(applies.length, 1);
  const a = applies[0];
  assertEquals([a.sessionId, a.actor, a.shotNo, a.rec, a.recSha256], [SESSION, USER, 0, BREAK.rec, sha]);
  assertEquals(a.input as unknown, BREAK.input as unknown);
  assertEquals(a.judged.verdict.fouls, []);
  assertEquals(a.judged.verdict.first_contact, 1);
  assertEquals(a.judged.verdict.turn, "other");
  assertEquals(a.judged.phase, "open");
  assertEquals(a.judged.ballInHand, false);
  assertEquals(a.judged.balls.map((b) => [b.id, b.x, b.y]), BREAK.after);
});

Deno.test("a failure is 500 and its log carries no content", async () => {
  const lines: string[] = [];
  const original = console.error;
  console.error = (...args: unknown[]) => lines.push(args.map(String).join(" "));
  try {
    const { deps } = fakes({ apply: () => Promise.reject(new Error(`boom ${SESSION} ${USER} ${BREAK.rec} 9906`)) });
    const res = await handlePoolShot(post(BODY), deps);
    assertEquals(res.status, 500);
    assertEquals(await res.json(), { error: true, code: "INTERNAL_ERROR" });
  } finally {
    console.error = original;
  }
  assertEquals(lines, ["pool_shot_failed Error"]);
  for (const secret of [SESSION, USER, BREAK.rec.slice(0, 20), "9906", "-9906"]) {
    assert(!lines[0].includes(secret), secret);
  }
});

Deno.test("a context with no table is a 500, not a guess", async () => {
  const lines: string[] = [];
  const original = console.error;
  console.error = (...args: unknown[]) => lines.push(args.map(String).join(" "));
  try {
    const { deps, applies } = fakes({ context: () => Promise.resolve({ ok: true, existing: false }) });
    const res = await handlePoolShot(post(BODY), deps);
    assertEquals(res.status, 500);
    await res.body?.cancel();
    assertEquals(applies.length, 0);
  } finally {
    console.error = original;
  }
  assertEquals(lines, ["pool_shot_failed TypeError"]);
});

// Each RPC is bounded, so a stuck session row cannot hold the function.
Deno.test("index.ts aborts every RPC after a timeout", async () => {
  const source = await Deno.readTextFile(new URL("./index.ts", import.meta.url));
  for (const rpc of ["pool_shot_context", "pool_apply_shot", "pool_lapse_session"]) {
    if (!new RegExp(`rpc\\("${rpc}",[^;]*?\\)\\s*\\.abortSignal\\(AbortSignal\\.timeout\\(RPC_TIMEOUT_MS\\)\\)`).test(source)) {
      throw new Error(`${rpc} is not aborted`);
    }
  }
  assert(!/console\.(log|info|warn)/.test(source), "index.ts logs");
});
