import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/truth_or_dare/data/repositories/truth_or_dare_repository.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/dare_reveal_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';
import 'support/truth_or_dare_fakes.dart';

class _MockRpc extends Mock implements PostgrestFilterBuilder<dynamic> {}

/// The one swap a game, as the server keeps it: increment_skip_count
/// refuses a second (it raises 'skip_unavailable'), and a refused swap
/// changes nothing.
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  const swap = 'Swap this for a truth';
  const swapUsed = 'You have used your swap for this game.';
  const swapFailed = 'The swap did not work. Try again.';
  const swapNotThrough = 'The swap did not go through.';

  group('useSkip says whether the server took the swap', () {
    late MockSupabaseClient client;
    late _MockRpc rpc;

    setUp(() {
      client = MockSupabaseClient();
      rpc = _MockRpc();
      when(
        () => client.rpc<dynamic>(
          'increment_skip_count',
          params: any(named: 'params'),
        ),
      ).thenAnswer((_) => rpc);
    });

    /// The RPC's answer: [value], or [error] thrown.
    void answers({Object? value, Object? error}) {
      when(
        () => rpc.then<dynamic>(any(), onError: any(named: 'onError')),
      ).thenAnswer((invocation) {
        final onValue =
            invocation.positionalArguments.first as dynamic Function(dynamic);
        final onError = invocation.namedArguments[#onError] as Function?;
        final future =
            error != null ? Future<dynamic>.error(error) : Future.value(value);
        return future.then(onValue, onError: onError);
      });
    }

    test('taken: true, asked for this player\'s own count', () async {
      answers(value: true);
      expect(
        await TruthOrDareRepository(client).useSkip('s1', 'user-a', true),
        isTrue,
      );
      final params =
          verify(
                () => client.rpc<dynamic>(
                  'increment_skip_count',
                  params: captureAny(named: 'params'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(params, {
        'p_session_id': 's1',
        'p_user_id': 'user-a',
        'p_field': 'skips_used_a',
      });
    });

    test('refused (already used): false, not a failure', () async {
      answers(
        error: const PostgrestException(
          message: 'skip_unavailable',
          code: '22023',
        ),
      );
      expect(
        await TruthOrDareRepository(client).useSkip('s1', 'user-b', false),
        isFalse,
      );
    });

    test('anything else is still a failure', () async {
      answers(
        error: const PostgrestException(message: 'forbidden', code: '42501'),
      );
      await expectLater(
        TruthOrDareRepository(client).useSkip('s1', 'user-a', true),
        throwsA(isA<PostgrestException>()),
      );
    });
  });

  group('the dare', () {
    late MockTruthOrDareRepository repository;
    late FakeTruthOrDareRoundCalls calls;

    setUp(() {
      repository = MockTruthOrDareRepository();
      roundAnswers(repository);
      calls = FakeTruthOrDareRoundCalls();
    });
    tearDown(() => calls.close());

    Future<void> pumpDare(WidgetTester tester) async {
      await pumpTruthOrDareScreen(tester, (
        build: () => dareOnRound(),
        overrides: () => roundOverrides(calls, repository: repository),
        then: null,
      ));
      // Offered: the read of what was used said nothing yet, or failed.
      expect(find.text(swap), findsOneWidget);
      expect(find.text(swapUsed), findsNothing);
    }

    testWidgets('a swap the server refuses writes nothing: the swap is '
        'said to be used, and the dare is still to do', (tester) async {
      when(
        () => repository.useSkip(any(), any(), any()),
      ).thenAnswer((_) async => false);
      await pumpDare(tester);

      await tester.tap(find.text(swap));
      await tester.pumpAndSettle();

      verify(() => repository.useSkip('s1', 'user-a', true)).called(1);
      expect(calls.swaps, isEmpty);
      verifyNever(
        () => repository.selectQuestionForRound(
          relationshipId: any(named: 'relationshipId'),
          userId: any(named: 'userId'),
          tone: any(named: 'tone'),
          questionType: any(named: 'questionType'),
          sessionId: any(named: 'sessionId'),
        ),
      );
      expect(find.text(swapUsed), findsOneWidget);
      expect(find.text(swap), findsNothing);
      expect(find.text(swapFailed), findsNothing);
      expect(find.text(swapNotThrough), findsNothing);
      // The dare is still on, and Done still takes a tap.
      expect(find.byType(DareRevealScreen), findsOneWidget);
      expect(find.text('Do your best impression of me.'), findsOneWidget);
      final done = tester.widget<GamePrimaryButton>(
        find.descendant(
          of: find.byType(TruthOrDarePrimaryAction),
          matching: find.byType(GamePrimaryButton),
        ),
      );
      expect(done.busy, isFalse);
      expect(done.onTap, isNotNull);
    });

    testWidgets('the control: a swap the server takes goes through', (
      tester,
    ) async {
      when(
        () => repository.useSkip(any(), any(), any()),
      ).thenAnswer((_) async => true);
      await pumpDare(tester);

      await tester.tap(find.text(swap));
      await tester.pumpAndSettle();

      expect(calls.swaps, hasLength(1));
      expect(calls.swaps.single.values['chosen_type'], 'truth');
      expect(find.text(swapFailed), findsNothing);
    });
  });
}
