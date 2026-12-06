// Search your entries (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 10):
// the writer's own entries only (search_journal_entries is owner-only), on
// the server, so it needs a connection. Nothing searched is logged. The
// field, prompt, skeleton, paging and hit row are the shared notes search
// (core/notes/note_search.dart), as the couples journal's.
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/notes/note_date_sections.dart';
import 'package:attune/core/notes/note_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/journal_note.dart';
import '../providers/journal_sync.dart';
import '../providers/reflection_journal_providers.dart';

/// The search field, in the app bar in place of the title while the
/// journal is in search (the search circle opens it).
class JournalSearchField extends StatelessWidget {
  const JournalSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onCancel,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => NoteSearchField(
    hintText: 'Search your entries',
    controller: controller,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    onCancel: onCancel,
  );
}

/// Search before anything is typed: what it covers, in the list's place.
class JournalSearchPrompt extends StatelessWidget {
  const JournalSearchPrompt({super.key});

  @override
  Widget build(BuildContext context) => const NoteSearchPrompt(
    title: 'Search your journal',
    subtitle: 'Find words in your titles and writing. Only you can search your entries, and it needs a connection.',
  );
}

/// What matches [query], newest first, 20 at a time.
class JournalSearchResults extends ConsumerWidget {
  const JournalSearchResults({super.key, required this.query, required this.onOpen, this.runNow = 0});
  final String query;
  final ValueChanged<String> onOpen;

  /// Bumped to search again at once (the Search key; back from an entry).
  final int runNow;

  static const debounce = NoteSearchResults.debounce;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(journalPendingEntriesProvider).isNotEmpty;
    final now = DateTime.now();
    return NoteSearchResults<JournalSearchHit>(
      query: query,
      runNow: runNow,
      failedSubtitle: 'Your entries are still here when you clear the search.',
      note: pending
          ? Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, Spacing.sm),
              child: Text(
                "Entries not saved yet aren't searched until they are.",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            )
          : null,
      fetch: (q, after) async {
        final page = await ref
            .read(reflectionJournalRepositoryProvider)
            .searchEntries(q, before: after?.summary.createdAt);
        return (hits: page.results, hasMore: page.hasMore);
      },
      idOf: (h) => h.summary.id,
      rowBuilder: (context, hit, last) => JournalSearchHitRow(
        hit: hit,
        query: query.trim(),
        now: now,
        last: last,
        onTap: () => onOpen(hit.summary.id),
      ),
    );
  }
}

/// One hit: its title, the day written, and the words around the match
/// with the match in bold.
class JournalSearchHitRow extends StatelessWidget {
  const JournalSearchHitRow({
    super.key,
    required this.hit,
    required this.query,
    required this.now,
    required this.last,
    required this.onTap,
  });

  final JournalSearchHit hit;
  final String query;
  final DateTime now;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NoteSearchHitRow(
    title: hit.summary.displayTitle,
    subtitle: noteRowDate(hit.summary.createdAt, now),
    excerpt: hit.excerpt,
    query: query,
    last: last,
    onTap: onTap,
  );
}
