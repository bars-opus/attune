import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/game_prefs.dart';
import 'package:attune/features/games/this_or_that/presentation/providers/this_or_that_providers.dart';
import 'package:attune/features/games/this_or_that/presentation/screens/question_screen.dart';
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
    totalRounds: 10,
    partnerName: 'Ama',
    // Long enough ago that the nudge is offered.
    lockedAt: DateTime.now().subtract(const Duration(hours: 3)),
  );

  // All at once (owner 2026-12-13): a pick is made on the question; the
  // waiting screen has no change-pick and there is no next-card chooser.
  QuestionScreen question() => QuestionScreen(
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
    'picking a card on a question': (
      screen: question,
      act: (tester) async {
        await tester.tap(find.byKey(const Key('tot-card-b')));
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
  };

  test('the two sites are each checked below', () {
    expect(sites, hasLength(2));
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
