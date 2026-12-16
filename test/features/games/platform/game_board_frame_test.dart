import 'package:attune/features/games/platform/feel/game_board_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The flat printed frame a board game sits in: a thin white rim, then a
/// thick black band, then the board.
void main() {
  test('the band is 3.5 % of the side, gives way on a small board, and is '
      'never under 4', () {
    expect(GameBoardFrame.thickness(400), closeTo(14, 1e-9));
    expect(GameBoardFrame.thickness(300), closeTo(9.5, 1e-9));
    expect(GameBoardFrame.thickness(285), 4);
    expect(GameBoardFrame.thickness(200), 4);
    expect(GameBoardFrame.thickness(300, minInner: 250), closeTo(10.5, 1e-9));
  });

  testWidgets('the child is the square left inside the frame', (tester) async {
    const inner = Key('inner');
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox.square(
            dimension: 320,
            child: GameBoardFrame(child: SizedBox.expand(key: inner)),
          ),
        ),
      ),
    );
    final side = 320 - 2 * GameBoardFrame.thickness(320);
    expect(tester.getSize(find.byKey(inner)), Size.square(side));
  });
}
