import 'package:flutter_test/flutter_test.dart';
import 'package:attune/app/documentations/user_manual/data/manual_documentation_registry.dart';

void main() {
  group('DocumentationRegistry.getRelatedModuleIds', () {
    test('returns the seven games for "games"', () {
      expect(
        DocumentationRegistry.getRelatedModuleIds('games'),
        [
          'thisOrThat',
          'truthOrDare',
          'thirtySixQuestions',
          'wordHunt',
          'snakesAndLadders',
          'chess',
          'pool',
        ],
      );
    });

    test(
      'Word Hunt, Snakes and Ladders, Chess and Pool are topics, and Paint Ball is not listed while it is coming soon',
      () {
        final ids = [
          for (final module in DocumentationRegistry.getAllModules()) module.id,
        ];
        // Positive control: the topic list is read, and holds the games topic.
        expect(ids, isNotEmpty);
        expect(ids, contains('games'));
        expect(ids, contains('wordHunt'));
        expect(ids, contains('snakesAndLadders'));
        expect(ids, contains('chess'));
        expect(ids, contains('pool'));
        expect(ids, isNot(contains('paintBall')));
      },
    );

    test('returns empty for a module with no relations', () {
      expect(DocumentationRegistry.getRelatedModuleIds('healing'), isEmpty);
      expect(DocumentationRegistry.getRelatedModuleIds('truthOrDare'), isEmpty);
    });

    test('chat links to the hard-moment tools, notes and privacy', () {
      expect(
        DocumentationRegistry.getRelatedModuleIds('chat'),
        ['hardMoment', 'appreciation', 'streaks', 'privacyData'],
      );
    });

    test('returns empty for an unknown id, not a throw', () {
      expect(
        () => DocumentationRegistry.getRelatedModuleIds('not_a_real_id'),
        returnsNormally,
      );
      expect(DocumentationRegistry.getRelatedModuleIds('not_a_real_id'), isEmpty);
    });
  });
}
