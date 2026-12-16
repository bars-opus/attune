// supabase/functions/pool-shot/sanity.test.ts
// The server's sanity checks (Spec §6), against the engine's own recordings
// (fixtures/shots.json) and each check's corruption of one, made in memory.
import { assert, assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { decode, type Recording } from "./recording.ts";
import { type Input, parseInput, placeProblem, sane } from "./sanity.ts";
import { TABLE } from "./table.ts";
import type { Ball } from "./rules.ts";

interface FixtureShot {
  name: string;
  balls: [number, number, number][];
  input: Input;
  rec: string;
  after: [number, number, number][];
}
const FIXTURE = JSON.parse(
  await Deno.readTextFile(new URL("./fixtures/shots.json", import.meta.url)),
) as {
  table: {
    halfWidth: number; halfLength: number; headString: number; ballRadius: number;
    pockets: { id: number; capture: [number, number]; captureRadius: number }[];
  };
  shots: FixtureShot[];
};

function shot(name: string) {
  const s = FIXTURE.shots.find((x) => x.name === name)!;
  const before: Ball[] = s.balls.map(([id, x, y]) => ({ id, x, y }));
  if (s.input.place) before.push({ id: 0, x: s.input.place[0], y: s.input.place[1] });
  before.sort((p, q) => p.id - q.id);
  return { before, input: structuredClone(s.input), rec: decode(s.rec)! };
}

Deno.test("the geometry is the engine's", () => {
  const t = FIXTURE.table;
  assertEquals(
    {
      halfWidth: TABLE.halfWidth, halfLength: TABLE.halfLength, headString: TABLE.headString,
      ballDiameter: TABLE.ballDiameter,
      pockets: TABLE.pockets.map((p) => ({ id: p.id, capture: p.capture, captureRadius: p.captureRadius })),
    },
    {
      halfWidth: t.halfWidth, halfLength: t.halfLength, headString: t.headString,
      ballDiameter: 2 * t.ballRadius,
      pockets: t.pockets.map((p) => ({ id: p.id, capture: p.capture, captureRadius: p.captureRadius })),
    },
  );
});

Deno.test("every fixture shot is sane", () => {
  for (const s of FIXTURE.shots) {
    const { before, input, rec } = shot(s.name);
    assertEquals(parseInput(s.input), s.input, s.name);
    assertEquals(sane(before, input, rec), null, s.name);
  }
});

// Seeded chained games played by the real engine (fixtures/play.json, written
// by test/features/games/pool/engine/pool_play_fixture_test.dart), half of
// them with the cue ball placed 1–3 cm behind a ball: honest shots, none refused.
const PLAY = JSON.parse(
  await Deno.readTextFile(new URL("./fixtures/play.json", import.meta.url)),
) as { shots: (FixtureShot & { brk: boolean })[] };

Deno.test("every seeded engine shot is sane, close ones included", () => {
  assert(PLAY.shots.length >= 40);
  assert(PLAY.shots.filter((s) => s.name.endsWith("close")).length >= 20);
  const refused: string[] = [];
  for (const s of PLAY.shots) {
    const input = parseInput(s.input);
    assert(input, s.name);
    const before: Ball[] = s.balls.map(([id, x, y]) => ({ id, x, y }));
    if (input.place) {
      assertEquals(placeProblem(input.place, before, s.brk), null, s.name);
      before.push({ id: 0, x: input.place[0], y: input.place[1] });
    }
    before.sort((p, q) => p.id - q.id);
    const rec = decode(s.rec);
    assert(rec, s.name);
    const why = sane(before, input, rec);
    if (why) refused.push(`${s.name}: ${why}`);
  }
  assertEquals(refused, []);
});

function insane(name: string, f: (s: { before: Ball[]; input: Input; rec: Recording }) => void): string | null {
  const s = shot(name);
  f(s);
  return sane(s.before, s.input, s.rec);
}

// straight_in_soft: the cue ball (0) hits the 3 at 490 ms, which falls in pocket 5 at 1727 ms.
const SOFT = "straight_in_soft";

Deno.test("a ball that is not on the table", () => {
  assertEquals(insane(SOFT, ({ rec }) => { rec.events[0].b = 7; }), "unknown_ball");
  assertEquals(insane(SOFT, ({ before }) => { before.splice(before.findIndex((b) => b.id === 3), 1); }), "unknown_ball");
});

Deno.test("a ball pocketed twice", () => {
  assertEquals(insane(SOFT, ({ rec }) => { rec.events.push({ t: 1727, kind: 3, a: 3, b: 5, force: 1 }); }), "pocketed_twice");
});

Deno.test("two tracks for one ball", () => {
  assertEquals(insane(SOFT, ({ rec }) => { rec.tracks.push(rec.tracks[1]); }), "two_tracks");
});

Deno.test("a first keyframe 3 u off", () => {
  assertEquals(insane(SOFT, ({ rec }) => { rec.tracks[1].frames[0].x += 3; }), "start");
  // 2 u is rounding, and allowed.
  assertEquals(insane(SOFT, ({ rec }) => { rec.tracks[1].frames[0].x += 2; }), null);
});

Deno.test("a cue track that does not start at place", () => {
  assertEquals(insane(SOFT, ({ input }) => { input.place = [-2812, 7084]; }), "place");
});

Deno.test("a 12 m/s hop", () => {
  // The cue ball's second keyframe (29 ms) moved to 0.348 m from the first.
  assertEquals(insane(SOFT, ({ rec }) => { rec.tracks[0].frames[1] = { t: 29, x: 2099, y: 12005 }; }), "speed");
});

Deno.test("a pocketed ball that ends in the middle of the table", () => {
  assertEquals(insane(SOFT, ({ rec }) => { rec.events[1].b = 2; }), "pocket_end");
});

Deno.test("an event after its ball was pocketed", () => {
  assertEquals(insane(SOFT, ({ rec }) => { rec.events.push({ t: 1800, kind: 2, a: 3, b: 1, force: 1 }); }), "after_pocket");
});

Deno.test("the cue ball leaving 10° off the aim", () => {
  // aim (1000, 1000) turned by 10°.
  assertEquals(insane(SOFT, ({ input }) => { input.aim = [811, 1158]; }), "aim");
  // 3° is squirt's side of the line, and allowed.
  assertEquals(insane(SOFT, ({ input }) => { input.aim = [948, 1050]; }), null);
});

// rail_square: the cue ball alone, ending at (-3264, 10000) at 4074 ms.
const RAIL = "rail_square";

Deno.test("a ball ending 1,100 u from another", () => {
  assertEquals(insane(RAIL, ({ before }) => { before.push({ id: 9, x: -2164, y: 10000 }); }), "overlap");
  assertEquals(insane(RAIL, ({ before }) => { before.push({ id: 9, x: -2120, y: 10000 }); }), null);
});

Deno.test("a ball ending outside the cushions", () => {
  assertEquals(insane(RAIL, ({ rec }) => {
    rec.durationMs = 5000;
    rec.tracks[0].frames.push({ t: 5000, x: -9500, y: 10000 });
  }), "off_table");
});

Deno.test("a ball ending inside a capture circle", () => {
  assertEquals(insane(RAIL, ({ rec }) => {
    rec.durationMs = 6500;
    rec.tracks[0].frames.push({ t: 6500, x: -9800, y: 19700 });
  }), "in_pocket");
});

Deno.test("an event time past the duration", () => {
  assertEquals(insane(SOFT, ({ rec }) => { rec.durationMs = 1700; }), "time");
  assertEquals(insane(SOFT, ({ rec }) => { rec.events[1].t = 400; }), "time");
});

Deno.test("an unknown format or engine, or too much", () => {
  assertEquals(insane(SOFT, ({ rec }) => { rec.engine = 2; }), "format");
  assertEquals(insane(SOFT, ({ rec }) => { rec.durationMs = 30001; }), "size");
});

Deno.test("a shot with no cue ball track", () => {
  assertEquals(insane(SOFT, ({ rec }) => { rec.tracks.shift(); rec.events.shift(); }), "no_cue");
});

// ── The input ─────────────────────────────────────────────────────────────

const GOOD: Input = { place: null, aim: [0, 1000], power: 500, spin: [0, 0], call: null };

Deno.test("parseInput takes the spec's ranges", () => {
  assertEquals(parseInput(GOOD), GOOD);
  assertEquals(parseInput({ ...GOOD, place: [0, -12000], call: 5, spin: [300, -400], power: 1000 }),
    { place: [0, -12000], aim: [0, 1000], power: 1000, spin: [300, -400], call: 5 });
  assertEquals(parseInput({ ...GOOD, aim: [-1000000, 1000000], power: 1 })?.power, 1);
});

Deno.test("parseInput refuses", () => {
  for (const bad of [
    { ...GOOD, power: 0 },
    { ...GOOD, power: 1001 },
    { ...GOOD, aim: [0, 0] },
    { ...GOOD, aim: [0, 1000001] },
    { ...GOOD, power: 500.5 },
    { ...GOOD, aim: [0.5, 1] },
    { ...GOOD, spin: [400, 400] },
    { ...GOOD, call: 6 },
    { ...GOOD, call: -1 },
    { ...GOOD, place: [0] },
    { ...GOOD, place: [0, 1.5] },
    { ...GOOD, power: "500" },
    { ...GOOD, extra: 1 },
    { aim: [0, 1000], power: 500, spin: [0, 0], call: null },
    null, [], "x", 5,
  ]) {
    assertEquals(parseInput(bad), null, JSON.stringify(bad));
  }
});

Deno.test("placeProblem", () => {
  const balls: Ball[] = [{ id: 1, x: 0, y: 9906 }];
  assertEquals(placeProblem([0, -12000], balls, true), null);
  assertEquals(placeProblem([0, 0], balls, false), null);
  assertEquals(placeProblem([0, 0], balls, true), "head");
  assertEquals(placeProblem([0, -9906], balls, true), null);
  assertEquals(placeProblem([0, -9905], balls, true), "head");
  assertEquals(placeProblem([500, 9906], balls, false), "ball");
  assertEquals(placeProblem([1143, 9906], balls, false), null);
  assertEquals(placeProblem([9330, 19200], balls, false), "pocket");
  assertEquals(placeProblem([9400, 0], balls, false), "off");
  assertEquals(placeProblem([0, 19300], balls, false), "off");
  assert(TABLE.ballDiameter === 1143);
});
