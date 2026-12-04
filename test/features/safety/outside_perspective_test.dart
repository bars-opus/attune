// Spec 8 (research 06 B10; plan review I17): "a trained outside
// perspective" — a resource, reachable from Pulse, Settings and the
// Understand footer; never "recommended for your relationship".
import 'dart:io';

import 'package:attune/features/safety/presentation/outside_perspective_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/features/safety/presentation/providers/support_resources_providers.dart'
    show supportLauncherProvider;

import '../../helpers/flow_harness.dart';
import '../../helpers/tap_in_reach.dart';

void main() {
  testWidgets('what it is, what to look for, where to find someone, and your partner struggling', (t) async {
    await pumpFlowScreen(
      t,
      () => const OutsidePerspectiveScreen(),
      size: const Size(390, 4000),
    );
    // Reworded as the app's cards (owner 2026-12-02).
    for (final title in ['What couples counselling is', 'What makes a good fit', 'Where to find someone',
      'Going on your own', 'When your partner is struggling']) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    expect(find.textContaining('recommended for your relationship'), findsNothing);
  });

  // Owner 2026-12-02: a directory opens only after the same confirmation
  // Find support asks, with what it may leave behind.
  testWidgets('a directory link asks first, then opens', (t) async {
    final opened = <String>[];
    await pumpFlowScreen(
      t,
      () => const OutsidePerspectiveScreen(),
      size: const Size(390, 2400),
      overrides: [
        supportLauncherProvider.overrideWithValue(
          (context, url) async => opened.add(url),
        ),
      ],
    );
    await tapInReach(t, find.text('AAMFT therapist locator (US)'));
    await t.pumpAndSettle();
    expect(opened, isEmpty);
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(opened, ['https://www.aamft.org/Directories/Find_a_Therapist.aspx']);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('fits and meets the guidelines at text $scale', (t) async {
      await pumpFlowScreen(
        t,
        () => const OutsidePerspectiveScreen(),
        textScale: scale,
        size: const Size(390, 4000),
      );
      expect(t.takeException(), isNull);
      await expectFlowGuidelines(t);
    });
  }

  test('reachable from Pulse and Settings, and routed', () {
    expect(File('lib/features/pulse/presentation/screens/pulse_screen.dart').readAsStringSync(),
        contains('OutsidePerspectiveScreen.routeName'));
    expect(File('lib/features/settings/data/settings_data.dart').readAsStringSync(),
        contains("'/support/outside-perspective'"));
    expect(File('lib/app/routing/app_router.dart').readAsStringSync(), contains('OutsidePerspectiveScreen()'));
  });
}
