// Owner 2026-12-02: a permission prompt Attune asks for stays over the
// screen that asked, not over a blank cover; leaving the app still covers.
import 'dart:async';

import 'package:attune/core/services/app_privacy_cover.dart';
import 'package:attune/core/services/system_prompt.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _cover = Key('app_privacy_cover_overlay');

void main() {
  testWidgets('a prompt Attune asked for: no cover on inactive', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AppPrivacyCover(child: Text('asking'))),
    );
    final answer = Completer<bool>();
    final asked = SystemPrompt.during(() => answer.future);
    expect(SystemPrompt.showing, isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.byKey(_cover), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    answer.complete(true);
    expect(await asked, isTrue);
    expect(SystemPrompt.showing, isFalse);
    // Any other inactive (a call, Control Centre): covered, as before.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.byKey(_cover), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
  });

  test('a prompt that fails still closes', () async {
    await expectLater(
      SystemPrompt.during<void>(() async => throw StateError('no')),
      throwsStateError,
    );
    expect(SystemPrompt.showing, isFalse);
  });
}
