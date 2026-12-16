// supabase/functions/chess-move/fixtures/generate.ts
// Writes positions.json, the file the Dart engine is held to (Decision 2).
// Run by hand from supabase/functions/chess-move:
//   deno run --allow-write fixtures/generate.ts
// rules.test.ts rebuilds it in memory and compares, so a library that no
// longer agrees with the file fails there. Never edit positions.json by hand.
import { describe, judgeMove, type Proposal } from "../rules.ts";

export const LIBRARY = "chess.js@1.4.0";
const START = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1";

/** Every FEN named in the Dart engine's tests (Tasks 1–3), under its test's
 * name (numbered when one test names several), and those of rules.test.ts. */
const NAMED: [string, string[]][] = [
  // Task 1: chess_position_test.dart
  ["the start position writes the start FEN", [START]],
  ["a FEN read and written is the same FEN", [
    "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2",
    "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1",
    "8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1",
    "r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1",
    "rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ - 1 8",
    "r4rk1/1pp1qppp/p1np1n2/2b1p1B1/2B1P1b1/P1NP1N2/1PP1QPPP/R4RK1 w - - 0 10",
  ]],
  // Task 2: chess_rules_test.dart and chess_perft_test.dart
  ["en passant is offered on the very next move", [
    "rnbqkbnr/1pp1pppp/p7/3pP3/8/8/PPPP1PPP/RNBQKBNR w KQkq d6 0 3",
  ]],
  ["en passant is gone a move later", ["rnbqkbnr/1pp1pppp/p7/3pP3/8/8/PPPP1PPP/RNBQKBNR w KQkq - 0 3"]],
  ["en passant that would uncover the king along the rank is not legal", ["7k/8/8/KPp4r/8/8/8/8 w - c6 0 2"]],
  ["castling both ways", ["r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1"]],
  ["no castling out of check", ["4k3/8/8/8/8/8/4r3/4K2R w K - 0 1"]],
  ["no castling through an attacked square", ["4k3/8/8/8/8/8/5r2/4K2R w K - 0 1"]],
  ["no castling onto an attacked square", ["4k3/8/8/8/8/8/6r1/4K2R w K - 0 1"]],
  ["the queen's knight square may be attacked", ["1r2k3/8/8/8/8/8/8/R3K3 w Q - 0 1"]],
  ["a pawn reaching the last row has four moves", ["8/P7/8/8/8/8/8/k6K w - - 0 1"]],
  ["a pinned piece may not leave the line", ["4k3/8/8/8/4r3/8/4B3/4K3 w - - 0 1"]],
  ["checkmate", ["rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq - 1 3"]],
  ["stalemate", ["7k/5Q2/6K1/8/8/8/8/8 b - - 0 1"]],
  ["not enough pieces to mate", [
    "8/8/8/8/8/8/8/K6k w - - 0 1",
    "8/8/8/8/8/8/8/KB5k w - - 0 1",
    "8/8/8/8/8/8/8/KN5k w - - 0 1",
    "5b1k/8/8/8/8/8/8/K1B5 w - - 0 1",
    "6bk/8/8/8/8/8/8/K1B5 w - - 0 1",
    "8/8/8/8/8/8/8/KNN4k w - - 0 1",
    "8/8/8/8/8/8/P7/K6k w - - 0 1",
    "8/8/8/8/8/8/8/KR5k w - - 0 1",
  ]],
  ["perft castles", ["r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1"]],
  // Task 3: chess_explain_test.dart
  ["a pawn onto the piece ahead", ["rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2"]],
  ["a pawn two squares late", ["rnbqkbnr/ppp1pppp/8/3p4/8/4P3/PPPP1PPP/RNBQKBNR w KQkq - 0 2"]],
  ["a pawn two squares through a piece", ["rnbqkbnr/pppppppp/8/8/8/4N3/PPPPPPPP/RNBQKB1R w KQkq - 0 1"]],
  ["the king onto an attacked square", ["4k3/8/8/8/8/8/3r4/4K3 w - - 0 1"]],
  ["in check, a move that ignores it", ["4k3/8/8/8/8/8/4r3/4K2R w K - 0 1"]],
  ["castling after the right is gone", ["4k3/8/8/8/8/8/8/4K2R w - - 0 1"]],
  ["a king two squares that is not castling", ["4k3/8/8/8/8/4K3/8/8 w - - 0 1"]],
  // Task 9: rules.test.ts
  ["stalemate is seen", ["7k/8/6K1/5Q2/8/8/8/8 w - - 0 1"]],
  ["bare kings are seen", ["8/8/8/8/8/8/1p6/K6k w - - 0 1"]],
];

