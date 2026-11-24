import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/games/data/models/game_session.dart';
import 'package:attune/features/games/platform/feel/game_tile.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/platform/shell/game_content_width.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:attune/features/games/truth_or_dare/data/models/custom_truth_or_dare_question.dart';
import 'package:attune/features/games/truth_or_dare/data/repositories/truth_or_dare_repository.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_tones.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/card_flip_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/custom_truth_or_dare_create_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/custom_truth_or_dare_list_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/dare_reveal_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/partner_watching_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_history_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_or_dare_session_router_screen.dart';
import 'package:attune/features/games/truth_or_dare/presentation/screens/truth_reveal_screen.dart';
import 'package:attune/features/games/truth_or_dare/truth_or_dare_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../platform/support/game_test_support.dart';
import 'truth_or_dare_fakes.dart';

/// One of Truth or Dare's screens, as a test pumps it.
typedef TruthOrDareShellScreen =
    ({
      Widget Function() build,
      List<Override> Function() overrides,
      Future<void> Function(WidgetTester tester)? then,
    });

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
/// on or decides on, past games, the prompt list and the prompt form.
Map<String, TruthOrDareShellScreen> truthOrDareShellScreens() => {
  'invite_sent': routerScreen(
    truthOrDareSession(status: 'invited', currentRound: 1),
  ),
  'invitation': routerScreen(
    truthOrDareSession(
      initiatorId: 'user-b',
      status: 'invited',
      currentRound: 1,
    ),
  ),
  'invitation_intimate': routerScreen(
    truthOrDareSession(
      initiatorId: 'user-b',
      tone: 'intimate',
      status: 'invited',
      currentRound: 1,
    ),
  ),
  'expired': routerScreen(truthOrDareSession(status: 'abandoned')),
  // Round 3, with no card drawn yet: the initiator, user-b, is up.
  'partner_up': routerScreen(truthOrDareSession(initiatorId: 'user-b')),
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
    overrides: promptListOverrides,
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
}) async {
  useSurface(tester, size);
  await tester.pumpWidget(
    gameHost(
      screen.build(),
      prefs: await testPrefs(),
      reduceMotion: reduceMotion,
      overrides: screen.overrides(),
      theme: theme,
    ),
  );
  await tester.pumpAndSettle();
  await screen.then?.call(tester);
}

/// The backdrop's colour at [y] on a screen [height] tall: Truth or Dare's
/// red at the top, fading to the ground a little past halfway.
Color truthOrDareBackdropAt(double y, double height) {
  final gradient = truthOrDareTheme.backdrop;
  final t = (y / height).clamp(0.0, 1.0);
  final stops = gradient.stops!;
  for (var i = 1; i < stops.length; i++) {
    if (t <= stops[i]) {
      final local = (t - stops[i - 1]) / (stops[i] - stops[i - 1]);
      return Color.lerp(gradient.colors[i - 1], gradient.colors[i], local)!;
    }
  }
  return gradient.colors.last;
}

/// Every word in a screen's body, and how well each can be read on what
/// it is drawn on.
///
/// This or That's shell test judges only the words straight on the
/// backdrop. Truth or Dare's lists and forms put most of their words on
/// dark panels, chips and fields, where a widget that forgot the game is
/// dark would draw the app's dark ink: so each word here is judged against
/// the surface under it -- its nearest filled box or Material, laid over
/// whatever is under that, down to the backdrop at the top of its line.
/// A white button or tile face is a surface like any other.
///
/// [needed] is the WCAG bar for the text's size. Straight on the backdrop
/// it is lowered to what white reaches at that spot: just under the header
/// the red is light enough that nothing reaches 4.5:1, and there white,
/// the most readable ink, is what a screen can do.
List<({String text, double contrast, double needed})> truthOrDareInkWhereItSits(
  WidgetTester tester,
) {
  final height = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  final found = <({String text, double contrast, double needed})>[];
  final body = find.byType(GameContentWidth);
  final texts = find.descendant(of: body, matching: find.byType(RichText));
  for (final element in texts.evaluate()) {
    // The fills under the text, nearest first, down to the first opaque one.
    final fills = <Color>[];
    element.visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      if (widget is GameContentWidth) return false;
      Color? fill;
      if (widget is DecoratedBox) {
        final decoration = widget.decoration;
        if (decoration is BoxDecoration) fill = decoration.color;
        if (decoration is ShapeDecoration) fill = decoration.color;
      } else if (widget is Material &&
          widget.type != MaterialType.transparency) {
        fill = widget.color;
      }
      if (fill != null && fill.a > 0) {
        fills.add(fill);
        if (fill.a >= 1) return false;
      }
      return true;
    });

    final rich = element.widget as RichText;
    final text = rich.text.toPlainText();
    if (text.trim().isEmpty) continue;
    final isIcon = text.runes.every(
      (rune) => (rune >= 0xE000 && rune <= 0xF8FF) || rune >= 0xF0000,
    );
    if (isIcon) continue;

    final rect = tester.getRect(find.byElementPredicate((e) => e == element));
    // The lighter end of the line's height is the harder one to read on.
    final backdrop = truthOrDareBackdropAt(rect.top, height);
    var surface = backdrop;
    for (final fill in fills.reversed) {
      surface = Color.alphaBlend(fill, surface);
    }

    final style = rich.text.style;
    final ink = style?.color ?? const Color(0xFF000000);
    final seen = contrast(Color.alphaBlend(ink, surface), surface);
    final size = style?.fontSize ?? 14;
    final bold = (style?.fontWeight?.value ?? 400) >= 700;
    final large = size >= 24 || (size >= 18.66 && bold);
    final bar = large ? 3.0 : 4.5;
    final best = contrast(GameTheme.onGround, backdrop);
    found.add((
      text: text,
      contrast: seen,
      needed: fills.isEmpty && best < bar ? best : bar,
    ));
  }
  return found;
}

