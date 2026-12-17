import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/features/games/platform/feel/game_music.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_back.dart';
import 'package:attune/features/games/platform/shell/game_backdrop.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_content_width.dart';
import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:flutter/material.dart';

/// The frame every game is played in.
///
/// One header for all of them: back on the left, a small subtitle over a
/// bold title, settings on the right. The game supplies the middle and,
/// optionally, a row of round actions under it.
class GameScaffold extends StatelessWidget {
  const GameScaffold({
    super.key,
    required this.theme,
    required this.title,
    required this.body,
    this.subtitle,
    this.onBack,
    this.onSettings,
    this.bottom,
    this.actions = const [],
    this.maxContentWidth = ContentWidth.form,
  });

  final GameTheme theme;
  final String title;
  final String? subtitle;
  final Widget body;
  final VoidCallback? onBack;

  /// Null hides the gear.
  final VoidCallback? onSettings;

  /// Pinned under the body, in the same column, above [actions]: a game's
  /// lock-in button, say, which must not scroll away with the board.
  final Widget? bottom;

  /// Round buttons under the body, such as Hint and Undo.
  final List<Widget> actions;

  /// The body is capped to this on a tablet and centred.
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    // Every game screen holds the games' music while it is up (owner
    // 2026-12-13): the same track for every game.
    return GameMusicHold(child: _screen(context));
  }

  Widget _screen(BuildContext context) {
    return Scaffold(
      backgroundColor: GameTheme.ground,
      body: GameBackdrop(
        theme: theme,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    GameRoundButton(
                      icon: circleBackIcon(context),
                      semanticLabel: GameText.back(AppLocalizations.of(context)!),
                      onTap: onBack ?? () => leaveGameScreen(context),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (subtitle != null)
                              Text(
                                subtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                // Solid and bold: the header sits on the
                                // game's colour, where thin or translucent
                                // white is hard to read.
                                style: const TextStyle(
                                  color: GameTheme.onGround,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            Semantics(
                              header: true,
                              // One line, always: a title too long for its
                              // space is drawn smaller, never wrapped or
                              // cut. One that fits is laid out across the
                              // whole space, as it always was, so it is
                              // drawn exactly where and as it was.
                              child: LayoutBuilder(
                                builder:
                                    (context, space) => FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minWidth: space.maxWidth,
                                        ),
                                        // As wide as the space, or as the
                                        // title on one line where that is
                                        // wider.
                                        child: IntrinsicWidth(
                                          child: Text(
                                            title,
                                            maxLines: 1,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              color: GameTheme.onGround,
                                              fontSize: 20,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (onSettings != null)
                      GameRoundButton(
                        icon: Icons.settings_rounded,
                        semanticLabel: GameText.settings(AppLocalizations.of(context)!),
                        onTap: onSettings,
                      )
                    else
                      const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: GameContentWidth(maxWidth: maxContentWidth, child: body),
              ),
              if (bottom != null)
                GameContentWidth(maxWidth: maxContentWidth, child: bottom!),
              if (actions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      for (final action in actions)
                        Padding(
                          padding: const EdgeInsets.only(left: 16),
                          child: action,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
