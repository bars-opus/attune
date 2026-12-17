import 'dart:async';
import 'dart:io';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/shell/game_coach.dart';
import 'package:attune/features/games/this_or_that/data/models/game_round.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_play_state.dart';
import 'package:attune/features/games/this_or_that/data/models/this_or_that_session.dart';
import 'package:attune/features/games/this_or_that/data/repositories/this_or_that_repository.dart';
import 'package:attune/features/games/this_or_that/data/services/this_or_that_answer_outbox.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/answer_flow_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/end_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/question_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/reveal_reel.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/reveal_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/session_detail_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/session_history_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/this_or_that_session_router_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/waiting_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/widgets/this_or_that_pick_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:attune/features/games/presentation/providers/game_session_live_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

class _MockRepository extends Mock implements ThisOrThatRepository {}

/// The device's preferences: the shell's sound and haptics settings, and
/// This or That's tutorial marked seen so it is not in the way here. The
/// tutorial is tested in this_or_that/this_or_that_question_test.dart.
late SharedPreferences _prefs;

class _MemoryAnswerOutbox implements ThisOrThatAnswerOutbox {
  final Map<String, PendingThisOrThatAnswer> pending = {};

  String _key(String userId, String roundId) => '$userId:$roundId';

  @override
  Future<PendingThisOrThatAnswer?> read({
    required String userId,
    required String roundId,
  }) async => pending[_key(userId, roundId)];

  @override
  Future<void> remove({required String userId, required String roundId}) async {
    pending.remove(_key(userId, roundId));
  }

  @override
  Future<void> save({
    required String userId,
    required String roundId,
    required String choice,
  }) async {
    pending[_key(userId, roundId)] = PendingThisOrThatAnswer(
      roundId: roundId,
      choice: choice,
      savedAt: DateTime.now(),
    );
  }
}

void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// The waiting screen under test, with the fields every case shares.
WaitingScreen _waiting() => const WaitingScreen(
  sessionId: 'session-1',
  totalRounds: 10,
  partnerName: 'Ama',
);

Widget _wrap({
  required Widget child,
  required ThisOrThatRepository repository,
  Brightness brightness = Brightness.light,
  FakeSoundService? sounds,
  FakeHaptics? haptics,
  ThisOrThatAnswerOutbox? answerOutbox,
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
      thisOrThatRepositoryProvider.overrideWithValue(repository),
      thisOrThatAnswerOutboxProvider.overrideWithValue(
        answerOutbox ?? _MemoryAnswerOutbox(),
      ),
      currentUserIdProvider.overrideWithValue('user-a'),
      soundServiceProvider.overrideWithValue(sounds ?? FakeSoundService()),
      hapticsProvider.overrideWithValue(haptics ?? FakeHaptics()),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode:
          brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 844),
          disableAnimations: true,
        ),
        child: child,
      ),
    ),
  );
}

QuestionScreen _question() => QuestionScreen(
  roundId: 'round-3',
  questionText: 'Friday night: stay in or go out?',
  optionA: 'Stay in',
  optionB: 'Go out',
  emojiA: '🛋️',
  emojiB: '✨',
  roundNumber: 3,
  totalRounds: 10,
  tone: 'playful',
  partnerName: 'Ama',
  picked: null,
  onPick: (_) {},
  partnerLockedIn: false,
);

/// The answering flow (all at once, owner 2026-12-13) on rounds 3 and 4.
ThisOrThatAnswerFlow _flow() => ThisOrThatAnswerFlow(
  sessionId: 'session-1',
  rounds: [
    for (final n in [3, 4])
      GameRound(
        id: 'round-$n',
        sessionId: 'session-1',
        roundNumber: n,
        questionText: 'Friday night: stay in or go out?',
        optionA: 'Stay in',
        optionB: 'Go out',
        emojiA: '🛋️',
        emojiB: '✨',
        bothAnswered: false,
      ),
  ],
  isPartnerA: true,
  tone: 'playful',
  partnerName: 'Ama',
  playState: null,
);

