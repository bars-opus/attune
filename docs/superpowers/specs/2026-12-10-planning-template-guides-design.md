# Planning template guides + plain-language wording — design

Owner-approved 2026-12-10. The first piece of the wider wording + translation
upgrade (part B below; its own design follows).

## Why

"How this plan works" stacks one note per block kind at the bottom of a plan
(18 kinds; a full template such as Trips shows 6–8). It looks cluttered, and each
note is too short to really help. The owner wants one short note per plan, with
**Read more** opening a full guide to that template, FAQs included.

All new text follows the plain-language rules below. These guides are the first
text written under those rules, so they also test the rules before the
app-wide pass.

## A. Template guides

**What changes on screen.** Today a template plan shows "How this plan works"
plus one note for each block kind. Instead it shows one note: a single sentence
on what the template is for, and a **Read more** link.

**Read more** opens that template's guide. The guide covers:
- What it's for (1–2 sentences).
- How to use it well: 3–5 numbered steps, matching the blocks the template
  actually starts with.
- What each block in it does: the text of today's feature notes, rewritten in
  plain language and kept accurate.
- Tips: 1–3.
- FAQs: 3–6 real questions people would have. Answers must match what the app
  actually does, checked against the code.

**Templates (11):** Date nights, Diet, Events, Everyday, Goals, Groceries,
Home & bills, Notes, To-dos, Trips, Wishlist. The keys are the categories'
`seed_key`.

**A plan in your own category** (one with no template key, which gets no note
today) gets the same one-line note: "Add blocks with +. Read more about each
block." Its Read more opens the general "Building a plan" guide.

**Where the guides live.** Reuse the user manual; don't build a second guide
screen.
- *My call:* one new manual topic, "Planning templates", with one section per
  template plus its FAQs.
- Read more opens that topic scrolled to the plan's own template, using the
  existing `ManualWidget` and `FAQModel`.
- Feature flags: any part about a switched-off feature is hidden, the same way
  today's notes hide one (R2–R7, the workspace flag) and the way the manual
  hides flagged passages (`DocumentationRegistry.passageVisible`).

**Code touched:**
- `planning_feature_notes_section.dart`: becomes one note, with a link.
- `planning_feature_notes.dart`: the per-feature text moves into the guides.
- `planning_entry_screen.dart`: the footer condition gains the
  own-category case.
- A new docs module, registered in `manual_documentation_registry.dart`.
- Tests: one note per plan; Read more opens the right section; a hidden flag
  hides that block's part; the own-category plan gets its line.

**Not changing:** templates, blocks, server, migrations.

## Plain-language rules (used here, then app-wide)

Every line is checked against these:

1. **Fluid, at a glance** (owner 2026-12-10, replacing "about 12 words"):
   full, connected sentences that flow like someone explaining it, in
   everyday words. Name the thing, never a generic word: "When you create a
   goal plan, you are asked to pick a kind, which can be Reach an amount or
   Reach a number", not "When you start a plan: pick a kind: …".
2. **True to the app.** It says only what the feature really does, checked in
   the code. No promises the app doesn't keep.
3. **Fits the screen.** It makes sense where it appears, uses the same name for
   the same thing everywhere (see the intent-wording and couple-name rules in
   memory), and carries no repeated explanation.
4. **Kind and calm.** No blame and no pressure. Safety and crisis text keeps
   its exact meaning; simplify it only with care.
5. **Translatable.** No idioms, puns or wordplay. Whole sentences go into the
   translation file, not glued-together pieces. Names and numbers are
   placeholders.
6. **Short labels.** Buttons are 1–3 words, start with a verb, and say what
   happens ("Save", "Add a to-do").

## B. App-wide wording + translation (next, its own design)

- **Languages:** the 6 already set up (en, de, es, fr, it, pt). Owner,
  2026-12-10: no native or local languages.
- **What's there today:** `app_en.arb` has about 1,350 keys, and the other 5
  languages about 260 each. Roughly 2,700 strings are still hard-coded in the
  widgets.
- **Order, one feature area at a time:**
  1. Move the strings into the ARB file and apply the plain-language rules,
     together.
  2. Update the tests that look for exact text.
  3. Translate the area.
- **Where it runs:** its own worktree, merged back area by area, small and
  often. It skips any area being built on main that day.

## Model use (owner 2026-12-10: save time and tokens)

- **Sonnet:**
  - drafts the 11 guides and FAQs, from reading each template's code
  - later, moves strings into the ARB file and translates them
- **Haiku:** mechanical edits only, such as updating test strings to match
  approved wording.
- **Opus:**
  - checks every guide's accuracy against the code
  - checks any safety or crisis text
  - does the final review

## Phases for part A

1. **Write the guides.** Sonnet drafts each of the 11 guides and its FAQs from
   the code. Opus checks the facts and the readability rules.
2. **Build the one note and Read more.** The single note, the Read more link,
   the line for your own category, and the manual topic, with tests.
3. **Review and test.** A final Opus review, then the full test suite.
