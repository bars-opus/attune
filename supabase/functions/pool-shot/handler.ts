// supabase/functions/pool-shot/handler.ts
// Pool, the referee (Spec §7). A signed-in player sends one shot: its input
// and the recording their phone made. The server reads the table
// (pool_shot_context), checks the input and the recording (sanity.ts),
// applies the rules (rules.ts) and has the SQL writer store it
// (pool_apply_shot), which repeats every check under the session's row
// lock. The actor is always the token's user: any id in the body is
// ignored. Logs carry the error's name only, never the body, a recording,
// a position or an id.
import { type Ball, type Group, type Judged, judge, onEight, type Phase } from "./rules.ts";
import { ballsAfter, decode, MAX_RECORDING_BASE64 } from "./recording.ts";
import { type Input, parseInput, placeProblem, sane } from "./sanity.ts";

export interface PoolShotDeps {
  /** The JWT's user id; null when the token is missing or invalid. */
  userId: () => Promise<string | null>;
  context: (a: { sessionId: string; actor: string; shotNo: number; recSha256: string }) => Promise<Record<string, unknown>>;
  apply: (a: {
    sessionId: string;
    actor: string;
    shotNo: number;
    input: Input;
    rec: string;
    recSha256: string;
    judged: Judged;
  }) => Promise<Record<string, unknown>>;
  /** Ends the game when it is active and lapsed (pool_lapse_session).
   * Called only after the context's SESSION_EXPIRED. */
  lapse: (sessionId: string) => Promise<void>;
}

/** Spec §4.3: the request body is at most 32 KB. */
const MAX_BODY_BYTES = 32_768;
const MAX_SHOT_NO = 10_000;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const PHASES = new Set(["break", "open", "groups"]);

// The sentences are pool_error's (20270113100900), so the app reads one shape.
const INVALID_INPUT = { error: true, code: "INVALID_INPUT", message: "Invalid value provided." };
const UNAUTHORIZED = { error: true, code: "UNAUTHORIZED", message: "Please sign in to play games." };
const BAD_RECORDING = { error: true, code: "BAD_RECORDING", message: "That shot could not be checked." };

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

interface ShotBody {
  sessionId: string;
  shotNo: number;
  input: Input;
  rec: string;
  recording: NonNullable<ReturnType<typeof decode>>;
}

function parseBody(text: string): ShotBody | null {
  let body: unknown;
  try {
    body = JSON.parse(text);
  } catch {
    return null;
  }
  if (typeof body !== "object" || body === null || Array.isArray(body)) return null;
  const { session_id, shot_no, input, rec } = body as Record<string, unknown>;
  if (typeof session_id !== "string" || !UUID.test(session_id)) return null;
  if (typeof shot_no !== "number" || !Number.isInteger(shot_no) || shot_no < 0 || shot_no > MAX_SHOT_NO) return null;
  const parsed = parseInput(input);
  if (!parsed) return null;
  if (typeof rec !== "string" || rec.length > MAX_RECORDING_BASE64) return null;
  const recording = decode(rec);
  if (!recording) return null;
  return { sessionId: session_id, shotNo: shot_no, input: parsed, rec, recording };
}

async function sha256Hex(text: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
  return [...new Uint8Array(digest)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

function isInt(v: unknown): v is number {
  return typeof v === "number" && Number.isInteger(v);
}

/** The table the context answered, or a TypeError: the server's own reply
 * in the wrong shape is a failure, never a guess. */
function tableOf(context: Record<string, unknown>): {
  phase: Phase;
  balls: Ball[];
  ballInHand: boolean;
  shooterGroup: Group | null;
  shotNo: number;
  shotLimit: number;
} {
  const { phase, balls, ball_in_hand, shooter_group, shot_no, shot_limit } = context;
  if (typeof phase !== "string" || !PHASES.has(phase) || !Array.isArray(balls) ||
    typeof ball_in_hand !== "boolean" ||
    (shooter_group !== null && shooter_group !== "solids" && shooter_group !== "stripes") ||
    !isInt(shot_no) || !isInt(shot_limit) ||
    !balls.every((b) => Array.isArray(b) && b.length === 3 && b.every(isInt))) {
    throw new TypeError("context_shape");
  }
  return {
    phase: phase as Phase,
    balls: (balls as number[][]).map(([id, x, y]) => ({ id, x, y })),
    ballInHand: ball_in_hand,
    shooterGroup: shooter_group as Group | null,
    shotNo: shot_no,
    shotLimit: shot_limit,
  };
}

export async function handlePoolShot(req: Request, deps: PoolShotDeps): Promise<Response> {
  if (req.method !== "POST") return reply({ error: true, code: "METHOD_NOT_ALLOWED" }, 405);
  try {
    const text = await readLimited(req, MAX_BODY_BYTES);
    const body = text === null ? null : parseBody(text);
    if (!body) return reply(INVALID_INPUT);

    const actor = await deps.userId();
    if (!actor) return reply(UNAUTHORIZED, 401);

    const { sessionId, shotNo, input, rec, recording } = body;
    const recSha256 = await sha256Hex(rec);
    const context = await deps.context({ sessionId, actor, shotNo, recSha256 });
    if (context.error === true && context.code === "SESSION_EXPIRED") {
      // The context only reads: end a lapsed game here, so the app's re-read
      // shows it ended. A failure keeps the answer.
      try {
        await deps.lapse(sessionId);
      } catch (error) {
        console.error(`pool_lapse_failed ${error instanceof Error ? error.name : typeof error}`);
      }
      return reply(context);
    }
    if (context.error === true || context.existing === true) return reply(context);

    const table = tableOf(context);

    // place exactly when the shooter has ball in hand, legal where it lands
    // (behind the head string on the break).
    if ((input.place !== null) !== table.ballInHand) return reply(INVALID_INPUT);
    let before = table.balls;
    if (input.place) {
      if (placeProblem(input.place, before, table.phase === "break")) return reply(INVALID_INPUT);
      before = [...before.filter((b) => b.id !== 0), { id: 0, x: input.place[0], y: input.place[1] }];
    }
    before = [...before].sort((p, q) => p.id - q.id);

    // call exactly when on the 8; a call sent otherwise is ignored, stored null.
    const situation = { phase: table.phase, balls: before, shooterGroup: table.shooterGroup, shotNo: table.shotNo };
    const eight = onEight(situation);
    if (eight && input.call === null) return reply(INVALID_INPUT);
    const stored: Input = { ...input, call: eight ? input.call : null };

    if (sane(before, stored, recording) !== null) return reply(BAD_RECORDING);

    const judged = judge(situation, recording.events, ballsAfter(before, recording), stored.call, table.shotLimit);
    return reply(await deps.apply({ sessionId, actor, shotNo, input: stored, rec, recSha256, judged }));
  } catch (error) {
    console.error(`pool_shot_failed ${error instanceof Error ? error.name : typeof error}`);
    return reply({ error: true, code: "INTERNAL_ERROR" }, 500);
  }
}
