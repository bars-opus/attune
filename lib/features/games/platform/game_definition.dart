import 'dart:async';

import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether a game can be started.
enum GameAvailability {
  /// Playable.
  launch,

  /// Listed, not startable. A session already in progress stays reachable.
  comingSoon,
}

/// One row in the list under a game's Play button: a tone, a chapter, the
/// player's own questions, past games.
@immutable
class GameEntry {
  const GameEntry({
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  final String title;
  final String? subtitle;

  /// May return a future, such as one that starts a game: the landing page
  /// takes no other tap until it completes, so two quick taps start one
  /// game, not two. It completes when the game is open or the attempt has
  /// failed; it must not await the pushed screen being closed -- the
  /// landing page learns the player is back through
  /// [GameController.onResume].
  final FutureOr<void> Function(BuildContext context)? onTap;

  /// Subscriptions phase 3: a mark at the row's end (the Plus mark).
  final Widget? trailing;
}

typedef GameHeroBuilder =
    Widget Function(BuildContext context, GameTheme theme);
typedef GameSettingsBuilder = Widget Function(BuildContext context);

/// Paints a game's scene: the artwork on its hub card and across the top of
/// its landing page.
///
/// It fills whatever box it is given (no fixed size) and is decorative only:
/// the caller wraps it in ExcludeSemantics. [animate] is false under Reduce
/// Motion and in small thumbnails, where the scene must hold still.
typedef GameArtworkBuilder =
    Widget Function(
      BuildContext context,
      GameTheme theme, {
      required bool animate,
    });

/// What the shell needs from a game to show its landing page and get a
/// player into it.
abstract class GameController {
  const GameController();

  /// Where the couple's game stands. Called from build.
  GameLandingState watchLanding(WidgetRef ref);

  /// Play, Join, Your turn or Play again, according to [state].
  ///
  /// Completes when the game is open or the attempt has failed; must not
  /// await the pushed screen being closed -- the landing page learns the
  /// player is back through [onResume]. The page takes no other tap until
  /// it completes.
  Future<void> onPrimary(
    BuildContext context,
    WidgetRef ref,
    GameLandingState state,
  );

  /// Only called when [state.canRemind].
  Future<void> onRemind(
    BuildContext context,
    WidgetRef ref,
    GameLandingState state,
  ) async {}

  /// Called when the landing page is in front again after something covered
  /// it (a game, a sheet); re-read whatever the landing state depends on.
  void onResume(WidgetRef ref) {}

  /// The rows under the button.
  List<GameEntry> entries(
    BuildContext context,
    WidgetRef ref,
    GameLandingState state,
  ) => const [];

  /// Opens one session directly: from a chat card or the hub.
  ///
  /// Completes when the game is open or the attempt has failed; must not
  /// await the pushed screen being closed -- the landing page learns the
  /// player is back through [onResume].
  Future<void> openSession(
    BuildContext context,
    WidgetRef ref, {
    required String sessionId,
  });
}

/// Everything the shell needs to know about one game.
///
/// The list of games used to be repeated in five places -- display names,
/// colours, icons, routes and the catalogue -- and a game added to one and
/// missed in another rendered as a raw database value or routed nowhere.
/// This is the one place.
@immutable
class GameDefinition {
  const GameDefinition({
    required this.gameType,
    required this.title,
    required this.collectionLabel,
    required this.tagline,
    required this.theme,
    required this.icon,
    required this.heroBuilder,
    this.artworkBuilder,
    this.howToPlay = const [],
    this.howToPlayOf,
    this.settingsBuilder,
    this.controller,
    this.availability = GameAvailability.launch,
    this.numberedRows = true,
  });

  /// The `game_sessions.game_type` value.
  final String gameType;

  final String title;

  /// The small label over the title, such as "CONVERSATION GAME".
  final String collectionLabel;

  final String tagline;
  final GameTheme theme;

  /// The game's small mark, where a list names it without its tile art.
  final IconData icon;

  /// Draws the tile art at the top of the landing page.
  final GameHeroBuilder heroBuilder;

  /// The game's drawn scene, for its hub card and the top of its landing
  /// page. Null shows a placeholder: [heroBuilder]'s sample, or [icon].
  final GameArtworkBuilder? artworkBuilder;

  /// The rules, a sentence each, for the "?" button.
  final List<String> howToPlay;

  /// The rules in the reader's language. Null: [howToPlay] as it is.
  final List<String> Function(AppLocalizations l)? howToPlayOf;

  /// The game's own settings tab. Null hides the tab.
  final GameSettingsBuilder? settingsBuilder;

  /// Reads the couple's state and gets a player into the game. Null for a
  /// coming-soon game with no screens: there is nothing to open.
  final GameController? controller;

  final GameAvailability availability;

  /// Whether the landing page numbers the rows under its button ("1. …").
  /// False for a game whose row titles carry their own numbers
  /// ("Chapter 2: Deeper"), which a second number would only muddle.
  final bool numberedRows;
}

/// A definition's words in the reader's language. The fields on the
/// definition itself are the English a no-context caller falls back on.
extension GameDefinitionWords on GameDefinition {
  String titleIn(AppLocalizations l) =>
      GameText.knownGameName(l, gameType) ?? title;
  String taglineIn(AppLocalizations l) =>
      GameText.gameTagline(l, gameType, tagline);
  String collectionIn(AppLocalizations l) =>
      GameText.collectionName(l, collectionLabel);
  List<String> howToPlayIn(AppLocalizations l) =>
      howToPlayOf?.call(l) ?? howToPlay;
}
