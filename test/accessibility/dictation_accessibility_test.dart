// Dictation (plan 2026-12-03, Task 16): every field with a mic, at 200% text
// on a 320x640 phone, light and dark. Nothing overflows, each mic stays a
// labelled 48dp target, listening is announced, and reduce motion makes
// every state instant (Review Focus 5).
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/dictation/widgets/dictation_mic_button.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/planning/presentation/screens/planning_category_screen.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/planning_ribbon.dart';
import 'package:attune/features/reflection_journal/presentation/screens/journal_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';

import '../core/dictation/support/dictation_test_overrides.dart';
import '../core/dictation/support/fake_dictation_service.dart';
import '../features/planning/support/fake_planning_gateway.dart';
import '../features/planning/support/planning_test_app.dart';
import '../features/reflection_journal/support/fake_journal.dart';
import '../features/reflection_journal/support/journal_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

FakePlanningGateway _gateway() => FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(title: 'A long weekend away by the sea in Porto', blocks: [
            fakeBlockJson(id: 'b1', type: 'text', plainText: 'Hello', sortKey: 'A', payload: {
              'delta': [
                {'insert': 'Hello\n'}
              ]
            }),
            fakeBlockJson(id: 'c', sortKey: 'B', payload: {'title': 'Packing'}, items: [fakeItemJson(id: 'i1', text: 'Tomatoes')]),
            fakeBlockJson(id: 't', type: 'table', sortKey: 'C', payload: {
              'title': 'Itinerary',
              'columns': [
                {'key': 'c0', 'label': 'Day', 'type': 'text'},
                {'key': 'c1', 'label': 'Cost', 'type': 'money'},
              ],
            }, items: [
              {...fakeItemJson(id: 'r1'), 'cells': {'c0': 'Mon'}},
            ]),
            fakeBlockJson(id: 'x', type: 'expenses', sortKey: 'D'),
            {
              ...fakeBlockJson(id: 'p', type: 'progress', sortKey: 'E', payload: {'mode': 'numeric', 'unit': 'money'}),
              'computed': {'mode': 'numeric', 'current': 0},
            },
          ]),
    });

/// A 320x640 phone at 200% text.
void _smallPhone(WidgetTester t, {bool reduceMotion = false}) {
  t.view.physicalSize = const Size(320, 640);
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = 2;
  if (reduceMotion) {
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  }
  addTearDown(() {
    t.view.reset();
    t.platformDispatcher.clearTextScaleFactorTestValue();
    t.platformDispatcher.clearAccessibilityFeaturesTestValue();
  });
}

Finder get _page => find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;
Finder get _title => find.byType(TextField).first;
Finder get _addItem => find.byWidgetPredicate((w) => w is TextField && w.decoration?.prefixIcon != null);
Finder _micIn(Finder f) => find.descendant(of: f, matching: find.byType(DictationMicButton));
Finder _fieldMic(String label) => _micIn(find.widgetWithText(AppTextFormField, label));

/// No overflow, the mic is 48x48, fully on screen, and named.
Future<void> _checkMic(WidgetTester t, Finder mic, String where) async {
  expect(t.takeException(), isNull, reason: where);
  expect(mic, findsOneWidget, reason: where);
  expect(t.getSize(mic), const Size(48, 48), reason: where);
  final r = t.getRect(mic);
  expect(r.left >= 0 && r.right <= 320, isTrue, reason: '$where: on screen ($r)');
  expect(find.descendant(of: mic, matching: find.bySemanticsLabel('Dictate')), findsOneWidget, reason: where);
}

Future<void> _openSheet(WidgetTester t, Finder opener) async {
  await t.scrollUntilVisible(opener, 120, scrollable: _page);
  await t.pumpAndSettle();
  await t.tap(opener);
  await t.pumpAndSettle();
}

