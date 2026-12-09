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

/// The search field: it lives in the app bar, in place of the title.
Finder get _field => find.descendant(
  of: find.descendant(of: find.byType(AppBar), matching: find.byType(SearchFormField)),
  matching: find.byType(TextField),
);

/// The search circle in the app bar, beside the help circle.
Finder get _searchIcon => find.byTooltip('Search entries');

/// Opens search from the app bar's search circle (it starts closed).
Future<void> _open(WidgetTester t) async {
  if (_field.evaluate().isNotEmpty) return;
  await t.tap(_searchIcon);
  await t.pumpAndSettle();
}

bool _focused(WidgetTester t) =>
    t.widget<EditableText>(find.descendant(of: find.byType(SearchFormField), matching: find.byType(EditableText))).focusNode.hasFocus;

Future<void> _search(WidgetTester t, String q) async {
  await _open(t);
  await t.enterText(_field, q);
  await t.pump(); // the results open and start the typing pause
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
    repo.addEntry(title: 'Riverside', text: 'A long Walk by the river', createdAt: now.subtract(const Duration(days: 2)));
    repo.addEntry(title: 'Work', text: 'Meetings all day', createdAt: now.subtract(const Duration(days: 3)));
  });

  testWidgets('typing finds the entry, with its excerpt; others hide', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    expect(find.text('Work'), findsOneWidget);
    await _search(t, 'walk');
    expect(repo.searches.last.$1, 'walk');
    expect(find.descendant(of: find.byType(JournalSearchResults), matching: find.text('Riverside')), findsOneWidget);
    expect(find.text('Work'), findsNothing);
    expect(_bold(t), ['Walk']); // as written, case kept
    await t.tap(find.text('Riverside'));
    await t.pumpAndSettle();
    expect(find.byType(JournalEntryScreen), findsOneWidget);
  });

  testWidgets('clearing the field goes back to the search prompt', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await _search(t, 'walk');
    await _search(t, '');
    // Still searching: the prompt, not the list (Cancel brings that back).
    expect(find.byType(JournalSearchResults), findsNothing);
    expect(find.text('Search your journal'), findsOneWidget);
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
    expect(find.descendant(of: find.byType(JournalSearchResults), matching: find.text('Riverside')), findsOneWidget);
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
    await t.ensureVisible(find.text('Show more'));
    await t.pumpAndSettle();
    await t.tap(find.text('Show more'));
    await t.pumpAndSettle();
    expect(find.byType(JournalSearchHitRow, skipOffstage: false), findsNWidgets(25));
    expect(find.text('Show more', skipOffstage: false), findsNothing);
    expect(repo.searches.last.$2, isNotNull); // keyset: before the last one shown
  });

  testWidgets('flag off: no search field and no search circle', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal(on: false).overrides);
    expect(find.byType(SearchFormField), findsNothing);
    expect(_searchIcon, findsNothing);
  });

  testWidgets('the search circle turns the bar into the field, focused; tabs, help and New entry step aside', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    expect(find.byType(SearchFormField), findsNothing);
    expect(find.descendant(of: find.byType(AppBar), matching: _searchIcon), findsOneWidget);
    await t.tap(_searchIcon);
    await t.pumpAndSettle();
    expect(_field, findsOneWidget);
    expect(_focused(t), isTrue);
    expect(find.text('Personal reflection journal'), findsNothing);
    expect(find.text('Patterns'), findsNothing);
    expect(find.byTooltip('Journal help'), findsNothing);
    expect(_searchIcon, findsNothing);
    expect(find.byTooltip('New entry'), findsNothing);
    // Before anything is typed: what search covers, not the list.
    expect(find.text('Search your journal'), findsOneWidget);
    expect(find.text('Work'), findsNothing);
  });

  testWidgets('Cancel closes search: title, tabs, list and circles come back; it opens empty next time', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await _search(t, 'walk');
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(find.byType(SearchFormField), findsNothing);
    expect(find.byType(JournalSearchResults), findsNothing);
    expect(find.text('Personal reflection journal'), findsOneWidget);
    expect(find.text('Patterns'), findsWidgets);
    expect(find.text('Work'), findsOneWidget);
    expect(_searchIcon, findsOneWidget);
    expect(find.byTooltip('New entry'), findsOneWidget);
    await _open(t);
    expect(t.widget<TextField>(_field).controller!.text, isEmpty);
  });

  testWidgets('back closes search, not the journal', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await _search(t, 'walk');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(SearchFormField), findsNothing);
    expect(find.text('Personal reflection journal'), findsOneWidget);
    expect(find.text('Work'), findsOneWidget);
  });

  testWidgets("the keyboard's search key searches at once", (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await _open(t);
    await t.enterText(_field, 'walk');
    await t.pump(); // the next frame: nobody types and presses Search in one
    await t.testTextInput.receiveAction(TextInputAction.search);
    // Well inside the 300 ms typing pause: the Search key did not wait.
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(find.descendant(of: find.byType(JournalSearchResults), matching: find.text('Riverside')), findsOneWidget);
    await t.pumpAndSettle();
  });

  testWidgets('from Patterns: search over the whole page, and Cancel goes back to Patterns', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await t.tap(find.text('Patterns').first);
    await t.pumpAndSettle();
    await _search(t, 'walk');
    expect(find.descendant(of: find.byType(JournalSearchResults), matching: find.text('Riverside')), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    final tabs = DefaultTabController.maybeOf(t.element(find.text('Patterns').first)) ??
        t.widget<TabBar>(find.byType(TabBar)).controller!;
    expect(tabs.index, 1);
  });

  testWidgets('opening a hit and coming back keeps the search', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await _search(t, 'walk');
    await t.tap(find.descendant(of: find.byType(JournalSearchResults), matching: find.text('Riverside')));
    await t.pumpAndSettle();
    expect(find.byType(JournalEntryScreen), findsOneWidget);
    t.state<NavigatorState>(find.byType(Navigator).first).pop();
    await t.pumpAndSettle();
    expect(t.widget<TextField>(_field).controller!.text, 'walk');
    expect(find.descendant(of: find.byType(JournalSearchResults), matching: find.text('Riverside')), findsOneWidget);
  });

  testWidgets('a tap outside the field puts the keyboard away', (t) async {
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await _open(t);
    expect(_focused(t), isTrue);
    await t.tap(find.text('Search your journal'));
    await t.pump();
    expect(_focused(t), isFalse);
  });

  testWidgets('a screen reader hears title, date and excerpt', (t) async {
    final handle = t.ensureSemantics();
    await pumpJournal(t, repo: repo, overrides: OfflineJournal().overrides);
    await _search(t, 'walk');
    final label = t.getSemantics(find.byType(JournalSearchHitRow)).label;
    expect(label, contains('Riverside'));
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
