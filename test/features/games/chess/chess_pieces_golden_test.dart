import 'dart:io';

import 'package:attune/features/games/chess/engine/chess_types.dart';
import 'package:attune/features/games/chess/presentation/widgets/chess_piece_painter.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';

/// For looking at: the twelve pieces at 34 px (close to a square on a small phone)
/// and at 60 px, each on a light and on a dark square.
void main() {
  setUpAll(loadGameTestFonts);

  testWidgets('pieces.phone', (tester) async {
    useSurface(tester, phone);
    Widget row(ChessSide side, double size) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final kind in ChessKind.values)
          for (final ground in [ChessColors.light, ChessColors.dark])
            ColoredBox(
              color: ground,
              child: ChessPieceMark(piece: ChessPiece(side, kind), size: size),
            ),
      ],
    );
    await tester.pumpWidget(
      gameHost(
        Scaffold(
          backgroundColor: GameTheme.ground,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                row(ChessSide.white, 28),
                row(ChessSide.black, 28),
                const SizedBox(height: 24),
                for (final side in ChessSide.values)
                  for (final half in [0, 1])
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final kind in ChessKind.values
                            .skip(half * 3)
                            .take(3))
                          for (final ground in [
                            ChessColors.light,
                            ChessColors.dark,
                          ])
                            ColoredBox(
                              color: ground,
                              child: ChessPieceMark(
                                piece: ChessPiece(side, kind),
                                size: 60,
                              ),
                            ),
                      ],
                    ),
              ],
            ),
          ),
        ),
        prefs: await testPrefs(),
      ),
    );
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/pieces.phone.png'),
    );
  }, skip: !Platform.isMacOS);
}
