import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chess_perft_test.dart' show perftPositions;

/// The deep counts: slow, so only with --dart-define=CHESS_DEEP=true. Each
/// prints `name depth nodes ms` -- the table the owner sees.
void main() {
  const deep = !bool.fromEnvironment('CHESS_DEEP');
  for (final (name, depth, nodes) in [
    ('start', 5, 4865609),
    ('Kiwipete', 4, 4085603),
    ('position 3', 5, 674624),
    ('position 4', 4, 422333),
    ('position 5', 4, 2103487),
    ('position 6', 4, 3894594),
  ]) {
    test(
      'perft $name depth $depth',
      () {
        final watch = Stopwatch()..start();
        final counted = chessPerft(
          ChessPosition.fromFen(perftPositions[name]!),
          depth,
        );
        // ignore: avoid_print
        print('$name $depth $counted ${watch.elapsedMilliseconds}');
        expect(counted, nodes);
      },
      skip: deep,
      timeout: const Timeout(Duration(minutes: 10)),
    );
  }
}
