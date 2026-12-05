// Owner 2026-12-04: pinning or deleting a journal entry never makes the
// list jump. A deleted entry closes up (its section too, when it was the
// last), and a pinned one glides up into Pinned (unpinned, back down).
// Each test looks mid-animation: before this work the row was already
// gone, or already at its new place.
import 'package:attune/features/reflection_journal/presentation/widgets/journal_entry_row.dart';
import 'package:attune/features/reflection_journal/presentation/screens/journal_entry_screen.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_photo_block.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_journal.dart';
import 'support/journal_test_app.dart';

/// Refuses every block remove (offline, or the server said no).
class _RefusingRepo extends FakeJournalRepository {
  _RefusingRepo() : super(now: DateTime.now());

  @override
  Future<void> deleteBlock(String blockId) async => throw Exception('offline');
}

/// The copy of a row flying between sections.
final _traveller = find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == '_Traveller',
);

double _y(WidgetTester t, String text) =>
    t.getTopLeft(find.text(text).first).dy;

Future<void> _menu(WidgetTester t, String row, String action) async {
  await t.longPress(find.text(row));
  await t.pumpAndSettle();
  await t.tap(find.text(action));
  await t.pump();
  await t.pump();
}

FakeJournalRepository _repo() {
  final now = DateTime.now();
  final repo = FakeJournalRepository(now: now);
  repo.addEntry(
    title: 'First',
    text: 'a',
    createdAt: now.subtract(const Duration(minutes: 1)),
  );
  repo.addEntry(
    title: 'Second',
    text: 'b',
    createdAt: now.subtract(const Duration(minutes: 2)),
  );
  repo.addEntry(
    title: 'Older',
    text: 'c',
    createdAt: now.subtract(const Duration(days: 40)),
  );
  return repo;
}