/// The open dialog is in the game's dark theme, and its [texts] can be
/// read on it: the surface is dark (a dialog that forgot the game, in a
/// light app, is light and readable in its own way), and each text is in
/// the dialog and reaches 4.5:1 on it.
void expectDialogReadable(WidgetTester tester, List<String> texts) {
  final dialog = find.byType(Dialog);
  expect(dialog, findsOneWidget);
  final surface =
      tester
          .widgetList<Material>(
            find.descendant(of: dialog, matching: find.byType(Material)),
          )
          .firstWhere(
            (material) =>
                material.type != MaterialType.transparency &&
                material.color != null &&
                material.color!.a > 0,
          )
          .color!;
  expect(
    surface.computeLuminance(),
    lessThan(0.05),
    reason: 'the dialog is drawn in the game\'s dark theme',
  );
  expect(texts, isNotEmpty);
  for (final text in texts) {
    final words = find.descendant(
      of: find.descendant(of: dialog, matching: find.text(text)),
      matching: find.byType(RichText),
    );
    expect(words, findsOneWidget, reason: text);
    final ink =
        tester.widget<RichText>(words).text.style?.color ??
        const Color(0xFF000000);
    expect(
      contrast(Color.alphaBlend(ink, surface), surface),
      greaterThanOrEqualTo(4.5),
      reason: '"$text" on the dialog',
    );
  }
}

/// Round 3 of 10's truth for user-a, partner A, in Connecting.
TruthRevealScreen truthOnRound({
  String partnerName = 'Ama',
  bool isCustom = false,
}) => TruthRevealScreen(
  sessionId: 's1',
  roundId: 'r3',
  roundNumber: 3,
  totalRounds: 10,
  tone: 'connecting',
  isPartnerA: true,
  partnerName: partnerName,
  questionText: 'What made you smile today?',
  isCustom: isCustom,
  customQuestionId: isCustom ? 'c1' : null,
);

/// Round 3 of 10's dare for user-a, partner A, in Connecting.
DareRevealScreen dareOnRound({
  String partnerName = 'Ama',
  bool isCustom = false,
}) => DareRevealScreen(
  sessionId: 's1',
  roundId: 'r3',
  roundNumber: 3,
  totalRounds: 10,
  tone: 'connecting',
  isPartnerA: true,
  partnerName: partnerName,
  dareText: 'Do your best impression of me.',
  isCustom: isCustom,
  customQuestionId: isCustom ? 'c1' : null,
);

