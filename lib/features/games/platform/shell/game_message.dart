import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';

/// An icon on a dark disc, a heading and a line under it, centred on one
/// another. White throughout: the upper body is on the game's colour,
/// where the muted ink would not read. [below] goes under the words: a
/// waiting mark, say.
///
/// It takes only the height it needs; the caller centres it in the body
/// (Truth or Dare's scaffold does).
class GameMessage extends StatelessWidget {
  const GameMessage({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.below,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: const BoxDecoration(
            color: GameTheme.raised,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 34, color: GameTheme.onGround),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall?.copyWith(
            color: GameTheme.onGround,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 10),
          Text(
            message!,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              color: GameTheme.onGround,
              height: 1.4,
            ),
          ),
        ],
        if (below != null) ...[const SizedBox(height: 28), below!],
      ],
    );
  }
}
