import 'package:attune/features/games/presentation/widgets/game_palette.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/app/theme/chat_color_scheme.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:attune/features/games/platform/game_destinations.dart';
import 'package:attune/features/games/presentation/widgets/game_icon.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';

/// The status line a game card shows, from the viewer's perspective.
///
/// Kept as a pure function of (state, viewer) so it can be tested without
/// a widget: the same session reads "Your move" to one partner and "Their
/// move" to the other, and getting that backwards is the one bug that
/// would make the whole feature actively misleading.
String gameCardLabel({
  required GameCardState state,
  required String viewerId,
  required bool viewerIsSender,

  /// What to call the other player. Their name, not "them" -- the card
  /// sits in a conversation between two people who chose each other,
  /// and "Their move" is how you would describe a stranger.
  ///
  /// Falls back to a neutral word rather than rendering empty: a label
  /// with a hole in it is worse than a formal one.
  String partnerName = 'your partner',
}) {
  switch (state.status) {
    case 'invited':
      // The sender is waiting; the recipient is being asked.
      return viewerIsSender ? 'Waiting for $partnerName' : "Let's play!";
    case 'completed':
      final winner = state.winnerUserId;
      // Not every game names a winner -- 36 Questions and the session
      // games simply finish -- so a null winner is "done", not a loss.
      if (winner == null) return 'Finished';
      if (state.gameType == 'snakes_and_ladders') {
        return winner == viewerId
            ? SnakesStrings.headlineMine
            : SnakesStrings.headlineTheirs(
              partnerName == 'your partner' ? null : partnerName,
            );
      }
      return winner == viewerId ? 'You won!' : 'You lost';
    case 'abandoned':
      return 'Ended';
    case 'active':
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
            return 'Waiting for $partnerName';
          }
          if (!viewerAnswered && partnerAnswered) {
            return 'Your turn';
          }
        }

        // current_round defaults to 0 and the session games never update
        // it -- they track progress on the rounds themselves -- so a card
        // showing it read "Round 0 of 8", which is not a round anyone can
        // be on. Displayed as 1-based, and only when it is a real round.
        final round = state.currentRound;
        final total = state.totalRounds;
        if (round != null && total != null && total > 1 && round > 0) {
          return 'Round $round of $total';
        }
        return 'Tap to play';
      }
      return turn == viewerId ? 'Your move' : "$partnerName's move";
    default:
      return 'In progress';
  }
}

/// The games whose finished and ended cards open: each has a router that
/// draws its result, or says how the game ended.
const Set<String> _cardsOpenWhenOver = {'word_hunt', 'snakes_and_ladders'};

/// Whether a card of [gameType] whose session reads [status] takes a tap.
/// A game in play does. A finished or ended game is a record -- except a
/// Word Hunt's or a Snakes and Ladders': a finished one opens its result
/// (the partner who did not finish it has not seen it), and an ended one
/// opens what its router draws (how far the game got, or that it ended
/// before it was played). An opened ended card accepts nothing. One not
/// read yet never opens, and neither does a game this app has nowhere to
/// take (an unknown or retired game_type: games review M-4), nor a status
/// it does not know.
bool gameCardOpens({required String gameType, required String? status}) {
  if (status == null) return false;
  if (chatGameDestinationForType(gameType) == null) return false;
  if (status == 'abandoned') return _cardsOpenWhenOver.contains(gameType);
  if (status == 'completed') return _cardsOpenWhenOver.contains(gameType);
  return status == 'invited' || status == 'active';
}

/// What a card says when its session is gone (hard-deleted, or no longer
/// readable once the chat's read window closed): calm, and never the
/// loading ellipsis forever.
const String gameCardGoneLabel = 'No longer available';

/// What a card of a game this app has nowhere to take says in place of its
/// status (games review M-4): quietly, with no arrow.
const String gameCardUnknownLabel = 'Not available';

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
  });

  final String sessionId;
  final String viewerId;
  final bool viewerIsSender;

  /// Called with the game type and the session, so the caller owns
  /// routing; and with whether the tap is on an invitation the viewer did
  /// not send. Nothing accepts on that flag: each game's session route
  /// draws its own accept step (see openGameRoute).
  final void Function(String gameType, String sessionId, bool autoAccept) onTap;

  /// Shown while the session is still loading -- the game's name, already
  /// on the message row. Without it the card flashes empty on every build.
  final String? fallbackLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

    final state = session.valueOrNull;
    final gameType = state?.gameType ?? '';
    final title =
        gameType.isEmpty
            ? (fallbackLabel ?? 'Game')
            : gameTypeDisplayName(gameType);

    final label =
        session.hasError && state == null
            // Offline / stream error with nothing loaded: the card is still
            // a record of a game, not a mystery. (Opening it needs the game
            // type, which only the session carries - a follow-up.) An error
            // that still carries the previous value keeps showing it.
            ? "Couldn't load right now"
            : state == null
            // Loaded as no row: the session is gone. Still loading: the
            // ellipsis (games review M-4).
            ? (session.hasValue ? gameCardGoneLabel : '…')
            : (state.status == 'invited' || state.status == 'active') &&
                chatGameDestinationForType(gameType) == null
            ? gameCardUnknownLabel
            : gameCardLabel(
              state: state,
              viewerId: viewerId,
              viewerIsSender: viewerIsSender,
              partnerName: partnerNameOr(ref, fallback: 'your partner'),
            );

    // A finished or abandoned game is a record, not a destination, except
    // Word Hunt's and Snakes and Ladders' (`_cardsOpenWhenOver`):
    // gameCardOpens says which open.
    final isOpenable = gameCardOpens(gameType: gameType, status: state?.status);

    // Whether this is an invitation SOMEBODY ELSE sent. Passed on, not
    // acted on: the game's own session route asks "X invited you to play"
    // and accepts there.
    final autoAccept = state?.status == 'invited' && !viewerIsSender;

    return Semantics(
      button: isOpenable,
      label: '$title. $label',
      child: InkWell(
        onTap: isOpenable ? () => onTap(gameType, sessionId, autoAccept) : null,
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
          // The glyph and colour go straight to the row rather than
          // through GameIcon: InfoRowWidget sizes a leadingWidget to
          // avatarRadius and centres it, so passing a pre-sized tile
          // fights it for control. Its own IconAvatar does the sizing.
          child: InfoRowWidget(
            pinAvatar: true,
            title: title,
            subtitle: label,
            icon: gameGlyphFor(gameType),
            iconColor: Colors.white,
            backgroundColor: GamePalette.of(gameType).end,
            avatarRadius: 44.h,
            iconSize: 22.h,
            circularRadius: 12.r,
            // TRUE, or IconAvatar drops its coloured container and the
            // game's identity with it.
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
            onTap:
                isOpenable
                    ? () => onTap(gameType, sessionId, autoAccept)
                    : null,
          ),
        ),
      ),
    );
  }
}
