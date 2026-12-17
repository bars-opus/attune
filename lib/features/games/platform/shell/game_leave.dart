import 'package:attune/i10n/generated/app_localizations.dart';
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
    this.label,
    required super.child,
  });

  /// Asks, and ends the game, with the settings sheet still open. Asked
  /// from the router's own context: the screen whose gear was tapped may
  /// have been replaced behind the sheet by then (the partner moved).
  final VoidCallback onLeave;

  /// What the gear's Leave row says here. Null: the shared Leave game words.
  final String? label;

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
  String? stayLabel,
  String? leaveLabel,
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
                child: Text(stayLabel ?? GameText.stay(AppLocalizations.of(dialogContext)!)),
              ),
              TextButton(
                onPressed: () => answer(dialogContext, true),
                child: Text(leaveLabel ?? GameText.leaveGame(AppLocalizations.of(dialogContext)!)),
              ),
            ],
          ),
        ),
  );
  return leave ?? false;
}

/// Leaves the game after an end that worked: back by the game's OWN route.
///
/// Everything open over [context]'s route (a settings sheet opened again
/// while the end ran, a dialog) is closed, then that route itself is
/// popped. When it is the first route -- nowhere to go back to -- or has
/// gone already, nothing is popped for it and [reread] is called instead,
/// so the game reads itself again and shows that it has ended.
///
/// Decided from the route, with nothing awaited: a sheet popping is never
/// taken for "went back" (as `maybePop()` would), which would skip the
/// re-read and leave the ended game on screen with live buttons.
void leaveGameByItsRoute(
  BuildContext context, {
  required VoidCallback reread,
}) {
  if (!context.mounted) {
    reread();
    return;
  }
  final route = ModalRoute.of(context);
  if (route == null || route.isFirst) {
    closeRoutesAbove(context);
    reread();
    return;
  }
  final navigator = Navigator.of(context);
  navigator.popUntil((above) => above == route);
  navigator.pop();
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
/// run asks nothing and is [GameLeaveResult.stayed]; while an end is
/// running or once it has worked, it also closes what is open over the
/// game (the sheet the second tap came from). A question that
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
  ///
  /// [onAsk] is called once this run is going to ask, just before the
  /// question is shown -- never for a run that asks nothing.
  Future<GameLeaveResult> run(
    BuildContext context, {
    required GameTheme theme,
    required String title,
    required String message,
    String? stayLabel,
    String? leaveLabel,
    VoidCallback? onAsk,
    required Future<void> Function() end,
  }) async {
    if (!context.mounted) return GameLeaveResult.stayed;
    // An end is running, or has worked: nothing is asked, and the sheet the
    // tap came from is closed, never left open over the game.
    if (_leaving) {
      closeRoutesAbove(context);
      return GameLeaveResult.stayed;
    }
    if (_asking) return GameLeaveResult.stayed;
    _asking = true;
    final bool leave;
    try {
      onAsk?.call();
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
