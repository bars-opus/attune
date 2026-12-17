import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/games/pool/domain/pool_state.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/engine/pool_types.dart';
import 'package:attune/features/games/pool/models/pool_models.dart';
import 'package:attune/features/games/pool/presentation/screens/pool_play_screen.dart';
import 'package:attune/features/games/pool/presentation/state/pool_prefs.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_cue_strip.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../platform/support/controlled_live.dart';
import 'support/pool_fakes.dart';
import 'support/shell_screens.dart';
import '../support/en.dart';

const PoolBallAt _cue = PoolBallAt(poolCue, 0, -12000);

/// Groups at shot 4, solids mine, stripes Ama's, [turn]'s shot.
PoolFakeGame _game({String turn = poolPartner}) => PoolFakeGame(
  sessionId: 's1',
  phase: 'groups',
  solidsId: poolMe,
  ballInHand: false,
  balls: const [
    _cue,
    PoolBallAt(1, -8000, 6000),
    PoolBallAt(9, 0, 0),
    PoolBallAt(10, 6000, 8000),
    PoolBallAt(8, -6000, 9000),
  ],
  shotNo: 4,
  turnId: turn,
);

/// A gentle shot straight up the table.
const PoolShotInput _gentle = PoolShotInput(
  place: null,
  aimX: 0,
  aimY: 1000,
  power: 300,
  spinA: 0,
  spinB: 0,
);

const PoolVerdict _first = PoolVerdict(
  firstContact: 9,
  pocketed: [(9, 5)],
  turnPasses: false,
);
const PoolVerdict _second = PoolVerdict(
  firstContact: 10,
  pocketed: [(10, 5)],
  turnPasses: false,
);
const PoolVerdict _third = PoolVerdict(firstContact: 8);

/// Ama takes three shots: she pockets the 9, then the 10, then misses.
FakePoolReferee _threeShots() {
  final referee = FakePoolReferee(game: _game());
  referee.partnerShoots(_gentle, verdict: _first);
  referee.partnerShoots(_gentle, verdict: _second);
  referee.partnerShoots(_gentle, verdict: _third);
  return referee;
}

PoolSession _sessionOf(FakePoolReferee referee) => PoolSession.fromJson(
  referee.game.stateJson(pair: referee.relationships[poolRelationship]!),
);

PoolShotLines _linesOf(FakePoolReferee referee, int shotNo) {
  final session = _sessionOf(referee);
  return poolShotLines(en, session,
    session.shots.firstWhere((s) => s.shotNo == shotNo),
    viewerId: poolMe,
    partnerName: 'Ama',
  );
}

String? _text(Key key) {
  final found = find.byKey(key).evaluate();
  if (found.isEmpty) return null;
  return (found.single.widget as Text).data;
}

PoolTableController _table(WidgetTester tester) =>
    tester.widget<PoolTableView>(find.byType(PoolTableView)).controller;

bool _awake(WidgetTester tester) =>
    tester.widget<PoolCueStrip>(find.byType(PoolCueStrip)).enabled;

List<(int, int, int)> _shown(WidgetTester tester) => [
  for (final v in _table(tester).views)
    (
      v.id,
      (v.x * poolUnitsPerMetre).round(),
      (v.y * poolUnitsPerMetre).round(),
    ),
];

List<(int, int, int)> _of(List<PoolBallAt> balls) => [
  for (final b in [...balls]..sort((p, q) => p.id.compareTo(q.id)))
    (b.id, b.x, b.y),
];

/// Frame by frame until nothing changes, noting each new status sentence
/// and each new shot sentence in order; [during] runs on every frame.
Future<List<String>> _watch(
  WidgetTester tester, {
  void Function(int frame)? during,
  int frames = 400,
}) async {
  final seen = <String>[];
  String? status, said;
  for (var i = 0; i < frames; i++) {
    final s = _text(PoolPlayScreen.sentenceKey);
    final d = _text(PoolPlayScreen.saidKey);
    // A sentence lands in the frame the next shot's count does: it is
    // noted first.
    if (d != said && d != null) seen.add('said: $d');
    if (s != status && s != null) seen.add('status: $s');
    status = s;
    said = d;
    during?.call(i);
    await tester.pump(const Duration(milliseconds: 16));
  }
  return seen;
}

