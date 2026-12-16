// Journal onboarding Spec 3: the personal journal's first run. The first
// open (per account, flag on, no entries yet) asks what the journal is
// for; the first new entry then starts with a prompt that fits.
import 'dart:async';

import 'package:attune/features/reflection_journal/data/journal_prompts.dart';
import 'package:attune/features/reflection_journal/data/journal_purpose.dart';
import 'package:attune/features/reflection_journal/data/journal_purpose_store.dart';
import 'package:attune/features/reflection_journal/data/models/journal_note.dart';
import 'package:attune/features/reflection_journal/presentation/screens/journal_entry_screen.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_entry_row.dart';
import 'package:attune/core/ui/motion/settle_in.dart';
import 'package:attune/features/reflection_journal/presentation/screens/journal_purpose_screen.dart'
    show journalPurposeStagger;
import 'package:attune/features/reflection_journal/presentation/screens/reflection_journal_screen.dart'
    show journalPurposeCrossFade;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_journal.dart';
import 'support/onboarding_journal_app.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';

const _title = 'What would you like this journal for?';
const _empty = 'Your journal is empty';
final _key = JournalPurposeStore.keyFor(fakeJournalUser);

class _FailingList extends FakeJournalRepository {
  _FailingList() : super(now: DateTime.now());

  @override
  Future<JournalListPage> listEntries({DateTime? before, int limit = 30}) =>
      Future.error(Exception('offline'));
}

FakeJournalRepository _repo() => FakeJournalRepository(now: DateTime.now());

Future<void> _newEntryFromEmptyState(WidgetTester t) async {
  await t.tap(find.text('Write an entry'));
  await t.pumpAndSettle();
  expect(find.byType(JournalEntryScreen), findsOneWidget);
}

