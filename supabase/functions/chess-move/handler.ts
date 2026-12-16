// supabase/functions/chess-move/handler.ts
// Chess Phase 2: the referee. A signed-in player proposes a move; the
// server reads the position (chess_move_context), judges the move with
// chess.js (rules.ts) and has the SQL writer store it (chess_apply_move),
// which repeats every check under the session's row lock. The actor is
// always the token's user: any id in the body is ignored. Logs carry the
// error's name only, never the body, a FEN, a move or an id.
import { type Judged, judgeMove, type Proposal } from "./rules.ts";

export interface ChessMoveDeps {
  /** The JWT's user id; null when the token is missing or invalid. */
  userId: () => Promise<string | null>;
  context: (a: { sessionId: string; actor: string; ply: number; uci: string }) => Promise<Record<string, unknown>>;
  apply: (a: { sessionId: string; actor: string; ply: number; judged: Judged }) => Promise<Record<string, unknown>>;
  /** Ends the game when it is active and lapsed (chess_lapse_session);
   * answers whether it did. Called only after the context's SESSION_EXPIRED. */
  lapse: (a: { sessionId: string }) => Promise<boolean>;
}

const MAX_BODY_BYTES = 1024;
const MAX_PLY = 10000;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const SQUARE = /^[a-h][1-8]$/;
const PROMOTIONS = new Set(["q", "r", "b", "n"]);

// The sentences are chess_error's (20270113100800), so the app reads one shape.
const INVALID_INPUT = { error: true, code: "INVALID_INPUT", message: "Invalid value provided." };
const UNAUTHORIZED = { error: true, code: "UNAUTHORIZED", message: "Please sign in to play games." };
const ILLEGAL_MOVE = { error: true, code: "ILLEGAL_MOVE", message: "That move is not allowed." };

function reply(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json" } });
}

/** The body as text, or null when it is longer than [limit] bytes. Reads no
 * more than limit + 1 bytes, whatever Content-Length says. */
async function readLimited(req: Request, limit: number): Promise<string | null> {
  if (!req.body) return "";
  const reader = req.body.getReader();
  const chunks: Uint8Array[] = [];
  let total = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    total += value.byteLength;
    if (total > limit) {
      await reader.cancel().catch(() => {});
      return null;
    }
    chunks.push(value);
  }
  const bytes = new Uint8Array(total);
  let offset = 0;
  for (const chunk of chunks) {
    bytes.set(chunk, offset);
    offset += chunk.byteLength;
  }
  return new TextDecoder().decode(bytes);
}

interface MoveInput {
  sessionId: string;
  proposal: Proposal;
  ply: number;
}

function parseInput(text: string): MoveInput | null {
  let body: unknown;
  try {
    body = JSON.parse(text);
  } catch {
    return null;
  }
  if (typeof body !== "object" || body === null || Array.isArray(body)) return null;
  const { session_id, from, to, promotion, ply } = body as Record<string, unknown>;
  if (typeof session_id !== "string" || !UUID.test(session_id)) return null;
  if (typeof from !== "string" || !SQUARE.test(from)) return null;
  if (typeof to !== "string" || !SQUARE.test(to)) return null;
  if (promotion !== undefined && promotion !== null) {
    if (typeof promotion !== "string" || !PROMOTIONS.has(promotion)) return null;
  }
  if (typeof ply !== "number" || !Number.isInteger(ply) || ply < 0 || ply > MAX_PLY) return null;
  const proposal: Proposal = { from, to };
  if (typeof promotion === "string") proposal.promotion = promotion as Proposal["promotion"];
  return { sessionId: session_id, proposal, ply };
}

export async function handleChessMove(req: Request, deps: ChessMoveDeps): Promise<Response> {
  if (req.method !== "POST") return reply({ error: true, code: "METHOD_NOT_ALLOWED" }, 405);
  try {
    const text = await readLimited(req, MAX_BODY_BYTES);
    const input = text === null ? null : parseInput(text);
    if (!input) return reply(INVALID_INPUT);

    const actor = await deps.userId();
    if (!actor) return reply(UNAUTHORIZED, 401);

    const { sessionId, proposal, ply } = input;
    const uci = proposal.from + proposal.to + (proposal.promotion ?? "");
    const context = await deps.context({ sessionId, actor, ply, uci });
    if (context.error === true && context.code === "SESSION_EXPIRED") {
      // The context only reads (review Phase 3 I1): end a lapsed game here,
      // so the app's re-read shows it ended. A failure keeps the answer.
      try {
        await deps.lapse({ sessionId });
      } catch (error) {
        console.error(`chess_lapse_failed ${error instanceof Error ? error.name : typeof error}`);
      }
      return reply(context);
    }
    if (context.error === true || context.existing === true) return reply(context);
    if (typeof context.fen !== "string") throw new TypeError("context_without_fen");

    const judged = judgeMove(context.fen, proposal);
    if (!judged) return reply(ILLEGAL_MOVE);

    return reply(await deps.apply({ sessionId, actor, ply, judged }));
  } catch (error) {
    console.error(`chess_move_failed ${error instanceof Error ? error.name : typeof error}`);
    return reply({ error: true, code: "INTERNAL_ERROR" }, 500);
  }
}
