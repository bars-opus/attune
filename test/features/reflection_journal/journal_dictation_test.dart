// Dictation (plan 2026-12-03) in the Reflection Journal: the entry's title
// (Task 13), its text blocks end to end (Task 14), and (review fix I6)
// inserting at the cursor: a photo's Retry (or an upload finishing) while
// words show keeps the words first, so the split never carries
// provisional words and nothing is written twice.
import 'dart:async';
import 'dart:convert';

import 'package:attune/core/dictation/dictation_machine.dart' show DictationPhase;
import 'package:attune/core/dictation/dictation_permissions.dart';
import 'package:attune/core/dictation/dictation_session.dart' show dictationSessionProvider;
import 'package:attune/core/dictation/widgets/dictation_mic_button.dart';
import 'package:attune/features/planning/presentation/widgets/note_text_block.dart';
import 'package:attune/features/planning/presentation/widgets/planning_ribbon.dart';
import 'package:attune/features/reflection_journal/presentation/providers/reflection_journal_providers.dart'
    show journalEntryDetailProvider;
import 'package:attune/features/reflection_journal/presentation/screens/journal_entry_screen.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_photo_block.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_test/flutter_test.dart';

import '../../core/dictation/support/dictation_test_overrides.dart';
import '../../core/dictation/support/fake_dictation_permissions.dart';
import '../../core/dictation/support/fake_dictation_service.dart';
import 'support/fake_journal.dart';
import 'support/journal_test_app.dart';

Finder _ribbon(String label) => find.descendant(of: find.byType(PlanningRibbon), matching: find.text(label));

Finder get _ribbonMic =>
    find.descendant(of: find.byType(PlanningRibbon), matching: find.byType(DictationMicButton));

// The title is the entry's first field.
Finder get _title => find.byType(TextField).first;
Finder get _titleMic => find.descendant(of: _title, matching: find.byType(DictationMicButton));

QuillController _block(WidgetTester t) => t.state<NoteTextBlockState>(find.byType(NoteTextBlock)).controller;

DictationPhase _phase(WidgetTester t) =>
    ProviderScope.containerOf(t.element(find.byType(NoteTextBlock))).read(dictationSessionProvider).machine.phase;

/// Opens [e] from the list (so Back leaves it), with a fake recogniser.
Future<FakeDictationService> _open(WidgetTester t, FakeJournalRepository repo, String title) async {
  final fake = FakeDictationService();
  await pumpJournal(t, repo: repo, overrides: dictationTestOverrides(fake));
  await t.tap(find.text(title));
  await t.pumpAndSettle();
  return fake;
}

Future<void> _start(WidgetTester t, FakeDictationService fake, Finder mic) async {
  await t.tap(mic);
  await t.pump();
  await t.pump();
  fake.emitStarted();
  await t.pump();
}

/// The cursor at the end of the entry's text (the ribbon's mic is then its).
Future<void> _focusText(WidgetTester t, int at) async {
  await t.tap(find.byType(QuillEditor));
  await t.pumpAndSettle();
  _block(t).updateSelection(TextSelection.collapsed(offset: at), ChangeSource.local);
  await t.pump();
}

