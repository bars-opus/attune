# Handoff for 2026-12-11 (after the owner's 7am limit reset)

Two tracks start when the owner says go. They run in parallel: translation in
its own worktree, and the Fable patterns on main (tool files only).

## Track 1: Fable day patterns (main, `tool/chat_pattern/seasons_v2/`)

Done in v2: christmas, easter, new_year, valentines, ramadan. Still to draw:
**eid, anniversary, milestone**, two at a time on Fable. These are the only
files Fable touches. `seasons_v2.dart` already lists all three, with seeds
37, 11 and 13; their files are still placeholders.

- Brief for each agent (the general rules, the generator, how to check):
  `docs/superpowers/handoffs/2026-12-11-fable-season-brief.md`. Add the
  day-specific part below. Clip-id prefixes already used are x, y, ea, v, k
  and ramadan's; each new season picks a new one.
- **Eid** (one tile for both Eid al-Fitr and Eid al-Adha):
  - It must read as celebration and look clearly different from Ramadan, which
    already uses lanterns and crescents.
  - Draw: festive bunting, trays of sweets and dates, gift boxes, a teapot with
    small glasses, balloons, henna-pattern hands, a family meal table,
    fireworks.
  - Never: script or letters of any language, human faces drawn in detail, or
    sheep (the tile is shared with Eid al-Fitr).
  - Faith-season art still needs cultural review before production (the
    `reviewed` flag stays false).
- **Anniversary**: interlocked rings, two glasses clinking, a calendar page
  with a heart (no digits), a love lock, a rose bouquet, a cake with hearts, a
  photo frame, two mugs, a sealed envelope, an hourglass of hearts.
- **Milestone** (birthdays use this tile too):
  - Draw: a trophy, a medal, balloons, a party popper, a flag on a summit,
    stars, a rosette ribbon, a gift, a party hat, a rocket, stairs.
  - Never: numbers.
- Before drawing, raise the owner's open notes on earlier patterns:
  - Easter: the lamb and dove have no faces.
  - New Year: the heart filler is plain.
  - Ramadan: the crescent-and-star shape, and how many crescents there are.
  - Valentine's: the love letter's lines, and the faceless polaroid
    silhouettes.

## Track 2: Translation (`.worktrees/translation`, branch `feat/translation`)

Plan: `docs/superpowers/plans/2026-12-11-app-translation.md`. The owner
approved the decisions on 2026-12-10 (informal "you", pt-BR, Attune/Plus/
Couples/Pulse stay English). Wave 0 runs in the day; Wave 1 onward runs at
night, following the plan's "Schedule" section.

The worktree was cut from main at 4d8888e9, before 2026-12-10's uncommitted
work. Before Wave 0:
1. With the owner's OK, commit and push main's 2026-12-10 work: template
   guides, the trip dates fix, and the chat/day-look work.
2. Run `git -C .worktrees/translation merge main`.

## Owner deploys

The trip dates migrations (20270110100400/100410) were pushed by the owner on
2026-12-10. Still pending: the RevenueCat secrets, the sandbox test, and
turning on `subscriptions_enabled`.