void main() {
  testWidgets('Pin glides the entry up into Pinned, in real time', (t) async {
    await pumpJournal(t, repo: _repo());
    final from = _y(t, 'Older');
    await _menu(t, 'Older', 'Pin');
    await t.pump(const Duration(milliseconds: 120));
    final flying = find.descendant(
      of: _traveller,
      matching: find.text('Older'),
    );
    expect(
      flying,
      findsOneWidget,
      reason: 'it travels, not closes here and pops up there',
    );
    final mid = t.getTopLeft(flying).dy;
    await t.pumpAndSettle();
    final to = _y(t, 'Older');
    expect(to, lessThan(from));
    expect(mid, inExclusiveRange(to, from));
    expect(find.text('Older'), findsOneWidget);
  });

  testWidgets('Delete closes the row up; the entries below rise smoothly', (
    t,
  ) async {
    await pumpJournal(t, repo: _repo());
    final below = _y(t, 'Older');
    await _menu(t, 'Second', 'Delete');
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('Second'), findsOneWidget, reason: 'still closing');
    final mid = _y(t, 'Older');
    await t.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
    expect(mid, inExclusiveRange(_y(t, 'Older'), below));
    await t.pump(JournalEntryRow.undoWindow); // the purge timer runs out
  });

  testWidgets('deleting the only entry of a section closes the section too', (
    t,
  ) async {
    await pumpJournal(t, repo: _repo());
    await _menu(t, 'Older', 'Delete');
    await t.pump(const Duration(milliseconds: 100));
    expect(
      find.text('Older'),
      findsOneWidget,
      reason: 'its section closes, it does not vanish',
    );
    await t.pumpAndSettle();
    expect(find.text('Older'), findsNothing);
    await t.pump(JournalEntryRow.undoWindow); // the purge timer runs out
  });

  testWidgets('inside an entry, a removed photo folds away before it goes', (
    t,
  ) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final e = repo.addEntry(title: 'Pics', text: 'x', photo: true);
    await pumpJournal(
      t,
      repo: repo,
      initial: '/journalEntry',
      extra: JournalEntryArgs(entryId: e.id),
    );
    await t.tap(find.byTooltip('Options for photo'));
    await t.pumpAndSettle();
    await t.tap(find.text('Remove'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    expect(find.byType(JournalPhotoBlock), findsOneWidget, reason: 'folding');
    final fold = t.widget<SizeTransition>(
      find
          .ancestor(
            of: find.byType(JournalPhotoBlock),
            matching: find.byType(SizeTransition),
          )
          .first,
    );
    expect(fold.sizeFactor.value, inExclusiveRange(0, 1));
    await t.pumpAndSettle();
    expect(find.byType(JournalPhotoBlock), findsNothing);
    expect(repo.blocks[e.id]!.where((b) => b.isPhoto), isEmpty);
  });

  testWidgets('a photo remove the server refuses grows back, never pops', (
    t,
  ) async {
    final repo = _RefusingRepo();
    final e = repo.addEntry(title: 'Pics', text: 'x', photo: true);
    await pumpJournal(
      t,
      repo: repo,
      initial: '/journalEntry',
      extra: JournalEntryArgs(entryId: e.id),
    );
    await t.tap(find.byTooltip('Options for photo'));
    await t.pumpAndSettle();
    await t.tap(find.text('Remove'));
    await t.pump();
    await t.pump(const Duration(seconds: 1)); // folded; the server refuses
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    final grow = t.widget<SizeTransition>(
      find
          .ancestor(
            of: find.byType(JournalPhotoBlock),
            matching: find.byType(SizeTransition),
          )
          .first,
    );
    expect(grow.sizeFactor.value, inExclusiveRange(0, 1));
    await t.pumpAndSettle();
    expect(find.byType(JournalPhotoBlock), findsOneWidget);
  });

  testWidgets(
    'deleting the last entry closes it, then the empty state fades in',
    (t) async {
      final repo = FakeJournalRepository(now: DateTime.now());
      repo.addEntry(title: 'Only', text: 'a');
      await pumpJournal(t, repo: repo);
      await _menu(t, 'Only', 'Delete');
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text('Only'), findsOneWidget, reason: 'still closing');
      await t.pumpAndSettle();
      expect(find.text('Only'), findsNothing);
      final empty = find.byKey(const ValueKey('journal-empty'));
      expect(empty, findsOneWidget);
      await t.pump(JournalEntryRow.undoWindow); // the purge timer runs out
    },
  );

  testWidgets('the empty state fades in rather than swapping in at once', (
    t,
  ) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    repo.addEntry(title: 'Only', text: 'a');
    await pumpJournal(t, repo: repo);
    await _menu(t, 'Only', 'Delete');
    final empty = find.byKey(const ValueKey('journal-empty'));
    var sawFading = false;
    for (var i = 0; i < 20 && !sawFading; i++) {
      await t.pump(const Duration(milliseconds: 40));
      if (empty.evaluate().isEmpty) continue;
      final fade = t.widget<FadeTransition>(
        find.ancestor(of: empty, matching: find.byType(FadeTransition)).first,
      );
      sawFading = fade.opacity.value > 0 && fade.opacity.value < 1;
    }
    expect(sawFading, isTrue);
    await t.pumpAndSettle();
    await t.pump(JournalEntryRow.undoWindow);
  });

  testWidgets('300 entries: only the rows on screen are built; pin animates', (
    t,
  ) async {
    final now = DateTime.now();
    final repo = FakeJournalRepository(now: now);
    for (var i = 0; i < 300; i++) {
      repo.addEntry(
        title: 'Entry $i',
        text: 'x',
        createdAt: now.subtract(Duration(days: 31 * i, minutes: i)),
      );
    }
    await pumpJournal(t, repo: repo);
    final built = find.byType(JournalEntryRow, skipOffstage: false);
    expect(built, findsWidgets);
    expect(
      built.evaluate().length,
      lessThan(40),
      reason: 'built lazily, not all loaded rows at once',
    );
    await _menu(t, 'Entry 2', 'Pin');
    await t.pump(const Duration(milliseconds: 120));
    expect(
      find.descendant(of: _traveller, matching: find.text('Entry 2')),
      findsOneWidget,
    );
    await t.pumpAndSettle();
    expect(_y(t, 'Entry 2'), lessThan(_y(t, 'Entry 0')));
  });
}
