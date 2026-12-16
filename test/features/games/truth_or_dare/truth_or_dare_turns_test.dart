import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_turns.dart';
import 'package:flutter_test/flutter_test.dart';

/// Whose turn it is, and what a round's dare columns say (the envelope
/// game, 2026-12-13): the partner who accepted plays round 1.
void main() {
  group('truthOrDareTurnPlayer', () {
    String turn(int round, {String initiator = 'a'}) => truthOrDareTurnPlayer(
      initiatorId: initiator,
      userA: 'a',
      userB: 'b',
      round: round,
    );

    test('round 1 is the acceptor\'s', () {
      expect(turn(1), 'b');
      expect(turn(1, initiator: 'b'), 'a');
    });

    test('round 2 is the initiator\'s', () {
      expect(turn(2), 'a');
      expect(turn(2, initiator: 'b'), 'b');
    });

    test('round 10 is the initiator\'s', () => expect(turn(10), 'a'));

    // A round is the other partner's from the round saved before it
    // (20270113100200): a game begun under the old order, where the
    // acceptor played round 2, gives round 3 to the initiator.
    test('the round after a saved one is the other partner\'s', () {
      String after(String? previous, int round) => truthOrDareTurnPlayer(
        initiatorId: 'a',
        userA: 'a',
        userB: 'b',
        round: round,
        previousPlayer: previous,
      );
      expect(after('b', 3), 'a');
      expect(after('a', 3), 'b');
      expect(after('a', 2), 'b');
      // Not a member, or none saved: the order.
      expect(after('x', 3), 'b');
      expect(after(null, 3), 'b');
    });
  });

  group('TruthOrDareRound dare columns', () {
    Map<String, dynamic> row({
      String type = 'dare',
      String? done,
      String? confirmed,
      String? notYet,
    }) => {
      'id': 'r1',
      'session_id': 's1',
      'round_number': 1,
      'question_id': 'q1',
      'chosen_type': type,
      'active_partner_id': 'b',
      'dare_done_at': done,
      'dare_confirmed_at': confirmed,
      'dare_not_yet_at': notYet,
    };

    test('fromJson reads the dare columns', () {
      final round = TruthOrDareRound.fromJson(
        row(
          done: '2026-12-13T10:00:00Z',
          confirmed: '2026-12-13T10:01:00Z',
          notYet: '2026-12-13T09:59:00Z',
        ),
      );
      expect(round.dareDoneAt, DateTime.parse('2026-12-13T10:00:00Z'));
      expect(round.dareConfirmedAt, DateTime.parse('2026-12-13T10:01:00Z'));
      expect(round.dareNotYetAt, DateTime.parse('2026-12-13T09:59:00Z'));
    });

    test('dareAwaitingConfirm only between Done and Yes', () {
      expect(TruthOrDareRound.fromJson(row()).dareAwaitingConfirm, isFalse);
      expect(
        TruthOrDareRound.fromJson(
          row(done: '2026-12-13T10:00:00Z'),
        ).dareAwaitingConfirm,
        isTrue,
      );
      expect(
        TruthOrDareRound.fromJson(
          row(done: '2026-12-13T10:00:00Z', confirmed: '2026-12-13T10:01:00Z'),
        ).dareAwaitingConfirm,
        isFalse,
      );
      expect(
        TruthOrDareRound.fromJson(
          row(type: 'truth', done: '2026-12-13T10:00:00Z'),
        ).dareAwaitingConfirm,
        isFalse,
      );
    });
  });
}
