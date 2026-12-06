import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/question_source_screen.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/waiting_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../platform/support/game_test_support.dart';
import 'support/this_or_that_fakes.dart';

/// The game's settings sheet, as a device remembers it.
const Map<String, Map<String, Object>> _switches = {
  'both on': {},
  'Sound effects off': {GamePrefsNotifier.soundKey: false},
  'Vibration off': {GamePrefsNotifier.hapticsKey: false},
};

/// What a site produced: the clips played and the taps felt.
typedef _Felt = ({List<AppSound> sounds, int selection, int light, int medium});

_Felt _felt(FakeSoundService sound, FakeHaptics haptics) => (
  sounds: List.of(sound.played),
  selection: haptics.selectionCount,
  light: haptics.lightCount,
  medium: haptics.mediumCount,
);

void main() {
  late MockThisOrThatRepository repository;

  setUp(() {
    repository = MockThisOrThatRepository();
    when(
      () => repository.submitAnswer(
        roundId: any(named: 'roundId'),
        userId: any(named: 'userId'),
        choice: any(named: 'choice'),
        isPartnerA: any(named: 'isPartnerA'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => repository.sendReminder(any(), any()),
    ).thenAnswer((_) async => true);
    when(
      () => repository.prepareNextRound(
        sessionId: any(named: 'sessionId'),
        roundNumber: any(named: 'roundNumber'),
        source: any(named: 'source'),
        customOwnerId: any(named: 'customOwnerId'),
      ),
    ).thenAnswer((_) async => false);
  });

  /// Pumps [screen] on a device that remembers [stored], runs [act], and
  /// says what the phone played and felt while it ran.
  Future<_Felt> feel(
    WidgetTester tester,
    Widget screen, {
    required Map<String, Object> stored,
    required Future<void> Function() act,
  }) async {
    useSurface(tester, phone);
    final sound = FakeSoundService();
    final haptics = FakeHaptics();
    await tester.pumpWidget(
      gameHost(
        screen,
        prefs: await testPrefs(stored),
        sound: sound,
        haptics: haptics,
        reduceMotion: true,
        overrides: [
          thisOrThatRepositoryProvider.overrideWithValue(repository),
          currentUserIdProvider.overrideWithValue('user-a'),
        ],
      ),
    );
    await tester.pumpAndSettle();
    // Nothing is felt before the site under test runs.
    expect(_felt(sound, haptics).sounds, isEmpty);
    await act();
    return _felt(sound, haptics);
  }

  WaitingScreen waiting() => WaitingScreen(
    sessionId: 'session-1',
    roundId: 'round-3',
    questionText: 'Friday night: stay in or go out?',
    userChoice: 'a',
    userChoiceText: 'Stay in',
    userChoiceEmoji: '🛋️',
    optionA: 'Stay in',
    optionB: 'Go out',
    emojiA: '🛋️',
    emojiB: '✨',
    roundNumber: 3,
    totalRounds: 10,
    isPartnerA: true,
    partnerName: 'Ama',
    // Long enough ago that the nudge is offered.
    answeredAt: DateTime.now().subtract(const Duration(hours: 3)),
  );

  const chooser = QuestionSourceScreen(
    sessionId: 'session-1',
    nextRound: 4,
    totalRounds: 10,
    isChooser: true,
    chooserName: 'You',
    currentUserId: 'user-a',
    partnerUserId: 'user-b',
    partnerName: 'Ama',
  );

  /// Each site, and what it produced before it was routed through the
  /// game's settings: the expectation with both switches on.
  final sites = <
    String,
    ({
      Widget Function() screen,
      Future<void> Function(WidgetTester tester) act,
      _Felt before,
    })
  >{
    'changing a pick on the waiting screen': (
      screen: waiting,
      act: (tester) async {
        await tester.tap(find.text('Change my pick'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Go out'));
        await tester.tap(find.text('Go out'));
        await tester.pump();
        await tester.pump();
      },
      before: (sounds: [AppSound.gameTap], selection: 1, light: 0, medium: 0),
    ),
    'nudging from the waiting screen': (
      screen: waiting,
      act: (tester) async {
        await tester.ensureVisible(find.text('Nudge Ama'));
        await tester.tap(find.text('Nudge Ama'));
        await tester.pump();
        await tester.pump();
        expect(find.text('A gentle nudge was sent to Ama.'), findsOneWidget);
      },
      before: (sounds: const [], selection: 0, light: 1, medium: 0),
    ),
    'choosing the next card': (
      screen: () => chooser,
      act: (tester) async {
        await tester.tap(find.text('Preset deck'));
        await tester.pump();
        await tester.pump();
      },
      before: (sounds: [AppSound.gameTap], selection: 1, light: 0, medium: 0),
    ),
  };

  test('the three sites are each checked below', () {
    expect(sites, hasLength(3));
    expect(_switches, hasLength(3));
  });

  for (final MapEntry(key: site, value: run) in sites.entries) {
    group(site, () {
      for (final MapEntry(key: setting, value: stored) in _switches.entries) {
        testWidgets(setting, (tester) async {
          final felt = await feel(
            tester,
            run.screen(),
            stored: stored,
            act: () => run.act(tester),
          );

          final before = run.before;
          final soundOn = stored[GamePrefsNotifier.soundKey] != false;
          final hapticsOn = stored[GamePrefsNotifier.hapticsKey] != false;
          // Both on is the control: exactly what the site produced before.
          expect(felt.sounds, soundOn ? before.sounds : isEmpty);
          expect(felt.selection, hapticsOn ? before.selection : 0);
          expect(felt.light, hapticsOn ? before.light : 0);
          expect(felt.medium, hapticsOn ? before.medium : 0);
        });
      }
    });
  }
}
