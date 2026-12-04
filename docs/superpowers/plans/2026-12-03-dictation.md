# Dictation (speech to text in place) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Subagents use Opus.

**Goal:** A mic in Planning's create/edit fields (the couple's journal) and in the Reflection Journal (the personal journal) that turns speech into text in place: live words appear lighter where the cursor is, settle into the text when final, and nothing is recorded, stored, uploaded or saved until the field's own save runs.

**Architecture:** Three pure cores, each property-tested: the text merge (`DictationTextSession`: where words go, spacing, capitals, selection replacement, the user typing mid-session), the session state machine (`DictationMachine.reduce`: idle → preparing → listening → finalising → idle, every cancel path), and the locale/level helpers. Around them: a `DictationService` interface (platform: `speech_to_text` 7.4.0; tests: a fake), one app-wide `DictationSessionController` (Riverpod) that runs the machine's effects, and two targets. Plain text fields use `DictationTextEditingController`, which paints provisional words through `buildTextSpan` and never puts them in `.text`. Quill text blocks use `QuillDictationTarget`, which keeps them in the document as a silent, history-ignored run, and the run is stripped at every save. One `DictationMicButton` serves both. `AppTextFormField(dictation: true)` and the Planning ribbon host it.

**Tech Stack:** Flutter 3.29.1 (Dart ^3.7.0), Riverpod 2, flutter_quill 11.5.0, `speech_to_text` 7.4.0 (pinned), permission_handler 11.4, Supabase (one flag row only).

**Phases:** exactly 2. Phase 1 (core): Tasks 1–11. Phase 2 (wiring, manual, accessibility, verification): Tasks 12–16. 16 tasks in all.

**Spec:** the owner-approved brief of 2026-12-03 relayed by the coordinator (no separate spec file). Restated here so it travels with the plan:

> A dictation mic that turns speech into text in place, NOT audio recording/attachments (nothing recorded is stored or uploaded). Where: every text input when creating/editing a Planning item in the couples journal AND the personal journal (decide which fields are worth a mic, and justify the ones left out: numbers, dates, money, URLs), and the personal/Reflection journal notes.
> Behaviour: a trailing 48dp mic in the field, with tooltip/semantics "Dictate" / "Stop dictating". Tap to start. Live partial words appear in the field as you speak, as a provisional span that looks different (lighter) until final. Final text is inserted at the cursor or selection (replacing a selection), with sensible spacing and capitals at the join. It stops on: tap again, Done on the keyboard, leaving the field or page, the app going to the background, or a silence timeout. Nothing saves until the field's usual save (Planning's autosave/outbox rules apply as for typed text).
> Animations: the mic morphs into a stop state; a soft live level indicator follows the sound level; provisional words fade and settle into final text; start and stop transitions are smooth. All of it respects reduce motion, and there's a light haptic on start and stop.
> Privacy: prefer on-device recognition. Define the rule for when on-device isn't available (owner question). No audio stored, no third-party cloud, no transcripts logged.
> Permissions: microphone and speech recognition are asked on first tap only, after a calm explanation. Denied → a calm line with "Open settings". A device that can never dictate → no mic. Info.plist and AndroidManifest entries.
> Language: the app's chosen locale mapped to an available recogniser locale, falling back to the device's. en, de, es, fr, it, pt.
> Conflicts: one dictating field app-wide; starting another stops the first; chat voice recording must not run at the same time.
> Errors: no speech / network / busy → a calm onSurface message, the field unchanged; already-typed text is never lost.
> Package: evaluate `speech_to_text` and wrap it behind `DictationService` with a fake, so no test touches the platform. Checklist v3.1 scoping for the text merge and the state machine, property tests over random interleavings, and a per-phase evidence map. Exactly 2 phases. Consider a `dictation` flag seeded on.

Precedents this plan argues from:
- `docs/superpowers/plans/2026-12-03-planning-todos-reminders.md` (Checklist v3.1 scoping layout, evidence maps, flag seeded on, SQL contract style)
- `lib/core/services/media/voice_recorder_service.dart` (content-free exception codes, the live `ValueNotifier` level, idempotent dispose)
- `lib/features/chat/presentation/widgets/chat_text_field.dart:794-806` (a first-use permission alert is `inactive` only and must not cut a session; only `hidden`/`paused` count as leaving)
- `lib/core/notifications/presentation/screens/notification_settings_screen.dart:17-29` (a settings opener provider that tests can replace; `openAppSettings()`)
- `lib/features/quiet_states/presentation/quiet_state_providers.dart:7-16` + `lib/app/feature_flag_refresher.dart` (flag read pattern and resume refresh)

## Global Constraints

Copied verbatim from the brief:
- Work on main; no commits unless the owner asks; never deploy; never run dart format on pre-existing files (only new files).
- Reuse shared widgets (AppTextFormField, FlowTextField, CardInkWell, InfoRowWidget, SemanticContainerWidget, PillTextButton, ConfirmationDialog, CircleAppBar); never a second version of a widget; extend shared widgets with opt-in parameters whose defaults keep every existing caller unchanged.
- Don't touch Opinions client code, in-chat Games code, Profile, or lib/features/auth/**/auth_exports.dart; chat voice recording code only if strictly needed for the audio-session conflict (say why).
- Copy: never "you both"/"both of you"; calm onSurface errors, never error-red for ordinary failures; l10n keys in lib/i10n/app_en.arb (others fall back), regenerate with: flutter gen-l10n --arb-dir=lib/i10n --template-arb-file=app_en.arb --output-dir=lib/i10n/generated --output-localization-file=app_localizations.dart --no-synthetic-package
- Accessibility: 48dp targets, semantics labels and live-region announcements for start/stop, large text 200%, reduce motion.
- Every field screen unfocuses on outside tap (existing rule); dictation must stop cleanly when that happens.
- Never update the 3 healing journal_list goldens (pre-existing failures).
- Subagents use Opus.

Plan-specific:
- Every phase carries Algorithm Quality Review Checklist v3.1 evidence (`lib/architecture/algorithms/algorithm_quality_review_checklist.md`), using the scoping below and the phase's evidence map.
- Do not touch `android/app/src/main/kotlin/com/barsopus/attune/MainActivity.kt` or `ios/Runner/AppDelegate.swift` (the owner has uncommitted edits there). Nothing in this plan needs them.
- SQL runs only on the scratch DB `attune_spec3a`, from the repo root: `psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f <file>`. Never `attune_test`.
- No `print`, `debugPrint`, `log(` or Sentry breadcrumb anywhere under `lib/core/dictation/`, and no recognised words in any exception message (guard test in Task 4).
- `speech_to_text` is pinned to exactly `7.4.0`: 7.5.0 and later need Flutter ≥ 3.44 / Dart ^3.12 (pub.dev metadata, checked 2026-12-03).
- Every new user-facing string goes through `AppLocalizations` (`AppLocalizations.of(context) ?? lookupAppLocalizations(const Locale('en'))`), except manual copy, which stays plain English as every manual topic does.

## Decisions (made here; open questions for the owner are at the end)

1. **Package: `speech_to_text` 7.4.0, behind `DictationService`.** Its constraints are SDK `>=3.3.0 <4.0.0` and Flutter `>=3.10.0`, so it fits 3.29.1. The repo's floors are iOS 14.0 (the plugin needs 13.0) and Android minSdk 24 / compileSdk 36 (the plugin needs 21). It gives partial results, a sound level (`onSoundLevelChange`), `SpeechListenOptions(onDevice:, listenMode: ListenMode.dictation, autoPunctuation:, enableHapticFeedback:, pauseFor:, listenFor:, localeId:)`, `locales()` and `systemLocale()`. pub.dev lists no advisories. Two quirks were read in its source and are handled:
   - **iOS:** with `onDevice: true` on a recogniser that can't run on the device, `listen` replies `onDeviceError` and then carries on without returning (`SpeechToTextPlugin.swift:507-515`). The request still sets `requiresOnDeviceRecognition = true`, so nothing goes to a server, and the session fails. We remember the failure per locale for the process and apply the policy (Decision 4).
   - **Android:** `onDevice: true` uses `createOnDeviceSpeechRecognizer` when `isOnDeviceRecognitionAvailable` is true (API 31+). Otherwise it falls back silently to the default recogniser with `EXTRA_PREFER_OFFLINE` (`SpeechToTextPlugin.kt:603-640`). Dart can't tell which one ran.

   No other package does on-device recognition, partials and level on both platforms at this Flutter version. A hand-written channel would need `MainActivity.kt`/`AppDelegate.swift`, which are off limits.
2. **Where the mic goes.** Planning is couple-only (every RPC takes a `relationship_id`). The "personal journal" is the **Reflection Journal** ("Personal reflection journal", `reflection_journal_screen.dart:70`). Both use the same `NoteTextBlock` and `PlanningRibbon`.

   **With a mic:**
   - Planning: plan title (`planning_entry_screen.dart` `_TitleField`), New plan title (`planning_category_screen.dart` `_NewEntrySheet`), text/note blocks (via the ribbon), checklist "Add item" and the item editor's "Item" (`checklist_block_view.dart`), table rows' text cells (`table_block_view.dart`, `PlanningColumnType.text`), Expenses "What for" (`expenses_block_view.dart`), Progress "Note (optional)" (`progress_block_view.dart`).
   - Journal: entry title (`journal_entry_screen.dart` `_TitleField`) and its text blocks (via the ribbon).

   **Without one, and why:**
   - Amounts, shares, budgets, number and money table cells: dictated numbers and currencies parse unreliably and these fields already filter to `[0-9.,-]`.
   - Link addresses (`askPlanningText`, only used for URLs): a spoken URL is never right, and the field rejects whitespace.
   - Place search (`place_block_view.dart` `SearchFormField`): every partial would fire a geocoding request, and a place is picked from results, not typed out.
   - Category name, checklist Section, table column names: labels capped at 40 code points that are chosen once. The column field already carries a type picker and remove button in its suffix.
   - Dates, times, polls, countdowns: pickers, no text field.
3. **Provisional words never enter what a field saves.**
   - Text fields: provisional words are painted only (`buildTextSpan`); `controller.text` holds committed text only.
   - Quill: provisional words live in the document as a run coloured `kDictationProvisionalToken`. They are applied with `ChangeSource.silent` and `history.ignoreChange = true`, ignored by `NoteTextBlock`'s dirtiness, and removed by `stripDictationProvisional` before every `sanitizeDelta` on a save path.
   - A field's own save is never delayed. Stopping always keeps the words heard so far, and it happens before the save reads the text:
     - Taps outside the field: `onTapOutside` runs on pointer down, before any button's `onPressed`.
     - Submit: AppTextFormField wraps `onFieldSubmitted`.
     - Focus loss: AppTextFormField's focus listener, plus one explicit `keepDictatedWords()` line in each raw title field's focus-loss save.
