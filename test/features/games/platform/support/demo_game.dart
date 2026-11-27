import 'package:attune/features/games/platform/feel/game_letter_tiles.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';

/// A demo row's tap: it leads nowhere, but it is answered. Every row in a
/// real game leads somewhere, and a row with no tap is drawn inert.
void _demoTap(BuildContext context) {}

/// The rows a demo landing page lists under its button.
const demoEntries = [
  GameEntry(title: 'Learn the basics', onTap: _demoTap),
  GameEntry(title: 'Themes', subtitle: 'Pick a mood', onTap: _demoTap),
  GameEntry(title: 'Past games', onTap: _demoTap),
];

/// A made-up game, for exercising the shell without a real one.
GameDefinition demoGame({
  bool withSettings = false,
  GameAvailability availability = GameAvailability.launch,
  String gameType = 'demo',
  Color color = GameColors.wordHunt,
  IconData icon = Icons.extension_rounded,
  GameController? controller,
  bool numberedRows = true,
}) {
  return GameDefinition(
    gameType: gameType,
    title: 'Tile Tutorial',
    collectionLabel: 'Starter pack',
    tagline: 'Learn how the shell fits together.',
    theme: GameTheme(primary: color),
    icon: icon,
    heroBuilder:
        (context, theme) =>
            const GameLetterTiles(word: 'PLAY', tileSize: 52, animate: false),
    howToPlay: const [
      'Tap a tile to pick it.',
      'Your partner answers the same question.',
      'See both answers together.',
    ],
    settingsBuilder:
        withSettings ? (context) => const Text('Demo game settings') : null,
    controller: controller,
    availability: availability,
    numberedRows: numberedRows,
  );
}
