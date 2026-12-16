import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/data/repositories/truth_or_dare_repository.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_tones.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/custom_truth_or_dare_create_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/custom_truth_or_dare_list_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_history_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_player_turn_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_watcher_turn_screen.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../platform/support/game_test_support.dart';
import '../../platform/support/ink_where_it_sits.dart';
import '../../platform/support/shell_screen.dart';
import 'truth_or_dare_fakes.dart';

export '../../platform/support/ink_where_it_sits.dart'
    show expectDialogReadable;

/// One of Truth or Dare's screens, as a test pumps it.
typedef TruthOrDareShellScreen = GameShellScreen;

/// The session router over [session], for user-a, with the partner named
/// [partnerName] (null: no name found) and the rounds played so far.
TruthOrDareShellScreen routerScreen(
  GameSession session, {
  String? partnerName = 'Ama',
  List<TruthOrDareRound> rounds = const [],
}) => (
  build: () => TruthOrDareSessionRouterScreen(sessionId: session.id),
  overrides:
      () => routerOverrides(session, partnerName: partnerName, rounds: rounds),
  then: null,
);

/// What the session router reads, answered. With [sessionError], reading
/// the session fails with it.
List<Override> routerOverrides(
  GameSession? session, {
  String? partnerName = 'Ama',
  List<TruthOrDareRound> rounds = const [],
  Object? sessionError,
}) => [
  truthOrDareRepositoryProvider.overrideWithValue(MockTruthOrDareRepository()),
  currentUserIdProvider.overrideWithValue('user-a'),
  truthOrDareSessionProvider.overrideWith((_, __) async {
    if (sessionError != null) throw sessionError;
    return session;
  }),
  truthOrDareSessionRoundsProvider.overrideWith((_, __) async => rounds),
  partnerNameProvider.overrideWith((_) async => partnerName),
  relationshipMembersProvider.overrideWith(
    (_, __) async => (userA: 'user-a', userB: 'user-b'),
  ),
  gameSessionLiveProvider.overrideWith((_, __) => const Stream<void>.empty()),
];

/// Short prompts for [promptsInEveryTone], one per tone.
const Map<String, String> _promptFor = {
  'connecting': 'What is a small thing I do that you love?',
  'romantic': 'Tell me about the first time you missed me.',
  'playful': 'Plan our next date in under a minute, out loud.',
  'spicy': 'Whisper what you would like later tonight.',
  'intimate': 'What do you want more of, just the two of us?',
};

/// One of my prompts in each tone, in the order the tones are offered:
/// truths and dares in turn, the last two private. Each tone's chip is
/// drawn, so each tone's colour is judged where it sits.
List<CustomTruthOrDareQuestion> promptsInEveryTone() => [
  for (final (index, tone) in truthOrDareTones.indexed)
    customTruthOrDarePrompt(
      id: 'c${index + 1}',
      questionType: index.isEven ? 'truth' : 'dare',
      content: _promptFor[tone.id]!,
      tone: tone.id,
      isPrivate: index >= truthOrDareTones.length - 2,
      timesUsed: index,
    ),
];

/// A finished game in each tone, newest first.
List<Map<String, dynamic>> historyInEveryTone() => [
  for (final (index, tone) in truthOrDareTones.indexed)
    truthOrDareHistoryRow(
      id: 'h${index + 1}',
      tone: tone.id,
      on: DateTime(2026, 11, 14 - index * 3, 20),
      truths: 6 - index,
      dares: 4 + index,
    ),
];

/// The prompt list's two decks: mine has a prompt in each tone unless
/// [mine] reads it otherwise; the partner, named
/// [partnerName], has shared nothing. [repository] answers the writes.
List<Override> promptListOverrides({
  String? partnerName = 'Ama',
  Future<List<CustomTruthOrDareQuestion>> Function()? mine,
  TruthOrDareRepository? repository,
}) => [
  truthOrDareRepositoryProvider.overrideWithValue(
    repository ?? MockTruthOrDareRepository(),
  ),
  currentUserIdProvider.overrideWithValue('user-a'),
  myCustomTruthOrDareQuestionsProvider.overrideWith(
    (_) async => mine != null ? await mine() : promptsInEveryTone(),
  ),
  partnerCustomTruthOrDareQuestionsProvider.overrideWith((_) async => const []),
  partnerNameProvider.overrideWith((_) async => partnerName),
];

