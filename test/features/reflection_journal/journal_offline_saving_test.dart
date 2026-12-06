// Saving through the journal's outbox (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 8).
import 'package:attune/features/planning/presentation/widgets/note_text_block.dart';
import 'package:attune/features/planning/presentation/widgets/planning_ribbon.dart';
import 'package:attune/features/reflection_journal/data/models/journal_analysis.dart';
import 'package:attune/features/reflection_journal/data/outbox/journal_outbox_store.dart';
import 'package:attune/features/reflection_journal/presentation/providers/journal_sync.dart';
import 'package:attune/features/reflection_journal/presentation/providers/reflection_journal_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/features/reflection_journal/presentation/screens/journal_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' show ChangeSource;
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_journal.dart';
import 'support/journal_offline_support.dart';
import 'support/journal_test_app.dart';

Future<void> _type(WidgetTester t, String text, {int block = 0}) async {
  t.state<NoteTextBlockState>(find.byType(NoteTextBlock).at(block)).controller.replaceText(
      0, 0, text, TextSelection.collapsed(offset: text.length));
  await t.pump();
}

Future<void> _back(WidgetTester t) async {
  t.state<NavigatorState>(find.byType(Navigator).first).pop();
  await t.pumpAndSettle();
}

Finder _ribbon(String label) => find.descendant(of: find.byType(PlanningRibbon), matching: find.text(label));

/// An outbox that can't keep anything (the disk refused): every write false.
class _RefusingSync extends JournalSync {
  _RefusingSync(FakeJournalRepository repo, OfflineJournal off)
      : super(store: JournalOutboxStore.forTesting(off.backend), repo: repo, userId: fakeJournalUser, onAnalysis: (_, JournalAnalysis __) {});
  @override
  bool get available => true;
  @override
  Future<bool> saveText(String entryId, String blockId, int baseVersion, List<Map<String, dynamic>> ops, {snapshot}) async => false;
  @override
  Future<bool> split(String entryId, String blockId, int baseVersion, List<List<Map<String, dynamic>>> chunks, List<String> tailIds, {snapshot}) async => false;
  @override
  Future<NoteSaveResult> saveTextNow(String entryId, String blockId, int baseVersion, List<Map<String, dynamic>> ops, {snapshot}) async =>
      throw StateError('journal outbox unavailable');
  @override
  Future<bool> saveTitle(String entryId, int baseVersion, String? title, {bool ifUntitled = false, snapshot}) async => false;
}

