import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:typed_data';

import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_message.dart';
import 'package:attune/features/games/platform/shell/game_scaffold.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/pool/domain/pool_state.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/pool_game.dart';
import 'package:flutter/material.dart';

import 'pool_ball_painter.dart';
import 'pool_table_painter.dart';

/// Every pool screen's frame: the shell, in pool's colour. As Chess's
/// ChessScaffold. The gear opens the settings for poolGame
/// (openGameSettings), with the Leave row when a GameLeaveScope is above;
/// [onSettings] replaces it (the play screen's, with How to play).
/// [scrolls]: the body scrolls, centred when it fits; false hands the body
/// the whole area as it is (the table).
class PoolScaffold extends StatelessWidget {
  const PoolScaffold({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.onBack,
    this.onSettings,
    this.bottom,
    this.scrolls = true,
  });

  final Widget child;

  /// The header's bold line. Null: the game's name.
  final String? title;
  final String? subtitle;

  /// Null pops the screen.
  final VoidCallback? onBack;
  final VoidCallback? onSettings;

  /// Pinned under the body: the screen's main action.
  final Widget? bottom;
  final bool scrolls;

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      theme: PoolLook.theme,
      title: title ?? PoolStrings.title(AppLocalizations.of(context)!),
      subtitle: subtitle,
      onBack: onBack,
      onSettings:
          onSettings ?? () => openGameSettings(context, definition: poolGame),
      bottom:
          bottom == null
              ? null
              : Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: bottom,
              ),
      body:
          scrolls
              ? SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Center(child: child),
              )
              : child,
    );
  }
}

/// A screen with nothing to play: why, and where to go from here.
class PoolStatusScreen extends StatelessWidget {
  const PoolStatusScreen({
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
    return PoolScaffold(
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
class PoolLoadingScreen extends StatelessWidget {
  const PoolLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PoolScaffold(child: GameWaitingMark());
  }
}

/// One small numbered ball, as it lies on the table. Decoration only: the
/// row around it says the group in words.
class PoolBallChip extends StatelessWidget {
  const PoolBallChip(this.id, {super.key, this.size = 18});

  final int id;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _ChipPainter(id)),
      ),
    );
  }
}

class _ChipPainter extends CustomPainter {
  _ChipPainter(this.id);

  final int id;
  static final Float64List _still = Float64List.fromList(const [
    1,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    1,
  ]);

  @override
  void paint(Canvas canvas, Size size) {
    paintPoolBall(
      canvas,
      size.center(Offset.zero),
      size.shortestSide / 2,
      id,
      turn: _still,
    );
  }

  @override
  bool shouldRepaint(_ChipPainter old) => old.id != id;
}

/// The status row (Spec §8.1): whose shot it is, and on its right my group
/// and the balls I still need, then my partner's.
class PoolStatusRow extends StatelessWidget {
  const PoolStatusRow({
    super.key,
    required this.sentence,
    required this.sides,
    this.sentenceKey,
  });

  final String sentence;
  final PoolSides sides;
  final Key? sentenceKey;

  static const TextStyle _sentenceStyle = TextStyle(
    color: GameTheme.onGround,
    fontSize: 16,
    fontWeight: FontWeight.w800,
  );
  static const TextStyle _groupStyle = TextStyle(
    color: GameTheme.onGround,
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final mine = sides.mine;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(sentence, key: sentenceKey, style: _sentenceStyle),
          ),
        ),
        if (mine != null) ...[
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              _side(PoolStrings.groupTitle(l, mine), sides.myLeft),
              if (sides.theirs != null) ...[
                const SizedBox(height: 4),
                Opacity(
                  opacity: 0.7,
                  child: _side(
                    PoolStrings.groupTitle(l, sides.theirs!),
                    sides.theirLeft,
                    small: true,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _side(String title, List<int> left, {bool small = false}) {
    final size = small ? 12.0 : 16.0;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 170),
      child: Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 3,
        runSpacing: 2,
        children: [
          Text(title, style: _groupStyle),
          const SizedBox(width: 2),
          for (final id in left.isEmpty ? const [poolEight] : left)
            PoolBallChip(id, size: size),
        ],
      ),
    );
  }
}
