import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'game_test_support.dart';

/// One of a game's screens, as a test pumps it: the screen, what it reads
/// (answered), and what the test does on it before judging it.
typedef GameShellScreen =
    ({
      Widget Function() build,
      List<Override> Function() overrides,
      Future<void> Function(WidgetTester tester)? then,
    });

/// Pumps [screen] on [size], settled. [theme] is the app's theme, as
/// [gameHost] takes it; [textScale] the phone's text size.
Future<void> pumpGameScreen(
  WidgetTester tester,
  GameShellScreen screen, {
  Size size = phone,
  bool reduceMotion = true,
  double textScale = 1,
  ThemeData? theme,
}) async {
  useSurface(tester, size);
  await tester.pumpWidget(
    gameHost(
      screen.build(),
      prefs: await testPrefs(),
      reduceMotion: reduceMotion,
      textScale: textScale,
      overrides: screen.overrides(),
      theme: theme,
    ),
  );
  await tester.pumpAndSettle();
  await screen.then?.call(tester);
}

/// A tutorial store that has seen every game's tutorial.
///
/// So a screen pumped with fresh preferences opens without the coach over
/// it.
Override tutorialsSeen() => gameCoachStoreProvider.overrideWith(
  (ref) => _TutorialsSeen(ref.watch(sharedPreferencesProvider)),
);

class _TutorialsSeen extends GameCoachStore {
  _TutorialsSeen(super.prefs);

  @override
  bool seen(String gameType) => true;
}
