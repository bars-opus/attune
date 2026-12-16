// supabase/functions/pool-shot/sanity.ts
// The input's ranges (Spec §4.1), where a cue ball may be put down, and the
// sanity checks on a recording (Spec §6). They check that a recording could
// be a shot on this table; they do not run the physics again (approach A's
// accepted weakness, Spec §1). sane() answers a short reason name for the
// tests only: the handler answers BAD_RECORDING and never logs or returns it.
import type { Ball } from "./rules.ts";
import type { Recording } from "./recording.ts";
import { MAX_DURATION_MS, MAX_EVENTS, MAX_KEYFRAMES } from "./recording.ts";
import { TABLE } from "./table.ts";

export interface Input {
  place: [number, number] | null;
  aim: [number, number];
  power: number;
  spin: [number, number];
  call: number | null;
}

const KEYS = ["aim", "call", "place", "power", "spin"];
/** Positions as the recording carries them (i16). */
const MAX_COORD = 32767;
/** 10 m/s in u per ms (0.05 mm units). */
const MAX_U_PER_MS = 200;
/** A pocketed ball's last keyframe is within 0.08 m of its capture centre. */
const POCKET_END = 1600;
/** Rounding allowance on a track's first keyframe and between balls. */
const SLACK = 2;
/** cos 4°: the cue ball's first movement is within 4° of the aim. */
const COS_4 = Math.cos((4 * Math.PI) / 180);
/** A first movement shorter than this is too short to measure an angle on. */
const MIN_AIM_RUN = 50;
/** A ball at rest in a pocket's mouth (between the nose lines and the jaws'
 * throat) is not outside the cushions: within 0.13 m of the capture centre. */
const MOUTH = 2600;

function isInt(v: unknown, lo: number, hi: number): v is number {
  return typeof v === "number" && Number.isInteger(v) && v >= lo && v <= hi;
}
function isPair(v: unknown, lo: number, hi: number): v is [number, number] {
  return Array.isArray(v) && v.length === 2 && isInt(v[0], lo, hi) && isInt(v[1], lo, hi);
}

/** The input in [value], or null unless it has exactly Spec §4.1's five keys
 * in their ranges, integers only. */
export function parseInput(value: unknown): Input | null {
  if (value === null || typeof value !== "object" || Array.isArray(value)) return null;
  const o = value as Record<string, unknown>;
  const keys = Object.keys(o).sort();
  if (keys.length !== KEYS.length || keys.some((k, i) => k !== KEYS[i])) return null;
  if (o.place !== null && !isPair(o.place, -MAX_COORD, MAX_COORD)) return null;
  if (!isPair(o.aim, -1_000_000, 1_000_000) || (o.aim[0] === 0 && o.aim[1] === 0)) return null;
  if (!isInt(o.power, 1, 1000)) return null;
  if (!isPair(o.spin, -500, 500) || o.spin[0] ** 2 + o.spin[1] ** 2 > 500 ** 2) return null;
  if (o.call !== null && !isInt(o.call, 0, 5)) return null;
  return {
    place: o.place === null ? null : [o.place[0], o.place[1]],
    aim: [o.aim[0], o.aim[1]],
    power: o.power,
    spin: [o.spin[0], o.spin[1]],
    call: o.call === null ? null : o.call,
  };
}

function offTable(x: number, y: number): boolean {
  return Math.abs(x) > TABLE.halfWidth - TABLE.ballRadius || Math.abs(y) > TABLE.halfLength - TABLE.ballRadius;
}
function inCapture(x: number, y: number): boolean {
  return TABLE.pockets.some((p) => (x - p.capture[0]) ** 2 + (y - p.capture[1]) ** 2 < p.captureRadius ** 2);
}

/** Why the cue ball may not be put down at [place] (in the engine's order,
 * PoolTable.placementProblem): 'off' the table, in a 'pocket', on a 'ball',
 * ahead of the 'head' string on the break; null when it may. */
export function placeProblem(place: [number, number], balls: Ball[], headOnly: boolean): string | null {
  const [x, y] = place;
  if (offTable(x, y)) return "off";
  if (inCapture(x, y)) return "pocket";
  const d = TABLE.ballDiameter;
  if (balls.some((b) => b.id !== 0 && (b.x - x) ** 2 + (b.y - y) ** 2 < d * d)) return "ball";
  if (headOnly && y > TABLE.headString) return "head";
  return null;
}

/** null when [rec] could be the shot [input] from [before] (the table with
 * the cue ball already placed); else a short reason name. */
