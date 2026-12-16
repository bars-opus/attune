import 'dart:async';

import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/app/theme/chat_color_scheme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:attune/features/games/platform/game_destinations.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/games_catalogue.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/platform/shell/game_artwork_tile.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';

/// The status line a game card shows, from the viewer's perspective.
///
/// Kept as a pure function of (state, viewer) so it can be tested without
/// a widget: the same session reads "Your move" to one partner and "Their
/// move" to the other, and getting that backwards is the one bug that
/// would make the whole feature actively misleading.
String gameCardLabel({
  required AppLocalizations l,
  required GameCardState state,
  required String viewerId,
  required bool viewerIsSender,

  /// What to call the other player. Their name, not "them" -- the card
  /// sits in a conversation between two people who chose each other,
  /// and "Their move" is how you would describe a stranger.
  ///
  /// Falls back to a neutral word rather than rendering empty: a label
  /// with a hole in it is worse than a formal one. Null, or the words
  /// "your partner" a caller passes for an unknown name, read as the
  /// reader's own words for it.
  String? partnerName,
}) {
  final partner =
      partnerName == null || partnerName == 'your partner'
          ? l.games_platform_partnerLabel
          : partnerName;
  // 36 Questions, answer ahead: answers waiting to be read come first, in
  // a chapter in play (played through while still invited, too).
  final toRead = state.unseenReveals ?? 0;
  if (state.gameType == '36_questions' &&
      toRead > 0 &&
      (state.status == 'active' || state.status == 'invited')) {
    return l.games_platform_cardAnswersToRead(toRead);
  }
  switch (state.status) {
    case 'invited':
      // The sender is waiting; the recipient is being asked.
      return viewerIsSender
          ? GameText.waitingFor(l, partner)
          : l.games_platform_cardLetsPlay;
    case 'completed':
      // This or That: both have locked in and the reveal waits for this
      // viewer, who has not watched it yet.
      if (state.gameType == 'this_or_that' && state.revealUnseen == true) {
        return l.games_platform_cardRevealReady;
      }
      final winner = state.winnerUserId;
      // Not every game names a winner -- 36 Questions and the session
      // games simply finish -- so a null winner is "done", not a loss.
      if (winner == null) {
        // A chess game with no winner is a draw, not merely over.
        if (state.gameType == 'chess') return ChessStrings.cardDraw(l);
        if (state.gameType == 'pool') return PoolStrings.cardDraw(l);
        return l.games_platform_cardFinished;
      }
      if (state.gameType == 'snakes_and_ladders') {
        return winner == viewerId
            ? SnakesStrings.headlineMine(l)
            : SnakesStrings.headlineTheirs(
              l,
              partnerName == 'your partner' ? null : partnerName,
            );
      }
      return winner == viewerId
          ? l.games_platform_cardYouWon
          : l.games_platform_cardYouLost;
    case 'abandoned':
      return l.games_platform_cardEnded;
    case 'active':
      // This or That, all at once: each partner answers all of the cards,
      // then locks in. Until then it is the viewer's turn; after, it waits
      // on the partner's count.
      final total = state.totalRounds;
      final lockedIn = state.viewerLockedIn;
      if (state.gameType == 'this_or_that' &&
          lockedIn != null &&
          total != null) {
        return lockedIn
            // No count of the partner's answers (owner 2026-12-14).
            ? GameText.waitingFor(l, partner)
            : l.games_platform_cardYourTurnCount(
              state.answeredCount ?? 0,
              total,
            );
      }
      final turn = state.currentTurnUserId;
      if (turn == null) {
        // Session games have no turn order -- both partners answer the
        // same round -- so "whose move" comes from who has answered it.
        // This is what lets a player leave the waiting screen: the card
        // carries the state they were staring at a spinner for.
        final viewerAnswered = state.viewerAnswered;
        final partnerAnswered = state.partnerAnswered;
        if (viewerAnswered != null && partnerAnswered != null) {
          if (viewerAnswered && !partnerAnswered) {
            return GameText.waitingFor(l, partner);
          }
          if (!viewerAnswered && partnerAnswered) {
            return GameText.yourTurn(l);
          }
        }

        // current_round defaults to 0 and the session games never update
        // it -- they track progress on the rounds themselves -- so a card
        // showing it read "Round 0 of 8", which is not a round anyone can
        // be on. Displayed as 1-based, and only when it is a real round.
        final round = state.currentRound;
        if (round != null && total != null && total > 1 && round > 0) {
          return GameText.roundOf(l, round, total);
        }
        return l.games_platform_cardTapToPlay;
      }
      return turn == viewerId
          ? l.games_platform_cardYourMove
          : l.games_platform_cardTheirMove(partner);
    default:
      return l.games_platform_cardInProgress;
  }
}

/// The games whose finished and ended cards open their own result: each
/// has a router that draws it, or says how the game ended.
const Set<String> _cardsOpenWhenOver = {
  'word_hunt',
  'snakes_and_ladders',
  'chess',
  'pool',
};

