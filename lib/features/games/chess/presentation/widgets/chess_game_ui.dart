import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:math' as math;

import 'package:attune/features/games/chess/chess_game.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:flutter/material.dart';

/// Every chess screen's frame: the shell, in chess's colour. The gear opens
/// the settings for chessGame (openGameSettings), with the Leave row when a
/// GameLeaveScope is above (read when the gear is tapped). As
/// snakes_game_ui.dart's SnakesScaffold.
/// [scrolls]: the body scrolls, centred when it fits ([ChessScrollBody]);
/// false hands the body the whole area as it is.
class ChessScaffold extends StatelessWidget {
  const ChessScaffold({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.onBack,
    this.bottom,
    this.actions = const [],
    this.scrolls = true,
    this.onHowToPlay,
  });

  final Widget child;

  /// The header's bold line. Null: the game's name.
  final String? title;

  /// The header's small line, over [title].
  final String? subtitle;

  /// Null pops the screen.
  final VoidCallback? onBack;

  /// Pinned under the body: the screen's main action.
  final Widget? bottom;

  /// Round buttons under the body (GameScaffold.actions).
  final List<Widget> actions;

  final bool scrolls;

  /// The settings sheet's How to play: null opens the rules. The play
  /// screen replays its tutorial.
  final VoidCallback? onHowToPlay;

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      theme: chessTheme,
      title: title ?? ChessStrings.title(AppLocalizations.of(context)!),
      subtitle: subtitle,
      onBack: onBack,
      actions: actions,
      onSettings:
          () => openGameSettings(
            context,
            definition: chessGame,
            onHowToPlay: onHowToPlay,
          ),
      bottom:
          bottom == null
              ? null
              : Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: bottom,
              ),
      body: scrolls ? ChessScrollBody(child: child) : child,
    );
  }
}

/// [child] centred when it fits, scrolling when it does not.
class ChessScrollBody extends StatelessWidget {
  const ChessScrollBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const padding = EdgeInsets.fromLTRB(20, 16, 20, 20);
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, constraints.maxHeight - padding.vertical),
            ),
            child: Center(child: child),
          ),
        );
      },
    );
  }
}

/// A screen with nothing to play: why, and where to go from here. [busy]
/// while its action is running.
class ChessStatusScreen extends StatelessWidget {
  const ChessStatusScreen({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.busy = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    return ChessScaffold(
      bottom:
          label == null || onAction == null
              ? null
              : SizedBox(
                width: double.infinity,
                child: GamePrimaryButton(
                  label: label,
                  onTap: onAction,
                  busy: busy,
                ),
              ),
      child: GameMessage(icon: icon, title: title, message: message),
    );
  }
}

/// While a game is being read: the breathing mark, not a spinner.
class ChessLoadingScreen extends StatelessWidget {
  const ChessLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ChessScaffold(child: GameWaitingMark());
  }
}
