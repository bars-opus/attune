// supabase/functions/pool-shot/recording.test.ts
// The server reads the engine's own recordings (fixtures/shots.json, written
// by the Dart engine, test/features/games/pool/engine/pool_fixture_test.dart).
import { assert, assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { ballsAfter, decode, encode, type Recording } from "./recording.ts";
import type { Ball } from "./rules.ts";

interface FixtureShot {
  name: string;
  balls: [number, number, number][];
  input: { place: [number, number] | null };
  rec: string;
  after: [number, number, number][];
}
const FIXTURE = JSON.parse(
  await Deno.readTextFile(new URL("./fixtures/shots.json", import.meta.url)),
) as { engine: number; shots: FixtureShot[] };

function bytesOf(b64: string): Uint8Array {
  return Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
}
function b64Of(bytes: Uint8Array): string {
  let s = "";
  for (const b of bytes) s += String.fromCharCode(b);
  return btoa(s);
}
/** The table before a fixture shot: its balls and the cue ball at place. */
export function fixtureBefore(shot: FixtureShot): Ball[] {
  const balls = shot.balls.map(([id, x, y]) => ({ id, x, y }));
  if (shot.input.place) balls.push({ id: 0, x: shot.input.place[0], y: shot.input.place[1] });
  return balls.sort((p, q) => p.id - q.id);
}

Deno.test("the fixture holds the engine's eleven recordings", () => {
  assertEquals(FIXTURE.engine, 1);
  assertEquals(FIXTURE.shots.length, 11);
});

Deno.test("every fixture recording decodes", () => {
  for (const shot of FIXTURE.shots) {
    const bytes = bytesOf(shot.rec);
    const view = new DataView(bytes.buffer);
    const rec = decode(shot.rec);
    assert(rec, `${shot.name} did not decode`);
    assertEquals(rec.format, 1);
    assertEquals(rec.engine, 1);
    assertEquals(rec.durationMs, view.getUint16(4, true), shot.name);
    assertEquals(rec.events.length, view.getUint16(6, true), shot.name);
    assertEquals(rec.tracks.length, view.getUint8(8), shot.name);
    // And it is the same bytes again.
    assertEquals(encode(rec), shot.rec, shot.name);
  }
});

Deno.test("the table after is the fixture's after", () => {
  for (const shot of FIXTURE.shots) {
    const rec = decode(shot.rec)!;
    const after = ballsAfter(fixtureBefore(shot), rec).map((b) => [b.id, b.x, b.y]);
    assertEquals(after, shot.after, shot.name);
  }
});

// ── decode refuses (Task 5's corruptions, on a fixture recording) ────────

const SOFT = FIXTURE.shots.find((s) => s.name === "straight_in_soft")!;
function corrupt(f: (b: Uint8Array, v: DataView) => Uint8Array | void): string {
  const b = bytesOf(SOFT.rec);
  const out = f(b, new DataView(b.buffer)) ?? b;
  return b64Of(out);
}
const EV0 = 9, EV1 = 15, TRACK0 = 21;

const REFUSED: [string, string][] = [
  ["bad magic", corrupt((b) => { b[0] = 0x51; })],
  ["format 2", corrupt((b) => { b[2] = 2; })],
  ["engine 2", corrupt((b) => { b[3] = 2; })],
  ["short by one byte", corrupt((b) => b.slice(0, b.length - 1))],
  ["one byte too many", corrupt((b) => Uint8Array.from([...b, 0]))],
  ["a duration over 30 s", corrupt((_, v) => v.setUint16(4, 30001, true))],
  ["a time after the duration", corrupt((_, v) => v.setUint16(EV1, 1999, true))],
  ["times that go backwards", corrupt((_, v) => v.setUint16(EV1, 0, true))],
  ["keyframe times that go backwards", corrupt((_, v) => v.setUint16(TRACK0 + 3 + 6, 0, true))],
  ["a ball id of 16", corrupt((b) => { b[EV0 + 3] = 16; })],
  ["an unknown kind", corrupt((b) => { b[EV0 + 2] = 4; })],
  ["a ball-ball event with a ≥ b", corrupt((b) => { b[EV0 + 4] = b[EV0 + 3]; })],
  ["a track ball of 16", corrupt((b) => { b[TRACK0] = 16; })],
  ["an empty track", corrupt((_, v) => v.setUint16(TRACK0 + 1, 0, true))],
  ["not base64", "P8!!"],
  ["empty", ""],
  ["over 16 KB", btoa("P".repeat(16385))],
];

Deno.test("decode refuses", () => {
  // The cases above must really differ from the original (the offsets are right).
  const head = decode(SOFT.rec)!;
  assertEquals(head.events[0].kind, 1);
  assertEquals(head.events[1].kind, 3);
  for (const [name, b64] of REFUSED) {
    assertEquals(decode(b64), null, name);
  }
  const pocket6 = decode(SOFT.rec)!;
  pocket6.events[1] = { ...pocket6.events[1], b: 6 };
  assertEquals(decode(encode(pocket6)), null, "a pocket of 6");
  const rail5: Recording = { ...head, events: [{ t: 1, kind: 2, a: 0, b: 5, force: 1 }], tracks: [] };
  assertEquals(decode(encode(rail5)), null, "a rail of 5");
  const many: Recording = {
    format: 1, engine: 1, durationMs: 1000, tracks: [],
    events: Array.from({ length: 601 }, () => ({ t: 1, kind: 2 as const, a: 0, b: 1, force: 1 })),
  };
  assertEquals(decode(encode(many)), null, "601 events");
  const frames: Recording = {
    format: 1, engine: 1, durationMs: 30000, events: [],
    tracks: [
      { ball: 0, frames: Array.from({ length: 1300 }, (_, t) => ({ t, x: t, y: 0 })) },
      { ball: 1, frames: Array.from({ length: 1101 }, (_, t) => ({ t, x: t, y: 0 })) },
    ],
  };
  assertEquals(decode(encode(frames)), null, "2,401 keyframes");
  const twice: Recording = { ...head, tracks: [head.tracks[0], head.tracks[0]] };
  assertEquals(decode(encode(twice)), null, "two tracks for one ball");
});
