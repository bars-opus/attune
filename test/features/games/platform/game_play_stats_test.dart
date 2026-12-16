import 'package:attune/features/games/platform/game_play_stats.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _row({
  required String status,
  String? startedAt,
  String? completedAt,
  String? abandonedAt,
  List<String> hiddenBy = const [],
}) => {
  'status': status,
  'started_at': startedAt,
  'completed_at': completedAt,
  'abandoned_at': abandonedAt,
  'hidden_by_user_ids': hiddenBy,
  'created_at': '2026-11-01T10:00:00Z',
  'total_rounds_completed': 0,
  'current_round': 0,
};

void main() {
  test('counts started games of any end', () {
    final stats = reduceGamePlayStats([
      _row(
        status: 'completed',
        startedAt: '2026-12-01T10:00:00Z',
        completedAt: '2026-12-01T10:30:00Z',
      ),
      _row(
        status: 'abandoned',
        startedAt: '2026-12-02T10:00:00Z',
        abandonedAt: '2026-12-02T11:00:00Z',
      ),
      // An invitation withdrawn before anyone played: not a game played.
      _row(status: 'abandoned', abandonedAt: '2026-12-03T09:00:00Z'),
      _row(status: 'invited'),
    ], userId: 'me');

    expect(stats.played, 2);
  });

  test('an active or completed game counts even with no start written', () {
    final stats = reduceGamePlayStats([
      _row(status: 'active'),
      _row(status: 'completed', completedAt: '2026-12-04T10:00:00Z'),
    ], userId: 'me');

    expect(stats.played, 2);
    expect(stats.lastPlayed, DateTime.parse('2026-12-04T10:00:00Z').toLocal());
  });

  test('skips rows this user hid', () {
    final stats = reduceGamePlayStats([
      _row(
        status: 'completed',
        startedAt: '2026-12-01T10:00:00Z',
        hiddenBy: ['me'],
      ),
      // The control: hidden by the partner only, still this user's game.
      _row(
        status: 'completed',
        startedAt: '2026-12-02T10:00:00Z',
        hiddenBy: ['partner'],
      ),
    ], userId: 'me');

    expect(stats.played, 1);
    expect(stats.lastPlayed, DateTime.parse('2026-12-02T10:00:00Z').toLocal());
  });

  test(
    'last played is the latest of completed_at, abandoned_at, started_at',
    () {
      final stats = reduceGamePlayStats([
        _row(
          status: 'completed',
          startedAt: '2026-12-01T10:00:00Z',
          completedAt: '2026-12-03T10:00:00Z',
        ),
        _row(
          status: 'abandoned',
          startedAt: '2026-12-02T10:00:00Z',
          abandonedAt: '2026-12-05T08:00:00Z',
        ),
        _row(status: 'active', startedAt: '2026-12-04T10:00:00Z'),
      ], userId: 'me');

      expect(stats.played, 3);
      expect(
        stats.lastPlayed,
        DateTime.parse('2026-12-05T08:00:00Z').toLocal(),
      );
    },
  );

  test('zero rows: played 0, lastPlayed null', () {
    final stats = reduceGamePlayStats(const [], userId: 'me');
    expect(stats.played, 0);
    expect(stats.lastPlayed, isNull);
  });

  test('a row with dates the client cannot read still counts, undated', () {
    final stats = reduceGamePlayStats([
      {
        'status': 'completed',
        'started_at': 'not a date',
        'completed_at': null,
        'abandoned_at': null,
        'hidden_by_user_ids': null,
      },
    ], userId: 'me');
    expect(stats.played, 1);
    expect(stats.lastPlayed, isNull);
  });

  test('the words', () {
    expect(GameStrings.playedTimes(1), 'Played once');
    expect(GameStrings.playedTimes(12), 'Played 12 times');
    expect(GameStrings.notPlayedYet, 'Not played yet');
    expect(GameStrings.lastPlayedOn('5 Dec'), 'Last played 5 Dec');
  });
}
