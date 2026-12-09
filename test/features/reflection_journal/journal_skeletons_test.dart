// Loading looks (owner 2026-12-06): what is on its way shows as a skeleton
// shaped like it, never a spinner.
import 'dart:async';

import 'package:attune/core/notes/note_entry_skeleton.dart';
import 'package:attune/core/notes/note_search.dart';
import 'package:attune/core/widgets/schimmer_skeleton.dart';
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/features/reflection_journal/presentation/screens/journal_entry_screen.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_journal.dart';
import 'support/journal_offline_support.dart';
import 'support/journal_test_app.dart';

void main() {
  late FakeJournalRepository repo;
  late String sunday;

  setUp(() {
    repo = FakeJournalRepository(now: DateTime.now());
    sunday =
        repo
            .addEntry(
              title: 'Sunday',
              text: 'A long Walk by the river',
              createdAt: DateTime.now().subtract(const Duration(days: 2)),
            )
            .id;
  });

  testWidgets('search results on their way: skeleton rows, then the hits', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    repo.searchGate = Completer<void>();
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await t.tap(find.byTooltip('Search entries'));
    await t.pumpAndSettle();
    await t.enterText(
      find.descendant(
        of: find.byType(SearchFormField),
        matching: find.byType(TextField),
      ),
      'walk',
    );
    await t.pump(); // the results area opens and starts its typing pause
    await t.pump(JournalSearchResults.debounce);
    await t.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(NoteSearchSkeleton), findsOneWidget);
    expect(find.bySemanticsLabel('Searching'), findsOneWidget);
    repo.searchGate!.complete();
    await t.pumpAndSettle();
    expect(find.byType(NoteSearchSkeleton), findsNothing);
    expect(find.byType(JournalSearchHitRow), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('an entry opening: the note page skeleton, then the entry', (
    t,
  ) async {
    repo.detailGate = Completer<void>();
    await pumpJournal(
      t,
      repo: repo,
      initial: '/journalEntry',
      extra: JournalEntryArgs(entryId: sunday),
    );
    await t.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(NoteEntrySkeleton), findsOneWidget);
    repo.detailGate!.complete();
    await t.pumpAndSettle();
    expect(find.byType(NoteEntrySkeleton), findsNothing);
    expect(find.text('Sunday'), findsWidgets);
  });

  testWidgets('Patterns loading: a skeleton card, not a spinner', (t) async {
    repo.patternsGate = Completer<void>();
    await pumpJournal(t, repo: repo);
    await t.tap(find.text('Patterns').first);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(SchimmerSkeleton), findsWidgets);
    repo.patternsGate!.complete();
    await t.pumpAndSettle();
    expect(find.byType(SchimmerSkeleton), findsNothing);
  });
}
