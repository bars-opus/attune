import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/chess/chess_game.dart';
import 'package:attune/features/games/chess/domain/chess_strings.dart';
import 'package:attune/features/games/chess/presentation/state/chess_prefs.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Chess's own tab in the games' settings sheet: one switch, "Show where
/// pieces can go", drawn as the General tab's switches are.
class ChessSettings extends StatelessWidget {
  const ChessSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Consumer(
      builder:
          (context, ref, _) => GameSwitchCard(
            title: ChessStrings.showMoves(l),
            hint: ChessStrings.showMovesBody(l),
            value: ref.watch(chessShowMovesProvider),
            accent: chessTheme.primary,
            onChanged: ref.read(chessShowMovesProvider.notifier).set,
          ),
    );
  }
}