4. **On-device first.** Every listen asks `onDevice: true`. When the phone can't (iOS `onDeviceError`), `kDictationAllowPlatformFallback` decides: `true` → listen again with `onDevice: false` (the phone's own Apple/Google recogniser, as the keyboard's dictation uses), disclosed in the first-use dialog and the manual; `false` → a calm "Dictation needs your phone's offline speech for this language" and no fallback. Built with `true` pending Open question 1. No third-party service, ever.
5. **Quill integration.** The mic for text blocks sits in the ribbon's Home/Insert row (trailing), targeting `PlanningDocController.active` (a new `dictation` field on `PlanningActiveText`). While a block is dictating, the ribbon's Home and Insert rows are paused (dimmed, `AbsorbPointer`), so formatting can't land mid-run. Committing is one recorded Quill change (one undo step). The "settle" is instant in Quill (Open question 6): a fade would need a transient attribute in history and in save paths.
6. **Typing or tapping inside the field during a session ends it and keeps the heard words** (iOS keyboard dictation behaves the same way). A selection change before any words are heard just moves where the words will go.
7. **Flag `dictation`**, seeded **on** (owner's flags-on testing programme), read like `quiet_states` (`ChatFeatureFlags.isEnabled`), refreshed on resume. An unreadable flag counts as off, so every existing widget test sees no mic.
8. **Chat voice recording** (`VoiceRecorderService`, `lib/core/services/media/`, used only by chat). Three lines (claim/release of a new `MicrophoneClaim`) are added. Why that is strictly needed: speech_to_text's iOS stop runs `setActive(false, .notifyOthersOnDeactivation)` (`SpeechToTextPlugin.swift:466`). If that runs while `record` is capturing, a voice message is cut. A locked voice message can still be running when the person switches tabs. Dictation refuses to start while a voice message holds the microphone ("Finish your voice message first."). A voice message that starts yields dictation first (keeping its words), awaiting its cancel before `record` starts. No file under `lib/features/chat/` changes.

## Checklist v3.1 scoping

Scope tags: `[ALL]`, `[MUTATION]` (text committed into fields; the field's own save is unchanged), `[ASYNC]` (platform callbacks, timers, lifecycle), `[UI]`, `[MOBILE]`. **Skipped:** `[SERVICE]` (no endpoint: the only server change is one seeded flag row read through the existing `feature_flags` select), `[FIN]` (no money: money fields get no mic), `[UI-WEB]` (native mobile only), so 2.19–2.23 and 7.6 are N/A.

### A. The text merge (pure; `lib/core/dictation/dictation_merge.dart`, Task 2)

**Terms.**
- **Model:** the `TextEditingValue` a field holds (committed text only).
- **Anchor:** `[a, b)`, the selection at session start, normalised (`min/max` of base/extent) and clamped to `[0, len]`. An invalid selection becomes collapsed at `len`.
- **Partial:** the recogniser's latest guess for the *whole* session (speech_to_text's partials are cumulative).
- **Insertion:** what words become at the anchor.

**`dictationCleanWords(raw)`:** C0/C1 control characters become spaces, whitespace runs collapse to one space, the result is trimmed and capped at `kDictationMaxWordsCodePoints = 4000` code points (a whole-grapheme cut, `truncateCodePoints` semantics re-implemented in core, not imported from Planning).

**`dictationInsertion(text, anchor, words, {languageCode, maxCodePoints})` → `DictationInsertion(text, truncated)`:**
1. `w = dictationCleanWords(words)`. If `w` is empty, return `''`.
2. `before = text[0:a]`, `after = text[b:]`; `prev` is the last char of `before` (or none) and `next` is the first char of `after` (or none).
3. **Sentence start:** `before` with trailing spaces/tabs trimmed is empty, or its last char is one of `. ! ? … \n`. At a sentence start, the first char of `w` is uppercased if it is a cased letter.
4. **Mid-sentence:** if the first word of `w`, lowercased, is in `kDictationLowercaseStarters[languageCode]` and its first char is uppercase, lowercase that first char. The table:

   | language | lowercase starters |
   |---|---|
   | en | and or but then so the a an to for with of in on at |
   | es | y o pero el la los las un una de en con para |
   | fr | et ou mais le la les un une de des en avec pour |
   | it | e o ma il lo la i gli le un una di in con per |
   | pt | e ou mas o a os as um uma de em com para |
   | de | und oder aber dann der die das ein eine mit für zu |

   Everything else keeps the recogniser's casing (proper nouns, German nouns, "I").
5. **Leading space** if `prev` exists, `prev` is not whitespace, `prev` is not an opener `( [ { « ¿ ¡ “ ‘`, and `w[0]` is not a closer/punctuation `. , ! ? ; : ) ] } » ” ’ … %`.
6. **Trailing space** if `next` exists, `next` is not whitespace, `next` is not a closer/punctuation (same set), and the last char of `w` is not an opener.
7. **Budget:** `available = maxCodePoints - cp(text) + cp(text[a:b])`. If `cp(insertion) > available`, drop whole words from the end of `w` (re-applying steps 5–6) until it fits. If no word fits, return `''` with `truncated: true`. `maxCodePoints == null` means no budget.

**`DictationTextSession` (the text-field side, pure, used by `DictationTextEditingController`):**
- `begin(value, {languageCode, maxCodePoints})` records `value0` (with its composing range finalised: `composing: TextRange.empty`), `anchor` and `userEdited = false`.
- `partial(words)` sets `preview = dictationInsertion(model.text, anchor, words).text`. On the first non-empty preview with `a < b`, the model selection becomes collapsed at `a` (the session's own change). Returns the model (**text unchanged**).
- `paintedText` is `model.text[0:a] + preview + model.text[b:]` when `preview` is non-empty, else `model.text`.
- `commit(words, {interrupted, userSelection})` → `DictationCommitResult(value, inserted: TextRange, truncated)`:
  - `ins = dictationInsertion(model.text, anchor, words)`
  - `text' = model.text[0:a] + ins + model.text[b:]`
  - caret: not interrupted → `a + |ins|`; interrupted with a text edit → `dictationMapPosition(userSelection, anchor, |ins|)` (positions ≤ `a` stay, positions ≥ `b` shift by `|ins| − (b−a)`, positions inside `(a,b)` go to `a`); interrupted by a selection-only change → the user's selection as given (it was in painted space, which equals `text'`).
  - Composing is cleared.
- `userEdited(old, new)`: the user (IME or the site's code) changed the text. Sets `userEdited = true` and rebases the anchor with `dictationRebase`. Rebase uses the single contiguous edit `dictationDiff(old.text, new.text, caretHint: new.selection.end)`, i.e. replace `[s, e)` with `n` chars:
  - for each anchor end `p`: `p < s` → `p`; `p ≥ e` → `p − (e−s) + n`; `s ≤ p < e` → `s + n`
  - **except** a pure insertion exactly at `a` (`s == e == a`), which moves both ends after the insertion (the caret was painted before the preview, so typed text appears before the words, as the person saw)
  - if the edit overlaps `(a, b)` the anchor collapses to the rebased start (the user's own edit wins over replacing a selection).
- `reanchor(selection)`: allowed only while `preview` is empty; sets a new anchor and restores nothing.
- `discard()`: with no user edit, returns `value0` (text and original selection). After a user edit, returns the model unchanged. It **never changes text that is not `value0.text`**.

**`dictationDiff(old, new, {caretHint})`:** the common prefix length `p` is capped at `min(len(old), len(new), caretHint ?? ∞)`. The common suffix is taken without overlapping `p`. Ambiguity with repeated characters is resolved towards the caret.

**Quill side (`QuillDictationTarget`, Task 10)** uses the same `dictationInsertion` with `text = document.toPlainText()` and the anchor in document offsets:
- **first non-empty partial:** `removed = document.toDelta().slice(a, b)`; silently `compose(retain a, delete (b−a), insert(preview, {color: kDictationProvisionalToken}))`; then the selection is set silently to collapsed `a + |preview|`
- **later partials:** silently replace the run `[a, a+L)`
- **commit(words):** silently restore (delete the run, insert `removed`), then `controller.replaceText(a, b−a, ins, TextSelection.collapsed(offset: a+|ins|))` as an ordinary local change. That is one history entry and the only non-silent change of the session.
- **discard:** silently restore and give the original selection back.
- "Silently" means `document.history.ignoreChange = true` around `document.compose(delta, ChangeSource.silent)`, reset in `finally`.

**Invariants (property-tested in Tasks 2 and 10; random interleavings of begin / partial / final / keep / user-type / user-delete / user-select / error, 500 seeded runs × ≤ 40 events, `Random(20261204)`):**
- **X1 Typed text is never lost or duplicated.** Every char carries an identity id in the harness. A commit removes only ids that were in the begin selection and untouched since, and adds only the insertion's chars. Every user-typed id is present exactly once unless the user deleted it.
- **X2 Provisional text never reaches the model.** After any `partial`, `model.text` is identical to before it (only the selection may change). In Quill, `stripDictationProvisional(document.toDelta().toJson())`'s plain text equals the document's plain text at begin plus committed insertions only.
- **X3 Painted equals committed.** At every step `paintedText == commit(lastPartial, interrupted: true)` computed on a copy. This is what makes a tap in painted space valid after an interrupt commit.
- **X4 Discard is harmless.** `discard()` never yields text other than the current model text, or `value0.text` when there was no user edit.
- **X5 Joins.** A commit never creates a double space at either join and never glues a letter or digit to another without a space, unless the text already had one there.
- **X6 Capitals.** At a sentence start, the insertion's first cased letter is uppercase.
- **X7 Budget.** With a budget, `cp(result) ≤ maxCodePoints` whenever `cp(model) ≤ maxCodePoints`, and the user's own text is never cut (truncation applies only to the insertion).
- **X8 One undo step.** After a commit with no edit in the previous 500 ms, one undo (TextField `UndoHistoryController`; Quill `controller.undo()`) restores the pre-commit text. Widget-level, Tasks 7 and 10.

### B. The session state machine (pure; `lib/core/dictation/dictation_machine.dart`, Task 3)

`DictationState(phase, targetId?, session: int, partial: String)`. `DictationPhase { idle, preparing, listening, finalising }`. `session` increases by 1 on every start. Every platform-originated event carries the session it belongs to.

Events: `StartTapped(t)`, `StopTapped(t)`, `KeepWords(t, reason)`, `TargetGone(t)`, `Prepared(s, outcome)`, `Listening(s)`, `Partial(s, words)`, `Final(s, words)`, `Done(s)`, `Failed(s, kind)`, `StartTimedOut(s)`, `FinaliseTimedOut(s)`.

Effects: `Begin(t)`, `Prepare(s, t)`, `Listen(s)`, `EnsureFocus(t)`, `ArmStartTimer(s)`, `ArmFinaliseTimer(s)`, `StopListening(s)`, `CancelListening(s)`, `ShowPartial(t, w)`, `Commit(t, w, interrupted)`, `Discard(t)`, `Feedback(cue: started|stopped)`, `Message(t, DictationMessage)`, `ReleaseMic(s)`.

`DictationStopReason { micTapped, focusLost, tappedOutside, tappedInside, submitted, userEdited, appHidden, routeLeft, otherField, voiceMessage }`. `DictationPrepareOutcome { ready, declined, needsPermission, needsSettings, unavailable, voiceMessageBusy, offlineUnavailable }`.

Rules (`p` is `state.partial`; "end" means go to `idle` with `targetId = null, partial = ''`; every end appends `ReleaseMic(s)` once):

| From | Event | To | Effects |
|---|---|---|---|
| idle | StartTapped(t) | preparing(t, s+1) | Begin(t), Prepare(s+1, t) |
| preparing | Prepared(s, ready) | preparing | EnsureFocus(t), Listen(s), ArmStartTimer(s) |
| preparing | Prepared(s, declined) | end | Discard(t) |
| preparing | Prepared(s, other) | end | Discard(t), Message(t, m(other)) |
| preparing | Listening(s) | listening | Feedback(started) |
| preparing | Failed(s, k) | end | CancelListening(s), Discard(t), Message(t, m(k)) |
| preparing | StartTimedOut(s) | end | CancelListening(s), Discard(t), Message(t, busy) |
| preparing | KeepWords(t, focusLost or tappedOutside) | preparing | none (the explanation dialog and the system alert take focus) |
| preparing | StopTapped(t), KeepWords(t, other reason) | end | CancelListening(s), Discard(t) |
| preparing | TargetGone(t) | end | CancelListening(s) |
| preparing | StartTapped(t) | preparing | none (double tap) |
| preparing | StartTapped(t2 ≠ t) | preparing(t2, s+1) | CancelListening(s), Discard(t), ReleaseMic(s), Begin(t2), Prepare(s+1, t2) |
| listening | Partial(s, w) | listening, partial = w | ShowPartial(t, w) |
| listening | Final(s, w) | end | w blank and p blank: Discard(t), Message(t, noSpeech); else Commit(t, w blank ? p : w, false); Feedback(stopped) |
| listening | Done(s) | end | p blank: Discard(t), Message(t, noSpeech); else Commit(t, p, false); Feedback(stopped) |
| listening | StopTapped(t) or StartTapped(t) | finalising | StopListening(s), ArmFinaliseTimer(s) |
| listening | KeepWords(t, r) | end | CancelListening(s), p blank ? Discard(t) : Commit(t, p, true), Feedback(stopped) |
| listening | TargetGone(t) | end | CancelListening(s), Feedback(stopped) |
| listening | Failed(s, noSpeech) with p non-blank | end | Commit(t, p, false), Feedback(stopped) |
| listening | Failed(s, k) | end | CancelListening(s), Discard(t), Message(t, m(k)), Feedback(stopped) |
| listening | StartTapped(t2 ≠ t) | preparing(t2, s+1) | the KeepWords(t, otherField) effects, then Begin(t2), Prepare(s+1, t2) |
| finalising | Partial(s, w) | finalising, partial = w | ShowPartial(t, w) |
| finalising | Final(s, w) | end | Commit(t, w blank ? p : w, false) (both blank: Discard + Message noSpeech), Feedback(stopped) |
| finalising | Done(s), FinaliseTimedOut(s) | end | (timeout: CancelListening(s)), p blank ? Discard + Message(noSpeech) : Commit(t, p, false), Feedback(stopped) |
| finalising | KeepWords(t, r), TargetGone(t), Failed(s, k) | end | as in listening, except Failed with p non-blank commits p |
| finalising | StopTapped(t), StartTapped(t) | finalising | none |
| finalising | StartTapped(t2 ≠ t) | preparing(t2, s+1) | as listening |
| any | an event whose session ≠ state.session, or a targeted event whose t ≠ state.targetId | unchanged | none |

`m(...)` maps to `DictationMessage`:
- outcomes: needsPermission → `needsPermission`, needsSettings → `needsPermissionInSettings`, unavailable → `unavailable`, voiceMessageBusy → `voiceMessageRecording`, offlineUnavailable → `offlineUnavailable`
- error kinds: noSpeech → `noSpeech`, network → `network`, busy/audio/unknown → `busy`, languageUnavailable → `languageUnavailable`, permission → `needsPermissionInSettings`, onDeviceUnavailable → `offlineUnavailable` (only reached with the fallback off)

**Invariants (property-tested, Task 3; 2 000 seeded runs × ≤ 60 events over targets t1–t3, with stale session numbers mixed in, `Random(20261203)`):**
- **M1** `phase == idle ⇔ targetId == null`.
- **M2** Per session, at most one of {Commit, Discard} is emitted (TargetGone emits neither), and no ShowPartial follows it.
- **M3** Every targeted effect names the session's own target (or, on a switch, the outgoing target before `Begin(t2)`).
- **M4** A stale event yields no effects and no state change.
- **M5** Every session that emitted `Listen(s)` ends with `StopListening(s)`/`CancelListening(s)` or with a platform-terminal event for `s` (Final/Done/Failed).
- **M6** `ReleaseMic(s)` is emitted exactly once for every `Prepare(s)`.
- **M7** At most one `Feedback(started)` per session, and `Feedback(stopped)` only after it.
- **M8** `reduce` is deterministic: the same seed gives the same effect log.

### C. Timeouts and budgets (single place: `lib/core/dictation/dictation_config.dart`)

| Constant | Value | Why |
|---|---|---|
| `kDictationPauseFor` | 3 s | silence timeout (platform `pauseFor`) |
| `kDictationListenFor` | 60 s | longest session (server recognisers stop near 1 min) |
| `kDictationStartTimeout` | 5 s | preparing → listening watchdog, armed after permission |
| `kDictationFinalTimeout` | 1500 ms | plugin `finalTimeout`: the last partial becomes final |
| `kDictationFinaliseWatchdog` | 2 s | our backstop after Stop |
| `kDictationMessageHold` | 4 s | how long a calm message bubble stays |
| `kDictationMaxWordsCodePoints` | 4000 | cap on any recogniser string |
| `kDictationProvisionalAlpha` | 0.5 | provisional words' alpha of the text colour |
| `kDictationAllowPlatformFallback` | `true` | Decision 4 / Open question 1 |
| `kDictationFlagTimeout` | 10 s | flag read (couple-link precedent) |

Motion tokens added to `lib/core/ui/motion/motion_tokens.dart` (additive only): `kDictationLevelResponse = Duration(milliseconds: 90)`, `kDictationSettleDuration = Duration(milliseconds: 240)`, `kDictationSettleCurve = Curves.easeOutCubic`. The mic glyph morph reuses `IconCrossfade` (200 ms).

### D. Which checklist items apply

| # | Applies? | Why / where proven |
|---|---|---|
| 1.1 / 2.18 Idempotency | Yes | Commit at most once per session (M2); a second KeepWords is a no-op; stale platform events are ignored (M4) (Tasks 3, 6) |
| 1.2 Timeouts | Yes | Table C; the watchdogs are tested with `fakeAsync` (Task 6) |
| 1.3 Graceful degradation | Yes | Flag off or unavailable → no mic; denied → message + Open settings; on-device unavailable → policy; errors → field unchanged (Tasks 6, 8, 9) |
| 1.4 / 1.5 AuthN/Z | N/A | No new server access; the flag row is read through the existing `feature_flags` select (Task 1 contract D2) |
| 1.6 / 2.16 Concurrency | Yes | One session app-wide (M1); `MicrophoneClaim` against voice messages; every platform callback is tagged with its session (Tasks 3, 5, 6) |
| 1.7 State | Yes | In memory only; one persisted bool (`attune.dictation.unavailable.v1`) (Task 4) |
| 1.8 Complexity | Yes | Merge O(n) per event in text length (n ≤ 10 000 for journal blocks, 500 for items); partials ≈ 10/s; Quill run replacement O(n) via compose (Task 2 notes) |
| 1.9 Consistency | N/A | Local text only; committed words follow each field's existing save (autosave debounce, outbox, sheet Save) unchanged |
| 1.10 Rollback paths | Yes | Discard restores `value0` exactly (X4); the Quill silent restore re-inserts the removed slice with its formatting (Task 10) |
| 1.11 Privacy | Yes | No audio file, no transcript stored or logged, no analytics; on-device first; platform-fallback disclosure (Tasks 4, 15) |
| 1.12 Cost | Yes | No API cost; recogniser CPU only while the mic is on |
| 2.1 Input validation | Yes | `dictationCleanWords` (controls, whitespace, 4000 cap); field budgets (Task 2) |
| 2.2 No dynamic SQL | Yes | One static INSERT (Task 1) |
| 2.3 Constant-time | N/A | No secrets |
| 2.4 / 5.5 No leakage | Yes | Messages are fixed copy, never platform strings; exceptions carry `DictationErrorKind` only (Tasks 4, 8) |
| 2.5 / 2.14 Limits, bounded memory | Yes | Word cap, field budgets, one session, one level notifier (Tasks 2, 6) |
| 2.6 Output sanitisation | Yes | Plain text only; Quill inserts carry no attributes from speech (Task 10) |
| 2.7–2.9 Secrets | Yes | None added; secret grep in Task 16 |
| 2.10 / 2.13 Resources | Yes | Service stream subscription, timers, lifecycle listener, AnimationControllers, Quill hooks and the mic claim are all released on dispose/cancel (Tasks 5–11 dispose tests) |
| 2.12 / 2.15 | N/A | No pools, no long loops |
| 2.17 Pure logic isolated | Yes | Merge, machine, locale and level are pure (Tasks 2–4) |
| 3.2 / 3.3 / 3.4 | N/A | No queries; recogniser locales are cached per process |
| 3.7 Backpressure | Yes | One session; partials overwrite (latest wins) |
| 3.9 / 3.10 Retry | Yes | No automatic retry, except exactly one listen with `onDevice: false` when the fallback is allowed; permission, unavailable and language errors are never retried (Task 6) |
| 4.4 No PII in logs | Yes | Guard test: no `print`/`debugPrint`/`log(`/`Sentry` in `lib/core/dictation`; `debugLogging: false` (Task 4) |
| 4.11 Configuration | Yes | Table C, one file |
| 5.1 Actionable errors | Yes | Every message says what happened and what to do; Open settings where it helps (Task 8) |
| 5.2 / 5.3 Latency | Yes | The mic morphs to its preparing state on the tap frame, before any await (Task 8 test) |
| 5.6 Accessibility | Yes | 48dp, tooltips, labels, announcements, 200% text, reduce motion (Tasks 8, 16) |
| 6.1 Edge cases | Yes | Empty field, end/middle/start insertion, selection, emoji and grapheme budget cuts, punctuation joins, sentence starts, de casing, 0-budget, blank finals (Tasks 2, 7, 10) |
| 6.2 Failure tests | Yes | Every DictationErrorKind, start timeout, finalise timeout, permission denied/blocked/restricted, unavailable, voice message busy (Tasks 3, 6, 8) |
| 6.3 Concurrency tests | Yes | Two fields, ribbon vs title, voice message preempt and refusal, stale events (Tasks 3, 5, 6, 14) |
| 6.4 Negative tests | Yes | No save contains provisional words; discard leaves text alone; flag off shows no mic (Tasks 9, 11, 12) |
| 6.5 Property tests | Yes | X1–X7, M1–M8 |
| 6.6 Determinism | Yes | Seeds 20261203 / 20261204; `fakeAsync` timers |
| 6.7 Coverage | Yes | `flutter test --coverage` per phase: `lib/core/dictation` domain (merge, machine, locale, level) ≥ 90% lines; widgets ≥ 50% (branch not measured, repo precedent) |
| 6.8 Mutation | Yes | Named mutants per task, recorded in the phase ledger |
| 6.9–6.12 | N/A | No service; on-device CPU only |
| 7.1–7.3 Scans | Yes | New dependency `speech_to_text` 7.4.0: advisories `[]` (pub.dev API) re-checked in Task 16, plus an OSV query; analyze + secret grep |
| 7.4 Least privilege | Yes | Only microphone + speech recognition, asked on first tap; no new Android permission beyond the existing `RECORD_AUDIO` |
| 8.1 Rollback | Yes | Tier 2: `UPDATE public.feature_flags SET enabled = false WHERE key = 'dictation';` hides every mic on the next resume (FeatureFlagRefresher) |
| 8.2 Smoke | Owner | The device matrix in "Owner steps" |

## Review Focus

1. **Tapping a sheet's Save while words are still provisional.** The person expects what they see to be saved. `onTapOutside` (pointer down) keeps the words before `onPressed` reads the controller. Pinned by Task 9 test `Save tapped mid-dictation saves the heard words`.
2. **A raw title field that saves on focus loss** (plan title, journal title). The site's focus listener runs before any listener the mic adds, so the explicit `keepDictatedWords()` line is what keeps the words. Pinned by Task 13 tests `plan title: words heard before leaving are saved` and `journal title: words heard before leaving are saved`.
3. **A partner's newer version of a note arrives while dictating in it.** The block must not reload under the session. After the commit it behaves like unsaved typing (conflict sheet on the next save). Pinned by Task 11 test `a newer version waits while dictating, then meets the conflict sheet`.
4. **iOS without on-device speech for the chosen language.** One `onDeviceError`, then exactly one retry with `onDevice: false` (fallback on), or a calm offline message and no second listen (fallback off). Pinned by Task 6 tests `on-device unavailable: one platform retry when allowed` and `on-device unavailable: no retry when not allowed`.
5. **200% text with the mic in compact fields** (table text cells at 45dp grow to 48; the Expenses sheet; the progress dialog). No overflow, and the mic stays 48dp. Pinned by Task 16 test `200% text: every field with a mic lays out on 320x640`.

---

# Phase 1: The dictation core

Ends green when `flutter test test/core/dictation test/core/services/media test/core/widgets test/features/planning test/features/reflection_journal test/architecture` passes with every pre-existing test unchanged, `flutter analyze` reports no errors or warnings on touched files, and the Task 1 SQL contract passes.

### Task 1: Package, platform configuration and the `dictation` flag

**Files:**
- Modify: `pubspec.yaml` (dependency after `record: ^6.0.0`; dev dependency next to `record_platform_interface`)
- Modify: `ios/Runner/Info.plist:82-83` (mic string), add `NSSpeechRecognitionUsageDescription` after it
- Modify: `ios/Podfile:69-83` (one macro)
- Modify: `android/app/src/main/AndroidManifest.xml:212` (inside the existing `<queries>`)
- Create: `supabase/migrations/20261203300000_dictation_flag.sql`
- Create: `supabase/tests/dictation_flag_contracts.sql`
- Create: `lib/core/dictation/dictation_config.dart` (Table C)
- Create: `lib/core/dictation/dictation_providers.dart` (this task adds only the flag provider; later tasks add to it)
- Modify: `lib/app/feature_flag_refresher.dart:20-32` (one list entry)
- Test: `test/core/dictation/dictation_platform_config_test.dart`, `test/core/dictation/dictation_flag_test.dart`

**Interfaces:**
- Produces: `const kDictationFlag = 'dictation';` and `final dictationEnabledProvider = FutureProvider<bool>(...)`: `ChatFeatureFlags.isEnabled(Supabase.instance.client, kDictationFlag).timeout(kDictationFlagTimeout)` inside `try`, `false` on any error (the `quietStatesEnabledProvider` pattern).
- Produces: every constant in Table C.

- [ ] **Step 1: Write the failing config test** `dictation_platform_config_test.dart` (reads files, like `test/core/android_manifest_test.dart`):
```dart
test('speech_to_text is pinned to 7.4.0 (7.5+ needs Flutter 3.44)', () {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  expect(RegExp(r'^\s+speech_to_text: 7\.4\.0\s*$', multiLine: true).hasMatch(pubspec), isTrue);
});
test('iOS explains speech recognition and the microphone mentions dictation', () {
  final plist = File('ios/Runner/Info.plist').readAsStringSync();
  expect(plist, contains('<key>NSSpeechRecognitionUsageDescription</key>'));
  final mic = RegExp(r'<key>NSMicrophoneUsageDescription</key>\s*<string>([^<]+)</string>').firstMatch(plist)!.group(1)!;
  expect(mic, contains('voice messages'));
  expect(mic, contains('dictate'));
});
test('permission_handler may ask for speech recognition on iOS', () {
  expect(File('ios/Podfile').readAsStringSync(), contains("'PERMISSION_SPEECH_RECOGNIZER=1'"));
});
test('Android 11+ can see the phone\'s speech service', () {
  final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
  expect(manifest, contains('android.permission.RECORD_AUDIO'));
  expect(manifest, contains('<action android:name="android.speech.RecognitionService" />'));
});
```

- [ ] **Step 2: Run it and see it fail**
Run: `flutter test test/core/dictation/dictation_platform_config_test.dart`
Expected: FAIL on all four.

- [ ] **Step 3: Make the platform edits** (by hand; no formatting of these files):
  - `pubspec.yaml`: `speech_to_text: 7.4.0` with a two-line comment (dictation in Planning and the journal; pinned because 7.5+ needs Flutter 3.44). Under dev_dependencies: `speech_to_text_platform_interface: ^2.4.0` (test seam, same reason as `record_platform_interface`). Run `flutter pub get`.
  - `Info.plist`: `NSMicrophoneUsageDescription` → `Attune uses your microphone so you can record voice messages in chat, and to turn what you say into text when you dictate.`; new `NSSpeechRecognitionUsageDescription` → `Attune turns what you say into text when you tap the mic while writing a plan or a journal entry. Attune doesn't record or keep anything you say.`
  - `Podfile`: `# speech_to_text: dictation (lib/core/dictation).` then `'PERMISSION_SPEECH_RECOGNIZER=1',` after `PERMISSION_MICROPHONE=1`.
  - `AndroidManifest.xml`: inside `<queries>`, `<intent><action android:name="android.speech.RecognitionService" /></intent>` with a comment (Android 11 package visibility; without it `SpeechRecognizer.isRecognitionAvailable` is false).

- [ ] **Step 4: Run it and see it pass**
Run: `flutter test test/core/dictation/dictation_platform_config_test.dart`
Expected: PASS (4).

- [ ] **Step 5: Write the failing SQL contract** `supabase/tests/dictation_flag_contracts.sql` in the `planning_todos_reminders_schema_contracts.sql` style (`pg_temp.want`, `pg_temp.as_user`, UUID prefix `4d4d0000-…`, one user `+15558830001`, `BEGIN … ROLLBACK`). It checks:
  - D1: `public.feature_flag_on('dictation') = true`
  - D2: as that user (authenticated), `SELECT enabled FROM public.feature_flags WHERE key = 'dictation'` returns `true` (the client read path)

  End with `\echo 'dictation flag contracts: PASS'`.

- [ ] **Step 6: Run it and see it fail**
Run: `psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/dictation_flag_contracts.sql`
Expected: FAIL `CONTRACT VIOLATED: D1 …`.

- [ ] **Step 7: Write the migration** `20261203300000_dictation_flag.sql`: a header comment naming this plan; `BEGIN; INSERT INTO public.feature_flags (key, enabled) VALUES ('dictation', true) ON CONFLICT (key) DO NOTHING; COMMIT;`. Apply it, run the contract, and apply the migration a second time (no error).
Run: `psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/migrations/20261203300000_dictation_flag.sql && psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/dictation_flag_contracts.sql`
Expected: `dictation flag contracts: PASS`.

- [ ] **Step 8: Write the failing flag test** `dictation_flag_test.dart`:
  - `an unreadable flag is off`: a bare `ProviderContainer()` (no Supabase initialised) → `await container.read(dictationEnabledProvider.future)` is `false`, with no throw.
  - `the flag is refreshed on resume`: `refreshedFlagProviders` contains `dictationEnabledProvider`.

- [ ] **Step 9: Implement** `dictation_config.dart` (Table C, a doc comment per constant), `dictation_providers.dart` (`kDictationFlag`, `dictationEnabledProvider`), and the one entry in `refreshedFlagProviders` (comment `// Dictation (plan 2026-12-03).`). Run `flutter test test/core/dictation`. Expected: PASS.

- [ ] **Step 10: Commit (only if the owner asks)**
```bash
git add pubspec.yaml pubspec.lock ios/Runner/Info.plist ios/Podfile android/app/src/main/AndroidManifest.xml supabase/migrations/20261203300000_dictation_flag.sql supabase/tests/dictation_flag_contracts.sql lib/core/dictation lib/app/feature_flag_refresher.dart test/core/dictation
git commit -m "feat(dictation): speech_to_text 7.4.0, platform permissions and the dictation flag"
```

### Task 2: The text merge (pure) and its property tests

**Files:**
- Create: `lib/core/dictation/dictation_merge.dart`
- Test: `test/core/dictation/dictation_merge_test.dart`, `test/core/dictation/dictation_merge_property_test.dart`

**Interfaces:**
- Produces (exact signatures; behaviour per Scoping A):
```dart
@immutable class DictationAnchor {
  const DictationAnchor(this.start, this.end);
  factory DictationAnchor.fromSelection(TextSelection selection, int textLength);
  final int start; final int end;
  bool get isCollapsed;
}
@immutable class DictationInsertion { const DictationInsertion(this.text, {this.truncated = false}); final String text; final bool truncated; }
@immutable class DictationCommitResult { const DictationCommitResult(this.value, this.inserted, {this.truncated = false}); final TextEditingValue value; final TextRange inserted; final bool truncated; }
const Map<String, Set<String>> kDictationLowercaseStarters; // Scoping A table
String dictationCleanWords(String raw);
DictationInsertion dictationInsertion(String text, DictationAnchor anchor, String words, {required String languageCode, int? maxCodePoints});
({int start, int oldEnd, int newEnd}) dictationDiff(String oldText, String newText, {int? caretHint});
DictationAnchor dictationRebase(DictationAnchor anchor, String oldText, String newText, {int? caretHint});
int dictationMapPosition(int position, DictationAnchor anchor, int insertedLength);
class DictationTextSession {
  DictationTextSession.begin(TextEditingValue value, {required String languageCode, int? maxCodePoints});
  TextEditingValue get value;      // the model
  DictationAnchor get anchor;
  String get preview;
  String get paintedText;
  bool get userEdited;
  TextEditingValue partial(String words);
  DictationCommitResult commit(String words, {required bool interrupted, TextSelection? userSelection, bool selectionOnly = false});
  void userEditedTo(TextEditingValue oldValue, TextEditingValue newValue);
  bool reanchor(TextSelection selection); // false (no change) when preview is non-empty
  TextEditingValue discard();
}
```

- [ ] **Step 1: Write the failing example tests** `dictation_merge_test.dart`. Table-driven `ins(text, a, b, words, {lang = 'en', max})` → `dictationInsertion(...).text`:
```dart
expect(ins('', 0, 0, 'buy milk'), 'Buy milk');                         // empty field: sentence start
expect(ins('Shopping.', 9, 9, 'buy milk'), ' Buy milk');               // after a full stop
expect(ins('Buy milk', 8, 8, 'And eggs'), ' and eggs');                // mid-sentence starter lowercased
expect(ins('Ask', 3, 3, 'Paris about it'), ' Paris about it');         // proper noun kept
expect(ins('Ich habe', 8, 8, 'Brot gekauft', lang: 'de'), ' Brot gekauft'); // German noun kept
expect(ins('Ich habe', 8, 8, 'Und dann', lang: 'de'), ' und dann');
expect(ins('Buy  eggs', 4, 4, 'milk'), 'milk ');                       // after a space: no lead; before a space: none
expect(ins('Buy eggs', 4, 4, 'milk'), 'milk ');                        // trailing space before a letter
expect(ins('Buy (', 5, 5, 'milk'), 'milk');                            // after an opener: no lead
expect(ins('Done', 4, 4, ', thanks'), ', thanks');                     // punctuation first: no lead
expect(ins('Buy milk and bread', 9, 12, 'or'), 'or');                  // selection replaced; spaces already there
expect(ins('Line one\n', 9, 9, 'two'), 'Two');                         // after a newline: capital
expect(ins('a\u0007b', 3, 3, 'x\ty\u0000z'), ' x y z');                // controls cleaned
expect(ins('Hi', 2, 2, '   '), '');                                    // blank words: nothing
final cut = dictationInsertion('12345678', const DictationAnchor(8, 8), 'one two three', languageCode: 'en', maxCodePoints: 16);
expect(cut.text, ' one two'); expect(cut.truncated, isTrue);           // whole words only
final none = dictationInsertion('1234567890', const DictationAnchor(10, 10), 'longword', languageCode: 'en', maxCodePoints: 12);
expect(none.text, ''); expect(none.truncated, isTrue);
expect(dictationInsertion('👍', const DictationAnchor(2, 2), '👍👍', languageCode: 'en', maxCodePoints: 3).text, ''); // code points, not UTF-16; ' 👍👍' needs 3 more, only 2 free
```
Session tests:
  - `partial never changes the model text`
  - `first partial over a selection collapses the caret to its start; discard restores text and selection`
  - `commit replaces the selection and puts the caret after the words`
  - `typing at the anchor goes before the words` (begin at 4 in `'Buy eggs'`; partial `'milk'`; `userEditedTo` with `'Buy xeggs'` caret 5; `commit('milk', interrupted: true, userSelection: collapsed 5)` → text `'Buy xmilk eggs'`, caret 5)
  - `a selection-only tap commits what is painted and keeps the tapped offset` (`paintedText` equals the committed text; the selection is passed through)
  - `an edit inside the selection being replaced cancels the replacement` (anchor collapses; the selected text is not deleted)
  - `reanchor works only before any words`
  - `discard after a user edit changes nothing`

- [ ] **Step 2: Run and see it fail**
Run: `flutter test test/core/dictation/dictation_merge_test.dart`
Expected: FAIL (`dictation_merge.dart` not found).

- [ ] **Step 3: Implement `dictation_merge.dart`** exactly per Scoping A (a new file, so `dart format` is allowed). The budget loop re-runs steps 5–6 of `dictationInsertion` after each word is dropped. `dictationDiff` caps the prefix at the caret hint before taking the suffix.

- [ ] **Step 4: Run and see it pass.** Same command. Expected: PASS.

- [ ] **Step 5: Write the property test** `dictation_merge_property_test.dart`. The harness keeps `List<({int id, String ch, bool user})> chars` mirroring `session.value.text`, a `Set<int> beginSelectionIds`, and `Random(20261204)`. 500 runs × up to 40 events. Each run starts from a random text (0–60 chars drawn from `'ab cd.\n,é👍'`) and a random selection. Events:
  - `partial(randomWords)`, `final(randomWords)` (commit, not interrupted)
  - `type(pos, str)` → `userEditedTo` then commit (interrupted) and end
  - `delete(range)` → same
  - `tapSelect(offset in painted space)` → `commit(selectionOnly: true)` when the preview is non-empty, else `reanchor`
  - `error` → `discard()`
  - `begin` again after a session ends

  After each event assert X1–X7 from Scoping A. X1: compute the removed ids by diffing the harness's chars against the result; `removed ⊆ beginSelectionIds \ touchedIds` for commits; for each user-typed id, `count == 1` unless user-deleted. Print the seed and run index in every `reason:`.

- [ ] **Step 6: Run the property test**
Run: `flutter test test/core/dictation/dictation_merge_property_test.dart`
Expected: PASS (500 runs).

- [ ] **Step 7: Mutation checks** (revert each one; record them in the Phase 1 ledger):
  - (a) drop the "insertion exactly at `a` moves after" rule → `typing at the anchor goes before the words` and X1 fail
  - (b) commit without restoring the user's caret mapping → X3 fails
  - (c) `discard()` always returns `value0` → X4 fails
  - (d) budget counted in UTF-16 units → the 👍 case fails

- [ ] **Step 8: Commit (only if the owner asks)**
```bash
git add lib/core/dictation/dictation_merge.dart test/core/dictation/dictation_merge_test.dart test/core/dictation/dictation_merge_property_test.dart
git commit -m "feat(dictation): text merge with property tests"
```

### Task 3: The session state machine (pure) and its property tests

**Files:**
- Create: `lib/core/dictation/dictation_machine.dart`
- Test: `test/core/dictation/dictation_machine_test.dart`, `test/core/dictation/dictation_machine_property_test.dart`

**Interfaces:**
- Produces: `DictationPhase`, `DictationStopReason`, `DictationPrepareOutcome`, `DictationErrorKind { noSpeech, network, busy, audio, permission, languageUnavailable, onDeviceUnavailable, unknown }`, `DictationMessage { needsPermission, needsPermissionInSettings, unavailable, noSpeech, network, busy, voiceMessageRecording, full, languageUnavailable, offlineUnavailable }`, `DictationCue { started, stopped }`, the sealed `DictationEvent` and `DictationEffect` classes named in Scoping B (value equality via `Equatable`), `@immutable class DictationState { phase, targetId, session, partial; static const idle = ...; }`, and:
```dart
abstract final class DictationMachine {
  static ({DictationState state, List<DictationEffect> effects}) reduce(DictationState state, DictationEvent event);
}
```

- [ ] **Step 1: Write the failing example tests**: one `test()` per row of the Scoping B table, named after the row (e.g. `listening + KeepWords commits the partial and cancels`), asserting the exact `effects` list and the next state. Also:
  - `preparing ignores focus loss (the permission dialog takes focus)`
  - `a stale Final is ignored`
  - `switching fields keeps the first field's words, then starts the second`

- [ ] **Step 2: Run and see it fail.** `flutter test test/core/dictation/dictation_machine_test.dart` → FAIL (file missing).

- [ ] **Step 3: Implement `DictationMachine.reduce`** as a `switch` on `(state.phase, event)`, exactly the table. The stale-event guard comes first.

- [ ] **Step 4: Run and see it pass.**

- [ ] **Step 5: Write the property test.** `Random(20261203)`, 2 000 runs × up to 60 events drawn from all event kinds over targets `t1..t3`. Session numbers are `state.session`, `state.session - 1` or `state.session + 1`. Words come from a small pool, including `''` and `'  '`. Keep the full effect log and assert M1–M8 after each event (M8: replay the same seed and compare logs). Each `reason:` names the seed and step.

- [ ] **Step 6: Run it.** `flutter test test/core/dictation/dictation_machine_property_test.dart` → PASS.

- [ ] **Step 7: Mutation checks:**
  - (a) remove the stale guard → M4 fails
  - (b) `KeepWords` in listening without `CancelListening` → M5 fails
  - (c) emit `ReleaseMic` on switch and again at end → M6 fails
  - (d) `Final` with blank words and non-blank partial discards instead of committing → the row test fails

- [ ] **Step 8: Commit (only if the owner asks)** — `git add lib/core/dictation/dictation_machine.dart test/core/dictation/dictation_machine_*` and `git commit -m "feat(dictation): session state machine with property tests"`.

### Task 4: The service: interface, speech_to_text adapter, locale, level, permissions, device store, fakes, privacy guard

**Files:**
- Create: `lib/core/dictation/dictation_service.dart` (interface + events + `DictationStartException`)
- Create: `lib/core/dictation/speech_to_text_dictation_service.dart`
- Create: `lib/core/dictation/dictation_locale.dart`
- Create: `lib/core/dictation/dictation_level.dart`
- Create: `lib/core/dictation/dictation_permissions.dart`
- Create: `lib/core/dictation/dictation_device_store.dart`
- Modify: `lib/core/dictation/dictation_providers.dart` (providers listed below)
- Create (test support, shared by later tasks): `test/core/dictation/support/fake_dictation_service.dart`, `test/core/dictation/support/fake_dictation_permissions.dart`, `test/core/dictation/support/dictation_test_overrides.dart`
- Test: `test/core/dictation/speech_to_text_dictation_service_test.dart`, `test/core/dictation/dictation_locale_test.dart`, `test/core/dictation/dictation_level_test.dart`, `test/core/dictation/dictation_permissions_test.dart`, `test/architecture/dictation_privacy_test.dart`

**Interfaces:**
- Produces:
```dart
sealed class DictationServiceEvent {}
final class DictationStarted extends DictationServiceEvent {}
final class DictationWords extends DictationServiceEvent { DictationWords(this.words, {required this.isFinal}); final String words; final bool isFinal; }
final class DictationLevel extends DictationServiceEvent { DictationLevel(this.level); final double level; } // 0..1, already smoothed
final class DictationEnded extends DictationServiceEvent {}
final class DictationFailed extends DictationServiceEvent { DictationFailed(this.kind); final DictationErrorKind kind; }
class DictationStartException implements Exception { const DictationStartException(this.kind); final DictationErrorKind kind; @override String toString() => 'DictationStartException(${kind.name})'; }
abstract interface class DictationService {
  Stream<DictationServiceEvent> get events;
  Future<bool> initialize();                 // after permission; false = no recogniser on this phone
  Future<List<String>> localeIds();
  Future<String?> systemLocaleId();
  Future<void> listen({required String? localeId, required bool onDevice}); // throws DictationStartException
  Future<void> stop();
  Future<void> cancel();
}
String? resolveDictationLocale({required String appLanguage, required Locale deviceLocale, required List<String> available, String? systemLocaleId});
class DictationLevelMeter { DictationLevelMeter({required bool android}); double next(double raw); void reset(); }
enum DictationPermission { granted, askable, blocked, restricted }
abstract interface class DictationPermissions { Future<DictationPermission> status(); Future<DictationPermission> request(); Future<void> openSettings(); }
class PermissionHandlerDictationPermissions implements DictationPermissions { const PermissionHandlerDictationPermissions({this.isIOS}); final bool? isIOS; }
abstract interface class DictationDeviceStore { bool get unavailable; Future<void> markUnavailable(); }
class PrefsDictationDeviceStore implements DictationDeviceStore { PrefsDictationDeviceStore(this._prefs); static const key = 'attune.dictation.unavailable.v1'; }
// dictation_providers.dart additions:
final dictationServiceProvider = Provider<DictationService>((ref) => SpeechToTextDictationService());
final dictationPermissionsProvider = Provider<DictationPermissions>((ref) => const PermissionHandlerDictationPermissions());
final dictationDeviceStoreProvider = Provider<DictationDeviceStore>((ref) => PrefsDictationDeviceStore(ref.watch(sharedPreferencesProvider)));
final dictationLanguageCodeProvider = Provider<String>((ref) => ref.watch(localeNotifierProvider).code);
```
- Behaviour pinned here:
  - **Adapter.** It takes `SpeechToText? speech` (default `SpeechToText()`; tests pass `SpeechToText.withMethodChannel()` with a fake `SpeechToTextPlatform.instance`).
    - `initialize` calls `speech.initialize(onError:, onStatus:, debugLogging: false, finalTimeout: kDictationFinalTimeout)` and is cached. `localeIds()` and `systemLocaleId()` are cached per process.
    - `listen` uses `SpeechListenOptions(partialResults: true, onDevice: onDevice, listenMode: ListenMode.dictation, cancelOnError: true, autoPunctuation: true, enableHapticFeedback: true, pauseFor: kDictationPauseFor, listenFor: kDictationListenFor, localeId: localeId)` and resets the level meter.
    - A `ListenFailedException` whose message contains `on device` (case-insensitive) → `DictationStartException(onDeviceUnavailable)`; any other exception → `busy`.
    - Results → `DictationWords(result.recognizedWords, isFinal: result.finalResult)`.
    - Status `listening` → `DictationStarted`; status `done`, `doneNoResult` or `notListening` → `DictationEnded`.
  - **Error map:**
    - `error_no_match`, `error_speech_timeout` → noSpeech
    - `error_network`, `error_network_timeout`, `error_server`, `error_server_disconnected`, `error_too_many_requests` → network
    - `error_busy`, `error_client` → busy
    - `error_audio_error` → audio
    - `error_permission`, `error_insufficient_permissions` → permission
    - `error_language_not_supported`, `error_language_unavailable` → languageUnavailable
    - anything else → unknown
  - **Locale** (`resolveDictationLocale`): ids are compared with `-` treated as `_`, the language lowercased and the region uppercased, and the platform's original id is returned. Order of preference:
    1. same language as `appLanguage` and the device's region
    2. same language and the default region `{en: US, es: ES, fr: FR, de: DE, it: IT, pt: BR}`
    3. same language, first by sorted id
    4. `systemLocaleId` if it is in `available`
    5. `null` (the platform default)
  - **Level** (`DictationLevelMeter.next`): Android maps rmsdB `[-2, 10]` and iOS maps dB `[-50, 0]` to `[0, 1]`, clamped. Smoothing: rising `prev + 0.6·(x−prev)`, falling `prev + 0.15·(x−prev)`.
  - **Permissions:**
    - iOS combines `Permission.microphone` and `Permission.speech`; Android uses `Permission.microphone` only.
    - Mapping: any `restricted` → restricted; all granted → granted; any `permanentlyDenied` → blocked; anything else → askable.
    - `request()` asks in sequence (microphone first) and maps the result the same way. `openSettings()` calls `openAppSettings()`.

- [ ] **Step 1: Write the failing tests:**
  - **Locale** (`dictation_locale_test.dart`), table-driven:
    - app `pt`, device `pt_BR`, available `['pt-PT','pt-BR','en-US']` → `'pt-BR'`
    - app `pt`, device `en_GB`, available `['pt-PT','pt-BR']` → `'pt-BR'`
    - app `de`, device `de_AT`, available `['de-DE','de-AT']` → `'de-AT'`
    - app `it`, available `['en-US']`, system `'en-US'` → `'en-US'`
    - app `fr`, available `[]` → `null`
    - Android ids `'fr_FR'` work the same.
  - **Level:** monotonic in raw; bounded; reset to 0; a falling input decays over ≥ 3 steps.
  - **Adapter** (`speech_to_text_dictation_service_test.dart`): a `_FakePlatform extends SpeechToTextPlatform with MockPlatformInterfaceMixin` records `listen` options and lets the test call `onTextRecognition`/`onError`/`onStatus`/`onSoundLevel`. Tests:
    - `listen asks for on-device dictation with partials, punctuation and the timeouts` (options asserted field by field)
    - `results become words events, final flagged`
    - `every platform error string maps to its kind` (the table above)
    - `an on-device refusal throws onDeviceUnavailable` (the fake's `listen` throws `PlatformException(code: 'onDeviceError', message: 'on device recognition is not supported on this device')`)
    - `debug logging is off` (the fake's `initialize` receives `debugLogging: false`)
  - **Permissions:** with `permission_handler_platform_interface`'s mock (the repo's existing pattern in `test/features/chat/voice_record_gesture_test.dart`), the four mappings on iOS and on Android.
  - **Privacy guard** (`test/architecture/dictation_privacy_test.dart`): every `.dart` under `lib/core/dictation/` contains none of `print(`, `debugPrint(`, `log(`, `Sentry`, `http.`, `package:http`, `dio`; `speech_to_text_dictation_service.dart` contains `debugLogging: false`.

- [ ] **Step 2: Run and see them fail.** `flutter test test/core/dictation test/architecture/dictation_privacy_test.dart` → FAIL (files missing).

- [ ] **Step 3: Implement** the six files and the providers. Write the fakes:
  - `FakeDictationService`: a `StreamController.broadcast()` of events; `emitWords(String, {bool isFinal = false})`, `emitStarted()`, `emitLevel(double)`, `emitEnded()`, `emitFailed(kind)`; records `listenCalls` (`localeId`, `onDevice`), `stopCalls`, `cancelCalls`; `initializeResult`, `listenThrows` queue, `locales`.
  - `FakeDictationPermissions(status, {requestResult})`: records `requests` and `settingsOpened`.
  - `MemoryDictationDeviceStore`.
  - `dictationTestOverrides(FakeDictationService s, {bool flag = true, DictationPermissions? permissions, String language = 'en', FakeHaptics? haptics, MicrophoneClaim? claim})` → `List<Override>` overriding `dictationEnabledProvider`, `dictationServiceProvider`, `dictationPermissionsProvider`, `dictationDeviceStoreProvider`, `dictationLanguageCodeProvider`, `hapticsProvider`, `microphoneClaimProvider` (Task 5). Until Task 5 lands, leave the claim line commented with `// Task 5`.

- [ ] **Step 4: Run and see them pass.** Same command. Expected: PASS.

- [ ] **Step 5: Mutation checks:**
  - (a) map `error_no_match` → busy → the map test fails
  - (b) locale step 2 skipped → the `pt-BR` with device `en_GB` case fails
  - (c) add a `debugPrint(words)` in the adapter → the privacy guard fails

- [ ] **Step 6: Commit (only if the owner asks)** — `git add lib/core/dictation test/core/dictation test/architecture/dictation_privacy_test.dart` and `git commit -m "feat(dictation): service interface, speech_to_text adapter, locale, level, permissions"`.

### Task 5: One microphone at a time (dictation vs chat voice messages)

**Files:**
- Create: `lib/core/services/media/microphone_claim.dart`
- Modify: `lib/core/services/media/voice_recorder_service.dart` (constructor, `start`, `_performStop`, `cancel`, `dispose`: claim/release lines only)
- Modify: `lib/core/dictation/dictation_providers.dart` (`microphoneClaimProvider`), `test/core/dictation/support/dictation_test_overrides.dart` (un-comment)
- Test: `test/core/services/media/microphone_claim_test.dart`

**Interfaces:**
- Produces:
```dart
enum MicrophoneUse { voiceMessage, dictation }
class MicrophoneClaim {
  MicrophoneClaim();
  static final MicrophoneClaim instance = MicrophoneClaim();
  MicrophoneUse? get holder;
  /// False while a voice message holds the microphone.
  bool tryClaimForDictation(Future<void> Function() onYield);
  /// A voice message takes the microphone: a dictation holding it yields first (awaited).
  Future<void> claimForVoiceMessage();
  void release(MicrophoneUse use); // idempotent; only releases if [use] is the holder
}
final microphoneClaimProvider = Provider<MicrophoneClaim>((ref) => MicrophoneClaim.instance);
```
- `VoiceRecorderService({AudioRecorder? recorder, MicrophoneClaim? claim})` (default `MicrophoneClaim.instance`):
  - `start()`: first line `await _claim.claimForVoiceMessage();`; on `recording_start_failed`, release before throwing
  - `_performStop()`, `cancel()` and `dispose()`: `_claim.release(MicrophoneUse.voiceMessage)`

  Behaviour and every existing test stay unchanged.

- [ ] **Step 1: Write the failing test** `microphone_claim_test.dart`:
  - `dictation is refused while a voice message holds the microphone`
  - `a voice message makes dictation yield first and waits for it` (the `onYield` completer is awaited before `claimForVoiceMessage` completes)
  - `release is idempotent and only by the holder`
  - `the voice recorder releases on stop, cancel and dispose`: `VoiceRecorderService(recorder: fakeRecorder, claim: c)` with `debugSeedActiveRecording`, then `stop()` → `c.holder == null`; the same for `cancel()` and for `dispose()` after a claim made via `c.claimForVoiceMessage()`.

- [ ] **Step 2: Run and see it fail.** `flutter test test/core/services/media/microphone_claim_test.dart` → FAIL.

- [ ] **Step 3: Implement** `microphone_claim.dart` (new file) and the four voice-recorder lines by hand (no formatting of `voice_recorder_service.dart`). Add a header comment above the claim line: `// One microphone at a time (dictation plan 2026-12-03, Decision 8): speech_to_text's iOS stop deactivates the shared audio session and would cut a voice message.`

- [ ] **Step 4: Run the claim test and every existing recorder and voice test**
Run: `flutter test test/core/services/media test/features/chat/voice_record_gesture_test.dart test/features/chat/voice_record_away_test.dart`
Expected: PASS, with the existing tests unchanged.

- [ ] **Step 5: Mutation check:** remove the release in `cancel()` → `the voice recorder releases on … cancel` fails.

- [ ] **Step 6: Commit (only if the owner asks)** — `git commit -m "feat(dictation): one microphone at a time with chat voice messages"`.

### Task 6: The session controller (runs the machine's effects)

**Files:**
- Create: `lib/core/dictation/dictation_session.dart`
- Test: `test/core/dictation/dictation_session_test.dart`

**Interfaces:**
- Consumes: Tasks 2–5.
- Produces:
```dart
abstract interface class DictationSessionHandle {
  String get languageCode;                 // the resolved recogniser locale's language
  void keepWords(DictationStopReason reason);
  void gone();
}
abstract interface class DictationTarget {
  String get dictationId;
  void dictationBegin(DictationSessionHandle handle);
  void dictationShowPartial(String words);
  DictationInsertion dictationCommit(String words, {required bool interrupted});
  void dictationDiscard();
  Future<void> dictationEnsureFocus();
}
@immutable class DictationUiState {
  const DictationUiState({required this.machine, this.message, this.messageTargetId, this.messageSerial = 0});
  final DictationState machine;
  final DictationMessage? message; final String? messageTargetId; final int messageSerial;
}
class DictationSessionController extends Notifier<DictationUiState> {
  ValueListenable<double> get level;
  Future<void> toggle(DictationTarget target, {required Future<bool> Function() explain});
  void keepWords(DictationTarget target, DictationStopReason reason);
  void targetGone(DictationTarget target);
}
final dictationSessionProvider = NotifierProvider<DictationSessionController, DictationUiState>(DictationSessionController.new);
final dictationMicShownProvider = Provider<bool>; // flag on && !deviceStore.unavailable && defaultTargetPlatform is iOS or Android
```
- How effects run:
  - **`Prepare(s, t)`** (one async routine, its result sent as `Prepared(s, outcome)`):
    1. `permissions.status()`: blocked → needsSettings; restricted → mark unavailable + unavailable; askable → `await explain()` (false → declined), then `request()` (blocked → needsSettings, askable → needsPermission).
    2. `claim.tryClaimForDictation(() async => keepWords(t, voiceMessage))` false → voiceMessageBusy.
    3. `service.initialize()` false → `deviceStore.markUnavailable()` → unavailable.
    4. Resolve the locale (`dictationLanguageCodeProvider`, `PlatformDispatcher.instance.locale`, `localeIds()`, `systemLocaleId()`) → ready.
  - **`Listen(s)`:** `service.listen(localeId, onDevice: true)`. On `DictationStartException(onDeviceUnavailable)`: if `kDictationAllowPlatformFallback` → `cancel()`, remember `_noOnDevice.add(localeId)`, then `listen(onDevice: false)` once; else `Failed(s, onDeviceUnavailable)` (mapped to `offlineUnavailable`). A locale already in `_noOnDevice` listens with `onDevice: false` directly when the fallback is allowed. Any other exception → `Failed(s, kind)`.
  - **Timers:** start and finalise timers use `Timer` (`fakeAsync`-testable) and are cancelled on leaving the phase.
  - **Service events** are tagged with the session whose `Listen` ran last and wasn't cancelled. `DictationLevel` goes to `level` only.
  - **Target effects:** `ShowPartial`, `Commit` and `Discard` call the target synchronously. A commit result with `truncated` → `Message(t, full)`.
  - **`Feedback`** → `ref.read(hapticsProvider).light()`. Announcements are the mic button's job (Task 8).
  - **`ReleaseMic`** → `claim.release(MicrophoneUse.dictation)`.
  - **Lifecycle:** an `AppLifecycleListener` created in `build()` (disposed via `ref.onDispose`). `hidden` or `paused` → `keepWords(current, appHidden)`. `inactive` alone is ignored (the first-use system alert).
  - **Messages:** `Message` effects set `message`, `messageTargetId` and `messageSerial + 1`.

- [ ] **Step 1: Write the failing tests** (`ProviderContainer(overrides: dictationTestOverrides(fake, ...))`, a `_Target` fake recording calls, `fakeAsync` where timed):
  - `first tap: explains, asks, then listens in the app's language` (askable → explain → request granted → `listenCalls.single` `('en-US', true)`)
  - `not now: nothing is asked and the field is unchanged` (explain false → no request, `dictationDiscard` once, no message)
  - `blocked: a calm message with settings` (message `needsPermissionInSettings`, no listen)
  - `restricted: the mic goes away for good` (`deviceStore.unavailable` true; `dictationMicShownProvider` false)
  - `no recogniser: the mic goes away for good`
  - `partials show, the final commits once, haptics on start and stop`
  - `silence: the platform ends with a final`
  - `tap again: waits for the final, then commits`
  - `finalise watchdog commits the last words after 2 s`
  - `start watchdog: busy after 5 s with no listening`
  - `no speech: a calm message, field unchanged`
  - `network error mid-way: field unchanged, calm message`
  - `on-device unavailable: one platform retry when allowed`
  - `on-device unavailable: no retry when not allowed` (run with an injected `allowPlatformFallback: false`, a `@visibleForTesting` constructor field)
  - `a second field stops the first and keeps its words`
  - `a voice message in progress refuses dictation`
  - `a voice message starting makes dictation keep its words and stop first`
  - `the app going to the background keeps the words; inactive alone does not`
  - `a gone target cancels without committing into it`
  - `stale results after a stop never reach a field`

- [ ] **Step 2: Run and see them fail.** `flutter test test/core/dictation/dictation_session_test.dart` → FAIL.

- [ ] **Step 3: Implement `dictation_session.dart`.**

- [ ] **Step 4: Run and see them pass.**

- [ ] **Step 5: Mutation checks:**
  - (a) treat `inactive` as away → the lifecycle test fails
  - (b) no `_noOnDevice` memory → `on-device unavailable: one platform retry` sees 3 listens on the second session and fails
  - (c) the commit doesn't check `truncated` → the `full` message test (added in this task: `a commit that didn't fit says so`) fails

- [ ] **Step 6: Commit (only if the owner asks)** — `git commit -m "feat(dictation): app-wide session controller"`.

### Task 7: `DictationTextEditingController` (provisional painting, user edits, settle)

**Files:**
- Create: `lib/core/dictation/dictation_text_controller.dart`
- Test: `test/core/dictation/dictation_text_controller_test.dart`

**Interfaces:**
- Consumes: `DictationTextSession` (Task 2), `DictationTarget`/`DictationSessionHandle` (Task 6).
- Produces:
```dart
class DictationTextEditingController extends TextEditingController implements DictationTarget {
  DictationTextEditingController({super.text, this.maxCodePoints});
  final int? maxCodePoints;
  ValueChanged<String>? onDictationCommitted;     // AppTextFormField forwards it as onChanged
  FocusNode? dictationFocusNode;                  // set by the host; used by dictationEnsureFocus
  bool get isDictating;
  String get dictationPreview;
  TextRange? get settlingRange; double get settleProgress;
  void setSettleProgress(double t);               // driven by the mic button (Task 8)
  void keepDictatedWords([DictationStopReason reason = DictationStopReason.focusLost]);
  void onTapOutsideWhileDictating(PointerDownEvent event);
  String? hintWhileDictating(String? hint);       // null while a preview shows (the hint would overlap it)
}
```
- Behaviour:
  - `buildTextSpan`: with a non-empty preview, returns `TextSpan(style: style, children: [before, TextSpan(text: preview, style: style?.copyWith(color: (style.color ?? DefaultTextStyle.of(context).style.color)!.withValues(alpha: kDictationProvisionalAlpha))), after])`, with composing ignored. With a `settlingRange`, that range's alpha is `lerpDouble(kDictationProvisionalAlpha, 1, settleProgress)`. Otherwise `super.buildTextSpan`.
  - Preview changes call `notifyListeners()` without changing `value`.
  - `set value`:
    - own changes (`_own`) pass through
    - while dictating, a text change → `_session.userEditedTo(old, new)` then `handle.keepWords(userEdited)` (the commit lands through `dictationCommit(interrupted: true)`, which sets the value once)
    - a selection-only change with a non-empty preview → `handle.keepWords(tappedInside)` (the commit with `selectionOnly: true` keeps the tapped selection)
    - a selection-only change with an empty preview → `reanchor`
    - composing-only changes pass through
  - Any user text change cancels a settle.
  - `dictationCommit` sets the value, starts the settle (`settlingRange = inserted`, progress 0) and calls `onDictationCommitted?.call(text)`.
  - `dispose()` while dictating → `handle.gone()`.

- [ ] **Step 1: Write the failing widget tests** (a plain `TextField(controller: c)` in `MaterialApp`, driven through a `_FakeHandle`):
  - `partial words are painted lighter and are not in text` (find the `EditableText`'s built span: three children, middle alpha 0.5; `c.text` unchanged)
  - `tap after the provisional words commits them and places the caret where tapped` (`tester.tapAt` at the end of the painted line → `c.text == painted`, caret at the end, handle saw `keepWords(tappedInside)`)
  - `typing while words show puts the typed text before them and ends the session` (`tester.enterText` path via `c.value = …` with `TextEditingValue` as the IME would send)
  - `one undo removes the dictated words` (`TextField(undoController: u)`, `pump(600ms)`, commit, `u.undo()` → the pre-commit text)
  - `settle: the words fade from 0.5 to full`
  - `discard after an error leaves text and selection exactly as before`
  - `the hint hides while words show`
  - `no exceptions with a preview at the start, middle and end of a 3-line field`: taps at 12 points; `tester.takeException()` is null every time (the risk-reduction test for painting text longer than the model)

- [ ] **Step 2: Run and see them fail.** `flutter test test/core/dictation/dictation_text_controller_test.dart` → FAIL.

- [ ] **Step 3: Implement.**

- [ ] **Step 4: Run and see them pass.**

- [ ] **Step 5: Mutation checks:**
  - (a) put the preview into `value` → `partial words … are not in text` fails
  - (b) the selection-only path without commit → the tap test fails (wrong caret)

- [ ] **Step 6: Commit (only if the owner asks)** — `git commit -m "feat(dictation): text controller with provisional painting"`.

### Task 8: `DictationMicButton`, the message bubble, the first-use dialog, l10n and motion tokens

**Files:**
- Create: `lib/core/dictation/widgets/dictation_mic_button.dart`
- Create: `lib/core/dictation/widgets/dictation_message_bubble.dart`
- Modify: `lib/core/ui/motion/motion_tokens.dart` (three tokens appended; Scoping C)
- Modify: `lib/i10n/app_en.arb` (keys below), then regenerate with the gen-l10n command in Global Constraints
- Test: `test/core/dictation/dictation_mic_button_test.dart`

**Interfaces:**
- Consumes: Task 6 (`dictationSessionProvider`, `DictationTarget`), Task 7 (settle driver).
- Produces:
```dart
class DictationMicButton extends ConsumerStatefulWidget {
  const DictationMicButton({super.key, required this.target, this.enabled = true});
  final DictationTarget target;
  final bool enabled;
}
String dictationMessageText(AppLocalizations l, DictationMessage m);
```
- l10n keys (en text exact; each with an `@` description `"Dictation (plan 2026-12-03)…"`):

| key | en |
|---|---|
| `dictation_dictate` | Dictate |
| `dictation_stop` | Stop dictating |
| `dictation_listening` | Listening |
| `dictation_stopped` | Stopped dictating |
| `dictation_permissionTitle` | Talk instead of typing |
| `dictation_permissionBody` | Attune turns what you say into text, right where you're writing. It listens only while the mic is on and doesn't record or keep anything you say. Your phone does the listening, on the phone itself where it can. |
| `dictation_permissionContinue` | Continue |
| `dictation_permissionNotNow` | Not now |
| `dictation_needsPermission` | Dictation needs the microphone. Tap the mic again when you're ready. |
| `dictation_needsPermissionInSettings` | Dictation needs the microphone and speech recognition. You can turn them on in Settings. |
| `dictation_openSettings` | Open settings |
| `dictation_unavailable` | Dictation isn't available on this phone. |
| `dictation_noSpeech` | Didn't catch that. Try again when you're ready. |
| `dictation_network` | Dictation isn't available right now. Your text is as you left it. |
| `dictation_busy` | Your phone's speech service is busy. Try again in a moment. |
| `dictation_voiceMessageRecording` | Finish your voice message first. |
| `dictation_full` | That's as much as fits here. |
| `dictation_languageUnavailable` | Dictation isn't available in this language on this phone. |
| `dictation_offlineUnavailable` | Dictation needs your phone's offline speech for this language. |

- Visuals and behaviour:
  - **Size:** `SizedBox.square(dimension: 48)`.
  - **idle:** `Icons.mic_none_rounded`, `onSurfaceVariant`.
  - **preparing:** `Icons.mic_rounded` with a 2dp `CircularProgressIndicator` ring, primary at 0.6. Shown on the tap frame, before any await.
  - **listening / finalising:** `Icons.stop_rounded` on a `primaryContainer` circle (36dp). Behind it, a level ring (`CustomPaint`) with radius `18 + 6·level` dp in primary at 0.24 alpha, animated by a `TweenAnimationBuilder` over `kDictationLevelResponse`. In finalising the ring fades to 0.
  - **Morph:** `IconCrossfade` keyed by phase.
  - **Reduce motion** (`reduceMotionOf`): the ring is static at radius 20, there's no crossfade, and settle is set to 1 at once.
  - **Accessibility:** `Tooltip` and `Semantics(button: true, label:)` = `dictation_stop` while active, else `dictation_dictate`. On `Feedback`-driven phase changes for this target it calls `SemanticsService.announce(l.dictation_listening / dictation_stopped, Directionality.of(context))`.
  - **Tap:** `ref.read(dictationSessionProvider.notifier).toggle(target, explain: () => ConfirmationDialog.show(context: context, type: ConfirmationType.info, title: l.dictation_permissionTitle, message: l.dictation_permissionBody, confirmText: l.dictation_permissionContinue, cancelText: l.dictation_permissionNotNow))`.
  - **Settle:** an `AnimationController(duration: kDictationSettleDuration)` drives `target.setSettleProgress` when the target is a `DictationTextEditingController`.
  - **Message bubble:** an `OverlayPortal` + `CompositedTransformFollower` above the mic, shown when `message` targets this mic (`messageSerial` changes). Its surface is `surfaceContainerHigh`, radius 12, max width 280, `onSurface` text, wrapping at 200%. For `needsPermissionInSettings` it adds a `PillTextButton(label: l.dictation_openSettings, onPressed: permissions.openSettings)`. It has `Semantics(liveRegion: true)` and hides after `kDictationMessageHold` or on any tap. There is no error colour anywhere.

- [ ] **Step 1: Write the failing tests** (`ProviderScope(overrides: dictationTestOverrides(...))`, `appLocalizationsDelegates`):
  - `idle: a 48dp button named Dictate` (`tester.getSize == Size(48, 48)`, `find.bySemanticsLabel('Dictate')`, `meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline`)
  - `tap: preparing shows on the same frame` (`pump()` with no settle → the progress ring is found)
  - `listening: stop glyph, named Stop dictating, the level moves the ring`
  - `start and stop are announced` (`tester.binding.defaultBinaryMessenger` captures `SemanticsService.announce`: the existing repo pattern in `test/features/chat/...`, otherwise `debugSemanticsAnnounce` via `TestSemanticsAnnouncer`)
  - `first tap shows the calm explanation; Not now asks nothing`
  - `blocked: the message offers Open settings` (tap → `settingsOpened == 1`)
  - `messages use onSurface, never the error colour`
  - `reduce motion: no ring motion, settle instant` (`MediaQuery(data: …disableAnimations: true)`)
  - `the message wraps at 200% text without overflow`

- [ ] **Step 2: Run and see them fail.** `flutter test test/core/dictation/dictation_mic_button_test.dart` → FAIL.

- [ ] **Step 3: Implement**: append the arb keys by hand at the end of `app_en.arb` (comma on the previous last entry), run the gen-l10n command, add the motion tokens (no formatting of `motion_tokens.dart`), and write the two widget files.

- [ ] **Step 4: Run and see them pass.**

- [ ] **Step 5: Mutation check:** the message text coloured `colorScheme.error` → `messages use onSurface` fails.

- [ ] **Step 6: Commit (only if the owner asks)** — `git commit -m "feat(dictation): mic button, calm messages, first-use explanation"`.

### Task 9: `AppTextFormField(dictation: true)`

**Files:**
- Modify: `lib/core/widgets/app_text_form_field.dart` (one parameter; build and focus changes behind it)
- Test: `test/core/widgets/app_text_form_field_dictation_test.dart` (new file; the existing `app_text_form_field_test.dart` stays as is and must still pass)

**Interfaces:**
- Consumes: Tasks 6–8.
- Produces: `final bool dictation;` (default `false`, doc comment). Only when `true`:
  - `assert(controller == null || controller is DictationTextEditingController)`, `assert(!obscureText)`; an owned controller is a `DictationTextEditingController`
  - the field builds inside `Consumer` only when an `UncontrolledProviderScope` is above it (`context.getElementForInheritedWidgetOfExactType<UncontrolledProviderScope>() != null`); with no scope, or `dictationMicShownProvider` false, nothing changes and there is no suffix
  - suffix: `DictationMicButton(target: c, enabled: enabled && !readOnly)`, or `Row(mainAxisSize: min, [mic, widget.suffixIcon])` when the caller has one
  - `onTapOutside: c.isDictating ? c.onTapOutsideWhileDictating : null`
  - `onFieldSubmitted: (_) { c.keepDictatedWords(DictationStopReason.submitted); widget.onFieldSubmitted?.call(c.text); }`
  - `_onFocusChange` begins with `if (!_effectiveFocusNode.hasFocus) c.keepDictatedWords();`
  - `c.dictationFocusNode = _effectiveFocusNode`; `c.onDictationCommitted = _handleChanged`
  - `hintText: c.hintWhileDictating(widget.hintText)` (the field rebuilds on controller notifications through a `ListenableBuilder`)
  - single-line height is `max(_calculateHeight(), kMinInteractiveDimension)`

- [ ] **Step 1: Write the failing tests:**
  - `dictation off: identical to before` (any `TextEditingController`; no `DictationMicButton`, `decoration.suffixIcon` null, `onTapOutside` null)
  - `dictation on, flag off or no ProviderScope: no mic and no reserved space` (the `InputDecorator`'s width for the text equals the no-dictation case)
  - `dictation on: a mic named Dictate at the end; an existing suffix stays after it`
  - `final words land at the cursor and onChanged fires once with them`
  - `Save tapped mid-dictation saves the heard words` (Review Focus 1: `Column[AppTextFormField(dictation: true, controller: c), TextButton(onPressed: () => saved = c.text)]`; start, `emitWords('buy milk')`, tap the button → `saved == 'Buy milk'`, and `fake.cancelCalls == 1`)
  - `focus moving away keeps the heard words`
  - `Done gives onFieldSubmitted the text with the dictated words`
  - `a compact field grows to 48 only with dictation on` (`height: FormTokens.compactFieldHeight`)
  - `an owned controller supports dictation` (no `controller:` passed)

- [ ] **Step 2: Run and see them fail.** `flutter test test/core/widgets/app_text_form_field_dictation_test.dart` → FAIL.

- [ ] **Step 3: Implement** by hand (no `dart format` on `app_text_form_field.dart`).

- [ ] **Step 4: Run the new and all existing AppTextFormField users' tests**
Run: `flutter test test/core/widgets test/features/planning test/architecture/app_text_field_test.dart`
Expected: PASS, with existing tests unchanged.

- [ ] **Step 5: Mutation check:** drop the `onTapOutside` wiring → `Save tapped mid-dictation …` gets `''` and fails.

- [ ] **Step 6: Commit (only if the owner asks)** — `git commit -m "feat(dictation): AppTextFormField opt-in dictation"`.

### Task 10: `QuillDictationTarget` (run in the document, silent, stripped at save)

**Files:**
- Create: `lib/core/dictation/quill_dictation_target.dart`
- Test: `test/core/dictation/quill_dictation_target_test.dart`, `test/core/dictation/quill_dictation_property_test.dart`

**Interfaces:**
- Produces:
```dart
const kDictationProvisionalToken = 'dictation-provisional';
List<Map<String, dynamic>> stripDictationProvisional(List<dynamic> ops); // drops inserts whose attributes['color'] == token
class QuillDictationTarget implements DictationTarget {
  QuillDictationTarget({required QuillController controller, required FocusNode focusNode, required int Function() maxPlainChars});
  bool get isDictating; bool get hasRun;
  /// Commits the words heard so far now. True when text was added (the block marks itself dirty).
  bool keepWordsNow(DictationStopReason reason);
  void detach(); // removes hooks; keepWordsNow first if dictating
}
```
- Behaviour per Scoping A (Quill side):
  - `dictationBegin` chains `controller.onReplaceText` (calling any previous hook) and adds a controller listener.
  - The hook: not own and a run exists → `handle.keepWords(userEdited)`, then return the previous hook's answer (or `true`).
  - The listener: not own and `selection != _lastOwnSelection` → `hasRun ? keepWords(tappedInside) : reanchor`.
  - Any non-silent document change that is not ours while a run exists → `keepWords(userEdited)`.
  - The budget is `maxPlainChars() - (plainLength - selectionLength)`.

- [ ] **Step 1: Write the failing tests** (a bare `QuillController` with a `Document.fromJson` of `'Buy eggs\n'` with bold on `eggs`; a `_FakeHandle`):
  - `partials sit in the document as a provisional run, outside history` (`document.history.stack.undo.length` unchanged; `toDelta()` has the token)
  - `strip removes the run: what a save sends has no provisional words` (`deltaPlainText(sanitizeDelta(stripDictationProvisional(doc.toDelta().toJson())).ops)` is the begin text)
  - `commit is one undo step and keeps surrounding formatting` (commit → undo stack +1; `controller.undo()` → `'Buy eggs\n'` with `eggs` bold)
  - `replacing a selection: discard brings the selected words and their formatting back`
  - `typing while words show commits them first, then the typed text lands after them`
  - `a tap while words show commits them; before any words it only moves the anchor`
  - `detach with words showing keeps them`

- [ ] **Step 2: Write the property test**: 200 runs, `Random(20261205)`, the same event alphabet as Task 2 applied through `controller.replaceText` / `updateSelection`. Assert X1 (by plain text with id tracking via the harness), X2 (stripped plain text), X4, and history consistency: after the run, undoing everything returns the begin plain text exactly.

- [ ] **Step 3: Run both and see them fail.** `flutter test test/core/dictation/quill_dictation_target_test.dart test/core/dictation/quill_dictation_property_test.dart` → FAIL.

- [ ] **Step 4: Implement.**

- [ ] **Step 5: Run and see them pass.**

- [ ] **Step 6: Mutation checks:**
  - (a) the provisional compose without `history.ignoreChange` → `outside history` and the undo-to-begin property fail
  - (b) commit without the silent restore first → `commit is one undo step` fails (two steps)

- [ ] **Step 7: Commit (only if the owner asks)** — `git commit -m "feat(dictation): Quill target"`.

### Task 11: Text blocks and the ribbon (Planning and the journal share them)

**Files:**
- Modify: `lib/features/planning/presentation/widgets/note_text_block.dart` (load, focus, dispose, save paths, reload guard)
- Modify: `lib/features/planning/presentation/widgets/planning_doc_scope.dart` (`PlanningActiveText.dictation`)
- Modify: `lib/features/planning/presentation/widgets/planning_ribbon.dart` (trailing mic; pause Home/Insert while dictating)
- Modify: `lib/features/planning/presentation/widgets/planning_quill.dart` (the token's style)
- Test: `test/features/planning/planning_dictation_text_block_test.dart`

**Interfaces:**
- Consumes: Task 10 (`QuillDictationTarget`, `stripDictationProvisional`, `kDictationProvisionalToken`), Task 8 (`DictationMicButton`), Task 6 (`dictationSessionProvider`, `dictationMicShownProvider`).
- Produces: `PlanningActiveText({…, this.dictation})` with `final QuillDictationTarget? dictation;` (optional; existing constructions unchanged).
- Changes, each a minimal by-hand edit:
  - `note_text_block.dart`:
    - `_load` creates `_dictation = QuillDictationTarget(controller: c, focusNode: _focus, maxPlainChars: () => _saver.maxPlainChars)`. The changes listener becomes `(change) { if (change.source != ChangeSource.silent) _onTyped(); }`.
    - Both `activate` calls pass `dictation: _dictation`.
    - One private `_cleanDelta()` = `sanitizeDelta(stripDictationProvisional(_controller.document.toDelta().toJson()))` replaces the two raw `sanitizeDelta(_controller.document.toDelta().toJson())` calls (`_saveOnLeave`, `_saveOnce`).
    - `didUpdateWidget` adds `&& !_dictation.isDictating` to its reload condition.
    - `dispose` begins with `if (_dictation.isDictating && _dictation.keepWordsNow(DictationStopReason.routeLeft)) _dirty = true;` then `_dictation.detach();`.
    - `_useTheirs` and the reload path `detach()` the old target.
  - `planning_ribbon.dart`: the tab `Row` gains `const Spacer()` and, when a `Consumer` reads `dictationMicShownProvider` as true and `doc?.active?.dictation != null`, `DictationMicButton(target: doc!.active!.dictation!)`. While `dictationSessionProvider`'s `machine.targetId == active.dictation.dictationId`, the 56dp content is wrapped in `AbsorbPointer` + `AnimatedOpacity(opacity: 0.38, duration: reduceMotion ? Duration.zero : kSelectionDuration)`.
  - `planning_quill.dart` `customStyleBuilder`: `attribute.value == kDictationProvisionalToken` → `TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: kDictationProvisionalAlpha))` (checked before `planningTextTone`).

- [ ] **Step 1: Write the failing tests** (the `planning_document_test.dart` harness: `planningTestApp(g, _screen, overrides: dictationTestOverrides(fake))`):
  - `the ribbon shows the mic once text is active, and none with the flag off`
  - `provisional words are never sent`: focus the block; tap the ribbon mic; emit partials `'pick up'`, `'pick up flowers'` over 3 s of pumps → `g.callsTo('update_planning_block')` is empty; emit the final `'pick up flowers'`; pump 1.1 s → exactly one call, whose `delta` plain text ends `'Hello pick up flowers\n'` and whose JSON has no `dictation-provisional`
  - `Home and Insert are paused while dictating` (a tap on Insert does nothing; opacity 0.38)
  - `leaving the plan mid-dictation saves the heard words` (pop the route after a partial → the `update_planning_block` payload contains them)
  - `a newer version waits while dictating, then meets the conflict sheet` (Review Focus 3: rebuild with `version: 2` mid-session → text unchanged; after the final, the save returns a conflict → the sheet shows)
  - `one undo removes the dictated words` (Quill `controller.undo()` via the harness's `_controller(tester)`)

- [ ] **Step 2: Run and see them fail.** `flutter test test/features/planning/planning_dictation_text_block_test.dart` → FAIL.

- [ ] **Step 3: Implement** by hand (none of these four files is formatted). Check that nothing else produces silent changes: `grep -rn "ChangeSource.silent" lib` must list only `quill_dictation_target.dart`.

- [ ] **Step 4: Run the new test and every Planning and journal test**
Run: `flutter test test/features/planning test/features/reflection_journal`
Expected: PASS (the 3 healing `journal_list` goldens live elsewhere and are not touched).

- [ ] **Step 5: Mutation checks:**
  - (a) `_saveOnce` without the strip → `provisional words are never sent` fails
  - (b) no silent filter on the changes listener → the same test sees a save during partials

- [ ] **Step 6: Commit (only if the owner asks)** — `git commit -m "feat(dictation): text blocks and the ribbon mic"`.

## Checklist v3.1 evidence map (Phase 1)

| Item | Where it's proven (plan) |
|---|---|
| 1.1 / 2.18 Idempotency | M2, M4 (Task 3); `stale results after a stop never reach a field` (Task 6) |
| 1.2 Timeouts | `start watchdog …`, `finalise watchdog …` (Task 6, fakeAsync); adapter options test (Task 4) |
| 1.3 Degradation | `restricted …`, `no recogniser …`, `blocked …`, `dictation on, flag off or no ProviderScope …` (Tasks 6, 9) |
| 1.6 / 2.16 / 6.3 Concurrency | M1 (Task 3); `a second field stops the first …`, voice message tests (Tasks 5, 6) |
| 1.10 Rollback | X4 (Task 2); `discard brings the selected words …` (Task 10); `discard after an error …` (Task 7) |
| 1.11 / 4.4 Privacy | `dictation_privacy_test.dart`; `debug logging is off` (Task 4); `provisional words are never sent` (Task 11) |
| 2.1 / 2.5 Input, limits | `dictationCleanWords` cases, budget cases incl. 👍 (Task 2); `a commit that didn't fit says so` (Task 6) |
| 2.4 / 5.5 No leakage | Error map → fixed copy (Tasks 4, 8); `DictationStartException.toString` has the kind only |
| 2.10 / 2.13 Resources | Dispose tests: controller `gone`, target `detach`, claim release (Tasks 5, 7, 10, 11) |
| 2.17 Pure core | Tasks 2, 3, 4 test without widgets or platform |
| 3.9 / 3.10 Retry | `on-device unavailable: one platform retry …` / `no retry …` (Task 6) |
| 5.1 / 5.2 / 5.6 UX, a11y | Task 8 tests (same-frame preparing, labels, 48dp, announcements, 200% bubble, reduce motion) |
| 6.1 Edge cases | Task 2 tables; Task 7 `no exceptions with a preview at …` |
| 6.2 Failures | Task 6 error tests; Task 8 `blocked …` |
| 6.4 Negative | `provisional words are never sent`, X2, `dictation off: identical to before` |
| 6.5 / 6.6 Property, determinism | X1–X7 (Tasks 2, 10), M1–M8 (Task 3); seeds 20261203/4/5 |
| 6.7 Coverage | `flutter test --coverage test/core/dictation && lcov --summary coverage/lcov.info`: merge/machine/locale/level ≥ 90% lines |
| 6.8 Mutation | The named mutants in Tasks 2–11, recorded in the ledger |
| 7.1 | `curl -s https://pub.dev/api/packages/speech_to_text/advisories` → `[]`; OSV query for `speech_to_text@7.4.0` (pub) → none |
| 8.1 | Flag off → `dictationMicShownProvider` false (Task 6) |

Ledger: `.superpowers/sdd/2026-12-03-dictation/phase-1.md` (commands, outputs, mutant results).

---

# Phase 2: Wiring, manual, accessibility, verification

Ends green when the Phase 1 command plus `test/app/documentations test/accessibility` passes, the full `flutter test` fails only the 3 known healing `journal_list` goldens, and the final verification in Task 16 is clean.

### Task 12: Planning sheet fields (AppTextFormField sites)

**Files:**
- Modify: `lib/features/planning/presentation/screens/planning_category_screen.dart:626,653` (New plan title)
- Modify: `lib/features/planning/presentation/widgets/checklist_block_view.dart:336,397` (item editor "Item" only)
- Modify: `lib/features/planning/presentation/widgets/table_block_view.dart:493,608` (text cells only)
- Modify: `lib/features/planning/presentation/widgets/expenses_block_view.dart:454,574` ("What for" only)
- Modify: `lib/features/planning/presentation/widgets/progress_block_view.dart:364,400` ("Note (optional)" only)
- Test: `test/features/planning/planning_dictation_fields_test.dart`

**Interfaces:**
- Consumes: Task 9 (`dictation: true`), Task 7 (`DictationTextEditingController(text:, maxCodePoints:)`).
- At each site, swap the controller to `DictationTextEditingController(…, maxCodePoints: N)`, with `N` equal to that field's existing `CodePointLengthFormatter(N)` (120, 500, 200, 120, 120), and add `dictation: true`. Table text cells: in the `_text` map only, for `PlanningColumnType.text` columns, create `DictationTextEditingController` (other types keep `TextEditingController`). No other change.

- [ ] **Step 1: Write the failing tests** using each site's existing test entry path (open the sheet as `planning_category_screen_test.dart`, `planning_checklist_editor_test.dart`, `planning_table_block_test.dart`, `planning_expense_sheet_test.dart` and `planning_goal_view_test.dart` do), with `overrides: dictationTestOverrides(fake)`:
  - `a mic in: New plan title, Item, a text cell, What for, Note`
  - `no mic in: Section, a money cell, a number cell, column names, Amount, The other person's share, Budget, Link address, place search, Category name` (find `DictationMicButton` descendants of each field's `InputDecorator` by label)
  - `dictating a checklist item, then Save, saves it` (the item editor: partial `'oat milk'` → tap Save → the result's `text == 'Oat milk'`)
  - `flag off: no mic anywhere` (no overrides: every existing test still passes unchanged; asserted here explicitly for one sheet)

- [ ] **Step 2: Run and see them fail.** `flutter test test/features/planning/planning_dictation_fields_test.dart` → FAIL.

- [ ] **Step 3: Implement** the five sites by hand.

- [ ] **Step 4: Run all Planning tests.** `flutter test test/features/planning` → PASS.

- [ ] **Step 5: Commit (only if the owner asks)** — `git commit -m "feat(dictation): mics in Planning's sheets"`.

### Task 13: Inline raw fields: plan title, "Add item", journal title

**Files:**
- Modify: `lib/features/planning/presentation/screens/planning_entry_screen.dart:830-900` (`_TitleField`)
- Modify: `lib/features/planning/presentation/widgets/checklist_block_view.dart:50,293-305` ("Add item")
- Modify: `lib/features/reflection_journal/presentation/screens/journal_entry_screen.dart:362-430` (`_TitleField`)
- Test: `test/features/planning/planning_dictation_inline_test.dart`, `test/features/reflection_journal/journal_dictation_test.dart`

**Interfaces:**
- Consumes: Tasks 7 and 8.
- At each raw `TextField` site (it stays a raw `TextField`; `test/architecture/app_text_field_test.dart` counts are unchanged):
  - the controller becomes `DictationTextEditingController(text: …, maxCodePoints: 120 | 500 | 120)` and `c.dictationFocusNode = _focus` (`_addFocus` for Add item)
  - the decoration gets `suffixIcon: showMic ? DictationMicButton(target: c) : null`, where `showMic` comes from a `Consumer` reading `dictationMicShownProvider` (title states are already `ConsumerState`: use `ref.watch`; checklist too)
  - `onTapOutside: c.isDictating ? c.onTapOutsideWhileDictating : null`; `hintText: c.hintWhileDictating('Title' | 'Add item' | <date>)`, inside a `ListenableBuilder(listenable: c)`
  - `onSubmitted` first calls `c.keepDictatedWords(DictationStopReason.submitted)`
  - **both titles' focus-loss listeners** become `if (!_focus.hasFocus) { _c.keepDictatedWords(); _save(); }` (Review Focus 2)
  - "Add item" `_submit` reads `_add.text` after `keepDictatedWords` (through `onSubmitted`)

- [ ] **Step 1: Write the failing tests:**
  - `plan title: words heard before leaving are saved` (focus the title, mic, partial `'weekend in Porto'`, tap the page outside → `rename` RPC called with `'Weekend in Porto'`)
  - `plan title: a partner's rename doesn't overwrite words while dictating`
  - `Add item: dictate then Done adds the item` (`add_planning_block_item` text `'Sunscreen'`)
  - `journal title: words heard before leaving are saved` (the `journal_entry_screen_test.dart` harness; `rename` called)
  - `the mic sits at the end of each title and never pushes it past the screen at 200% text` (`tester.takeException()` null at 320×640)

- [ ] **Step 2: Run and see them fail.** `flutter test test/features/planning/planning_dictation_inline_test.dart test/features/reflection_journal/journal_dictation_test.dart` → FAIL.

- [ ] **Step 3: Implement** by hand.

- [ ] **Step 4: Run.** `flutter test test/features/planning test/features/reflection_journal test/architecture/app_text_field_test.dart` → PASS.

- [ ] **Step 5: Mutation check:** remove `_c.keepDictatedWords()` from the plan title's focus listener → `plan title: words heard before leaving are saved` fails (renamed to `''`, i.e. not called).

- [ ] **Step 6: Commit (only if the owner asks)** — `git commit -m "feat(dictation): mics in titles and Add item"`.

### Task 14: The journal's text blocks end to end, and cross-field conflicts on real screens

**Files:**
- Test: `test/features/reflection_journal/journal_dictation_test.dart` (extend), `test/features/planning/planning_dictation_conflicts_test.dart`
- No production file changes are expected. If a test reveals a gap, fix it in the file that owns the behaviour and say so in the ledger.

**Interfaces:**
- Consumes: Tasks 11 and 13.

- [ ] **Step 1: Write the tests:**
  - Journal:
    - `dictating into a journal text block saves only the final words` (`saveText` calls: none during partials, one after the final, no token)
    - `the journal ribbon offers the mic and pauses Text and Photo while listening`
    - `leaving the entry mid-dictation saves the words and reflects once` (the visit's `textChanged` is true; one `analyseEntry`)
  - Planning:
    - `title then ribbon: starting the second keeps the first's words`
    - `tapping the page background stops cleanly` (the existing outside-tap unfocus: the session ends, the words are kept, `fake.cancelCalls == 1`, no exception)
    - `a voice message holding the microphone: the plan's mic says to finish it first`
    - `the app going to the background mid-word keeps the words and stops the mic`

- [ ] **Step 2: Run them.** `flutter test test/features/reflection_journal/journal_dictation_test.dart test/features/planning/planning_dictation_conflicts_test.dart`. Expected: PASS. A failure is a Phase 1 gap: fix it at its owner, rerun, and record it in the ledger.

- [ ] **Step 3: Commit (only if the owner asks)** — `git commit -m "test(dictation): journal and cross-field checks"`.

### Task 15: The user manual (gated passages) and the flag guard

**Files:**
- Modify: `lib/app/documentations/user_manual/data/manual_documentation_registry.dart` (`_passageFlags`)
- Modify: `lib/app/documentations/user_manual/data/planning_docs.dart` (section `planning_blocks`)
- Modify: `lib/app/documentations/user_manual/data/reflection_journal_docs.dart` (section `journal_writing`)
- Modify: `test/app/documentations/documentation_registry_flags_test.dart` (one allowed flag)
- Test: `test/app/documentations/dictation_docs_test.dart`

**Interfaces:**
- `_passageFlags` gains `// Dictation (plan 2026-12-03).` and `'dictation': ['dictation'],`.
- Planning: `planning_blocks` contents gain, only when `DocumentationRegistry.passageVisible('dictation', documentationFlagsOf(context))`:
  - `ManualContent(id: 'planning_dictation', title: 'Talk instead of typing', content: 'Tap the mic in a plan\'s title, a checklist item, a table cell, an expense or a note, or in the bar above the keyboard while you write, and say what you want to write. Your words appear lighter as you speak, then settle where the cursor is. Tap the mic again, tap Done, or pause, and it stops. Nothing is saved until the plan saves it, just as with typing.', type: ManualContentType.text)`
  - `ManualContent(id: 'planning_dictation_privacy', title: '', type: ManualContentType.tip, content: 'Attune doesn\'t record or keep anything you say. Your phone\'s own speech recognition turns it into text, on the phone itself where it can; where it can\'t, your phone may use Apple\'s or Google\'s speech service, as the keyboard\'s own dictation does.')`
- Journal: `journal_writing` gains the same gate with:
  - `ManualContent(id: 'journal_dictation', title: 'Talk instead of typing', content: 'Tap the mic in your entry\'s title, or in the bar above the keyboard while you write, and say it instead. Your words appear as you speak and settle where the cursor is. They stay private, like everything you write here.', type: ManualContentType.text)`
  - the privacy tip with id `journal_dictation_privacy`
- If Open question 1 is answered "on-device only", the second sentence of both tips becomes: `Your phone turns it into text on the phone itself; where it can't, dictation isn't offered for that language.`
- Guard test allowed set: add `// Dictation (plan 2026-12-03).` and `'dictation',`.

- [ ] **Step 1: Write the failing test** `dictation_docs_test.dart`:
  - `dictation passages show only with the flag` (build both topics' sections under a `ProviderScope` overriding `documentationFlagsProvider` with `{}` and with `{'dictation'}` → the ids are absent and then present)
  - `no "both of you" or "you both"` across both topics (case-insensitive)
  - `ids are new and unique`

- [ ] **Step 2: Run and see it fail.** `flutter test test/app/documentations/dictation_docs_test.dart` → FAIL.

- [ ] **Step 3: Implement** by hand (no formatting of the docs files).

- [ ] **Step 4: Run all manual tests.** `flutter test test/app/documentations` → PASS (incl. `manual_content_guard_test.dart` and `documentation_registry_flags_test.dart`).

- [ ] **Step 5: Commit (only if the owner asks)** — `git commit -m "docs(manual): dictation in Planning and the journal"`.

### Task 16: Accessibility pass and final verification

**Files:**
- Test: `test/accessibility/dictation_accessibility_test.dart`
- Create: `.superpowers/sdd/2026-12-03-dictation/phase-1.md`, `phase-2.md` (ledgers)

- [ ] **Step 1: Write the accessibility test** (`dictationTestOverrides`, `textScaler: TextScaler.linear(2.0)`, surface 320×640, both light and dark):
  - `200% text: every field with a mic lays out on 320x640` (Review Focus 5: New plan, the item editor, the table row editor with a text cell, Expenses, the progress dialog, plan title, Add item, journal title, the ribbon; `tester.takeException()` null; each mic `Size(48, 48)`)
  - `every mic passes the tap target and label guidelines` (`androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`)
  - `listening is announced and the label flips to Stop dictating`
  - `reduce motion: states are instant`

- [ ] **Step 2: Run it.** `flutter test test/accessibility/dictation_accessibility_test.dart` → PASS (if a layout fails, fix it in the owning site with the smallest change and record it).

- [ ] **Step 3: Final verification:**
  - `flutter test 2>&1 | tail -5` → everything passes except the 3 known healing `journal_list` goldens (never update them)
  - `flutter analyze` on every touched file → no errors or warnings introduced
  - `psql -X -v ON_ERROR_STOP=1 -d attune_spec3a -f supabase/tests/dictation_flag_contracts.sql` → PASS
  - `flutter test --coverage test/core/dictation test/core/widgets test/features/planning/planning_dictation_* && lcov --summary coverage/lcov.info` → record per-file line coverage (domain ≥ 90%)
  - Privacy: `grep -rnE "print\(|debugPrint\(|log\(|Sentry" lib/core/dictation || echo none` → `none`; `git diff | grep -nE "sk_|Bearer |service_role_key" || echo none` → `none`
  - Copy: `grep -rniE "both of you|you both" lib/core/dictation lib/i10n/app_en.arb lib/app/documentations/user_manual/data/planning_docs.dart lib/app/documentations/user_manual/data/reflection_journal_docs.dart` → no new hits
  - Off-limits: `git diff --name-only | grep -E "lib/features/(opinions|games|profile|chat)/|auth_exports.dart|MainActivity.kt|AppDelegate.swift"` → no output
  - Dependency: advisories `[]` and OSV none for `speech_to_text` 7.4.0
  - Write both ledgers: each phase's evidence map with the actual commands, outputs and mutant results.

- [ ] **Step 4: Commit (only if the owner asks)** — `git commit -m "test(dictation): accessibility pass and evidence"`.

## Checklist v3.1 evidence map (Phase 2)

| Item | Where it's proven (plan) |
|---|---|
| 1.3 Degradation | `flag off: no mic anywhere` (Task 12); manual passages gated (Task 15) |
| 1.6 / 6.3 Concurrency | `title then ribbon …`, the voice message refusal on a real screen (Task 14) |
| 1.11 Privacy | Manual disclosure (Task 15); Task 16 privacy grep |
| 5.6 Accessibility | `dictation_accessibility_test.dart` (Task 16); Task 13 200% titles |
| 6.1 Edge cases | Excluded-field list test (Task 12); background mid-word, outside tap (Task 14) |
| 6.4 Negative | `dictating into a journal text block saves only the final words` (Task 14); no mic on excluded fields (Task 12) |
| 6.7 Coverage | Task 16 coverage command |
| 6.8 Mutation | Tasks 13 (title keep line) plus the Phase 1 mutants re-run green |
| 7.1–7.3 | Task 16 dependency, analyze and secret checks |
| 8.1 Rollback | Flag off → no mics, no manual passages; the client revert is the `dictation: true` lines and the ribbon mic |
| 8.2 Smoke | Owner device matrix below |

---

## Owner steps (never run by an agent)

1. Push the migration `20261203300000_dictation_flag.sql` (seeds `dictation` **on**; Open question 2).
2. `cd ios && pod install`, then full native rebuilds on both platforms (a new plugin and a new permission macro; hot reload won't pick them up).
3. Device matrix:
   - iPhone in English: tap the mic in a checklist item → the calm explanation, then two system prompts → words appear lighter, settle, and Save keeps them; the orange mic dot is on only while listening.
   - iPhone with the app in Portuguese: pt-BR is chosen.
   - iPhone with a language that has no offline speech: per Open question 1 (fallback works and nothing crashes after `onDeviceError`; check Xcode's console for a duplicate-reply warning from the plugin).
   - Android 13+ Pixel (on-device) and an older Android: dictation works; deny twice → "Open settings" opens the app's page.
   - A note: dictate, pause 3 s → it stops by itself; Undo removes the phrase.
   - Leave the plan mid-sentence → the words are saved.
   - A locked chat voice message, then Planning's mic → "Finish your voice message first."
   - Quick exit and app switch while listening → the mic stops at once.
   - VoiceOver/TalkBack say "Dictate", "Listening", "Stopped dictating"; reduce motion gives instant states; 200% text has no clipping.
4. Rollback if needed: `UPDATE public.feature_flags SET enabled = false WHERE key = 'dictation';`

## Open questions for the owner (with recommended answers)

1. **When on-device recognition isn't available.**
   - Where it happens: iOS for some languages or phones; older Android, where the plugin can't even tell Dart.
   - **Recommended: allow the phone's own Apple/Google recogniser** (the same service the keyboard's dictation uses), disclosed in the first-use dialog and the manual. It is still never a third-party service of ours, and every session asks for on-device first.
   - The alternative "on-device only": iOS shows "Dictation needs your phone's offline speech for this language." On Android the mic would have to be hidden everywhere, because speech_to_text 7.4.0 can't confirm on-device from Dart, and a native check would need `MainActivity.kt`.
   - Switch: `kDictationAllowPlatformFallback` and the two manual tips.
2. **Flag seeded on.** **Recommended: on** (flags-on testing programme). Turn it off before deploy if you want device checks first.
3. **Typing or tapping inside the field while dictating ends the session and keeps the words heard so far** (as iOS keyboard dictation does), rather than listening on. **Recommended: yes.** It keeps one simple rule and makes "typed text never lost or duplicated" provable.
4. **Any touch outside the field, including starting a scroll, stops dictation and keeps the words.** This is how a sheet's Save always gets what you see. **Recommended: accept.**
5. **An error partway through** (network or audio) clears the provisional words, as the brief says ("field unchanged"). The exception is "no match" after words were heard, which is treated as the end and keeps them. **Recommended: keep as built.** The alternative keeps half-recognised words on every error.
6. **Text blocks (Quill) settle instantly** instead of fading. A fade would put a passing style into Quill's undo history and save paths. Plain fields fade over 240 ms. **Recommended: accept.**
7. **The mic is always visible** in fields that have one (one tap to dictate), rather than only once the field is focused. **Recommended: always.**
8. **Fields left without a mic** (Decision 2: money/numbers, link addresses, place search, category/section/column names). **Recommended: accept.**
9. **New iOS microphone wording** ("…record voice messages in chat, and to turn what you say into text when you dictate."), which App Review sees. **Recommended: accept.**
10. **Mid-sentence capitals:** a short per-language list of function words ("And", "Und", "Et", …) is lowercased when dictated mid-sentence; everything else keeps the recogniser's casing. **Recommended: accept.** The list is one constant to tune.
