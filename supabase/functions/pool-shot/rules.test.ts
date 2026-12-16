// supabase/functions/pool-shot/rules.test.ts
// The referee's rules (Spec §6), from hand-built event lists, so they do not
// move when the physics is tuned.
import { assert, assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { type Ball, type Before, type Ev, judge, onEight, type Phase, spotEight } from "./rules.ts";

const LIMIT = 200;

function ev(t: number, kind: 1 | 2 | 3, a: number, b: number): Ev {
  return { t, kind, a, b };
}

/** Balls [ids] at distinct places well apart; the cue ball at the head. */
function table(ids: number[]): Ball[] {
  return ids.map((id) => id === 0 ? { id, x: 0, y: -12000 } : { id, x: -8000 + (id % 8) * 2000, y: id < 8 ? 4000 : 8000 });
}

const ALL = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15];

function before(phase: Phase, ids: number[], shooterGroup: "solids" | "stripes" | null = null, shotNo = 5): Before {
  return { phase, balls: table(ids), shooterGroup, shotNo };
}

/** The table after: every ball before, less the pocketed ones. */
function after(b: Before, events: Ev[]): Ball[] {
  const gone = new Set(events.filter((e) => e.kind === 3).map((e) => e.a));
  return b.balls.filter((ball) => !gone.has(ball.id));
}

function run(b: Before, events: Ev[], call: number | null = null, limit = LIMIT) {
  return judge(b, events, after(b, events), call, limit);
}

function ids(balls: Ball[]): number[] {
  return balls.map((b) => b.id).sort((x, y) => x - y);
}

// ── The break ────────────────────────────────────────────────────────────

Deno.test("a break that pockets a ball goes again on an open table", () => {
  const b = before("break", ALL, null, 0);
  const j = run(b, [ev(10, 1, 0, 1), ev(200, 3, 3, 0)]);
  assertEquals(j.verdict.fouls, []);
  assertEquals(j.verdict.turn, "same");
  assertEquals(j.phase, "open");
  assertEquals(j.ballInHand, false);
  assertEquals(j.verdict.result, null);
});

Deno.test("a break where four balls reach a cushion passes the turn with no foul", () => {
  const b = before("break", ALL, null, 0);
  const j = run(b, [ev(10, 1, 0, 1), ev(300, 2, 2, 0), ev(310, 2, 5, 1), ev(320, 2, 9, 2), ev(330, 2, 12, 3)]);
  assertEquals(j.verdict.fouls, []);
  assertEquals(j.verdict.turn, "other");
  assertEquals(j.phase, "open");
  assertEquals(j.ballInHand, false);
});

Deno.test("a soft break is a foul with ball in hand", () => {
  const b = before("break", ALL, null, 0);
  // Three balls reach a cushion, one of them twice; the cue ball's cushion does not count.
  const j = run(b, [ev(10, 1, 0, 1), ev(300, 2, 2, 0), ev(310, 2, 2, 1), ev(320, 2, 9, 2), ev(330, 2, 12, 3), ev(340, 2, 0, 0)]);
  assertEquals(j.verdict.fouls, ["soft_break"]);
  assertEquals(j.verdict.turn, "other");
  assertEquals(j.ballInHand, true);
  assertEquals(j.phase, "open");
});

Deno.test("a scratch on the break is a foul and the table is open", () => {
  const b = before("break", ALL, null, 0);
  const j = run(b, [ev(10, 1, 0, 1), ev(200, 3, 4, 1), ev(400, 3, 0, 2)]);
  assertEquals(j.verdict.fouls, ["scratch"]);
  assertEquals(j.phase, "open");
  assertEquals(j.ballInHand, true);
  assertEquals(j.verdict.turn, "other");
  assert(!ids(j.balls).includes(0));
  assert(!ids(j.balls).includes(4));
});

Deno.test("the 8 on the break is put back and the game goes on", () => {
  const b = before("break", ALL, null, 0);
  const j = run(b, [ev(10, 1, 0, 1), ev(200, 3, 8, 4)]);
  assertEquals(j.verdict.eight_spotted, true);
  assertEquals(j.verdict.result, null);
  assertEquals(j.verdict.reason, null);
  assertEquals(j.verdict.fouls, []);
  assert(ids(j.balls).includes(8));
  assertEquals(j.phase, "open");
});

Deno.test("the 8 and the cue ball on the break: put back, foul, ball in hand", () => {
  const b = before("break", ALL, null, 0);
  const j = run(b, [ev(10, 1, 0, 1), ev(200, 3, 8, 4), ev(300, 3, 0, 1)]);
  assertEquals(j.verdict.eight_spotted, true);
  assertEquals(j.verdict.result, null);
  assertEquals(j.verdict.fouls, ["scratch"]);
  assertEquals(j.ballInHand, true);
  assertEquals(j.verdict.turn, "other");
  assert(ids(j.balls).includes(8));
  assert(!ids(j.balls).includes(0));
});

