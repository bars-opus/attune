import 'dart:convert';
import 'dart:io';

import 'package:attune/features/games/chess/engine/chess_position.dart';
import 'package:attune/features/games/chess/engine/chess_rules.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Dart engine against the server's referee: every position and game in
/// the fixtures file chess.js wrote (supabase/functions/chess-move/fixtures)
/// must have the same legal moves, check, verdict and position key here.
/// A disagreement is a Dart engine bug unless perft says otherwise; the file
/// is never edited by hand.

const _fixturesPath = 'supabase/functions/chess-move/fixtures/positions.json';

String _verdictName(ChessVerdict verdict) => switch (verdict) {
  ChessVerdict.playing => 'playing',
  ChessVerdict.checkmate => 'checkmate',
  ChessVerdict.stalemate => 'stalemate',
  ChessVerdict.insufficientMaterial => 'insufficient_material',
};

void main() {
  final fixtures =
      jsonDecode(File(_fixturesPath).readAsStringSync())
          as Map<String, dynamic>;
  final positions =
      (fixtures['positions'] as List).cast<Map<String, dynamic>>();
  final games = (fixtures['games'] as List).cast<Map<String, dynamic>>();

  test('it was generated from the pinned library', () {
    expect(fixtures['library'], 'chess.js@1.4.0');
    expect(positions.length, greaterThanOrEqualTo(300));
    expect(games.length, 7);
  });

  test('every position agrees', () {
    final failures = <String>[];
    for (final entry in positions) {
      final name = entry['name'] as String;
      final fen = entry['fen'] as String;
      void differs(String what, Object? dart, Object? js) =>
          failures.add('$name ($fen): $what is $dart here, $js in chess.js');
      final ChessPosition position;
      try {
        position = ChessPosition.fromFen(fen);
      } on FormatException catch (e) {
        failures.add('$name ($fen): not read ($e)');
        continue;
      }
      final moves =
          chessLegalMoves(position).map((m) => m.uci).toList()..sort();
      final expected = (entry['moves'] as List).cast<String>();
      if (moves.join(' ') != expected.join(' ')) {
        differs('moves', moves, expected);
      }
      if (chessInCheck(position) != entry['inCheck']) {
        differs('check', chessInCheck(position), entry['inCheck']);
      }
      final verdict = _verdictName(chessVerdict(position));
      if (verdict != entry['verdict']) {
        differs('verdict', verdict, entry['verdict']);
      }
      final key = chessPositionKey(position);
      if (key != entry['key']) differs('key', key, entry['key']);
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  test('every game agrees', () {
    final failures = <String>[];
    for (final game in games) {
      final name = game['name'] as String;
      final ucis = (game['ucis'] as List).cast<String>();
      final keys = (game['keys'] as List).cast<String>();
      var position = ChessPosition.start;
      for (var i = 0; i < ucis.length; i++) {
        final move = chessMoveFromUci(position, ucis[i]);
        if (move == null) {
          failures.add(
            '$name ply ${i + 1} (${position.toFen()}): ${ucis[i]} refused',
          );
          break;
        }
        position = chessPlay(position, move);
        final key = chessPositionKey(position);
        if (key != keys[i]) {
          failures.add(
            '$name ply ${i + 1} (${position.toFen()}): key $key, '
            'chess.js ${keys[i]}',
          );
        }
      }
      final verdict = _verdictName(chessVerdict(position));
      if (verdict != game['finalVerdict']) {
        failures.add(
          '$name (${position.toFen()}): verdict $verdict, '
          'chess.js ${game['finalVerdict']}',
        );
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });
}
