# App-wide wording + translation plan

> Run in `.worktrees/translation` (branch `feat/translation`), one wave per
> feature area. Each wave merges back to main on the owner's go, small and
> often. Waves skip any area being built on main that day.

**Goal:** every word a person sees in Attune is rewritten to the wording rules
and is translated into the 6 languages already set up: en, de, es, fr, it, pt.
No other languages (owner, 2026-12-10).

**Spec:** the owner's rules from 2026-12-10, in
`docs/superpowers/specs/2026-12-10-planning-template-guides-design.md`
("Plain-language rules", with rule 1 as amended) and in memory (fluid wording,
intent wording, couple name, date format).

## Where things stand (counted 2026-12-10)

- **ARB files:**
  - `lib/i10n/app_en.arb` has **1,940** keys.
  - de, es, fr, it and pt have **368** each, so **1,574 keys are missing per
    language**. The biggest gaps are `dating_` (776), `flow_` (415) and
    `aboutUs_` (113).
- **Hard-coded English in widgets:** about 6,000–7,000 strings. That count is
  rough and includes some logs and errors. By area:
  - Planning about 1,760
  - the user manual (`lib/app/documentations`) about 1,540
  - Games about 740
  - Chat about 430
  - core about 340
  - Together about 270
  - Quiz about 200
  - AI assistant about 190
  - Onboarding about 180
  - Stories about 150
  - Journal, Help, Healing, Opinions about 110–120 each
  - Pulse, Auth, Safety, Couple map, Timeline, Relationships 65–95 each
  - The remaining areas are under 50 each.
- **Generating the Dart code:** there is no `l10n.yaml` and no `generate:
  true`; the generated files are committed. Regenerate with:
  `flutter gen-l10n --arb-dir=lib/i10n --template-arb-file=app_en.arb
  --output-dir=lib/i10n/generated --output-localization-file=app_localizations.dart
  --no-synthetic-package`
- **Tests:** many widget tests find English text with `find.text('…')`. Every
  rewrite updates the tests that look for that text.

## Owner decisions (decided 2026-12-10)

1. **"You":** informal everywhere: de *du*, fr *tu*, es *tú*, it *tu*.
2. **Portuguese:** Brazilian Portuguese, kept in the `pt` file.
3. **Names that stay in English:** Attune, Plus, Couples (the plan name) and
   Pulse. Feature names such as Planning, Together, Journal and Opinions are
   translated.
4. **Safety and crisis copy:** translated with its meaning kept exactly, and
   Opus reviews every line. Still open: whether a human speaker checks it
   before production. Ask when the safety screens' wave comes up.

## Schedule (owner, 2026-12-10)

- **Wave 0 runs during the day** on 2026-12-11, because it sets the rules.
- **From then on, waves run at night**, in `.worktrees/translation` only:
  1. Start a wave after the day's final full-suite run on main.
  2. The Mac must stay awake (`caffeinate -dimsu` for the run) and the session
     must stay open. If the run stops, nothing is lost; the wave carries on
     the next night.
  3. Nobody is watching, so the run **never guesses**. Any line with unclear
     meaning, safety copy, money copy, or a test it can't fix goes into
     `.superpowers/sdd/translation/morning-notes.md`, and the run moves on.
  4. The night run never touches main, never pushes, never deploys, and
     never runs `dart format` on existing files.
- **Each morning, before day work:**
  1. Opus reviews the night's wave and works through the morning notes.
  2. Run the wave's tests, then merge `feat/translation` into main.
  3. Merge main back into `feat/translation`.
  4. Commit and push only with the owner's OK, as usual.
- **Avoiding clashes:**
  - Wave 1 touches only the ARB files and the generated code, so it can't
    clash with day work.
  - For Waves 2+, if the day's work touches tonight's queued area, swap in the
    next area that the day didn't touch.
  - Chat stays last-but-two, after the Fable pattern work lands.

## Model roles (owner, 2026-12-10: save time and tokens)

- **Sonnet:**
  - moves strings into the ARB and rewrites them to the rules
  - translates
  - updates `find.text` in tests where a change needs judgment
- **Haiku:** purely mechanical edits, such as updating test strings to text
  that is already approved.