/// Whether a card of [gameType] whose session reads [status] takes a tap.
/// A game in play does, and so does a finished or ended one (owner
/// 2026-12-13): a Word Hunt's or a Snakes and Ladders' opens its result
/// (see [gameCardOpensResult]); every other game's opens its landing page,
/// where a new game starts. An opened ended card accepts nothing. One not
/// read yet never opens, and neither does a game this app has nowhere to
/// take (an unknown or retired game_type: games review M-4), nor a status
/// it does not know.
bool gameCardOpens({required String gameType, required String? status}) {
  if (status == null) return false;
  if (chatGameDestinationForType(gameType) == null) return false;
  return status == 'invited' ||
      status == 'active' ||
      status == 'completed' ||
      status == 'abandoned';
}

/// Whether a card that opens takes the viewer into the session itself (a
/// game in play, a Word Hunt's or Snakes and Ladders' result, or a This or
/// That reveal the viewer has not watched yet) rather than to the game's
/// landing page.
bool gameCardOpensResult({
  required String gameType,
  required String? status,
  bool revealUnseen = false,
}) {
  if (status == 'completed' && gameType == 'this_or_that' && revealUnseen) {
    return true;
  }
  if (status == 'completed' || status == 'abandoned') {
    return _cardsOpenWhenOver.contains(gameType);
  }
  return status == 'invited' || status == 'active';
}

/// What a card says when its session is gone (hard-deleted, or no longer
/// readable once the chat's read window closed): calm, and never the
/// loading ellipsis forever.
String gameCardGoneLabel(AppLocalizations l) => l.games_platform_cardGone;

/// What a card of a game this app has nowhere to take says in place of its
/// status (games review M-4): quietly, with no arrow.
String gameCardUnknownLabel(AppLocalizations l) =>
    l.games_platform_cardUnavailable;

/// A game invite rendered inside the conversation.
///
/// One of these exists per game for the game's whole life: it reads live
/// from game_sessions, so the label changes as the game moves rather than
/// the chat filling with a card per turn. That matters more here than in
/// iMessage -- a 36 Questions journey runs for dozens of rounds, and a
/// card each would bury the conversation it sits inside.
class GameMessageBubble extends ConsumerWidget {
  const GameMessageBubble({
    super.key,
    required this.sessionId,
    required this.viewerId,
    required this.viewerIsSender,
    required this.onTap,
    this.fallbackLabel,
    this.onOpenLanding,
  });

  final String sessionId;
  final String viewerId;
  final bool viewerIsSender;

  /// Called with the game type and the session, so the caller owns
  /// routing; and with whether the tap is on an invitation the viewer did
  /// not send. Nothing accepts on that flag: each game's session route
  /// draws its own accept step (see openGameRoute).
  final void Function(String gameType, String sessionId, bool autoAccept) onTap;

  /// Opens [gameType]'s landing page, for a finished or ended card whose
  /// game has no result to show: the place a new game starts. Null pushes
  /// the gameLanding route, the page the games hub opens.
  final void Function(String gameType)? onOpenLanding;

  /// Shown while the session is still loading -- the game's name, already
  /// on the message row. Without it the card flashes empty on every build.
  final String? fallbackLabel;

  /// The last state each card showed this session, per viewer: memory
  /// only, bounded, the same data the live stream already gave this phone.
  static final Map<String, GameCardState> _lastKnown = {};
  static const int _lastKnownCap = 200;

  static void _remember(String key, GameCardState state) {
    _lastKnown.remove(key);
    _lastKnown[key] = state;
    if (_lastKnown.length > _lastKnownCap) {
      _lastKnown.remove(_lastKnown.keys.first);
    }
  }

  /// Signing out and tests start from nothing.
  static void clearLastKnown() => _lastKnown.clear();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final chatColors = Theme.of(context).chatColors;
    final session = ref.watch(gameCardProvider(sessionId));

    // The card IS the bubble, so it takes the bubble's colour: a game you
    // sent is green like everything else you sent. It used to paint a
    // neutral grey on both sides, which made your own invitation read as
    // if your partner had sent it -- the one thing a chat bubble's colour
    // exists to say.
    //
    // Painted here rather than behind the card (the transcript makes the
    // bubble transparent for games) because a grey panel inside a green
    // frame reads as a floating panel, not a message.
    final surface = viewerIsSender
        ? chatColors.senderBubble
        : chatColors.receiverBubble;
    final onSurface =
        viewerIsSender
            ? chatColors.onSenderBubble
            : chatColors.onReceiverBubble;

    // While the subscription starts over (its 30 s keep-alive lapsed, or
    // the chat was re-opened), a card seen before shows what it last said
    // rather than '…' again; the live value replaces it as soon as it
    // lands (owner 2026-12-12).
    final lastKnownKey = '$viewerId|$sessionId';
    final live = session.valueOrNull;
    if (live != null) GameMessageBubble._remember(lastKnownKey, live);
    final state =
        live ??
        (session.isLoading && !session.hasValue && !session.hasError
            ? GameMessageBubble._lastKnown[lastKnownKey]
            : null);
    final gameType = state?.gameType ?? '';
    final title =
        gameType.isEmpty
            ? (fallbackLabel ?? l.games_platform_cardGame)
            : GameText.gameName(l, gameType);