const GAMES: [string, string][] = [
  ["fools_mate", "f2f3 e7e5 g2g4 d8h4"],
  ["scholars_mate", "e2e4 e7e5 f1c4 b8c6 d1h5 g8f6 h5f7"],
  ["knights_out_and_back", "g1f3 g8f6 f3g1 f6g8 g1f3 g8f6 f3g1 f6g8"],
  ["kings_out_and_back", "e2e4 e7e5 e1e2 e8e7 e2e1 e7e8 e1e2 e8e7 e2e1 e7e8 e1e2 e8e7"],
  ["en_passant", "e2e4 a7a6 e4e5 d7d5 e5d6"],
  ["both_castle", "e2e4 e7e5 g1f3 b8c6 f1c4 f8c5 e1g1 g8f6 d2d3 d7d6 c1g5 c8g4 b1c3 d8d7 d1d2 e8c8"],
  ["promotion", "a2a4 b7b5 a4b5 a7a6 b5a6 c8b7 a6b7 b8c6 b7a8q"],
];

const SEED = 20261214;
const RANDOM_GAMES = 20;
const MAX_PLIES = 120;
const EVERY = 5;

function mulberry32(seed: number): () => number {
  let a = seed;
  return () => {
    a |= 0;
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function proposal(uci: string): Proposal {
  const promotion = uci.slice(4) as Proposal["promotion"] | "";
  return { from: uci.slice(0, 2), to: uci.slice(2, 4), ...(promotion ? { promotion } : {}) };
}

function play(fen: string, uci: string) {
  const judged = judgeMove(fen, proposal(uci));
  if (!judged) throw new Error(`${uci} is not legal in ${fen}`);
  return judged;
}

function entry(name: string, fen: string) {
  return { name, fen, ...describe(fen) };
}

export function buildFixtures() {
  const positions = [];
  for (const [name, fens] of NAMED) {
    fens.forEach((fen, i) => positions.push(entry(fens.length > 1 ? `${name} ${i + 1}` : name, fen)));
  }
  const random = mulberry32(SEED);
  for (let game = 1; game <= RANDOM_GAMES; game++) {
    let fen = START;
    for (let ply = 1; ply <= MAX_PLIES; ply++) {
      const { moves } = describe(fen);
      if (moves.length === 0) break;
      fen = play(fen, moves[Math.floor(random() * moves.length)]).fenAfter;
      if (ply % EVERY === 0) positions.push(entry(`random game ${game} ply ${ply}`, fen));
    }
  }
  const games = GAMES.map(([name, line]) => {
    const ucis = line.split(" ");
    let fen = START;
    const keys = ucis.map((uci) => {
      const judged = play(fen, uci);
      fen = judged.fenAfter;
      return judged.positionKey;
    });
    return { name, ucis, keys, finalVerdict: describe(fen).verdict };
  });
  return { library: LIBRARY, positions, games };
}

if (import.meta.main) {
  const fixtures = buildFixtures();
  await Deno.writeTextFile(
    new URL("./positions.json", import.meta.url),
    JSON.stringify(fixtures, null, 2) + "\n",
  );
  console.log(`positions.json: ${fixtures.positions.length} positions, ${fixtures.games.length} games`);
}