/// The screens this task moved onto the shell, settled under reduced
/// motion: everything the session router draws itself that a player waits
/// on or decides on, past games, the prompt list and the prompt form. The
/// partner is named [partnerName] (null: no name found).
Map<String, TruthOrDareShellScreen> truthOrDareShellScreens({
  String? partnerName = 'Ama',
}) => {
  'invite_sent': routerScreen(
    truthOrDareSession(status: 'invited', currentRound: 1),
    partnerName: partnerName,
  ),
  'invitation': routerScreen(
    truthOrDareSession(
      initiatorId: 'user-b',
      status: 'invited',
      currentRound: 1,
    ),
    partnerName: partnerName,
  ),
  'invitation_intimate': routerScreen(
    truthOrDareSession(
      initiatorId: 'user-b',
      tone: 'intimate',
      status: 'invited',
      currentRound: 1,
    ),
    partnerName: partnerName,
  ),
  'expired': routerScreen(
    truthOrDareSession(status: 'abandoned'),
    partnerName: partnerName,
  ),
  // Round 3, with no envelope chosen yet: user-b's turn (user-a started).
  'partner_up': routerScreen(
    truthOrDareSession(),
    partnerName: partnerName,
  ),
  'past_games': (
    build: () => const TruthOrDareHistoryScreen(),
    overrides:
        () => [
          currentUserIdProvider.overrideWithValue('user-a'),
          truthOrDareSessionHistoryProvider.overrideWith(
            (_) async => historyInEveryTone(),
          ),
        ],
    then: null,
  ),
  'prompt_list': (
    build: () => const CustomTruthOrDareListScreen(),
    overrides: () => promptListOverrides(partnerName: partnerName),
    then: null,
  ),
  'prompt_form': (
    build: () => const CustomTruthOrDareCreateScreen(),
    overrides:
        () => [
          truthOrDareRepositoryProvider.overrideWithValue(
            MockTruthOrDareRepository(),
          ),
          currentUserIdProvider.overrideWithValue('user-a'),
        ],
    then: (tester) async {
      final fields = find.byType(TextField);
      expect(fields, findsOneWidget);
      await tester.enterText(fields, 'What did you almost say to me today?');
      await tester.pumpAndSettle();
    },
  ),
};

/// Pumps [screen] on [size] in a light app. [theme] is the app's theme,
/// as [gameHost] takes it.
Future<void> pumpTruthOrDareScreen(
  WidgetTester tester,
  TruthOrDareShellScreen screen, {
  Size size = phone,
  bool reduceMotion = true,
  ThemeData? theme,
}) => pumpGameScreen(
  tester,
  screen,
  size: size,
  reduceMotion: reduceMotion,
  theme: theme,
);

/// The backdrop's colour at [y] on a screen [height] tall: Truth or Dare's
/// red at the top, fading to the ground a little past halfway.
Color truthOrDareBackdropAt(double y, double height) =>
    gameBackdropAt(truthOrDareTheme, y, height);

/// Every word in a screen's body, and how well each can be read on what
/// it is drawn on: the games' ink judge, on Truth or Dare's red.
List<({String text, double contrast, double needed})> truthOrDareInkWhereItSits(
  WidgetTester tester,
) => inkWhereItSits(tester, theme: truthOrDareTheme);

/// user-a's own turn (round 2 of 10, theirs as the initiator): the two
/// envelopes when [round] is null, else the paper of [round].
TruthOrDarePlayerTurnScreen playerTurn({
  String partnerName = 'Ama',
  TruthOrDareRound? round,
}) => TruthOrDarePlayerTurnScreen(
  session: truthOrDareSession(currentRound: 2),
  round: round,
  partnerName: partnerName,
);

/// user-a watching user-b's round 3 of 10: the partner choosing when
/// [round] is null, else the paper of [round].
TruthOrDareWatcherTurnScreen watcherTurn({
  String partnerName = 'Ama',
  TruthOrDareRound? round,
}) => TruthOrDareWatcherTurnScreen(
  session: truthOrDareSession(),
  round: round,
  partnerName: partnerName,
);

/// What a round's screens read, answered: Truth or Dare's providers over a
/// repository that answers the round's writes, and [calls] standing in for
/// the round's requests.
List<Override> roundOverrides(
  FakeTruthOrDareRoundCalls calls, {
  MockTruthOrDareRepository? repository,
}) {
  final answering = repository ?? MockTruthOrDareRepository();
  if (repository == null) roundAnswers(answering);
  return [
    ...truthOrDareOverrides(repository: answering),
    ...calls.overrides(),
  ];
}

