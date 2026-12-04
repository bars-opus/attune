// Dictation (plan 2026-12-03, Task 11): text blocks and the ribbon mic.
// Planning and the journal share NoteTextBlock and the ribbon, so these
// cover both. Provisional words are never saved; leaving keeps the heard
// words; a newer version waits until the words are committed; one undo
// removes them.
import 'dart:async';
import 'dart:convert';

import 'package:attune/core/dictation/dictation_machine.dart' show DictationPhase;
import 'package:attune/core/dictation/dictation_session.dart' show dictationSessionProvider;
import 'package:attune/core/dictation/widgets/dictation_mic_button.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/inline_text_block.dart';
import 'package:attune/features/planning/presentation/widgets/planning_ribbon.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/dictation/support/dictation_test_overrides.dart';
import '../../core/dictation/support/fake_dictation_service.dart';
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _screen = PlanningEntryScreen(relationshipId: 'r1', entryId: 'e1');

Map<String, dynamic> _textBlock({String text = 'Hello', int version = 1}) =>
    fakeBlockJson(id: 'b1', type: 'text', plainText: text, version: version, sortKey: 'V', payload: {
      'delta': [
        {'insert': '$text\n'}
      ]
    });

FakePlanningGateway _gateway({List<Map<String, dynamic>>? blocks}) =>
    FakePlanningGateway({'get_planning_entry': (_) => fakeEntryDetailJson(blocks: blocks ?? [_textBlock()])});

QuillController _controller(WidgetTester tester, [int i = 0]) =>
    tester.state<InlineTextBlockState>(find.byType(InlineTextBlock).at(i)).controller;

DictationPhase _phase(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(PlanningRibbon))).read(dictationSessionProvider).machine.phase;

bool _hasRun(QuillController c) => jsonEncode(c.document.toDelta().toJson()).contains('dictation-provisional');

Finder get _ribbonMic =>
    find.descendant(of: find.byType(PlanningRibbon), matching: find.byType(DictationMicButton));

Finder _ribbon(String label) => find.descendant(of: find.byType(PlanningRibbon), matching: find.text(label));

String _sentText(Map<String, dynamic> call) {
  final delta = (call['p_payload'] as Map)['delta'] as List;
  return Document.fromJson(List<Map<String, dynamic>>.from(delta.map((o) => Map<String, dynamic>.from(o as Map))))
      .toPlainText();
}

class _Rig {
  _Rig(this.g, {this.flag = true, this.signal});
  final FakePlanningGateway g;
  final bool flag;
  final StreamController<void>? signal;
  final fake = FakeDictationService();

