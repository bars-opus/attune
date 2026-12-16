// supabase/functions/chess-move/handler.test.ts
// The handler with fake dependencies: no Supabase, no network.
import { assert, assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { type ChessMoveDeps, handleChessMove } from "./handler.ts";
import type { Judged } from "./rules.ts";

const USER = "11111111-1111-4111-8111-111111111111";
const OTHER = "22222222-2222-4222-8222-222222222222";
const SESSION = "33333333-3333-4333-8333-333333333333";
const START = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1";

type ContextArgs = Parameters<ChessMoveDeps["context"]>[0];
type ApplyArgs = Parameters<ChessMoveDeps["apply"]>[0];
type LapseArgs = Parameters<ChessMoveDeps["lapse"]>[0];

function fakes(over: Partial<ChessMoveDeps> = {}) {
  const contexts: ContextArgs[] = [];
  const applies: ApplyArgs[] = [];
  const lapses: LapseArgs[] = [];
  const deps: ChessMoveDeps = {
    userId: () => Promise.resolve(USER),
    context: (a) => {
      contexts.push(a);
      return Promise.resolve({ ok: true, existing: false, fen: START });
    },
    apply: (a) => {
      applies.push(a);
      return Promise.resolve({ ok: true, existing: false, ply: a.ply + 1, uci: a.judged.uci });
    },
    lapse: (a) => {
      lapses.push(a);
      return Promise.resolve(true);
    },
    ...over,
  };
  if (over.context) {
    const inner = over.context;
    deps.context = (a) => {
      contexts.push(a);
      return inner(a);
    };
  }
  if (over.apply) {
    const inner = over.apply;
    deps.apply = (a) => {
      applies.push(a);
      return inner(a);
    };
  }
  if (over.lapse) {
    const inner = over.lapse;
    deps.lapse = (a) => {
      lapses.push(a);
      return inner(a);
    };
  }
  return { deps, contexts, applies, lapses };
}

const move = { session_id: SESSION, from: "e2", to: "e4", ply: 0 };

const post = (body: unknown) =>
  new Request("http://x/chess-move", {
    method: "POST",
    body: typeof body === "string" ? body : JSON.stringify(body),
  });

Deno.test("only POST", async () => {
  const { deps, contexts, applies } = fakes();
  const res = await handleChessMove(new Request("http://x/chess-move"), deps);
  assertEquals(res.status, 405);
  assertEquals(contexts.length + applies.length, 0);
});

Deno.test("no user is 401 and nothing is asked", async () => {
  const { deps, contexts, applies } = fakes({ userId: () => Promise.resolve(null) });
  const res = await handleChessMove(post(move), deps);
  assertEquals(res.status, 401);
  const body = await res.json();
  assertEquals(body.error, true);
  assertEquals(body.code, "UNAUTHORIZED");
  assertEquals(contexts.length + applies.length, 0);
});

/** A valid move padded with an ignored key to exactly [bytes] bytes. */
function bodyOf(bytes: number): string {
  const base = JSON.stringify({ ...move, pad: "" });
  const body = JSON.stringify({ ...move, pad: "x".repeat(bytes - base.length) });
  assertEquals(body.length, bytes);
  return body;
}

Deno.test("a valid body of exactly 1024 bytes is read", async () => {
  const { deps, applies } = fakes();
  const res = await handleChessMove(post(bodyOf(1024)), deps);
  assertEquals(res.status, 200);
  assertEquals(applies.length, 1);
});

const invalid: [string, unknown][] = [
  ["a valid body of 2000 bytes", bodyOf(2000)],
  ["a valid body of 1025 bytes", bodyOf(1025)],
  ["not JSON", "{"],
  ["an array", [move]],
  ["a bad uuid", { ...move, session_id: "not-a-uuid" }],
  ["a missing session", { from: "e2", to: "e4", ply: 0 }],
  ["from i9", { ...move, from: "i9" }],
  ["to as a number", { ...move, to: 44 }],
  ["promotion k", { ...move, promotion: "k" }],
  ["ply -1", { ...move, ply: -1 }],
  ["ply 1.5", { ...move, ply: 1.5 }],
  ["ply 10001", { ...move, ply: 10001 }],
  ["ply as a string", { ...move, ply: "0" }],
];

for (const [name, body] of invalid) {
  Deno.test(`invalid input: ${name}`, async () => {
    const { deps, contexts, applies } = fakes();
    const res = await handleChessMove(post(body), deps);
    assertEquals(res.status, 200);
    const reply = await res.json();
    assertEquals(reply.error, true);
    assertEquals(reply.code, "INVALID_INPUT");
    assertEquals(contexts.length + applies.length, 0);
  });
}

Deno.test("a context error is returned and nothing is written", async () => {
  const notYours = { error: true, code: "NOT_YOUR_TURN", message: "It's not your turn yet." };
  const { deps, applies } = fakes({ context: () => Promise.resolve(notYours) });
  const res = await handleChessMove(post(move), deps);
  assertEquals(res.status, 200);
  assertEquals(await res.json(), notYours);
  assertEquals(applies.length, 0);
});

// Review Phase 3 I1: the context only reads, so a lapsed game it answers
// SESSION_EXPIRED for is ended by the lapse writer before the reply; the
// app's re-read then shows the game ended.
const expired = { error: true, code: "SESSION_EXPIRED", message: "This session expired. Start a new game." };

Deno.test("SESSION_EXPIRED ends the lapsed game before replying", async () => {
  const { deps, applies, lapses } = fakes({ context: () => Promise.resolve(expired) });
  const res = await handleChessMove(post(move), deps);
  assertEquals(res.status, 200);
  assertEquals(await res.json(), expired);
  assertEquals(lapses, [{ sessionId: SESSION }]);
  assertEquals(applies.length, 0);
});

Deno.test("other context errors do not call the lapse writer", async () => {
  for (const code of ["NOT_YOUR_TURN", "STALE_MOVE", "GAME_OVER", "FORBIDDEN", "NOT_FOUND"]) {
    const { deps, lapses } = fakes({ context: () => Promise.resolve({ error: true, code }) });
    await handleChessMove(post(move), deps);
    assertEquals(lapses.length, 0, code);
  }
});

Deno.test("a failed lapse still answers SESSION_EXPIRED, logging the name only", async () => {
  const lines: string[] = [];
  const original = console.error;
  console.error = (...args: unknown[]) => lines.push(args.map(String).join(" "));
  try {
    const { deps } = fakes({
      context: () => Promise.resolve(expired),
      lapse: () => Promise.reject(new Error(`boom ${SESSION}`)),
    });
    const res = await handleChessMove(post(move), deps);
    assertEquals(res.status, 200);
    assertEquals(await res.json(), expired);
  } finally {
    console.error = original;
  }
  assertEquals(lines, ["chess_lapse_failed Error"]);
});

Deno.test("a stored move is returned as it is and nothing is written", async () => {
  const stored = { ok: true, existing: true, ply: 1, uci: "e2e4", san: "e4" };
  const { deps, applies } = fakes({ context: () => Promise.resolve(stored) });
  const res = await handleChessMove(post(move), deps);
  assertEquals(res.status, 200);
  assertEquals(await res.json(), stored);
  assertEquals(applies.length, 0);
});

Deno.test("an illegal move is refused and nothing is written", async () => {
  const { deps, contexts, applies } = fakes();
  const res = await handleChessMove(post({ ...move, to: "e5" }), deps);
  assertEquals(res.status, 200);
  assertEquals(await res.json(), { error: true, code: "ILLEGAL_MOVE", message: "That move is not allowed." });
  assertEquals(contexts.length, 1);
  assertEquals(applies.length, 0);
});

Deno.test("a legal move is written once, as the token's user", async () => {
  const answer = { ok: true, existing: false, ply: 1, uci: "e2e4", san: "e4", status: "active" };
  const { deps, contexts, applies } = fakes({ apply: () => Promise.resolve(answer) });
  const res = await handleChessMove(post({ ...move, actor: OTHER, user_id: OTHER }), deps);
  assertEquals(res.status, 200);
  assertEquals(await res.json(), answer);
  assertEquals(contexts, [{ sessionId: SESSION, actor: USER, ply: 0, uci: "e2e4" }]);
  assertEquals(applies.length, 1);
  const { sessionId, actor, ply, judged } = applies[0];
  assertEquals([sessionId, actor, ply], [SESSION, USER, 0]);
  const expected: Partial<Judged> = { uci: "e2e4", san: "e4", outcome: null };
  assertEquals({ uci: judged.uci, san: judged.san, outcome: judged.outcome }, expected);
  assert(judged.fenAfter.startsWith("rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq"));
  assertEquals(judged.positionKey, "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -");
});

Deno.test("a promotion is passed through with its piece", async () => {
  const fen = "8/P7/8/8/8/8/8/k6K w - - 0 1";
  const { deps, contexts, applies } = fakes({
    context: () => Promise.resolve({ ok: true, existing: false, fen }),
  });
  await handleChessMove(post({ ...move, from: "a7", to: "a8", promotion: "q", ply: 4 }), deps);
  assertEquals(contexts[0].uci, "a7a8q");
  assertEquals(applies[0].judged.san, "a8=Q+");
});

Deno.test("a failure is 500 and its log carries no content", async () => {
  const lines: string[] = [];
  const original = console.error;
  console.error = (...args: unknown[]) => lines.push(args.map(String).join(" "));
  try {
    const { deps } = fakes({ apply: () => Promise.reject(new Error(`boom ${SESSION} ${START} e2e4`)) });
    const res = await handleChessMove(post(move), deps);
    assertEquals(res.status, 500);
    assertEquals(await res.json(), { error: true, code: "INTERNAL_ERROR" });
  } finally {
    console.error = original;
  }
  assertEquals(lines.length, 1);
  assertEquals(lines[0], "chess_move_failed Error");
  for (const secret of [SESSION, START, "e2e4", USER]) {
    assert(!lines[0].includes(secret), secret);
  }
});

// Review M7: each RPC is bounded, so a stuck session row cannot hold the
// function until the platform's wall clock runs out.
Deno.test("index.ts aborts both RPCs after a timeout", async () => {
  const source = await Deno.readTextFile(new URL("./index.ts", import.meta.url));
  for (const rpc of ["chess_move_context", "chess_apply_move", "chess_lapse_session"]) {
    if (!new RegExp(`rpc\\("${rpc}",[^;]*?\\)\\s*\\.abortSignal\\(AbortSignal\\.timeout\\(RPC_TIMEOUT_MS\\)\\)`).test(source)) {
      throw new Error(`${rpc} is not aborted`);
    }
  }
});
