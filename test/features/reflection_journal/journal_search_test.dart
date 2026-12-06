// Search your entries (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 10).
import 'package:attune/core/widgets/search_text_field.dart';
import 'package:attune/features/reflection_journal/presentation/screens/journal_entry_screen.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_journal.dart';
import 'support/journal_offline_support.dart';
import 'support/journal_test_app.dart';

Finder get _field => find.descendant(of: find.byType(SearchFormField), matching: find.byType(TextField));

Future<void> _search(WidgetTester t, String q) async {
  await t.enterText(_field, q);
  await t.pump(JournalSearchResults.debounce);
  await t.pumpAndSettle();
}

/// The bold spans of every hit's excerpt.
List<String> _bold(WidgetTester t) => [
  for (final r in t.widgetList<RichText>(find.descendant(of: find.byType(JournalSearchResults), matching: find.byType(RichText))))
    ...() {
      final out = <String>[];
      r.text.visitChildren((s) {
        if (s is TextSpan && s.style?.fontWeight == FontWeight.w700 && s.text != null) out.add(s.text!);
        return true;
      });
      return out;
    }(),
];

void main() {
  late FakeJournalRepository repo;

  setUp(() {
    repo = FakeJournalRepository(now: DateTime.now());
    final now = DateTime.now();
    repo.addEntry(title: 'Sunday', text: 'A long Walk by the river', createdAt: now.subtract(const Duration(days: 2)));
    repo.addEntry(title: 'Work', text: 'Meetings all day', createdAt: now.subtract(const Duration(days: 3)));
  });

  testWidgets('typing finds the entry, with its excerpt; others hide', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    expect(find.text('Work'), findsOneWidget);
    await _search(t, 'walk');
    expect(repo.searches.last.$1, 'walk');
    expect(find.descendant(of: find.byType(JournalSearchResults), matching: find.text('Sunday')), findsOneWidget);
    expect(find.text('Work'), findsNothing);
    expect(_bold(t), ['Walk']); // as written, case kept
    await t.tap(find.text('Sunday'));
    await t.pumpAndSettle();
    expect(find.byType(JournalEntryScreen), findsOneWidget);
  });

  testWidgets('clearing the search brings the list back', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await _search(t, 'walk');
    await _search(t, '');
    expect(find.text('Work'), findsOneWidget);
    expect(find.byType(JournalSearchResults), findsNothing);
  });

  testWidgets('no matches', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await _search(t, 'zebra');
    expect(find.text('No matches'), findsOneWidget);
  });

  testWidgets('offline: search needs a connection, Try again', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    repo.offline = true;
    await _search(t, 'walk');
    expect(find.text('Search needs a connection.'), findsOneWidget);
    repo.offline = false;
    await t.tap(find.text('Try again'));
    await t.pumpAndSettle();
    expect(find.text('Search needs a connection.'), findsNothing);
    expect(find.descendant(of: find.byType(JournalSearchResults), matching: find.text('Sunday')), findsOneWidget);
  });

  testWidgets('25 hits: 20, then Show more', (t) async {
    final now = DateTime.now();
    for (var i = 0; i < 25; i++) {
      repo.addEntry(title: 'Lake $i', text: 'lake swim', createdAt: now.subtract(Duration(days: 10 + i)));
    }
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await _search(t, 'lake');
    expect(find.byType(JournalSearchHitRow, skipOffstage: false), findsNWidgets(20));
    await t.scrollUntilVisible(find.text('Show more'), 300, scrollable: find.descendant(of: find.byType(JournalSearchResults), matching: find.byType(Scrollable)).first);
    await t.tap(find.text('Show more'));
    await t.pumpAndSettle();
    expect(find.byType(JournalSearchHitRow, skipOffstage: false), findsNWidgets(25));
    expect(find.text('Show more', skipOffstage: false), findsNothing);
    expect(repo.searches.last.$2, isNotNull); // keyset: before the last one shown
  });

  testWidgets('flag off: no search field', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal(on: false).overrides);
    expect(find.byType(SearchFormField), findsNothing);
  });

  testWidgets('a tap outside the field puts the keyboard away', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await t.tap(_field);
    await t.pump();
    bool focused() => t.widget<EditableText>(find.descendant(of: find.byType(SearchFormField), matching: find.byType(EditableText))).focusNode.hasFocus;
    expect(focused(), isTrue);
    await t.tapAt(t.getBottomLeft(find.byType(Scaffold).first) + const Offset(20, -200));
    await t.pump();
    expect(focused(), isFalse);
  });

  testWidgets('a screen reader hears title, date and excerpt', (t) async {
    final handle = t.ensureSemantics();
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await _search(t, 'walk');
    final label = t.getSemantics(find.byType(JournalSearchHitRow)).label;
    expect(label, contains('Sunday'));
    expect(label, contains('A long Walk by the river'));
    expect(label.split(', ').length, greaterThanOrEqualTo(3));
    handle.dispose();
  });

  testWidgets('large text: no overflow', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await _search(t, 'walk');
    expect(t.takeException(), isNull);
    await _search(t, 'zebra');
    expect(t.takeException(), isNull);
  });
}
