// Dictation (plan 2026-12-03, Task 8): the mic button. 48dp, named Dictate /
// Stop dictating, preparing on the tap frame, a level ring that follows the
// voice, announced start and stop, the calm first-use explanation, calm
// onSurface messages (Open settings where it helps), reduce motion.
import 'package:attune/app/app.dart' show appLocalizationsDelegates;
import 'package:attune/core/dictation/dictation_config.dart';
import 'package:attune/core/dictation/dictation_machine.dart' hide Feedback;
import 'package:attune/core/dictation/dictation_permissions.dart';
import 'package:attune/core/dictation/dictation_text_controller.dart';
import 'package:attune/core/dictation/widgets/dictation_message_bubble.dart';
import 'package:attune/core/dictation/widgets/dictation_mic_button.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/chat/support/chat_test_harness.dart' show withScreenUtil;
import 'support/dictation_test_overrides.dart';
import 'support/fake_dictation_permissions.dart';
import 'support/fake_dictation_service.dart';

class _Rig {
  _Rig({DictationPermissions? permissions})
    : permissions =
          permissions ?? FakeDictationPermissions(DictationPermission.granted);
  final fake = FakeDictationService();
  final haptics = FakeHaptics();
  final DictationPermissions permissions;
  final c = DictationTextEditingController(text: 'Buy eggs');
  final focus = FocusNode();