  Future<void> open(WidgetTester tester, {bool pushed = false}) async {
    final overrides = [
      ...dictationTestOverrides(fake, flag: flag),
      if (signal != null) planningChangeSignalProvider.overrideWith((ref, id) => signal!.stream),
    ];
    await tester.pumpWidget(planningTestApp(
        g,
        pushed
            ? Builder(
                builder: (c) => TextButton(
                  onPressed: () => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => _screen)),
                  child: const Text('open'),
                ),
              )
            : _screen,
        overrides: overrides));
    await tester.pumpAndSettle();
    if (pushed) {
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }
  }

  /// Puts the cursor after 'Hello' (the block becomes the ribbon's).
  Future<void> focusEnd(WidgetTester tester) async {
    await tester.tap(find.byType(QuillEditor));
    await tester.pumpAndSettle();
    _controller(tester).updateSelection(const TextSelection.collapsed(offset: 5), ChangeSource.local);
    await tester.pump();
  }

  /// Taps the ribbon mic and lets getting ready finish.
  Future<void> start(WidgetTester tester) async {
    await tester.tap(_ribbonMic);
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

void main() {
  testWidgets('the ribbon shows the mic once text is active, and none with the flag off', (tester) async {
    final on = _Rig(_gateway());
    await on.open(tester);
    expect(_ribbonMic, findsNothing, reason: 'no text block is active yet');
    await on.focusEnd(tester);
    expect(_ribbonMic, findsOneWidget);
    expect(tester.getSize(_ribbonMic), const Size(48, 48));

    await tester.pumpWidget(const SizedBox());
    final off = _Rig(_gateway(), flag: false);
    await off.open(tester);
    await off.focusEnd(tester);
    expect(_ribbonMic, findsNothing);
  });

  testWidgets("the ribbon mic's gap follows the reading direction (right-to-left too)", (tester) async {
    // Final review minor 4: the gap sits at the end, the screen-edge side.
    final rig = _Rig(_gateway());
    await rig.open(tester);
    await rig.focusEnd(tester);
    final pad = tester
        .widget<Padding>(find.ancestor(of: _ribbonMic, matching: find.byType(Padding)).first)
        .padding;
    expect(pad.resolve(TextDirection.ltr).right, greaterThan(0));
    expect(pad.resolve(TextDirection.rtl).left, pad.resolve(TextDirection.ltr).right);
    expect(pad.resolve(TextDirection.rtl).right, 0);
  });

  testWidgets('provisional words are never sent', (tester) async {
    final g = _gateway();
    g.handlers['update_planning_block'] = (p) => _textBlock(text: 'Hello pick up flowers', version: 2);
    final rig = _Rig(g);
    await rig.open(tester);
    await rig.focusEnd(tester);
    await rig.start(tester);
    await rig.say(tester, 'pick up');
    await tester.pump(const Duration(seconds: 1));
    await rig.say(tester, 'pick up flowers');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(_controller(tester).document.toPlainText(), 'Hello pick up flowers\n', reason: 'shown in place');
    expect(g.callsTo('update_planning_block'), isEmpty, reason: 'partials never save');
    await rig.say(tester, 'pick up flowers', isFinal: true);
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
    final call = g.callsTo('update_planning_block').single;
    expect(_sentText(call), endsWith('Hello pick up flowers\n'));
    expect(jsonEncode(call['p_payload']), isNot(contains('dictation-provisional')));
  });

  testWidgets('a pause save that falls mid-session sends only committed text, the selection kept', (tester) async {
    final g = _gateway();
    g.handlers['update_planning_block'] = (p) => _textBlock(text: 'Hellox', version: 2);
    final rig = _Rig(g);
    await rig.open(tester);
    await rig.focusEnd(tester);
    await rig.start(tester);
    final c = _controller(tester);
    // Typing before any words: the pause save is now pending.
    c.replaceText(5, 0, 'x', const TextSelection.collapsed(offset: 6));
    await tester.pump();
    // Select 'Hello'; the words will take its place.
    c.updateSelection(const TextSelection(baseOffset: 0, extentOffset: 5), ChangeSource.local);
    await tester.pump();
    await rig.say(tester, 'hi there');
    expect(c.document.toPlainText(), 'Hi there x\n');
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
    final call = g.callsTo('update_planning_block').single;
    expect(_sentText(call), 'Hellox\n', reason: 'no provisional words, and the selected words kept');
    expect(jsonEncode(call['p_payload']), isNot(contains('dictation-provisional')));
    g.handlers['update_planning_block'] = (p) => _textBlock(text: 'Hi there x', version: 3);
    await rig.say(tester, 'hi there', isFinal: true);
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
    expect(_sentText(g.callsTo('update_planning_block').last), 'Hi there x\n');
    expect(g.callsTo('update_planning_block').last['p_version'], 2);
  });

  testWidgets('Home and Insert are paused while dictating', (tester) async {
    final rig = _Rig(_gateway());
    await rig.open(tester);
    await rig.focusEnd(tester);
    await rig.start(tester);
    await tester.pumpAndSettle();
    final paused = find.descendant(
        of: find.byType(PlanningRibbon),
        matching: find.byWidgetPredicate((w) => w is AnimatedOpacity && w.opacity == 0.38));
    expect(paused, findsWidgets);
    await tester.tap(_ribbon('Insert'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(_ribbon('Checklist'), findsNothing, reason: 'Insert did not open');
    expect(_ribbonMic, findsOneWidget, reason: 'the mic stays reachable');
    await rig.say(tester, 'done', isFinal: true);
    await tester.pumpAndSettle();
    expect(paused, findsNothing);
    await tester.tap(_ribbon('Insert'));
    await tester.pumpAndSettle();
    expect(_ribbon('Checklist'), findsOneWidget);
  });

  testWidgets('leaving the plan mid-dictation saves the heard words', (tester) async {
    final g = _gateway();
    g.handlers['update_planning_block'] = (p) => _textBlock(text: 'Hello pick up', version: 2);
    final rig = _Rig(g);
    await rig.open(tester, pushed: true);
    await rig.focusEnd(tester);
    await rig.start(tester);
    await rig.say(tester, 'pick up');
    await tester.pageBack();
    await tester.pumpAndSettle();
    final call = g.callsTo('update_planning_block').single;
    expect(_sentText(call), 'Hello pick up\n');
    expect(jsonEncode(call['p_payload']), isNot(contains('dictation-provisional')));
  });

  testWidgets('a newer version waits while dictating, then meets the conflict sheet', (tester) async {
    final signal = StreamController<void>.broadcast();
    addTearDown(signal.close);
    final g = _gateway();
    g.handlers['update_planning_block'] = (p) => throw PostgrestException(
        message: 'planning:stale_version',
        code: 'P0001',
        hint: jsonEncode({'current': _textBlock(text: 'Kofi wrote this', version: 2)}));
    final rig = _Rig(g, signal: signal);
    await rig.open(tester);
    await rig.focusEnd(tester);
    await rig.start(tester);
    await rig.say(tester, 'pick up');
    // A partner's newer save arrives mid-session.
    g.handlers['get_planning_entry'] =
        (_) => fakeEntryDetailJson(blocks: [_textBlock(text: 'Kofi wrote this', version: 2)]);
    signal.add(null);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_controller(tester).document.toPlainText(), 'Hello pick up\n', reason: 'the block did not reload');
    await rig.say(tester, 'pick up', isFinal: true);
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
    expect(find.text('Your partner just changed this'), findsOneWidget);
    expect(g.callsTo('update_planning_block').single['p_version'], 1);
    expect(_sentText(g.callsTo('update_planning_block').single), 'Hello pick up\n');
  });

  testWidgets('one undo removes the dictated words', (tester) async {
    final g = _gateway();
    g.handlers['update_planning_block'] = (p) => _textBlock(text: 'Hello pick up flowers', version: 2);
    final rig = _Rig(g);
    await rig.open(tester);
    await rig.focusEnd(tester);
    await rig.start(tester);
    await rig.say(tester, 'pick up');
    await rig.say(tester, 'pick up flowers');
    await rig.say(tester, 'pick up flowers', isFinal: true);
    await tester.pumpAndSettle();
    final c = _controller(tester);
    expect(c.document.toPlainText(), 'Hello pick up flowers\n');
    c.undo();
    expect(c.document.toPlainText(), 'Hello\n');
    expect(c.hasUndo, isFalse);
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
  });

  group('review fix pass', () {
    testWidgets('I5: touching a non-text block keeps the words and stops listening', (tester) async {
      final g = _gateway(blocks: [_textBlock(), fakeBlockJson(id: 'c1', type: 'checklist', sortKey: 'W')]);
      g.handlers['update_planning_block'] = (p) => _textBlock(text: 'Hello pick up', version: 2);
      final rig = _Rig(g);
      await rig.open(tester);
      await rig.focusEnd(tester);
      await rig.start(tester);
      await rig.say(tester, 'pick up');
      final gesture = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('block-c1'))));
      await gesture.up();
      await tester.pump();
      expect(_controller(tester).document.toPlainText(), 'Hello pick up\n');
      expect(_hasRun(_controller(tester)), isFalse);
      expect(_phase(tester), isNot(DictationPhase.listening));
      expect(rig.fake.stopCalls + rig.fake.cancelCalls, greaterThanOrEqualTo(1));
      // Later words from the platform never land anywhere.
      await rig.say(tester, 'pick up flowers', isFinal: true);
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pumpAndSettle();
      expect(_controller(tester).document.toPlainText(), 'Hello pick up\n');
      expect(_sentText(g.callsTo('update_planning_block').single), 'Hello pick up\n');
    });

    testWidgets('I5: moving to another text block keeps the words in the first and stops listening', (tester) async {
      final g = _gateway(blocks: [_textBlock(), fakeBlockJson(id: 'b2', type: 'text', plainText: 'World', sortKey: 'W', payload: {
          'delta': [
            {'insert': 'World\n'}
          ]
        })]);
      g.handlers['update_planning_block'] = (p) => _textBlock(text: 'Hello pick up', version: 2);
      final rig = _Rig(g);
      await rig.open(tester);
      await tester.tap(find.byType(QuillEditor).first);
      await tester.pumpAndSettle();
      _controller(tester).updateSelection(const TextSelection.collapsed(offset: 5), ChangeSource.local);
      await tester.pump();
      await rig.start(tester);
      await rig.say(tester, 'pick up');
      await tester.tap(find.byType(QuillEditor).last);
      await tester.pump();
      await tester.pump();
      expect(_controller(tester).document.toPlainText(), 'Hello pick up\n');
      expect(_hasRun(_controller(tester)), isFalse);
      expect(_controller(tester, 1).document.toPlainText(), 'World\n');
      expect(_phase(tester), isNot(DictationPhase.listening));
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pumpAndSettle();
      expect(_sentText(g.callsTo('update_planning_block').single), 'Hello pick up\n');
    });

    testWidgets('I7: the undo shortcut while words show keeps them, then undoes them', (tester) async {
      final rig = _Rig(_gateway()..handlers['update_planning_block'] = (p) => _textBlock(version: 2));
      await rig.open(tester);
      await rig.focusEnd(tester);
      await rig.start(tester);
      await rig.say(tester, 'pick up');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      final c = _controller(tester);
      expect(c.document.toPlainText(), 'Hello\n');
      expect(_hasRun(c), isFalse);
      expect(_phase(tester), isNot(DictationPhase.listening));
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pumpAndSettle();
    });

    testWidgets('I7: the redo shortcut while words show keeps them, untouched', (tester) async {
      final rig = _Rig(_gateway()..handlers['update_planning_block'] = (p) => _textBlock(text: 'Hello pick up', version: 2));
      await rig.open(tester);
      await rig.focusEnd(tester);
      await rig.start(tester);
      await rig.say(tester, 'pick up');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyY);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      final c = _controller(tester);
      expect(c.document.toPlainText(), 'Hello pick up\n');
      expect(_hasRun(c), isFalse);
      expect(_phase(tester), isNot(DictationPhase.listening));
      await tester.pump(const Duration(milliseconds: 1100));
      await tester.pumpAndSettle();
    });
  
    testWidgets('the ribbon mic fades in with the active text; instant with reduce motion', (tester) async {
      Finder fade() => find.ancestor(of: _ribbonMic, matching: find.byType(FadeTransition)).first;
      final rig = _Rig(_gateway());
      await rig.open(tester);
      await tester.tap(find.byType(QuillEditor));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(_ribbonMic, findsOneWidget);
      expect(tester.widget<FadeTransition>(fade()).opacity.value, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(tester.widget<FadeTransition>(fade()).opacity.value, 1);

      await tester.pumpWidget(const SizedBox());
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final still = _Rig(_gateway());
      await still.open(tester);
      await tester.tap(find.byType(QuillEditor));
      await tester.pump();
      await tester.pump();
      expect(_ribbonMic, findsOneWidget);
      expect(tester.widget<FadeTransition>(fade()).opacity.value, 1);
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });
  });
}
