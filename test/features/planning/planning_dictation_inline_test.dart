// Dictation (plan 2026-12-03, Task 13): the mic in the plan's own title and
// a checklist's "Add item", both raw fields. The title saves when it loses
// focus, so the words heard must land before that save reads the text
// (Review Focus 2).
import 'dart:async';

import 'package:attune/core/dictation/dictation_permissions.dart';
import 'package:attune/core/dictation/dictation_providers.dart';
import 'package:attune/core/dictation/widgets/dictation_field_mic.dart';
import 'package:attune/core/dictation/widgets/dictation_mic_button.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/dictation/support/dictation_test_overrides.dart';
import '../../core/dictation/support/fake_dictation_permissions.dart';
import '../../core/dictation/support/fake_dictation_service.dart';
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

// The title is the page's first field; "Add item" is the one with a +.
Finder get _title => find.byType(TextField).first;
Finder get _addItem => find.byWidgetPredicate((w) => w is TextField && w.decoration?.prefixIcon != null);
Finder _micIn(Finder field) => find.descendant(of: field, matching: find.byType(DictationMicButton));

Map<String, dynamic> _renamed(Map<String, dynamic> p) => {
      'entry': {...fakeEntryDetailJson()['entry'] as Map, 'title': p['p_title']},
    };

FakePlanningGateway _gateway({String title = 'Saturday shop'}) => FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(title: title, blocks: [
            fakeBlockJson(id: 'c', payload: {'title': 'Packing'}, items: [fakeItemJson(id: 'i1', text: 'Tomatoes')]),
          ]),
      'update_planning_entry': _renamed,
    });

class _Rig {
  _Rig(this.g, {this.permissions, this.signal});
  final FakePlanningGateway g;
  final DictationPermissions? permissions;
  final StreamController<void>? signal;
  final fake = FakeDictationService();

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(planningTestApp(g, _screen, overrides: [
      ...dictationTestOverrides(fake, permissions: permissions),
      if (signal != null) planningChangeSignalProvider.overrideWith((ref, id) => signal!.stream),
    ]));
    await tester.pumpAndSettle();
  }

  Future<void> start(WidgetTester tester, Finder field) async {
    await tester.tap(_micIn(field));
    await tester.pump();
    await tester.pump();
    fake.emitStarted();
    await tester.pump();
  }

  Future<void> say(WidgetTester tester, String words, {bool isFinal = false}) async {
    fake.emitWords(words, isFinal: isFinal);
    await tester.pump();
  }
}

String _text(WidgetTester tester, Finder field) => tester.widget<TextField>(field).controller!.text;

