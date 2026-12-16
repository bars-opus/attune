// Pictures of the lab, for the feel gate on paper: a full break replaying
// (about 0 s, 0.5 s, 1.5 s and the end), and one aim ready to shoot.
//
//   flutter test --update-goldens test/features/games/pool/pool_lab_golden_test.dart
import 'dart:io';

import 'package:attune/features/games/pool/lab/pool_lab_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'pool_lab_test.dart' show playOut, pumpLab, tapLab;

void main() {
  setUpAll(loadGameTestFonts);

  testWidgets('a break, replaying', (tester) async {
    final lab = await pumpLab(tester);
    await tapLab(tester, PoolLabScreen.scenarioKey('break'));
    await tester.pump();
    await tapLab(tester, PoolLabScreen.shootKey);
    // The shot is simulated, then the replay starts on the next frame.
    await tester.pump();
    await tester.pump();
    expect(lab.table.playing, isTrue);
    final screen = find.byType(PoolLabScreen);
    await expectLater(
      screen,
      matchesGoldenFile('goldens/lab_break_0000ms.png'),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(
      screen,
      matchesGoldenFile('goldens/lab_break_0500ms.png'),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    await expectLater(
      screen,
      matchesGoldenFile('goldens/lab_break_1500ms.png'),
    );
    await playOut(tester, lab);
    expect(lab.table.playing, isFalse);
    lab.clearFrameTimes();
    await tester.pump();
    await expectLater(screen, matchesGoldenFile('goldens/lab_break_end.png'));
  }, skip: !Platform.isMacOS);

  testWidgets('an aim, ready to shoot', (tester) async {
    final lab = await pumpLab(tester);
    await tapLab(tester, PoolLabScreen.scenarioKey('straight_in_medium'));
    await tester.pump();
    // Aimed a touch thin of straight, drawn back to 40%, with follow and
    // a little left side: the ghost, the lines, the cue and the spin.
    lab.aimAt(1, 0.93, power: 0.4, spinA: -150, spinB: 300);
    await tester.pump();
    await tester.ensureVisible(find.byKey(PoolLabScreen.shootKey));
    await tester.pump();
    await expectLater(
      find.byType(PoolLabScreen),
      matchesGoldenFile('goldens/lab_aim.png'),
    );
  }, skip: !Platform.isMacOS);
}
