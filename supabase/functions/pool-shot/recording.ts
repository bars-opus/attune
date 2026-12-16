// supabase/functions/pool-shot/recording.ts
// The shot recording (Spec §4.2, §4.3), read exactly as the Dart engine
// writes it (lib/features/games/pool/engine/pool_recording.dart, poolDecode):
// little-endian, header 'P8' format u8 engine u8 duration_ms u16
// event_count u16 track_count u8; events of 6 bytes (t u16, kind u8, a u8,
// b u8, force u8); tracks (ball u8, n u16, then n × (t u16, x i16, y i16)).
// decode() answers null for anything the engine would refuse; it never
// throws and never says why (nothing about a recording is logged).
import type { Ball, Ev } from "./rules.ts";

export const MAX_RECORDING_BYTES = 16384;
export const MAX_EVENTS = 600;
export const MAX_KEYFRAMES = 2400;
export const MAX_DURATION_MS = 30000;
/** The longest base64 text of a 16 KB recording. */
export const MAX_RECORDING_BASE64 = Math.ceil(MAX_RECORDING_BYTES / 3) * 4;

export type RecEvent = Ev & { force: number };
export interface Keyframe {
  t: number;
  x: number;
  y: number;
}
export interface Recording {
  format: number;
  engine: number;
  durationMs: number;
  events: RecEvent[];
  tracks: { ball: number; frames: Keyframe[] }[];
}

const HEADER = 9;
const BASE64 = /^(?:[A-Za-z0-9+/]{4})*(?:[A-Za-z0-9+/]{2}==|[A-Za-z0-9+/]{3}=)?$/;

class Bad extends Error {}

function bytesOf(base64: string): Uint8Array | null {
  if (typeof base64 !== "string" || base64.length === 0 || base64.length > MAX_RECORDING_BASE64) return null;
  if (!BASE64.test(base64)) return null;
  try {
    return Uint8Array.from(atob(base64), (c) => c.charCodeAt(0));
  } catch {
    return null;
  }
}

/** The recording in [base64], or null when Spec §4.2–4.3 does not allow it. */
export function decode(base64: string): Recording | null {
  const bytes = bytesOf(base64);
  if (!bytes) return null;
  try {
    return parse(bytes);
  } catch (e) {
    if (e instanceof Bad || e instanceof RangeError) return null;
    throw e;
  }
}

function parse(bytes: Uint8Array): Recording {
  const bad = (): never => {
    throw new Bad();
  };
  if (bytes.length > MAX_RECORDING_BYTES || bytes.length < HEADER) bad();
  const d = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  if (d.getUint8(0) !== 0x50 || d.getUint8(1) !== 0x38) bad();
  const format = d.getUint8(2), engine = d.getUint8(3);
  if (format !== 1 || engine !== 1) bad();
  const durationMs = d.getUint16(4, true);
  if (durationMs > MAX_DURATION_MS) bad();
  const eventCount = d.getUint16(6, true);
  if (eventCount > MAX_EVENTS) bad();
  const trackCount = d.getUint8(8);
  if (trackCount > 16) bad();

  let o = HEADER;
  const need = (n: number) => {
    if (o + n > bytes.length) bad();
  };

  const events: RecEvent[] = [];
  let lastT = 0;
  for (let i = 0; i < eventCount; i++) {
    need(6);
    const t = d.getUint16(o, true);
    const kind = d.getUint8(o + 2);
    const a = d.getUint8(o + 3), b = d.getUint8(o + 4);
    const force = d.getUint8(o + 5);
    o += 6;
    if (t > durationMs || t < lastT) bad();
    lastT = t;
    if (a > 15) bad();
    if (kind === 1) {
      if (b > 15 || a >= b) bad();
    } else if (kind === 2) {
      if (b > 4) bad();
    } else if (kind === 3) {
      if (b > 5) bad();
    } else {
      bad();
    }
    events.push({ t, kind: kind as 1 | 2 | 3, a, b, force });
  }

  const tracks: Recording["tracks"] = [];
  const seen = new Set<number>();
  let keyframes = 0;
  for (let i = 0; i < trackCount; i++) {
    need(3);
    const ball = d.getUint8(o);
    const n = d.getUint16(o + 1, true);
    o += 3;
    if (ball > 15 || seen.has(ball) || n === 0) bad();
    seen.add(ball);
    keyframes += n;
    if (keyframes > MAX_KEYFRAMES) bad();
    need(6 * n);
    const frames: Keyframe[] = [];
    let prev = -1;
    for (let k = 0; k < n; k++) {
      const t = d.getUint16(o, true);
      const x = d.getInt16(o + 2, true);
      const y = d.getInt16(o + 4, true);
      o += 6;
      if (t > durationMs || t <= prev) bad();
      prev = t;
      frames.push({ t, x, y });
    }
    tracks.push({ ball, frames });
  }
  if (o !== bytes.length) bad();
  return { format, engine, durationMs, events, tracks };
}

/** [rec] as the engine writes it, in base64 (tests and the scripted game). */
export function encode(rec: Recording): string {
  const frames = rec.tracks.reduce((n, t) => n + t.frames.length, 0);
  const bytes = new Uint8Array(HEADER + 6 * rec.events.length + 3 * rec.tracks.length + 6 * frames);
  const d = new DataView(bytes.buffer);
  bytes[0] = 0x50;
  bytes[1] = 0x38;
  d.setUint8(2, rec.format);
  d.setUint8(3, rec.engine);
  d.setUint16(4, rec.durationMs, true);
  d.setUint16(6, rec.events.length, true);
  d.setUint8(8, rec.tracks.length);
  let o = HEADER;
  for (const e of rec.events) {
    d.setUint16(o, e.t, true);
    d.setUint8(o + 2, e.kind);
    d.setUint8(o + 3, e.a);
    d.setUint8(o + 4, e.b);
    d.setUint8(o + 5, e.force);
    o += 6;
  }
  for (const t of rec.tracks) {
    d.setUint8(o, t.ball);
    d.setUint16(o + 1, t.frames.length, true);
    o += 3;
    for (const f of t.frames) {
      d.setUint16(o, f.t, true);
      d.setInt16(o + 2, f.x, true);
      d.setInt16(o + 4, f.y, true);
      o += 6;
    }
  }
  let s = "";
  for (const b of bytes) s += String.fromCharCode(b);
  return btoa(s);
}

/** The table after [rec] (Spec §4.2): each track's last keyframe, every
 * ball with no track where it was, pocketed balls gone; in id order. */
export function ballsAfter(before: Ball[], rec: Recording): Ball[] {
  const pocketed = new Set(rec.events.filter((e) => e.kind === 3).map((e) => e.a));
  const ends = new Map(rec.tracks.map((t) => [t.ball, t.frames[t.frames.length - 1]]));
  return before
    .filter((b) => !pocketed.has(b.id))
    .map((b) => {
      const end = ends.get(b.id);
      return end ? { id: b.id, x: end.x, y: end.y } : { id: b.id, x: b.x, y: b.y };
    })
    .sort((p, q) => p.id - q.id);
}