    final label =
        session.hasError && state == null
            // Offline / stream error with nothing loaded: the card is still
            // a record of a game, not a mystery. (Opening it needs the game
            // type, which only the session carries - a follow-up.) An error
            // that still carries the previous value keeps showing it.
            ? l.games_platform_cardCouldNotLoad
            : state == null
            // Loaded as no row: the session is gone. Still loading: the
            // ellipsis (games review M-4).
            ? (session.hasValue ? gameCardGoneLabel(l) : '…')
            : (state.status == 'invited' || state.status == 'active') &&
                chatGameDestinationForType(gameType) == null
            ? gameCardUnknownLabel(l)
            : gameCardLabel(
              l: l,
              state: state,
              viewerId: viewerId,
              viewerIsSender: viewerIsSender,
              partnerName: partnerNameOr(ref, fallback: 'your partner'),
            );

    // A finished or ended card opens too: into its result where the game
    // has one, otherwise to the game's landing page to start a new one.
    final isOpenable = gameCardOpens(gameType: gameType, status: state?.status);
    final opensResult = gameCardOpensResult(
      gameType: gameType,
      status: state?.status,
      revealUnseen: state?.revealUnseen ?? false,
    );

    // Whether this is an invitation SOMEBODY ELSE sent. Passed on, not
    // acted on: the game's own session route asks "X invited you to play"
    // and accepts there.
    final autoAccept = state?.status == 'invited' && !viewerIsSender;

    void open(BuildContext context) {
      if (opensResult) {
        onTap(gameType, sessionId, autoAccept);
      } else if (onOpenLanding != null) {
        onOpenLanding!(gameType);
      } else {
        // Not awaited: the push lasts until the landing page is closed.
        unawaited(
          context.pushNamed(
            'gameLanding',
            pathParameters: {'gameType': gameType},
          ),
        );
      }
    }

    return Semantics(
      button: isOpenable,
      label: l.games_platform_cardSemantics(title, label),
      child: InkWell(
        onTap: isOpenable ? () => open(context) : null,
        borderRadius: BorderRadius.circular(BorderRadiusTokens.lg.r),
        child: Container(
          width: 240.w,
          padding: EdgeInsets.symmetric(
            horizontal: Spacing.sm.w,
            vertical: Spacing.xs.h,
          ),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(BorderRadiusTokens.lg.r),
            // No border, and the same faint lift a text bubble gets
            // (UniversalBubble's showShadow values). This used to draw
            // Border.all at Flutter's default 1.0 width, while text
            // bubbles pass showCardBorder: false and draw none at all --
            // so a game card carried a visible outline no other bubble
            // had, which read as a seam in dark mode where the outline
            // colour sits far from the bubble fill.
            boxShadow: const [
              BoxShadow(
                offset: Offset(0, 1),
                blurRadius: 1,
                spreadRadius: -1,
                color: Color(0x0F000000),
              ),
              BoxShadow(
                offset: Offset(0, 1),
                blurRadius: 1,
                color: Color(0x0A000000),
              ),
              BoxShadow(
                offset: Offset(0, 1),
                blurRadius: 2,
                color: Color(0x08000000),
              ),
            ],
          ),
          // The same row the games hub uses, rather than a bespoke column.
          //
          // The card was a 220pt column with an 84pt icon centred above
          // the title, which made a one-line status message occupy the
          // height of a photo in the transcript. A game card is a small
          // piece of state -- whose move it is -- and a row says that in
          // the space it deserves.
          //
          // The game's own scene, as its hub card shows it (owner
          // 2026-12-11), sized to the row's avatarRadius.
          child: InfoRowWidget(
            pinAvatar: true,
            title: title,
            subtitle: label,
            leadingWidget: _art(ref, gameType),
            avatarRadius: 44.h,
            circularRadius: 12.r,
            showAvatar: true,
            showDivider: false,
            showTrailingArrow: isOpenable,
            titleFontSize: 14,
            subTitleFontSize: 12,
            titleFontColor: onSurface,
            // The status line is the quieter half of the pair, but it
            // must still read against a green bubble, so it is the same
            // ink at lower opacity rather than a grey from the app theme.
            subTitleFontColor: onSurface.withValues(alpha: 0.65),
            onTap: isOpenable ? () => open(context) : null,
          ),
        ),
      ),
    );
  }

  /// The game's picture. While the session loads the message's own name
  /// says which game it is, so its picture shows at once; with nothing to
  /// go on, a quiet grey square (owner 2026-12-12: never the dark
  /// unknown-game tile as a loading state).
  Widget _art(WidgetRef ref, String loadedType) {
    final type =
        loadedType.isNotEmpty
            ? loadedType
            : gameTypeForDisplayName(
              fallbackLabel,
              ref.watch(gameRegistryProvider).all.map((d) => d.gameType),
            );
    if (type == null) return const _ArtWaiting();
    return GameArtworkTile(gameType: type, size: 44.h, radius: 12.r);
  }
}

class _ArtWaiting extends StatelessWidget {
  const _ArtWaiting();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('game-card-art-loading'),
      width: 44.h,
      height: 44.h,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12.r),
      ),
    );
  }
}