- **Opus:**
  - checks the meaning and accuracy of each wave's rewrites against the code
  - checks all safety, crisis and money copy
  - does the final review of each wave before merging

## Wave 0: foundation (one session)

1. Merge main into the branch (see the handoff).
2. **Glossary** (`lib/i10n/GLOSSARY.md`): each fixed term with its translation
   in all 5 languages, including the names the owner decides stay English.
   Example terms: To-dos, Pick dates, Lock it in, Use template, Start blank,
   Plus, Couples, Insert, Read more.
3. **Guard tests** (`test/i10n/`):
   - every key exists in all 6 ARB files
   - placeholders (`{name}`, plurals) match in every language
   - no empty values
   - every `@key` has a description
4. **Area lint test:** lists the folders already done, and fails if a done
   folder gains a hard-coded user-facing string. It checks `Text('…')` and
   `title:`, `label:`, `subtitle:`, `hintText:`, `semanticLabel:`, `tooltip:`
   with letters, and has an allowlist.
5. **Wave 1, filling the existing gaps:** translate the 1,574 missing keys into
   each of the 5 languages. Sonnet does it, one ARB prefix group per batch.
   Opus spot-checks each batch and checks every `support_`/safety key.

## Waves 2+: one area per wave

The order runs from stable areas to areas still changing, and from small to
large. Chat waits until the Fable patterns and today's chat work have landed.

| Wave | Area(s) | Why here |
|---|---|---|
| 2 | auth, onboarding, settings, safety, me, profile | First screens; mostly in the ARB already |
| 3 | relationships, couple_profile, account, data_export, quiet_states | Small, stable |
| 4 | together, reminders, appreciation, wins | Daily use |
| 5 | planning | Just rewritten (guides); biggest feature area |
| 6 | reflection_journal, healing, pulse, quiz | Personal and sensitive: Opus checks tone |
| 7 | games | Large, self-contained |
| 8 | opinions, stories, timeline, couple_map, community, ai_assistant, help, conflict_* , verdict, subscriptions, location, currency | The rest of the small areas |
| 9 | chat | After the pattern and chat work settles |
| 10 | core (shared widgets) | Touches every screen: last, with a full suite run |
| 11 | user manual (`lib/app/documentations`) | Longest text; uses the final wording of every feature |

### Each wave, step by step

1. **Extract and rewrite (Sonnet).**
   - For each hard-coded string in the area: add an ARB key and replace the
     literal with `AppLocalizations.of(context)!.key`.
   - Key format: `<area>_<camelCase>`, e.g. `planning_readMore`.
   - Write the English to the rules: fluid, naming the thing, true to the
     code, translatable, with whole sentences in the ARB (never pieces glued
     together).
   - Use placeholders for names, numbers and dates. Dates go through
     `MyDateFormat`.
   - Strings with no `BuildContext` (domain and data code) return a key or
     enum, which the UI maps to text.
2. **Regenerate** with the gen-l10n command above.
3. **Fix tests (Sonnet or Haiku):** update `find.text` to the new English, and
   test with the English locale.
4. **Check (Opus):** compare the diff of English text against the code for
   meaning and accuracy, and fix anything wrong.
5. **Translate (Sonnet):**
   - The area's new keys go into de/es/fr/it/pt, using the glossary and the
     owner's formal/informal and pt choices.
   - Keep placeholders and plurals exact.
   - Opus checks a sample, and every safety or money line.
6. **Gates:**
   - guard tests and the area lint test pass
   - the area's tests and `flutter analyze` (no errors) pass
   - a large-text run (2.0) of the area's main screens in German, which has
     the longest words: no overflow
   - the full suite before each merge
7. **Merge to main** on the owner's go.

### Not changing

- Server text: the app maps server codes to ARB text; it never shows server
  strings.
- Push notification text sent from the server: a later, separate task,
  because it needs the user's locale on the server.
- Fonts and layout, unless German overflows.
- Right-to-left layout: no RTL language is in scope.

## Risks

- **Merge conflicts with main:** keep waves short, and merge main into the
  branch at the start of each wave.
- **Tests that find English text break everywhere:** every wave updates its
  own area's tests, and the full suite runs before each merge.
- **German length:** large-text checks every wave.
- **Meaning drift in safety copy:** Opus checks every line, and the owner
  decides on a human check.