void main() {
  testWidgets('offline typing is kept and no error flashes', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final e = repo.addEntry(title: 'Bus', text: '');
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, initial: '/journalEntry', extra: JournalEntryArgs(entryId: e.id), overrides: off.overrides);
    repo.offline = true;
    await _type(t, 'Written with no signal');
    await t.pump(NoteTextBlock.debounce);
    await t.pumpAndSettle();
    expect(find.textContaining("Couldn't save"), findsNothing);
    expect(off.backend.rows[fakeJournalUser], isNotNull);
    expect(off.backend.rows[fakeJournalUser], isNot(contains('Written with no signal')));
    expect(journalSync(t).pendingEntries, {e.id});
    repo.offline = false;
    await drainJournal(t);
    expect(repo.blocks[e.id]!.first.plainText, 'Written with no signal');
    expect(journalSync(t).pendingEntries, isEmpty);
  });

  testWidgets('leaving offline keeps the words; back online they land and are reflected on once', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final e = repo.addEntry(title: 'Tunnel', text: '');
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, overrides: off.overrides);
    await t.tap(find.text('Tunnel'));
    await t.pumpAndSettle();
    repo.offline = true;
    await _type(t, 'The last paragraph');
    await _back(t); // within the debounce
    expect(repo.saves, isEmpty);
    expect(journalSync(t).pendingEntries, {e.id});
    repo.offline = false;
    await drainJournal(t);
    expect(repo.saves, ['The last paragraph']);
    expect(repo.analysed, [e.id]);
  });

  testWidgets('long text continues in a new block', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final e = repo.addEntry(title: 'Long', text: '');
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, initial: '/journalEntry', extra: JournalEntryArgs(entryId: e.id), overrides: off.overrides);
    final long = List.generate(1800, (i) => 'word$i').join(' '); // ~15 000 chars
    await _type(t, long);
    await t.pump(NoteTextBlock.debounce);
    await t.pumpAndSettle();
    expect(find.text('That text is too long to save. Split it into two blocks.'), findsNothing);
    // The list is lazy (the first part is tall): read the entry as shown.
    final shown = journalContainer(t).read(journalEntryDetailProvider(e.id)).value!;
    expect(shown.blocks.length, 2);
    final first = t.state<NoteTextBlockState>(find.byType(NoteTextBlock).first).controller.document.toPlainText();
    expect(first.length, lessThan(8001));
    expect(first.trim(), shown.blocks.first.plainText);
    await drainJournal(t);
    final blocks = repo.blocks[e.id]!;
    expect(blocks.length, 2);
    expect(blocks.map((b) => b.plainText).join(' '), long);
  });

  for (final on in [false, true]) {
    testWidgets('insert at the cursor is one call (flag ${on ? 'on' : 'off'})', (t) async {
      final repo = FakeJournalRepository(now: DateTime.now());
      final e = repo.addEntry(title: 'Cut', text: 'Before after');
      final off = OfflineJournal(on: on);
      await pumpJournal(t, repo: repo, initial: '/journalEntry', extra: JournalEntryArgs(entryId: e.id), overrides: off.overrides);
      final state = t.state<NoteTextBlockState>(find.byType(NoteTextBlock));
      await t.tap(find.byType(NoteTextBlock));
      await t.pump();
      state.controller.updateSelection(const TextSelection.collapsed(offset: 7), ChangeSource.local);
      await t.pump();
      repo.calls.clear();
      await t.tap(_ribbon('Insert'));
      await t.pumpAndSettle();
      await t.tap(_ribbon('Text'));
      await t.pumpAndSettle();
      expect(repo.calls.where((c) => c == 'split_journal_block').length, 1);
      expect(repo.calls, isNot(contains('insertBlock')));
      expect(repo.blocks[e.id]!.map((b) => b.plainText), ['Before ', '', 'after']);
    });
  }

  group('the outbox refuses a write (final review I5)', () {
    List<Override> refusing(FakeJournalRepository repo, OfflineJournal off) => [
      ...off.overrides,
      journalSyncProvider.overrideWith((ref) => _RefusingSync(repo, off)),
    ];

    testWidgets('leaving the entry saves straight to the server', (t) async {
      final repo = FakeJournalRepository(now: DateTime.now());
      final e = repo.addEntry(title: 'Disk full', text: '');
      final off = OfflineJournal();
      await pumpJournal(t, repo: repo, overrides: refusing(repo, off));
      await t.tap(find.text('Disk full'));
      await t.pumpAndSettle();
      await _type(t, 'Never lost');
      await _back(t); // within the debounce
      expect(repo.blocks[e.id]!.first.plainText, 'Never lost');
    });

    testWidgets('long text cut into parts is saved straight to the server', (t) async {
      final repo = FakeJournalRepository(now: DateTime.now());
      final e = repo.addEntry(title: 'Long', text: '');
      final off = OfflineJournal();
      await pumpJournal(t, repo: repo, initial: '/journalEntry', extra: JournalEntryArgs(entryId: e.id), overrides: refusing(repo, off));
      final long = List.generate(2400, (i) => 'w$i').join(' '); // ~12k chars
      await _type(t, long);
      await t.pump(NoteTextBlock.debounce);
      await t.pumpAndSettle();
      expect(repo.blocks[e.id]!.length, greaterThanOrEqualTo(2));
      expect(repo.blocks[e.id]!.map((b) => b.plainText).join(' ').replaceAll('\n', ' ').replaceAll('  ', ' ').trim(), long);
    });
  });
}