Future<void> _close(WidgetTester t) async {
  t.state<NavigatorState>(find.byType(Navigator).first).pop();
  await t.pumpAndSettle();
}

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('200% text: every field with a mic lays out on 320x640 (${mode.name})', (t) async {
      _smallPhone(t);
      final fake = FakeDictationService();
      final semantics = t.ensureSemantics();
      // New plan.
      await t.pumpWidget(planningTestApp(
          FakePlanningGateway({
            'mark_planning_category_seen': (_) => {'seen_at': '2026-10-12T09:00:00Z'},
            'list_planning_entries': (p) => {'entries': [], 'next_cursor': null},
          }),
          PlanningCategoryScreen(
              relationshipId: 'r1',
              category: PlanningCategory.fromJson(fakeCategoryJson(id: 'c1', seedKey: 'trips', name: 'Trips'))),
          themeMode: mode,
          overrides: dictationTestOverrides(fake)));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull, reason: 'the category screen');
      await t.tap(find.text('Start one'));
      await t.pumpAndSettle();
      await _checkMic(t, _fieldMic('Title'), 'New plan');

      // The plan: its title, Add item, the ribbon, and each sheet.
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(planningTestApp(_gateway(), _screen, themeMode: mode, overrides: dictationTestOverrides(fake)));
      await t.pumpAndSettle();
      await _checkMic(t, _micIn(_title), 'plan title');
      await t.scrollUntilVisible(find.byType(QuillEditor), 80, scrollable: _page);
      await t.pumpAndSettle();
      await t.tap(find.byType(QuillEditor).first);
      await t.pumpAndSettle();
      await _checkMic(t, _micIn(find.byType(PlanningRibbon)), 'the ribbon');
      await t.scrollUntilVisible(_addItem, 120, scrollable: _page);
      await t.pumpAndSettle();
      await _checkMic(t, _micIn(_addItem), 'Add item');

      await _openSheet(t, find.text('Tomatoes'));
      await _checkMic(t, _fieldMic('Item'), 'the item editor');
      await _close(t);

      await _openSheet(t, find.text('Mon'));
      await _checkMic(t, _fieldMic('Day'), 'the table row editor');
      await _close(t);

      await _openSheet(t, find.text('Add expense'));
      await _checkMic(t, _fieldMic('What for'), 'Expenses');
      await _close(t);

      await _openSheet(t, find.byKey(const ValueKey('goal-add'))); // the goal's Add (2026-12-06)
      await _checkMic(t, _fieldMic('Note (optional)'), 'the progress dialog');
      await _close(t);
      semantics.dispose();
    });
  }

  testWidgets('200% text: the journal title and its ribbon lay out on 320x640', (t) async {
    final repo = FakeJournalRepository(now: DateTime.now());
    final e = repo.addEntry(title: 'A long walk by the sea on a quiet morning', text: 'Look here');
    final fake = FakeDictationService();
    final semantics = t.ensureSemantics();
    await pumpJournal(t, repo: repo, initial: '/journalEntry', extra: JournalEntryArgs(entryId: e.id),
        overrides: dictationTestOverrides(fake));
    _smallPhone(t);
    await t.pumpAndSettle();
    await _checkMic(t, _micIn(_title), 'journal title');
    await t.scrollUntilVisible(find.byType(QuillEditor), 80, scrollable: _page);
    await t.pumpAndSettle();
    await t.tap(find.byType(QuillEditor));
    await t.pumpAndSettle();
    await _checkMic(t, _micIn(find.byType(PlanningRibbon)), 'the journal ribbon');
    semantics.dispose();
  });

  testWidgets('every mic passes the tap target and label guidelines', (t) async {
    // Ruling: the guidelines' own checks (Android 48dp, iOS 44pt, a label on
    // every tappable node) applied to each mic's semantics node. Run over
    // the whole sheet they also flag a pre-existing 44dp header button,
    // which this plan doesn't own.
    final semantics = t.ensureSemantics();
    final fake = FakeDictationService();
    await t.pumpWidget(planningTestApp(_gateway(), _screen, overrides: dictationTestOverrides(fake)));
    await t.pumpAndSettle();
    final mics = <String, Finder>{'plan title': _micIn(_title)};
    await t.tap(find.byType(QuillEditor).first);
    await t.pumpAndSettle();
    mics['the ribbon'] = _micIn(find.byType(PlanningRibbon));
    void check(String where, Finder mic) {
      final node = t.getSemantics(find.descendant(of: mic, matching: find.bySemanticsLabel('Dictate')));
      final size = node.rect.size;
      expect(size.width >= 48 && size.height >= 48, isTrue, reason: '$where: $size');
      expect(node.label, isNotEmpty, reason: where);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue, reason: where);
    }
    mics.forEach(check);
    await t.scrollUntilVisible(_addItem, 120, scrollable: _page);
    await t.pumpAndSettle();
    check('Add item', _micIn(_addItem));
    for (final (opener, label) in [
      (find.text('Tomatoes'), 'Item'),
      (find.text('Mon'), 'Day'),
      (find.text('Add expense'), 'What for'),
      // The goal's Add (renamed from "Add to it", 2026-12-06).
      (find.byKey(const ValueKey('goal-add')), 'Note (optional)'),
    ]) {
      await _openSheet(t, opener);
      check(label, _fieldMic(label));
      await _close(t);
    }
    semantics.dispose();
  });

  testWidgets('listening is announced and the label flips to Stop dictating', (t) async {
    final semantics = t.ensureSemantics();
    final said = <String>[];
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, (message) async {
      final event = message as Map<Object?, Object?>;
      if (event['type'] == 'announce') said.add((event['data'] as Map<Object?, Object?>)['message'] as String);
      return null;
    });
    addTearDown(() => messenger.setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, null));
    final fake = FakeDictationService();
    await t.pumpWidget(planningTestApp(_gateway(), _screen, overrides: dictationTestOverrides(fake)));
    await t.pumpAndSettle();
    await t.tap(find.text('Tomatoes'));
    await t.pumpAndSettle();
    final mic = _fieldMic('Item');
    expect(find.descendant(of: mic, matching: find.bySemanticsLabel('Dictate')), findsOneWidget);
    await t.tap(mic);
    await t.pump();
    await t.pump();
    fake.emitStarted();
    await t.pump();
    expect(said, ['Listening']);
    expect(find.descendant(of: mic, matching: find.bySemanticsLabel('Stop dictating')), findsOneWidget);
    fake.emitWords('oat milk', isFinal: true);
    await t.pump();
    expect(said, ['Listening', 'Stopped dictating']);
    await t.pumpAndSettle();
    expect(find.descendant(of: mic, matching: find.bySemanticsLabel('Dictate')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('reduce motion: states are instant', (t) async {
    _smallPhone(t, reduceMotion: true);
    final fake = FakeDictationService();
    await t.pumpWidget(planningTestApp(_gateway(), _screen, overrides: dictationTestOverrides(fake)));
    await t.pumpAndSettle();
    await _openSheet(t, find.text('Tomatoes'));
    final mic = _fieldMic('Item');
    final switcher = t.widget<AnimatedSwitcher>(
        find.ancestor(of: mic, matching: find.byType(AnimatedSwitcher)).first);
    expect(switcher.duration, Duration.zero, reason: 'the mic appears without a fade');
    await t.tap(mic);
    await t.pump();
    await t.pump();
    fake.emitStarted();
    await t.pump();
    expect(find.descendant(of: mic, matching: find.byIcon(Icons.stop_rounded)), findsOneWidget,
        reason: 'the stop face on the next frame');
    // Final review minor 6: the stop face is found mid-crossfade too, so the
    // morph's own durations are what prove it is instant.
    expect(t.widget<AnimatedScale>(find.descendant(of: mic, matching: find.byType(AnimatedScale))).duration,
        Duration.zero, reason: 'the disc grows in at once');
    final opacities = t.widgetList<AnimatedOpacity>(find.descendant(of: mic, matching: find.byType(AnimatedOpacity)));
    expect(opacities, isNotEmpty);
    for (final o in opacities) {
      expect(o.duration, Duration.zero, reason: 'the disc and the level ring');
    }
    final switchers = t.widgetList<AnimatedSwitcher>(find.descendant(of: mic, matching: find.byType(AnimatedSwitcher)));
    expect(switchers.length, greaterThanOrEqualTo(2), reason: 'the glyph crossfade and the getting-ready ring');
    for (final sw in switchers) {
      expect(sw.duration, Duration.zero);
    }
    fake.emitWords('oat milk', isFinal: true);
    await t.pump();
    final field = t.widget<TextField>(find.descendant(
        of: find.widgetWithText(AppTextFormField, 'Item'), matching: find.byType(TextField)));
    final c = field.controller! as DictationTextEditingController;
    await t.pump();
    expect(c.settlingRange, isNull, reason: 'the words land at full strength at once');
  });
}
