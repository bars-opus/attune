// Owner 2026-12-02: About Attune shows the real version (a tap copies it),
// one line on what Attune is, the useful links and the copyright; no
// technical card.
import 'package:attune/app/app_info/app_info_screen.dart';
import 'package:attune/core/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../helpers/flow_harness.dart';

void main() {
  setUp(
    () => PackageInfo.setMockInitialValues(
      appName: 'Attune',
      packageName: 'com.barsopus.attune',
      version: '2.0.0',
      buildNumber: '130',
      buildSignature: '',
    ),
  );

  testWidgets('the installed version, copied with a tap', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    await pumpFlowScreen(tester, () => const AppInfoScreen());
    await tester.pumpAndSettle();
    expect(find.text('Version 2.0.0 (130)'), findsOneWidget);
    await tester.tap(find.text('Version 2.0.0 (130)'));
    await tester.pumpAndSettle();
    expect(copied, 'Attune 2.0.0 (130)');
    expect(find.text('Version copied'), findsOneWidget);
  });

  testWidgets('the links worth having, and nothing technical', (tester) async {
    await pumpFlowScreen(tester, () => const AppInfoScreen());
    await tester.pumpAndSettle();
    for (final text in [
      'Love, dating and you, in one calm place.',
      'Why Attune',
      'Website',
      'Support email',
      'Open-source licences',
      '© ${DateTime.now().year} Bars Opus, Ltd.',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    for (final gone in [
      'Technical Details',
      'Bundle ID',
      'App Size',
      'Released',
    ]) {
      expect(find.textContaining(gone), findsNothing, reason: gone);
    }
    expect(AppConstants.whyAttuneUrl, 'https://barsopus.com/attune/why');
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('fits and meets the guidelines at text $scale', (tester) async {
      await pumpFlowScreen(
        tester,
        () => const AppInfoScreen(),
        textScale: scale,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectFlowGuidelines(tester);
    });
  }
}
