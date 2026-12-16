import 'dart:io';

import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_player_turn_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_watcher_turn_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import 'support/truth_or_dare_fakes.dart';

/// The envelope game's turn screens on a phone (2026-12-13), for looking
/// at: open the PNGs when they are regenerated.
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  // Text is drawn slightly differently on each operating system.
  final comparedHere = Platform.isMacOS;

  late MockTruthOrDareRepository repository;
  late FakeTruthOrDareRoundCalls calls;

  setUp(() {
    repository = MockTruthOrDareRepository();
    roundAnswers(repository);
    calls = FakeTruthOrDareRoundCalls();
  });
  tearDown(() => calls.close());

  final truth = truthOrDareRound(id: 'r2', roundNumber: 2);
  final dareNotYet = truthOrDareRound(
    id: 'r2',
    roundNumber: 2,
    questionType: 'dare',
    questionText: 'Do your best impression of me.',
    dareNotYetAt: DateTime(2026, 12, 13),
  );
  final dareDone = truthOrDareRound(
    id: 'r3',
    roundNumber: 3,
    activePartnerId: 'user-b',
    questionType: 'dare',
    questionText: 'Do your best impression of me.',
    dareDoneAt: DateTime(2026, 12, 13),
  );

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    ThemeData? theme,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        screen,
        prefs: await testPrefs(),
        reduceMotion: true,
        theme: theme,
        overrides: [
          ...truthOrDareOverrides(repository: repository),
          ...calls.overrides(),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget player(TruthOrDareRound? round) => TruthOrDarePlayerTurnScreen(
    // user-a started; round 2 is theirs.
    session: truthOrDareSession(currentRound: 2),
    round: round,
    partnerName: 'Ama',
  );

  Widget watcher(TruthOrDareRound? round) => TruthOrDareWatcherTurnScreen(
    session: truthOrDareSession(),
    round: round,
    partnerName: 'Ama',
  );

  final cases = <String, Widget Function()>{
    'player_choose': () => player(null),
    'player_truth': () => player(truth),
    'player_dare_not_yet': () => player(dareNotYet),
    'watcher_choosing': () => watcher(null),
    'watcher_confirm': () => watcher(dareDone),
  };
  for (final MapEntry(key: name, value: build) in cases.entries) {
    testWidgets('$name on a phone', (tester) async {
      await pump(tester, build());
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/truth_or_dare_$name.phone.png'),
      );
    }, skip: !comparedHere);
  }

  testWidgets('player_truth on a phone, under the app light theme', (
    tester,
  ) async {
    final appLight = fitThemes['app light theme'];
    expect(appLight, isNotNull);
    await pump(tester, player(truth), theme: appLight);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        'goldens/truth_or_dare_player_truth.app_light.phone.png',
      ),
    );
  }, skip: !comparedHere);
}
