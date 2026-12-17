import 'dart:async';
import 'dart:io';

import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/ui/feedback/sound_service.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_landing_page.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/platform/shell/game_session_gate.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_state.dart';
import 'package:attune/features/games/word_hunt/domain/word_hunt_strings.dart';
import 'package:attune/features/games/word_hunt/models/word_hunt_models.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_game_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_hunt_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_invitation_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_result_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_start_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/screens/word_hunt_wait_screen.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_game_ui.dart';
import 'package:attune/features/games/word_hunt/presentation/widgets/word_hunt_tile_board.dart';
import 'package:attune/features/games/word_hunt/presentation/word_hunt_calls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_alone_host.dart';
import '../platform/support/game_test_support.dart';
import 'support/word_hunt_fakes.dart';
import 'support/word_hunt_landing_support.dart';
import 'support/word_hunt_router_host.dart';
import '../support/en.dart';

/// Word Hunt's session router, the real WordHuntGameScreen on the app's
/// route shape: which hunt, the read again on opening, the step's screen,
/// the live events, coming back to the front, Stop looking / Leave game,
/// and the route with no session.
///
/// Reads are counted as getState calls alone: the landing page, where it
/// stands under the hunt, listens to the same live stream and asks
/// getActiveSession.
void main() {
  setUpAll(loadGameTestFonts);

  const myInvitation = WordHuntFacts(status: 'invited', viewerSent: true);
  const theirInvitation = WordHuntFacts(status: 'invited');
  const hunting = WordHuntFacts(started: true);
  const waiting = WordHuntFacts(
    started: true,
    mine: WordHuntStatus.found,
    myMs: 30000,
    partnerStarted: true,
  );
  const completed = WordHuntFacts(
    status: 'completed',
    started: true,
    mine: WordHuntStatus.found,
    myMs: 30000,
    partnerStarted: true,
    partner: WordHuntStatus.found,
    partnerMs: 45000,
  );

  late FakeWordHuntGateway gateway;
  late ControlledLive live;

  setUp(() {
    gateway = FakeWordHuntGateway(hunt: null);
    live = ControlledLive();
  });
  tearDown(() async {
    gateway.verifyAllUsed();
    await live.close();
  });

  int reads() => gateway.count('getState');

  List<Override> overrides(
    WidgetTester tester, {
    String? signedIn = wordHuntMe,
    String? partnerName = 'Ama',
    Map<String, String?>? partnerNames,
  }) {
    final epoch = tester.binding.clock.now();
    return wordHuntOverrides(
      gateway: gateway,
      signedIn: signedIn,
      partnerName: partnerName,
      partnerNames: partnerNames,
      live: live,
      clock: () => tester.binding.clock.now().difference(epoch),
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    WordHuntFacts? hunt,
    String? sessionId = 's1',
    bool fromAPage = true,
    String? signedIn = wordHuntMe,
    String? partnerName = 'Ama',
    Map<String, String?>? partnerNames,
    ThemeData? theme,
    bool reduceMotion = true,
    FakeSoundService? sound,
  }) async {
    if (hunt != null) gateway.hunt = hunt;
    await pumpWordHuntRouter(
      tester,
      overrides: overrides(
        tester,
        signedIn: signedIn,
        partnerName: partnerName,
        partnerNames: partnerNames,
      ),
      sessionId: sessionId,
      fromAPage: fromAPage,
      theme: theme,
      reduceMotion: reduceMotion,
      sound: sound,
    );
  }

  /// The hunt's route closed (the app closed), whatever it holds back.
  Future<void> close(WidgetTester tester) async {
    Navigator.of(tester.element(find.byType(WordHuntGameScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntGameScreen), findsNothing);
  }

  WordHuntFacts now() => gateway.hunt!;

  Finder primary(String label) => find.widgetWithText(GamePrimaryButton, label);
  Finder secondary(String label) =>
      find.widgetWithText(GameSecondaryButton, label);
  GameSecondaryButton stopButton(WidgetTester tester) => tester
      .widget<GameSecondaryButton>(secondary(WordHuntStrings.stopLooking(en)));
  Finder inDialog(String text) =>
      find.descendant(of: find.byType(AlertDialog), matching: find.text(text));
  int marks(WidgetTester tester) =>
      wordHuntRouterContainer(tester).read(gameWriteLandedProvider('s1'));

  /// A partner's move, delivered: the stream, the provider, the gate.
  Future<void> fire(WidgetTester tester) async {
    live.fire();
    await tester.pump(Duration.zero);
    await tester.pump(Duration.zero);
    await tester.pump(Duration.zero);
  }

  Future<void> askToStop(WidgetTester tester) async {
    await tester.tap(secondary(WordHuntStrings.stopLooking(en)));
    await tester.pumpAndSettle();
    expect(find.text(WordHuntStrings.stopTitle(en)), findsOneWidget);
  }

  Future<void> confirmStop(WidgetTester tester) async {
    await tester.tap(inDialog(WordHuntStrings.stopLooking(en)));
    await tester.pump();
  }

  /// The gear's settings at Support, where Leave game is.
  Future<void> openSupport(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(GameStrings.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(GameStrings.support));
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.howToPlay), findsOneWidget);
  }

  /// The gear's Leave row, in the sheet: its words can be on the screen
  /// under it too (Stop looking).
  Finder leaveRow(String label) => find.descendant(
    of: find.byType(GameSettingsSheet),
    matching: find.text(label),
  );

  WordHuntReading readingOf(WordHuntSession? session) =>
      WordHuntReading(session: session, sinceArrival: () => Duration.zero);

  test('every step has a screen, and only Start and the hunt offer Leave game', () {
    final readings = <WordHuntStepKind, WordHuntReading>{
      WordHuntStepKind.notFound: readingOf(null),
      WordHuntStepKind.invitationSent: readingOf(
        wordHuntSession(status: 'invited', viewerSent: true),
      ),
      WordHuntStepKind.invitation: readingOf(
        wordHuntSession(status: 'invited'),
      ),
      WordHuntStepKind.endedUnplayed: readingOf(
        wordHuntSession(status: 'abandoned'),
      ),
      WordHuntStepKind.start: readingOf(wordHuntSession()),
      WordHuntStepKind.notSetUp: readingOf(wordHuntSession(puzzle: false)),
      WordHuntStepKind.hunt: readingOf(wordHuntSession(started: true)),
      WordHuntStepKind.waiting: readingOf(
        wordHuntSession(
          started: true,
          mine: WordHuntStatus.gaveUp,
          partnerStarted: true,
        ),
      ),
      WordHuntStepKind.result: readingOf(
        wordHuntSession(
          status: 'completed',
          started: true,
          mine: WordHuntStatus.found,
          partnerStarted: true,
          partner: WordHuntStatus.found,
        ),
      ),
    };
    const screens = <WordHuntStepKind, Type>{
      WordHuntStepKind.notFound: WordHuntStatusScreen,
      WordHuntStepKind.invitationSent: WordHuntInvitationScreen,
      WordHuntStepKind.invitation: WordHuntInvitationScreen,
      WordHuntStepKind.endedUnplayed: WordHuntStatusScreen,
      WordHuntStepKind.start: WordHuntStartScreen,
      WordHuntStepKind.notSetUp: WordHuntStatusScreen,
      WordHuntStepKind.hunt: WordHuntHuntScreen,
      WordHuntStepKind.waiting: WordHuntWaitScreen,
      WordHuntStepKind.result: WordHuntResultScreen,
    };
    expect(WordHuntStepKind.values, isNotEmpty);
    expect(readings.keys.toSet(), WordHuntStepKind.values.toSet());
    final keys = <Key?>{};
    for (final kind in WordHuntStepKind.values) {
      final reading = readings[kind]!;
      expect(wordHuntStepFor(reading.session), kind, reason: kind.name);
      final screen = wordHuntStepScreen(l: en, kind,
        reading,
        onBack: () {},
        onStopLooking: () {},
      );
      expect(screen.runtimeType, screens[kind], reason: kind.name);
      expect(screen.key, isNotNull, reason: kind.name);
      keys.add(screen.key);
      expect(wordHuntOffersLeave(kind), kind == WordHuntStepKind.start || kind == WordHuntStepKind.hunt);
    }
    // Each step a key of its own: the invitation's two faces are never one.
    expect(keys, hasLength(WordHuntStepKind.values.length));

    // Never a screen handed a reading it cannot stand on: no session is
    // the not-found screen on any step, and Start with no puzzle is not
    // Start.
    for (final kind in WordHuntStepKind.values) {
      expect(
        wordHuntStepScreen(l: en, kind,
          readingOf(null),
          onBack: () {},
          onStopLooking: () {},
        ),
        isA<WordHuntStatusScreen>().having(
          (screen) => screen.title,
          'title',
          WordHuntStrings.notFoundTitle(en),
        ),
        reason: kind.name,
      );
    }
    expect(
      wordHuntStepScreen(l: en, WordHuntStepKind.start,
        readings[WordHuntStepKind.notSetUp]!,
        onBack: () {},
        onStopLooking: () {},
      ),
      isA<WordHuntStatusScreen>().having(
        (screen) => screen.title,
        'title',
        WordHuntStrings.notSetUpTitle(en),
      ),
    );
  });

  testWidgets('a hunt played through: invitation, Join, Start, a find, the '
      'wait, the result', (tester) async {
    await pump(tester, hunt: theirInvitation);
    expect(find.text(WordHuntStrings.invitationTitle(en, 'Ama')), findsOneWidget);
    expect(reads(), 1);

    // Join: its re-read held. The buttons are quiet meanwhile.
    final joinRead = Completer<void>();
    gateway.holdNext('getState', joinRead);
    await tester.tap(primary(WordHuntStrings.join(en)));
    await tester.pump();
    await tester.pump();
    expect(gateway.count('acceptSession'), 1);
    expect(reads(), 2);
    expect(find.byType(WordHuntInvitationScreen), findsOneWidget);
    expect(
      tester.widget<GamePrimaryButton>(primary(WordHuntStrings.join(en))).onTap,
      isNull,
    );
    expect(
      tester
          .widget<GameSecondaryButton>(secondary(WordHuntStrings.notNow(en)))
          .onTap,
      isNull,
    );
    joinRead.complete();
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntStartScreen), findsOneWidget);

    // Start: held. Quiet meanwhile, and its reply is the puzzle: no read.
    final started = Completer<void>();
    gateway.holdNext('start', started);
    await tester.tap(primary(WordHuntStrings.start(en)));
    await tester.pump();
    expect(gateway.count('start'), 1);
    expect(
      tester.widget<GamePrimaryButton>(primary(WordHuntStrings.start(en))).onTap,
      isNull,
    );
    started.complete();
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntHuntScreen), findsOneWidget);
    expect(find.text(wordHuntWord), findsOneWidget);
    expect(reads(), 2, reason: 'Start\'s reply is the puzzle');

    // A find: its reply is the wait, with no read.
    tester.widget<WordHuntTileBoard>(find.byType(WordHuntTileBoard)).onGuess!(
      wordHuntPlacement,
    );
    await tester.pumpAndSettle();
    expect(gateway.count('submit'), 1);
    expect(find.byType(WordHuntWaitScreen), findsOneWidget);
    expect(find.text(WordHuntStrings.waitFound(en)), findsOneWidget);
    expect(reads(), 2);

    // The partner finishes: their live event reads the result.
    gateway.hunt = now().copyWith(
      status: 'completed',
      partnerStarted: true,
      partner: WordHuntStatus.found,
      partnerMs: 45000,
    );
    await fire(tester);
    expect(reads(), 3);
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntResultScreen), findsOneWidget);
    expect(find.text(WordHuntStrings.headlineTogether(en, 'Ama')), findsOneWidget);
  });

  testWidgets('opened a second time in the same app run, it shows the hunt as '
      'it is now', (tester) async {
    await pump(tester, hunt: myInvitation);
    expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsOneWidget);
    expect(reads(), 1);
    await close(tester);

    // The partner joins while the hunt is closed: no event reaches it.
    gateway.hunt = now().copyWith(status: 'active');
    await tester.tap(find.text(wordHuntRouterOpener));
    // Loading until the read is in, never the last visit's invitation.
    var loading = 0;
    for (var frame = 0; frame < 4; frame++) {
      await tester.pump();
      expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsNothing);
      loading += find.byType(WordHuntLoadingScreen).evaluate().length;
    }
    expect(loading, greaterThan(0));
    await tester.pumpAndSettle();
    expect(reads(), 2);
    expect(find.byType(WordHuntStartScreen), findsOneWidget);
    expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsNothing);
  });

  testWidgets('Join from the landing page, with the invitation read before: '
      'the hunt opens on Start, read again, the invitation never drawn', (
    tester,
  ) async {
    final events = StreamController<void>.broadcast();
    addTearDown(events.close);
    gateway.hunt = theirInvitation;
    await pumpWordHuntRouter(
      tester,
      overrides: wordHuntLandingOverrides(
        gateway: gateway,
        live: live,
        events: events,
      ),
      under: const GameLandingPage(gameType: 'word_hunt'),
    );
    await tester.pumpAndSettle();
    expect(primary(GameStrings.join), findsOneWidget);

    // The invitation opened once and closed: its reading is kept as
    // invited for the app run.
    GoRouter.of(
      tester.element(find.byType(GameLandingPage)),
    ).push(wordHuntRouteLocation('s1'));
    await tester.pump();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntInvitationScreen), findsOneWidget);
    expect(reads(), 1);
    await close(tester);

    // Join from the landing page: it marks no write and drops no read.
    await tester.tap(primary(GameStrings.join));
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        find.byType(WordHuntInvitationScreen),
        findsNothing,
        reason: 'frame $frame',
      );
    }
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntInvitationScreen), findsNothing);
    expect(gateway.count('acceptSession'), 1);
    expect(reads(), 2);
    expect(find.byType(WordHuntStartScreen), findsOneWidget);
  });

  testWidgets('the partner joining while my invitation is open shows Start', (
    tester,
  ) async {
    await pump(tester, hunt: myInvitation);
    expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsOneWidget);
    gateway.hunt = now().copyWith(status: 'active');
    await fire(tester);
    expect(reads(), 2);
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntStartScreen), findsOneWidget);
  });

  testWidgets('the partner saying Not now while my invitation is open: it '
      'ended before it was played', (tester) async {
    await pump(tester, hunt: myInvitation);
    gateway.hunt = now().copyWith(status: 'abandoned');
    await fire(tester);
    expect(reads(), 2);
    await tester.pumpAndSettle();
    expect(find.text(WordHuntStrings.endedTitle(en)), findsOneWidget);
    expect(find.text(WordHuntStrings.endedBody(en)), findsOneWidget);
    expect(find.textContaining('Nobody found it'), findsNothing);
    expect(find.text(WordHuntStrings.didNotFindIt(en)), findsNothing);
    expect(find.byType(WordHuntResultScreen), findsNothing);
  });

  testWidgets('an ended card opened on a hunt that lapsed after I found it: '
      'my result, with where it was', (tester) async {
    await pump(
      tester,
      hunt: const WordHuntFacts(
        status: 'abandoned',
        started: true,
        mine: WordHuntStatus.found,
        myMs: 20000,
      ),
    );
    expect(find.byType(WordHuntResultScreen), findsOneWidget);
    expect(find.text(WordHuntStrings.headlineYou(en)), findsOneWidget);
    expect(find.text('20.0s'), findsOneWidget);
    expect(find.text('Ama'), findsOneWidget);
    expect(find.text(WordHuntStrings.didNotPlay(en)), findsOneWidget);
    expect(find.text(WordHuntStrings.whereItWas(en)), findsOneWidget);
    expect(find.text(WordHuntStrings.endedTitle(en)), findsNothing);
  });

  testWidgets('an ended card opened on a cancelled invitation: it ended '
      'before it was played', (tester) async {
    await pump(tester, hunt: const WordHuntFacts(status: 'abandoned'));
    expect(find.text(WordHuntStrings.endedTitle(en)), findsOneWidget);
    expect(find.text(WordHuntStrings.endedBody(en)), findsOneWidget);
    // Nothing to play or join on an ended invitation.
    expect(primary(WordHuntStrings.join(en)), findsNothing);
    expect(find.byType(WordHuntResultScreen), findsNothing);
  });

  testWidgets('the inviter cancelling while their invitation is open: the '
      'same', (tester) async {
    await pump(tester, hunt: theirInvitation);
    expect(primary(WordHuntStrings.join(en)), findsOneWidget);
    gateway.hunt = now().copyWith(status: 'abandoned');
    await fire(tester);
    expect(reads(), 2);
    await tester.pumpAndSettle();
    expect(find.text(WordHuntStrings.endedTitle(en)), findsOneWidget);
    expect(find.textContaining('Nobody found it'), findsNothing);
    expect(primary(WordHuntStrings.join(en)), findsNothing);
  });

  testWidgets('the partner finishing while the wait is open shows the result', (
    tester,
  ) async {
    await pump(tester, hunt: waiting);
    expect(find.byType(WordHuntWaitScreen), findsOneWidget);
    gateway.hunt = now().copyWith(
      status: 'completed',
      partner: WordHuntStatus.found,
      partnerMs: 45000,
    );
    await fire(tester);
    expect(reads(), 2);
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntResultScreen), findsOneWidget);
    expect(find.byType(WordHuntWaitScreen), findsNothing);
  });

  testWidgets('the partner\'s time running out while the wait is open shows '
      'the result, with no event', (tester) async {
    await pump(tester, hunt: waiting.copyWith(partnerSecondsSinceStart: 590));
    expect(find.byType(WordHuntWaitScreen), findsOneWidget);
    // Their ten minutes run out with their app closed: nothing fires.
    gateway.hunt = now().copyWith(partnerSecondsSinceStart: 610);
    await tester.pump(WordHuntTiming.waitPoll);
    expect(reads(), 2);
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntResultScreen), findsOneWidget);
    expect(find.text(WordHuntStrings.didNotFindIt(en)), findsOneWidget);
  });

  testWidgets('a live refresh that fails keeps the screen', (tester) async {
    await pump(tester, hunt: waiting);
    final shown = tester.element(find.byType(WordHuntWaitScreen));
    gateway.failNext('getState', Exception('offline'));
    await fire(tester);
    expect(reads(), 2);
    await tester.pumpAndSettle();
    expect(find.text(GameStrings.somethingWentWrong), findsNothing);
    expect(find.byType(WordHuntWaitScreen), findsOneWidget);
    expect(tester.element(find.byType(WordHuntWaitScreen)), same(shown));
  });

  testWidgets('a re-read under the result keeps the same screen: its sound '
      'plays once', (tester) async {
    final sound = FakeSoundService();
    // Reached by playing (decision 30): an old result opened later is
    // silent, so the result is met here as the partner finishes.
    await pump(tester, hunt: waiting, sound: sound);
    gateway.hunt = now().copyWith(
      status: 'completed',
      partner: WordHuntStatus.found,
      partnerMs: 45000,
    );
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntResultScreen), findsOneWidget);
    final played = sound.played.length;
    expect(played, greaterThan(0), reason: 'the completion sound plays');
    final shown = tester.element(find.byType(WordHuntResultScreen));
    await fire(tester);
    expect(reads(), 3);
    await tester.pumpAndSettle();
    expect(tester.element(find.byType(WordHuntResultScreen)), same(shown));
    expect(sound.played, hasLength(played));
  });

  testWidgets('a finished game opened later is silent; played to its end with '
      'the route open, it sounds once', (tester) async {
    int completions(FakeSoundService sound) =>
        sound.played.where((s) => s == AppSound.gameComplete).length;

    // An old result: the route only ever read it finished.
    final old = FakeSoundService();
    await pump(tester, hunt: completed, sound: old);
    expect(find.byType(WordHuntResultScreen), findsOneWidget);
    expect(completions(old), 0);

    // Played to its end with the route open: the wait, then the partner
    // finishes.
    final played = FakeSoundService();
    await tester.pumpWidget(const SizedBox());
    gateway.hunt = waiting;
    await pump(tester, sound: played);
    expect(find.byType(WordHuntWaitScreen), findsOneWidget);
    expect(completions(played), 0);
    gateway.hunt = now().copyWith(
      status: 'completed',
      partner: WordHuntStatus.found,
      partnerMs: 45000,
    );
    await fire(tester);
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntResultScreen), findsOneWidget);
    expect(completions(played), 1);
  });

  testWidgets('a write that worked whose re-read fails is the error, and Try '
      'again shows the hunt', (tester) async {
    await pump(tester, hunt: theirInvitation);
    gateway.failNext('getState', Exception('offline'));
    await tester.tap(primary(WordHuntStrings.join(en)));
    await tester.pumpAndSettle();
    expect(gateway.count('acceptSession'), 1);
    expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
    expect(primary(WordHuntStrings.join(en)), findsNothing);
    await tester.tap(primary(GameStrings.tryAgain));
    await tester.pumpAndSettle();
    expect(reads(), 3);
    expect(find.byType(WordHuntStartScreen), findsOneWidget);
  });

  testWidgets('closed mid-hunt and reopened before the deadline: the same '
      'board, the clock where the server says', (tester) async {
    await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 120));
    expect(find.byType(WordHuntTileBoard), findsOneWidget);
    expect(find.text('2:00'), findsOneWidget);
    await close(tester);

    // 80 s later, by the server's clock.
    gateway.hunt = now().copyWith(secondsSinceStart: 200);
    await openWordHuntAgain(tester);
    expect(reads(), 2);
    expect(find.byType(WordHuntTileBoard), findsOneWidget);
    expect(find.text(wordHuntWord), findsOneWidget);
    expect(find.text('3:20'), findsOneWidget);
    expect(find.text('2:00'), findsNothing);
  });

  testWidgets('reopened after the deadline: the wait or the result, never the '
      'board', (tester) async {
    await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 120));
    expect(find.byType(WordHuntTileBoard), findsOneWidget);
    await close(tester);

    // Past ten minutes: the read times the attempt out.
    gateway.hunt = now().copyWith(secondsSinceStart: 700);
    await openWordHuntAgain(tester);
    expect(find.byType(WordHuntWaitScreen), findsOneWidget);
    expect(find.text(WordHuntStrings.waitNotFound(en)), findsOneWidget);
    expect(find.byType(WordHuntTileBoard), findsNothing);
    await close(tester);

    // The partner has finished since: the result.
    gateway.hunt = now().copyWith(
      partnerStarted: true,
      partner: WordHuntStatus.found,
      partnerMs: 45000,
    );
    await openWordHuntAgain(tester);
    expect(find.byType(WordHuntResultScreen), findsOneWidget);
    expect(find.byType(WordHuntHuntScreen), findsNothing);
  });

  testWidgets('the app coming back to the front reads the hunt again', (
    tester,
  ) async {
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    await pump(tester, hunt: hunting);
    expect(reads(), 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(reads(), 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(reads(), 2);
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntHuntScreen), findsOneWidget);

    // A read on coming back that fails is asked again every five seconds,
    // until one lands; the screen stays meanwhile.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    gateway.failNext('getState', Exception('offline'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(reads(), 3);
    await tester.pump();
    gateway.failNext('getState', Exception('offline'));
    await tester.pump(WordHuntTiming.overRetry);
    expect(reads(), 4);
    await tester.pump();
    expect(find.byType(WordHuntHuntScreen), findsOneWidget);
    expect(find.text(GameStrings.somethingWentWrong), findsNothing);
    await tester.pump(WordHuntTiming.overRetry);
    expect(reads(), 5);
    await tester.pump();
    // Landed: nothing more is asked.
    await tester.pump(WordHuntTiming.overRetry * 3);
    expect(reads(), 5);

    // Paused again while it fails: it stops asking.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    gateway.failNext('getState', Exception('offline'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(reads(), 6);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(WordHuntTiming.overRetry * 3);
    expect(reads(), 6);
  });

  testWidgets('a hunt with no puzzle says so before Start, with no Start to '
      'tap', (tester) async {
    await pump(tester, hunt: const WordHuntFacts(puzzle: false));
    expect(find.text(WordHuntStrings.notSetUpTitle(en)), findsOneWidget);
    expect(find.text(WordHuntStrings.notSetUpBody(en)), findsOneWidget);
    expect(find.byType(WordHuntStartScreen), findsNothing);
    expect(find.text(WordHuntStrings.start(en)), findsNothing);
    expect(gateway.calls, isNot(contains('start')));
    // Back to games opens the hub in the hunt's place.
    await tester.tap(primary(GameStrings.backToGames));
    await tester.pumpAndSettle();
    expect(find.text(aloneHub), findsOneWidget);
    // Back from the hub: the page the hunt was opened from.
    await tester.tap(find.text(aloneHubBack));
    await tester.pumpAndSettle();
    expect(find.text(wordHuntRouterOpener), findsOneWidget);
  });

  testWidgets('a started hunt with no grid says so, and offers no Try again', (
    tester,
  ) async {
    await pump(tester, hunt: const WordHuntFacts(started: true, puzzle: false));
    expect(find.text(WordHuntStrings.notSetUpTitle(en)), findsOneWidget);
    expect(primary(GameStrings.backToGames), findsOneWidget);
    expect(find.text(GameStrings.tryAgain), findsNothing);
    expect(find.byType(WordHuntTileBoard), findsNothing);
  });

  testWidgets('a hunt that cannot be found says so', (tester) async {
    await pump(tester);
    expect(reads(), 1);
    expect(find.text(WordHuntStrings.notFoundTitle(en)), findsOneWidget);
    expect(primary(GameStrings.backToGames), findsOneWidget);
    // The sentence above is the control: no id is drawn.
    expect(find.textContaining('s1'), findsNothing);
    expect(find.textContaining(wordHuntRelationship), findsNothing);
  });

  testWidgets('a hunt that cannot be read says so, and Try again reads', (
    tester,
  ) async {
    gateway.failNext('getState', wordHuntRefusal('INTERNAL'));
    await pump(tester, hunt: hunting);
    expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
    expect(find.textContaining('server sentence'), findsNothing);
    expect(find.textContaining('INTERNAL'), findsNothing);
    // No id is drawn either.
    expect(find.textContaining('s1'), findsNothing);
    expect(find.textContaining(wordHuntRelationship), findsNothing);
    await tester.tap(primary(GameStrings.tryAgain));
    await tester.pumpAndSettle();
    expect(reads(), 2);
    expect(find.byType(WordHuntHuntScreen), findsOneWidget);
  });

  testWidgets('signed out: the sign-in screen, and nothing is read', (
    tester,
  ) async {
    await pump(tester, hunt: hunting, signedIn: null);
    expect(find.text(GameStrings.signInToContinue), findsOneWidget);
    expect(gateway.calls, isEmpty);
    await close(tester);

    // With no session, nothing is looked for either.
    await pumpWordHuntRouter(
      tester,
      overrides: overrides(tester, signedIn: null),
      sessionId: null,
    );
    expect(find.text(GameStrings.signInToContinue), findsOneWidget);
    expect(gateway.calls, isEmpty);
  });

  testWidgets('the invitee signed in second on the same phone sees Join', (
    tester,
  ) async {
    await pump(
      tester,
      hunt: myInvitation,
      partnerNames: {wordHuntPartner: 'Ama', wordHuntMe: 'Kofi'},
    );
    expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsOneWidget);
    await close(tester);

    // The partner signs in on this phone; the same hunt is opened.
    gateway.signedIn = wordHuntPartner;
    await openWordHuntAgain(tester);
    expect(find.text(WordHuntStrings.invitationTitle(en, 'Kofi')), findsOneWidget);
    expect(primary(WordHuntStrings.join(en)), findsOneWidget);
    expect(find.text(WordHuntStrings.cancelInvitation(en)), findsNothing);
  });

  group('Leave game', () {
    testWidgets('is offered only on Start and the hunt', (tester) async {
      final steps = <String, WordHuntFacts>{
        'hunt': hunting,
        'start': const WordHuntFacts(),
        'invitation': theirInvitation,
        'invitationSent': myInvitation,
        'waiting': waiting,
        'result': completed,
      };
      expect(steps, isNotEmpty);
      for (final step in steps.entries) {
        gateway.hunt = step.value;
        await pumpWordHuntRouter(tester, overrides: overrides(tester));
        expect(
          find.byType(GameLeaveScope),
          step.key == 'hunt' || step.key == 'start' ? findsOneWidget : findsNothing,
          reason: step.key,
        );
        // Nor is Stop looking there before Start or once the attempt is
        // over (the hunt is the control).
        expect(
          secondary(WordHuntStrings.stopLooking(en)),
          step.key == 'hunt' ? findsOneWidget : findsNothing,
          reason: step.key,
        );
        if (step.key == 'hunt' || step.key == 'start') {
          await openSupport(tester);
          expect(
            leaveRow(
              step.key == 'hunt'
                  ? WordHuntStrings.stopLooking(en)
                  : WordHuntStrings.endThisHunt(en),
            ),
            step.key == 'hunt' || step.key == 'start' ? findsOneWidget : findsNothing,
            reason: step.key,
          );
        }
      }
    });

    for (final name in ['Ama', null]) {
      testWidgets('Stop looking asks first, in a dialog readable in a light '
          'app (${name ?? 'no name'})', (tester) async {
        await pump(
          tester,
          hunt: hunting,
          partnerName: name,
          theme: AppTheme.lightTheme,
        );
        await askToStop(tester);
        expect(gateway.count('giveUp'), 0);
        final message = WordHuntStrings.stopBody(en, name);
        expect(find.text(message), findsOneWidget);
        expect(message, contains(name ?? 'your partner'));
        expect(find.textContaining('Partner'), findsNothing);
        final dialog = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Material),
        );
        expect(dialog, findsWidgets);
        final surface = tester.widget<Material>(dialog.first).color!;
        expect(surface.computeLuminance(), lessThan(0.05));
        final title = find.text(WordHuntStrings.stopTitle(en));
        expect(Theme.of(tester.element(title)).brightness, Brightness.dark);
        for (final words in [
          WordHuntStrings.stopTitle(en),
          message,
          WordHuntStrings.keepLooking(en),
          WordHuntStrings.stopLooking(en),
        ]) {
          final ink =
              tester
                  .widget<RichText>(
                    find.descendant(
                      of: inDialog(words),
                      matching: find.byType(RichText),
                    ),
                  )
                  .text
                  .style!
                  .color!;
          expect(
            contrast(ink, surface),
            greaterThanOrEqualTo(4.5),
            reason: words,
          );
        }
      });
    }

    testWidgets('Keep looking changes nothing', (tester) async {
      await pump(tester, hunt: hunting);
      final shown = tester.element(find.byType(WordHuntHuntScreen));
      await askToStop(tester);
      await tester.tap(inDialog(WordHuntStrings.keepLooking(en)));
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.stopTitle(en)), findsNothing);
      expect(gateway.count('giveUp'), 0);
      expect(reads(), 1);
      expect(tester.element(find.byType(WordHuntHuntScreen)), same(shown));
      expect(stopButton(tester).onTap, isNotNull);
      // And it can be asked again.
      await askToStop(tester);
    });

    testWidgets('Stop looking that worked: the wait is drawn from its reply, '
        'with no second read', (tester) async {
      await pump(tester, hunt: hunting);
      await askToStop(tester);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('giveUp'), 1);
      expect(reads(), 1);
      expect(marks(tester), 1);
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
      expect(find.text(WordHuntStrings.waitNotFound(en)), findsOneWidget);
    });

    testWidgets('Stop looking that fails says so on the hunt, re-reads '
        'nothing, and can be asked again', (tester) async {
      await pump(tester, hunt: hunting);
      gateway.failNext('giveUp', Exception('offline'));
      await askToStop(tester);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('giveUp'), 1);
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      expect(find.text(GameStrings.notThrough), findsOneWidget);
      expect(reads(), 1);
      expect(marks(tester), 0);
      expect(stopButton(tester).onTap, isNotNull);

      await askToStop(tester);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('giveUp'), 2);
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
    });

    testWidgets('while a stop is under way the board and the button take no '
        'touch', (tester) async {
      await pump(tester, hunt: hunting);
      final held = Completer<void>();
      gateway.holdNext('giveUp', held);
      await askToStop(tester);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('giveUp'), 1);
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      expect(stopButton(tester).onTap, isNull);
      expect(
        tester
            .widget<WordHuntTileBoard>(find.byType(WordHuntTileBoard))
            .onGuess,
        isNull,
      );
      // Back stays: a stop under way is not left by the system back.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      expect(find.text(WordHuntStrings.stopTitle(en)), findsNothing);
      held.complete();
      await tester.pumpAndSettle();
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
    });

    testWidgets('two confirms stop once', (tester) async {
      await pump(tester, hunt: hunting);
      final hunt = tester.widget<WordHuntHuntScreen>(
        find.byType(WordHuntHuntScreen),
      );
      // Two taps in one frame: one question.
      hunt.onStopLooking();
      hunt.onStopLooking();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      final held = Completer<void>();
      gateway.holdNext('giveUp', held);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      // While it runs, asked again twice: nothing is asked, nothing sent.
      hunt.onStopLooking();
      hunt.onStopLooking();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      held.complete();
      await tester.pumpAndSettle();
      expect(gateway.count('giveUp'), 1);
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
    });

    testWidgets('Stop looking refused because the hunt moved reads it again; '
        'that read failing is the error', (tester) async {
      await pump(tester, hunt: hunting);
      gateway
        ..failNext('giveUp', wordHuntRefusal('SESSION_EXPIRED'))
        ..failNext('getState', Exception('offline'));
      await askToStop(tester);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('giveUp'), 1);
      expect(reads(), 2);
      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(find.text(GameStrings.notThrough), findsNothing);
      expect(find.byType(WordHuntHuntScreen), findsNothing);
    });

    testWidgets('...and the hunt shown again: Stop looking asks again', (
      tester,
    ) async {
      await pump(tester, hunt: hunting);
      final reread = Completer<void>();
      gateway
        ..failNext('giveUp', wordHuntRefusal('SESSION_EXPIRED'))
        ..holdNext('getState', reread);
      await askToStop(tester);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(reads(), 2);
      // Landed, and read again: nothing on the hunt takes a touch yet.
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      expect(stopButton(tester).onTap, isNull);
      reread.complete();
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.notThrough), findsNothing);
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      expect(stopButton(tester).onTap, isNotNull);

      await askToStop(tester);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('giveUp'), 2);
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
    });

    testWidgets('Leave game from the gear asks the same question, with the '
        'sheet closed first', (tester) async {
      await pump(tester, hunt: hunting);
      await openSupport(tester);
      await tester.tap(leaveRow(WordHuntStrings.stopLooking(en)));
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.stopTitle(en)), findsOneWidget);
      expect(find.text(WordHuntStrings.stopBody(en, 'Ama')), findsOneWidget);
      expect(find.text(GameStrings.howToPlay), findsNothing);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('giveUp'), 1);
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
    });

    testWidgets('Leave game tapped after the deadline passed under the sheet '
        'closes the sheet and asks nothing', (tester) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 590));
      await openSupport(tester);
      // Ten seconds pass with the sheet open: zero, and the hunt read
      // again shows the wait under it. (The fake's clock stands still: the
      // server's is moved by hand.)
      gateway.hunt = now().copyWith(secondsSinceStart: 601);
      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();
      expect(leaveRow(WordHuntStrings.stopLooking(en)), findsOneWidget);
      expect(reads(), 2);
      await tester.tap(leaveRow(WordHuntStrings.stopLooking(en)));
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.howToPlay), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
      expect(gateway.count('giveUp'), 0);
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
    });

    testWidgets('at zero, still the hunt, Leave game asks, and the stop is '
        'the timed-out attempt', (tester) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 595));
      // The read at zero held: the step is still the hunt.
      final atZero = Completer<void>();
      gateway.holdNext('getState', atZero);
      await tester.pump(const Duration(seconds: 6));
      await tester.pump();
      expect(reads(), 2);
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      await openSupport(tester);
      await tester.tap(leaveRow(WordHuntStrings.stopLooking(en)));
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.stopTitle(en)), findsOneWidget);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('giveUp'), 1);
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
      expect(find.text(WordHuntStrings.waitNotFound(en)), findsOneWidget);
      atZero.complete();
      await tester.pumpAndSettle();
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
      // Back works again.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(wordHuntRouterOpener), findsOneWidget);
    });

    testWidgets('Leave game during a find\'s beat: no exception, and the '
        'find is what is shown', (tester) async {
      await pump(tester, hunt: hunting, reduceMotion: false);
      tester.widget<WordHuntTileBoard>(find.byType(WordHuntTileBoard)).onGuess!(
        wordHuntPlacement,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(gateway.count('submit'), 1);
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      tester.widget<GameLeaveScope>(find.byType(GameLeaveScope)).onLeave();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(WordHuntStrings.stopTitle(en)), findsOneWidget);
      // The beat ends under the question: the find moves the step on.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
      // Answered now, the stale question stops nothing.
      await confirmStop(tester);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
      expect(gateway.count('giveUp'), 0);
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
      expect(find.text(WordHuntStrings.waitFound(en)), findsOneWidget);
    });

    for (final through in ['the gear', 'the leave scope']) {
      testWidgets('a second Leave game while a stop is under way keeps the '
          'hunt quiet ($through)', (tester) async {
        await pump(tester, hunt: hunting);
        final held = Completer<void>();
        gateway.holdNext('giveUp', held);
        await askToStop(tester);
        await confirmStop(tester);
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<WordHuntHuntScreen>(find.byType(WordHuntHuntScreen))
              .stopping,
          isTrue,
        );
        if (through == 'the gear') {
          await openSupport(tester);
          await tester.tap(leaveRow(WordHuntStrings.stopLooking(en)));
        } else {
          tester.widget<GameLeaveScope>(find.byType(GameLeaveScope)).onLeave();
        }
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text(GameStrings.howToPlay), findsNothing);
        // Still stopping: nothing on the hunt takes a touch, no guess goes.
        expect(
          tester
              .widget<WordHuntHuntScreen>(find.byType(WordHuntHuntScreen))
              .stopping,
          isTrue,
        );
        expect(stopButton(tester).onTap, isNull);
        expect(
          tester
              .widget<WordHuntTileBoard>(find.byType(WordHuntTileBoard))
              .onGuess,
          isNull,
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(WordHuntHuntScreen), findsOneWidget);
        expect(gateway.count('submit'), 0);
        held.complete();
        await tester.pumpAndSettle();
        expect(gateway.count('giveUp'), 1);
        expect(find.byType(WordHuntWaitScreen), findsOneWidget);
      });
    }

    testWidgets('the question answered after zero moved the step on stops '
        'nothing', (tester) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 595));
      await askToStop(tester);
      // Zero passes with the question open; the hunt read again is the
      // wait, drawn under it.
      gateway.hunt = now().copyWith(secondsSinceStart: 601);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
      expect(find.text(WordHuntStrings.stopTitle(en)), findsOneWidget);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('giveUp'), 0);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text(WordHuntStrings.waitNotFound(en)), findsOneWidget);
    });

    testWidgets('a find landing under the question: its answer stops '
        'nothing', (tester) async {
      await pump(tester, hunt: hunting);
      final held = Completer<void>();
      gateway.holdNext('submit', held);
      tester.widget<WordHuntTileBoard>(find.byType(WordHuntTileBoard)).onGuess!(
        wordHuntPlacement,
      );
      await tester.pump();
      await askToStop(tester);
      held.complete();
      await tester.pumpAndSettle();
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
      expect(find.text(WordHuntStrings.stopTitle(en)), findsOneWidget);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('giveUp'), 0);
      expect(find.text(WordHuntStrings.waitFound(en)), findsOneWidget);
    });

    testWidgets('a failed stop\'s line goes when the question is asked '
        'again', (tester) async {
      await pump(tester, hunt: hunting);
      gateway.failNext('giveUp', Exception('offline'));
      await askToStop(tester);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.notThrough), findsOneWidget);
      // Asked again and kept: the line of the last attempt is gone.
      await askToStop(tester);
      await tester.tap(inDialog(WordHuntStrings.keepLooking(en)));
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.notThrough), findsNothing);
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      expect(gateway.count('giveUp'), 1);
    });

    testWidgets('at zero, a Leave game that fails says so; asked again it '
        'works', (tester) async {
      await pump(tester, hunt: hunting.copyWith(secondsSinceStart: 595));
      final atZero = Completer<void>();
      gateway.holdNext('getState', atZero);
      await tester.pump(const Duration(seconds: 6));
      await tester.pump();
      expect(find.text(WordHuntStrings.timeUp(en)), findsOneWidget);
      gateway.failNext('giveUp', Exception('offline'));
      await openSupport(tester);
      await tester.tap(leaveRow(WordHuntStrings.stopLooking(en)));
      await tester.pumpAndSettle();
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('giveUp'), 1);
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      // The player has just acted: the answer, not the clock again.
      expect(find.text(GameStrings.notThrough), findsOneWidget);
      expect(find.text(WordHuntStrings.timeUp(en)), findsNothing);

      await openSupport(tester);
      await tester.tap(leaveRow(WordHuntStrings.stopLooking(en)));
      await tester.pumpAndSettle();
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('giveUp'), 2);
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
      expect(find.text(WordHuntStrings.waitNotFound(en)), findsOneWidget);
      atZero.complete();
      await tester.pumpAndSettle();
    });
  });

  group('one router handed another session', () {
    int readsOf(String session) =>
        gateway.log
            .where((call) => call.name == 'getState' && call.sessionId == session)
            .length;

    testWidgets('it reads the new one, and keeps nothing of the old', (
      tester,
    ) async {
      gateway.hunts['s1'] = hunting;
      gateway.hunts['s2'] = const WordHuntFacts(
        sessionId: 's2',
        status: 'invited',
        viewerSent: true,
      );
      final handed = await pumpWordHuntRouterHandedOver(
        tester,
        overrides: overrides(tester),
        first: 's2',
      );
      expect(find.byType(WordHuntInvitationScreen), findsOneWidget);
      final router = tester.state(find.byType(WordHuntGameScreen));
      handed.value = (sessionId: 's1', build: 1);
      await tester.pump();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      // On s1, a stop that fails: the router's own state.
      gateway.failNext('giveUp', Exception('offline'));
      await askToStop(tester);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.notThrough), findsOneWidget);

      // s2 moved on while s1 was shown; handed s2 again.
      gateway.hunts['s2'] = const WordHuntFacts(
        sessionId: 's2',
        started: true,
        secondsSinceStart: 5,
      );
      handed.value = (sessionId: 's2', build: 2);
      var stale = 0;
      for (var frame = 0; frame < 6; frame++) {
        await tester.pump();
        stale += find.byType(WordHuntInvitationScreen).evaluate().length;
      }
      await tester.pumpAndSettle();
      expect(
        identical(router, tester.state(find.byType(WordHuntGameScreen))),
        isTrue,
        reason: 'the same router State',
      );
      expect(stale, 0, reason: 'a frame of s2 as it was cached');
      expect(readsOf('s2'), 2);
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      expect(find.text(GameStrings.notThrough), findsNothing);
      expect(stopButton(tester).onTap, isNotNull);
      expect(tester.takeException(), isNull);

      // Handed none: the open hunt is looked for.
      handed.value = (sessionId: null, build: 3);
      await tester.pump();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(gateway.count('getActiveSession'), 1);
    });

    testWidgets('signed out with no session, then signed in: the open hunt '
        'is looked for', (tester) async {
      gateway.hunt = myInvitation;
      final handed = await pumpWordHuntRouterHandedOver(
        tester,
        overrides: overrides(tester, signedIn: null),
        first: null,
      );
      expect(find.text(GameStrings.signInToContinue), findsOneWidget);
      expect(gateway.calls, isEmpty);
      gateway.signedIn = wordHuntMe;
      handed.value = (sessionId: null, build: 1);
      await tester.pump();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(gateway.count('getActiveSession'), 1);
      expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsOneWidget);
    });
  });

  group('Not now', () {
    testWidgets('from a pushed page goes back, with no read', (tester) async {
      await pump(tester, hunt: theirInvitation);
      await tester.tap(secondary(WordHuntStrings.notNow(en)));
      await tester.pumpAndSettle();
      expect(gateway.count('declineSession'), 1);
      expect(find.text(wordHuntRouterOpener), findsOneWidget);
      expect(reads(), 1);
    });

    testWidgets('on a first route it says the hunt ended', (tester) async {
      await pump(tester, hunt: theirInvitation, fromAPage: false);
      await tester.tap(secondary(WordHuntStrings.notNow(en)));
      await tester.pumpAndSettle();
      expect(gateway.count('declineSession'), 1);
      expect(reads(), 2);
      expect(find.text(WordHuntStrings.endedTitle(en)), findsOneWidget);
    });
  });

  group('a finished hunt', () {
    final finished =
        <String, ({WordHuntFacts facts, String viewer, List<String> lines})>{
          'for the viewer': (
            facts: completed,
            viewer: wordHuntMe,
            lines: ['30.0s', '45.0s'],
          ),
          'for the partner': (
            facts: completed,
            viewer: wordHuntPartner,
            lines: ['45.0s', '30.0s'],
          ),
          'for a viewer who never started': (
            facts: const WordHuntFacts(
              status: 'abandoned',
              partnerStarted: true,
              partner: WordHuntStatus.found,
              partnerMs: 45000,
            ),
            viewer: wordHuntMe,
            lines: [WordHuntStrings.didNotPlay(en), '45.0s', 'HUNT'],
          ),
          'whose partner never started: Did not play': (
            facts: const WordHuntFacts(
              status: 'abandoned',
              started: true,
              mine: WordHuntStatus.found,
              myMs: 9000,
            ),
            viewer: wordHuntMe,
            lines: ['9.0s', WordHuntStrings.didNotPlay(en)],
          ),
        };
    for (final entry in finished.entries) {
      testWidgets('opens on its result ${entry.key}', (tester) async {
        await pump(
          tester,
          hunt: entry.value.facts,
          signedIn: entry.value.viewer,
        );
        expect(find.byType(WordHuntResultScreen), findsOneWidget);
        expect(find.text(WordHuntStrings.endedTitle(en)), findsNothing);
        expect(entry.value.lines, isNotEmpty);
        for (final line in entry.value.lines) {
          if (line == 'HUNT') {
            // The tiles spell HUNT: the server sent this viewer no word.
            expect(find.text(wordHuntWord), findsNothing);
            continue;
          }
          expect(find.text(line), findsOneWidget, reason: line);
        }
        // An absent partner did not play; it is not "did not find it".
        if (entry.key.startsWith('whose partner')) {
          expect(find.text(WordHuntStrings.didNotFindIt(en)), findsNothing);
        }
      });
    }

    testWidgets('Play again opens the new hunt in a new router, inheriting '
        'nothing', (tester) async {
      await pump(tester, hunt: completed);
      final before = tester.state(find.byType(WordHuntGameScreen));
      final gate = tester.state(find.byType(GameSessionGate));
      await tester.tap(primary(GameStrings.playAgain));
      await tester.pump();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(gateway.count('createSession'), 1);
      expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsOneWidget);
      final after = tester.state(find.byType(WordHuntGameScreen));
      expect(after, isNot(same(before)));
      expect(before.mounted, isFalse);
      expect(tester.state(find.byType(GameSessionGate)), isNot(same(gate)));
      expect(
        tester.widget<GameSessionGate>(find.byType(GameSessionGate)).sessionId,
        's2',
      );
      expect(
        [
          for (final call in gateway.log)
            if (call.name == 'getState') call.sessionId,
        ],
        ['s1', 's2'],
      );
      // In the result's place: back is the page it was opened over.
      await tester.tap(find.bySemanticsLabel(GameStrings.back));
      await tester.pumpAndSettle();
      expect(find.text(wordHuntRouterOpener), findsOneWidget);
    });
  });

  group('with no session', () {
    testWidgets('the open hunt is resumed, and nothing is created', (
      tester,
    ) async {
      gateway.hunt = myInvitation;
      await pumpWordHuntRouter(
        tester,
        overrides: overrides(tester),
        sessionId: null,
      );
      expect(gateway.count('getActiveSession'), 1);
      expect(gateway.count('createSession'), 0);
      expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsOneWidget);
      expect(reads(), 1);
    });

    for (final forbidden in [false, true]) {
      testWidgets('with nothing open: the landing page takes its place, and '
          'nothing is created${forbidden ? ' (FORBIDDEN)' : ''}', (
        tester,
      ) async {
        await pumpWordHuntRouter(
          tester,
          overrides: overrides(
            tester,
            // Another account: the server answers FORBIDDEN.
            signedIn: forbidden ? 'zed' : wordHuntMe,
          ),
          sessionId: null,
        );
        expect(gateway.count('getActiveSession'), 1);
        expect(gateway.count('createSession'), 0);
        expect(find.text(wordHuntLandingStandIn), findsOneWidget);
        expect(find.byType(WordHuntGameScreen), findsNothing);
        // In its place: back is the page under it.
        Navigator.of(tester.element(find.text(wordHuntLandingStandIn))).pop();
        await tester.pumpAndSettle();
        expect(find.text(wordHuntRouterOpener), findsOneWidget);
        expect(gateway.count('createSession'), 0);
      });
    }

    testWidgets('a read that fails: Try again', (tester) async {
      gateway
        ..hunt = myInvitation
        ..failNext('getActiveSession', wordHuntRefusal('INTERNAL'));
      await pumpWordHuntRouter(
        tester,
        overrides: overrides(tester),
        sessionId: null,
      );
      expect(find.text(GameStrings.somethingWentWrong), findsOneWidget);
      expect(find.textContaining('server sentence'), findsNothing);
      final held = Completer<void>();
      gateway.holdNext('getActiveSession', held);
      await tester.tap(primary(GameStrings.tryAgain));
      await tester.pump();
      // Busy while it is asked; a second tap asks nothing more.
      expect(
        tester.widget<GamePrimaryButton>(primary(GameStrings.tryAgain)).busy,
        isTrue,
      );
      tester
          .widget<GamePrimaryButton>(primary(GameStrings.tryAgain))
          .onTap
          ?.call();
      held.complete();
      await tester.pumpAndSettle();
      expect(gateway.count('getActiveSession'), 2);
      expect(gateway.count('createSession'), 0);
      expect(find.text(WordHuntStrings.sentTitle(en, 'Ama')), findsOneWidget);
    });
  });

  group('the source', () {
    List<File> dartFiles(String dir) => [
      for (final entity in Directory(dir).listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.dart')) entity,
    ];

    test('no account id is kept, and no server sentence, code or id is '
        'shown', () {
      final files = dartFiles('lib/features/games/word_hunt');
      expect(files, isNotEmpty);
      for (final file in files) {
        final source = file.readAsStringSync();
        for (final banned in [
          // Split, so a search of the code for the old names finds none here.
          'wordHuntCurrentUser'
              'IdProvider',
          'gamePartnerNameProvider',
          'partnerNameOr',
          'RoundHandoff',
          'WordHunt'
              'Palette',
          "'Partner'",
          'Back to chat',
        ]) {
          expect(
            source,
            isNot(contains(banned)),
            reason: '${file.path}: $banned',
          );
        }
        if (!file.path.endsWith('word_hunt_calls.dart')) {
          expect(
            source,
            isNot(contains('currentUser')),
            reason: '${file.path} reads who is signed in',
          );
        }
      }
      final presentation = dartFiles(
        'lib/features/games/word_hunt/presentation',
      );
      expect(presentation, isNotEmpty);
      final message = RegExp(r'(?<!this|widget)\.message\b');
      for (final file in presentation) {
        expect(
          message.hasMatch(file.readAsStringSync()),
          isFalse,
          reason: '${file.path} reads a server sentence',
        );
      }
    });

    test('the lobby is gone and must not come back', () {
      final router = File('lib/app/routing/app_router.dart').readAsStringSync();
      final chat =
          File(
            'lib/features/chat/presentation/screens/chat_screen.dart',
          ).readAsStringSync();
      expect(router.contains('wordHuntLobby'), isFalse);
      expect(chat.contains('wordHuntLobby'), isFalse);
      expect(router.contains("name: 'wordHuntGame'"), isTrue);
    });
  });

  testWidgets('opened with nothing behind it, the header\'s back opens home '
      'and Back to games opens the hub', (tester) async {
    // Not found (the gateway holds no hunt): the router's own screen, with
    // the header and Back to games.
    Future<GoRouter> openAlone() async {
      useSurface(tester, phone);
      final router = await pumpGameAlone(
        tester,
        // As app_router.dart builds it; the only route the hunt has.
        game: GoRoute(
          path: '/games/word-hunt/:relationshipId',
          name: 'wordHuntGame',
          builder: (context, state) {
            final relationshipId = state.pathParameters['relationshipId']!;
            return WordHuntGameScreen(
              relationshipId: relationshipId,
              sessionId: state.uri.queryParameters['session'],
            );
          },
        ),
        location: wordHuntRouteLocation('s1'),
        prefs: await testPrefs(wordHuntCoachSeen),
        overrides: overrides(tester),
      );
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.notFoundTitle(en)), findsOneWidget);
      expect(routerPages(router), 1);
      return router;
    }

    await openAlone();
    await tester.tap(find.bySemanticsLabel(GameStrings.back));
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntGameScreen), findsNothing);
    expect(find.text(aloneHome), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    final router = await openAlone();
    await tester.tap(primary(GameStrings.backToGames));
    await tester.pumpAndSettle();
    expect(find.byType(WordHuntGameScreen), findsNothing);
    expect(find.text(aloneHub), findsOneWidget);
    expect(routerPages(router), 1);
  });

  group('End hunt, on Start', () {
    const ready = WordHuntFacts();
    final startTitle = WordHuntStrings.startTitle(en, wordHuntWord.length);

    GamePrimaryButton startButton(WidgetTester tester) =>
        tester.widget<GamePrimaryButton>(primary(WordHuntStrings.start(en)));
    WordHuntStartScreen startScreen(WidgetTester tester) =>
        tester.widget<WordHuntStartScreen>(find.byType(WordHuntStartScreen));

    /// The gear's Leave game, on Start: the question.
    Future<void> askToEnd(WidgetTester tester) async {
      await openSupport(tester);
      await tester.tap(leaveRow(WordHuntStrings.endThisHunt(en)));
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.endHuntTitle(en)), findsOneWidget);
    }

    Future<void> confirmEnd(WidgetTester tester) async {
      await tester.tap(inDialog(WordHuntStrings.endHunt(en)));
      await tester.pump();
    }

    test('End this hunt? says when a hunt can be ended, never that nobody '
        'has started: the app cannot see the partner\'s attempt', () {
      expect(
        WordHuntStrings.endHuntBody(en, 'Ama'),
        'This ends the hunt for you and Ama. A hunt can be ended only while '
        'neither of you has started\u00A0looking.',
      );
      expect(
        WordHuntStrings.endHuntBody(en, null),
        'This ends the hunt for you and your partner. A hunt can be ended '
        'only while neither of you has started\u00A0looking.',
      );
      expect(
        WordHuntStrings.endHuntBody(en, ' '),
        startsWith('This ends the hunt for you and your partner.'),
      );
    });

    for (final name in ['Ama', null]) {
      testWidgets('Leave game on Start asks first, in a dialog readable in a '
          'light app, and names the partner (${name ?? 'no name'})', (
        tester,
      ) async {
        await pump(
          tester,
          hunt: ready,
          partnerName: name,
          theme: AppTheme.lightTheme,
        );
        expect(find.byType(WordHuntStartScreen), findsOneWidget);
        await askToEnd(tester);
        // The sheet was closed first: the question is over the game.
        expect(find.text(GameStrings.howToPlay), findsNothing);
        expect(gateway.count('declineSession'), 0);
        final message = WordHuntStrings.endHuntBody(en, name);
        expect(find.text(message), findsOneWidget);
        expect(message, contains(name ?? 'your partner'));
        expect(find.textContaining('Partner'), findsNothing);
        expect(
          WordHuntStrings.endHuntTitle(en),
          'End this hunt?',
        );
        final dialog = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Material),
        );
        expect(dialog, findsWidgets);
        final surface = tester.widget<Material>(dialog.first).color!;
        expect(surface.computeLuminance(), lessThan(0.05));
        final title = find.text(WordHuntStrings.endHuntTitle(en));
        expect(Theme.of(tester.element(title)).brightness, Brightness.dark);
        for (final words in [
          WordHuntStrings.endHuntTitle(en),
          message,
          WordHuntStrings.keepHunt(en),
          WordHuntStrings.endHunt(en),
        ]) {
          final ink =
              tester
                  .widget<RichText>(
                    find.descendant(
                      of: inDialog(words),
                      matching: find.byType(RichText),
                    ),
                  )
                  .text
                  .style!
                  .color!;
          expect(
            contrast(ink, surface),
            greaterThanOrEqualTo(4.5),
            reason: words,
          );
        }
      });
    }

    testWidgets('Keep it changes nothing', (tester) async {
      await pump(tester, hunt: ready);
      final shown = tester.element(find.byType(WordHuntStartScreen));
      await askToEnd(tester);
      await tester.tap(inDialog(WordHuntStrings.keepHunt(en)));
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.endHuntTitle(en)), findsNothing);
      expect(gateway.count('declineSession'), 0);
      expect(reads(), 1);
      expect(marks(tester), 0);
      expect(tester.element(find.byType(WordHuntStartScreen)), same(shown));
      expect(startButton(tester).onTap, isNotNull);
      expect(startScreen(tester).leaving, isFalse);
      // And it can be asked again.
      await askToEnd(tester);
    });

    testWidgets('End hunt ends it for the couple and goes back by the game\'s '
        'own route', (tester) async {
      await pump(tester, hunt: ready);
      // Where the couple stands, read once and kept.
      final container = wordHuntRouterContainer(tester);
      final standing = wordHuntStandingProvider(wordHuntMe);
      await container.read(standing.future);
      container.read(standing);
      final standingReads = gateway.count('getActiveSession');
      await askToEnd(tester);
      await confirmEnd(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('declineSession'), 1);
      expect(gateway.sentWhile, ['active']);
      expect(gateway.ends, [(sessionId: 's1', existing: false)]);
      expect(gateway.hunt!.status, 'abandoned');
      expect(gateway.abandonReasons['s1'], 'user_initiated');
      // The read before the write, and nothing after it.
      expect(reads(), 2);
      expect(find.byType(WordHuntGameScreen), findsNothing);
      expect(find.text(wordHuntRouterOpener), findsOneWidget);
      expect(tester.takeException(), isNull);
      // Dropped: read again, it asks the server.
      await container.read(standing.future);
      expect(gateway.count('getActiveSession'), greaterThan(standingReads));
    });

    testWidgets('End hunt with nowhere to go back to shows that the hunt ended '
        'before it was played', (tester) async {
      await pump(tester, hunt: ready, fromAPage: false);
      await askToEnd(tester);
      await confirmEnd(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('declineSession'), 1);
      expect(find.byType(WordHuntGameScreen), findsOneWidget);
      expect(find.text(WordHuntStrings.endedTitle(en)), findsOneWidget);
      expect(find.text(WordHuntStrings.endedBody(en)), findsOneWidget);
      expect(find.byType(WordHuntStartScreen), findsNothing);
      expect(reads(), 3);
      expect(marks(tester), 1);
    });

    testWidgets('End hunt refused because the hunt has begun: one sentence '
        'above Start, the hunt read again, Start works', (tester) async {
      // The partner has started; this phone's payload does not say so.
      await pump(tester, hunt: ready.copyWith(partnerStarted: true));
      expect(find.byType(WordHuntStartScreen), findsOneWidget);
      final reread = Completer<void>();
      var check = true;
      gateway.onCall = (name) {
        // The read after the refusal is held; the read before the end is
        // not.
        if (name == 'getState' && !check) gateway.holdNext('getState', reread);
        if (name == 'declineSession') check = false;
      };
      await askToEnd(tester);
      await confirmEnd(tester);
      await tester.pump();
      await tester.pump();
      expect(gateway.count('declineSession'), 1);
      expect(gateway.ends, isEmpty);
      expect(gateway.hunt!.status, 'active');
      expect(marks(tester), 1);
      expect(find.byType(WordHuntStartScreen), findsOneWidget);
      // Said, above Start; never "did not go through" (the control: the
      // next test finds it).
      expect(find.text(WordHuntStrings.endRefused(en)), findsOneWidget);
      expect(
        WordHuntStrings.endRefused(en),
        'This hunt could not be ended. It may already have begun.',
      );
      expect(find.text(GameStrings.notThrough), findsNothing);
      expect(
        tester.getRect(find.text(WordHuntStrings.endRefused(en))).bottom,
        lessThanOrEqualTo(tester.getRect(primary(WordHuntStrings.start(en))).top),
      );
      // Being read again: Start takes no tap.
      expect(startButton(tester).onTap, isNull);
      gateway.onCall = null;
      reread.complete();
      await tester.pumpAndSettle();
      // Opened, the read before the end, the read after it.
      expect(reads(), 3);
      expect(find.byType(WordHuntStartScreen), findsOneWidget);
      expect(find.text(WordHuntStrings.endRefused(en)), findsOneWidget);
      expect(startButton(tester).onTap, isNotNull);

      // Start works.
      await tester.tap(primary(WordHuntStrings.start(en)));
      await tester.pumpAndSettle();
      expect(gateway.count('start'), 1);
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      expect(find.text(WordHuntStrings.endRefused(en)), findsNothing);
    });

    testWidgets('End hunt refused: the line goes when End hunt is asked again, '
        'and the question asks again', (tester) async {
      await pump(tester, hunt: ready.copyWith(partnerStarted: true));
      await askToEnd(tester);
      await confirmEnd(tester);
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.endRefused(en)), findsOneWidget);
      await askToEnd(tester);
      expect(find.text(WordHuntStrings.endRefused(en)), findsNothing);
      await confirmEnd(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('declineSession'), 2);
      expect(find.text(WordHuntStrings.endRefused(en)), findsOneWidget);
    });

    testWidgets('End hunt refused, and the gear\'s row tapped while the hunt '
        'is read again: nothing is asked and the refusal stays', (
      tester,
    ) async {
      await pump(tester, hunt: ready.copyWith(partnerStarted: true));
      final reread = Completer<void>();
      var check = true;
      gateway.onCall = (name) {
        // The read after the refusal is held.
        if (name == 'getState' && !check) gateway.holdNext('getState', reread);
        if (name == 'declineSession') check = false;
      };
      await askToEnd(tester);
      await confirmEnd(tester);
      await tester.pump();
      await tester.pump();
      gateway.onCall = null;
      expect(gateway.count('declineSession'), 1);
      expect(find.text(WordHuntStrings.endRefused(en)), findsOneWidget);
      // Being read again: Start takes no tap.
      expect(startButton(tester).onTap, isNull);

      await openSupport(tester);
      await tester.tap(leaveRow(WordHuntStrings.endThisHunt(en)));
      await tester.pumpAndSettle();
      // Nothing was asked: the sheet closed, no question.
      expect(find.text(GameStrings.howToPlay), findsNothing);
      expect(find.text(WordHuntStrings.endHuntTitle(en)), findsNothing);
      // The refusal is still said.
      expect(find.text(WordHuntStrings.endRefused(en)), findsOneWidget);

      reread.complete();
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.endRefused(en)), findsOneWidget);
      expect(startButton(tester).onTap, isNotNull);
      // Back with data: End hunt asks again, and the line goes as it does.
      await askToEnd(tester);
      expect(find.text(WordHuntStrings.endRefused(en)), findsNothing);
    });

    testWidgets('the gear\'s Leave row says End this hunt on Start', (
      tester,
    ) async {
      await pump(tester, hunt: ready);
      expect(find.byType(WordHuntStartScreen), findsOneWidget);
      await openSupport(tester);
      expect(WordHuntStrings.endThisHunt(en), 'End this hunt');
      expect(leaveRow(WordHuntStrings.endThisHunt(en)), findsOneWidget);
      // The control: the row above is in the same sheet.
      expect(find.text(GameStrings.leaveGame), findsNothing);
      expect(find.text(WordHuntStrings.stopLooking(en)), findsNothing);
    });

    testWidgets('the gear\'s Leave row says Stop looking during the hunt', (
      tester,
    ) async {
      await pump(tester, hunt: hunting);
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      await openSupport(tester);
      expect(WordHuntStrings.stopLooking(en), 'Stop looking');
      expect(leaveRow(WordHuntStrings.stopLooking(en)), findsOneWidget);
      // The control: the row above is in the same sheet.
      expect(find.text(GameStrings.leaveGame), findsNothing);
      expect(find.text(WordHuntStrings.endThisHunt(en)), findsNothing);
    });

    testWidgets('End hunt that fails says so above Start, re-reads nothing, '
        'and can be asked again', (tester) async {
      await pump(tester, hunt: ready);
      gateway.failNext('declineSession', Exception('offline'));
      await askToEnd(tester);
      await confirmEnd(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('declineSession'), 1);
      expect(find.byType(WordHuntStartScreen), findsOneWidget);
      expect(find.text(GameStrings.notThrough), findsOneWidget);
      expect(find.text(WordHuntStrings.endRefused(en)), findsNothing);
      // The read before the write only; nothing marked or read after.
      expect(reads(), 2);
      expect(marks(tester), 0);
      expect(startScreen(tester).leaving, isFalse);
      expect(startButton(tester).onTap, isNotNull);

      await askToEnd(tester);
      expect(find.text(GameStrings.notThrough), findsNothing);
      await confirmEnd(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('declineSession'), 2);
      expect(gateway.hunt!.status, 'abandoned');
      expect(find.text(wordHuntRouterOpener), findsOneWidget);
    });

    testWidgets('while it is sent the screen takes no touch and a working sign '
        'shows', (tester) async {
      await pump(tester, hunt: ready);
      final checking = Completer<void>();
      final ending = Completer<void>();
      gateway
        ..holdNext('getState', checking)
        ..holdNext('declineSession', ending);
      await askToEnd(tester);
      expect(find.bySemanticsLabel(GameStrings.working), findsNothing);
      await confirmEnd(tester);
      await tester.pumpAndSettle();
      for (final (stage, hold) in [('the read', checking), ('the end', ending)]) {
        expect(find.byType(WordHuntStartScreen), findsOneWidget, reason: stage);
        expect(startScreen(tester).leaving, isTrue, reason: stage);
        expect(startButton(tester).onTap, isNull, reason: stage);
        expect(
          find.bySemanticsLabel(GameStrings.working),
          findsOneWidget,
          reason: stage,
        );
        final ignoring = tester.widget<IgnorePointer>(
          find
              .descendant(
                of: find.byType(WordHuntStartScreen),
                matching: find.byType(IgnorePointer),
              )
              .first,
        );
        expect(ignoring.ignoring, isTrue, reason: stage);
        hold.complete();
        await tester.pump();
        await tester.pump();
        if (stage == 'the read') expect(gateway.count('declineSession'), 1);
      }
      await tester.pumpAndSettle();
      expect(gateway.count('declineSession'), 1);
      expect(find.text(wordHuntRouterOpener), findsOneWidget);
    });

    testWidgets('two confirms end once', (tester) async {
      await pump(tester, hunt: ready);
      final scope = tester.widget<GameLeaveScope>(find.byType(GameLeaveScope));
      // Two taps in one frame: one question.
      scope.onLeave();
      scope.onLeave();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      final held = Completer<void>();
      gateway.holdNext('declineSession', held);
      await confirmEnd(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('declineSession'), 1);
      // While it runs, asked again twice: nothing is asked, nothing sent,
      // and it is still under way.
      scope.onLeave();
      scope.onLeave();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(startScreen(tester).leaving, isTrue);
      held.complete();
      await tester.pumpAndSettle();
      expect(gateway.count('declineSession'), 1);
      expect(find.text(wordHuntRouterOpener), findsOneWidget);
    });

    testWidgets('the partner starting between the read and the end: the end '
        'is refused and said, nothing ended', (tester) async {
      await pump(tester, hunt: ready);
      // The read before the end is held: it answers Start, nobody started.
      final checking = Completer<void>();
      gateway.holdNext('getState', checking);
      var started = 0;
      gateway.onCall = (name) {
        // The partner's Start lands as the end is made.
        if (name == 'declineSession') {
          started++;
          gateway.hunt = gateway.hunt!.copyWith(partnerStarted: true);
        }
      };
      await askToEnd(tester);
      await confirmEnd(tester);
      await tester.pump();
      expect(gateway.count('declineSession'), 0);
      checking.complete();
      await tester.pumpAndSettle();
      expect(started, 1);
      expect(gateway.count('declineSession'), 1);
      expect(gateway.ends, isEmpty);
      expect(gateway.hunt!.status, 'active');
      expect(find.byType(WordHuntStartScreen), findsOneWidget);
      expect(find.text(WordHuntStrings.endRefused(en)), findsOneWidget);
      expect(find.text(GameStrings.notThrough), findsNothing);
      expect(find.text(wordHuntRouterOpener), findsNothing);
    });

    testWidgets('End hunt answered after I started under the question ends '
        'nothing', (tester) async {
      await pump(tester, hunt: ready);
      await askToEnd(tester);
      // I started on another phone; the event reaches this one under the
      // question: the hunt is drawn under it.
      gateway.hunt = now().copyWith(started: true, secondsSinceStart: 0);
      await fire(tester);
      await tester.pumpAndSettle();
      expect(reads(), 2);
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      expect(find.text(WordHuntStrings.endHuntTitle(en)), findsOneWidget);
      await confirmEnd(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('declineSession'), 0);
      expect(reads(), 2);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(WordHuntHuntScreen), findsOneWidget);
      // The hunt's own leave still asks: Stop looking.
      await askToStop(tester);
    });

    testWidgets('Leave game tapped after the hunt moved on under the sheet '
        'closes the sheet and asks nothing', (tester) async {
      await pump(tester, hunt: ready);
      await openSupport(tester);
      // The hunt lapsed with the sheet open: read again, it is the ended
      // screen under it.
      gateway.hunt = now().copyWith(status: 'abandoned');
      await fire(tester);
      await tester.pumpAndSettle();
      expect(reads(), 2);
      expect(find.text(WordHuntStrings.endedTitle(en)), findsOneWidget);
      // The control: the row is there to tap.
      expect(leaveRow(WordHuntStrings.endThisHunt(en)), findsOneWidget);
      await tester.tap(leaveRow(WordHuntStrings.endThisHunt(en)));
      await tester.pumpAndSettle();
      expect(find.text(GameStrings.howToPlay), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
      expect(gateway.count('declineSession'), 0);
      expect(find.text(WordHuntStrings.endedTitle(en)), findsOneWidget);
    });

    testWidgets('during the hunt, Leave game still stops this player\'s '
        'looking and ends nothing for the partner', (tester) async {
      await pump(tester, hunt: hunting);
      await openSupport(tester);
      await tester.tap(leaveRow(WordHuntStrings.stopLooking(en)));
      await tester.pumpAndSettle();
      expect(find.text(WordHuntStrings.stopTitle(en)), findsOneWidget);
      expect(find.text(WordHuntStrings.endHuntTitle(en)), findsNothing);
      await confirmStop(tester);
      await tester.pumpAndSettle();
      expect(gateway.count('giveUp'), 1);
      expect(gateway.count('declineSession'), 0);
      expect(gateway.hunt!.status, 'active');
      expect(gateway.hunt!.mine, WordHuntStatus.gaveUp);
      expect(find.byType(WordHuntWaitScreen), findsOneWidget);
      expect(find.text(startTitle), findsNothing);
    });
  });
}
