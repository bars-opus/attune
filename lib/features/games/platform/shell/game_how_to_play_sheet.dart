import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_material_theme.dart';
import 'package:flutter/material.dart';

/// Shows a game's rules, a numbered sentence each.
Future<void> showGameHowToPlay(
  BuildContext context, {
  required GameDefinition definition,
}) => showGameInfoSheet(
  context,
  theme: definition.theme,
  child: GameHowToPlaySheet(definition: definition),
);

/// Shows [child] -- a [GameInfoSheet] -- as a game's sheet, in [theme]'s
/// dark theme: How to play's, and any other sheet that explains the game.
Future<void> showGameInfoSheet(
  BuildContext context, {
  required GameTheme theme,
  required Widget child,
}) {
  // Built once, from where it is opened: the builder below runs again on
  // every rebuild of the sheet, by which time that context may be gone.
  final gameTheme = gameMaterialTheme(context, theme);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: GameTheme.ground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    // The game's dark theme is applied here rather than inherited: a screen
    // opens this from its own context, which sits above its GameBackdrop.
    builder: (_) => Theme(data: gameTheme, child: child),
  );
}

class GameHowToPlaySheet extends StatelessWidget {
  const GameHowToPlaySheet({super.key, required this.definition});

  final GameDefinition definition;

  @override
  Widget build(BuildContext context) {
    final rules = definition.howToPlayIn(AppLocalizations.of(context)!);

    return GameInfoSheet(
      title: GameText.howToPlay(AppLocalizations.of(context)!),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < rules.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${i + 1}. ${rules[i]}',
                style: const TextStyle(fontSize: 16, height: 1.35),
              ),
            ),
        ],
      ),
    );
  }
}

/// A sheet that explains a game: a heading, [child] scrolling under it,
/// and Got it.
class GameInfoSheet extends StatelessWidget {
  const GameInfoSheet({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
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
                    title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Flexible(child: SingleChildScrollView(child: child)),
                const SizedBox(height: 8),
                GamePrimaryButton(
                  label: GameText.gotIt(AppLocalizations.of(context)!),
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
