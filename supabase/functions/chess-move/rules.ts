// supabase/functions/chess-move/rules.ts
// The referee's rules: the only file that imports the chess library.
// chess.js 1.4.0, BSD-2-Clause, no dependencies, pinned exactly (never a
// range): fixtures/positions.json was written by this version, and the Dart
// engine is held to that file (Decisions 1, 2, 4, 5).
import { Chess } from "npm:chess.js@1.4.0";

export interface Proposal {
  from: string;
  to: string;
  promotion?: "q" | "r" | "b" | "n";
}

export interface Judged {
  uci: string;
  san: string;
  fenAfter: string;
  positionKey: string;
  outcome: "checkmate" | "stalemate" | "insufficient_material" | null;
}

type Verdict = "playing" | "checkmate" | "stalemate" | "insufficient_material";

function uciOf(m: { from: string; to: string; promotion?: string }): string {
  return m.from + m.to + (m.promotion ?? "");
}

/** Decision 5: FEN fields 1–3, then the FEN's own en passant square only when
 * a legal en passant capture exists, else `-`. Taken from the legal moves, so
 * it does not depend on how the library writes the field. */
function keyOf(chess: Chess, fen: string): string {
  const fields = fen.split(" ");
  const enPassant = chess.moves({ verbose: true }).some((m) => m.flags.includes("e"));
  return `${fields.slice(0, 3).join(" ")} ${enPassant ? fields[3] : "-"}`;
}

function verdictOf(chess: Chess): Verdict {
  if (chess.isCheckmate()) return "checkmate";
  if (chess.isStalemate()) return "stalemate";
  if (chess.isInsufficientMaterial()) return "insufficient_material";
  return "playing";
}

/** The legal move [move] is in [fen], played; null when it is not legal. The
 * match is made here, not left to the library's `move()`, which accepts a
 * promotion piece on an ordinary move. */
export function judgeMove(fen: string, move: Proposal): Judged | null {
  const chess = new Chess(fen);
  const legal = chess.moves({ verbose: true }).find((m) =>
    m.from === move.from && m.to === move.to && (m.promotion ?? null) === (move.promotion ?? null)
  );
  if (!legal) return null;
  chess.move(legal.san);
  const fenAfter = chess.fen();
  const verdict = verdictOf(chess);
  return {
    uci: uciOf(legal),
    san: legal.san,
    fenAfter,
    positionKey: keyOf(chess, fenAfter),
    outcome: verdict === "playing" ? null : verdict,
  };
}

/** Decision 5's repetition key of [fen]. */
export function positionKey(fen: string): string {
  return keyOf(new Chess(fen), fen);
}

/** How [fen] stands: its legal moves as sorted UCI, check, verdict and key. */
export function describe(fen: string): {
  moves: string[];
  inCheck: boolean;
  verdict: Verdict;
  key: string;
} {
  const chess = new Chess(fen);
  return {
    moves: chess.moves({ verbose: true }).map(uciOf).sort(),
    inCheck: chess.inCheck(),
    verdict: verdictOf(chess),
    key: keyOf(chess, fen),
  };
}
