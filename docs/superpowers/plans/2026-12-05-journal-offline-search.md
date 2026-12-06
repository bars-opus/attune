# Personal journal: never lose writing, and find it again — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Personal Reflection Journal writing is kept encrypted on the phone until the server has it (offline, flaky signal, leaving, app killed, two devices, very long entries), new entries start with no signal, the person sees "Not saved yet" / "Saved", and they can search their own entries online.

**Architecture:**
- **Server (Wave A):** client-made ids make entry creation safe to repeat; `save_journal_text` treats its own already-landed text as saved; a versioned `save_journal_title`; one atomic `split_journal_block` (insert-at-cursor and auto-split); an owner-only `search_journal_entries`; an orphan-photo sweep plus an entry delete trigger; legacy RPCs revoked; flag `journal_offline_search` seeded ON.
- **Client saving (Wave B):** a journal-only outbox (`JournalSync`) modelled on Planning's (lock, single-flight replay, backoff, per-block folding), persisted per user in one `ChatCacheCipher`-encrypted file (fail-closed), wiped at sign-out and quick exit through the device-wipe registry. Text saves go through it; ops replay on connectivity, resume, entry open and entry close; a stale replay becomes a stored conflict shown on the existing conflict sheet the next time the entry opens; one reflection call per entry after its queued text lands. The shared editor gets one opt-in hook (`NoteTextSaver.splitIfLong`, default null) so long text continues in a new block.
- **Search + cheap fixes (Wave C):** a `SearchFormField` at the top of the Entries tab with paged results and excerpts; the Conversations row / J1 read one summary; unpin keeps paging; journal list cache wiped; help label fixed.

**Tech Stack:** Flutter 3.29 / Dart 3.7, Riverpod 2.6, flutter_quill 11.5, connectivity_plus 4, Supabase plpgsql, pg_cron.

**Spec:** `docs/superpowers/specs/2026-12-05-journal-offline-search-design.md`. Audit (finding ids): `.superpowers/sdd/2026-12-05-journal-audit.md`. Standing rules: `.superpowers/sdd/rounds-2-7-brief.md` (hard rules, migration/flag rules, UI rules, test commands, gotchas).

## Global Constraints

- Work on `main` on top of the owner's uncommitted tree. **No git commit/push/stash/reset/checkout.** Every "Commit" step = leave uncommitted, list files. Ledger: `.superpowers/sdd/2026-12-05-journal-offline-search/progress.md`; each deviation gets a `Ruling:` line.
- Never `dart format` a pre-existing file. New files may be formatted.
- Migrations `20261212100000`+, each with a `…10` `_grants` sibling: REVOKE from PUBLIC and anon; GRANT EXECUTE to authenticated only on client RPCs; helpers/trigger functions also REVOKE from authenticated.
- **Re-create functions from their LIVE definition** (`SELECT pg_get_functiondef('public.<name>'::regproc)` on attune_spec3a, dumped to `/private/tmp/claude-501/jos/live-<name>.sql`), never from an older migration.
- SQL only on local `attune_spec3a`. Contracts: `supabase/tests/journal_*contracts.sql` (style of `journal_notes_contracts.sql`: `BEGIN … ROLLBACK`, `pg_temp.as_user`, `pg_temp.expect_fail`). Runner: `bash .superpowers/sdd/2026-12-05-journal-offline-search/contracts.sh`.
- Pre-launch: no backward compatibility, but existing dev journal data must keep working (existing entries get `title_version = 1`).
- Flag `journal_offline_search`, seeded `enabled = true` (`ON CONFLICT (key) DO UPDATE SET enabled = true`). Client reads it like `journal_onboarding_flag.dart` (last known value from prefs answers at once; unknown = off). **Flag off = the journal as today**: direct saves, error snackbar, "Couldn't start a new entry" offline, title reverts on failure, timed Retry snackbar for photos, no status line, no search field. **Either way** (bug fixes/perf/server): server changes, atomic insert-at-cursor (I-3), the outbox still drains anything already queued, I-4, M-5, M-9, M-11, M-13, the client photo-limit check (I-5).
- **Privacy anti-goals (hard):** no journal text unencrypted on the device (outbox is encrypted or not written at all — then the flag-on saver falls back to the direct save path); none of it readable by the next account (file per user id, wiped at sign-out and quick exit, sync only for the signed-in account); no journal text in logs (`debugPrint` only `runtimeType`), pushes, analytics or notifications; synced text (and a synced title) always gets one `analyse-journal-entry` call (it carries the crisis check).
- **Planning must not regress:** `note_text_block.dart` is shared. The only change is an opt-in hook whose default (`null`) leaves Planning's path byte-for-byte the same. Planning's tests stay unedited and green. `planning_outbox.dart` is not touched.
- Don't touch Games, Opinions, Profile, `auth_exports.dart`, `app_router.dart`. Don't update the 3 healing goldens.
- UI: `SearchFormField` (the one search), `CircleAppBar`, `AppButton`, `InfoRowWidget`/existing rows, `showConflictSheet` (existing). Dates via `MyDateFormat` (`MyDateFormat.join` with ' - '). Field screens unfocus on outside tap (`excludeFromSemantics: true`). 200% text, screen-reader labels, reduce motion; list changes via `AnimatedKeyedColumn`. No guilt/streak/count copy.
- Copy: "Not saved yet", "Saved", "Search your entries", "Search needs a connection.", "Entries not saved yet aren't searched until they are." Inline English like the rest of the journal.

