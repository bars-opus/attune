// Pictures of Pool's play screens, for looking at (Task 29).
//
//   flutter test --update-goldens test/features/games/pool/pool_golden_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:attune/features/games/pool/presentation/widgets/pool_table_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';

/// My shot, aiming with the loupe, ball in hand on the break, on the 8 with
/// a called pocket, a foul line, the step controls and the result, each on
/// a phone and on a small phone (320x568). Each is also written to
/// `build/pool/screen_<name>_<size>.png`.
void main() {
  setUpAll(loadGameTestFonts);

  const sizes = {'phone': phone, 'small': Size(320, 568)};
  final screens = poolScreens();

  /// The screen to draw, and what is done on it before the picture.
  final pictures =
      <String, (String, Future<void> Function(WidgetTester tester)?)>{
        'my_shot': ('play_my_shot', null),
        'aiming': ('play_my_shot', _holdAim),
        'break_in_hand': ('play_break', null),
        'on_eight_called': ('play_on_eight_called', null),
        'foul': ('play_foul', null),
        'step_controls': ('play_step_controls', null),
        'result': ('result_won', null),
      };

  for (final MapEntry(key: picture, value: (screen, act)) in pictures.entries) {
    for (final MapEntry(key: sizeName, value: size) in sizes.entries) {
      testWidgets('$picture on a $sizeName', (tester) async {
        await pumpPoolScreen(tester, screens[screen]!, size: size);
        TestGesture? held;
        if (act != null) {
          await act(tester);
        }
        if (act == _holdAim) held = _held;
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/screen_${picture}_$sizeName.png'),
        );
        await _save(tester, size, 'screen_${picture}_$sizeName.png');
        await held?.up();
        await tester.pumpAndSettle();
      }, skip: !Platform.isMacOS);
    }
  }
}

TestGesture? _held;

/// A finger down on the table and turning the aim: the loupe shows.
Future<void> _holdAim(WidgetTester tester) async {
  final table = tester.getRect(find.byType(PoolTableView));
  final gesture = await tester.startGesture(
    table.center + Offset(table.width * 0.2, -table.height * 0.15),
  );
  await tester.pump(const Duration(milliseconds: 50));
  await gesture.moveBy(const Offset(-30, -10));
  await tester.pump(const Duration(milliseconds: 50));
  await gesture.moveBy(const Offset(-20, -5));
  await tester.pump(const Duration(milliseconds: 50));
  _held = gesture;
}

/// The screen as drawn, to `build/pool/`.
Future<void> _save(WidgetTester tester, Size size, String name) async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/pool/$name');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(data!.buffer.asUint8List());
    expect(file.lengthSync(), greaterThan(4096));
  });
}