void main() {
  testWidgets('plan title: words heard before leaving are saved', (tester) async {
    final rig = _Rig(_gateway());
    await rig.open(tester);
    expect(_micIn(_title), findsOneWidget);
    await tester.enterText(_title, '');
    await tester.pump();
    await rig.start(tester, _title);
    await rig.say(tester, 'weekend in Porto');
    expect(_text(tester, _title), '', reason: 'provisional words are painted, not in the text');
    // A tap on the page (not a field) puts the keyboard away, which saves.
    await tester.tapAt(tester.getBottomLeft(find.byType(Scaffold).first) - const Offset(-20, 20));
    await tester.pumpAndSettle();
    expect(rig.g.callsTo('update_planning_entry').single['p_title'], 'Weekend in Porto');
    expect(rig.fake.cancelCalls, 1, reason: 'the mic stopped');
  });

  testWidgets('plan title: words heard are saved when focus moves away without a touch', (tester) async {
    // A focus change with no pointer (a hardware Tab, a sheet taking focus):
    // only the focus listener's keep line lands the words before the save.
    final rig = _Rig(_gateway());
    await rig.open(tester);
    await tester.enterText(_title, '');
    await tester.pump();
    await rig.start(tester, _title);
    await rig.say(tester, 'weekend in Porto');
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect(rig.g.callsTo('update_planning_entry').single['p_title'], 'Weekend in Porto');
  });

  testWidgets("plan title: a partner's rename doesn't overwrite words while dictating", (tester) async {
    final signal = StreamController<void>.broadcast();
    addTearDown(signal.close);
    // The explanation is up first: the title isn't focused while it shows.
    final permissions = FakeDictationPermissions(DictationPermission.askable);
    final rig = _Rig(_gateway(), permissions: permissions, signal: signal);
    await rig.open(tester);
    await tester.tap(_micIn(_title));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Talk instead of typing'), findsOneWidget);
    // The partner renames the plan meanwhile.
    rig.g.handlers['get_planning_entry'] = (_) => fakeEntryDetailJson(title: "Kofi's trip");
    signal.add(null);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_text(tester, _title), 'Saturday shop', reason: 'the session holds the field');
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(rig.fake.listenCalls, hasLength(1), reason: 'the rename did not cut the session');
    rig.fake.emitStarted();
    await tester.pump();
    await rig.say(tester, 'to Porto', isFinal: true);
    await tester.pumpAndSettle();
    expect(_text(tester, _title), 'Saturday shop to Porto');
  });

  // Final review I1: the rename held back during the session is shown when
  // the session ends with no words, and is never reverted afterwards.
  for (final declined in [true, false]) {
    testWidgets(
        "plan title: a partner's rename held during a session that ends with no words is shown, "
        'not reverted (${declined ? 'explanation declined' : 'nothing heard'})', (tester) async {
      final signal = StreamController<void>.broadcast();
      addTearDown(signal.close);
      final rig = _Rig(_gateway(),
          permissions: FakeDictationPermissions(declined ? DictationPermission.askable : DictationPermission.granted),
          signal: signal);
      await rig.open(tester);
      await tester.tap(_micIn(_title));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      rig.g.handlers['get_planning_entry'] = (_) => fakeEntryDetailJson(title: "Kofi's trip");
      signal.add(null);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_text(tester, _title), 'Saturday shop', reason: 'held while the session runs');
      if (declined) {
        await tester.tap(find.text('Not now'));
      } else {
        rig.fake.emitStarted();
        await tester.pump();
        rig.fake.emitWords('', isFinal: true);
      }
      await tester.pumpAndSettle();
      // In and out of the title without typing.
      await tester.tap(_title);
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(rig.g.callsTo('update_planning_entry'), isEmpty, reason: "the partner's rename is not reverted");
      expect(_text(tester, _title), "Kofi's trip");
    });
  }

  testWidgets('Add item: dictate then Done adds the item', (tester) async {
    final g = _gateway();
    g.handlers['add_planning_block_item'] = (p) => fakeItemJson(id: 'i2', text: p['p_text'] as String, sortKey: 'W');
    final rig = _Rig(g);
    await rig.open(tester);
    expect(_micIn(_addItem), findsOneWidget);
    await tester.tap(_addItem);
    await tester.pump();
    await rig.start(tester, _addItem);
    await rig.say(tester, 'sunscreen');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(g.callsTo('add_planning_block_item').single['p_text'], 'Sunscreen');
    expect(_text(tester, _addItem), isEmpty, reason: 'ready for the next item');
  });

  testWidgets('the mic sits at the end of each title and never pushes it past the screen at 200% text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final rig = _Rig(_gateway(title: 'A very long plan title that wraps onto more than one line'));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(planningTestApp(rig.g, _screen, overrides: dictationTestOverrides(rig.fake)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(MediaQuery.textScalerOf(tester.element(_title)).scale(10), 20, reason: 'really at 200%');
    final page = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;
    for (final field in [_title, _addItem]) {
      await tester.scrollUntilVisible(field, 100, scrollable: page);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final mic = _micIn(field);
      expect(mic, findsOneWidget);
      expect(tester.getSize(mic), const Size(48, 48));
      expect(tester.getTopRight(mic).dx, lessThanOrEqualTo(320));
      expect(tester.getTopRight(mic).dx, closeTo(tester.getTopRight(field).dx, 0.5), reason: 'at the end');
    }
  });

  testWidgets("the flag read for the first time: the mic's place is kept, and the mic fades in without moving the text",
      (tester) async {
    final read = Completer<bool>();
    final fake = FakeDictationService();
    await tester.pumpWidget(planningTestApp(_gateway(), _screen, overrides: [
      ...dictationTestOverrides(fake, overrideFlag: false),
      dictationFlagReaderProvider.overrideWithValue(() => read.future),
    ]));
    await tester.pumpAndSettle();
    final editable = find.descendant(of: _title, matching: find.byType(EditableText));
    final kept = find.descendant(of: _title, matching: find.byType(DictationFieldMic));
    expect(kept, findsOneWidget);
    expect(tester.widget<DictationFieldMic>(kept).target, isNull, reason: 'only the place, no mic yet');
    final before = tester.getRect(editable);
    final placeBefore = tester.getRect(kept);
    read.complete(true);
    await tester.pump();
    await tester.pump();
    expect(_micIn(_title), findsOneWidget);
    expect(tester.getRect(editable), before, reason: 'the text did not move');
    expect(tester.getRect(kept), placeBefore, reason: 'the mic sits in the kept place');
    await tester.pumpAndSettle();
  });

  testWidgets('flag off: the title and Add item have no mic and no kept place', (tester) async {
    final fake = FakeDictationService();
    await tester.pumpWidget(planningTestApp(_gateway(), _screen, overrides: dictationTestOverrides(fake, flag: false)));
    await tester.pumpAndSettle();
    expect(find.byType(DictationMicButton), findsNothing);
    expect(tester.widget<TextField>(_title).decoration!.suffixIcon, isNull);
    expect(tester.widget<TextField>(_addItem).decoration!.suffixIcon, isNull);
  });
}
