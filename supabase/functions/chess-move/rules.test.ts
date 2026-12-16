// supabase/functions/chess-move/rules.test.ts
// The referee's rules, and the fixtures the Dart engine is held to.
import { assert, assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { buildFixtures } from "./fixtures/generate.ts";
import { describe, judgeMove } from "./rules.ts";

const START = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1";

Deno.test("a legal move is judged", () => {
  const judged = judgeMove(START, { from: "e2", to: "e4" });
  assert(judged);
  assertEquals(judged.uci, "e2e4");
  assertEquals(judged.san, "e4");
  assert(judged.fenAfter.startsWith("rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq"), judged.fenAfter);
  assert(judged.positionKey.endsWith(" b KQkq -"), judged.positionKey);
  assertEquals(judged.outcome, null);
});

Deno.test("an illegal move is null", () => {
  assertEquals(judgeMove(START, { from: "e2", to: "e5" }), null);
});

Deno.test("a promotion needs its piece", () => {
  const fen = "8/P7/8/8/8/8/8/k6K w - - 0 1";
  assertEquals(judgeMove(fen, { from: "a7", to: "a8" }), null);
  const queen = judgeMove(fen, { from: "a7", to: "a8", promotion: "q" });
  assert(queen);
  assertEquals(queen.san, "a8=Q+");
  assertEquals(queen.uci, "a7a8q");
});

Deno.test("a promotion piece on an ordinary move is refused", () => {
  assertEquals(judgeMove(START, { from: "e2", to: "e4", promotion: "q" }), null);
});

Deno.test("mate is seen", () => {
  let fen = START;
  for (const [from, to] of [["f2", "f3"], ["e7", "e5"], ["g2", "g4"]]) {
    const judged = judgeMove(fen, { from, to });
    assert(judged);
    assertEquals(judged.outcome, null);
    fen = judged.fenAfter;
  }
  const mate = judgeMove(fen, { from: "d8", to: "h4" });
  assert(mate);
  assertEquals(mate.outcome, "checkmate");
  assertEquals(mate.san, "Qh4#");
});

Deno.test("stalemate is seen", () => {
  const judged = judgeMove("7k/8/6K1/5Q2/8/8/8/8 w - - 0 1", { from: "f5", to: "f7" });
  assert(judged);
  assertEquals(judged.outcome, "stalemate");
});

Deno.test("bare kings are seen", () => {
  const judged = judgeMove("8/8/8/8/8/8/1p6/K6k w - - 0 1", { from: "a1", to: "b2" });
  assert(judged);
  assertEquals(judged.outcome, "insufficient_material");
});

Deno.test("en passant that uncovers the king is not legal and not in the key", () => {
  const described = describe("7k/8/8/KPp4r/8/8/8/8 w - c6 0 2");
  assertEquals(described.moves, ["a5a4", "a5a6", "a5b6", "b5b6"]);
  assert(described.key.endsWith(" w - -"), described.key);
});

Deno.test("a legal en passant is in the key", () => {
  const described = describe("rnbqkbnr/1pp1pppp/p7/3pP3/8/8/PPPP1PPP/RNBQKBNR w KQkq d6 0 3");
  assert(described.moves.includes("e5d6"));
  assertEquals(described.key, "rnbqkbnr/1pp1pppp/p7/3pP3/8/8/PPPP1PPP/RNBQKBNR w KQkq d6");
});

Deno.test("the fixtures are what this library says", async () => {
  const onDisk = JSON.parse(await Deno.readTextFile(new URL("./fixtures/positions.json", import.meta.url)));
  assertEquals(onDisk, buildFixtures());
});

Deno.test("the pin", async () => {
  const onDisk = JSON.parse(await Deno.readTextFile(new URL("./fixtures/positions.json", import.meta.url)));
  assertEquals(onDisk.library, "chess.js@1.4.0");
});
