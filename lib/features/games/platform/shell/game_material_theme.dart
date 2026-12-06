import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';

/// A dark Material theme for everything inside a game, whatever the app's
/// own theme is: text fields, dialogs, list rows, switches. Keeps the
/// ambient text theme's fonts.
ThemeData gameMaterialTheme(BuildContext context, GameTheme theme) {
  return ThemeData(
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: theme.primary,
      brightness: Brightness.dark,
    ).copyWith(surface: GameTheme.raised),
    scaffoldBackgroundColor: GameTheme.ground,
    textTheme: Theme.of(context).textTheme.apply(
      bodyColor: GameTheme.onGround,
      displayColor: GameTheme.onGround,
    ),
  );
}

/// The game's dark theme over [child]: for a dialog, sheet or menu opened from above the backdrop.
///
/// That context sits above the screen's GameBackdrop, so what it opens
/// would otherwise take the app's theme: light, in a light app, over a dark
/// game. A widget inside the screen's body is already under the backdrop's
/// theme and does not need this.
Widget gameDarkTheme(
  BuildContext context,
  GameTheme theme, {
  required Widget child,
}) {
  return Theme(data: gameMaterialTheme(context, theme), child: child);
}
