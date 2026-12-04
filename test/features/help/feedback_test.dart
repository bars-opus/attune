// Owner 2026-12-01: Settings -> Send feedback: rate, a survey, or write.
import 'dart:async';

import 'package:attune/core/utils/constants.dart';
import 'package:attune/features/help/data/feedback_service.dart';
import 'package:attune/features/help/presentation/feedback_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/flow_harness.dart';
import '../../helpers/tap_in_reach.dart';

class _Server {
  final calls = <Map<String, dynamic>>[];
  Object? failWith;
  Completer<void>? hold;

  Future<Object?> call(String fn, Map<String, dynamic> params) async {
    expect(fn, 'send_app_feedback');
    calls.add(params);
    if (hold != null) await hold!.future;
    if (failWith != null) throw failWith!;
    return null;
  }
}

Future<void> _pump(
  WidgetTester tester,
  _Server server,
  Widget screen, {
  double textScale = 1,
}) => pumpFlowScreen(
  tester,
  () => screen,
  textScale: textScale,
  overrides: [
    feedbackServiceProvider.overrideWithValue(FeedbackService(server.call)),
  ],
);

void main() {
  testWidgets('Rate says it is not in the store while the IDs are placeholders', (
    tester,
  ) async {
    expect(AppConstants.appStoreId, isEmpty, reason: 'a placeholder for now');
    await _pump(tester, _Server(), const FeedbackScreen());
    await tester.tap(find.text('Rate Attune'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining("isn't in the store yet"), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('write: the words, trimmed, with the kind; then thanks', (
    tester,
  ) async {
    final server = _Server();
    await _pump(tester, server, const WriteToUsScreen());
    final send = find.widgetWithText(FilledButton, 'Send');
    expect(tester.widget<FilledButton>(send).onPressed, isNull);
    await tapInReach(tester, find.text('Something went wrong'));
    await tester.enterText(find.byType(TextField), '  It froze  ');
    await tester.pump();
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(server.calls.single['p_kind'], 'problem');
    expect(server.calls.single['p_details'], 'It froze');
    expect(server.calls.single['p_answers'], isNull);
    expect(server.calls.single['p_app_version'], AppConstants.appVersion);
    expect(find.text('Thank you'), findsWidgets);
  });

  testWidgets('a failed send keeps the words; a second tap sends once', (
    tester,
  ) async {
    final server = _Server()..hold = Completer<void>();
    await _pump(tester, server, const WriteToUsScreen());
    await tester.enterText(find.byType(TextField), 'More quiet');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Send'));
    await tester.pump();
    await tester.tap(
      find.widgetWithText(FilledButton, 'Send'),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(server.calls, hasLength(1));
    server
      ..failWith = TimeoutException('offline')
      ..hold!.complete();
    await tester.pumpAndSettle();
    expect(find.textContaining('Check your connection'), findsOneWidget);
    expect(find.text('More quiet'), findsOneWidget);
  });

  testWidgets('too long is said, in the characters the server counts', (
    tester,
  ) async {
    await _pump(tester, _Server(), const WriteToUsScreen());
    await tester.enterText(find.byType(TextField), '👍🏽' * 1001);
    await tester.pump();
    expect(find.textContaining('a little long'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Send'))
          .onPressed,
      isNull,
    );
  });

  test('the server\'s refusals', () async {
    for (final (message, outcome) in [
      ('feedback:limit', FeedbackOutcome.limit),
      ('feedback:invalid', FeedbackOutcome.invalid),
      ('anything', FeedbackOutcome.failed),
    ]) {
      final service = FeedbackService(
        (_, __) async => throw PostgrestException(message: message),
      );
      expect(await service.write(FeedbackKind.suggestion, 'x'), outcome);
    }
  });

  for (final (name, screen) in <(String, Widget)>[
    ('menu', const FeedbackScreen()),
    ('write', const WriteToUsScreen()),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('$name fits and meets the guidelines at text $scale', (
        tester,
      ) async {
        await _pump(tester, _Server(), screen, textScale: scale);
        expect(tester.takeException(), isNull);
        await expectFlowGuidelines(tester);
      });
    }
  }
}
