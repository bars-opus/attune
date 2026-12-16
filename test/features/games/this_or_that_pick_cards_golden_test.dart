import 'dart:io';

import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_pick_cards.dart';
import 'package:attune/features/games/this_or_that/this_or_that_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'platform/support/game_test_support.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// Rendered and LOOKED AT, not merely diffed.
///
/// Paint Ball's lesson, learned the expensive way: it passed every test
/// and still did not read as something worth opening. These frames exist
/// to be opened.
void main() {
  // Real fonts, once for the file, so the frames show words rather than
  // the test font's blocks.
  setUpAll(loadGameTestFonts);

  // Text is drawn slightly differently on each operating system; these
  // are compared where they are made.
  final comparedHere = Platform.isMacOS;

  /// Pin the view to a phone.
  ///
  /// The golden surface defaults to 800x600 LANDSCAPE while the design
  /// size is 375x812 portrait. Judging a card's proportions against that
  /// is judging a different card -- the mistake that cost three figure
  /// redesigns on the Paint Ball work before it was caught.
  void onPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  // On the game's own colour, as on its screen: the question is white.
  Widget host(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder:
          (context, _) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
            theme: ThemeData(fontFamily: 'Roboto'),
            home: Scaffold(
              backgroundColor: thisOrThatTheme.deep,
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: child,
                ),
              ),
            ),
          ),
    );
  }

  ThisOrThatPickCards cards(String? picked) => ThisOrThatPickCards(
    questionText: 'Are you an early bird or a night owl?',
    optionA: 'Early morning',
    optionB: 'Late night',
    emojiA: '🌅',
    emojiB: '🌙',
    picked: picked,
    onPick: (_) {},
  );

  for (final (name, picked, file) in [
    ('the question and its two cards, before a choice', null, 'question'),
    ('THIS picked', 'a', 'this'),
    ('THAT picked', 'b', 'that'),
  ]) {
    testWidgets(name, (tester) async {
      onPhone(tester);
      await tester.pumpWidget(host(cards(picked)));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/this_or_that_$file.png'),
      );
    }, skip: !comparedHere);
  }
}
