// Owner 2026-12-04: the personal journal says plainly that it is a private
// diary: only its writer reads it, the partner (by first name) never sees
// it, and — only while it is true — AI reads entries to show the writer
// their own patterns. No promise about model training (the Gemini key is
// not on the paid tier yet). Nothing says "AI" before linking.
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    as quiz;
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_entry_row.dart';
import 'package:attune/features/reflection_journal/presentation/widgets/journal_privacy_card.dart';
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart'
    as timeline;
import 'package:flutter/material.dart';
import 'dart:ui' show SemanticsAction, SemanticsFlag;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_journal.dart';
import 'support/journal_test_app.dart';
import 'package:attune/i10n/generated/app_localizations_en.dart';

Future<List<Override>> _overrides({
  bool linked = true,
  bool? ai = true,
  String? partner = 'Ama Mensah',
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final p = await SharedPreferences.getInstance();
  return [
    sharedPreferencesProvider.overrideWithValue(p),
    timeline.currentRelationshipIdProvider.overrideWith(
      (ref) async => linked ? 'rel-1' : null,
    ),
    quiz.partnerNameProvider.overrideWith((ref) async => partner),
    journalAiInsightsOnProvider.overrideWith((ref) async => ai),
  ];
}

FakeJournalRepository _withEntry() {
  final now = DateTime.now();
  return FakeJournalRepository(now: now)
    ..addEntry(title: 'First', text: 'a', createdAt: now);
}

final _card = find.byType(JournalPrivacyCard);

String _words(WidgetTester t) => t
    .widgetList<Text>(find.descendant(of: _card, matching: find.byType(Text)))
    .map((w) => w.data ?? '')
    .join(' ');

void main() {
  group('the words say only what is true', () {
    test('linked, AI on: the partner by first name, and what AI does', () {
      final s = journalPrivacyCopy(
        AppLocalizationsEn(),
        partnerFirstName: 'Ama',
        linked: true,
        aiFlag: true,
      );
      expect(s, contains("Ama can't see them"));
      expect(s, contains('AI reads them only to show you your own patterns.'));
      expect(s, isNot(contains('privately')));
      expect(s, isNot(contains('train')));
      expect(s, isNot(contains('ever shared')));
    });

    test('AI off: no AI, and nothing is shared', () {
      final s = journalPrivacyCopy(
        AppLocalizationsEn(),
        partnerFirstName: 'Ama',
        linked: true,
        aiFlag: false,
      );
      expect(s, isNot(contains('AI')));
      expect(s, contains('Nothing here is ever shared with anyone.'));
    });

    test('flag unknown (unreadable): no promise either way', () {
      final s = journalPrivacyCopy(
        AppLocalizationsEn(),
        partnerFirstName: 'Ama',
        linked: true,
        aiFlag: null,
      );
      expect(s, isNot(contains('AI')));
      expect(s, isNot(contains('shared')));
    });

    test('not linked with AI on: neither AI nor "never shared"', () {
      final s = journalPrivacyCopy(
        AppLocalizationsEn(),
        partnerFirstName: null,
        linked: false,
        aiFlag: true,
      );
      expect(s, isNot(contains('AI')));
      expect(s, isNot(contains('shared')));
    });

    test('not linked: no partner line', () {
      final s = journalPrivacyCopy(
        AppLocalizationsEn(),
        partnerFirstName: null,
        linked: false,
        aiFlag: false,
      );
      expect(s, isNot(contains('partner')));
      expect(s, contains('Only you can read your entries.'));
    });
  });

  testWidgets('below the entries, with the partner\'s first name', (
    t,
  ) async {
    await pumpJournal(t, repo: _withEntry(), overrides: await _overrides());
    expect(_card, findsOneWidget);
    expect(_words(t), contains("Ama can't see them"));
    expect(_words(t), contains('AI reads them only to show you'));
    expect(
      t.getTopLeft(_card).dy,
      greaterThan(t.getTopLeft(find.text('First')).dy),
    );
  });

  testWidgets('not linked: never says AI, even with insights on', (t) async {
    await pumpJournal(
      t,
      repo: _withEntry(),
      overrides: await _overrides(linked: false, ai: true),
    );
    expect(_card, findsOneWidget);
    expect(_words(t), isNot(contains('AI')));
  });

  testWidgets('an empty journal shows it below the empty state', (t) async {
    await pumpJournal(
      t,
      repo: FakeJournalRepository(now: DateTime.now()),
      overrides: await _overrides(),
    );
    expect(_card, findsOneWidget);
    expect(find.text('Your journal is empty'), findsOneWidget);
    expect(
      t.getTopLeft(_card).dy,
      greaterThan(t.getTopLeft(find.text('Your journal is empty')).dy),
    );
  });

  testWidgets('"Got it" is its own button for screen readers', (t) async {
    final handle = t.ensureSemantics();
    await pumpJournal(t, repo: _withEntry(), overrides: await _overrides());
    final node = t.getSemantics(find.text('Got it'));
    final data = node.getSemanticsData();
    expect(data.label, 'Got it', reason: 'not merged with the card words');
    expect(data.hasFlag(SemanticsFlag.isButton), isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  // The column the card folds out of.
  final slot = find.ancestor(
    of: find.byKey(const ValueKey('journal-privacy')),
    matching: find.byType(AnimatedKeyedColumn),
  ).first;

  testWidgets('"Got it" closes it smoothly, and it stays away', (t) async {
    final overrides = await _overrides();
    await pumpJournal(t, repo: _withEntry(), overrides: overrides);
    final full = t.getSize(slot).height;

    await t.tap(find.text('Got it'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    // Mid-close: folding away, not gone at once.
    expect(t.getSize(slot).height, inExclusiveRange(0, full));
    await t.pumpAndSettle();
    expect(_card, findsNothing);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(journalPrivacyNoteSeenKey(null)), isTrue);
  });

  testWidgets('the last entry deleted: it stays below the empty state', (
    t,
  ) async {
    await pumpJournal(t, repo: _withEntry(), overrides: await _overrides());
    await t.longPress(find.text('First'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(find.text('Your journal is empty'), findsOneWidget);
    expect(_card, findsOneWidget);
    expect(
      t.getTopLeft(_card).dy,
      greaterThan(t.getTopLeft(find.text('Your journal is empty')).dy),
    );
    await t.pump(JournalEntryRow.undoWindow); // the purge timer runs out
    await t.pumpAndSettle();
  });

  testWidgets('a swipe puts it away too, and it stays away', (t) async {
    await pumpJournal(t, repo: _withEntry(), overrides: await _overrides());
    await t.drag(_card, const Offset(-500, 0));
    await t.pumpAndSettle();
    expect(_card, findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(journalPrivacyNoteSeenKey(null)), isTrue);
  });

  testWidgets('put away before: not shown', (t) async {
    await pumpJournal(
      t,
      repo: _withEntry(),
      overrides: await _overrides(
        prefs: {journalPrivacyNoteSeenKey(null): true},
      ),
    );
    expect(_card, findsNothing);
  });

  testWidgets('200% text: the card fits', (t) async {
    await pumpJournal(t, repo: _withEntry(), overrides: await _overrides());
    // Overflow would have thrown during pump; re-pump at 2x.
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
