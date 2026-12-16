// The entry screen and list with the offline round on (plan
// docs/superpowers/plans/2026-12-05-journal-offline-search.md, Task 9).
import 'package:attune/features/planning/presentation/widgets/note_text_block.dart';
import 'package:attune/features/planning/presentation/widgets/planning_ribbon.dart';
import 'package:attune/features/reflection_journal/data/models/journal_note.dart';
import 'package:attune/features/reflection_journal/presentation/screens/journal_entry_screen.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_photo_block.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_save_status.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/features/reflection_journal/presentation/providers/journal_sync.dart';

import 'support/fake_journal.dart';
import 'support/journal_offline_support.dart';
import 'support/journal_test_app.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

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

Future<void> _addPhoto(WidgetTester t) async {
  await t.tap(_ribbon('Insert'));
  await t.pumpAndSettle();
  await t.tap(_ribbon('Photo'));
  await t.pumpAndSettle();
  if (find.text('Choose from library').evaluate().isNotEmpty) {
    await t.tap(find.text('Choose from library'));
    await t.pumpAndSettle();
  }
}

void main() {
  testWidgets('new entry offline: write, leave, come back online', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, overrides: off.overrides);
    repo.offline = true;
    await t.tap(find.byTooltip('New entry'));
    await t.pumpAndSettle();
    expect(find.byType(JournalEntryScreen), findsOneWidget);
    expect(find.textContaining("Couldn't start"), findsNothing);
    await _type(t, 'Offline first words');
    await t.pump(NoteTextBlock.debounce);
    await t.pumpAndSettle();
    await _back(t);
    expect(find.text('Offline first words'), findsOneWidget);
    expect(find.textContaining('Not saved yet'), findsOneWidget);
    expect(repo.entries, isEmpty);
    repo.offline = false;
    await drainJournal(t);
    final id = repo.entries.keys.single;
    expect(repo.blocks[id]!.single.plainText, 'Offline first words');
    expect(repo.analysed, [id]);
    await t.pumpAndSettle();
    expect(find.textContaining('Not saved yet'), findsNothing);
    expect(find.text('Offline first words'), findsOneWidget);
  });

  testWidgets('a new entry left empty makes no server row', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, overrides: off.overrides);
    await t.tap(find.byTooltip('New entry'));
    await t.pumpAndSettle();
    await _back(t);
    await drainJournal(t);
    expect(repo.calls, isNot(contains('create_journal_entry_v2')));
    expect(repo.entries, isEmpty);
    expect(repo.purged, isEmpty);
  });

  testWidgets('title typed offline is kept', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final e = repo.addEntry(title: 'Old title', text: 'x');
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, initial: '/journalEntry', extra: JournalEntryArgs(entryId: e.id), overrides: off.overrides);
    repo.offline = true;
    await t.enterText(find.byType(TextField).first, 'New title');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(find.text('New title'), findsOneWidget);
    expect(find.textContaining("Couldn't rename"), findsNothing);
    repo.offline = false;
    await drainJournal(t);
    expect(repo.entries[e.id]!.title, 'New title');
  });

  testWidgets('status line: Not saved yet, then Saved', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final e = repo.addEntry(title: 'Status', text: '');
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, initial: '/journalEntry', extra: JournalEntryArgs(entryId: e.id), overrides: off.overrides);
    expect(find.text('Not saved yet'), findsNothing);
    expect(find.text('Saved'), findsNothing);
    repo.offline = true;
    await _type(t, 'Words');
    await t.pump(NoteTextBlock.debounce);
    await t.pumpAndSettle();
    await t.pump(JournalSaveStatus.settle);
    await t.pumpAndSettle();
    expect(find.text('Not saved yet'), findsOneWidget);
    repo.offline = false;
    await drainJournal(t);
    expect(find.text('Not saved yet'), findsNothing);
    expect(find.text('Saved'), findsOneWidget);
  });

  for (final choice in ['Keep mine', 'Use theirs']) {
    testWidgets('a stored conflict meets the sheet on open ($choice)', (t) async {
      final repo = FakeJournalRepository(now: DateTime.now());
      final e = repo.addEntry(title: 'Two phones', text: 'start');
      final off = OfflineJournal();
      await pumpJournal(t, repo: repo, overrides: off.overrides);
      await t.tap(find.text('Two phones'));
      await t.pumpAndSettle();
      repo.offline = true;
      await _type(t, 'Mine ');
      await _back(t);
      repo.offline = false;
      final b = repo.blocks[e.id]!.first.id;
      await repo.saveText(b, 1, [
        {'insert': 'Theirs\n'},
      ]);
      await drainJournal(t);
      expect(journalSync(t).conflictsFor(e.id), hasLength(1));
      await t.tap(find.text('Two phones'));
      await t.pumpAndSettle();
      expect(find.text('You changed this on another device'), findsOneWidget);
      await t.ensureVisible(find.text(choice));
      await t.tap(find.text(choice));
      await t.pumpAndSettle();
      await drainJournal(t);
      expect(journalSync(t).conflictsFor(e.id), isEmpty);
      expect(repo.blocks[e.id]!.first.plainText, choice == 'Keep mine' ? 'Mine start' : 'Theirs');
    });
  }

  testWidgets('reopening offline shows the queued words', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    repo.addEntry(title: 'Train', text: '');
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, overrides: off.overrides);
    await t.tap(find.text('Train'));
    await t.pumpAndSettle();
    repo.offline = true;
    await _type(t, 'Queued words');
    await _back(t);
    await t.tap(find.text('Train'));
    await t.pumpAndSettle();
    expect(find.textContaining("Couldn't open"), findsNothing);
    expect(t.state<NoteTextBlockState>(find.byType(NoteTextBlock)).controller.document.toPlainText().trim(), 'Queued words');
  });

  testWidgets('a failed photo upload is held until dismissed', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final media = FakeJournalMedia()..fail = true;
    final e = repo.addEntry(title: 'Pics', text: 'x');
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, media: media, photos: [[1, 2, 3]],
        initial: '/journalEntry', extra: JournalEntryArgs(entryId: e.id), overrides: off.overrides);
    await _addPhoto(t);
    expect(find.text('Photo not added yet'), findsOneWidget);
    await t.pump(const Duration(seconds: 10));
    await t.pumpAndSettle();
    expect(find.text('Photo not added yet'), findsOneWidget);
    media.fail = false;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.byType(JournalPhotoBlock), findsOneWidget);
    expect(find.text('Photo not added yet'), findsNothing);
  });

  testWidgets('a held photo can be discarded', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final media = FakeJournalMedia()..fail = true;
    final e = repo.addEntry(title: 'Pics', text: 'x');
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, media: media, photos: [[1, 2, 3]],
        initial: '/journalEntry', extra: JournalEntryArgs(entryId: e.id), overrides: off.overrides);
    await _addPhoto(t);
    await t.tap(find.text('Discard'));
    await t.pumpAndSettle();
    expect(find.text('Photo not added yet'), findsNothing);
    expect(media.uploads, isEmpty);
  });

  for (final on in [false, true]) {
    testWidgets('the 11th photo never uploads (flag ${on ? 'on' : 'off'})', (t) async {
      final repo = FakeJournalRepository(now: DateTime.now());
      final media = FakeJournalMedia();
      final e = repo.addEntry(title: 'Full', text: 'x');
      for (var i = 0; i < 10; i++) {
        repo.blocks[e.id]!.add(JournalBlock(id: 'p$i', entryId: e.id, position: i + 1, kind: 'photo',
            payload: {'path': '$fakeJournalUser/${e.id}/p$i.jpg'}, version: 1));
      }
      final off = OfflineJournal(on: on);
      await pumpJournal(t, repo: repo, media: media, photos: [[1, 2, 3]],
          initial: '/journalEntry', extra: JournalEntryArgs(entryId: e.id), overrides: off.overrides);
      await _addPhoto(t);
      expect(find.text('This entry is full (50 parts, 10 photos).'), findsOneWidget);
      expect(media.uploads, isEmpty);
    });
  }

  testWidgets('large text: the status line and the held photo fit', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final repo = FakeJournalRepository(now: DateTime.now());
    final media = FakeJournalMedia()..fail = true;
    final e = repo.addEntry(title: 'Big', text: '');
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, media: media, photos: [[1, 2, 3]],
        initial: '/journalEntry', extra: JournalEntryArgs(entryId: e.id), overrides: off.overrides);
    repo.offline = true;
    await _type(t, 'Words');
    await t.pump(NoteTextBlock.debounce);
    await t.pumpAndSettle();
    await t.pump(JournalSaveStatus.settle);
    await t.pumpAndSettle();
    expect(find.text('Not saved yet'), findsOneWidget);
    repo.offline = false;
    await _addPhoto(t);
    expect(find.text('Photo not added yet'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  // ---- final review fixes ----

  testWidgets('I6: opening an entry never waits behind another entry\'s reflection', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    repo.addEntry(title: 'First', text: '');
    repo.addEntry(title: 'Second', text: 'other');
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, overrides: off.overrides);
    await t.tap(find.text('First'));
    await t.pumpAndSettle();
    repo.analyseGate = Completer<void>(); // the reflection call is slow
    await _type(t, 'Words');
    await t.pump(NoteTextBlock.debounce);
    await t.pumpAndSettle();
    await _back(t); // its reflection now runs, and waits
    await t.tap(find.text('Second'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(NoteTextBlock), findsOneWidget, reason: 'open at once');
    repo.analyseGate!.complete();
    await t.pumpAndSettle();
  });

  testWidgets('I8: Keep mine after a long-text clash goes back in parts', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final e = repo.addEntry(title: 'Clash', text: '');
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, overrides: off.overrides);
    await t.tap(find.text('Clash'));
    await t.pumpAndSettle();
    repo.offline = true;
    final long = List.generate(2400, (i) => 'w$i').join(' ');
    await _type(t, long);
    await t.pump(NoteTextBlock.debounce);
    await t.pumpAndSettle();
    await _back(t);
    repo.offline = false;
    await repo.saveText(repo.blocks[e.id]!.first.id, 1, [
      {'insert': 'Theirs\n'},
    ]);
    await drainJournal(t);
    expect(journalSync(t).conflictsFor(e.id), hasLength(1));
    await t.tap(find.text('Clash'));
    await t.pumpAndSettle();
    await t.tap(find.text('Keep mine'));
    await t.pumpAndSettle();
    await drainJournal(t);
    expect(journalSync(t).conflictsFor(e.id), isEmpty);
    expect(repo.blocks[e.id]!.length, greaterThanOrEqualTo(2));
    expect(repo.blocks[e.id]!.map((b) => b.plainText).join(' ').replaceAll('\n', ' ').replaceAll('  ', ' ').trim(), long);
  });

  testWidgets('I4: going to the background keeps what was just typed', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final e = repo.addEntry(title: 'Home button', text: '');
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, initial: '/journalEntry', extra: JournalEntryArgs(entryId: e.id), overrides: off.overrides);
    await t.tap(find.byType(NoteTextBlock)); // typing: the text has focus
    await t.pump();
    repo.offline = true;
    await _type(t, 'Typed fast');
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    await t.pump();
    expect(journalSync(t).pendingEntries, {e.id}, reason: 'kept before the debounce');
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    repo.offline = false;
    await drainJournal(t);
    expect(repo.blocks[e.id]!.first.plainText, 'Typed fast');
  });

  testWidgets('a held photo is still there after leaving the entry', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final media = FakeJournalMedia()..fail = true;
    repo.addEntry(title: 'Pics', text: 'x');
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, media: media, photos: [[1, 2, 3]], overrides: off.overrides);
    await t.tap(find.text('Pics'));
    await t.pumpAndSettle();
    await _addPhoto(t);
    expect(find.text('Photo not added yet'), findsOneWidget);
    await _back(t);
    await t.tap(find.text('Pics'));
    await t.pumpAndSettle();
    expect(find.text('Photo not added yet'), findsOneWidget);
    media.fail = false;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.byType(JournalPhotoBlock), findsOneWidget);
  });

  testWidgets('M10: at 200% text the status line grows, it never shrinks', (t) async {
    Future<double> height(double scale) async {
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(ProviderScope(
        overrides: [journalPendingEntriesProvider.overrideWithValue(const {'e'})],
        child: MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Scaffold(appBar: AppBar(title: const SizedBox(width: 140, child: JournalSaveStatus(entryId: 'e')))),
          ),
        ),
      ));
      await t.pump(JournalSaveStatus.settle);
      await t.pumpAndSettle();
      return t.getRect(find.text('Not saved yet')).height;
    }

    final normal = await height(1);
    final large = await height(2);
    // An app bar caps its title at 1.34× (Material); it reaches that cap.
    expect(large, greaterThan(normal * 1.3));
    expect(t.takeException(), isNull);
  });

  testWidgets('I7: words for a part removed elsewhere come back as a new part', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final e = repo.addEntry(title: 'Gone', text: 'first');
    await repo.insertBlock(e.id, kind: 'text', payload: {
      'delta': [
        {'insert': 'second\n'},
      ],
    });
    final off = OfflineJournal();
    await pumpJournal(t, repo: repo, overrides: off.overrides);
    await t.tap(find.text('Gone'));
    await t.pumpAndSettle();
    repo.offline = true;
    await _type(t, 'Mine ');
    await _back(t);
    repo.offline = false;
    await repo.deleteBlock(repo.blocks[e.id]!.first.id);
    await drainJournal(t);
    await t.tap(find.text('Gone'));
    await t.pumpAndSettle();
    expect(find.text('This part was removed on another device'), findsOneWidget);
    await t.tap(find.text('Keep mine'));
    await t.pumpAndSettle();
    expect(journalSync(t).conflictsFor(e.id), isEmpty);
    expect(repo.blocks[e.id]!.map((b) => b.plainText), ['second', 'Mine first']);
  });
}
