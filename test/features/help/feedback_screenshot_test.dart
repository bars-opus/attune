// Owner 2026-12-02: Write to us -> Something went wrong takes one optional
// screenshot. It goes up into the person's own folder first, then the
// words name it; a send that fails after it went up never uploads twice.
import 'dart:convert';
import 'dart:typed_data';

import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/features/help/data/feedback_service.dart';
import 'package:attune/features/help/presentation/feedback_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/flow_harness.dart';
import '../../helpers/tap_in_reach.dart';

const _user = '11111111-2222-3333-4444-555555555555';

// A 1x1 picture: the screen only shows it; the server checks the name.
final _jpeg = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

class _Server {
  final calls = <Map<String, dynamic>>[];
  final uploads = <String>[];
  Object? rpcFails;
  Object? uploadFails;

  Future<Object?> rpc(String fn, Map<String, dynamic> params) async {
    calls.add(params);
    if (rpcFails != null) throw rpcFails!;
    return null;
  }

  Future<void> upload(String path, Uint8List bytes) async {
    if (uploadFails != null) throw uploadFails!;
    uploads.add(path);
  }
}

Future<void> _pump(WidgetTester tester, _Server server) => pumpFlowScreen(
  tester,
  () => const WriteToUsScreen(),
  overrides: [
    feedbackServiceProvider.overrideWithValue(
      FeedbackService(server.rpc, upload: server.upload, userId: () => _user),
    ),
    screenshotPickerProvider.overrideWithValue(() async => _jpeg),
  ],
);

Future<void> _problem(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField), 'It froze');
  await tapInReach(
    tester,
    find.widgetWithText(AppChoiceCard, 'Something went wrong'),
  );
  await tester.pumpAndSettle();
}

Future<void> _send(WidgetTester tester) async {
  await tapInReach(tester, find.widgetWithText(FilledButton, 'Send'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('offered on a problem only', (tester) async {
    await _pump(tester, _Server());
    expect(find.text('Add a screenshot'), findsNothing);
    await _problem(tester);
    expect(find.text('Add a screenshot'), findsOneWidget);
    expect(find.textContaining('delete it after 90 days'), findsOneWidget);
  });

  testWidgets('added, then sent: uploaded to the own folder and named', (
    tester,
  ) async {
    final server = _Server();
    await _pump(tester, server);
    await _problem(tester);
    await tapInReach(tester, find.text('Add a screenshot'));
    await tester.pumpAndSettle();
    expect(find.text('Screenshot added'), findsOneWidget);
    await _send(tester);
    expect(
      server.uploads.single,
      matches(RegExp('^$_user/[0-9a-f-]{36}\\.jpg\$')),
    );
    expect(server.calls.single['p_kind'], 'problem');
    expect(server.calls.single['p_screenshot_path'], server.uploads.single);
    expect(find.text('Thank you'), findsOneWidget);
  });

  testWidgets('removed, or a suggestion after all: not sent', (tester) async {
    final server = _Server();
    await _pump(tester, server);
    await _problem(tester);
    await tapInReach(tester, find.text('Add a screenshot'));
    await tester.pumpAndSettle();
    await tapInReach(tester, find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Add a screenshot'), findsOneWidget);
    await tapInReach(tester, find.text('Add a screenshot'));
    await tester.pumpAndSettle();
    await tapInReach(
      tester,
      find.widgetWithText(AppChoiceCard, 'A suggestion'),
    );
    await tester.pumpAndSettle();
    await _send(tester);
    expect(server.uploads, isEmpty);
    expect(server.calls.single.containsKey('p_screenshot_path'), isFalse);
  });

  testWidgets('a send that fails after the upload sends the same one again', (
    tester,
  ) async {
    final server = _Server()..rpcFails = Exception('offline');
    await _pump(tester, server);
    await _problem(tester);
    await tapInReach(tester, find.text('Add a screenshot'));
    await tester.pumpAndSettle();
    await _send(tester);
    expect(find.textContaining('Check your connection'), findsOneWidget);
    server.rpcFails = null;
    await _send(tester);
    expect(server.uploads, hasLength(1));
    expect(server.calls, hasLength(2));
    expect(server.calls.last['p_screenshot_path'], server.uploads.single);
  });

  testWidgets('an upload refused by the daily limit says so', (tester) async {
    final server =
        _Server()
          ..uploadFails = const StorageException('denied', statusCode: '403');
    await _pump(tester, server);
    await _problem(tester);
    await tapInReach(tester, find.text('Add a screenshot'));
    await tester.pumpAndSettle();
    await _send(tester);
    expect(server.calls, isEmpty);
    expect(find.textContaining("You've sent a lot today"), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('with a screenshot: fits and meets the guidelines at $scale', (
      tester,
    ) async {
      await pumpFlowScreen(
        tester,
        () => const WriteToUsScreen(),
        textScale: scale,
        overrides: [
          feedbackServiceProvider.overrideWithValue(
            FeedbackService(_Server().rpc, userId: () => _user),
          ),
          screenshotPickerProvider.overrideWithValue(() async => _jpeg),
        ],
      );
      await _problem(tester);
      await tapInReach(tester, find.text('Add a screenshot'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectFlowGuidelines(tester);
    });
  }
}