## Review Focus

1. **Leaving the entry offline, then killing the app.** Expected: on relaunch online, the text reaches the server, the entry is reflected on once, nothing duplicated. Pinned in Task 7 (`survives a restart: a new store over the same backend replays`) and Task 9 (`leave offline then come back online: text lands, one reflection`).
2. **A lost response replays its own text.** Expected: no conflict sheet. Pinned in Task 1 (`own_text_is_not_a_conflict`) and Task 7 (`replay after a landed-but-unanswered save is saved`).
3. **Another device changed the block while this one was offline.** Expected: neither text lost; the sheet shows next open; keep mine / copy mine / use theirs. Pinned in Task 7 (`stale replay is kept as a conflict`) and Task 9 (`a stored conflict meets the sheet on open`).
4. **A 15 000-character single paragraph pasted offline.** Expected: it becomes ≥2 blocks under the caps, nothing refused, nothing lost, Planning unchanged. Pinned in Task 6 (`one long paragraph cuts at a space`) and Task 8 (`long text continues in a new block`).
5. **Account switch on a shared phone with queued text.** Expected: B never sees or replays A's text; the queue is gone after sign-out/quick exit. Pinned in Task 5 (`wipe at sign-out and quick exit`, `rows are per user`) and Task 7 (`sync only reads the signed-in account`).

---

## Wave A — Server (Tasks 1–3)

### Task 1: Safe-to-repeat saving, title versions, atomic split, the flag, legacy revoked

