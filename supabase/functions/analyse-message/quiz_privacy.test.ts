// Owner 2026-12-16: quiz results never reach shared analysis unless the
// person shared them. analyse-message writes tone/sentiment/NVC/bid onto
// the message row, and analyse-session builds the couple's shared analysis
// from those columns, so this function must read no quiz result at all.
import { assert } from "https://deno.land/std@0.224.0/assert/mod.ts";

const source = await Deno.readTextFile(new URL("./index.ts", import.meta.url));

Deno.test("analyse-message never reads psych_profiles", () => {
  assert(!source.includes("psych_profiles"));
});

Deno.test("the message prompt carries no quiz result", () => {
  assert(!/attachment/i.test(source));
  assert(!source.includes("communication_style"));
  assert(!source.includes("conflict_style"));
});