  Future<void> pump(
    WidgetTester tester, {
    double textScale = 1,
    bool reduceMotion = false,
  }) async {
    c.dictationFocusNode = focus;
    addTearDown(c.dispose);
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: dictationTestOverrides(
          fake,
          permissions: permissions,
          haptics: haptics,
        ),
        child: withScreenUtil(
          MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            home: Builder(
              builder:
                  (context) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(textScale),
                      disableAnimations: reduceMotion,
                    ),
                    child: Scaffold(
                      body: Center(
                        child: SizedBox(
                          width: 320,
                          child: TextField(
                            controller: c,
                            focusNode: focus,
                            decoration: InputDecoration(
                              suffixIcon: DictationMicButton(target: c),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(); // the flag
  }

  /// Taps the mic and lets getting ready finish.
  Future<void> start(WidgetTester tester) async {
    await tester.tap(find.byType(DictationMicButton));
    await tester.pump();
    await tester.pump();
    fake.emitStarted();
    await tester.pump();
  }
}

Finder get _ring => find.byWidgetPredicate(
  (w) => w is CustomPaint && w.painter is DictationLevelRingPainter,
);

double _ringRadius(WidgetTester tester) =>
    (tester.widget<CustomPaint>(_ring).painter! as DictationLevelRingPainter)
        .radius;

/// What a screen reader was asked to read out, in order.
List<String> _announcements(WidgetTester tester) {
  final messenger = tester.binding.defaultBinaryMessenger;
  final said = <String>[];
  messenger.setMockDecodedMessageHandler<dynamic>(
    SystemChannels.accessibility,
    (message) async {
      final event = message as Map<Object?, Object?>;
      if (event['type'] == 'announce') {
        said.add((event['data'] as Map<Object?, Object?>)['message'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => messenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      null,
    ),
  );
  return said;
}

void main() {
  testWidgets('idle: a 48dp button named Dictate', (tester) async {
    final handle = tester.ensureSemantics();
    final rig = _Rig();
    await rig.pump(tester);
    expect(tester.getSize(find.byType(DictationMicButton)), const Size(48, 48));
    expect(find.bySemanticsLabel('Dictate'), findsOneWidget);
    expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('tap: preparing shows on the same frame', (tester) async {
    final rig = _Rig();
    await rig.pump(tester);
    await tester.tap(find.byType(DictationMicButton));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
  });

  // Final review minor 3: the getting-ready ring fades in and out with the
  // disc, not popping; instant with reduce motion.
  double spinnerOpacity(WidgetTester tester) => tester
      .widget<FadeTransition>(find
          .ancestor(of: find.byType(CircularProgressIndicator), matching: find.byType(FadeTransition))
          .first)
      .opacity
      .value;

  testWidgets('the getting-ready ring fades in, then out', (tester) async {
    final rig = _Rig();
    await rig.pump(tester);
    await tester.tap(find.byType(DictationMicButton));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(spinnerOpacity(tester), lessThan(1), reason: 'fading in');
    await tester.pump(kDictationMorphDuration ~/ 2);
    expect(spinnerOpacity(tester), allOf(greaterThan(0), lessThan(1)));
    await tester.pump(kDictationMorphDuration);
    expect(spinnerOpacity(tester), 1);
    rig.fake.emitStarted();
    await tester.pump();
    await tester.pump(kDictationMorphDuration ~/ 2);
    expect(find.byType(CircularProgressIndicator), findsOneWidget, reason: 'fading out');
    expect(spinnerOpacity(tester), allOf(greaterThan(0), lessThan(1)));
    await tester.pump(kDictationMorphDuration);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('reduce motion: the getting-ready ring comes and goes at once', (tester) async {
    final rig = _Rig();
    await rig.pump(tester, reduceMotion: true);
    await tester.tap(find.byType(DictationMicButton));
    await tester.pump();
    expect(spinnerOpacity(tester), 1, reason: 'no fade');
    rig.fake.emitStarted();
    await tester.pump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('listening: stop glyph, named Stop dictating, the level moves the ring', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final rig = _Rig();
    await rig.pump(tester);
    await rig.start(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.stop_rounded), findsOneWidget);
    expect(find.bySemanticsLabel('Stop dictating'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(rig.focus.hasFocus, isTrue, reason: 'listening focuses the field');
    final quiet = _ringRadius(tester);
    expect(quiet, closeTo(18, 0.01));
    rig.fake.emitLevel(1);
    await tester.pump(); // the ring hears the new level
    await tester.pump(kDictationLevelResponse ~/ 2);
    final midway = _ringRadius(tester);
    expect(midway, greaterThan(18));
    expect(midway, lessThan(24), reason: 'smoothed, not a jump');
    await tester.pump(kDictationLevelResponse);
    expect(_ringRadius(tester), closeTo(24, 0.01));
    expect(rig.haptics.lightCount, 1);
    handle.dispose();
  });

  testWidgets('start and stop are announced', (tester) async {
    final said = _announcements(tester);
    final rig = _Rig();
    await rig.pump(tester);
    await rig.start(tester);
    expect(said, ['Listening']);
    rig.fake.emitWords('and milk', isFinal: true);
    await tester.pump();
    expect(said, ['Listening', 'Stopped dictating']);
    expect(rig.c.text, 'Buy eggs and milk');
    expect(rig.haptics.lightCount, 2);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('settle: committed words fade in over the settle duration', (
    tester,
  ) async {
    final rig = _Rig();
    await rig.pump(tester);
    await rig.start(tester);
    rig.fake.emitWords('and milk', isFinal: true);
    await tester.pump();
    expect(rig.c.settlingRange, isNotNull);
    await tester.pump(kDictationSettleDuration ~/ 2);
    expect(rig.c.settleProgress, inExclusiveRange(0, 1));
    await tester.pump(kDictationSettleDuration);
    expect(rig.c.settlingRange, isNull);
  });

  testWidgets('first tap shows the calm explanation; Not now asks nothing', (
    tester,
  ) async {
    final permissions = FakeDictationPermissions(DictationPermission.askable);
    final rig = _Rig(permissions: permissions);
    await rig.pump(tester);
    await tester.tap(find.byType(DictationMicButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Talk instead of typing'), findsOneWidget);
    expect(
      find.textContaining("doesn't record or keep anything you say"),
      findsOneWidget,
    );
    await tester.tap(find.text('Not now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(permissions.requests, 0);
    expect(rig.fake.listenCalls, isEmpty);
    expect(rig.c.text, 'Buy eggs');
    expect(find.byType(DictationMessageBubble), findsNothing);
    expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
  });

  testWidgets(
    'the explanation discloses the phone\'s own speech service (Decision 4, plan 2026-12-03 Phase 2)',
    (tester) async {
      final permissions = FakeDictationPermissions(DictationPermission.askable);
      final rig = _Rig(permissions: permissions);
      await rig.pump(tester);
      await tester.tap(find.byType(DictationMicButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.textContaining(
          "where it can't, your phone may use Apple's or Google's speech service",
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Not now'));
      await tester.pump(const Duration(milliseconds: 500));
    },
  );

  testWidgets('first tap: Continue asks, then listens', (tester) async {
    final permissions = FakeDictationPermissions(DictationPermission.askable);
    final rig = _Rig(permissions: permissions);
    await rig.pump(tester);
    await tester.tap(find.byType(DictationMicButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(permissions.requests, 1);
    expect(rig.fake.listenCalls, hasLength(1));
  });

  testWidgets('blocked: the message offers Open settings', (tester) async {
    final permissions = FakeDictationPermissions(DictationPermission.blocked);
    final rig = _Rig(permissions: permissions);
    await rig.pump(tester);
    await tester.tap(find.byType(DictationMicButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text(
        'Dictation needs the microphone and speech recognition. You can turn them on in Settings.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Open settings'));
    await tester.pump();
    expect(permissions.settingsOpened, 1);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(DictationMessageBubble), findsNothing);
  });

  testWidgets('a message goes away by itself after the hold', (tester) async {
    final rig = _Rig();
    await rig.pump(tester);
    await rig.start(tester);
    rig.fake.emitEnded(); // nothing heard
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text("Didn't catch that. Try again when you're ready."), findsOneWidget);
    await tester.pump(kDictationMessageHold);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(DictationMessageBubble), findsNothing);
  });

  testWidgets('messages use onSurface, never the error colour', (tester) async {
    final rig = _Rig();
    await rig.pump(tester);
    await rig.start(tester);
    rig.fake.emitFailed(DictationErrorKind.network);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final text = find.text(
      'Dictation isn\'t available right now. Your text is as you left it.',
    );
    expect(text, findsOneWidget);
    final scheme = Theme.of(tester.element(text)).colorScheme;
    final style = tester.widget<Text>(text).style!;
    expect(style.color, scheme.onSurface);
    final bubble = tester.widget<Material>(
      find.descendant(
        of: find.byType(DictationMessageBubble),
        matching: find.byType(Material),
      ).first,
    );
    expect(bubble.color, scheme.surfaceContainerHigh);
    for (final t in tester.widgetList<Text>(
      find.descendant(
        of: find.byType(DictationMessageBubble),
        matching: find.byType(Text),
      ),
    )) {
      expect(t.style?.color, isNot(scheme.error));
    }
    expect(rig.c.text, 'Buy eggs', reason: 'the field is unchanged');
    // Any tap puts it away.
    await tester.tapAt(const Offset(5, 5));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(DictationMessageBubble), findsNothing);
  });

  testWidgets('reduce motion: no ring motion, settle instant', (tester) async {
    final rig = _Rig();
    await rig.pump(tester, reduceMotion: true);
    await rig.start(tester);
    expect(_ringRadius(tester), 20);
    rig.fake.emitLevel(1);
    await tester.pump();
    expect(_ringRadius(tester), 20);
    rig.fake.emitWords('and milk', isFinal: true);
    await tester.pump();
    expect(rig.c.text, 'Buy eggs and milk');
    expect(rig.c.settlingRange, isNull, reason: 'settled at once');
  });

  testWidgets('the message wraps at 200% text without overflow', (tester) async {
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final permissions = FakeDictationPermissions(DictationPermission.blocked);
    final rig = _Rig(permissions: permissions);
    await rig.pump(tester, textScale: 2);
    await tester.tap(find.byType(DictationMicButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.byType(DictationMessageBubble), findsOneWidget);
    expect(
      tester.getSize(find.byType(DictationMessageBubble)).width,
      lessThanOrEqualTo(280),
    );
    expect(find.text('Open settings'), findsOneWidget);
  });

  testWidgets('disabled: no tap, nothing starts', (tester) async {
    final fake = FakeDictationService();
    final c = DictationTextEditingController();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: dictationTestOverrides(fake),
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: Center(child: DictationMicButton(target: c, enabled: false)),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(DictationMicButton));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(fake.initializeCalls, 0);
  });

  test('every message has fixed, calm copy', () {
    final l = lookupAppLocalizations(const Locale('en'));
    for (final m in DictationMessage.values) {
      expect(dictationMessageText(l, m), isNotEmpty);
    }
    expect(dictationMessageText(l, DictationMessage.full), "That's as much as fits here.");
  });

  test('motion tokens', () {
    expect(kDictationLevelResponse, const Duration(milliseconds: 90));
    expect(kDictationSettleDuration, const Duration(milliseconds: 240));
    expect(kDictationSettleCurve, Curves.easeOutCubic);
    expect(kDictationProvisionalAlpha, 0.5);
  });
}