**Files:**
- Create: `supabase/migrations/20261212100000_journal_offline_save.sql`, `supabase/migrations/20261212100010_journal_offline_save_grants.sql`
- Create: `supabase/tests/journal_offline_save_contracts.sql`
- Create: `.superpowers/sdd/2026-12-05-journal-offline-search/contracts.sh` (runs every `supabase/tests/journal_*contracts.sql`, same shape as Planning's runner, prints `journal contracts: all PASS`)

**Interfaces (Produces):**
- Column `reflection_journal_entries.title_version int NOT NULL DEFAULT 1` (appears in every `to_jsonb(e)` entry object).
- `create_journal_entry_v2(p_prompt_used text DEFAULT NULL, p_entry_id uuid DEFAULT NULL, p_block_id uuid DEFAULT NULL, p_created_at timestamptz DEFAULT NULL) RETURNS jsonb` (old 1-arg signature dropped; positional `('prompt')` calls still work). With `p_entry_id`: an existing live entry of the caller → returns `get_journal_entry` unchanged (idempotent); any other existing row with that id (other owner or soft-deleted) → `journal:not_found`; `p_block_id` already used → `journal:invalid_input`. `created_at = least(now(), greatest(coalesce(p_created_at, now()), now() - interval '30 days'))`.
- `save_journal_text` (re-created live): the payload is cleaned **before** the version check; on a version mismatch, if the stored `payload` equals the cleaned payload → `{status:'saved', block}` with no bump; otherwise `conflict` as today.
- `save_journal_title(p_entry_id uuid, p_version int, p_title text, p_if_untitled boolean DEFAULT false) RETURNS jsonb` → `{status, entry}`: `p_if_untitled` and a title already set → `kept`; version mismatch and same title → `saved` (no bump); mismatch otherwise → `conflict` (entry carries theirs); else set title (`nullif(btrim)`), `title_version + 1` when it changed → `saved`. Over 120 chars → `journal:too_long`.
- `rename_journal_entry` (re-created live): also `title_version = title_version + 1` when the title changes (flag-off clients).
- `split_journal_block(p_block_id uuid, p_version int, p_before jsonb, p_after jsonb, p_after_id uuid, p_mid_kind text DEFAULT NULL, p_mid_payload jsonb DEFAULT NULL, p_mid_id uuid DEFAULT NULL) RETURNS jsonb` → `{status:'saved', detail: get_journal_entry}` or `{status:'conflict', block}`. Atomic: version check on the text block, then before into the block (`version + 1`), optional middle block (`text`/`photo`, id `p_mid_id`) and the `after` text block (id `p_after_id`) right after it, positions shifted, content refreshed. Idempotent: `p_after_id` already a block of this entry → `saved` with the current detail. Limits as `insert_journal_block` (50 parts, 10 photos → `journal:limit`); caps via `journal_clean_payload`; an id used elsewhere → `journal:invalid_input`.
- Flag row `journal_offline_search` enabled.
- Grants: the two new RPCs + re-created ones restated as live (authenticated EXECUTE). **M-11:** `REVOKE EXECUTE ON FUNCTION create_journal_entry(text,text), update_journal_entry(uuid,text) FROM authenticated` (functions kept for the existing contract's legacy section, which runs as superuser).

- [ ] **Step 1: Write the failing contract** `journal_offline_save_contracts.sql` (Ama/Kofi as in `journal_notes_contracts.sql`), cases:
  - `create_is_idempotent`: v2 with ids twice → one entry, one block, same ids; `created_at` 3 h ago kept; 60 days ago → clamped to ≥ now − 30 days; future → now; Kofi using Ama's entry id → `journal:not_found`; positional `create_journal_entry_v2('Prompt')` still works.
  - `own_text_is_not_a_conflict`: save v1 → v2; replay the same delta with v1 → `saved`, version still 2; a different delta with v1 → `conflict`.
  - `title_versions`: `save_journal_title(e, 1, 'Mine')` → saved, title_version 2; `(e, 1, 'Mine')` → saved, still 2; `(e, 1, 'Other')` → conflict with title 'Mine'; `(e, 2, NULL, true)` → kept; on an untitled entry `(e, v, 'Auto', true)` → saved; 121 chars → `journal:too_long`; `rename_journal_entry` bumps it.
  - `split_is_one_step`: a 1-block entry → split (before 'A', after 'C', mid text 'B') → blocks A,B,C in order, A version +1, content `A\n\nB\n\nC`; same call again → saved, still 3 blocks; stale version → conflict, nothing changed; mid photo with a bad path → `journal:invalid_input`, nothing changed; at 50 blocks → `journal:limit`; Kofi → `journal:not_found`.
  - `legacy_revoked`: `has_function_privilege('authenticated', 'public.create_journal_entry(text,text)', 'execute')` and `update_journal_entry` false; anon has no EXECUTE on the two new RPCs; authenticated has it.
  - Flag row enabled.
- [ ] **Step 2: Run** `psql -d attune_spec3a -v ON_ERROR_STOP=1 -f supabase/tests/journal_offline_save_contracts.sql` → FAIL (function does not exist).
- [ ] **Step 3: Dump live** `create_journal_entry_v2`, `save_journal_text`, `rename_journal_entry`, `insert_journal_block`, `get_journal_entry`; write the migration + grants; apply both; write `contracts.sh`.
- [ ] **Step 4: Run the test and the runner** → all PASS (`journal_notes_contracts.sql` included).
- [ ] **Step 5:** Leave uncommitted; list files.

### Task 2: Search your own entries (server)

**Files:** Create `supabase/migrations/20261212100100_journal_search.sql`, `…100110_journal_search_grants.sql`, `supabase/tests/journal_search_contracts.sql`.

**Interfaces (Produces):** `search_journal_entries(p_query text, p_before timestamptz DEFAULT NULL, p_limit int DEFAULT 20) RETURNS jsonb` → `{results: [journal_summary(e) || {excerpt}], has_more}`. STABLE SECURITY DEFINER, `user_id = auth.uid()`, live entries only, ordered `created_at DESC`, keyset `created_at < p_before`, limit clamped 1..50. Query: `btrim`, first 100 chars; empty → `{results:[], has_more:false}`. Match: `coalesce(title,'') || E'\n' || content ILIKE '%' || esc || '%' ESCAPE '\'` with `\`→`\\`, `%`→`\%`, `_`→`\_` (in that order). Excerpt: whitespace-collapsed content, window 40 chars before / 80 after the first case-insensitive match in content, `…` at cut ends; a title-only match → the first 120 chars of content (`…` if cut).

- [ ] **Step 1: Failing contract**: `owner_only` (Kofi searching Ama's word → 0); `substring_and_case` ('walk' finds 'Morning WALKS'); `escapes` ('50%' finds only '50% off', not '500 off'; 'a_b' not 'axb'; a backslash query works); title-only match returns an excerpt from the start; `excerpt_window` (a match deep inside a 2 000-char text → excerpt ≤ 123 chars, starts with `…`, contains the match); soft-deleted entries never returned; paging (25 matches, limit 20 → 20 + has_more; `p_before` = 20th created_at → 5); anon no EXECUTE.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Write migration + grants, apply.**
- [ ] **Step 4: Run test + runner** → PASS.
- [ ] **Step 5:** Uncommitted; list files.

### Task 3: Orphaned private photos are swept (I-5)

**Files:** Create `supabase/migrations/20261212100200_journal_orphan_media.sql`, `…100210_journal_orphan_media_grants.sql`, `supabase/tests/journal_orphan_media_contracts.sql`.

**Interfaces (Produces):**
- Trigger function `journal_entry_queue_media()` BEFORE DELETE on `reflection_journal_entries`: `queue_media_deletion('journal-media', o.name)` for every `storage.objects` row with `bucket_id = 'journal-media'` and `name LIKE OLD.user_id || '/' || OLD.id || '/%'` (covers purge, the 10-minute sweep and the account-deletion cascade).
- `journal_sweep_orphan_media() RETURNS int`: queues every `journal-media` object older than 24 h whose name is not the `payload->>'path'` of any photo block; returns the count.
- pg_cron job `journal-orphan-media-sweep` at `17 3 * * *` (`cron.unschedule` first if it exists, as other migrations do).
- Both functions REVOKEd from PUBLIC, anon, authenticated.

- [ ] **Step 1: Failing contract** (inserts `storage.objects` rows as superuser): an object with its photo block is not queued; an object 25 h old with no block is queued; one 1 h old is not; purging an entry queues its folder's unblocked object; deleting the `public.users` row cascades and queues; a second sweep queues nothing new (`ON CONFLICT DO NOTHING`); authenticated has no EXECUTE; the cron job exists.
- [ ] **Step 2: Run** → FAIL. **Step 3:** migration + grants, apply. **Step 4:** test + runner PASS. **Step 5:** uncommitted.

---

## Wave B — Client saving (Tasks 4–9)

### Task 4: Flag, models and repository calls

**Files:**
- Create: `lib/core/flags/journal_offline_search_flag.dart`
- Modify: `lib/features/reflection_journal/data/models/journal_entry.dart` (add `titleVersion`), `.../data/models/journal_note.dart` (add `JournalSearchHit`, `JournalSearchPage`), `.../data/repositories/reflection_journal_repository.dart`
- Modify: `test/features/reflection_journal/support/fake_journal.dart` (new methods + `offline` switch)
- Test: `test/features/reflection_journal/journal_offline_data_test.dart`

**Interfaces (Produces):**
- `kJournalOfflineSearchFlag = 'journal_offline_search'`, `journalOfflineSearchEnabledProvider` (FutureProvider<bool>, prefs cache key `attune.journal_offline_search.flag.v1`), `journalOfflineSearchOnProvider` (Provider<bool>, unknown = false), `journalOfflineSearchFlagReaderProvider` (test seam).
- `JournalEntry.titleVersion` (int, json `title_version`, default 1; in `toJson`/`copyWith(titleVersion:)`).
- Repository: `createEntryV2({String? promptUsed, String? entryId, String? blockId, DateTime? createdAt})`; `saveTitle(String entryId, int version, String? title, {bool ifUntitled = false}) → Future<({String status, JournalEntry entry})>`; `splitBlock(String blockId, int version, {required List<Map<String,dynamic>> before, required List<Map<String,dynamic>> after, required String afterId, String? midKind, Map<String,dynamic>? midPayload, String? midId}) → Future<({String status, JournalEntryDetail? detail, JournalBlock? block})>`; `searchEntries(String query, {DateTime? before, int limit = 20}) → Future<JournalSearchPage>`.
- `JournalSearchHit {JournalEntrySummary summary; String excerpt}`, `JournalSearchPage {List<JournalSearchHit> results; bool hasMore}` with `fromJson`.
- Fake: `bool offline` (every server call throws `const SocketException('offline')` while true), `saveTitle`/`splitBlock`/`searchEntries`/`createEntryV2` with ids (idempotent), same-payload dedupe in `saveText`, `int titleVersion` on entries, `List<String> calls` (RPC names in order).

- [ ] **Step 1: Failing tests:** `JournalEntry.fromJson` reads `title_version` (missing → 1); `JournalSearchPage.fromJson` parses a hit with excerpt; the flag: reader true → on; cached false + reader throws → off, cached kept; nothing cached + reader throws → `journalOfflineSearchOnProvider` false.
- [ ] **Step 2: Run** `flutter test test/features/reflection_journal/journal_offline_data_test.dart` → FAIL (compile).
- [ ] **Step 3: Implement** (flag mirrors `journal_onboarding_flag.dart`).
- [ ] **Step 4: Run** → PASS; `flutter test test/features/reflection_journal` still green.
- [ ] **Step 5:** uncommitted.

### Task 5: The encrypted journal outbox store, wiped at sign-out and quick exit (M-9 too)

**Files:**
- Create: `lib/features/reflection_journal/data/outbox/journal_outbox_store.dart`, `.../outbox/journal_outbox_backend.dart` (+ `journal_outbox_backend_io.dart`, `journal_outbox_backend_stub.dart`, conditional import as `story_outbox_backend.dart`)
- Modify: `lib/app/device_wipes.dart` (two entries)
- Test: `test/features/reflection_journal/journal_outbox_store_test.dart`

**Interfaces (Produces):**
- `abstract class JournalOutboxBackend { Future<String?> read(String userId); Future<void> write(String userId, String envelope); Future<void> clearAll(); }`. io: one file per user under `<appSupport>/attune_journal_outbox/<userId>.bin`, written to a temp file then renamed, excluded from backups (`BackupExclusion.exclude`). stub/test: `MemoryJournalOutboxBackend` (public, `rows` map).
- `class JournalOutboxStore { static JournalOutboxStore instance; JournalOutboxStore.forTesting(JournalOutboxBackend, {ChatCacheCipher? cipher, bool cipherUnavailable = false}); Future<Map<String,dynamic>?> read(String userId); Future<bool> write(String userId, Map<String,dynamic> state, {int? expectEpoch}); int get epoch; Future<void> wipeAll(); }` — `read` returns `{}` when there is no file, `null` when the cipher is unavailable or the envelope can't be decrypted; `write` returns false (never writes plaintext) without a cipher, or when a wipe ran since `expectEpoch`. Init errors (no plugin, no keystore) → unavailable, never thrown.
- `journalOutboxStoreProvider = Provider<JournalOutboxStore>((_) => JournalOutboxStore.instance)`.
- Device wipes: `journal.outbox` (`signOut`, `quickExit`, keys `{'attune_journal_outbox/<uid>.bin'}`, run `JournalOutboxStore.instance.wipeAll`) and `journal.list_cache` (`signOut`, `quickExit`, keys `{'reflection_journal_cache_<uid>_entries'}`, run `removePrefsKeys((k) => k.startsWith('reflection_journal_cache_'))`).

- [ ] **Step 1: Failing tests:** `round trip is encrypted` (memory backend row does not contain the plaintext 'Dear diary'; read gives it back); `rows are per user` (A's state not readable as B); `no cipher writes nothing` (`cipherUnavailable: true` → write false, backend empty, read null); `wipe at sign-out and quick exit` (both registry entries exist with both moments, none protective; running `journal.outbox` empties the instance's backend); `a stale epoch is refused` (write with the epoch read before `wipeAll` → false).
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS (+ `test/features/reflection_journal/w9/journal_support_rulings_test.dart`, `journal_purpose_test.dart` green). **Step 5:** uncommitted.

### Task 6: Cutting long text into blocks (pure)

**Files:** Create `lib/features/reflection_journal/domain/journal_text_split.dart`; Test `test/features/reflection_journal/journal_text_split_test.dart`.

**Interfaces (Produces):** `const kJournalSoftChars = 8000; const kJournalSoftBytes = 12000;` and `List<List<Map<String, dynamic>>> journalSplitDelta(List<Map<String, dynamic>> ops)` — returns `[ops]` when `deltaPlainText(ops).runes.length <= kJournalSoftChars` and `utf8.encode(jsonEncode({'delta': ops})).length <= kJournalSoftBytes`; otherwise consecutive chunks, each within both soft limits, each ending in `\n`, whose concatenated plain text equals the original. Cut at the last paragraph end (`\n`) that keeps the chunk within limits; failing that, the last space; failing that, a hard cut. Formatting attributes kept (Quill `Delta.slice`); a line's block attributes stay on its `\n`.

- [ ] **Step 1: Failing tests:** short text → one chunk identical; three 3 000-char paragraphs → 2 chunks, first ends at a paragraph; `one long paragraph cuts at a space` (15 000 chars of words → ≥2 chunks, none ending mid-word); no spaces → hard cut, text preserved; emoji/accented text over the byte limit but under 8 000 chars → split by bytes; bold run across the cut keeps `bold` on both sides; every chunk passes both limits.
- [ ] **Step 2–4:** run FAIL → implement → PASS. **Step 5:** uncommitted.

### Task 7: The journal sync engine (outbox, replay, conflicts, reflection after sync)

**Files:** Create `lib/features/reflection_journal/data/outbox/journal_ops.dart`, `lib/features/reflection_journal/presentation/providers/journal_sync.dart`; Modify `.../providers/journal_support_providers.dart` (add `journalAnalysisListenerOf`); Test `test/features/reflection_journal/journal_sync_test.dart`.

**Interfaces (Produces):**
- `journal_ops.dart`: `sealed class JournalOp { String opId; String entryId; toJson; static JournalOp? fromJson }` with `CreateEntryOp(entryId, blockId, promptUsed, createdAt)`, `SaveTextOp(entryId, blockId, baseVersion, ops)`, `SaveTitleOp(entryId, baseVersion, title, ifUntitled)`, `SplitOp(entryId, blockId, baseVersion, before, after, afterId)`, `ReflectOp(entryId, attempts)`; `class JournalConflict {id, entryId, blockId /* null = title */, mineOps, mineTitle, theirsText, theirsVersion, kept /* true = could not be saved, not a clash */}`.
- `class JournalSync extends ChangeNotifier`:
  - ctor `JournalSync({required JournalOutboxStore store, required ReflectionJournalRepository repo, required String userId, required void Function(String entryId, JournalAnalysis a) onAnalysis})`; `Future<void> start()`.
  - `bool get available` (store readable); `Set<String> get pendingEntries` (new set on every change; entries with Create/Text/Title/Split ops); `bool hasPending(String entryId)`.
  - New entries: `JournalEntryDetail newLocal({required String entryId, required String blockId, String? prompt, DateTime? at})`, `JournalEntryDetail? localNew(String entryId)`, `bool isLocalNew(String entryId)`, `void forgetNew(String entryId)`; `Future<void> discard(String entryId)` (drops its queued ops).
  - Saving: `Future<bool> saveText(String entryId, String blockId, int baseVersion, List<Map<String,dynamic>> ops, {JournalEntryDetail? snapshot})` (queue only; a local-new entry queues its `CreateEntryOp` first; folds into the last `SaveTextOp` of that block if no `SplitOp` of that block follows it, keeping the older base); `Future<NoteSaveResult> saveTextNow(...)` same args (queue, then one quick drain: landed → `NoteSaved(version, plainText)`; still queued → `NoteSaved(version: baseVersion)`; clash → `NoteConflict` and the stored conflict removed (the open editor owns it); gone → `NoteGone`); `Future<bool> saveTitle(String entryId, int baseVersion, String? title, {bool ifUntitled = false, JournalEntryDetail? snapshot})` (one per entry; a manual title is never replaced by an `ifUntitled` one); `Future<bool> split(String entryId, String blockId, int baseVersion, List<List<Map<String,dynamic>>> chunks, List<String> tailIds, {JournalEntryDetail? snapshot})` (chain: `SplitOp(blockId → tailIds[0])`, `SplitOp(tailIds[0] → tailIds[1])`, …, tails based on version 1); `Future<bool> ensureOnServer(String entryId)`.
  - Versions: `int baseFor(String blockId, int v)` = max(v, last landed own version of that block); same for titles: `int titleBaseFor(String entryId, int v)`.
  - Replay: `Future<void> drain({bool quick = false})` single-flight, FIFO, one attempt per op per drain; transient failure (anything but `JournalNotFound`, `JournalLimitReached`, `JournalTooLong` or a `PostgrestException`) stops the drain and schedules a retry (1 s doubling to 60 s, jitter) unless `quick`; `ReflectOp`s run last and are skipped while their entry is open (`void opened(String entryId)`, `void closed(String entryId)` → drain); a landed text/title op queues one `ReflectOp` for its entry (deduped); a failed reflection keeps its op (max 5 attempts) without blocking others.
  - Outcomes: text clash → stored `JournalConflict(kept: false)`; `JournalTooLong`/`JournalLimitReached`/other permanent on text → stored `JournalConflict(kept: true)` (the words stay on the phone); `JournalNotFound` → dropped (the entry or part was removed elsewhere — Ruling).
  - Conflicts: `List<JournalConflict> conflictsFor(String entryId)`, `Future<void> removeConflict(String id)`.
  - Reading: `JournalEntryDetail overlay(JournalEntryDetail server)` (pending text, title, split tails applied; server versions kept); `JournalEntryDetail? localDetail(String entryId)` (snapshot + overlay; local-new included); `List<JournalEntrySummary> localSummaries()` (entries whose `CreateEntryOp` is still queued).
  - Persistence: the whole state (`ops`, `conflicts`, `snapshots`, `known`, `knownTitle`) written through `store.write(userId, …, expectEpoch:)` under one lock; a snapshot is dropped once its entry has no ops and no conflicts.
- `journalAnalysisListenerOf(T Function<T>(ProviderListenable<T>) read)`; `journalAnalysisListener(WidgetRef ref)` delegates to it.
- Providers in `journal_sync.dart`: `journalConnectivityProvider` (Stream<bool> "online", from connectivity_plus, errors swallowed), `journalSyncProvider = ChangeNotifierProvider<JournalSync?>` (null signed out; per account; subscribes to connectivity and `AppLifecycleListener(onResume)` only while the flag is on; starts and drains whatever is queued either way), `journalPendingEntriesProvider` (Set<String>).

- [ ] **Step 1: Failing tests** (fake repo + memory store + `ChatCacheCipher.forTesting()`):
  - `offline save is queued and lands later` (offline → `saveTextNow` returns `NoteSaved(version: 1)`, pending has entry; online + drain → fake has text, pending empty, one `ReflectOp` ran → `analysed == [e]`).
  - `edits fold into one op with the oldest base` (3 offline saves → 1 op, base 1; lands as version 2).
  - `replay after a landed-but-unanswered save is saved` (fake applies the save then throws once; replay → saved, no conflict).
  - `stale replay is kept as a conflict` (other device bumps the block; replay → `conflictsFor(e)` has mine + theirs; op gone; nothing overwritten).
  - `new entry offline: create then text, in order, once` (`newLocal` → saveText offline → drain online → `calls` = create, save; create carries the client ids; second drain sends nothing).
  - `title: manual beats auto, conflict kept` and `title-only edit is reflected`.
  - `split chain lands in order` (3 chunks → entry has 3 blocks in order; tail editor save after split rebases to version 1+).
  - `too long is kept, not lost` (fake throws `JournalTooLong` → conflict `kept: true` with mine text).
  - `no reflection while the entry is open` (opened → drain → no analyse; closed → analyse once).
  - `survives a restart: a new store over the same backend replays` (queue offline, build a second `JournalSync` over the same backend → start online → lands).
  - `sync only reads the signed-in account` (state written for A; `JournalSync(userId: B)` sees nothing).
  - `no cipher: saveText returns false` (cipherUnavailable).
- [ ] **Step 2: Run** `flutter test test/features/reflection_journal/journal_sync_test.dart` → FAIL.
- [ ] **Step 3: Implement.** Lock/backoff/jitter copied in spirit from `planning_outbox.dart` (file untouched).
- [ ] **Step 4: Run** → PASS. **Step 5:** uncommitted.

### Task 8: Saving through the outbox; long text continues in a new block (shared hook)

**Files:**
- Modify (shared): `lib/features/planning/presentation/widgets/note_text_block.dart` — add to `NoteTextSaver`: `NoteSplit? splitIfLong(String blockId, int version, List<Map<String, dynamic>> ops) => null;` and `class NoteSplit { const NoteSplit({required this.kept, this.continueIn}); final List<Map<String,dynamic>> kept; final String? continueIn; }`. In `_saveOnce`, after `clean` and before the size check: `final split = _saver.splitIfLong(widget.blockId, _baseVersion, clean.ops); if (split != null) { _keep(split); return true; }` — `_keep` shows `kept` (new controller as `_useTheirs` does, `_dirty = false`, selection clamped to the kept length, `_register()`), and when the cursor was past the kept text and `continueIn != null`: `_doc?.focusWhenShown(continueIn)` then unfocus this block. Nothing else changes.
- Modify: `lib/features/reflection_journal/presentation/widgets/journal_text_saver.dart` (flag-on path), `.../providers/reflection_journal_providers.dart` (controller: `putLocalText`, `putBlock`, `applySplit`, `putTitle`; `insertAtCursor` → one `splitBlock` call either way)
- Test: `test/features/reflection_journal/journal_offline_saving_test.dart`

**Interfaces:**
- Consumes: Task 6 `journalSplitDelta`, Task 7 `JournalSync`.
- Produces: `JournalTextSaver(WidgetRef ref, String entryId, {required JournalVisit visit, required bool Function() titleFromFirstLine})` unchanged signature; when the flag is on and `sync.available`: `maxPlainChars`/`maxPayloadBytes` = 500000/1000000 (the saver splits instead of the block refusing); `save` → `sync.saveTextNow` (never throws, never shows the error snackbar); `saveOnLeave` → `sync.saveText` (queue only), long text queued as a split chain; `afterSave` → `sync.saveTitle(ifUntitled: true)`; `splitIfLong` → chunks via `journalSplitDelta`, uuid tail ids, `controller.applySplit`, `sync.split`, returns `NoteSplit(kept: chunks.first, continueIn: tailIds.last)`. Flag off or store unavailable: today's code exactly.
- Controller: `void putLocalText(String blockId, List<Map<String,dynamic>> ops)` (delta + plain text, version kept), `void putBlock(JournalBlock b)`, `void applySplit(String blockId, List<List<Map<String,dynamic>>> chunks, List<String> tailIds)`, `void putTitle(String? title)`; `insertAtCursor` → `flush` done by caller, then (flag on) `sync.drain(quick: true)` and refuse (`JournalOffline` thrown → "Couldn't do that") if that block still has queued text, then `repo.splitBlock(blockId, sync?.baseFor(blockId, version) ?? version, before:, after:, afterId: uuid, midKind: kind, midPayload:, midId: uuid)`, then the detail replaced by the returned one.

- [ ] **Step 1: Failing tests** (flag on via `journalOfflineSearchOnProvider.overrideWithValue(true)`, memory store override):
  - `offline typing is kept and no error flashes` (repo offline; type; pump past the debounce → no "Couldn't save" snackbar; store has the text encrypted; back online + drain → fake has it).
  - `leaving offline keeps the words` (type, pop immediately, offline → queued; online drain → saved).
  - `long text continues in a new block` (enter 9 000 chars → 2 text blocks on screen, the second focused; nothing refused; queue lands as 2 blocks).
  - `insert at the cursor is one call` (flag off and on: `calls` contains one `split_journal_block`, no `insert_journal_block`; the text after the cursor is still on screen if the call fails).
  - Planning: run `flutter test test/features/planning` → green, no Planning test edited.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** journal + planning suites → PASS. **Step 5:** uncommitted; note the shared file in the report.

### Task 9: The entry screen and list: offline new entries, status, conflicts, reflection after sync, photos

**Files:**
- Modify: `.../screens/journal_entry_screen.dart`, `.../screens/reflection_journal_screen.dart` (`openNewJournalEntry`), `.../providers/reflection_journal_providers.dart` (controller `build`, list merge), `.../widgets/journal_entry_row.dart` ("Not saved yet" in the date line)
- Create: `.../widgets/journal_save_status.dart`, `.../widgets/journal_held_photo.dart`
- Test: `test/features/reflection_journal/journal_offline_entry_test.dart`

**Interfaces / behaviour (flag on unless noted):**
- `openNewJournalEntry`: `sync.newLocal(entryId: uuid, blockId: uuid, prompt:)` then push — **no server call**; nothing is created until there is text or a title (M-6). Flag off: today's.
- Controller `build(entryId)`: local-new → its local detail; else `await sync.drain(quick: true)` then `sync.overlay(server)`; on a network failure or a not-found while its create is still queued → `sync.localDetail(entryId)` if any, else rethrow. `sync.opened(entryId)` in the screen's `initState`, `sync.closed(entryId)` in `dispose` (the queued `ReflectOp` then runs: one reflection per visit with synced text — I-6); the visit-based analysis runs only with the flag off.
- `_onPop` discard: local-new and untouched → `sync.forgetNew`; created and untouched → `sync.discard` + purge as today.
- Title: `_TitleField._save` → `controller.putTitle` + `sync.saveTitle(entryId, entry.titleVersion, title)`; never reverted (M-3); auto-title uses `ifUntitled` (M-2).
- `JournalSaveStatus(entryId)` in the app bar title: pending → cloud-off icon + "Not saved yet"; after this visit saved and nothing pending → "Saved"; else nothing. `Semantics(liveRegion: true)`, scales to 200% (shrinks with `FittedBox`).
- Conflicts on open: after the first frame, each `sync.conflictsFor(entryId)` meets `showConflictSheet(theirs:, mine:, title: 'You changed this on another device' | kept: 'This part couldn't be saved')`; keep mine → `saveText`/`saveTitle` on `theirsVersion`; copy mine → clipboard + "Your text is copied."; use theirs → dropped; then `removeConflict` and the entry reloaded. Dismissed → stays for next time.
- Photos: before picking, 10 photos already → "This entry is full (50 parts, 10 photos)." and no upload (either way, I-5); flag on: `sync.ensureOnServer` first (offline → "Photos need a connection."); upload failure → `JournalHeldPhoto` card above the ribbon ("Photo not added yet" + Retry + Discard), held until Retry succeeds or Discard (M-4). Flag off: today's Retry snackbar.
- List: `JournalListNotifier` merges `sync.localSummaries()` not already in the server page (newest first); a failed read with local entries → those entries plus `offline: true` ("You're offline. Entries written on this phone are shown."); refreshes when `pendingEntries` shrinks. Row date line: `MyDateFormat.join([date, 'Not saved yet'])` while pending.

- [ ] **Step 1: Failing tests:** `new entry offline: write, leave, come back online` (offline → + → type → back: the list shows the row with "Not saved yet"; online → drain → server has entry + text with the client id; one reflection; the row loses the marker); `leave offline then come back online: text lands, one reflection`; `a new entry left empty makes no server row` (`calls` has no create); `title typed offline is kept`; `status line: Not saved yet then Saved`; `a stored conflict meets the sheet on open` (keep mine → server has mine; use theirs → theirs kept); `reopening offline shows the queued words`; `a failed photo upload is held until dismissed` (pump 10 s → card still there; Retry online → photo block); `the 11th photo never uploads` (flag off too); large text 2.0 on the entry screen with the status line and held-photo card → no overflow; existing `journal_entry_screen_test.dart` and `reflection_journal_screen_test.dart` unchanged and green (flag off).
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** `flutter test test/features/reflection_journal` → PASS. **Step 5:** uncommitted.

---

## Wave C — Search and cheap fixes (Tasks 10–12)

### Task 10: Search your entries (UI)

**Files:** Create `lib/features/reflection_journal/presentation/widgets/journal_search.dart`; Modify `.../screens/reflection_journal_screen.dart` (field atop the Entries tab, flag on, outside-tap unfocus); Test `test/features/reflection_journal/journal_search_test.dart`.

**Interfaces:** `JournalSearchField` (the `SearchFormField`, hint "Search your entries") and `JournalSearchResults({required String query})`: 300 ms debounce, `repo.searchEntries`, results as `JournalEntryRow`-style rows (title, `MyDateFormat` date, excerpt with the query in bold, case-insensitive) in an `AnimatedKeyedColumn`, "Show more" `AppButton` while `hasMore` (keyset on the last `createdAt`); empty → `EmptyStateWidget(type: noResults)`; failure → "Search needs a connection." with Try again; pending local entries → the note "Entries not saved yet aren't searched until they are."; tapping a hit opens the entry and refreshes the list. While a query is typed the date sections and privacy card are replaced by results; clearing restores them. The tab is wrapped in `GestureDetector(onTap: unfocus, excludeFromSemantics: true, behavior: translucent)`.

- [ ] **Step 1: Failing tests:** typing 'walk' shows the matching entry with its excerpt and hides non-matches; the bold span equals the matched text; no results → no-results state; offline → "Search needs a connection."; 25 hits → 20 then "Show more" → 25; flag off → no search field; tapping outside unfocuses; large text 2.0 → no overflow; a screen reader reads the hit as title, date and excerpt.
- [ ] **Step 2–4:** FAIL → implement → PASS. **Step 5:** uncommitted.

### Task 11: Cheap fixes (I-4, M-5, M-13)

**Files:** Modify `reflection_journal_repository.dart` (`getEntries`), `reflection_journal_providers.dart` (`togglePin`), `reflection_journal_screen.dart` (help tooltip); Test `test/features/reflection_journal/journal_cheap_fixes_test.dart`.

- `getEntries()` → at most one `JournalEntry`: the newest of `list_journal_entries(p_limit: 1)`'s pinned + entries, `content` = its snippet (never full text). Callers (`conversations_home_cards.dart`, `me_providers.dart`) only read `firstOrNull` / `isNotEmpty` — unchanged.
- `togglePin` unpin: when the list `hasMore` and the entry is older than the last loaded entry, it is not appended (it comes back in its page); `loadMore`'s cursor stays the last loaded entry.
- The help button tooltip "Journal help" (was "Tags").

- [ ] **Step 1: Failing tests:** the repository's `getEntries` against a stubbed RPC returns one entry with a snippet `content` ≤ 80 chars (test through a `ReflectionJournalRepository` subclass overriding `listEntries`); unpin an old entry with more pages → load more → no entry skipped; `find.byTooltip('Journal help')` finds one, `'Tags'` none.
- [ ] **Step 2–4:** FAIL → implement → PASS. **Step 5:** uncommitted.

### Task 12: User manual, docs flag, final run, report

**Files:** Modify `lib/app/documentations/user_manual/data/reflection_journal_docs.dart` (a "Saving and search" content passage behind `journalOfflineSearch`; the "tags, search, exports" line drops "search" when it's on), `manual_documentation_registry.dart` (`'journalOfflineSearch': ['journal_offline_search']` in `_passageFlags`), `test/app/documentations/documentation_registry_flags_test.dart` (allow-list gains `'journal_offline_search'`), `test/app/documentations/reflection_journal_docs_flags_test.dart` (on/off cases). Create `.superpowers/sdd/2026-12-05-journal-offline-search/report.md`.

Copy (passage): "Your writing is kept on this phone, locked, until it reaches your journal. If you're offline, \"Not saved yet\" shows at the top; it saves by itself when you're back. If you changed the same part on another device, you'll be asked which to keep the next time you open the entry. Search your entries from the top of the Entries tab (it needs a connection). Nothing you write is ever shared."

- [ ] **Step 1: Failing docs test** (flag off: no "Not saved yet"; on: contains it and "Search your entries").
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Final run:** `flutter test test/features/reflection_journal test/features/planning test/core test/architecture test/app/documentations` (only the 3 healing goldens / the 00:00–03:00 planning_recent motion tests may fail; a file timing out under load is re-run alone) and the contracts runner; write the report (tasks, migrations, rulings, shared files, owner to-dos). Stop — no final review.
