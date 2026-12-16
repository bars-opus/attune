// Search the couples journal (owner 2026-12-06), as the personal journal's
// search: the couple's plans whose title, writing or list items hold the
// words, on the server (search_planning_entries, both partners only), so
// it needs a connection. Secret things (a gift claimed, a private idea)
// are never searched. Shares the notes search (core/notes/note_search.dart).
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/notes/note_search.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/planning_models.dart';
import '../planning_providers.dart';
import '../planning_ui.dart';

/// The search field, in the app bar while the journal is in search.
class PlanningSearchField extends StatelessWidget {
  const PlanningSearchField({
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
    hintText: AppLocalizations.of(context)!.planning_searchHint,
    controller: controller,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    onCancel: onCancel,
  );
}

/// Search before anything is typed: what it covers.
class PlanningSearchPrompt extends StatelessWidget {
  const PlanningSearchPrompt({super.key});

  @override
  Widget build(BuildContext context) => NoteSearchPrompt(
    title: AppLocalizations.of(context)!.planning_searchPromptTitle,
    subtitle: AppLocalizations.of(context)!.planning_searchPromptSubtitle,
  );
}

/// The plans matching [query], newest activity first, 20 at a time.
class PlanningSearchResults extends ConsumerWidget {
  const PlanningSearchResults({
    super.key,
    required this.relationshipId,
    required this.query,
    required this.onOpen,
    this.runNow = 0,
  });
  final String relationshipId;
  final String query;
  final ValueChanged<PlanningRecentEntry> onOpen;

  /// Bumped to search again at once (the Search key; back from a plan).
  final int runNow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    return NoteSearchResults<PlanningSearchHit>(
      query: query,
      runNow: runNow,
      failedSubtitle: AppLocalizations.of(context)!.planning_searchFailedSubtitle,
      fetch: (q, after) async {
        final page = await ref.read(planningRepositoryProvider).searchEntries(relationshipId, q, after: after);
        return (hits: page.results, hasMore: page.hasMore);
      },
      idOf: (h) => h.recent.entry.id,
      rowBuilder: (context, hit, last) {
        final entry = hit.recent.entry;
        return NoteSearchHitRow(
          title: entry.title,
          // The category and when it was last worked on, as in Recent.
          subtitle: MyDateFormat.join([hit.recent.categoryName, planningRowDate(entry.lastActivityAt, now)]),
          excerpt: hit.excerpt,
          query: query.trim(),
          last: last,
          trailing: entry.hasNew ? const PlanningNewDot() : null,
          onTap: () => onOpen(hit.recent),
        );
      },
    );
  }
}