Deno.test("a ball pocketed on the break assigns nothing", () => {
  const b = before("break", ALL, null, 0);
  const j = run(b, [ev(10, 1, 0, 1), ev(200, 3, 3, 0), ev(210, 3, 11, 5)]);
  assertEquals(j.verdict.assigned, null);
  assertEquals(j.phase, "open");
  assertEquals(j.verdict.pocketed, [[3, 0], [11, 5]]);
});

// ── The open table ───────────────────────────────────────────────────────

Deno.test("the first ball to fall gives its group, and the shooter goes again", () => {
  const b = before("open", ALL);
  const j = run(b, [ev(10, 1, 0, 12), ev(100, 3, 12, 2)]);
  assertEquals(j.verdict.fouls, []);
  assertEquals(j.verdict.assigned, "stripes");
  assertEquals(j.phase, "groups");
  assertEquals(j.verdict.turn, "same");
  assertEquals(j.verdict.first_contact, 12);
});

Deno.test("a solid then a stripe in one shot gives solids", () => {
  const b = before("open", ALL);
  const j = run(b, [ev(10, 1, 0, 12), ev(20, 1, 3, 12), ev(100, 3, 3, 2), ev(150, 3, 12, 1)]);
  assertEquals(j.verdict.assigned, "solids");
  assertEquals(j.phase, "groups");
  assertEquals(j.verdict.turn, "same");
});

Deno.test("touching the 8 first on an open table is a foul", () => {
  const b = before("open", ALL);
  const j = run(b, [ev(10, 1, 0, 8), ev(100, 2, 8, 1)]);
  assertEquals(j.verdict.fouls, ["wrong_ball_first"]);
  assertEquals(j.ballInHand, true);
  assertEquals(j.verdict.turn, "other");
  assertEquals(j.phase, "open");
});

Deno.test("a ball pocketed on a foul assigns nothing", () => {
  const b = before("open", ALL);
  const j = run(b, [ev(10, 1, 0, 3), ev(100, 3, 3, 0), ev(200, 3, 0, 1)]);
  assertEquals(j.verdict.fouls, ["scratch"]);
  assertEquals(j.verdict.assigned, null);
  assertEquals(j.phase, "open");
  assertEquals(j.verdict.turn, "other");
});

Deno.test("a legal shot that pockets nothing passes the turn, no foul", () => {
  const b = before("open", ALL);
  const j = run(b, [ev(10, 1, 0, 3), ev(100, 2, 3, 1)]);
  assertEquals(j.verdict.fouls, []);
  assertEquals(j.verdict.turn, "other");
  assertEquals(j.ballInHand, false);
  assertEquals(j.phase, "open");
  assertEquals(j.verdict.assigned, null);
});

// ── Groups ───────────────────────────────────────────────────────────────

Deno.test("my own ball first, then a cushion: legal, turn passes", () => {
  const b = before("groups", ALL, "solids");
  const j = run(b, [ev(10, 1, 0, 2), ev(100, 2, 2, 3)]);
  assertEquals(j.verdict.fouls, []);
  assertEquals(j.verdict.turn, "other");
  assertEquals(j.ballInHand, false);
});

Deno.test("my own ball pocketed: I go again", () => {
  const b = before("groups", ALL, "solids");
  const j = run(b, [ev(10, 1, 0, 2), ev(100, 3, 2, 4)]);
  assertEquals(j.verdict.fouls, []);
  assertEquals(j.verdict.turn, "same");
  assertEquals(j.verdict.assigned, null);
  assert(!ids(j.balls).includes(2));
});

Deno.test("only my partner's ball pocketed: legal, it stays down, turn passes", () => {
  const b = before("groups", ALL, "solids");
  const j = run(b, [ev(10, 1, 0, 2), ev(20, 1, 2, 10), ev(100, 3, 10, 4)]);
  assertEquals(j.verdict.fouls, []);
  assertEquals(j.verdict.turn, "other");
  assert(!ids(j.balls).includes(10));
});

Deno.test("my partner's ball first is wrong_ball_first", () => {
  const b = before("groups", ALL, "solids");
  const j = run(b, [ev(10, 1, 0, 10), ev(100, 2, 10, 1)]);
  assertEquals(j.verdict.fouls, ["wrong_ball_first"]);
  assertEquals(j.ballInHand, true);
});

