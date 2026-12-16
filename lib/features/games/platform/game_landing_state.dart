import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Where the two players stand in a game.
enum GameLandingStatus {
  /// The game's state has not arrived yet.
  loading,

  /// No game in progress.
  fresh,

  /// The partner started one and is waiting for this player.
  invited,

  /// A game is in progress and this player can act.
  yourTurn,

  /// A game is in progress and the partner has to act.
  waiting,

  /// The last game is over.
  finished,

  /// The game is listed but cannot be started yet.
  comingSoon,
}

@immutable
class GameLandingState {
  const GameLandingState({
    required this.status,
    this.sessionId,
    this.partnerName,
    this.caption,
    this.captionOf,
    this.canRemind = false,
    this.moveKnown = true,
  });

  final GameLandingStatus status;

  /// The session this state describes, when there is one.
  final String? sessionId;

  /// Named on the button while waiting. Null falls back to "your partner".
  final String? partnerName;

  /// Where the game stands, such as "Round 3 of 10". Shown under the button.
  final String? caption;

  /// [caption] in the reader's language: said when the page is drawn, for a
  /// caption built where there is no BuildContext. Wins over [caption].
  final String Function(AppLocalizations l)? captionOf;

  /// The caption to show, in the reader's language.
  String? captionFor(AppLocalizations l) => captionOf?.call(l) ?? caption;

  /// Whether a reminder can be sent right now. Only read while waiting.
  final bool canRemind;

  /// False when a game is in play and the server has not named who is waited on.
  /// The status is then yourTurn, so nobody is shut out, but nothing may SAY
  /// "Your turn": the hub row shows no line and the button says "Open game".
  final bool moveKnown;
}

/// What the landing page's one button says and whether it can be pressed.
@immutable
class GameLandingAction {
  const GameLandingAction({
    required this.label,
    required this.enabled,
    this.icon,
  });

  final String label;
  final bool enabled;
  final IconData? icon;
}

/// The button for a state.
///
/// Pure, so each state is checked without building a screen. The button is
/// what makes this page about two people rather than one: the same game
/// says Play, Your turn or Waiting for Ama depending on who has to move.
GameLandingAction landingAction(GameLandingState state, AppLocalizations l) {
  switch (state.status) {
    case GameLandingStatus.loading:
      // Says what it will most likely say, so the page does not jump when
      // the state arrives, but cannot start a second game meanwhile.
      return GameLandingAction(
        label: GameText.play(l),
        enabled: false,
        icon: Icons.sports_esports_rounded,
      );
    case GameLandingStatus.fresh:
      return GameLandingAction(
        label: GameText.play(l),
        enabled: true,
        icon: Icons.sports_esports_rounded,
      );
    case GameLandingStatus.invited:
      return GameLandingAction(
        label: GameText.join(l),
        enabled: true,
        icon: Icons.sports_esports_rounded,
      );
    case GameLandingStatus.yourTurn:
      return GameLandingAction(
        label: state.moveKnown ? GameText.yourTurn(l) : GameText.openGame(l),
        enabled: true,
        icon: Icons.sports_esports_rounded,
      );
    case GameLandingStatus.waiting:
      final name = state.partnerName?.trim();
      return GameLandingAction(
        label:
            name == null || name.isEmpty
                ? GameText.waitingForPartner(l)
                : GameText.waitingFor(l, name),
        // Waiting is information, not an action: there is nothing this
        // player can do in the game until the partner moves.
        enabled: false,
      );
    case GameLandingStatus.finished:
      return GameLandingAction(
        label: GameText.playAgain(l),
        enabled: true,
        icon: Icons.replay_rounded,
      );
    case GameLandingStatus.comingSoon:
      return GameLandingAction(
        label: GameText.comingSoon(l),
        enabled: false,
      );
  }
}
