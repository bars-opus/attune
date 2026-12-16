import 'dart:async';

import 'package:attune/features/games/platform/game_landing_state.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where a live session stands for this viewer.
///
/// One mapping from the card state the chat already computes, so the hub,
/// every landing page and the chat card can never disagree about whose
/// move it is.
GameLandingState landingStateFromCard({
  required GameCardState card,
  required String sessionId,
  required String viewerId,
  // The viewer is game_sessions.initiator_id.
  required bool viewerStarted,
  String? partnerName,
}) {
  final round = card.currentRound ?? 0;
  final total = card.totalRounds ?? 0;
  final (status, moveKnown) = _status(
    card,
    viewerId: viewerId,
    viewerStarted: viewerStarted,
  );
  return GameLandingState(
    status: status,
    sessionId: sessionId,
    partnerName: partnerName,
    // English as well, for a game whose own state reads `caption` (its words
    // move to the language files in a later wave); the page reads
    // captionFor, which prefers the translated one.
    caption: round > 0 && total > 1 ? GameStrings.roundOf(round, total) : null,
    captionOf:
        round > 0 && total > 1 ? (l) => GameText.roundOf(l, round, total) : null,
    moveKnown: moveKnown,
  );
}

/// The status, and whether whose move it is was named.
(GameLandingStatus, bool) _status(
  GameCardState card, {
  required String viewerId,
  required bool viewerStarted,
}) {
  switch (card.status) {
    case 'invited':
      return (
        viewerStarted ? GameLandingStatus.waiting : GameLandingStatus.invited,
        true,
      );
    case 'active':
      final turn = card.currentTurnUserId;
      if (turn != null) {
        return (
          turn == viewerId
              ? GameLandingStatus.yourTurn
              : GameLandingStatus.waiting,
          true,
        );
      }
      // No turn order: the server's round state says who is waited on.
      // Waiting only on (true, false): a wrong "waiting" would lock the
      // game shut. (false, true) names the viewer, and so does (false,
      // false): neither has done their part of the open round. Anything
      // else (no row, a failed read, a missing flag, (true, true)) names
      // nobody: the player is let in, and nothing says it is their turn.
      final viewer = card.viewerAnswered;
      final partner = card.partnerAnswered;
      if (viewer == true && partner == false) {
        return (GameLandingStatus.waiting, true);
      }
      return (GameLandingStatus.yourTurn, viewer == false && partner != null);
    case 'completed':
      return (GameLandingStatus.finished, true);
    default:
      return (GameLandingStatus.fresh, true);
  }
}

/// How long a session's card may take before the page lets the player in
/// anyway. A wait, not an animation: it is not shortened by reduced motion.
const Duration sessionCardPatience = Duration(seconds: 6);

/// Completes once a session's card has been waited for [sessionCardPatience].
///
/// Watched only while that card is on its way: the card's stream reports
/// nothing at all when offline, neither a value nor an error, and a page
/// waiting on it would show a disabled button forever. A timer the page
/// stops watching is cancelled with it.
final _cardPatienceProvider = FutureProvider.autoDispose.family<void, String>((
  ref,
  sessionId,
) {
  final waited = Completer<void>();
  final timer = Timer(sessionCardPatience, waited.complete);
  ref.onDispose(timer.cancel);
  return waited.future;
});

/// Watches one session live.
///
/// Only a card still on its way, or a signed-out viewer, is
/// GameLandingStatus.loading (with the sessionId set). A card that resolves
/// to null (no such row), fails with no earlier value, or has not come
/// within [sessionCardPatience], is GameLandingStatus.yourTurn with the
/// sessionId and the partner's name when known: a disabled button would
/// shut the player out, and the game's own screen handles a missing
/// session. A card that comes after the wait replaces it at once. A failure
/// after a card arrived keeps showing that card.
GameLandingState watchSessionLanding(
  WidgetRef ref, {
  required String sessionId,
  required String? initiatorId,
}) {
  final viewerId = ref.watch(currentUserIdProvider);
  final cardValue = ref.watch(gameCardProvider(sessionId));
  // The name is not waited for: the button falls back to "your partner".
  final partnerName = gamePartnerNameIn(ref.watch(gamePartnerNameProvider));
  // A card being read for another account is on its way, like one never
  // read. One read again for the same account stays drawn.
  final cardOnItsWay =
      cardValue.isReloading || (!cardValue.hasValue && !cardValue.hasError);
  if (viewerId == null ||
      (cardOnItsWay &&
          !ref.watch(_cardPatienceProvider(sessionId)).hasValue)) {
    return GameLandingState(
      status: GameLandingStatus.loading,
      sessionId: sessionId,
    );
  }
  final card = cardValue.isReloading ? null : cardValue.valueOrNull;
  if (card == null) {
    // No row, a failed card, or the wait over: nobody is named.
    return GameLandingState(
      status: GameLandingStatus.yourTurn,
      sessionId: sessionId,
      partnerName: partnerName,
      moveKnown: false,
    );
  }
  return landingStateFromCard(
    card: card,
    sessionId: sessionId,
    viewerId: viewerId,
    viewerStarted: initiatorId != null && initiatorId == viewerId,
    partnerName: partnerName,
  );
}
