# Personal journal: never lose writing, and find it again

Date: 2026-12-05. Audit: `.superpowers/sdd/2026-12-05-journal-audit.md` (finding ids I-n / M-n below refer to it).

## Intent and the why

The owner asked whether the personal Reflection Journal needs the multi-round upgrade the couples journal got. It doesn't. It has one job: write privately, find it again, and get a gentle reflection. One round covers it: make sure writing is never lost, and let people search their own entries. The audit found that writing can be lost today (data-loss risk HIGH), so this round is mostly about saving.

## Goals

1. **Writing is never lost.** This covers no signal, flaky signal, leaving an entry, closing the app, another device editing the same entry, and very long entries. Text is kept on the device, encrypted, until the server has it. (I-1, I-2, I-3, M-1, M-3)
2. **A new entry can be started with no signal.** (Today it needs the network.) Empty "New entry" rows stop piling up. (M-6)
3. **The person can see what's not saved yet.** A quiet "Not saved yet" / "Saved" state, and no snackbar flashing every second. Once text is synced, the reflection and the crisis check run on the text that actually synced. (I-6)
4. **Two devices never silently overwrite each other.** The title gets the same version check as text blocks. A conflict found while syncing is kept and shown on the existing conflict sheet the next time the entry is opened. (M-2, part of I-1)
5. **Search your own entries.** Search across title and text, private to the owner, with a short excerpt around each match. It works online only. It uses the one universal `SearchFormField`.
6. **Cheap fixes on the same paths:**
   - Orphaned private photos are swept. (I-5)
   - The Conversations row and the Me home stop downloading every entry. (I-4)
   - Unpinning no longer breaks paging. (M-5)
   - The journal cache and queue are wiped at sign-out and quick exit. (M-9)
   - The old unversioned create/update RPCs are revoked. (M-11)
   - The help button's screen-reader label no longer says "Tags". (M-13)
   - A picked photo is held until the person dismisses it. (M-4)

## Non-goals

- Tags, moods, streaks, reminders, or "you haven't written in a while" prompts. These go against the no-guilt rule, and moods duplicate the reflection.
- Queueing photos offline. Photos stay online-only; a picked photo is held, not lost.
- Offline search.
- The Gemini outage text (M-7), Patterns counting edits (M-8), the image cache after delete (M-10), an entry cap (M-12), RTL (M-14). All are deferred.

## Anti-goals (a failure even if it works)

- Journal text stored anywhere unencrypted on the device, or readable by the next account on the same phone.
- Journal content in any push, log, analytics event or notification.
- Synced text skipping the crisis check. With `journal_ai_insights` off, the reflection call is the only self-harm check.
- A Planning regression. The note editor (`NoteTextBlock` / `NoteTextSaver`) is shared, so Planning's tests must stay unedited and green.

## Constraints

- These rules apply as in the Planning rounds:
  - work on main, with no commits until the owner says;
  - migrations each get a grants sibling, timestamped after the latest migration;
  - SQL contracts run only on local attune_spec3a;
  - never `dart format` existing files;
  - no backward compatibility (pre-launch);
  - reuse shared widgets;
  - one flag, `journal_offline_search`, seeded ON;
  - an Opus builder, an Opus final review, and one fix pass.
- Don't touch Games, Opinions, Profile or `auth_exports.dart`.

## Approaches

1. **Journal-only outbox, modelled on Planning's (chosen).** A small queue for the journal: the same queue/retry/lock logic, stored with the story outbox's encryption (`ChatCacheCipher`), keyed by user and wiped at sign-out and quick exit. It holds one pending save per block, using ids made on the device. Why: Planning's outbox can't be reused as it is. Its ops need a relationship id, and it stores plain text in SharedPreferences under one key shared by all accounts. Generalising it would put Planning at risk.
2. **Generalise Planning's outbox into core.** This leaves one queue, but it means editing a reviewed, shipped file that both journals rely on, and changing how it stores data. Rejected because the regression risk outweighs the benefit.
3. **Local-first database (Drift) for the journal.** This is the strongest offline model, but it's far bigger than the problem and adds a second source of truth. Rejected.

## The design (decided)

- **Server:**
  - entry creation is safe to repeat, using a client-made id;
  - a save recognises its own text that already landed, so a retry isn't a conflict;
  - the title is version-checked;
  - a single call splits a block in one step (fixes I-3);
  - long text is split into blocks automatically before it reaches the cap (fixes I-2);
  - a search RPC that is owner-only and SECURITY DEFINER, matching substrings with `%`, `_` and `\` escaped as chat search does, and returning summaries plus an excerpt, paged;
  - an orphan-photo sweep, also run at entry purge and account deletion;
  - the old create/update RPCs are revoked.
- **Client:**
  - an encrypted journal outbox;
  - drafts on the device for new entries;
  - sync when connectivity returns, when the app resumes, and when an entry is opened;
  - conflicts are kept;
  - one reflection call after an entry's queued text lands;
  - the "Not saved yet" state;
  - a search screen.

## Left to the builder

RPC names and shapes, the exact copy within the rules above, how the outbox is stored inside the encrypted store, how sync is debounced, the search excerpt length, and the task order. The rough wave order is: server, then client saving, then search and the cheap fixes.
