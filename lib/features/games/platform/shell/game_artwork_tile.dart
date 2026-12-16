import 'package:attune/features/games/platform/games_catalogue.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A game's picture in a small square, still: the same scene its hub card
/// shows, so a game looks the same in the chat as in the Games hub (owner
/// 2026-12-11). For a game this build doesn't know, [GameArtwork]'s grey
/// tile with the game's glyph.
///
/// Decorative: the row or card around it names the game.
class GameArtworkTile extends ConsumerWidget {
  const GameArtworkTile({
    super.key,
    required this.gameType,
    required this.size,
    required this.radius,
  });

  /// A `game_sessions.game_type`.
  final String gameType;

  final double size;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox.square(
      dimension: size,
      child: GameArtwork(
        definition: ref.watch(gameRegistryProvider).byType(gameType),
        gameType: gameType,
        animate: false,
        flat: true,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
