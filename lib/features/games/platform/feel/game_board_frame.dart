import 'dart:math' as math;

import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';

/// The flat printed frame a board game sits in, like a chess or ludo
/// board's border (owner 2026-12-14): a thin white rim, then a thick black
/// band, then the board. Lifted from Snakes and Ladders so every board game
/// shares one frame; each game keeps its own board inside it.
class GameBoardFrame extends StatelessWidget {
  const GameBoardFrame({
    super.key,
    required this.child,
    this.intro,
    this.introCurve = Curves.linear,
    this.minInner = 281,
  });

  final Widget child;

  /// A landing: the frame scales up from 0.92 and fades in along it, shaped
  /// by [introCurve]. Null, or at 1: at rest.
  final Animation<double>? intro;
  final Curve introCurve;

  /// The inner side the band gives way to keep on a small board.
  final double minInner;

  /// The white rim's width, inside the band's.
  static const double rim = 2;

  /// The whole border, rim included, on a board [side] wide: 3.5 % of it,
  /// except where room is tight: it gives way before the inside drops under
  /// [minInner]. Never under 4.
  static double thickness(double side, {double minInner = 281}) =>
      math.max(4.0, math.min(side * 0.035, (side - minInner) / 2));

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth, constraints.maxHeight);
        final band = thickness(side, minInner: minInner);
        // One shape of tree at rest and landing: at rest both transitions
        // are whole.
        final landing = (intro ?? kAlwaysCompleteAnimation).drive(
          CurveTween(curve: introCurve),
        );
        return Center(
          child: SizedBox.square(
            dimension: side,
            child: FadeTransition(
              opacity: landing,
              child: ScaleTransition(
                scale: landing.drive(Tween(begin: 0.92, end: 1.0)),
                child: ColoredBox(
                  color: GameTheme.tile,
                  child: Padding(
                    padding: const EdgeInsets.all(rim),
                    child: ColoredBox(
                      color: GameTheme.tileInk,
                      child: Padding(
                        padding: EdgeInsets.all(band - rim),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
