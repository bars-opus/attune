import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/platform/shell/game_route_resume.dart';
import 'package:flutter/material.dart';

/// Leave game, for the screens of a game in play.
///
/// The session router puts it around the screens of a game in play -- and
/// nowhere else -- so they offer Leave game without a constructor of theirs
/// changing: a game's scaffold reads it when its gear is tapped.
class GameLeaveScope extends InheritedWidget {
  const GameLeaveScope({
    super.key,
    required this.onLeave,
    required super.child,
  });

  /// Asks, and ends the game, with the settings sheet still open. Asked
  /// from the router's own context: the screen whose gear was tapped may
  /// have been replaced behind the sheet by then (the partner moved).
  final VoidCallback onLeave;

  /// The nearest one above [context], read without depending on it: it is
  /// only asked for when the gear is tapped.
  static GameLeaveScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<GameLeaveScope>();

  @override
  bool updateShouldNotify(GameLeaveScope oldWidget) => false;
}

/// Closes what is open over [context]'s route, then asks once, in the
/// game's dark theme. True to leave. A second tap on either answer does
/// nothing.
///
/// Ask from the router's own context, never a screen's: the screen the
/// sheet was opened from may have been replaced by the next one.
Future<bool> askToLeaveGame(
  BuildContext context, {
  required GameTheme theme,
  required String title,
  required String message,
  String stayLabel = GameStrings.stay,
  String leaveLabel = GameStrings.leaveGame,
}) async {
  // Gone already (the game moved on under the sheet): nothing to ask over.
  if (!context.mounted) return false;
  // The sheet is still open over the game: closed first, so the question
  // is asked over the game, not under the sheet.
  closeRoutesAbove(context);
  // One answer: a second tap in the same frame would pop the game.
  var answered = false;
  void answer(BuildContext dialogContext, bool leave) {
    if (answered) return;
    answered = true;
    Navigator.pop(dialogContext, leave);
  }

  final leave = await showDialog<bool>(
    context: context,
    // In the game's dark theme: this context is above the backdrop, so the
    // dialog would otherwise be light in a light app.
    builder:
        (dialogContext) => gameDarkTheme(
          dialogContext,
          theme,
          child: AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => answer(dialogContext, false),
                child: Text(stayLabel),
              ),
              TextButton(
                onPressed: () => answer(dialogContext, true),
                child: Text(leaveLabel),
              ),
            ],
          ),
        ),
  );
  return leave ?? false;
}

/// What [GameLeaveGate.run] came to.
enum GameLeaveResult {
  /// Nothing ended: the player said Stay, or nothing was asked.
  stayed,

  /// The player confirmed and the game ended.
  left,

  /// The player confirmed and the end did not go through: say so; Leave
  /// game can be asked again.
  failed,
}

/// Asks once, ends once. Hold one per screen that offers Leave game.
///
/// While a question is open, an end is running, or an end has worked, a
/// run asks nothing and is [GameLeaveResult.stayed]. A question that
/// throws can be asked again; an end that throws is
/// [GameLeaveResult.failed] and can be tried again.
class GameLeaveGate {
  /// The question is open: a second tap on the sheet's row asks nothing
  /// more.
  bool _asking = false;

  /// From the leave being confirmed until it has failed -- and for good
  /// once it has worked: a second confirm cannot end the game twice.
  bool _leaving = false;

  /// Asks from [context] (the router's own, never the screen's under the
  /// sheet), then runs [end] when the player confirms.
  Future<GameLeaveResult> run(
    BuildContext context, {
    required GameTheme theme,
    required String title,
    required String message,
    String stayLabel = GameStrings.stay,
    String leaveLabel = GameStrings.leaveGame,
    required Future<void> Function() end,
  }) async {
    if (_asking || _leaving || !context.mounted) return GameLeaveResult.stayed;
    _asking = true;
    final bool leave;
    try {
      leave = await askToLeaveGame(
        context,
        theme: theme,
        title: title,
        message: message,
        stayLabel: stayLabel,
        leaveLabel: leaveLabel,
      );
    } finally {
      _asking = false;
    }
    // Gone while it was asked: nothing is ended from a screen not there.
    if (!leave || _leaving || !context.mounted) return GameLeaveResult.stayed;

    _leaving = true;
    try {
      await end();
    } catch (_) {
      _leaving = false;
      return GameLeaveResult.failed;
    }
    return GameLeaveResult.left;
  }
}