/// The turn screens in play, settled under reduced motion: the player
/// choosing an envelope, the player's truth (an answer typed) and dare, and
/// the watcher's view of the partner choosing and of their dare.
Map<String, TruthOrDareShellScreen> truthOrDareRoundScreens({
  String partnerName = 'Ama',
}) {
  TruthOrDareShellScreen shown(
    Widget Function() build, {
    Future<void> Function(WidgetTester)? then,
  }) => (
    build: build,
    overrides: () => roundOverrides(FakeTruthOrDareRoundCalls()),
    then: then,
  );
  return {
    'turn_envelopes': shown(() => playerTurn(partnerName: partnerName)),
    'turn_truth': shown(
      () => playerTurn(
        partnerName: partnerName,
        round: truthOrDareRound(id: 'r2', roundNumber: 2),
      ),
      then: (tester) async {
        final field = find.byType(TextField);
        expect(field, findsOneWidget);
        await tester.enterText(field, 'The way you laughed at breakfast.');
        await tester.pumpAndSettle();
      },
    ),
    'turn_dare': shown(
      () => playerTurn(
        partnerName: partnerName,
        round: truthOrDareRound(
          id: 'r2',
          roundNumber: 2,
          questionType: 'dare',
          questionText: 'Do your best impression of me.',
        ),
      ),
    ),
    'watching_choosing': shown(() => watcherTurn(partnerName: partnerName)),
    'watching_dare': shown(
      () => watcherTurn(
        partnerName: partnerName,
        round: truthOrDareRound(
          questionType: 'dare',
          questionText: 'Do your best impression of me.',
          activePartnerId: 'user-b',
        ),
      ),
    ),
  };
}

/// Round 3 of 10, closed: [questionType] played by [activePartnerId], who
/// answered [answer] in their own column.
TruthOrDareRound finishedRound({
  String id = 'r3',
  int roundNumber = 3,
  String questionType = 'truth',
  String? questionText,
  String activePartnerId = 'user-b',
  String answer = 'The way you hum when you cook.',
}) {
  final isA = activePartnerId == 'user-a';
  return TruthOrDareRound(
    id: id,
    sessionId: 's1',
    roundNumber: roundNumber,
    questionId: 'q-$id',
    questionType: questionType,
    questionText:
        questionText ??
        (questionType == 'dare'
            ? 'Do your best impression of me.'
            : 'What made you smile today?'),
    activePartnerId: activePartnerId,
    answerA: isA ? answer : null,
    answerB: isA ? null : answer,
    bothAnswered: true,
    dareConfirmedAt: questionType == 'dare' ? DateTime(2026, 12, 13) : null,
  );
}

/// A finished game of five rounds: user-a told 2 truths and did 1 dare,
/// user-b told 1 truth and did 1 dare.
List<TruthOrDareRound> finishedGameRounds() => [
  finishedRound(
    id: 'r1',
    roundNumber: 1,
    activePartnerId: 'user-a',
    answer: 'Our first walk by the lagoon.',
  ),
  finishedRound(
    id: 'r2',
    roundNumber: 2,
    questionType: 'dare',
    answer: 'completed',
  ),
  finishedRound(
    id: 'r3',
    roundNumber: 3,
    activePartnerId: 'user-a',
    questionText: 'What is a habit of mine you secretly like?',
    answer: 'How you read the last page of a book first, every time.',
  ),
  finishedRound(
    id: 'r4',
    roundNumber: 4,
    answer: 'When you sang in the car.',
  ),
  finishedRound(
    id: 'r5',
    roundNumber: 5,
    activePartnerId: 'user-a',
    questionType: 'dare',
    answer: 'completed',
  ),
];

/// The result of a round and the end of the game, through the session
/// router, settled under reduced motion: the partner's truth, the dare as
/// the player who did it sees it, and a finished game.
Map<String, TruthOrDareShellScreen> truthOrDareEndScreens({
  String? partnerName = 'Ama',
}) => {
  'result_truth': routerScreen(
    truthOrDareSession(),
    partnerName: partnerName,
    rounds: [finishedRound()],
  ),
  'end': routerScreen(
    truthOrDareSession(status: 'completed', totalRounds: 5, currentRound: 5),
    partnerName: partnerName,
    rounds: finishedGameRounds(),
  ),
};

/// Every Truth or Dare screen a player can reach, settled under reduced
/// motion, by name: the turn screens (choosing, truth, dare, watching), the result (a truth, and a dare the player did), the end, the
/// invitations, an expired game, a failed read with Try again, the partner
/// being up, past games, the prompt list and the prompt form.
///
/// One list, so a check meant for every screen cannot miss one that a
/// later task adds to only one of the maps above.
///
/// The partner is named [partnerName]; null is a partner with no name
/// found, which the screens the session router hands a name to receive as
/// the router's own stand-in, the empty name.
Map<String, TruthOrDareShellScreen> truthOrDarePlayScreens({
  String? partnerName = 'Ama',
}) => {
  ...truthOrDareRoundScreens(partnerName: partnerName ?? ''),
  ...truthOrDareEndScreens(partnerName: partnerName),
  ...truthOrDareShellScreens(partnerName: partnerName),
  'error': (
    build: () => const TruthOrDareSessionRouterScreen(sessionId: 's1'),
    overrides: () => routerOverrides(null, sessionError: Exception('offline')),
    then: (tester) async {
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    },
  ),
};
