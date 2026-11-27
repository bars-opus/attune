import 'package:attune/features/games/platform/feel/game_letter_tiles.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    show gameTypeDisplayName;
import 'package:attune/features/games/presentation/widgets/game_icon.dart';

/// 36 Questions' colour, on every screen of it.
const GameTheme thirtySixTheme = GameTheme(
  primary: GameColors.thirtySixQuestions,
);

/// 36 Questions, as its screens know it: the title, label, tagline, icon
/// and hero the catalogue gives it today, so no hub picture changes.
///
/// Task 10 adds its controller and puts it in the catalogue.
final GameDefinition thirtySixGame = GameDefinition(
  gameType: '36_questions',
  title: gameTypeDisplayName('36_questions'),
  collectionLabel: 'Go deeper',
  tagline: 'A slow, guided way to feel closer',
  theme: thirtySixTheme,
  icon: gameGlyphFor('36_questions'),
  heroBuilder:
      (context, theme) => const GameLetterTiles(word: '36', tileSize: 52),
  howToPlay: const [
    'Three chapters of twelve questions. Each chapter goes a little deeper.',
    'You each answer the same question, in your own words.',
    'Answers are shown once you have each answered, never before.',
    'A chapter has two skips between you.',
    'There is no clock. A chapter can wait for days.',
  ],
);
