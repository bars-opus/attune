import 'dart:async';

import 'package:attune/features/games/paint_ball/models/paint_ball_models.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum ChatGameDestination {
  thisOrThat,
  truthOrDare,
  thirtySixQuestions,
  paintBall,
  snakesAndLadders,
  wordHunt,
  neverHaveIEver,
  // Throwaway builds, reachable so they can actually be played and
  // judged. Neither is a game Attune offers.
  dotsAndBoxesPrototype,
  constellationPrototype,
  mirror,
  slidingScale,
  scenario,
  loveMap,
  chess,
  pool,
}

/// The game_type behind a catalogue destination.
///
/// The catalogue is keyed by destination and the art by game_type, so one
/// of the two has to map to the other. Derived from
/// chatGameDestinationForType rather than duplicated, so a game added to
/// one is never missing from the other.
String? chatGameTypeForDestination(ChatGameDestination destination) {
  for (final gameType in const [
    'this_or_that',
    'truth_or_dare',
    '36_questions',
    'mirror',
    'sliding_scale',
    'scenario',
    'love_map',
    'paint_ball',
    'snakes_and_ladders',
    'word_hunt',
    'chess',
    'pool',
  ]) {
    if (chatGameDestinationForType(gameType) == destination) return gameType;
  }
  return null;
}

/// The destination that resumes an in-progress session of [gameType].
///
/// game_sessions rows carry a game_type; a chat card, an In play row
/// and a notification have to turn that back into somewhere to navigate.
/// Every destination here resumes rather than restarts: the session games' createSession returns
/// the existing session and the flow opens at the first unanswered round,
/// 36 Questions has its own resume-or-start entry, and Paint Ball's lobby
/// picks up the open match.
///
/// Returns null for a type with nowhere to go, so an unknown or retired
/// game_type renders as a non-tappable row instead of crashing on a route
/// name that does not exist.
ChatGameDestination? chatGameDestinationForType(String gameType) {
  const byType = {
    'this_or_that': ChatGameDestination.thisOrThat,
    'truth_or_dare': ChatGameDestination.truthOrDare,
    '36_questions': ChatGameDestination.thirtySixQuestions,
    'mirror': ChatGameDestination.mirror,
    'sliding_scale': ChatGameDestination.slidingScale,
    'scenario': ChatGameDestination.scenario,
    'love_map': ChatGameDestination.loveMap,
    'paint_ball': ChatGameDestination.paintBall,
    'snakes_and_ladders': ChatGameDestination.snakesAndLadders,
    'word_hunt': ChatGameDestination.wordHunt,
    'chess': ChatGameDestination.chess,
    'pool': ChatGameDestination.pool,
  };

  return byType[gameType];
}

/// The icon each destination has: the one the old picker sheet's catalogue
/// gave it.
const Map<ChatGameDestination, IconData> _iconByDestination = {
  ChatGameDestination.thirtySixQuestions: Icons.favorite_border_rounded,
  ChatGameDestination.thisOrThat: Icons.compare_arrows_rounded,
  ChatGameDestination.mirror: Icons.psychology_outlined,
  ChatGameDestination.slidingScale: Icons.tune_rounded,
  ChatGameDestination.scenario: Icons.alt_route_rounded,
  ChatGameDestination.loveMap: Icons.explore_outlined,
  ChatGameDestination.truthOrDare: Icons.casino_outlined,
  ChatGameDestination.neverHaveIEver: Icons.waving_hand_outlined,
  ChatGameDestination.paintBall: Icons.sports_esports_outlined,
  ChatGameDestination.snakesAndLadders: Icons.casino_outlined,
  ChatGameDestination.wordHunt: Icons.grid_on_outlined,
  ChatGameDestination.dotsAndBoxesPrototype: Icons.grid_4x4_outlined,
  ChatGameDestination.constellationPrototype: Icons.auto_awesome_outlined,
  ChatGameDestination.chess: Icons.castle_outlined,
  ChatGameDestination.pool: Icons.circle_outlined,
};

/// The small icon for a game type, where the chat names a game without its tile art.
///
/// PLACEHOLDER ART. The chat game card currently draws this icon on a
/// tinted disc, standing in for the illustrated board each game will get
/// -- the pool table, the dartboard, the archery range that iMessage's
/// games show. When those assets exist, this is the seam to replace:
/// swap the Icon for the artwork and leave the card's layout, states and
/// tap behaviour untouched.
IconData? chatGameIconForType(String gameType) {
  final destination = chatGameDestinationForType(gameType);
  if (destination == null) return null;
  return _iconByDestination[destination];
}

