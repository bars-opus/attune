// Owner 2026-12-16: the attachment quiz is self-facing (no share, no
// consent to hand it to the shared analysis). The session analysis never
// reads psych_profiles and its prompt carries no attachment style.
import { assert } from "https://deno.land/std@0.224.0/assert/mod.ts";

const source = await Deno.readTextFile(new URL("./index.ts", import.meta.url));

Deno.test("analyse-session never reads psych_profiles", () => {
  assert(!source.includes("psych_profiles"));
  assert(!source.includes("attachment_style"));
});

Deno.test("the session prompt carries no attachment style", () => {
  assert(!/attachment/i.test(source));
});