void main() {
  testWidgets('a photo Retry while dictating keeps the words first; nothing is written twice', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final media = FakeJournalMedia()..fail = true;
    final fake = FakeDictationService();
    final e = repo.addEntry(title: 'Walk', text: 'Look here');
    await pumpJournal(t, repo: repo, media: media, photos: [[1, 2, 3]],
        initial: '/journalEntry', extra: JournalEntryArgs(entryId: e.id), overrides: dictationTestOverrides(fake));
    // The cursor after 'Look'.
    await t.tap(find.byType(QuillEditor));
    await t.pumpAndSettle();
    final c = t.state<NoteTextBlockState>(find.byType(NoteTextBlock)).controller;
    c.updateSelection(const TextSelection.collapsed(offset: 4), ChangeSource.local);
    await t.pump();
    // A photo that fails to upload: Retry is offered.
    await t.tap(_ribbon('Insert'));
    await t.pumpAndSettle();
    await t.tap(_ribbon('Photo'));
    await t.pumpAndSettle();
    await t.tap(find.text('Choose from library'));
    await t.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    // Dictation starts (the Retry snackbar covers the ribbon's mic here,
    // so its tap is made on the session directly); words show.
    final mic = t.widget<DictationMicButton>(
        find.descendant(of: find.byType(PlanningRibbon), matching: find.byType(DictationMicButton)));
    unawaited(ProviderScope.containerOf(t.element(find.byType(PlanningRibbon)))
        .read(dictationSessionProvider.notifier)
        .toggle(mic.target, explain: () async => true));
    await t.pump();
    await t.pump();
    fake.emitStarted();
    await t.pump();
    fake.emitWords('and see');
    await t.pump();
    expect(c.document.toPlainText(), 'Look and see here\n');
    // Retry goes through while the words show.
    media.fail = false;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.byType(JournalPhotoBlock), findsOneWidget);
    // The platform's late final has nowhere to land.
    fake.emitWords('and see', isFinal: true);
    await t.pump(NoteTextBlock.debounce);
    await t.pumpAndSettle();
    final texts = [
      for (final b in repo.blocks[e.id]!)
        if (b.isText) b.plainText!.trim(),
    ];
    expect(texts, ['Look and see', 'here']);
    expect(repo.entries[e.id]!.content, isNot(contains('dictation')));
  });

  group('the title (Task 13)', () {
    testWidgets('journal title: words heard before leaving are saved', (t) async {
      final repo = FakeJournalRepository(now: DateTime.now());
      final e = repo.addEntry(title: 'Walk', text: 'Look here');
      final fake = await _open(t, repo, 'Walk');
      expect(_titleMic, findsOneWidget);
      await t.enterText(_title, '');
      await t.pump();
      await _start(t, fake, _titleMic);
      fake.emitWords('quiet morning');
      await t.pump();
      // A tap on the page puts the keyboard away, which saves.
      await t.tapAt(t.getBottomLeft(find.byType(Scaffold).last) - const Offset(-20, 140));
      await t.pumpAndSettle();
      expect(repo.entries[e.id]!.title, 'Quiet morning');
      expect(fake.cancelCalls, 1);
    });

    testWidgets('journal title: words heard are saved when focus moves away without a touch', (t) async {
      final repo = FakeJournalRepository(now: DateTime.now());
      final e = repo.addEntry(title: 'Walk', text: 'Look here');
      final fake = await _open(t, repo, 'Walk');
      await t.enterText(_title, '');
      await t.pump();
      await _start(t, fake, _titleMic);
      fake.emitWords('quiet morning');
      await t.pump();
      FocusManager.instance.primaryFocus!.unfocus();
      await t.pumpAndSettle();
      expect(repo.entries[e.id]!.title, 'Quiet morning');
    });

    // Final review I1: a rename from another device held during the session
    // is shown when the session ends with no words, and never reverted.
    for (final declined in [true, false]) {
      testWidgets(
          'journal title: a rename held during a session that ends with no words is shown, not reverted '
          '(${declined ? 'explanation declined' : 'nothing heard'})', (t) async {
        final repo = FakeJournalRepository(now: DateTime.now());
        final e = repo.addEntry(title: 'Walk', text: 'Look here');
        final fake = FakeDictationService();
        await pumpJournal(t, repo: repo, overrides: dictationTestOverrides(fake,
            permissions: FakeDictationPermissions(declined ? DictationPermission.askable : DictationPermission.granted)));
        await t.tap(find.text('Walk'));
        await t.pumpAndSettle();
        await t.tap(_titleMic);
        await t.pump();
        await t.pump(const Duration(milliseconds: 500));
        // Renamed on another device; the entry reloads.
        await repo.rename(e.id, 'Lake walk');
        await ProviderScope.containerOf(t.element(_title))
            .read(journalEntryDetailProvider(e.id).notifier)
            .setPinned(false);
        await t.pump();
        expect(t.widget<TextField>(_title).controller!.text, 'Walk', reason: 'held while the session runs');
        if (declined) {
          await t.tap(find.text('Not now'));
        } else {
          fake.emitStarted();
          await t.pump();
          fake.emitWords('', isFinal: true);
        }
        await t.pumpAndSettle();
        await t.tap(_title);
        await t.pumpAndSettle();
        FocusManager.instance.primaryFocus?.unfocus();
        await t.pumpAndSettle();
        expect(repo.entries[e.id]!.title, 'Lake walk', reason: 'the rename is not reverted');
        expect(t.widget<TextField>(_title).controller!.text, 'Lake walk');
      });
    }

    testWidgets('the mic sits at the end of the title and never pushes it past the screen at 200% text', (t) async {
      final repo = FakeJournalRepository(now: DateTime.now());
      repo.addEntry(title: 'A long title for a long walk by the sea', text: 'Look here');
      final fake = FakeDictationService();
      await pumpJournal(t, repo: repo, overrides: dictationTestOverrides(fake));
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      // The privacy card fills this small screen at 200%: put it away.
      await t.ensureVisible(find.text('Got it'));
      await t.pumpAndSettle();
      await t.tap(find.text('Got it'));
      await t.pumpAndSettle();
      await t.tap(find.textContaining('A long title').first);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(t.getSize(_titleMic), const Size(48, 48));
      expect(t.getTopRight(_titleMic).dx, closeTo(t.getTopRight(_title).dx, 0.5));
      expect(t.getTopRight(_titleMic).dx, lessThanOrEqualTo(320));
    });
  });

  group('text blocks end to end (Task 14)', () {
    testWidgets('dictating into a journal text block saves only the final words', (t) async {
      final repo = FakeJournalRepository(now: DateTime.now());
      final e = repo.addEntry(title: 'Walk', text: 'Look here');
      final fake = await _open(t, repo, 'Walk');
      await _focusText(t, 9);
      await _start(t, fake, _ribbonMic);
      fake.emitWords('and there');
      await t.pump(const Duration(seconds: 1));
      fake.emitWords('and there too');
      await t.pump(NoteTextBlock.debounce);
      await t.pump(NoteTextBlock.debounce);
      expect(_block(t).document.toPlainText(), 'Look here and there too\n', reason: 'shown in place');
      expect(repo.saves, isEmpty, reason: 'partials never save');
      fake.emitWords('and there too', isFinal: true);
      await t.pump(NoteTextBlock.debounce);
      await t.pumpAndSettle();
      expect(repo.saves, ['Look here and there too']);
      final saved = repo.blocks[e.id]!.firstWhere((b) => b.isText);
      expect(jsonEncode(saved.payload), isNot(contains('dictation-provisional')));
    });

    testWidgets('the journal ribbon offers the mic and pauses Text and Photo while listening', (t) async {
      final repo = FakeJournalRepository(now: DateTime.now());
      repo.addEntry(title: 'Walk', text: 'Look here');
      final fake = await _open(t, repo, 'Walk');
      expect(_ribbonMic, findsNothing, reason: 'no text is active yet');
      await _focusText(t, 9);
      expect(_ribbonMic, findsOneWidget);
      expect(t.getSize(_ribbonMic), const Size(48, 48));
      await _start(t, fake, _ribbonMic);
      expect(_phase(t), DictationPhase.listening);
      await t.tap(_ribbon('Insert'), warnIfMissed: false);
      await t.pumpAndSettle();
      expect(_ribbon('Photo'), findsNothing, reason: 'Insert rests while listening');
      fake.emitWords('done', isFinal: true);
      await t.pumpAndSettle();
      await t.tap(_ribbon('Insert'));
      await t.pumpAndSettle();
      expect(_ribbon('Text'), findsOneWidget);
      expect(_ribbon('Photo'), findsOneWidget);
    });

    testWidgets('leaving the entry mid-dictation saves the words and reflects once', (t) async {
      final repo = FakeJournalRepository(now: DateTime.now());
      final e = repo.addEntry(title: 'Walk', text: 'Look here');
      final fake = await _open(t, repo, 'Walk');
      await _focusText(t, 9);
      await _start(t, fake, _ribbonMic);
      fake.emitWords('by the sea');
      await t.pump();
      t.state<NavigatorState>(find.byType(Navigator).first).pop();
      await t.pumpAndSettle();
      expect(find.byType(JournalEntryScreen), findsNothing);
      expect(repo.saves, ['Look here by the sea']);
      expect(repo.analysed, [e.id], reason: 'the visit changed the text: one reflection');
      expect(fake.cancelCalls, 1, reason: 'the mic stopped');
    });
  });
}
