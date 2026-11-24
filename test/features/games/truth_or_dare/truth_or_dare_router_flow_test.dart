import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_round_result_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_reveal_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';
import 'support/truth_or_dare_fakes.dart';

/// A round through the session router when the server took the answer but
/// did not close the round.
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  const answer = 'The way you laughed at breakfast.';
  const notSent = 'Your answer could not be sent. Try again.';

  late MockTruthOrDareRepository repository;
  late FakeTruthOrDareRoundCalls calls;
  late int roundReads;

  setUp(() {
    repository = MockTruthOrDareRepository();
    roundAnswers(repository);
    calls = FakeTruthOrDareRoundCalls();
    roundReads = 0;
  });
  tearDown(() => calls.close());

  /// The session router over round 3 of a game user-a started, so user-a
  /// is up; every read of the rounds answers [rounds].
  Future<void> pumpSession(
    WidgetTester tester, {
    required List<TruthOrDareRound> Function() rounds,
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      gameHost(
        const TruthOrDareSessionRouterScreen(sessionId: 's1'),
        prefs: await testPrefs(),
        reduceMotion: true,
        overrides: [
          ...roundOverrides(calls, repository: repository),
          truthOrDareSessionProvider.overrideWith(
            (_, __) async => truthOrDareSession(),
          ),
          truthOrDareSessionRoundsProvider.overrideWith((_, __) async {
            roundReads++;
            return rounds();
          }),
          gameSessionLiveProvider.overrideWith(
            (_, __) => const Stream<void>.empty(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  GamePrimaryButton sendIt(WidgetTester tester) =>
      tester.widget(find.widgetWithText(GamePrimaryButton, 'Send it'));

  testWidgets('a truth sent, and read back as the same round still open: '
      'the prompt stays, and Send it is live again', (tester) async {
    // The server took the answer but did not close the round: every read
    // hands back round 3 as it was, open, with no answer on it.
    await pumpSession(tester, rounds: () => [truthOrDareRound()]);
    expect(find.byType(TruthRevealScreen), findsOneWidget);
    final readsBefore = roundReads;

    await tester.enterText(find.byType(TextField), answer);
    await tester.pump();
    // The control: Send it is live once there is something to send.
    expect(sendIt(tester).onTap, isNotNull);
    await tester.tap(find.text('Send it'));
    // The send is in and the round is being read again: nothing here takes
    // a tap until the read has landed.
    await tester.pump();
    expect(calls.sent, [(roundId: 'r3', answer: answer)]);
    expect(sendIt(tester).busy, isTrue);

    await tester.pumpAndSettle();

    // Read again, and the same round, still open: the router keeps the
    // prompt, and the player can send again.
    expect(roundReads, greaterThan(readsBefore));
    expect(find.byType(TruthRevealScreen), findsOneWidget);
    expect(find.byType(TruthOrDareRoundResultScreen), findsNothing);
    expect(find.text('What made you smile today?'), findsOneWidget);
    expect(find.text(notSent), findsNothing);
    final button = sendIt(tester);
    expect(button.busy, isFalse);
    expect(button.onTap, isNotNull);
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isFalse);

    // Live, not only drawn so: a second tap sends again.
    await tester.tap(find.text('Send it'));
    await tester.pumpAndSettle();
    expect(calls.sent, hasLength(2));
    expect(calls.sent.last, (roundId: 'r3', answer: answer));
  });
}
