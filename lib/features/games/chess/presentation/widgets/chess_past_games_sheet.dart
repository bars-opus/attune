import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/games/chess/chess_game.dart';
import 'package:attune/features/games/chess/domain/chess_state.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/models/chess_models.dart'
    show ChessEndReason;
import 'package:attune/features/games/chess/presentation/chess_calls.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The couple's finished games, in the game's dark theme, over [context]'s
/// page. A row closes the sheet, then calls [onOpen] with its session.
///
/// Completes when the sheet has closed.
Future<void> showChessPastGames(
  BuildContext context, {
  required void Function(String sessionId) onOpen,
}) {
  // Built once, from where it is opened: the builder below runs again on
  // every rebuild of the sheet, by which time that context may be gone.
  final gameTheme = gameMaterialTheme(context, chessTheme);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: GameTheme.ground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    // The game's dark theme is applied here rather than inherited: the
    // landing page opens this from above its GameBackdrop.
    builder:
        (_) =>
            Theme(data: gameTheme, child: ChessPastGamesSheet(onOpen: onOpen)),
  );
}

/// What [showChessPastGames] shows: read each time it opens
/// (chessPastGamesProvider is dropped when the sheet closes).
class ChessPastGamesSheet extends ConsumerStatefulWidget {
  const ChessPastGamesSheet({super.key, required this.onOpen});

  final void Function(String sessionId) onOpen;

  @override
  ConsumerState<ChessPastGamesSheet> createState() =>
      _ChessPastGamesSheetState();
}

class _ChessPastGamesSheetState extends ConsumerState<ChessPastGamesSheet> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  /// A row has been tapped: the sheet is closing, and a second tap in the
  /// same frame must neither open a second game nor close the page under it.
  bool _opening = false;

  void _open(String sessionId) {
    if (_opening) return;
    _opening = true;
    Navigator.of(context).pop();
    widget.onOpen(sessionId);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final past = ref.watch(chessPastGamesProvider);
    // Who each row is read for, and the partner it names: the couple the
    // read above asks for. A name still on its way is "your partner".
    final account = ref.read(chessSignedInNowProvider)();
    final couple =
        account == null
            ? null
            : ref.watch(chessCoupleProvider(account)).valueOrNull;
    final partnerName =
        couple == null
            ? null
            : ref.watch(chessPartnerNameProvider(couple.partnerId)).valueOrNull;

    final Widget body;
    if (past.isLoading && !past.hasValue) {
      body = const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: GameWaitingMark()),
      );
    } else if (past.hasError && !past.hasValue) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Line(ChessStrings.pastGamesFailed(l)),
          const SizedBox(height: 16),
          GameSecondaryButton(
            label: GameText.tryAgain(l),
            onTap: () => ref.invalidate(chessPastGamesProvider),
          ),
        ],
      );
    } else {
      final games = past.valueOrNull ?? const <ChessPastGame>[];
      body =
          games.isEmpty
              ? _Line(ChessStrings.pastGamesEmpty(l))
              : Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final game in games)
                      _PastGameRow(
                        game: game,
                        line: _lineOf(l, game, account, partnerName),
                        onTap: () => _open(game.sessionId),
                      ),
                  ],
                ),
              );
    }

    return DefaultTextStyle.merge(
      style: const TextStyle(color: GameTheme.onGround),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.88,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    ChessStrings.pastGames(l),
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                ),
                const SizedBox(height: 12),
                body,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How [game] ended, for [viewer]: a game with no winner is a draw.
String _lineOf(
  AppLocalizations l,
  ChessPastGame game,
  String? viewer,
  String? partnerName,
) {
  final winner = game.winnerId;
  return ChessStrings.pastGameLine(l, 
    youWon: winner == null ? null : winner == viewer,
    resigned: game.reason == ChessEndReason.resignation,
    name: partnerName,
    reason: game.reason,
  );
}

class _Line extends StatelessWidget {
  const _Line(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        text,
        style: const TextStyle(
          color: GameTheme.onGround,
          fontSize: 16,
          height: 1.35,
        ),
      ),
    );
  }
}

/// One finished game: its local date and time, how it ended, and a
/// chevron. One control for a screen reader, "Game of {date}. {line}".
class _PastGameRow extends StatelessWidget {
  const _PastGameRow({
    required this.game,
    required this.line,
    required this.onTap,
  });

  final ChessPastGame game;

  /// How it ended ([ChessStrings.pastGameLine(l)]).
  final String line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final local = game.completedAt.toLocal();
    // The time's space non-breaking: "02:30 PM" never splits on a narrow
    // phone. The label reads the same.
    // The year, the dash and the time held together too (Task 21): a
    // narrow line breaks before the year, never after the dash (a word
    // joiner after it: a line may break after a hyphen even before a
    // no-break space).
    final date = MyDateFormat.join([
      MyDateFormat.toDate(local),
      MyDateFormat.toTime(local).replaceAll(' ', '\u00A0'),
    ]).replaceFirst(' - ', '\u00A0-\u2060\u00A0');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          container: true,
          button: true,
          excludeSemantics: true,
          label: ChessStrings.pastGameLabel(l, date, line),
          onTap: onTap,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            date,
                            style: const TextStyle(
                              color: GameTheme.onGround,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            line,
                            style: const TextStyle(
                              color: GameTheme.onGround,
                              fontSize: 14,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: GameTheme.mutedOnGround,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const Divider(height: 1, color: GameTheme.hairline),
      ],
    );
  }
}
