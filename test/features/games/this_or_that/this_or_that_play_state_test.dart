import 'package:attune/features/games/this_or_that/data/models/this_or_that_play_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads counts, lock-ins and the reveal seen', () {
    final state = ThisOrThatPlayState.fromJson(const {
      'my_answered_count': 4,
      'partner_answered_count': 10,
      'my_locked_at': null,
      'partner_locked_at': '2026-12-13T10:00:00Z',
      'my_reveal_seen_at': null,
    });

    expect(state.myAnsweredCount, 4);
    expect(state.partnerAnsweredCount, 10);
    expect(state.iLockedIn, isFalse);
    expect(state.partnerLockedIn, isTrue);
    expect(state.partnerLockedAt, DateTime.utc(2026, 12, 13, 10));
    expect(state.revealSeen, isFalse);
  });

  test('missing counts read as nothing answered', () {
    final state = ThisOrThatPlayState.fromJson(const {
      'my_locked_at': '2026-12-13T09:00:00Z',
      'my_reveal_seen_at': '2026-12-13T11:00:00Z',
    });

    expect(state.myAnsweredCount, 0);
    expect(state.partnerAnsweredCount, 0);
    expect(state.iLockedIn, isTrue);
    expect(state.partnerLockedIn, isFalse);
    expect(state.revealSeen, isTrue);
  });
}
