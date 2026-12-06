import 'dart:convert';
import 'dart:io';

import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/data/repositories/truth_or_dare_repository.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/card_flip_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_end_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_round_result_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_reveal_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';
import 'support/truth_or_dare_fakes.dart';

/// A partner's own shared prompt, played. Its id is not in game_questions,
/// which a round's question_id is a foreign key to: a round that names it
/// there cannot be saved (23503). The prompt's text and author travel in
/// custom_question_data instead.
void main() {
  setUpAll(() async {
    registerFallbackValue(<String, dynamic>{});
    await loadGameTestFonts();
  });

  group('the round row sent to the insert', () {
    test('for a partner\'s prompt: no question id, marked custom, with the '
        'prompt itself', () {
      final prompt = truthOrDarePartnerPrompt();
      final values = truthOrDareRoundInsertValues(
        sessionId: 's1',
        roundNumber: 3,
        activePartnerId: 'user-a',
        questionData: prompt,
      );
      expect(values['question_id'], isNull);
      expect(values['is_custom'], isTrue);
      expect(
        values['custom_question_data'],
        jsonEncode(prompt['custom_question_data']),
      );
      expect(values['session_id'], 's1');
      expect(values['round_number'], 3);
      expect(values['active_partner_id'], 'user-a');
      expect(values['chosen_type'], 'truth');
    });

    test('for a catalogue prompt (the control): its id, not custom, no '
        'custom data', () {
      final values = truthOrDareRoundInsertValues(
        sessionId: 's1',
        roundNumber: 3,
        activePartnerId: 'user-a',
        questionData: truthOrDarePrompt(type: 'dare', id: 'q7'),
      );
      expect(values, {
        'session_id': 's1',
        'round_number': 3,
        'question_id': 'q7',
        'active_partner_id': 'user-a',
        'chosen_type': 'dare',
        'is_custom': false,
        'custom_question_data': null,
      });
    });

    test('is what createRoundForTurn inserts', () {
      // The repository cannot be driven here without a database: the row is
      // built by the function above, and this pins that the insert sends it.
      final source =
          File(
            'lib/features/games/truth_or_dare/data/repositories/truth_or_dare_repository.dart',
          ).readAsStringSync();
      expect(
        source,
        matches(RegExp(r'\.insert\(\s*truthOrDareRoundInsertValues\(')),
      );
    });
  });

  group('a round with no question id', () {
    Map<String, dynamic> customRow({
      String id = 'r3',
      int roundNumber = 3,
      String? answerB,
      bool bothAnswered = false,
    }) => {
      'id': id,
      'session_id': 's1',
      'round_number': roundNumber,
      'question_id': null,
      'chosen_type': 'truth',
      'is_custom': true,
      'active_partner_id': 'user-b',
      'answer_b': answerB,
      'both_answered': bothAnswered,
      'custom_question_data': jsonEncode(
        truthOrDarePartnerPrompt()['custom_question_data'],
      ),
      // As getSessionRounds reads it: the join finds no catalogue prompt.
      'game_questions': null,
    };

    test('parses, its text taken from the prompt itself', () {
      final round = TruthOrDareRound.fromJson(customRow());
      expect(round.questionId, isNull);
      expect(round.isCustom, isTrue);
      expect(
        round.questionText,
        'What is one thing about me you would never change?',
      );
    });

    testWidgets('draws its result', (tester) async {
      await pumpTruthOrDareScreen(
        tester,
        routerScreen(
          truthOrDareSession(),
          rounds: [
            TruthOrDareRound.fromJson(
              customRow(answerB: 'Your laugh.', bothAnswered: true),
            ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(TruthOrDareRoundResultScreen), findsOneWidget);
      expect(
        find.text('What is one thing about me you would never change?'),
        findsOneWidget,
      );
      expect(find.text('Your laugh.'), findsOneWidget);
    });

    testWidgets('draws the end, and can be the one that stayed with us', (
      tester,
    ) async {
      const longest =
          'Your laugh, the one that starts quiet and takes over the room.';
      await pumpTruthOrDareScreen(
        tester,
        routerScreen(
          truthOrDareSession(
            status: 'completed',
            totalRounds: 6,
            currentRound: 6,
          ),
          rounds: [
            ...finishedGameRounds(),
            TruthOrDareRound.fromJson(
              customRow(
                id: 'r6',
                roundNumber: 6,
                answerB: longest,
                bothAnswered: true,
              ),
            ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(TruthOrDareEndScreen), findsOneWidget);
      expect(
        find.textContaining(
          'What is one thing about me you would never change?',
        ),
        findsOneWidget,
      );
    });
  });

  group('played', () {
    late MockTruthOrDareRepository repository;
    late FakeTruthOrDareRoundCalls calls;

    setUp(() {
      repository = MockTruthOrDareRepository();
      roundAnswers(repository);
      when(
        () => repository.selectQuestionForRound(
          relationshipId: any(named: 'relationshipId'),
          userId: any(named: 'userId'),
          tone: any(named: 'tone'),
          questionType: any(named: 'questionType'),
          sessionId: any(named: 'sessionId'),
        ),
      ).thenAnswer(
        (invocation) async => truthOrDarePartnerPrompt(
          type: invocation.namedArguments[#questionType] as String,
        ),
      );
      calls = FakeTruthOrDareRoundCalls();
    });
    tearDown(() => calls.close());

    testWidgets('a swap to the partner\'s truth names no question id', (
      tester,
    ) async {
      await pumpTruthOrDareScreen(tester, (
        build: () => dareOnRound(),
        overrides: () => roundOverrides(calls, repository: repository),
        then: null,
      ));
      await tester.tap(find.text('Swap this for a truth'));
      await tester.pumpAndSettle();

      expect(calls.swaps, hasLength(1));
      expect(calls.swaps.single.values, {
        'question_id': null,
        'chosen_type': 'truth',
        'is_skip': true,
        'skip_replaced_type': 'dare',
        'is_custom': true,
        // The prompt itself, and the dare it replaced (final review, F5).
        'custom_question_data': jsonEncode({
          ...truthOrDarePartnerPrompt()['custom_question_data'] as Map,
          'swapped_from_question_id': 'q-r3',
        }),
      });
    });

    testWidgets('through the router: the card lands on the partner\'s '
        'prompt, the round is saved, and the prompt says who wrote it', (
      tester,
    ) async {
      var saved = <TruthOrDareRound>[];
      final inserted = <Map<String, dynamic>>[];
      when(
        () => repository.createRoundForTurn(
          sessionId: any(named: 'sessionId'),
          roundNumber: any(named: 'roundNumber'),
          activePartnerId: any(named: 'activePartnerId'),
          questionData: any(named: 'questionData'),
        ),
      ).thenAnswer((invocation) async {
        final values = truthOrDareRoundInsertValues(
          sessionId: invocation.namedArguments[#sessionId] as String,
          roundNumber: invocation.namedArguments[#roundNumber] as int,
          activePartnerId:
              invocation.namedArguments[#activePartnerId] as String,
          questionData:
              invocation.namedArguments[#questionData] as Map<String, dynamic>,
        );
        inserted.add(values);
        // As the database: a question id that is not a catalogue prompt
        // breaks the foreign key.
        if (values['question_id'] != null) {
          throw const PostgrestException(message: 'fk', code: '23503');
        }
        final row = {...values, 'id': 'r3', 'both_answered': false};
        saved = [TruthOrDareRound.fromJson(row)];
        return saved.single;
      });

      useSurface(tester, phone);
      await tester.pumpWidget(
        gameHost(
          const TruthOrDareSessionRouterScreen(sessionId: 's1'),
          prefs: await testPrefs({GameCoachStore.key('truth_or_dare'): true}),
          reduceMotion: true,
          overrides: [
            ...roundOverrides(calls, repository: repository),
            // Round 3 of user-a's game: user-a is up, no card drawn yet.
            truthOrDareSessionProvider.overrideWith(
              (_, __) async => truthOrDareSession(),
            ),
            truthOrDareSessionRoundsProvider.overrideWith(
              (_, __) async => saved,
            ),
            gameSessionLiveProvider.overrideWith(
              (_, __) => const Stream<void>.empty(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CardFlipScreen), findsOneWidget);

      final card = find.descendant(
        of: find.byType(CardFlipScreen),
        matching: find.byType(GameTile),
      );
      expect(card, findsOneWidget);
      await tester.tap(card);
      await tester.pumpAndSettle();

      expect(inserted, hasLength(1));
      expect(
        find.text('The card could not be turned. Try again.'),
        findsNothing,
      );
      expect(find.byType(TruthRevealScreen), findsOneWidget);
      expect(
        find.text('What is one thing about me you would never change?'),
        findsOneWidget,
      );
      expect(find.text('Written by Ama'), findsOneWidget);
    });
  });
}
