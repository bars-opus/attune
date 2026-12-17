import 'package:attune/features/games/platform/feel/game_sent_tick.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_paper.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// A tick once a truth's answer or a dare's Done has gone through (owner
/// 2026-12-13), or a dare is confirmed (2026-12-14): the games' shared tick
/// ([showGameSentTick]) in the envelope's colour, with "Sent" or "Done".
/// On the button that was tapped, [over] (owner 2026-12-14): taken with
/// [gameOverlayRectOf] before the write, as the screen may change once it
/// lands.
void showTruthOrDareSentAt(
  BuildContext context, {
  required Rect over,
  required String kind,
}) {
  final l = AppLocalizations.of(context)!;
  showGameSentTick(
    context,
    over: over,
    accent: truthOrDareAccent(kind),
    rim: truthOrDarePaperColor,
    label: kind == 'dare' ? l.games_truthOrDare_done : l.games_truthOrDare_sent,
    key: const Key('tod-sent'),
  );
}
