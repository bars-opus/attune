import 'dart:async';

import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/presentation/providers/game_card_provider.dart';
import 'package:attune/features/games/presentation/providers/game_partner_name_provider.dart';
import 'package:attune/features/games/presentation/providers/games_hub_providers.dart'
    as hub;
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/this_or_that_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../platform/support/game_test_support.dart';
import '../platform/support/route_recorder.dart';
import 'support/this_or_that_fakes.dart';

void main() {
  testWidgets('the hero words can be read on their tiles', (tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        Builder(
          builder:
              (context) => Center(
                child: thisOrThatGame.heroBuilder(context, thisOrThatTheme),
              ),
        ),
        prefs: await testPrefs(),
      ),
    );

    // The two tiles wear the game's two accents, THIS then THAT.
    final tiles = tester.widgetList<GameTile>(find.byType(GameTile)).toList();
    expect(tiles, hasLength(2));
    expect(tiles.map((tile) => tile.color), [
      const Color(0xFFFF8A76),
      const Color(0xFF8DA7FF),
    ]);

    for (final (word, face) in [
      ('THIS', tiles[0].color),
      ('THAT', tiles[1].color),
    ]) {
      // The ink as drawn: the word's own style merged over the tile's.
      final paragraph = tester.widget<RichText>(
        find.descendant(
          of: find.byType(GameTile),
          matching: find.byWidgetPredicate(
            (w) => w is RichText && w.text.toPlainText() == word,
          ),
        ),
      );
      final ink = paragraph.text.style!.color!;
      expect(contrast(ink, face), greaterThanOrEqualTo(4.5), reason: word);
    }
    // The control: the default tile face is not what is being measured.
    expect(tiles.first.color, isNot(GameTheme.tile));
  });
  group('the landing page with its five tones', () {
    setUpAll(loadGameTestFonts);

    const tones = [
      '1. Connecting',
      '2. Romantic',
      '3. Playful',
      '4. Spicy',
      '5. Intimate',
    ];

    for (final surface in const [Size(320, 568), Size(360, 640)]) {
      for (final MapEntry(key: themeName, value: theme) in fitThemes.entries) {
        testWidgets('fits a ${surface.width.toInt()}x'
            '${surface.height.toInt()} phone, every tone row whole'
            '${fitThemeSuffix(themeName, theme)}', (tester) async {
          expect(fitThemes, isNotEmpty);
          useSurface(tester, surface);
          final repository = MockThisOrThatRepository();
          final events = StreamController<void>();
          addTearDown(events.close);
          await tester.pumpWidget(
            gameRouterHost(
              // The landing page's scene stands still, so pumpAndSettle
              // settles.
              reduceMotion: true,
              home: const GameLandingPage(gameType: 'this_or_that'),
              prefs: await testPrefs(),
              theme: theme,
              overrides: [
                thisOrThatRepositoryProvider.overrideWithValue(repository),
                currentUserIdProvider.overrideWithValue('user-a'),
                currentRelationshipIdProvider.overrideWith(
                  (ref) async => 'rel-1',
                ),
                hub.currentUserIdProvider.overrideWithValue('user-a'),
                // No game yet: the page offers Play and the five tones.
                activeThisOrThatSessionProvider.overrideWith(
                  (ref) async => null,
                ),
                hub.recentGamesProvider.overrideWith((ref) async => const []),
                hub.gameSessionEventsProvider.overrideWith(
                  (ref) => events.stream,
                ),
                gameCardProvider.overrideWith(
                  (ref, id) => Stream.value(null),
                ),
                gamePartnerNameProvider.overrideWith(
                  (ref) async => 'Bartholomew-James',
                ),
                relationshipMembersProvider.overrideWith(
                  (ref, id) async => (userA: 'user-a', userB: 'user-b'),
                ),
                sessionRoundsProvider.overrideWith((ref, id) async => const []),
              ],
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // The page scrolls, which hides a vertical overflow from
          // takeException: each row is measured where it is drawn.
          final scrollable = find.byType(Scrollable).first;
          final measured = <String>[];
          for (final tone in tones) {
            await tester.scrollUntilVisible(
              find.text(tone),
              100,
              scrollable: scrollable,
            );
            await tester.pumpAndSettle();
            final rect = tester.getRect(find.text(tone));
            expect(rect.left, greaterThanOrEqualTo(0), reason: tone);
            expect(rect.right, lessThanOrEqualTo(surface.width), reason: tone);
            expect(rect.top, greaterThanOrEqualTo(0), reason: tone);
            expect(
              rect.bottom,
              lessThanOrEqualTo(surface.height),
              reason: tone,
            );
            // One line: the label is not wrapped or cut.
            final paragraph = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: find.text(tone),
                matching: find.byType(RichText),
              ),
            );
            expect(paragraph.didExceedMaxLines, isFalse, reason: tone);
            measured.add(tone);
          }
          // Each row was found and measured, Connecting first and Intimate
          // last (the list builds lazily, so the first has scrolled away).
          expect(measured, tones);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
