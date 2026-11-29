import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_how_to_play_sheet.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/snakes_and_ladders/snakes_game.dart';
import 'package:flutter/material.dart';

/// Every Snakes and Ladders screen's frame: the shell, in blue. The gear opens
/// the settings for snakesGame, with Leave game when a GameLeaveScope is
/// above (read when the gear is tapped). How to play opens the rules sheet.
/// [scrolls]: the body scrolls, centred when it fits; false for the board.
class SnakesScaffold extends StatelessWidget {
  const SnakesScaffold({
    super.key,
    required this.child,
    this.title = 'Snakes and Ladders',
    this.subtitle,
    this.onBack,
    this.bottom,
    this.scrolls = true,
  });

  /// The body. With [scrolls] false it is given the whole body area as it
  /// is, with no padding of its own: the play screen lays out its board
  /// itself.
  final Widget child;

  /// The header's bold line.
  final String title;

  /// The header's small line, over [title].
  final String? subtitle;

  /// Null pops the screen.
  final VoidCallback? onBack;

  /// Pinned under the body: the screen's main action.
  final Widget? bottom;

  final bool scrolls;

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      theme: snakesTheme,
      title: title,
      subtitle: subtitle,
      onBack: onBack,
      onSettings: () {
        // Read when the gear is tapped: the router puts it above the
        // screens of a game in play, and nowhere else.
        final leave = GameLeaveScope.maybeOf(context);
        // Kept from the tap: the sheet can outlive this screen (the partner
        // moved, a write landed, under it). Then How to play opens the
        // rules from the navigator, never from a gone context.
        final navigator = Navigator.of(context);
        showGameSettingsSheet(
          context,
          definition: snakesGame,
          onHowToPlay: () {
            // Decision 31: the rules sheet on every screen; the tutorial is
            // not replayed.
            if (!context.mounted) {
              // The navigator is checked before its context is read: gone,
              // nothing is shown.
              if (navigator.mounted) {
                showGameHowToPlay(navigator.context, definition: snakesGame);
              }
              return;
            }
            showGameHowToPlay(context, definition: snakesGame);
          },
          onLeaveGame: leave?.onLeave,
        );
      },
      bottom:
          bottom == null
              ? null
              : Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: bottom,
              ),
      body: scrolls ? SnakesScrollBody(child: child) : child,
    );
  }
}

/// What [SnakesScaffold]'s body is when it scrolls: [child] centred when it
/// fits, scrolling when it does not. For a screen that wraps the whole body
/// area in something of its own and so passes `scrolls: false`.
class SnakesScrollBody extends StatelessWidget {
  const SnakesScrollBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const padding = EdgeInsets.fromLTRB(20, 16, 20, 20);
        // At least as tall as the space: a body that fits is centred in
        // it, and one that does not scrolls.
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
class SnakesStatusScreen extends StatelessWidget {
  const SnakesStatusScreen({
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
    return SnakesScaffold(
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

/// While a game is being read: the breathing mark, which holds still under
/// reduced motion, not a spinner.
class SnakesLoadingScreen extends StatelessWidget {
  const SnakesLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SnakesScaffold(child: GameWaitingMark());
  }
}