Future<void> _handlePaintBallExit(
  BuildContext context, {
  required PaintBallExitAction? action,
  required String relationshipId,
}) async {
  if (action == PaintBallExitAction.openGames) {
    // Paint Ball has closed: the page in front is the one it was opened from.
    if (GoRouter.of(context).routerDelegate.currentConfiguration.last.route
        case GoRoute(name: 'gamesHub')) {
      return;
    }
    unawaited(context.pushNamed('gamesHub'));
    return;
  }
  if (action != PaintBallExitAction.playAgain) return;

  final nextAction = await context.pushNamed<PaintBallExitAction>(
    'paintBallLobby',
    pathParameters: {'relationshipId': relationshipId},
  );
  if (!context.mounted) return;
  await _handlePaintBallExit(
    context,
    action: nextAction,
    relationshipId: relationshipId,
  );
}

Future<void> openGameRoute(
  BuildContext context,
  ChatGameDestination destination, {
  required String relationshipId,

  /// The session a chat card, a notification or an In play row refers to.
  /// Null to open the game's landing page.
  String? sessionId,

  /// Not acted on: nothing is accepted here. Each game's session route
  /// draws its own accept step ("X invited you to play"), which is where an
  /// invitation is accepted. The card still passes whether the tap is on an
  /// invitation the viewer did not send; kept only because the chat's tap
  /// callback carries it.
  bool autoAccept = false,
}) async {
  switch (destination) {
    case ChatGameDestination.neverHaveIEver:
      // Coming soon in the catalogue, so the row does not fire this.
      // Kept exhaustive rather than defaulted: adding a game to the
      // enum should break this switch, not silently route nowhere.
      break;
    case ChatGameDestination.thirtySixQuestions:
      if (sessionId != null) {
        await context.pushNamed('thirtySixSession', extra: sessionId);
      } else {
        await context.pushNamed(
          'gameLanding',
          pathParameters: {'gameType': '36_questions'},
        );
      }
    case ChatGameDestination.mirror:
      await context.pushNamed('mirrorGame');
    case ChatGameDestination.slidingScale:
      await context.pushNamed('slidingScaleGame');
    case ChatGameDestination.scenario:
      await context.pushNamed('scenarioGame');
    case ChatGameDestination.loveMap:
      await context.pushNamed('loveMap');
    case ChatGameDestination.thisOrThat:
      if (sessionId != null) {
        await context.pushNamed('thisOrThatSessionRouter', extra: sessionId);
      } else {
        await context.pushNamed(
          'gameLanding',
          pathParameters: {'gameType': 'this_or_that'},
        );
      }
    case ChatGameDestination.truthOrDare:
      if (sessionId != null) {
        await context.pushNamed('truthOrDareSessionRouter', extra: sessionId);
      } else {
        await context.pushNamed(
          'gameLanding',
          pathParameters: {'gameType': 'truth_or_dare'},
        );
      }
    case ChatGameDestination.snakesAndLadders:
      if (sessionId != null) {
        await context.pushNamed(
          'snakesGame',
          pathParameters: {'relationshipId': relationshipId},
          queryParameters: {'session': sessionId},
        );
      } else {
        await context.pushNamed(
          'gameLanding',
          pathParameters: {'gameType': 'snakes_and_ladders'},
        );
      }
    case ChatGameDestination.wordHunt:
      if (sessionId != null) {
        await context.pushNamed(
          'wordHuntGame',
          pathParameters: {'relationshipId': relationshipId},
          queryParameters: {'session': sessionId},
        );
      } else {
        await context.pushNamed(
          'gameLanding',
          pathParameters: {'gameType': 'word_hunt'},
        );
      }
    case ChatGameDestination.chess:
      if (sessionId != null) {
        await context.pushNamed(
          'chessGame',
          pathParameters: {'relationshipId': relationshipId},
          queryParameters: {'session': sessionId},
        );
      } else {
        await context.pushNamed(
          'gameLanding',
          pathParameters: {'gameType': 'chess'},
        );
      }
    case ChatGameDestination.pool:
      if (sessionId != null) {
        await context.pushNamed(
          'poolGame',
          pathParameters: {'relationshipId': relationshipId},
          queryParameters: {'session': sessionId},
        );
      } else {
        await context.pushNamed(
          'gameLanding',
          pathParameters: {'gameType': 'pool'},
        );
      }
    // Prototypes take no relationship: they are pass-and-play on one
    // device, with no session, no server and no partner.
    case ChatGameDestination.dotsAndBoxesPrototype:
      await context.pushNamed('dotsBoxesPrototype');
    case ChatGameDestination.constellationPrototype:
      await context.pushNamed('constellationPrototype');
    case ChatGameDestination.paintBall:
      final action = await context.pushNamed<PaintBallExitAction>(
        'paintBallLobby',
        pathParameters: {'relationshipId': relationshipId},
      );
      if (!context.mounted) return;
      await _handlePaintBallExit(
        context,
        action: action,
        relationshipId: relationshipId,
      );
  }
}
