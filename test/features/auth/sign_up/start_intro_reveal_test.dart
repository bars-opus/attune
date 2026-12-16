// Owner 2026-11-27: no dots scene before the intro. Once its image is
// ready the screen comes in: the couple rises and shrinks into place, then
// Get started rises in from below the screen (a move, no fade).
import 'package:attune/features/auth/sign_up/presentation/screens/start_intro_screen.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Get started rises in from below after the image, unfaded', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const StartIntroScreen(),
        ),
      ),
    );
    final screenHeight = tester.view.physicalSize.height /
        tester.view.devicePixelRatio;
    // The image decodes off the fake clock; nothing moves before it.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // Still waiting its turn: below the bottom of the screen.
    expect(
      tester.getTopLeft(find.text('Get started')).dy,
      greaterThan(screenHeight),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    final rest = tester.getTopLeft(find.text('Get started')).dy;
    expect(rest, lessThan(screenHeight));
    // No fade on it: no FadeTransition between it and the screen.
    expect(
      find.ancestor(
        of: find.text('Get started'),
        matching: find.descendant(
          of: find.byType(StartIntroScreen),
          matching: find.byType(FadeTransition),
        ),
      ),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an image that never loads still lets the screen in', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const StartIntroScreen(),
        ),
      ),
    );
    final screenHeight = tester.view.physicalSize.height /
        tester.view.devicePixelRatio;
    // No runAsync: the image never decodes on the fake clock.
    for (var i = 0; i < 16; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(
      tester.getTopLeft(find.text('Get started')).dy,
      lessThan(screenHeight),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
