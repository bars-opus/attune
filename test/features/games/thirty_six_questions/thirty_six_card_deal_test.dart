import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';

/// The question laid down (owner 2026-12-14): 36 Questions' own deal, slow
/// and quiet, like a letter set on the table. No bounce.
void main() {
  setUpAll(loadGameTestFonts);

  Future<void> pumpCard(WidgetTester tester, {bool reduce = false}) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(24),
            child: ThirtySixLaidDown(
              child: ThirtySixQuestionCard(
                question: 'Would you like to be famous?',
              ),
            ),
          ),
        ),
        prefs: await testPrefs(),
        reduceMotion: reduce,
      ),
    );
  }

  double opacity(WidgetTester tester) =>
      tester
          .widget<Opacity>(find.byKey(const Key('thirty-six-laid-down')))
          .opacity;
  Matrix4 transform(WidgetTester tester) =>
      tester
          .widget<Transform>(find.byKey(const Key('thirty-six-laid-down-move')))
          .transform;

  testWidgets('the card comes in from a little below, turned a touch, and '
      'settles flat and still', (tester) async {
    await pumpCard(tester);
    expect(opacity(tester), lessThan(0.2));
    final start = transform(tester);
    expect(start.getTranslation().y, greaterThan(10));

    await tester.pump(ThirtySixLaidDown.length ~/ 2);
    expect(opacity(tester), greaterThan(0.5));
    expect(
      transform(tester).getTranslation().y,
      lessThan(start.getTranslation().y),
    );

    await tester.pumpAndSettle();
    expect(opacity(tester), 1);
    expect(transform(tester).isIdentity(), isTrue);
  });

  testWidgets('it never overshoots: the card only ever moves up into place', (
    tester,
  ) async {
    await pumpCard(tester);
    var last = transform(tester).getTranslation().y;
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      final y = transform(tester).getTranslation().y;
      expect(y, greaterThanOrEqualTo(-0.01));
      expect(y, lessThanOrEqualTo(last + 0.01));
      last = y;
    }
  });

  testWidgets('it is slower than the other games\' deals', (tester) async {
    expect(
      ThirtySixLaidDown.length,
      greaterThanOrEqualTo(const Duration(milliseconds: 600)),
    );
  });

  testWidgets('under reduce motion the card is simply there', (tester) async {
    await pumpCard(tester, reduce: true);
    expect(opacity(tester), 1);
    expect(transform(tester).isIdentity(), isTrue);
  });
}