export function sane(before: Ball[], input: Input, rec: Recording): string | null {
  // Known format and engine; sizes within Spec §4.3.
  if (rec.format !== 1 || rec.engine !== 1) return "format";
  const keyframes = rec.tracks.reduce((n, t) => n + t.frames.length, 0);
  if (rec.durationMs > MAX_DURATION_MS || rec.events.length > MAX_EVENTS || keyframes > MAX_KEYFRAMES ||
    rec.tracks.length > 16) return "size";

  // Times never go back and none passes the duration.
  let last = 0;
  for (const e of rec.events) {
    if (e.t < last || e.t > rec.durationMs) return "time";
    last = e.t;
  }
  for (const t of rec.tracks) {
    let prev = -1;
    for (const f of t.frames) {
      if (f.t <= prev || f.t > rec.durationMs) return "time";
      prev = f.t;
    }
  }

  // Every ball named is on the table before the shot.
  const at = new Map(before.map((b) => [b.id, b]));
  for (const e of rec.events) {
    if (!at.has(e.a) || (e.kind === 1 && !at.has(e.b))) return "unknown_ball";
  }
  for (const t of rec.tracks) {
    if (!at.has(t.ball) || t.frames.length === 0) return "unknown_ball";
  }

  // At most one track and one pocketing per ball.
  const tracks = new Map<number, Recording["tracks"][number]>();
  for (const t of rec.tracks) {
    if (tracks.has(t.ball)) return "two_tracks";
    tracks.set(t.ball, t);
  }
  const pocketedAt = new Map<number, number>(); // ball -> index of its kind 3 event
  rec.events.forEach((e, i) => {
    if (e.kind === 3) pocketedAt.set(e.a, pocketedAt.has(e.a) ? -1 : i);
  });
  if ([...pocketedAt.values()].includes(-1)) return "pocketed_twice";

  // Each track starts where its ball was; the cue ball's at place.
  if (input.place) {
    const cue = tracks.get(0);
    if (cue && Math.hypot(cue.frames[0].x - input.place[0], cue.frames[0].y - input.place[1]) > SLACK) return "place";
  }
  for (const t of rec.tracks) {
    const b = at.get(t.ball)!;
    if (Math.hypot(t.frames[0].x - b.x, t.frames[0].y - b.y) > SLACK) return "start";
  }

  // No ball moves faster than 10 m/s between neighbouring keyframes.
  for (const t of rec.tracks) {
    for (let k = 1; k < t.frames.length; k++) {
      const p = t.frames[k - 1], q = t.frames[k];
      if (Math.hypot(q.x - p.x, q.y - p.y) > MAX_U_PER_MS * (q.t - p.t)) return "speed";
    }
  }

  // A pocketed ball ends at its pocket and takes no part in anything after.
  for (const [ball, index] of pocketedAt) {
    const e = rec.events[index];
    const t = tracks.get(ball);
    if (!t) return "pocket_end";
    const end = t.frames[t.frames.length - 1];
    const p = TABLE.pockets[e.b];
    if (Math.hypot(end.x - p.capture[0], end.y - p.capture[1]) > POCKET_END) return "pocket_end";
    for (let i = index + 1; i < rec.events.length; i++) {
      const later = rec.events[i];
      if (later.a === ball || (later.kind === 1 && later.b === ball)) return "after_pocket";
    }
  }

  // The cue ball moves, and first along the aim (within 4°): from its start
  // to its last keyframe strictly before its first event, a straight run. An
  // event's ms is the whole ms at or after the contact, so the keyframe at
  // that ms is already past it (deflected); it is never part of the run.
  // With no event the whole track is the run.
  const cue = tracks.get(0);
  if (!cue) return "no_cue";
  const firstCueEvent = rec.events.find((e) => e.a === 0 || (e.kind === 1 && e.b === 0));
  const limit = firstCueEvent ? firstCueEvent.t : Infinity;
  let run = cue.frames[0];
  for (const f of cue.frames) {
    if (f.t < limit) run = f;
  }
  const dx = run.x - cue.frames[0].x, dy = run.y - cue.frames[0].y;
  const len = Math.hypot(dx, dy);
  if (len >= MIN_AIM_RUN) {
    const cos = (dx * input.aim[0] + dy * input.aim[1]) / (len * Math.hypot(input.aim[0], input.aim[1]));
    if (cos < COS_4) return "aim";
  }

  // Every ball left on the table ends outside every capture circle, inside
  // the cushions (or at rest in a pocket's mouth), and apart from the others.
  const ends: Ball[] = [];
  for (const b of before) {
    if (pocketedAt.has(b.id)) continue;
    const t = tracks.get(b.id);
    const end = t ? t.frames[t.frames.length - 1] : b;
    ends.push({ id: b.id, x: end.x, y: end.y });
  }
  for (const b of ends) {
    if (inCapture(b.x, b.y)) return "in_pocket";
    if (offTable(b.x, b.y) && !TABLE.pockets.some((p) => Math.hypot(b.x - p.capture[0], b.y - p.capture[1]) <= MOUTH)) {
      return "off_table";
    }
  }
  const apart = (TABLE.ballDiameter - SLACK) ** 2;
  for (let i = 0; i < ends.length; i++) {
    for (let j = i + 1; j < ends.length; j++) {
      if ((ends[i].x - ends[j].x) ** 2 + (ends[i].y - ends[j].y) ** 2 < apart) return "overlap";
    }
  }
  return null;
}