void main() {
  testWidgets('flag off: the journal opens as today, nothing is asked', (
    t,
  ) async {
    final repo = _repo();
    final h = await pumpOnboardingJournal(t, repo: repo, flag: () => false);
    expect(find.text(_title), findsNothing);
    expect(find.text(_empty), findsOneWidget);
    expect(h.prefs.getString(_key), isNull);
    await _newEntryFromEmptyState(t);
    expect(journalPromptsFor(AppLocalizationsEn()), contains(repo.entries.values.single.promptUsed));
  });

  testWidgets('first open with no entries asks what the journal is for', (
    t,
  ) async {
    await pumpOnboardingJournal(t, repo: _repo());
    expect(find.text(_title), findsOneWidget);
    expect(find.text('To understand myself'), findsOneWidget);
    expect(find.text('To work through something'), findsOneWidget);
    expect(find.text('To notice my patterns'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text(_empty), findsNothing);
    // Nothing chosen yet: Continue waits.
    await t.tap(find.text('Continue'));
    await t.pumpAndSettle();
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('a choice is kept, and the first entry starts with its prompt', (
    t,
  ) async {
    final repo = _repo();
    final h = await pumpOnboardingJournal(t, repo: repo);
    await t.tap(find.text('To work through something'));
    await t.pumpAndSettle();
    await t.tap(find.text('Continue'));
    await t.pumpAndSettle();
    expect(find.text(_title), findsNothing);
    expect(find.text(_empty), findsOneWidget);
    expect(h.prefs.getString(_key), 'work_through');

    await _newEntryFromEmptyState(t);
    final prompt = repo.entries.values.single.promptUsed;
    expect(JournalPurpose.workThrough.promptsFor(AppLocalizationsEn()), contains(prompt));
    expect(find.text(prompt!), findsOneWidget);
  });

  testWidgets('once the journal has an entry, new entries use the usual bank', (
    t,
  ) async {
    final repo = _repo()..addEntry(title: 'First', text: 'Kept');
    await pumpOnboardingJournal(t, repo: repo, prefsValues: {_key: 'patterns'});
    expect(find.text(_title), findsNothing);
    await t.tap(find.byTooltip('New entry'));
    await t.pumpAndSettle();
    final fresh = repo.entries.values.where((e) => e.title != 'First').single;
    expect(journalPromptsFor(AppLocalizationsEn()), contains(fresh.promptUsed));
  });

  testWidgets('Skip is kept; new entries use the usual bank', (t) async {
    final repo = _repo();
    final h = await pumpOnboardingJournal(t, repo: repo);
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();
    expect(find.text(_title), findsNothing);
    expect(find.text(_empty), findsOneWidget);
    expect(h.prefs.getString(_key), 'skipped');
    await _newEntryFromEmptyState(t);
    expect(journalPromptsFor(AppLocalizationsEn()), contains(repo.entries.values.single.promptUsed));
  });

  testWidgets('asked once per account', (t) async {
    final h = await pumpOnboardingJournal(t, repo: _repo());
    await t.tap(find.text('To understand myself'));
    await t.pumpAndSettle();
    await t.tap(find.text('Continue'));
    await t.pumpAndSettle();

    // Leave and come back: not asked again.
    h.router.pop();
    await t.pumpAndSettle();
    await t.tap(find.text('Open journal'));
    await t.pumpAndSettle();
    expect(find.text(_title), findsNothing);
    expect(find.text(_empty), findsOneWidget);

    // Another account on this phone is asked for its own.
    h.container.read(testAccountProvider.notifier).state = 'kofi';
    await t.pumpAndSettle();
    expect(find.text(_title), findsOneWidget);
    expect(h.prefs.getString(JournalPurposeStore.keyFor('kofi')), isNull);
    expect(h.prefs.getString(_key), 'understand');
  });

  testWidgets('a journal that already has entries is never asked', (t) async {
    final repo = _repo()..addEntry(title: 'Old', text: 'From before');
    final h = await pumpOnboardingJournal(t, repo: repo);
    expect(find.text(_title), findsNothing);
    expect(find.text('Old'), findsOneWidget);
    // Fix round 1 (I-1): marked, so emptying it later never asks.
    expect(h.prefs.getString(_key), 'had_entries');
  });

  // Final fix pass (final review M-7): Back is "not now", as in the
  // couples journal's setup: nothing is saved, so the next open asks
  // again. Skip stays the lasting answer.
  testWidgets('Back is not now: nothing is saved, the next open asks again', (
    t,
  ) async {
    final h = await pumpOnboardingJournal(t, repo: _repo());
    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    expect(find.text('Open journal'), findsOneWidget);
    expect(h.prefs.getString(_key), isNull);
    await t.tap(find.text('Open journal'));
    await t.pumpAndSettle();
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('Back where the journal cannot be left shows the journal for '
      'this visit, and saves nothing', (t) async {
    final h = await pumpOnboardingJournal(t, repo: _repo(), journalFirst: true);
    expect(find.text(_title), findsOneWidget);
    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    expect(find.text(_title), findsNothing);
    expect(find.text(_empty), findsOneWidget);
    expect(h.prefs.getString(_key), isNull);
  });

  testWidgets('while the flag is first read, the empty journal waits', (
    t,
  ) async {
    final flag = Completer<bool>();
    await pumpOnboardingJournal(t, repo: _repo(), flag: () => flag.future);
    expect(find.text(_title), findsNothing);
    expect(find.text(_empty), findsNothing);
    expect(find.bySemanticsLabel('Loading entries'), findsOneWidget);
    flag.complete(true);
    await t.pumpAndSettle();
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('the flag read failing first time is off: today', (t) async {
    final flag = Completer<bool>();
    await pumpOnboardingJournal(t, repo: _repo(), flag: () => flag.future);
    flag.complete(false);
    await t.pumpAndSettle();
    expect(find.text(_title), findsNothing);
    expect(find.text(_empty), findsOneWidget);
  });

  testWidgets('entries that cannot be read: never asked, today\'s error', (
    t,
  ) async {
    final h = await pumpOnboardingJournal(t, repo: _FailingList());
    expect(find.text(_title), findsNothing);
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(h.prefs.getString(_key), isNull);
  });

  testWidgets('fits 200% text and meets the guidelines', (t) async {
    final handle = t.ensureSemantics();
    await pumpOnboardingJournal(t, repo: _repo(), textScale: 2.0);
    expect(t.takeException(), isNull);
    expect(find.text(_title), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('To notice my patterns')),
      findsOneWidget,
    );
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await t.tap(find.text('To notice my patterns'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('the title is read as a heading', (t) async {
    final handle = t.ensureSemantics();
    await pumpOnboardingJournal(t, repo: _repo());
    expect(
      t.getSemantics(find.text(_title)),
      matchesSemantics(label: _title, isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('reduce motion: the choice still lands', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    final h = await pumpOnboardingJournal(t, repo: _repo());
    await t.tap(find.text('To notice my patterns'));
    await t.pump();
    await t.tap(find.text('Continue'));
    await t.pumpAndSettle();
    expect(h.prefs.getString(_key), 'patterns');
    expect(find.text(_empty), findsOneWidget);
  });

  // Owner 2026-12-04: the options arrive one after another, and the
  // question cross-fades into the journal.
  testWidgets('the options arrive one after another', (t) async {
    await pumpOnboardingJournal(t, repo: _repo());
    Duration settle(String label) =>
        t
            .widget<SettleIn>(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(SettleIn),
              ),
            )
            .duration;
    final first = settle('To understand myself');
    final second = settle('To work through something');
    final third = settle('To notice my patterns');
    expect(second - first, journalPurposeStagger);
    expect(third - second, journalPurposeStagger);
  });

  testWidgets('a choice cross-fades into the journal', (t) async {
    await pumpOnboardingJournal(t, repo: _repo());
    await t.tap(find.text('To notice my patterns'));
    await t.pumpAndSettle();
    await t.tap(find.text('Continue'));
    await t.pump(); // the answer is saved
    await t.pump(); // the journal starts to show
    await t.pump(journalPurposeCrossFade ~/ 2);
    // Mid-fade: both on screen, the question fading.
    expect(find.text(_title), findsOneWidget);
    expect(find.text(_empty), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.text(_title), findsNothing);
    expect(find.text(_empty), findsOneWidget);
  });

  testWidgets('reduce motion: the journal simply replaces the question', (
    t,
  ) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpOnboardingJournal(t, repo: _repo());
    await t.tap(find.text('To notice my patterns'));
    await t.pump();
    await t.tap(find.text('Continue'));
    await t.pump();
    await t.pump();
    await t.pump();
    expect(find.text(_title), findsNothing);
    expect(find.text(_empty), findsOneWidget);
  });

  group('fix round 1', () {
    testWidgets('a journal read with entries is marked, so it is never asked', (
      t,
    ) async {
      final repo = _repo()..addEntry(title: 'Only', text: 'From before');
      final h = await pumpOnboardingJournal(t, repo: repo);
      expect(h.prefs.getString(_key), 'had_entries');
    });

    testWidgets(
      'deleting the last entry never brings the question; Undo works',
      (t) async {
        final repo = _repo()..addEntry(title: 'Only', text: 'From before');
        final h = await pumpOnboardingJournal(t, repo: repo);
        await t.drag(find.text('Only'), const Offset(500, 0));
        await t.pumpAndSettle();
        expect(find.text('Only'), findsNothing);
        expect(find.text(_title), findsNothing);
        expect(find.text(_empty), findsOneWidget);
        await t.tap(find.text('Undo'));
        await t.pumpAndSettle();
        expect(find.text('Only'), findsOneWidget);
        expect(find.text(_title), findsNothing);

        // Deleted for good, then the journal opened again while empty.
        await t.drag(find.text('Only'), const Offset(500, 0));
        await t.pumpAndSettle();
        await t.pump(JournalEntryRow.undoWindow);
        await t.pumpAndSettle();
        h.router.pop();
        await t.pumpAndSettle();
        await t.tap(find.text('Open journal'));
        await t.pumpAndSettle();
        expect(repo.entries, isEmpty);
        expect(find.text(_title), findsNothing);
        expect(find.text(_empty), findsOneWidget);
      },
    );

    testWidgets('once the list has loaded, the question never comes in that '
        'visit (even when nothing could be saved)', (t) async {
      final repo = _repo()..addEntry(title: 'Only', text: 'From before');
      late TestPrefs prefs;
      final h = await pumpOnboardingJournal(
        t,
        repo: repo,
        wrapPrefs: (real) => prefs = TestPrefs(real, fail: true),
      );
      expect(prefs.getString(_key), isNull);
      await t.drag(find.text('Only'), const Offset(500, 0));
      await t.pumpAndSettle();
      expect(find.text(_title), findsNothing);
      expect(find.text(_empty), findsOneWidget);
      expect(h.prefs.getString(_key), isNull);
      await t.pump(JournalEntryRow.undoWindow);
      await t.pumpAndSettle();
    });

    testWidgets('the answer is saved before the journal shows', (t) async {
      final gate = Completer<void>();
      final h = await pumpOnboardingJournal(
        t,
        repo: _repo(),
        wrapPrefs: (real) => TestPrefs(real, gate: gate),
      );
      await t.tap(find.text('To understand myself'));
      await t.pump();
      await t.tap(find.text('Continue'));
      await t.pump();
      expect(find.text(_title), findsOneWidget);
      expect(h.prefs.getString(_key), isNull);
      gate.complete();
      await t.pumpAndSettle();
      expect(find.text(_title), findsNothing);
      expect(find.text(_empty), findsOneWidget);
      expect(h.prefs.getString(_key), 'understand');
    });

    testWidgets('a save that fails still lets the person in; asked next time', (
      t,
    ) async {
      final h = await pumpOnboardingJournal(
        t,
        repo: _repo(),
        wrapPrefs: (real) => TestPrefs(real, fail: true),
      );
      await t.tap(find.text('Skip'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.text(_title), findsNothing);
      expect(find.text(_empty), findsOneWidget);
      // Nothing on disk: the next launch asks again.
      expect(h.prefs.getString(_key), isNull);
    });

    testWidgets('no new-entry button until it is known whether to ask', (
      t,
    ) async {
      final flag = Completer<bool>();
      await pumpOnboardingJournal(t, repo: _repo(), flag: () => flag.future);
      expect(find.byTooltip('New entry'), findsNothing);
      flag.complete(false);
      await t.pumpAndSettle();
      expect(find.byTooltip('New entry'), findsOneWidget);
    });
  });
}
