# Games hub + entry page: artwork-led look

Owner, 2026-12-10: "the game hub should feel like a games hub". Reference: a
games-store mock (left phone: big artwork cards in a swipeable row; right
phone: a game page with hero artwork, a panel over it, a stats row, a white
Play Now pill and "Similar games"). The owner keeps Attune's per-game
gradients.

## Intent

Today the hub is flat colour blocks with a small icon and a name, and the
entry (landing) page is a gradient with a small tile sample. Nothing shows
what a game is like, and nothing invites a tap. The upgrade makes the
artwork the star of both screens, so Games reads as a place to play.

## Goals

- Hub: Continue cards (whose turn), a swipeable artwork carousel of the
  launch games, a small coming-soon row.
- Entry page: artwork across the top, a gradient panel over it with name,
  tagline, a stats row, the Play pill and the existing rows, then More games.
- An artwork slot per game that Fable fills on 2026-12-11 with a drawn
  scene, with no layout work. Until then a placeholder shows.

## Non-goals

- No change to game rules, game screens, the server, or anything outside
  `lib/features/games` (and its tests).
- No search bar, no category chips (5 games; they would be decoration).
- No "who won" stat: the question games have no winner.
- No new descriptions: the panel uses the existing tagline. New copy would
  have to go through the wording pass.
- No settings button on the entry page (settings live where they are now).

## Anti-goals

- Text cut off at large text sizes or on a 320-wide phone.
- A carousel that a screen-reader user cannot get through.
- Motion that ignores Reduce Motion.
- Any game becoming unreachable (every launch game must still be one tap
  from the hub, with a screen reader too).

## Approaches

1. **Build the layout now with an artwork slot; Fable draws the scenes
   tomorrow (chosen).** Owner: Fable is at 3% weekly limit today. Layout
   ships today with a placeholder; Fable's job shrinks to one painter per
   game.
2. Wait for Fable to do everything tomorrow: loses a day and spends Fable's
   fresh limit on layout work Opus can do.
3. Opus draws the scenes too: the owner chose Fable for drawn art (it is
   drawing the chat patterns in the same style).

## Design

### Artwork contract (the slot Fable fills)

- New optional `GameDefinition.artworkBuilder`:
  `typedef GameArtworkBuilder = Widget Function(BuildContext context, GameTheme theme, {required bool animate});`
  It paints a scene that fills whatever box it is given (no fixed size),
  decorative only (wrapped in `ExcludeSemantics` by the caller). `animate`
  is false under Reduce Motion and in small thumbnails.
- One shared widget, `GameArtwork(definition:, animate:)`, used by every
  place that shows art. It draws the game's gradient (`primary` at the top
  to `deep`) and, on top, `artworkBuilder` if set, else the placeholder:
  the game's existing `heroBuilder` sample, centred and scaled to fit
  (`FittedBox`), or its icon drawn large for games with an empty hero
  (coming soon).
- Fable, tomorrow: one file per game,
  `lib/features/games/<game>/presentation/widgets/<game>_artwork.dart`, and
  one line in the game's definition. Nothing else changes.

### Hub (`games_hub_screen.dart`)

- Header unchanged: back button, "Games", "Play with <name>".
- **Continue** (was "In play"; only when games are in progress): each row
  becomes a card on `GameTheme.raised`: a 64 px rounded `GameArtwork`
  thumbnail, the name, and a status pill. "Your turn" pill is white with
  dark ink; anything else (waiting, invited) is a muted outline pill. Same
  tap, same semantics label shape as today.
- **Play together**: a horizontal carousel (`PageView`,
  `viewportFraction` about 0.78) of tall cards, one per launch game.
  - Card: `GameArtwork` fills it, rounded 28; a dark fade over the bottom;
    the name (white, w900, about 28), the tagline, and a round white play
    button at the bottom right; the Plus mark top right when it applies.
  - The centred card is full size; neighbours are scaled to about 0.9 and
    peek in. The art shifts slightly against the swipe (parallax). Both
    stop under Reduce Motion (cards still sit at their resting sizes).
  - Page dots under the row.
  - Tapping the card or its play button opens the game's entry page (as
    today). Press-down scale 0.97, as the cards have today.
  - Accessibility: each card is one button ("Word Hunt, Find words
    together", plus "Plus feature" when marked). Every card is reachable by
    screen-reader swipes.
  - Large text: when the text scale is above 1.3 or the carousel would be
    narrower than the card's text needs, the launch games show as a
    vertical list of the same cards at full width, height following their
    content. Never clipped.
- **Coming soon**: a horizontal row of small dimmed cards (about 120 x
  150): art placeholder in grey, the name. Not tappable, read as
  "<Name>, coming soon" as today.

### Entry page (`game_landing_screen.dart`)

- Top: `GameArtwork` full-bleed, about 300 high, under the status bar; back
  and "?" round buttons over it (existing `GameRoundButton`).
- Panel: rounded top corners (28), overlaps the art by about 28, filled
  with the game's gradient from `deep` down to `ground`. In it, in order:
  collection label, title, tagline; the **stats row**; the existing Play
  pill (`GamePrimaryButton`), caption and Remind; the existing rows
  (tones, chapters, past games); then **More games**.
- **Stats row** (small icon + value + label, like the reference):
  "Played N times" (or "Not played yet"), "Last played <date>" (via
  `MyDateFormat`), omitted when never played. Hidden entirely if the read
  fails.
  - *My call (builder check):* "played" means a game the two of you
    actually **started**, not one that finished. Truth or Dare never
    marks a session `completed` on the server, and others end by leaving,
    so counting only completed rows would say "Not played yet" to a
    couple who has played. Count this couple's `game_sessions` rows of
    this `game_type` that were started (`started_at` set, or status
    `active`/`completed`), whatever their end, excluding rows hidden by
    this user (`hidden_by_user_ids`). Last played = the latest of
    `completed_at`, `abandoned_at`, `started_at` over those rows. The
    builder checks in the migrations that every launch game sets
    `started_at` when play begins; for any that does not, fall back to
    `created_at` for rows past `invited`.
  - A new client read (count + latest date for one game); it does not
    reuse `recentGamesProvider` (no game filter, limit 3) or the per-game
    past-games sheets. No server change. The landing page listens to
    `gameSessionEventsProvider` too, so the stats refresh when a game
    starts or ends.
- **More games**: a horizontal row of the other launch games as small
  artwork cards (about 120 x 150, name under the art). Tap opens that
  game's entry page.
- The page still scrolls as a whole, so the largest text reaches
  everything.

## Constraints

- Only `lib/features/games/**` and `test/features/games/**` change.
- Never `dart format` existing files; new files may be formatted.
- Reuse the games shell's own pieces (`GameRoundButton`,
  `GamePrimaryButton`, `GameMotion`, `GameTheme`, `hubCardInk`, `PlusChip`).
- Words on art must meet contrast: the dark fade must make white text 4.5:1
  over the brightest part of any art.
- Dates through `MyDateFormat`.
- Goldens regenerate; open and look at them (they have caught dark-on-dark
  text before).

## Builder-check calls (mine)

- A Continue card for a game this build does not know uses a grey
  placeholder with the icon from `gameGlyphFor`.
- The carousel builds all launch cards (cache extent covering every page),
  so a screen reader reaches each one; swiping moves page by page.

## Left to the builder

Exact sizes and timings within the ranges above, the stats provider's name
and shape, how the large-text fallback is detected, and test structure.
