import 'package:attune/features/games/platform/game_definition.dart';
import 'package:attune/features/games/platform/game_destinations.dart';
import 'package:attune/features/games/platform/game_registry.dart';
import 'package:attune/features/games/platform/games_catalogue.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/demo_game.dart';

void main() {
  test('a game is found by its database type', () {
    final registry = GameRegistry([
      demoGame(gameType: 'this_or_that'),
      demoGame(gameType: 'word_hunt'),
    ]);

    expect(registry.byType('word_hunt')?.gameType, 'word_hunt');
  });

  test('a type this build does not know is null, not a crash', () {
    // A game type can reach the database before the app is updated.
    final registry = GameRegistry([demoGame()]);

    expect(registry.byType('not_a_game'), isNull);
    expect(registry.byType(null), isNull);
  });

  test('two games cannot share a type', () {
    // The second would shadow the first and make it unreachable.
    expect(
      () => GameRegistry([
        demoGame(gameType: 'same'),
        demoGame(gameType: 'same'),
      ]),
      throwsArgumentError,
    );
  });

  test('every game is either playable or coming soon, never both', () {
    final registry = GameRegistry([
      demoGame(gameType: 'a'),
      demoGame(gameType: 'b', availability: GameAvailability.comingSoon),
      demoGame(gameType: 'c'),
    ]);

    expect(registry.launch.map((g) => g.gameType), ['a', 'c']);
    expect(registry.comingSoon.map((g) => g.gameType), ['b']);
    expect(
      registry.launch.length + registry.comingSoon.length,
      registry.all.length,
    );
  });

  test('games keep the order they were listed in', () {
    final registry = GameRegistry([
      demoGame(gameType: 'z'),
      demoGame(gameType: 'a'),
      demoGame(gameType: 'm'),
    ]);

    expect(registry.all.map((g) => g.gameType), ['z', 'a', 'm']);
  });

  test('every destination is a registered game, a prototype, or has no '
      'screens', () {
    // Stands in for the old picker sheet's "every launchable destination is
    // reachable from the catalogue": a destination added to the enum with no
    // game behind it is a chat card or a push that opens nothing, with no
    // compile error. The hub lists the registry, so a game is reachable when
    // the registry has it and something opens it.
    const prototypes = {
      ChatGameDestination.dotsAndBoxesPrototype,
      ChatGameDestination.constellationPrototype,
    };
    final registry = GameRegistry(gameCatalogue);
    final checked = <ChatGameDestination>[];

    expect(ChatGameDestination.values, isNotEmpty);
    for (final destination in ChatGameDestination.values) {
      if (prototypes.contains(destination)) continue;
      if (destination == ChatGameDestination.neverHaveIEver) {
        // Listed, coming soon, and with nothing to open: no screens at all.
        expect(chatGameTypeForDestination(destination), isNull);
        final definition = registry.byType('never_have_i_ever');
        expect(definition, isNotNull);
        expect(definition!.availability, GameAvailability.comingSoon);
        expect(definition.controller, isNull);
        continue;
      }
      final gameType = chatGameTypeForDestination(destination);
      expect(gameType, isNotNull, reason: '$destination has no game type');
      final definition = registry.byType(gameType);
      expect(
        definition,
        isNotNull,
        reason: '$destination ($gameType) is not a registered game',
      );
      expect(
        definition!.controller,
        isNotNull,
        reason: '$destination ($gameType) is listed but nothing opens it',
      );
      checked.add(destination);
    }
    // The control: the loop reached the games, not only the exceptions.
    expect(checked, hasLength(ChatGameDestination.values.length - 3));
  });
}
