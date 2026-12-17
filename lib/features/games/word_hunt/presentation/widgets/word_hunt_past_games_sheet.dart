import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/features/games/platform/feel/game_waiting_mark.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:attune/features/games/word_hunt/word_hunt_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The couple's finished hunts, in the game's dark theme, over [context]'s
/// page. A row closes the sheet, then calls [onOpen] with its session.
///
/// Completes when the sheet has closed.
Future<void> showWordHuntPastGames(
  BuildContext context, {
  required void Function(String sessionId) onOpen,
}) {
  // Built once, from where it is opened: the builder below runs again on
  // every rebuild of the sheet, by which time that context may be gone.
  final gameTheme = gameMaterialTheme(context, wordHuntTheme);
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
        (_) => Theme(
          data: gameTheme,
          child: WordHuntPastGamesSheet(onOpen: onOpen),
        ),
  );
}

/// What [showWordHuntPastGames] shows: read each time it opens
/// (wordHuntPastHuntsProvider is dropped when the sheet closes).
class WordHuntPastGamesSheet extends ConsumerStatefulWidget {
  const WordHuntPastGamesSheet({super.key, required this.onOpen});

  final void Function(String sessionId) onOpen;

  @override
  ConsumerState<WordHuntPastGamesSheet> createState() =>
      _WordHuntPastGamesSheetState();
}

class _WordHuntPastGamesSheetState
    extends ConsumerState<WordHuntPastGamesSheet> {
  AppLocalizations get l => AppLocalizations.of(context)!;

  /// A row has been tapped: the sheet is closing, and a second tap in the
  /// same frame must neither open a second hunt nor close the page under it.
  bool _opening = false;

  void _open(String sessionId) {
    if (_opening) return;
    _opening = true;
    Navigator.of(context).pop();
    widget.onOpen(sessionId);
  }

  @override
  Widget build(BuildContext context) {
    final past = ref.watch(wordHuntPastHuntsProvider);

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
          _Line(WordHuntStrings.pastGamesFailed(l)),
          const SizedBox(height: 16),
          GameSecondaryButton(
            label: GameText.tryAgain(l),
            onTap: () => ref.invalidate(wordHuntPastHuntsProvider),
          ),
        ],
      );
    } else {
      final hunts = past.valueOrNull ?? const <WordHuntPastHunt>[];
      body =
          hunts.isEmpty
              ? _Line(WordHuntStrings.pastGamesEmpty(l))
              : Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final hunt in hunts)
                      _PastHuntRow(
                        hunt: hunt,
                        onTap: () => _open(hunt.sessionId),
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
                    WordHuntStrings.pastGames(l),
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

/// One finished hunt: its local date and time, and a chevron. One control
/// for a screen reader, "Hunt of {date}".
class _PastHuntRow extends StatelessWidget {
  const _PastHuntRow({required this.hunt, required this.onTap});

  final WordHuntPastHunt hunt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final local = hunt.completedAt.toLocal();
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
          label: WordHuntStrings.pastHuntLabel(l, date),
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