/// user-a watching the partner's round 3 of 10, a [questionType].
PartnerWatchingScreen watchingRound({
  String partnerName = 'Ama',
  String questionType = 'truth',
}) => PartnerWatchingScreen(
  sessionId: 's1',
  roundId: 'r3',
  roundNumber: 3,
  totalRounds: 10,
  tone: 'connecting',
  isPartnerA: true,
  partnerName: partnerName,
  questionType: questionType,
  content:
      questionType == 'dare'
          ? 'Do your best impression of me.'
          : 'What made you smile today?',
  hasAnswered: false,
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

/// The three screens of a round in play, settled under reduced motion: the
/// truth (an answer typed), the dare (with the swap still to use, and
/// used), and watching the partner's truth.
Map<String, TruthOrDareShellScreen> truthOrDareRoundScreens({
  String partnerName = 'Ama',
}) => {
  // With an answer typed, as a player sees it before sending: the hint is
  // judged by the round test's own look at the field.
  'truth': (
    build: () => truthOnRound(partnerName: partnerName),
    overrides: () => roundOverrides(FakeTruthOrDareRoundCalls()),
    then: (tester) async {
      final field = find.byType(TextField);
      expect(field, findsOneWidget);
      await tester.enterText(field, 'The way you laughed at breakfast.');
      await tester.pumpAndSettle();
    },
  ),
  'dare': (
    build: () => dareOnRound(partnerName: partnerName),
    overrides: () => roundOverrides(FakeTruthOrDareRoundCalls()),
    then: null,
  ),
  'dare_swapped': (
    build: () => dareOnRound(partnerName: partnerName),
    overrides: () => roundOverrides(FakeTruthOrDareRoundCalls(skipsUsed: 1)),
    then: null,
  ),
  'watching': (
    build: () => watchingRound(partnerName: partnerName),
    overrides: () => roundOverrides(FakeTruthOrDareRoundCalls()),
    then: null,
  ),
};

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
  'result_dare_self': routerScreen(
    truthOrDareSession(),
    partnerName: partnerName,
    rounds: [
      finishedRound(
        questionType: 'dare',
        activePartnerId: 'user-a',
        answer: 'completed',
      ),
    ],
  ),
  'end': routerScreen(
    truthOrDareSession(status: 'completed', totalRounds: 5, currentRound: 5),
    partnerName: partnerName,
    rounds: finishedGameRounds(),
  ),
};

/// A tutorial store that has seen every game's tutorial, so a screen pumped
/// with fresh preferences opens without the coach over it.
class _TutorialSeen extends GameCoachStore {
  _TutorialSeen(super.prefs);

  @override
  bool seen(String gameType) => true;
}

/// The card flip for user-a on round 3 of 10, partner A, in Connecting.
CardFlipScreen flipOnRound({String partnerName = 'Ama'}) => CardFlipScreen(
  sessionId: 's1',
  roundNumber: 3,
  totalRounds: 10,
  tone: 'connecting',
  isPartnerA: true,
  partnerName: partnerName,
  activePartnerId: 'user-a',
);

/// The card flip, its tutorial already seen, settled under reduced motion:
/// face down, and turned to land on a truth and on a dare.
Map<String, TruthOrDareShellScreen> truthOrDareFlipScreens({
  String partnerName = 'Ama',
}) {
  TruthOrDareShellScreen flip({String? landsOn}) => (
    build: () => flipOnRound(partnerName: partnerName),
    overrides: () {
      final repository = MockTruthOrDareRepository();
      flipAnswers(repository, types: [landsOn ?? 'truth']);
      return [
        ...truthOrDareOverrides(repository: repository),
        gameCoachStoreProvider.overrideWith(
          (ref) => _TutorialSeen(ref.watch(sharedPreferencesProvider)),
        ),
      ];
    },
    then:
        landsOn == null
            ? null
            : (tester) async {
              final card = find.descendant(
                of: find.byType(CardFlipScreen),
                matching: find.byType(GameTile),
              );
              expect(card, findsOneWidget);
              await tester.tap(card);
              await tester.pumpAndSettle();
              expect(
                find.text(landsOn == 'dare' ? 'DARE' : 'TRUTH'),
                findsOneWidget,
              );
            },
  );
  return {
    'flip_face_down': flip(),
    'flip_truth': flip(landsOn: 'truth'),
    'flip_dare': flip(landsOn: 'dare'),
  };
}

/// Every Truth or Dare screen a player can reach, settled under reduced
/// motion, by name: the flip in its three states, the truth (empty and
/// with an answer typed), the dare (with its swap, and with it used),
/// watching, the result (a truth, and a dare the player did), the end, the
/// invitations, an expired game, a failed read with Try again, the partner
/// being up, past games, the prompt list and the prompt form.
///
/// One list, so a check meant for every screen cannot miss one that a
/// later task adds to only one of the maps above.
Map<String, TruthOrDareShellScreen> truthOrDarePlayScreens() => {
  ...truthOrDareFlipScreens(),
  ...truthOrDareRoundScreens(),
  // The truth as a player first sees it: the hint in the field.
  'truth_empty': (
    build: () => truthOnRound(),
    overrides: () => roundOverrides(FakeTruthOrDareRoundCalls()),
    then: null,
  ),
  ...truthOrDareEndScreens(),
  ...truthOrDareShellScreens(),
  'error': (
    build: () => const TruthOrDareSessionRouterScreen(sessionId: 's1'),
    overrides: () => routerOverrides(null, sessionError: Exception('offline')),
    then: (tester) async {
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    },
  ),
};