void main() {
  late _MockRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      GameCoachStore.key('this_or_that'): true,
    });
    _prefs = await SharedPreferences.getInstance();
  });

  setUp(() {
    repository = _MockRepository();
    when(
      () => repository.submitAnswer(
        roundId: any(named: 'roundId'),
        userId: any(named: 'userId'),
        choice: any(named: 'choice'),
        isPartnerA: any(named: 'isPartnerA'),
      ),
    ).thenAnswer((_) async {});
    when(() => repository.lockIn(any())).thenAnswer((_) async => false);
    when(
      () => repository.markRevealSeen(any()),
    ).thenAnswer((_) async => true);
  });

  testWidgets('question reads as a two-sided game and shows round progress', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(_wrap(child: _question(), repository: repository));
    await tester.pump();

    // The two side-by-side cards became one tabbed card: the question
    // lives INSIDE it, and the options are the left and right tabs. The
    // behaviour under test is unchanged -- the round reads as a
    // two-sided game and shows its progress -- so only the hooks move.
    // The round rolls under the gear, read out whole (owner 2026-12-13:
    // as in Truth or Dare, no progress bar).
    expect(find.byKey(const Key('tot-round-count')), findsOneWidget);
    expect(find.bySemanticsLabel('Round 3 of 10'), findsOneWidget);
    expect(find.text('Friday night: stay in or go out?'), findsOneWidget);
    expect(find.byType(ThisOrThatPickCards), findsOneWidget);
    expect(find.text('THIS'), findsOneWidget);
    expect(find.text('THAT'), findsOneWidget);
    expect(
      find.text('Your answers stay hidden until you have both locked in.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a pick gives feedback and submits the option key', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    final sounds = FakeSoundService();
    final haptics = FakeHaptics();
    await tester.pumpWidget(
      _wrap(
        child: _flow(),
        repository: repository,
        sounds: sounds,
        haptics: haptics,
      ),
    );
    await tester.pump();

    // All at once: the tap is the pick; it is sent at once.
    await tester.tap(find.text('THAT'));
    await tester.pump();
    expect(sounds.played, [AppSound.gameTap]);
    expect(haptics.selectionCount, 1);
    await tester.pump();
    verify(
      () => repository.submitAnswer(
        roundId: 'round-3',
        userId: 'user-a',
        choice: 'b',
        isPartnerA: true,
      ),
    ).called(1);
  });

  testWidgets('a network failure keeps the pick in the local outbox', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    final outbox = _MemoryAnswerOutbox();
    when(
      () => repository.submitAnswer(
        roundId: any(named: 'roundId'),
        userId: any(named: 'userId'),
        choice: any(named: 'choice'),
        isPartnerA: any(named: 'isPartnerA'),
      ),
    ).thenThrow(const SocketException('offline'));

    await tester.pumpWidget(
      _wrap(child: _flow(), repository: repository, answerOutbox: outbox),
    );
    await tester.pump();
    await tester.tap(find.text('THIS'));
    await tester.pumpAndSettle();

    // Kept on the phone, and said on the next question.
    expect(outbox.pending['user-a:round-3']?.choice, 'a');
    expect(find.byKey(const Key('answer-waiting-to-connect')), findsOneWidget);
    expect(find.textContaining('saved on this device'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a restored offline pick retries automatically', (tester) async {
    _usePhoneViewport(tester);
    final outbox = _MemoryAnswerOutbox();
    await outbox.save(userId: 'user-a', roundId: 'round-3', choice: 'b');

    await tester.pumpWidget(
      _wrap(child: _flow(), repository: repository, answerOutbox: outbox),
    );
    await tester.pumpAndSettle();

    expect(outbox.pending, isEmpty);
    verify(
      () => repository.submitAnswer(
        roundId: 'round-3',
        userId: 'user-a',
        choice: 'b',
        isPartnerA: true,
      ),
    ).called(1);
    expect(tester.takeException(), isNull);
  });

  // Stories Wave 3: the shell keeps this screen mounted behind the privacy
  // cover; the retry waits for Attune to be on screen, as the remount did.
  testWidgets('a queued pick does not retry while Attune is covered; it '
      'retries at once on return', (tester) async {
    _usePhoneViewport(tester);
    final outbox = _MemoryAnswerOutbox();
    var offline = true;
    var attempts = 0;
    when(
      () => repository.submitAnswer(
        roundId: any(named: 'roundId'),
        userId: any(named: 'userId'),
        choice: any(named: 'choice'),
        isPartnerA: any(named: 'isPartnerA'),
      ),
    ).thenAnswer((_) async {
      attempts++;
      if (offline) throw const SocketException('offline');
    });

    await tester.pumpWidget(
      _wrap(child: _flow(), repository: repository, answerOutbox: outbox),
    );
    await tester.pump();
    await tester.tap(find.text('THIS'));
    await tester.pump();
    await tester.pump();
    expect(attempts, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    offline = false;
    await tester.pump(const Duration(seconds: 65));
    expect(attempts, 1, reason: 'no retry while covered');

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(attempts, 2);
    expect(outbox.pending, isEmpty);
  });

  testWidgets('waiting hands off to the chat instead of spinning forever', (
    tester,
  ) async {
    // The round is answered and saved; the game is with the partner, who
    // may answer in an hour. Holding the player on a spinner until then
    // made the game feel broken -- the chat card carries the state.
    //
    // Pushed onto a host route rather than being the home widget: a root
    // route has nothing to pop back to, so maybePop is a no-op and the
    // test would pass whatever the screen did.
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      _wrap(
        repository: repository,
        child: Navigator(
          onGenerateRoute:
              (_) => MaterialPageRoute<void>(
                builder:
                    (context) => Scaffold(
                      body: Center(
                        child: ElevatedButton(
                          onPressed:
                              () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => _waiting(),
                                ),
                              ),
                          child: const Text('host'),
                        ),
                      ),
                    ),
              ),
        ),
      ),
    );
    await tester.tap(find.text('host'));
    await tester.pumpAndSettle();
    expect(find.text('host'), findsNothing);

    // Still there a moment later: the wait is not swallowed.
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('host'), findsNothing);

    await tester.pump(const Duration(seconds: 20));
    await tester.pumpAndSettle();
    expect(
      find.text('host'),
      findsOneWidget,
      reason: 'the round never handed off to the chat',
    );
  });

  testWidgets('match reveal stages both named picks without phone overflow', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      _wrap(
        repository: repository,
        brightness: Brightness.dark,
        child: RevealScreen(
          questionText: 'Pick the perfect slow morning',
          userChoice: 'a',
          userChoiceText: 'Coffee in bed',
          userChoiceEmoji: '☕',
          partnerChoice: 'a',
          partnerChoiceText: 'Coffee in bed',
          partnerChoiceEmoji: '☕',
          partnerName: 'Ama',
          roundNumber: 4,
          totalRounds: 10,
          isMatch: true,
          onNext: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('YOU'), findsOneWidget);
    expect(find.text('AMA'), findsOneWidget);
    expect(find.text('Same wavelength'), findsOneWidget);
    expect(find.text('Next round'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reveal ignores repeated next taps while advancing', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    final advance = Completer<void>();
    var advanceCount = 0;
    await tester.pumpWidget(
      _wrap(
        repository: repository,
        child: RevealScreen(
          questionText: 'Pick the perfect slow morning',
          userChoice: 'a',
          userChoiceText: 'Coffee in bed',
          userChoiceEmoji: '☕',
          partnerChoice: 'b',
          partnerChoiceText: 'A sunrise walk',
          partnerChoiceEmoji: '🌅',
          partnerName: 'Ama',
          roundNumber: 4,
          totalRounds: 10,
          isMatch: false,
          onNext: () {
            advanceCount++;
            return advance.future;
          },
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Next round'));
    await tester.tap(find.text('Next round'), warnIfMissed: false);
    await tester.pump();
    expect(advanceCount, 1);

    advance.complete();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a reveal watched again replays no feedback',
    (tester) async {
      _usePhoneViewport(tester);
      final sounds = FakeSoundService();
      final haptics = FakeHaptics();
      await tester.pumpWidget(
        _wrap(
          repository: repository,
          sounds: sounds,
          haptics: haptics,
          child: RevealScreen(
            questionText: 'Pick the perfect slow morning',
            userChoice: 'a',
            userChoiceText: 'Coffee in bed',
            userChoiceEmoji: '☕',
            partnerChoice: 'a',
            partnerChoiceText: 'Coffee in bed',
            partnerChoiceEmoji: '☕',
            partnerName: 'Ama',
            roundNumber: 3,
            totalRounds: 10,
            isMatch: true,
            celebrate: false,
            nextLabel: 'Next answer',
            onNext: () {},
          ),
        ),
      );
      await tester.pump();

      expect(sounds.played, isEmpty);
      expect(haptics.mediumCount, 0);
      expect(find.text('Next answer'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test('redacted round exposes answer presence without the partner choice', () {
    final round = GameRound.fromJson({
      'id': 'round-2',
      'session_id': 'session-1',
      'round_number': 2,
      'question_id': 'question-2',
      'answer_a': null,
      'answer_b': null,
      'has_answer_a': false,
      'has_answer_b': true,
      'both_answered': false,
      'game_questions': {
        'question_text': 'Morning or midnight?',
        'option_a': 'Morning',
        'option_b': 'Midnight',
      },
    });

    expect(round.answerB, isNull);
    expect(round.hasUserBAnswered, isTrue);
    expect(round.bothAnswered, isFalse);
  });

  testWidgets('recap labels the current player correctly for partner B', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    final session = ThisOrThatSession(
      id: 'session-1',
      relationshipId: 'relationship-1',
      initiatorId: 'user-a',
      tone: 'connecting',
      status: 'completed',
      totalRounds: 1,
      currentRound: 1,
      matchCount: 0,
      totalRoundsCompleted: 1,
      createdAt: DateTime(2026, 9, 1),
    );
    final round = GameRound(
      id: 'round-1',
      sessionId: session.id,
      roundNumber: 1,
      answerA: 'a',
      answerB: 'b',
      bothAnswered: true,
      questionText: 'Breakfast or dinner date?',
      optionA: 'Breakfast together',
      optionB: 'Dinner together',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('user-b'),
          sessionProvider.overrideWith((_, __) async => session),
          sessionRoundsProvider.overrideWith((_, __) async => [round]),
          relationshipMembersProvider.overrideWith(
            (_, __) async => (userA: 'user-a', userB: 'user-b'),
          ),
        ],
        child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          home: const SessionDetailScreen(sessionId: 'session-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final yourPick = tester.getTopLeft(find.text('Dinner together'));
    final partnerPick = tester.getTopLeft(find.text('Breakfast together'));
    expect(yourPick.dx, lessThan(partnerPick.dx));
    // Each pick is the game's playing card, on its own side: partner B
    // chose THAT, partner A THIS (owner 2026-12-13).
    expect(find.byType(ThisOrThatCard), findsNWidgets(2));
    expect(find.text('THAT'), findsOneWidget);
    expect(find.text('THIS'), findsOneWidget);
    expect(
      tester.getCenter(find.text('THAT')).dx,
      lessThan(tester.getCenter(find.text('THIS')).dx),
    );
    expect(find.bySemanticsLabel('You: Dinner together'), findsOneWidget);
    expect(find.text('A game worth talking about'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('history keeps its loading state until the first page resolves', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    final history = Completer<List<ThisOrThatSession>>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          completedSessionsProvider.overrideWith((_) => history.future),
        ],
        child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          home: const SessionHistoryScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const Key('this-or-that-history-loading')),
      findsOneWidget,
    );
    expect(find.text('Your reveals will live here'), findsNothing);

    history.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('Your reveals will live here'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long wait after locking in offers a reminder at once', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      _wrap(
        repository: repository,
        child: WaitingScreen(
          sessionId: 'session-1',
          totalRounds: 10,
          partnerName: 'Ama',
          lockedAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Nudge Ama'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('end screen celebrates every score without calling it a loss', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      _wrap(
        repository: repository,
        child: EndScreen(
          matchCount: 3,
          totalRounds: 10,
          mostInterestingPick: const {
            'question_text': 'Beach morning or city night?',
            'answer_a_text': 'Beach morning',
            'answer_b_text': 'City night',
            'answer_a_emoji': '🌊',
            'answer_b_emoji': '🌃',
          },
          onPlayAgain: () {},
          onTryAnotherGame: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Full of surprises'), findsOneWidget);
    expect(find.text('Talk about this one'.toUpperCase()), findsOneWidget);
    expect(find.text('Play again'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    expect(find.textContaining('lost'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  // The router, all at once (owner 2026-12-13).
  group('the router', () {
    ThisOrThatSession session(String status) => ThisOrThatSession(
      id: 'session-final',
      relationshipId: 'relationship-1',
      initiatorId: 'user-a',
      tone: 'connecting',
      status: status,
      totalRounds: 2,
      currentRound: 1,
      matchCount: 0,
      totalRoundsCompleted: 0,
      createdAt: DateTime(2026, 9, 1),
    );
    List<GameRound> rounds({required bool revealed}) => [
      for (final n in [1, 2])
        GameRound(
          id: 'round-$n',
          sessionId: 'session-final',
          roundNumber: n,
          answerA: revealed ? 'a' : null,
          answerB: revealed ? (n == 1 ? 'a' : 'b') : null,
          bothAnswered: revealed,
          questionText: 'Sunrise or sunset $n?',
          optionA: 'Sunrise',
          optionB: 'Sunset',
        ),
    ];

    Future<void> open(
      WidgetTester tester, {
      required String status,
      required ThisOrThatPlayState playState,
      bool settle = true,
    }) async {
      _usePhoneViewport(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(_prefs),
            thisOrThatRepositoryProvider.overrideWithValue(repository),
            thisOrThatAnswerOutboxProvider.overrideWithValue(
              _MemoryAnswerOutbox(),
            ),
            currentUserIdProvider.overrideWithValue('user-a'),
            soundServiceProvider.overrideWithValue(FakeSoundService()),
            hapticsProvider.overrideWithValue(FakeHaptics()),
            sessionProvider.overrideWith((_, __) async => session(status)),
            sessionRoundsProvider.overrideWith(
              (_, __) async => rounds(revealed: status == 'completed'),
            ),
            thisOrThatPlayStateProvider.overrideWith(
              (_, __) async => playState,
            ),
            partnerNameProvider.overrideWith((_) async => 'Ama'),
            relationshipMembersProvider.overrideWith(
              (_, __) async => (userA: 'user-a', userB: 'user-b'),
            ),
            gameSessionLiveProvider.overrideWith(
              (_, __) => const Stream<void>.empty(),
            ),
          ],
          child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.lightTheme,
            home: const ThisOrThatSessionRouterScreen(
              sessionId: 'session-final',
            ),
          ),
        ),
      );
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        // The waiting mark breathes for as long as the wait lasts: frames
        // enough for the reads, never a settle.
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
    }

    testWidgets('active and not locked opens the answering', (tester) async {
      await open(
        tester,
        status: 'active',
        playState: const ThisOrThatPlayState(
          myAnsweredCount: 0,
          partnerAnsweredCount: 0,
        ),
      );

      expect(find.byType(ThisOrThatAnswerFlow), findsOneWidget);
      expect(find.text('Sunrise or sunset 1?'), findsOneWidget);
    });

    testWidgets('locked opens waiting', (tester) async {
      await open(
        tester,
        status: 'active',
        playState: ThisOrThatPlayState(
          myAnsweredCount: 2,
          partnerAnsweredCount: 1,
          myLockedAt: DateTime.now(),
        ),
        settle: false,
      );

      expect(find.byType(WaitingScreen), findsOneWidget);
      expect(find.textContaining('The reveal opens'), findsOneWidget);
      expect(find.textContaining('has answered'), findsNothing);
    });

    testWidgets('completed and unseen opens the reel and marks it seen once', (
      tester,
    ) async {
      await open(
        tester,
        status: 'completed',
        playState: ThisOrThatPlayState(
          myAnsweredCount: 2,
          partnerAnsweredCount: 2,
          myLockedAt: DateTime.now(),
          partnerLockedAt: DateTime.now(),
        ),
      );

      expect(find.byType(ThisOrThatRevealReel), findsOneWidget);
      expect(find.text('Sunrise or sunset 1?'), findsOneWidget);
      await tester.tap(find.text('Next answer'));
      await tester.pumpAndSettle();
      expect(find.text('Sunrise or sunset 2?'), findsOneWidget);
      verify(() => repository.markRevealSeen('session-final')).called(1);

      await tester.tap(find.text('See our result'));
      await tester.pumpAndSettle();
      expect(find.byType(EndScreen), findsOneWidget);
      expect(find.byType(ThisOrThatRevealReel), findsNothing);
      verifyNever(() => repository.markRevealSeen(any()));
    });

    testWidgets('completed and seen opens the end without the reel', (
      tester,
    ) async {
      await open(
        tester,
        status: 'completed',
        playState: ThisOrThatPlayState(
          myAnsweredCount: 2,
          partnerAnsweredCount: 2,
          myLockedAt: DateTime.now(),
          partnerLockedAt: DateTime.now(),
          myRevealSeenAt: DateTime.now(),
        ),
      );

      expect(find.byType(EndScreen), findsOneWidget);
      expect(find.byType(ThisOrThatRevealReel), findsNothing);
      verifyNever(() => repository.markRevealSeen(any()));
    });
  });
}
