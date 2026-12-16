// supabase/functions/pool-shot/rules.ts
// The referee's rules (Spec §6): a pure function of the table before, the
// recording's events and the table after. No I/O, no clock, no randomness.
// The steps below run in the spec's order (1 facts, 2 fouls, 3 the 8,
// 4 groups, 5 turn, 6 ball in hand, 7 the shot limit).

export type Phase = "break" | "open" | "groups";
export type Group = "solids" | "stripes";

/** A ball on the table, in u (0.05 mm), origin at the table's centre. */
export interface Ball {
  id: number;
  x: number;
  y: number;
}

/** A recording event: kind 1 ball on ball (a < b), 2 cushion (a ball,
 * b rail 0–3 or 4 jaw/point), 3 pocketed (a ball, b pocket 0–5). */
export interface Ev {
  t: number;
  kind: 1 | 2 | 3;
  a: number;
  b: number;
}

export interface Before {
  phase: Phase;
  /** The table at the start of the shot, the placed cue ball included. */
  balls: Ball[];
  shooterGroup: Group | null;
  /** pool_shot_no before this shot (0 for the break). */
  shotNo: number;
}

export interface Verdict {
  fouls: string[];
  first_contact: number | null;
  pocketed: [number, number][];
  assigned: Group | null;
  eight_spotted: boolean;
  turn: "same" | "other";
  result: null | "win" | "loss" | "draw";
  reason: string | null;
}

export interface Judged {
  verdict: Verdict;
  phase: Phase;
  ballInHand: boolean;
  /** The table after: pocketed balls gone (the cue ball too on a scratch),
   * the 8 put back when it fell on the break. */
  balls: Ball[];
}

/** Spec §3.1, in u. */
const FOOT_SPOT_Y = 9906;
const HALF_LENGTH = 19812;
const BALL_DIAMETER = 1143; // 2R
const SPOT_STEP = 143;

export function groupOf(id: number): Group | null {
  if (id >= 1 && id <= 7) return "solids";
  if (id >= 9 && id <= 15) return "stripes";
  return null;
}

/** On the 8: phase groups and none of the shooter's group on the table. */
export function onEight(before: Before): boolean {
  if (before.phase !== "groups" || before.shooterGroup === null) return false;
  return !before.balls.some((b) => groupOf(b.id) === before.shooterGroup);
}

function free(x: number, y: number, balls: Ball[]): boolean {
  return balls.every((b) => (b.x - x) ** 2 + (b.y - y) ** 2 >= BALL_DIAMETER * BALL_DIAMETER);
}

/** The 8 put back: the foot spot, else the nearest free place on the centre
 * line towards the foot rail in steps of 143 u; failing that (the line to the
 * rail is full), the same towards the head. [balls] is the table without the 8. */
export function spotEight(balls: Ball[]): Ball {
  const others = balls.filter((b) => b.id !== 8);
  const maxY = HALF_LENGTH - Math.ceil(BALL_DIAMETER / 2);
  for (let y = FOOT_SPOT_Y; y <= maxY; y += SPOT_STEP) {
    if (free(0, y, others)) return { id: 8, x: 0, y };
  }
  for (let y = FOOT_SPOT_Y - SPOT_STEP; y >= -maxY; y -= SPOT_STEP) {
    if (free(0, y, others)) return { id: 8, x: 0, y };
  }
  return { id: 8, x: 0, y: FOOT_SPOT_Y };
}

export function judge(before: Before, events: Ev[], after: Ball[], call: number | null, shotLimit: number): Judged {
  const phase = before.phase;
  const shooterOnEight = onEight(before);

  // 1. Facts.
  // Every ball the cue ball touches in the ms of its first contact counts as
  // first (contacts within one ms are one moment): if any of them is a legal
  // first ball the hit is legal, and that ball is first_contact.
  const firstHit = events.find((e) => e.kind === 1 && e.a === 0);
  const firstIds = firstHit ? events.filter((e) => e.kind === 1 && e.a === 0 && e.t === firstHit.t).map((e) => e.b) : [];
  const wrongFirst = (id: number) =>
    phase === "open" ? id === 8 : shooterOnEight ? id !== 8 : groupOf(id) !== before.shooterGroup;
  const first = firstHit
    ? (phase === "break" ? firstHit.b : (firstIds.find((id) => !wrongFirst(id)) ?? firstHit.b))
    : null;
  const pocketedEvents = events.filter((e) => e.kind === 3);
  const pocketed: [number, number][] = pocketedEvents.map((e) => [e.a, e.b]);
  const pocketedIds = pocketedEvents.map((e) => e.a);
  const scratch = pocketedIds.includes(0);
  const objectPocketed = pocketedIds.filter((id) => id !== 0);
  const railAfter = firstHit !== undefined && events.some((e) => e.kind === 2 && e.t >= firstHit.t);
  const railed = new Set(events.filter((e) => e.kind === 2 && e.a !== 0).map((e) => e.a)).size;

  // 2. Fouls, every one that applies, in the spec's order.
  const fouls: string[] = [];
  if (first === null) fouls.push("no_contact");
  if (first !== null && phase !== "break" && wrongFirst(first)) fouls.push("wrong_ball_first");
  if (phase !== "break" && first !== null && pocketedIds.length === 0 && !railAfter) fouls.push("no_rail");
  if (phase === "break" && objectPocketed.length === 0 && railed < 4) fouls.push("soft_break");
  if (scratch) fouls.push("scratch");
  const foul = fouls.length > 0;

  // 3. The 8.
  let eightSpotted = false;
  let result: Verdict["result"] = null;
  let reason: string | null = null;
  const eightEvent = pocketedEvents.find((e) => e.a === 8);
  if (eightEvent) {
    if (phase === "break") {
      eightSpotted = true;
    } else if (foul) {
      result = "loss";
      reason = "eight_foul";
    } else if (!shooterOnEight) {
      result = "loss";
      reason = "eight_early";
    } else if (call !== eightEvent.b) {
      result = "loss";
      reason = "eight_wrong_pocket";
    } else {
      result = "win";
      reason = "eight_ball";
    }
  }

  // 4. Groups.
  let assigned: Group | null = null;
  let phaseAfter: Phase = phase;
  if (phase === "break") {
    phaseAfter = "open";
  } else if (phase === "open" && !foul) {
    const firstGroupBall = objectPocketed.find((id) => id !== 8);
    if (firstGroupBall !== undefined) {
      assigned = groupOf(firstGroupBall);
      phaseAfter = "groups";
    }
  }

  // 5. Turn.
  let again = false;
  if (!foul) {
    if (phase === "break") again = objectPocketed.length > 0;
    else if (phase === "open") again = objectPocketed.some((id) => id !== 8);
    else again = objectPocketed.some((id) => groupOf(id) === before.shooterGroup);
  }

  // 6. The table after: pocketed balls stay down; the 8 from the break is put back.
  const gone = new Set(pocketedIds);
  let balls = after.filter((b) => !gone.has(b.id));
  if (eightSpotted) balls = [...balls, spotEight(balls)];
  balls.sort((p, q) => p.id - q.id);

  // 7. The shot limit.
  if (result === null && before.shotNo + 1 >= shotLimit) {
    result = "draw";
    reason = "shot_limit";
  }

  return {
    verdict: {
      fouls,
      first_contact: first,
      pocketed,
      assigned,
      eight_spotted: eightSpotted,
      turn: again ? "same" : "other",
      result,
      reason,
    },
    phase: phaseAfter,
    ballInHand: foul,
    balls,
  };
}