Deno.test("first contacts in the same ms: any legal one makes the hit legal", () => {
  // The cue ball driven into the seam of a touching 3 and 10: the engine
  // writes (0,3) then (0,10) at one ms. The shooter gets the benefit.
  const stripes = before("groups", ALL, "stripes");
  const j = run(stripes, [ev(10, 1, 0, 3), ev(10, 1, 0, 10), ev(100, 2, 10, 1)]);
  assertEquals(j.verdict.fouls, []);
  assertEquals(j.verdict.first_contact, 10);
  // Neither legal: still a foul, named by the first event's ball.
  const solids = before("groups", ALL, "solids");
  const k = run(solids, [ev(10, 1, 0, 9), ev(10, 1, 0, 10), ev(100, 2, 10, 1)]);
  assertEquals(k.verdict.fouls, ["wrong_ball_first"]);
  assertEquals(k.verdict.first_contact, 9);
  // A ball touched a ms later is not a first contact.
  const l = run(stripes, [ev(10, 1, 0, 3), ev(11, 1, 0, 10), ev(100, 2, 10, 1)]);
  assertEquals(l.verdict.fouls, ["wrong_ball_first"]);
});

Deno.test("no ball touched is no_contact", () => {
  const b = before("groups", ALL, "solids");
  const j = run(b, [ev(100, 2, 0, 1)]);
  assertEquals(j.verdict.fouls, ["no_contact"]);
  assertEquals(j.verdict.first_contact, null);
  assertEquals(j.ballInHand, true);
});

Deno.test("no cushion and no pocket after contact is no_rail", () => {
  const b = before("groups", ALL, "solids");
  const j = run(b, [ev(10, 1, 0, 2), ev(30, 1, 2, 5)]);
  assertEquals(j.verdict.fouls, ["no_rail"]);
});

Deno.test("a cushion before contact does not count", () => {
  const b = before("groups", ALL, "solids");
  const j = run(b, [ev(10, 2, 0, 1), ev(50, 1, 0, 2)]);
  assertEquals(j.verdict.fouls, ["no_rail"]);
});

Deno.test("a jaw counts as a cushion", () => {
  const b = before("groups", ALL, "solids");
  const j = run(b, [ev(10, 1, 0, 2), ev(80, 2, 2, 4)]);
  assertEquals(j.verdict.fouls, []);
});

Deno.test("a scratch lists scratch and removes the cue ball", () => {
  const b = before("groups", ALL, "solids");
  const j = run(b, [ev(10, 1, 0, 2), ev(80, 2, 2, 1), ev(300, 3, 0, 5)]);
  assertEquals(j.verdict.fouls, ["scratch"]);
  assert(!ids(j.balls).includes(0));
  assertEquals(j.ballInHand, true);
  assertEquals(j.verdict.pocketed, [[0, 5]]);
});

Deno.test("two fouls are both listed", () => {
  const b = before("groups", ALL, "solids");
  const j = run(b, [ev(10, 1, 0, 10), ev(80, 2, 10, 1), ev(300, 3, 0, 5)]);
  assertEquals(j.verdict.fouls, ["wrong_ball_first", "scratch"]);
});

// ── The 8 ────────────────────────────────────────────────────────────────

const ON_EIGHT = [0, 8, 9, 10, 11]; // solids all down

Deno.test("called pocket, legal: win, eight_ball", () => {
  const b = before("groups", ON_EIGHT, "solids");
  assert(onEight(b));
  const j = run(b, [ev(10, 1, 0, 8), ev(200, 3, 8, 4)], 4);
  assertEquals(j.verdict.fouls, []);
  assertEquals(j.verdict.result, "win");
  assertEquals(j.verdict.reason, "eight_ball");
});

Deno.test("wrong pocket: loss, eight_wrong_pocket", () => {
  const b = before("groups", ON_EIGHT, "solids");
  const j = run(b, [ev(10, 1, 0, 8), ev(200, 3, 8, 4)], 5);
  assertEquals(j.verdict.result, "loss");
  assertEquals(j.verdict.reason, "eight_wrong_pocket");
});

Deno.test("with a scratch: loss, eight_foul", () => {
  const b = before("groups", ON_EIGHT, "solids");
  const j = run(b, [ev(10, 1, 0, 8), ev(200, 3, 8, 4), ev(400, 3, 0, 1)], 4);
  assertEquals(j.verdict.fouls, ["scratch"]);
  assertEquals(j.verdict.result, "loss");
  assertEquals(j.verdict.reason, "eight_foul");
});

