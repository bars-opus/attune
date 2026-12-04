// Dictation (plan 2026-12-03, Task 14): cross-field conflicts on the real
// plan page. One field dictates at a time; touching the page, a voice
// message or the app going away stops the mic and keeps what was heard.
import 'package:attune/core/dictation/dictation_machine.dart' show DictationPhase;
import 'package:attune/core/dictation/dictation_permissions.dart';
import 'package:attune/core/dictation/dictation_session.dart' show dictationSessionProvider;
import 'package:attune/core/dictation/widgets/dictation_mic_button.dart';
import 'package:attune/core/services/media/microphone_claim.dart';
import 'package:attune/features/planning/presentation/screens/planning_entry_screen.dart';
import 'package:attune/features/planning/presentation/widgets/inline_text_block.dart';
import 'package:attune/features/planning/presentation/widgets/planning_ribbon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_test/flutter_test.dart';

import '../../core/dictation/support/dictation_test_overrides.dart';
import '../../core/dictation/support/fake_dictation_permissions.dart';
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

FakePlanningGateway _gateway() => FakePlanningGateway({
      'get_planning_entry': (_) => fakeEntryDetailJson(blocks: [_textBlock()]),
      'update_planning_entry': (p) => {
            'entry': {...fakeEntryDetailJson()['entry'] as Map, 'title': p['p_title']},
          },
      'update_planning_block': (p) => _textBlock(text: 'saved', version: 2),
    });

Finder get _title => find.byType(TextField).first;
Finder get _titleMic => find.descendant(of: _title, matching: find.byType(DictationMicButton));
Finder get _ribbonMic =>
    find.descendant(of: find.byType(PlanningRibbon), matching: find.byType(DictationMicButton));

QuillController _block(WidgetTester tester) =>
    tester.state<InlineTextBlockState>(find.byType(InlineTextBlock)).controller;

DictationPhase _phase(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(InlineTextBlock))).read(dictationSessionProvider).machine.phase;

class _Rig {
  _Rig(this.g, {this.permissions});
  final FakePlanningGateway g;
  final DictationPermissions? permissions;
  final fake = FakeDictationService();
  final claim = MicrophoneClaim();

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
        planningTestApp(g, _screen, overrides: dictationTestOverrides(fake, claim: claim, permissions: permissions)));
    await tester.pumpAndSettle();
  }

  Future<void> start(WidgetTester tester, Finder mic) async {
    await tester.tap(mic);
    await tester.pump();
    await tester.pump();
    fake.emitStarted();
    await tester.pump();
  }

  Future<void> say(WidgetTester tester, String words) async {
    fake.emitWords(words);
    await tester.pump();
  }

  /// The cursor after 'Hello' (the block becomes the ribbon's).
  Future<void> focusText(WidgetTester tester) async {
    await tester.tap(find.byType(QuillEditor));
    await tester.pumpAndSettle();
    _block(tester).updateSelection(const TextSelection.collapsed(offset: 5), ChangeSource.local);
    await tester.pump();
  }
}

void main() {
  testWidgets("title then ribbon: starting the second keeps the first's words", (tester) async {
    final rig = _Rig(_gateway());
    await rig.open(tester);
    await tester.enterText(_title, '');
    await tester.pump();
    await rig.start(tester, _titleMic);
    await rig.say(tester, 'weekend in Porto');
    // Into the note: the title's words land (and its focus-loss save runs).
    await rig.focusText(tester);
    expect(tester.widget<TextField>(_title).controller!.text, 'Weekend in Porto');
    expect(rig.g.callsTo('update_planning_entry').single['p_title'], 'Weekend in Porto');
    expect(rig.fake.cancelCalls, 1);
    await rig.start(tester, _ribbonMic);
    expect(_phase(tester), DictationPhase.listening);
    await rig.say(tester, 'pick up flowers');
    expect(_block(tester).document.toPlainText(), 'Hello pick up flowers\n');
    expect(tester.widget<TextField>(_title).controller!.text, 'Weekend in Porto', reason: 'the title is untouched');
    expect(rig.fake.listenCalls, hasLength(2));
  });

  testWidgets('tapping the page background stops cleanly', (tester) async {
    final rig = _Rig(_gateway());
    await rig.open(tester);
    await rig.focusText(tester);
    await rig.start(tester, _ribbonMic);
    await rig.say(tester, 'pick up flowers');
    // The page's own outside tap (it puts the keyboard away).
    await tester.tapAt(tester.getCenter(find.byType(InlineTextBlock)) + const Offset(0, 160));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_phase(tester), DictationPhase.idle, reason: 'the mic is never left on without its button');
    expect(rig.fake.cancelCalls, 1);
    expect(_block(tester).document.toPlainText(), 'Hello pick up flowers\n', reason: 'the words are kept');
    await tester.pump(InlineTextBlock.debounce);
    await tester.pumpAndSettle();
    expect(rig.g.callsTo('update_planning_block').single['p_payload'].toString(), contains('Hello pick up flowers'));
  });

  testWidgets("the first-use explanation taking focus doesn't cut a text block's session", (tester) async {
    final rig = _Rig(_gateway(), permissions: FakeDictationPermissions(DictationPermission.askable));
    await rig.open(tester);
    await rig.focusText(tester);
    await tester.tap(_ribbonMic);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Talk instead of typing'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    rig.fake.emitStarted();
    await tester.pump();
    expect(_phase(tester), DictationPhase.listening);
    await rig.say(tester, 'pick up flowers');
    expect(_block(tester).document.toPlainText(), 'Hello pick up flowers\n', reason: 'the words still land here');
    rig.fake.emitWords('pick up flowers', isFinal: true);
    await tester.pumpAndSettle();
    expect(_block(tester).document.toPlainText(), 'Hello pick up flowers\n');
  });

  testWidgets("a voice message holding the microphone: the plan's mic says to finish it first", (tester) async {
    final rig = _Rig(_gateway());
    await rig.open(tester);
    await rig.claim.claimForVoiceMessage();
    await tester.tap(_titleMic);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Finish your voice message first.'), findsOneWidget);
    expect(rig.fake.listenCalls, isEmpty);
    expect(tester.widget<TextField>(_title).controller!.text, 'Saturday shop', reason: 'the field is unchanged');
    final text = tester.widget<Text>(find.text('Finish your voice message first.'));
    final scheme = Theme.of(tester.element(find.text('Finish your voice message first.'))).colorScheme;
    expect(text.style?.color, isNot(scheme.error), reason: 'calm, never error red');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Finish your voice message first.'), findsNothing, reason: 'the message goes by itself');
  });

  testWidgets('the app going to the background mid-word keeps the words and stops the mic', (tester) async {
    final rig = _Rig(_gateway());
    await rig.open(tester);
    await tester.enterText(_title, '');
    await tester.pump();
    await rig.start(tester, _titleMic);
    await rig.say(tester, 'weekend in Por');
    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(_phase(tester), DictationPhase.idle);
    expect(rig.fake.cancelCalls, 1);
    expect(tester.widget<TextField>(_title).controller!.text, 'Weekend in Por');
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
