import 'package:attune/features/games/pool/presentation/screens/pool_play_screen.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_cue_strip.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_step_controls.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';

/// Every pool screen a player can reach, on a small phone (320x568), a
/// compact one (360x640) and a tablet (820x1180), at text 1.0 and 1.3, as
/// Chess's fit test: nothing overflows; on the play screens the whole table
/// and the whole band are on screen with nothing scrolled at 1.0; and the
/// status sentence is never cut.
void main() {
  setUpAll(loadGameTestFonts);

  const sizes = {
    'small': Size(320, 568),
    'compact': Size(360, 640),
    'tablet': Size(820, 1180),
  };
  final screens = poolScreens();

  /// The band in play: the cue strip, or the step controls in its place.
  Finder band() =>
      find.byWidgetPredicate((w) => w is PoolCueStrip || w is PoolStepControls);

  void expectWhole(WidgetTester tester, Finder finder, Size surface) {
    expect(finder, findsOneWidget);
    final rect = tester.getRect(finder);
    final screen = Offset.zero & surface;
    expect(rect.left, greaterThanOrEqualTo(screen.left - 0.5));
    expect(rect.top, greaterThanOrEqualTo(screen.top - 0.5));
    expect(rect.right, lessThanOrEqualTo(screen.right + 0.5));
    expect(rect.bottom, lessThanOrEqualTo(screen.bottom + 0.5));
  }

  test('the list holds every screen the plan names', () {
    expect(
      screens.keys,
      containsAll([
        'invitation', 'invitation_sent', 'play_break', 'play_my_shot', //
        'play_their_shot', 'play_on_eight', 'play_on_eight_called', //
        'play_foul', 'play_step_controls', 'result_won', 'result_lost', //
        'result_draw', 'ended', 'ended_unplayed', 'not_found', //
      ]),
    );
  });

  for (final MapEntry(key: sizeName, value: size) in sizes.entries) {
    for (final textScale in [1.0, 1.3]) {
      testWidgets('every step control\'s words stay on one line on '
          '$sizeName at text $textScale', (tester) async {
        for (final name in ['play_step_controls', 'play_break']) {
          await pumpPoolScreen(
            tester,
            (
              game: screens[name]!.game,
              stored: const {'games.pool.step_controls': true},
              arrange: null,
              then: null,
            ),
            size: size,
            textScale: textScale,
          );
          final words = find.descendant(
            of: find.byType(PoolStepControls),
            matching: find.byType(RichText),
          );
          expect(words, findsWidgets);
          for (final e in words.evaluate()) {
            final paragraph = e.renderObject! as RenderParagraph;
            final text = paragraph.text.toPlainText();
            if (text.trim().isEmpty) continue; // an icon
            final line = TextPainter(
              text: paragraph.text,
              textDirection: TextDirection.ltr,
              textScaler: paragraph.textScaler,
            )..layout();
            expect(
              paragraph.size.height,
              lessThanOrEqualTo(line.height + 0.5),
              reason: '"$text" wraps',
            );
            line.dispose();
          }
        }
      });
    }
  }

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    for (final MapEntry(key: sizeName, value: size) in sizes.entries) {
      for (final textScale in [1.0, 1.3]) {
        testWidgets('$name fits $sizeName at text $textScale', (tester) async {
          await pumpPoolScreen(
            tester,
            screen,
            size: size,
            textScale: textScale,
          );
          expect(tester.takeException(), isNull, reason: 'an overflow');

          final status = find.byKey(PoolPlayScreen.sentenceKey);
          if (status.evaluate().isNotEmpty) {
            final paragraph = tester.renderObject<RenderParagraph>(
              find.descendant(of: status, matching: find.byType(RichText)),
            );
            expect(
              paragraph.didExceedMaxLines,
              isFalse,
              reason: 'the status sentence is cut',
            );
            expectWhole(tester, status, size);
          }

          // In play: the table and the band. (The result's table is a
          // picture on a page that scrolls, under its sentence.)
          final table = find.byType(PoolTableView);
          if (band().evaluate().isEmpty || textScale != 1.0) return;
          expectWhole(tester, table, size);
          expectWhole(tester, band(), size);
          expect(
            tester.getRect(band()).top,
            greaterThanOrEqualTo(tester.getRect(table).bottom),
          );
          // Nothing scrolled to get there.
          for (final e in find.byType(Scrollable).evaluate()) {
            final position = (e as StatefulElement).state as ScrollableState;
            expect(position.position.pixels, 0);
          }
        });
      }
    }
  }
}
