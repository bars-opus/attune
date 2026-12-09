# Seasonal chat patterns — design

Owner-approved direction, 2026-12-09.

## Intent

The chat wallpaper changes for moments that matter: the couple's own
anniversary and milestones first, then seasons each person chooses to
celebrate. It should feel noticed and warm, never presumptuous.

## Goals

- **Personal moments (P1):** on the anniversary of "Together since", and on
  day-count milestones, the chat shows a matching pattern for that day.
- **Seasons, opt-in (P2):** each person picks the seasons they celebrate in
  a "Seasonal patterns" setting. New Year and Valentine's are on by default;
  every other season is off until chosen.
- **Faith and cultural seasons (P3):** Christmas, Ramadan, Eid, Diwali,
  Lunar New Year, Easter and others. Each one is offered only after its
  drawings and wording pass the same cultural review as the About us copy.

## Non-goals

- Inferring religion or culture from location, name, language or anything
  else. Faith seasons are only ever chosen.
- Storing season choices on the server. They are sensitive (they reveal
  faith), so they live on the phone only, like Show pattern.
- Remote pattern delivery in v1. P1 and P2 tiles ship in the app (about
  4 × 250 KB). Delivery from Supabase storage is revisited when the P3
  catalogue grows.
- Birthdays. There is no reliable per-person birth date to celebrate yet.

## Anti-goals: a failure even if it works

- A celebratory pattern while the relationship is paused, ended or archived,
  or while the person is in a quiet state.
- A faith pattern nobody asked for.
- A pattern that makes messages harder to read than the default.

## Rules

- **Precedence:** Show pattern off → no pattern at all (unchanged). Blocked
  (a lifecycle status exists, or quiet, or either is still loading or
  failed) → the default pattern. Otherwise, in this order:
  1. anniversary;
  2. milestone;
  3. a chosen faith or cultural season;
  4. a chosen shared season (New Year, Valentine's);
  5. the default.
- **Anniversary:** today is the month and day of a day-precision
  "Together since", in year 1 or later. A 29 February date counts on
  28 February in other years, as `nextAnniversary` already does.
- **Milestones:** day 100, day 500, then every 1,000 days (1,000, 2,000,
  3,000 and so on), using `daysTogetherCount`. Only day-precision dates
  qualify.
- **Windows:** all in the phone's local dates, inclusive.
  - Anniversary and milestone: that day only.
  - New Year: 31 December to 2 January.
  - Valentine's: 14 February.
  - Christmas: 20 to 26 December.
  - Lunar seasons: from a dated table filled in at cultural review (never
    guessed).
- **Greeting:** the first time the chat opens inside a window, one small
  chip shows the window's greeting under the header. The chip reuses
  `ChatDateChip`.
  - The anniversary greeting opens the Together screen; the others are
    informational.
  - It shows once per window per phone.
- **Who sees what:** personal moments come from the couple's shared data,
  so both partners see them. Seasons are each person's own choice.
- **Settings:** a "Seasonal patterns" row in chat settings, under Show
  pattern, opens a sheet with:
  - an "Anniversary and milestones" switch (default on);
  - one switch per offered season.
- **Look:** the same tint, density and line weight as the default tile. The
  only things that change are which drawings appear and where they sit.

## Approaches considered

1. **Everything in the app** (chosen for P1 and P2): rules in Dart, tiles
   bundled. No server, no migration, works offline, testable as pure
   functions. Cost: a new season needs an app release.
2. **Server manifest plus storage tiles:** new seasons without a release,
   but it needs a bucket, an upload process, caching and an offline
   fallback before there is a catalogue to justify them. Deferred to P3.
3. **Server-side resolution:** the server decides the pattern. Rejected:
   season choices would have to leave the phone.

## Left to the builder

- The exact drawings in each set, following the existing motif style
  (tool/chat_pattern/motifs.dart) and the no-copy rule.
- Greeting wording beyond the four fixed below, which match the
  owner-approved tone:
  - Anniversary: "Happy anniversary 💛"
  - Milestone: "Day {n} together 💛"
  - New Year: "Happy New Year"
  - Valentine's: "Happy Valentine's"
