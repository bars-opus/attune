import 'dart:math' as math;

import 'package:attune/core/ui/motion/reduce_motion.dart';
import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/presentation/widgets/game_icon.dart';
import 'package:attune/core/widgets/pull_to_grow.dart';
import 'package:attune/features/games/platform/shell/game_art_kit.dart';
import 'package:flutter/material.dart';

/// A game's artwork, filling the box it is given: the hub's cards, the
/// Continue thumbnails, More games and the top of the landing page all draw
/// it through here.
///
/// The game's gradient (its colour at the top down to its deep), and over it
/// the game's [GameDefinition.artworkBuilder] scene. Until a game has one, a
/// placeholder: its hero sample, centred and scaled down to fit, or, for a
/// game with an empty hero (coming soon) or one this build does not know,
/// its icon drawn large.
///
/// Decorative only: nothing inside is announced. The card or page around it
/// says what it is.
class GameArtwork extends StatelessWidget {
  const GameArtwork({
    super.key,
    required this.definition,
    this.gameType,
    this.animate = true,
    this.borderRadius = BorderRadius.zero,
    this.placeholderHeight,
    this.placeholderInsets = EdgeInsets.zero,
    this.pullScroll,
    this.placeholderScale = 1,
    this.flat = false,
    this.sceneShift = 0,
  });

  /// Moves a drawn scene's subject this far down its box; the gradient and
  /// the scene's grid still fill the whole box. A page whose panel comes up
  /// a long way below the subject brings the subject down to it (the
  /// invite, owner 2026-12-13). Zero everywhere else.
  final double sceneShift;

  /// The game's colour alone, without the fade to dark: for the small
  /// icons, which carry no words over them (owner 2026-12-11). The big
  /// cards keep the fade, for the names written on it.
  final bool flat;

  /// Draws the placeholder smaller than the size it fits (a card that wants
  /// room around its sample). A drawn scene is never scaled.
  final double placeholderScale;

  /// The page's scroll, on a page whose artwork stretches when pulled down
  /// at the top: the placeholder grows with the pull, like the hearts on
  /// the days-together page. Null: it never grows.
  final ScrollController? pullScroll;

  /// Null for a game this build does not know: grey, with [gameType]'s
  /// glyph.
  final GameDefinition? definition;

  /// Names the glyph when [definition] is null.
  final String? gameType;

  /// Whether the scene may move. Forced off under Reduce Motion.
  final bool animate;

  final BorderRadius borderRadius;

  /// Keeps the placeholder (not a drawn scene) to the top this many pixels
  /// of the box: a card whose words sit on a fade over the bottom keeps its
  /// sample clear of them. Null centres it in the whole box. A drawn scene
  /// always fills the box, and is made to sit behind the fade.
  final double? placeholderHeight;

  /// Keeps the placeholder in from the box's sides: a card that draws its
  /// art wider than itself, to shift it, keeps its sample inside the card.
  final EdgeInsets placeholderInsets;

  @override
  Widget build(BuildContext context) {
    final definition = this.definition;
    final theme =
        definition?.theme ?? const GameTheme(primary: GameColors.comingSoon);
    final moving = animate && !reduceMotionOf(context);

    final art = DecoratedBox(
      key: const ValueKey('game-artwork-gradient'),
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [theme.primary, flat ? theme.primary : theme.deep],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scene = definition?.artworkBuilder;
          if (scene != null) {
            final drawn = SizedBox.expand(
              child: scene(context, theme, animate: moving),
            );
            return sceneShift == 0
                ? drawn
                : GameArtFocusShift(shift: sceneShift, child: drawn);
          }
          return Padding(
            padding: placeholderInsets,
            child: LayoutBuilder(
              builder: (context, area) {
                final height = placeholderHeight;
                if (height == null || !area.hasBoundedHeight) {
                  return _placeholder(context, definition, theme, area);
                }
                final top = BoxConstraints.tightFor(
                  width: area.maxWidth,
                  height: math.min(height, area.maxHeight),
                );
                return Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: top.maxWidth,
                    height: top.maxHeight,
                    child: _placeholder(context, definition, theme, top),
                  ),
                );
              },
            ),
          );
        },
      ),
    );

    return ExcludeSemantics(
      child: SizedBox.expand(
        child:
            borderRadius == BorderRadius.zero
                ? art
                : ClipRRect(borderRadius: borderRadius, child: art),
      ),
    );
  }

  Widget _placeholder(
    BuildContext context,
    GameDefinition? definition,
    GameTheme theme,
    BoxConstraints constraints,
  ) {
    final shorter = _shorterSide(constraints);
    final hero = definition?.heroBuilder(context, theme);
    if (definition == null || hero == null || _isEmpty(hero)) {
      return Center(
        child: PullToGrow(
          scroll: pullScroll,
          alignment: Alignment.center,
          child: Icon(
            definition?.icon ?? gameGlyphFor(gameType ?? ''),
            size: shorter * 0.4 * placeholderScale,
            color: GameTheme.onGround.withValues(alpha: 0.9),
          ),
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.all(shorter * 0.1),
      child: Center(
        child: PullToGrow(
          scroll: pullScroll,
          alignment: Alignment.center,
          child: Transform.scale(
            scale: placeholderScale,
            child: FittedBox(fit: BoxFit.scaleDown, child: hero),
          ),
        ),
      ),
    );
  }

  static double _shorterSide(BoxConstraints constraints) {
    final width = constraints.hasBoundedWidth ? constraints.maxWidth : null;
    final height = constraints.hasBoundedHeight ? constraints.maxHeight : null;
    if (width != null && height != null) return math.min(width, height);
    return width ?? height ?? 64;
  }

  /// A coming-soon game's hero: a box with nothing in it.
  static bool _isEmpty(Widget hero) =>
      hero is SizedBox &&
      hero.child == null &&
      (hero.width ?? 0) == 0 &&
      (hero.height ?? 0) == 0;
}