Deno.test("with my last ball on the same shot: loss, eight_early", () => {
  const b = before("groups", [0, 7, 8, 9, 10], "solids");
  assert(!onEight(b));
  const j = run(b, [ev(10, 1, 0, 7), ev(20, 1, 7, 8), ev(100, 3, 7, 2), ev(200, 3, 8, 4)], 4);
  assertEquals(j.verdict.fouls, []);
  assertEquals(j.verdict.result, "loss");
  assertEquals(j.verdict.reason, "eight_early");
});

Deno.test("while I still have balls: loss, eight_early", () => {
  const b = before("groups", [0, 3, 5, 8, 9, 10], "solids");
  const j = run(b, [ev(10, 1, 0, 3), ev(20, 1, 3, 8), ev(200, 3, 8, 4)]);
  assertEquals(j.verdict.result, "loss");
  assertEquals(j.verdict.reason, "eight_early");
});

Deno.test("on an open table after the break: loss, eight_early", () => {
  const b = before("open", ALL, null, 1);
  assert(!onEight(b));
  const j = run(b, [ev(10, 1, 0, 3), ev(20, 1, 3, 8), ev(200, 3, 8, 4)]);
  assertEquals(j.verdict.fouls, []);
  assertEquals(j.verdict.result, "loss");
  assertEquals(j.verdict.reason, "eight_early");
});

Deno.test("a scratch while on the 8, the 8 still up: only a foul", () => {
  const b = before("groups", ON_EIGHT, "solids");
  const j = run(b, [ev(10, 1, 0, 8), ev(80, 2, 8, 1), ev(300, 3, 0, 2)], 4);
  assertEquals(j.verdict.fouls, ["scratch"]);
  assertEquals(j.verdict.result, null);
  assertEquals(j.verdict.reason, null);
  assertEquals(j.ballInHand, true);
  assertEquals(j.verdict.turn, "other");
});

Deno.test("on the 8, another ball first is wrong_ball_first", () => {
  const b = before("groups", ON_EIGHT, "solids");
  const j = run(b, [ev(10, 1, 0, 9), ev(80, 2, 9, 1)], 4);
  assertEquals(j.verdict.fouls, ["wrong_ball_first"]);
  assertEquals(j.verdict.result, null);
});

Deno.test("pocketing my partner's last ball puts them on the 8", () => {
  const b = before("groups", [0, 2, 8, 9], "solids");
  const j = run(b, [ev(10, 1, 0, 2), ev(20, 1, 2, 9), ev(100, 3, 9, 3)]);
  assertEquals(j.verdict.fouls, []);
  assertEquals(j.verdict.result, null);
  assertEquals(j.verdict.turn, "other");
  assert(onEight({ phase: j.phase, balls: j.balls, shooterGroup: "stripes", shotNo: 6 }));
  assert(!onEight({ phase: j.phase, balls: j.balls, shooterGroup: "solids", shotNo: 6 }));
});

// ── The end by the limit, and the spot ───────────────────────────────────

Deno.test("the shot limit ends the game as a draw", () => {
  const last = before("groups", ALL, "solids", LIMIT - 1);
  const j = run(last, [ev(10, 1, 0, 2), ev(100, 2, 2, 3)]);
  assertEquals(j.verdict.result, "draw");
  assertEquals(j.verdict.reason, "shot_limit");
  const earlier = run(before("groups", ALL, "solids", LIMIT - 2), [ev(10, 1, 0, 2), ev(100, 2, 2, 3)]);
  assertEquals(earlier.verdict.result, null);
  const win = run(
    { phase: "groups", balls: table(ON_EIGHT), shooterGroup: "solids", shotNo: LIMIT - 1 },
    [ev(10, 1, 0, 8), ev(200, 3, 8, 4)],
    4,
  );
  assertEquals(win.verdict.result, "win");
  assertEquals(win.verdict.reason, "eight_ball");
});

Deno.test("the 8 is put back beside a ball on the spot", () => {
  const balls: Ball[] = [{ id: 0, x: 0, y: -12000 }, { id: 1, x: 0, y: 9906 }, { id: 2, x: 0, y: 11049 }];
  const eight = spotEight(balls);
  assertEquals(eight.id, 8);
  assertEquals(eight.x, 0);
  assert(eight.y > 9906, `towards the foot rail: ${eight.y}`);
  for (const b of balls) {
    const d2 = (b.x - eight.x) ** 2 + (b.y - eight.y) ** 2;
    assert(d2 >= 1143 * 1143, `clear of ball ${b.id}: ${Math.sqrt(d2)}`);
  }
  assert(Number.isInteger(eight.y));
  // A free spot is the spot itself.
  assertEquals(spotEight([{ id: 0, x: 0, y: -12000 }]), { id: 8, x: 0, y: 9906 });
});