Future<void> _open(
  WidgetTester tester,
  FakePoolReferee referee, {
  bool settle = true,
  bool reduceMotion = true,
  Map<String, Object> stored = const {},
  ControlledLive? live,
  VoidCallback? onEndingShown,
  ValueChanged<String>? onWhy,
}) => pumpPoolStep(
  tester,
  referee: referee,
  settle: settle,
  reduceMotion: reduceMotion,
  stored: stored,
  live: live,
  step:
      (reading) =>
          poolPlayStep(reading, onEndingShown: onEndingShown, onWhy: onWhy),
);

SharedPreferences _prefs(WidgetTester tester) =>
    poolHostContainer(tester).read(sharedPreferencesProvider);

void main() {
  testWidgets('three unseen shots play in order, each followed by its '
      'sentence, then it is my shot; the status counts them', (tester) async {
    final referee = _threeShots();
    await _open(tester, referee, settle: false);
    var asleepWhilePlaying = true;
    final seen = await _watch(
      tester,
      during: (_) {
        if (_table(tester).playing && _awake(tester)) {
          asleepWhilePlaying = false;
        }
      },
    );
    String count(int i) =>
        'status: ${PoolStrings.replayCount(en, mine: false, name: 'Ama', index: i, total: 3)}';
    String said(int no) => 'said: ${_linesOf(referee, no).said}';
    final order = [
      count(1),
      said(5),
      count(2),
      said(6),
      count(3),
      said(7),
      'status: ${PoolStrings.yourShot(en)}',
    ];
    for (final step in order) {
      expect(seen, contains(step));
    }
    final at = [for (final step in order) seen.indexOf(step)];
    expect(at, orderedEquals([...at]..sort()), reason: seen.join('\n'));
    expect(
      PoolStrings.replayCount(en, mine: false, name: 'Ama', index: 2, total: 3),
      "This is Ama's second shot of three.",
    );
    expect(asleepWhilePlaying, isTrue, reason: 'the band sleeps');
    expect(_awake(tester), isTrue);
    expect(_shown(tester), _of(referee.game.balls));
  });

  testWidgets('Skip shows the table as it is now and marks all three seen', (
    tester,
  ) async {
    final referee = _threeShots();
    await _open(tester, referee, settle: false);
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.text(PoolStrings.skip(en)), findsOneWidget);
    await tester.tap(find.text(PoolStrings.skip(en)));
    await tester.pumpAndSettle();
    expect(find.text(PoolStrings.skip(en)), findsNothing);
    expect(_table(tester).playing, isFalse);
    expect(_shown(tester), _of(referee.game.balls));
    expect(_text(PoolPlayScreen.saidKey), _linesOf(referee, 7).said);
    expect(PoolSeenShots.read(_prefs(tester), 's1'), 7);
    expect(_awake(tester), isTrue);
  });

  testWidgets('the seen number is kept on the phone, so opening the game '
      'again, in a new container, plays none', (tester) async {
    final referee = _threeShots();
    await _open(tester, referee);
    final seen = PoolSeenShots.read(_prefs(tester), 's1');
    expect(seen, 7);

    await tester.pumpWidget(const SizedBox());
    await _open(
      tester,
      referee,
      settle: false,
      stored: {PoolSeenShots.key('s1'): seen},
    );
    final watched = await _watch(tester, frames: 60);
    expect(watched.where((s) => s.startsWith('said:')), isEmpty);
    expect(find.text(PoolStrings.skip(en)), findsNothing);
    expect(_shown(tester), _of(referee.game.balls));
    expect(_awake(tester), isTrue);
  });

  testWidgets('a shot that arrives while I watch plays when the one before '
      'has ended', (tester) async {
    final referee = FakePoolReferee(game: _game());
    referee.partnerShoots(_gentle, verdict: _first);
    final live = ControlledLive();
    await _open(tester, referee, settle: false, live: live);
    expect(_table(tester).playing, isTrue);
    referee.partnerShoots(_gentle, verdict: _third);
    live.fire();
    final seen = await _watch(tester);
    final firstSaid = seen.indexOf('said: ${_linesOf(referee, 5).said}');
    final second = seen.indexOf(
      'status: ${PoolStrings.replayCount(en, mine: false, name: 'Ama', index: 2, total: 2)}',
    );
    expect(firstSaid, isNonNegative, reason: seen.join('\n'));
    expect(second, greaterThan(firstSaid), reason: seen.join('\n'));
    expect(seen, contains('said: ${_linesOf(referee, 6).said}'));
    expect(_shown(tester), _of(referee.game.balls));
    expect(_awake(tester), isTrue);
  });

  testWidgets('a shot whose recording was trimmed shows its table after and '
      'its sentence, with no motion', (tester) async {
    final referee = FakePoolReferee(game: _game());
    referee.partnerShoots(_gentle, verdict: _third);
    referee.game.shots.single.rec = null;
    await _open(tester, referee, settle: false);
    expect(_table(tester).playing, isFalse);
    await tester.pumpAndSettle();
    expect(_text(PoolPlayScreen.saidKey), _linesOf(referee, 5).said);
    expect(_shown(tester), _of(referee.game.balls));
  });

  testWidgets('a foul shows its sentence, what follows from it, and Why?', (
    tester,
  ) async {
    final referee = FakePoolReferee(game: _game());
    referee.partnerShoots(
      _gentle,
      verdict: const PoolVerdict(
        fouls: ['scratch'],
        firstContact: 9,
        pocketed: [(0, 5)],
      ),
    );
    final whys = <String>[];
    await _open(tester, referee, onWhy: whys.add);
    final lines = _linesOf(referee, 5);
    expect(lines.foul, isNotNull);
    expect(find.textContaining(lines.foul!), findsOneWidget);
    expect(find.textContaining(lines.consequence), findsOneWidget);
    await tester.tap(find.text(PoolStrings.why(en)));
    await tester.pumpAndSettle();
    expect(whys, ['scratch']);
  });

  testWidgets('my own shots from another phone are replayed as mine', (
    tester,
  ) async {
    final referee = FakePoolReferee(game: _game(turn: poolMe));
    final shot = poolEngineShot(referee.game.balls, _gentle);
    referee.verdicts.add(_first);
    await referee.sendShot(
      sessionId: 's1',
      shotNo: 4,
      input: _gentle,
      recording: shot.bytes,
    );
    await _open(tester, referee, settle: false);
    final seen = await _watch(tester);
    expect(
      seen,
      contains(
        'status: ${PoolStrings.replayCount(en, mine: true, index: 1, total: 1)}',
      ),
    );
    final said = _linesOf(referee, 5).said;
    expect(said, startsWith('You pocketed'));
    expect(seen, contains('said: $said'));
  });

  testWidgets('a game already over when opened shows the result and replays '
      'nothing', (tester) async {
    final referee = FakePoolReferee(game: _game());
    referee.partnerShoots(
      _gentle,
      verdict: const PoolVerdict(
        firstContact: 8,
        pocketed: [(8, 5)],
        result: 'win',
        reason: 'eight_ball',
      ),
    );
    var ended = 0;
    await _open(tester, referee, settle: false, onEndingShown: () => ended++);
    expect(_table(tester).playing, isFalse);
    await tester.pumpAndSettle();
    expect(find.byKey(PoolPlayScreen.saidKey), findsNothing);
    expect(ended, 1);
  });

  group('between replayed shots', () {
    /// The frames (16 ms each) from the first shot's sentence landing to
    /// the second shot starting to play.
    Future<int> gap(WidgetTester tester, {required bool reduceMotion}) async {
      final referee = _threeShots();
      await _open(tester, referee, settle: false, reduceMotion: reduceMotion);
      final said = _linesOf(referee, 5).said;
      int? landed, next;
      await _watch(
        tester,
        frames: 600,
        during: (frame) {
          if (landed == null && _text(PoolPlayScreen.saidKey) == said) {
            landed = frame;
            expect(_awake(tester), isFalse, reason: 'the band sleeps');
          }
          if (landed != null && next == null && _table(tester).playing) {
            next = frame;
          }
        },
      );
      expect(landed, isNotNull);
      expect(next, isNotNull);
      return next! - landed!;
    }

    testWidgets('after each shot stops its sentence lands, then the next '
        'shot plays 600 ms later', (tester) async {
      final frames = await gap(tester, reduceMotion: false);
      expect(frames * 16, greaterThanOrEqualTo(600 - 16));
      expect(frames * 16, lessThanOrEqualTo(600 + 3 * 16));
    });

    testWidgets('no pause under Reduce Motion', (tester) async {
      final frames = await gap(tester, reduceMotion: true);
      expect(frames, lessThanOrEqualTo(1));
    });
  });
}
