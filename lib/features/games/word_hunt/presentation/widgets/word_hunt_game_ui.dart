import 'dart:math' as math;

import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_how_to_play_sheet.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:flutter/material.dart';

/// Every Word Hunt screen's frame: the shell, in green. The gear opens the
/// settings for wordHuntGame, with Leave game when a GameLeaveScope is above
/// (read when the gear is tapped, as ThirtySixScaffold does). [scrolls]: the
/// body scrolls, centred when it fits; false for the hunt, whose board must
/// not scroll under a drag.
class WordHuntScaffold extends StatelessWidget {
  const WordHuntScaffold({
    super.key,
    required this.child,
    this.title = 'Word Hunt',
    this.subtitle,
    this.onBack,
    this.onHowToPlay,
    this.bottom,
    this.scrolls = true,
  });

  /// The body. With [scrolls] false it is given the whole body area as it
  /// is, with no padding of its own: the hunt lays out its board itself.
  final Widget child;

  /// The header's bold line.
  final String title;

  /// The header's small line, over [title].
  final String? subtitle;

  /// Null pops the screen.
  final VoidCallback? onBack;

  /// Null opens the game's rules.
  final VoidCallback? onHowToPlay;

  /// Pinned under the body: the screen's main action.
  final Widget? bottom;

  final bool scrolls;

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      theme: wordHuntTheme,
      title: title,
      subtitle: subtitle,
      onBack: onBack,
      onSettings: () {
        // Read when the gear is tapped: the router puts it above the
        // screens of a hunt in play, and nowhere else.
        final leave = GameLeaveScope.maybeOf(context);
        // Kept from the tap: the sheet can outlive this screen (the partner
        // moved, a write landed, under it). Then How to play opens the
        // rules from the navigator -- during a hunt, the rules sheet only
        // (decision 31) -- never this screen's handler on a gone context.
        final navigator = Navigator.of(context);
        showGameSettingsSheet(
          context,
          definition: wordHuntGame,
          onHowToPlay: () {
            if (!context.mounted) {
              if (navigator.mounted) {
                showGameHowToPlay(navigator.context, definition: wordHuntGame);
              }
              return;
            }
            final own = onHowToPlay;
            if (own != null) {
              own();
            } else {
              showGameHowToPlay(context, definition: wordHuntGame);
            }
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
      body: scrolls ? WordHuntScrollBody(child: child) : child,
    );
  }
}

/// What [WordHuntScaffold]'s body is when it scrolls: [child] centred when
/// it fits, scrolling when it does not. For a screen that wraps the whole
/// body area in something of its own (the Start step's tutorial, whose
/// bubble needs the area, not the column) and so passes `scrolls: false`.
class WordHuntScrollBody extends StatelessWidget {
  const WordHuntScrollBody({super.key, required this.child});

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
class WordHuntStatusScreen extends StatelessWidget {
  const WordHuntStatusScreen({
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
    return WordHuntScaffold(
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

/// While a hunt is being read: the breathing mark, which holds still under
/// reduced motion, not a spinner.
class WordHuntLoadingScreen extends StatelessWidget {
  const WordHuntLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WordHuntScaffold(child: GameWaitingMark());
  }
}
