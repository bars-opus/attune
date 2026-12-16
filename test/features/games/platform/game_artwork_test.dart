import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_artwork.dart';
import 'package:attune/features/games/presentation/widgets/game_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/demo_game.dart';

GameDefinition _withArt({
  GameArtworkBuilder? artworkBuilder,
  GameHeroBuilder? heroBuilder,
  GameAvailability availability = GameAvailability.launch,
}) {
  final demo = demoGame(availability: availability);
  return GameDefinition(
    gameType: demo.gameType,
    title: demo.title,
    collectionLabel: demo.collectionLabel,
    tagline: demo.tagline,
    theme: demo.theme,
    icon: demo.icon,
    heroBuilder:
        heroBuilder ??
        (context, theme) =>
            const SizedBox(key: ValueKey('hero-sample'), width: 40, height: 40),
    artworkBuilder: artworkBuilder,
    availability: availability,
  );
}

Future<void> _pump(
  WidgetTester tester,
  Widget artwork, {
  bool reduceMotion = false,
}) async {
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: SizedBox(width: 200, height: 300, child: artwork)),
      ),
    ),
  );
}

void main() {
  testWidgets('uses artworkBuilder when set', (tester) async {
    final definition = _withArt(
      artworkBuilder:
          (context, theme, {required animate}) =>
              const SizedBox.expand(key: ValueKey('drawn-scene')),
    );
    await _pump(tester, GameArtwork(definition: definition));

    expect(find.byKey(const ValueKey('drawn-scene')), findsOneWidget);
    // The scene fills the box it is given.
    expect(
      tester.getSize(find.byKey(const ValueKey('drawn-scene'))),
      const Size(200, 300),
    );
    // Not the placeholder as well.
    expect(find.byKey(const ValueKey('hero-sample')), findsNothing);
  });

  testWidgets('falls back to the hero sample', (tester) async {
    await _pump(tester, GameArtwork(definition: _withArt()));

    expect(find.byKey(const ValueKey('hero-sample')), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('hero-sample')),
        matching: find.byType(FittedBox),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a hero larger than the box is scaled down to fit', (
    tester,
  ) async {
    final definition = _withArt(
      heroBuilder:
          (context, theme) => const SizedBox(
            key: ValueKey('hero-sample'),
            width: 600,
            height: 600,
          ),
    );
    await _pump(tester, GameArtwork(definition: definition));

    final rect = tester.getRect(find.byKey(const ValueKey('hero-sample')));
    final box = tester.getRect(find.byType(GameArtwork));
    expect(box.contains(rect.topLeft), isTrue);
    expect(box.contains(rect.bottomRight), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a placeholder height keeps the sample to the top of the box', (
    tester,
  ) async {
    await _pump(
      tester,
      GameArtwork(definition: _withArt(), placeholderHeight: 100),
    );
    final box = tester.getRect(find.byType(GameArtwork));
    final hero = tester.getRect(find.byKey(const ValueKey('hero-sample')));
    expect(hero.bottom, lessThanOrEqualTo(box.top + 100));
    expect(hero.center.dx, closeTo(box.center.dx, 0.5));

    // A drawn scene still fills the whole box.
    final scene = _withArt(
      artworkBuilder:
          (context, theme, {required animate}) =>
              const SizedBox.expand(key: ValueKey('drawn-scene')),
    );
    await _pump(tester, GameArtwork(definition: scene, placeholderHeight: 100));
    expect(
      tester.getSize(find.byKey(const ValueKey('drawn-scene'))),
      const Size(200, 300),
    );
  });

  testWidgets('the gradient runs from the game\'s colour to its deep', (
    tester,
  ) async {
    final definition = _withArt();
    await _pump(tester, GameArtwork(definition: definition));

    final box = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('game-artwork-gradient')),
    );
    final gradient =
        (box.decoration as BoxDecoration).gradient! as LinearGradient;
    expect(gradient.colors, [definition.theme.primary, definition.theme.deep]);
  });

  testWidgets('coming soon and unknown games show the icon', (tester) async {
    // A game this build does not know: grey, its glyph.
    await _pump(
      tester,
      const GameArtwork(definition: null, gameType: 'mirror'),
    );
    expect(find.byIcon(gameGlyphFor('mirror')), findsOneWidget);
    final box = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('game-artwork-gradient')),
    );
    final gradient =
        (box.decoration as BoxDecoration).gradient! as LinearGradient;
    expect(gradient.colors.first, GameColors.comingSoon);
    // About 40% of the shorter side, white at 0.9.
    final icon = tester.widget<Icon>(find.byIcon(gameGlyphFor('mirror')));
    expect(icon.size, closeTo(200 * 0.4, 1));
    expect(icon.color, GameTheme.onGround.withValues(alpha: 0.9));

    // A coming-soon game, whose hero is empty: its own icon.
    final soon = _withArt(
      heroBuilder: (context, theme) => const SizedBox.shrink(),
      availability: GameAvailability.comingSoon,
    );
    await _pump(tester, GameArtwork(definition: soon));
    expect(find.byIcon(soon.icon), findsOneWidget);
  });

  testWidgets('passes animate false under reduce motion', (tester) async {
    final seen = <bool>[];
    final definition = _withArt(
      artworkBuilder: (context, theme, {required animate}) {
        seen.add(animate);
        return const SizedBox.expand();
      },
    );

    // The control: with motion on, the scene may move.
    await _pump(tester, GameArtwork(definition: definition));
    expect(seen.last, isTrue);

    await _pump(
      tester,
      GameArtwork(definition: definition),
      reduceMotion: true,
    );
    expect(seen.last, isFalse);

    // And a caller may still it, as a thumbnail does.
    await _pump(tester, GameArtwork(definition: definition, animate: false));
    expect(seen.last, isFalse);
  });

  testWidgets('is excluded from semantics', (tester) async {
    final handle = tester.ensureSemantics();
    final definition = _withArt(
      artworkBuilder:
          (context, theme, {required animate}) =>
              Semantics(label: 'scene words', child: const SizedBox.expand()),
    );
    await _pump(tester, GameArtwork(definition: definition));

    expect(find.bySemanticsLabel('scene words'), findsNothing);
    // The control: the same scene outside the artwork is announced.
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Semantics(label: 'scene words', child: const SizedBox.expand()),
      ),
    );
    expect(find.bySemanticsLabel('scene words'), findsOneWidget);
    handle.dispose();
  });
}
