import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_state.dart';
import 'package:attune/features/games/snakes_and_ladders/domain/snakes_strings.dart';
import 'package:attune/features/games/snakes_and_ladders/presentation/snakes_calls.dart';
import 'package:attune/features/games/snakes_and_ladders/snakes_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The couple's finished games, in the game's dark theme, over [context]'s
/// page. A row closes the sheet, then calls [onOpen] with its session.
///
/// Completes when the sheet has closed.
Future<void> showSnakesPastGames(
  BuildContext context, {
  required void Function(String sessionId) onOpen,
}) {
  // Built once, from where it is opened: the builder below runs again on
  // every rebuild of the sheet, by which time that context may be gone.
  final gameTheme = gameMaterialTheme(context, snakesTheme);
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
            Theme(data: gameTheme, child: SnakesPastGamesSheet(onOpen: onOpen)),
  );
}

/// What [showSnakesPastGames] shows: read each time it opens
/// (snakesPastGamesProvider is dropped when the sheet closes).
class SnakesPastGamesSheet extends ConsumerStatefulWidget {
  const SnakesPastGamesSheet({super.key, required this.onOpen});

  final void Function(String sessionId) onOpen;

  @override
  ConsumerState<SnakesPastGamesSheet> createState() =>
      _SnakesPastGamesSheetState();
}

class _SnakesPastGamesSheetState extends ConsumerState<SnakesPastGamesSheet> {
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
    final past = ref.watch(snakesPastGamesProvider);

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
          _Line(SnakesStrings.pastGamesFailed(l)),
          const SizedBox(height: 16),
          GameSecondaryButton(
            label: GameText.tryAgain(l),
            onTap: () => ref.invalidate(snakesPastGamesProvider),
          ),
        ],
      );
    } else {
      final games = past.valueOrNull ?? const <SnakesPastGame>[];
      body =
          games.isEmpty
              ? _Line(SnakesStrings.pastGamesEmpty(l))
              : Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final game in games)
                      _PastGameRow(
                        game: game,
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
                    SnakesStrings.pastGames(l),
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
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

/// One finished game: its local date and time, and a chevron. One control
/// for a screen reader, "Game of {date}".
class _PastGameRow extends StatelessWidget {
  const _PastGameRow({required this.game, required this.onTap});

  final SnakesPastGame game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final local = game.completedAt.toLocal();
    // The time's space non-breaking: "02:30 PM" never splits on a narrow
    // phone. The label reads the same.
    final date = MyDateFormat.join([
      MyDateFormat.toDate(local),
      MyDateFormat.toTime(local).replaceAll(' ', '\u00A0'),
    ]);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          container: true,
          button: true,
          excludeSemantics: true,
          label: SnakesStrings.pastGameLabel(l, date),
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
                      child: Text(
                        date,
                        style: const TextStyle(
                          color: GameTheme.onGround,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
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
