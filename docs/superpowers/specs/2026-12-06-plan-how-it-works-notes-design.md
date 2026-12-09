# "How this plan works" notes — design

Owner request 2026-12-06. Small change; approach B chosen by the owner.

## Intent

Couples who make a plan from a template don't find its best features on
their own (e.g. Groceries' "I'm at the shop"). After the last block of
the plan, show short notes that explain the key features and actions of
what's in the plan, so they learn it in place.

## Goals

- Notes are written once per feature (block kind) and a plan shows the
  notes for the features it actually has.
- Every template is covered, starters and gallery alike, and any future
  template automatically.
- Static: always shown, never saved anywhere: no server, no device storage,
  no dismiss.

## Non-goals / anti-goals

- No per-template copy (approach A, rejected: 15 sets of repeated copy).
- No dismiss / seen state, no server or migration.
- Never a wall of text: if the notes crowd the plan, they've failed.
- Never claim something the feature doesn't do. Every sentence is checked
  against the code.

## Approaches

- **A. Notes per template**: tailored copy per template; repeated budget,
  countdown and expenses notes across 8+ templates; new templates show
  nothing until written. Rejected.
- **B. Notes per feature (chosen)**: one note per feature, shown when that
  block is in the plan; covers all templates, including future ones.

## Design

- **Where:** in the plan workspace, after the last block, as one section
  headed "How this plan works", followed by the notes.
- **What:** each note is the app's `SemanticContainerWidget` (title, one or
  two sentences, the feature's icon), as in the goal's "Follows your …
  checklist" note. Colours: the theme's info tint, as that note uses.
- **Which notes:**
  - Only in a category with a template (`PlanningCategory.templateKey != null`).
  - Template plans of the category itself (`is_template`) show none.
  - A plan in a couple's own category shows none.
  - Within the plan, one note per feature present (deduplicated), in the
    order of the blocks they explain.
  - At most four notes. When there are more, keep the four with the
    highest priority (the least discoverable actions first), still shown
    in block order.
- **Features with a note** (draft wording written during the build, owner
  reviews after):
  - shopping list (checklist in groceries mode: I'm at the shop, aisles,
    prices and the Estimated total);
  - checklist;
  - goal progress (money/count, steps and habit read differently);
  - budget (Counts; the Budget and Breakdown tabs);
  - expenses;
  - date poll;
  - countdown;
  - dual clock;
  - wishlist (what's private from whom);
  - pick list;
  - table;
  - place;
  - date;
  - link;
  - photo;
  - text (lowest priority, so text-only Notes/Everyday plans still get
    one).
- **Accessibility:** each note is one semantics container that reads
  "title. body". The section heading is a header. At large text, nothing
  is clipped.
- **Wording rules:**
  - plain and short;
  - follow the intent wording rule;
  - when it speaks of the couple, use the couple's chosen name, not "both
    of you";
  - no AI or data-training promises.

## Left to the builder

- Exact copy for each note, checked against each block view's behaviour.
- The priority order between features.
- Icon choice per note.
- Where in planning_entry_screen the section sits relative to the "add
  block" affordance.
