import '../support/en.dart';
import 'dart:async';
import 'dart:convert';

import 'package:attune/app/routing/app_router.dart';
import 'package:attune/app/routing/routing_notifier.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/providers/locale_provider.dart';
import 'package:attune/features/games/platform/game_strings.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:attune/features/games/platform/shell/game_buttons.dart';
import 'package:attune/features/games/platform/shell/game_leave.dart';
import 'package:attune/features/games/thirty_six_questions/domain/thirty_six_chapter_state.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_answer_draft.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/providers/thirty_six_question_providers.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_completion_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_introduction_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_chapter_invitation_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_question_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_reveal_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_session_router_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/screens/thirty_six_waiting_screen.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/thirty_six_session_calls.dart';
import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../platform/support/controlled_live.dart';
import '../platform/support/game_alone_host.dart';
import '../platform/support/game_test_support.dart';
import 'support/shell_screens.dart';
import 'support/thirty_six_fakes.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

/// 36 Questions' frame and its session router: what the router draws
/// itself, its reads, its repair of a chapter with no rounds, Leave game,
/// and the route to it. The six screens it draws are the old ones until
/// Tasks 6 to 9 redraw them; each is tested through the router then.
void main() {
  setUpAll(loadGameTestFonts);

  const notFound = 'This chapter could not be found.';
  const chapterEnded = 'This chapter has ended';
  const invitationEnded = 'This invitation has ended';

  late MockThirtySixQuestionRepository repository;
  late FakeThirtySixSessionCalls calls;
  late ControlledLive live;

  setUp(() {
    repository = MockThirtySixQuestionRepository();
    calls = FakeThirtySixSessionCalls();
    live = ControlledLive();
  });
  tearDown(() => live.close());

  Future<Widget> host(
    Widget child, {
    List<Override> overrides = const [],
  }) => thirtySixHost(child, overrides: overrides);

  /// The app is in French here, so the language the repair passes is the
  /// app's and not a default.
  List<Override> routerOverrides({
    String? userId = 'user-a',
    List<Override> extra = const [],
  }) => [
    ...thirtySixOverrides(repository: repository, calls: calls, userId: userId),
    live.override,
    currentLocaleProvider.overrideWithValue(const Locale('fr')),
    ...extra,
  ];

  /// The router pushed over a page, so Back to games has somewhere to go.
  Future<void> pumpOpener(WidgetTester tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      await host(thirtySixOpener(), overrides: routerOverrides()),
    );
    await tester.pumpAndSettle();
  }

  /// The router alone, settled.
  Future<void> pumpRouter(
    WidgetTester tester, {
    String? userId = 'user-a',
    List<Override> extra = const [],
  }) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      await host(
        thirtySixRouter(),
        overrides: routerOverrides(userId: userId, extra: extra),
      ),
    );
    await tester.pumpAndSettle();
  }

  void stubRepair(Future<void> Function() answer) {
    when(
      () => repository.sendContinuationInvite(
        journeyId: any(named: 'journeyId'),
        relationshipId: any(named: 'relationshipId'),
        initiatorId: any(named: 'initiatorId'),
        chapter: any(named: 'chapter'),
        locale: any(named: 'locale'),
      ),
    ).thenAnswer((_) async {
      await answer();
      return thirtySixChapter();
    });
  }

  VerificationResult verifyRepair() => verify(
    () => repository.sendContinuationInvite(
      journeyId: any(named: 'journeyId'),
      relationshipId: any(named: 'relationshipId'),
      initiatorId: any(named: 'initiatorId'),
      chapter: any(named: 'chapter'),
      locale: any(named: 'locale'),
    ),
  );

  void verifyNoRepair() => verifyNever(
    () => repository.sendContinuationInvite(
      journeyId: any(named: 'journeyId'),
      relationshipId: any(named: 'relationshipId'),
      initiatorId: any(named: 'initiatorId'),
      chapter: any(named: 'chapter'),
      locale: any(named: 'locale'),
    ),
  );

  group('the frame', () {
    testWidgets('the header: the chapter small above, the question bold '
        'below', (tester) async {
      useSurface(tester, phone);
      await tester.pumpWidget(
        await host(
          const ThirtySixScaffold(chapter: 2, question: 5, child: SizedBox()),
        ),
      );

      expect(find.text('Question 5 of 12'), findsOneWidget);
      expect(find.text('Chapter 2: Deeper'), findsOneWidget);
      // The chapter is the small line above, as Truth or Dare's round is.
      expect(
        tester.getTopLeft(find.text('Chapter 2: Deeper')).dy,
        lessThan(tester.getTopLeft(find.text('Question 5 of 12')).dy),
      );
      // Control: without a question, the title is the heading.
      await tester.pumpWidget(
        await host(
          const ThirtySixScaffold(
            title: 'Your journey',
            chapter: 2,
            child: SizedBox(),
          ),
        ),
      );
      expect(find.text('Your journey'), findsOneWidget);
      expect(find.text('Chapter 2: Deeper'), findsOneWidget);
      expect(find.textContaining('Question'), findsNothing);
    });

    testWidgets('a body taller than the phone scrolls, and its button stays '
        'pinned', (tester) async {
      const small = Size(320, 568);
      useSurface(tester, small);
      final question = List.filled(80, 'word').join(' ').padRight(400, '?');
      expect(question.length, 400);
      await tester.pumpWidget(
        await host(
          ThirtySixScaffold(
            chapter: 1,
            question: 1,
            bottom: const GamePrimaryButton(label: 'Next'),
            child: ThirtySixQuestionCard(question: question),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // Taller than the space: there is somewhere to scroll to.
      final scrollable = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(ThirtySixScaffold),
          matching: find.byType(Scrollable),
        ),
      );
      expect(scrollable.position.maxScrollExtent, greaterThan(0));
      // The button is on the screen, whole.
      final button = tester.getRect(find.byType(GamePrimaryButton));
      expect(button.top, greaterThanOrEqualTo(0));
      expect(button.bottom, lessThanOrEqualTo(small.height));

      // Scrolled to the end, the question's last line sits above the
      // button, and the button has not moved.
      // From the top of the body, clear of the button.
      await tester.dragFrom(const Offset(160, 160), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(GamePrimaryButton)), button);
      expect(
        tester.getRect(find.byType(ThirtySixQuestionCard)).bottom,
        lessThanOrEqualTo(button.top),
      );
    });

    testWidgets('the gear opens settings, with Leave game only under a leave '
        'scope', (tester) async {
      useSurface(tester, phone);
      Future<void> openSupport() async {
        await tester.tap(find.bySemanticsLabel('Settings'));
        await tester.pumpAndSettle();
        await tester.tap(find.bySemanticsLabel('Support'));
        await tester.pumpAndSettle();
        expect(find.text('How to play'), findsOneWidget);
      }

      await tester.pumpWidget(
        await host(const ThirtySixScaffold(child: SizedBox())),
      );
      await openSupport();
      expect(find.text('Leave game'), findsNothing);
      // Without an onHowToPlay of its own, the game's rules open.
      await tester.tap(find.text('How to play'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('There is no clock. A chapter can wait for days.'),
        findsOneWidget,
      );

      // The control: under a scope, Leave game is there, and is the
      // scope's.
      var left = 0;
      // A new app, with no sheet left open from the first.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        await host(
          GameLeaveScope(
            onLeave: () => left++,
            child: const ThirtySixScaffold(child: SizedBox()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await openSupport();
      expect(find.text('Leave game'), findsOneWidget);
      await tester.tap(find.text('Leave game'));
      await tester.pumpAndSettle();
      expect(left, 1);
    });
  });

  group('what the router draws itself', () {
    testWidgets('a chapter that was ended says so, and Back to games goes '
        'back', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'abandoned',
        abandonReason: 'user_initiated',
      );
      await pumpOpener(tester);
      await openThirtySixChapter(tester);

      expect(find.text(chapterEnded), findsOneWidget);
      expect(
        find.text('Start again from 36 Questions whenever you like.'),
        findsOneWidget,
      );
      expect(find.text(invitationEnded), findsNothing);
      // Nothing to leave: Leave game is not offered. The control is the
      // Leave game group below, where the introduction is wrapped in one.
      expect(find.byType(GameLeaveScope), findsNothing);

      await tester.tap(find.text('Back to games'));
      await tester.pumpAndSettle();
      expect(find.text('open the chapter'), findsOneWidget);
      expect(find.byType(ThirtySixSessionRouterScreen), findsNothing);
    });

    testWidgets('an invitation that ran out says it ran out', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'abandoned',
        abandonReason: 'invite_expired',
        viewerStarted: false,
      );
      await pumpRouter(tester);

      expect(find.text(invitationEnded), findsOneWidget);
      expect(
        find.text(
          'Invitations last 48 hours. Start the chapter again from '
          '36 Questions.',
        ),
        findsOneWidget,
      );
      expect(find.text(chapterEnded), findsNothing);
      expect(find.text('Back to games'), findsOneWidget);
    });

    testWidgets('a session that is not there says so', (tester) async {
      await pumpOpener(tester);
      await openThirtySixChapter(tester);

      expect(calls.reads, ['s1']);
      expect(find.text(notFound), findsOneWidget);
      await tester.tap(find.text('Back to games'));
      await tester.pumpAndSettle();
      expect(find.text('open the chapter'), findsOneWidget);
      verifyNoRepair();
    });

    testWidgets('opened with nothing behind it, the header\'s back opens '
        'home and Back to games opens the hub', (tester) async {
      // Not found (no snapshot for s1): the router's own screen, with the
      // header and Back to games.
      Future<GoRouter> openAlone() async {
        useSurface(tester, phone);
        final router = await pumpGameAlone(
          tester,
          // The app's route for the session router; the only route it has.
          game: GoRoute(
            path: RouteNames.thirtySixSession,
            name: 'thirtySixSession',
            builder: (context, state) => thirtySixRouter(),
          ),
          location: RouteNames.thirtySixSession,
          prefs: await testPrefs(),
          overrides: routerOverrides(),
        );
        await tester.pump();
        await tester.pumpAndSettle();
        expect(find.text(notFound), findsOneWidget);
        expect(routerPages(router), 1);
        return router;
      }

      await openAlone();
      await tester.tap(find.bySemanticsLabel(GameStrings.back));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixSessionRouterScreen), findsNothing);
      expect(find.text(aloneHome), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      final router = await openAlone();
      await tester.tap(find.text(GameStrings.backToGames));
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixSessionRouterScreen), findsNothing);
      expect(find.text(aloneHub), findsOneWidget);
      expect(routerPages(router), 1);
      verifyNoRepair();
    });

    testWidgets('a session of another game is not found', (tester) async {
      // The real reader, against a server whose session is Truth or Dare's:
      // it reads it as none. Out of the test's fake time, where the client
      // and its requests run as they would.
      final paths = <String>[];
      final read = await tester.runAsync(() async {
        final client = SupabaseClient(
          'http://localhost:54321',
          'test-anon-key',
          httpClient: MockClient((request) async {
            paths.add(request.url.path);
            return http.Response(
              jsonEncode([
                {
                  'id': 's1',
                  'game_type': 'truth_or_dare',
                  'status': 'active',
                  'initiator_id': 'user-a',
                },
              ]),
              200,
              headers: {'content-type': 'application/json'},
              request: request,
            );
          }),
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );
        final container = ProviderContainer(
          overrides: [
            supabaseClientProvider.overrideWithValue(client),
            currentUserIdProvider.overrideWithValue('user-a'),
            // The client has no account of its own: user-a is signed in now.
            thirtySixSignedInNowProvider.overrideWithValue(() => 'user-a'),
          ],
        );
        try {
          return await container.read(thirtySixChapterReaderProvider)('s1');
        } finally {
          container.dispose();
          await client.dispose();
        }
      });
      // The session was asked for, and nothing more: it is not a chapter.
      expect(paths, ['/rest/v1/game_sessions']);
      expect(read, isNull);

      // What the reader said, through the router.
      calls.snapshots['s1'] = read;
      await pumpRouter(tester);
      expect(calls.reads, ['s1']);
      expect(find.text(notFound), findsOneWidget);
      verifyNoRepair();
    });

    testWidgets('signed out, it asks to sign in', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot();
      await pumpRouter(tester, userId: null);

      expect(find.text('Please sign in to continue.'), findsOneWidget);
      // Nothing is drawn from a chapter nobody may read. The controls: the
      // same finders find "not found" in 'a session that is not there says
      // so', and the introduction in 'is repaired once through the existing
      // call', over a chapter like this one.
      expect(find.text(notFound), findsNothing);
      expect(find.byType(ThirtySixChapterIntroductionScreen), findsNothing);
    });

    testWidgets('a first read that fails shows the error; Try again reads '
        'again', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'abandoned',
        abandonReason: 'user_initiated',
      );
      calls.failReads = 1;
      await pumpRouter(tester);

      // The control: the plain sentence is there.
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      // Never the exception itself.
      expect(find.textContaining('Exception'), findsNothing);
      expect(find.textContaining('network down'), findsNothing);
      expect(calls.reads, hasLength(1));

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(2));
      expect(find.text(chapterEnded), findsOneWidget);
      expect(find.text('Something went wrong.'), findsNothing);
    });

    testWidgets('opened again in the same app run, it shows the chapter as '
        'it is now', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'abandoned',
        abandonReason: 'user_initiated',
      );
      await pumpOpener(tester);
      await openThirtySixChapter(tester);
      expect(find.text(chapterEnded), findsOneWidget);
      expect(calls.reads, hasLength(1));

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(find.text('open the chapter'), findsOneWidget);

      // Away, the reader comes to say the invitation ran out. Opened again
      // in the same container: loading until the new read is in.
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'abandoned',
        abandonReason: 'invite_expired',
      );
      final hold = Completer<void>();
      calls.hold = hold;
      await tester.tap(find.text('open the chapter'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ThirtySixLoadingScreen), findsOneWidget);
      expect(find.text(chapterEnded), findsNothing);

      hold.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixLoadingScreen), findsNothing);
      expect(find.text(invitationEnded), findsOneWidget);
      expect(find.text(chapterEnded), findsNothing);
      expect(calls.reads, hasLength(2));
    });

    testWidgets('a partner\'s move reads the chapter again', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'abandoned',
        abandonReason: 'user_initiated',
      );
      await pumpRouter(tester);
      expect(find.text(chapterEnded), findsOneWidget);
      final before = calls.reads.length;

      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'abandoned',
        abandonReason: 'invite_expired',
      );
      live.fire();
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(before + 1));
      expect(find.text(invitationEnded), findsOneWidget);
      expect(find.text(chapterEnded), findsNothing);
    });

    testWidgets('a live event straight after the opening read: the chapter '
        'as the later read has it', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'abandoned',
        abandonReason: 'user_initiated',
      );
      useSurface(tester, phone);
      await tester.pumpWidget(
        await host(thirtySixRouter(), overrides: routerOverrides()),
      );
      // The gate asks for its read after its first frame.
      await tester.pump();
      // As the real provider does when its channel subscribes, just after
      // the screen's own read.
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'abandoned',
        abandonReason: 'invite_expired',
      );
      live.fire();
      await tester.pumpAndSettle();

      expect(calls.reads, hasLength(2));
      expect(find.text(invitationEnded), findsOneWidget);
      expect(find.text(chapterEnded), findsNothing);
      expect(find.byType(ThirtySixLoadingScreen), findsNothing);
    });
  });

  group('a chapter in play with no rounds', () {
    testWidgets('is repaired once through the existing call, then read '
        'again', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(rounds: const []);
      final repairing = Completer<void>();
      stubRepair(() async {
        await repairing.future;
        // What the repair leaves: twelve rounds, none answered.
        calls.snapshots['s1'] = thirtySixSnapshot();
      });
      await pumpRouter(tester);

      // While it runs: loading, never "not found".
      expect(find.byType(ThirtySixLoadingScreen), findsOneWidget);
      expect(find.text(notFound), findsNothing);
      verify(
        () => repository.sendContinuationInvite(
          journeyId: 'j1',
          relationshipId: 'rel-1',
          initiatorId: 'user-a',
          chapter: 1,
          locale: 'fr',
        ),
      ).called(1);

      repairing.complete();
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(2));
      final screen = tester.widget<ThirtySixChapterIntroductionScreen>(
        find.byType(ThirtySixChapterIntroductionScreen),
      );
      expect(screen.sessionId, 's1');
      expect(screen.chapter, 1);
      expect(find.text(notFound), findsNothing);

      // A partner's move reads it again; nothing is repaired again.
      live.fire();
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(3));
      verifyNoRepair();
    });

    testWidgets('repaired and still without rounds: not found, and no '
        'second repair', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'invited',
        rounds: const [],
      );
      stubRepair(() async {});
      await pumpRouter(tester);

      verifyRepair().called(1);
      expect(calls.reads, hasLength(2));
      expect(find.text(notFound), findsOneWidget);
      expect(find.byType(ThirtySixLoadingScreen), findsNothing);

      live.fire();
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(3));
      expect(find.text(notFound), findsOneWidget);
      verifyNoRepair();
    });

    testWidgets('a repair that fails: not found, and nothing read again', (
      tester,
    ) async {
      calls.snapshots['s1'] = thirtySixSnapshot(rounds: const []);
      when(
        () => repository.sendContinuationInvite(
          journeyId: any(named: 'journeyId'),
          relationshipId: any(named: 'relationshipId'),
          initiatorId: any(named: 'initiatorId'),
          chapter: any(named: 'chapter'),
          locale: any(named: 'locale'),
        ),
      ).thenThrow(Exception('Not enough questions'));
      await pumpRouter(tester);

      verifyRepair().called(1);
      expect(calls.reads, hasLength(1));
      expect(find.text(notFound), findsOneWidget);
      expect(find.text('Back to games'), findsOneWidget);
      expect(find.textContaining('Not enough'), findsNothing);
      expect(find.byType(ThirtySixLoadingScreen), findsNothing);
    });

    testWidgets('no chapter at all, or one that has ended with none: not '
        'found, and no repair', (tester) async {
      // The control for both is the first test of this group, where the
      // same call is made.
      await pumpRouter(tester);
      expect(find.text(notFound), findsOneWidget);
      verifyNoRepair();

      calls.snapshots['s1'] = thirtySixSnapshot(
        status: 'abandoned',
        rounds: const [],
      );
      live.fire();
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(2));
      expect(find.text(notFound), findsOneWidget);
      verifyNoRepair();
    });

    testWidgets('after a repair that worked, its re-read still out: loading, '
        'never "not found"', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(rounds: const []);
      final reread = Completer<void>();
      stubRepair(() async {
        calls.snapshots['s1'] = thirtySixSnapshot();
        // The re-read the repair asks for waits on the test.
        calls.hold = reread;
      });
      await pumpRouter(tester);

      expect(calls.reads, hasLength(2));
      expect(find.byType(ThirtySixLoadingScreen), findsOneWidget);
      // The control: the same finder finds the sentence in 'a repair that
      // fails', below.
      expect(find.text(notFound), findsNothing);

      reread.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ThirtySixChapterIntroductionScreen), findsOneWidget);
      expect(find.byType(ThirtySixLoadingScreen), findsNothing);
      expect(find.text(notFound), findsNothing);
      verifyRepair().called(1);
    });

    testWidgets('after a repair that worked, a re-read that fails: the error '
        'with Try again, then the chapter, repaired once', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(rounds: const []);
      stubRepair(() async {
        calls.snapshots['s1'] = thirtySixSnapshot();
        calls.failReads = 1;
      });
      await pumpRouter(tester);

      expect(calls.reads, hasLength(2));
      expect(find.text('Something went wrong.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.byType(ThirtySixLoadingScreen), findsNothing);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(3));
      expect(find.byType(ThirtySixChapterIntroductionScreen), findsOneWidget);
      expect(find.text('Something went wrong.'), findsNothing);
      verifyRepair().called(1);
    });

    testWidgets('rounds that arrive while the repair runs: loading until it '
        'has returned and its re-read is in', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot(rounds: const []);
      final repairing = Completer<void>();
      stubRepair(() async {
        await repairing.future;
        calls.snapshots['s1'] = thirtySixSnapshot();
      });
      await pumpRouter(tester);
      expect(find.byType(ThirtySixLoadingScreen), findsOneWidget);

      // Each insert is a live event: one lands with five rounds made.
      calls.snapshots['s1'] = thirtySixSnapshot(
        rounds: [
          for (var number = 1; number <= 5; number++)
            thirtySixRoundView(number: number),
        ],
      );
      live.fire();
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(2));
      expect(find.byType(ThirtySixLoadingScreen), findsOneWidget);
      expect(find.byType(ThirtySixChapterIntroductionScreen), findsNothing);

      // The repair returns; its re-read has twelve.
      repairing.complete();
      await tester.pumpAndSettle();
      expect(calls.reads, hasLength(3));
      expect(find.byType(ThirtySixLoadingScreen), findsNothing);
      expect(find.byType(ThirtySixChapterIntroductionScreen), findsOneWidget);
      verifyRepair().called(1);
    });
  });

  group('Leave game', () {
    /// The router over [chapter], this visit looking at its first round,
    /// which is revealed, settled. The reveal draws from the chapter and
    /// reads nothing of its own.
    Future<void> pumpOnReveal(
      WidgetTester tester,
      ThirtySixChapterSnapshot chapter,
    ) async {
      calls.snapshots['s1'] = chapter;
      useSurface(tester, phone);
      await tester.pumpWidget(
        await host(
          thirtySixRouter(),
          overrides: routerOverrides(extra: [thirtySixVisitOn('r1')]),
        ),
      );
      // The gate asks for its read after its first frame.
      await tester.pump();
      live.fire();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    testWidgets(
      'a chapter in play, on a revealed round: offered (the control)',
      (tester) async {
        await pumpOnReveal(tester, thirtySixSnapshot(mine: 1, revealed: 1));
        expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
        expect(find.byType(GameLeaveScope), findsOneWidget);
      },
    );

    testWidgets('a completed chapter, on a revealed round: not offered', (
      tester,
    ) async {
      await pumpOnReveal(
        tester,
        thirtySixSnapshot(status: 'completed', mine: 12, revealed: 12),
      );
      // The same step as the control above.
      expect(find.byType(ThirtySixRevealScreen), findsOneWidget);
      expect(find.byType(GameLeaveScope), findsNothing);
    });

    testWidgets(
      'an ended chapter, looked at on a revealed round: not offered',
      (tester) async {
        await pumpOnReveal(
          tester,
          thirtySixSnapshot(
            status: 'abandoned',
            abandonReason: 'user_initiated',
            mine: 1,
            revealed: 1,
          ),
        );
        // An ended chapter is said to have ended, whatever the visit holds.
        expect(find.text(chapterEnded), findsOneWidget);
        expect(find.byType(GameLeaveScope), findsNothing);
      },
    );

    test('is offered on the steps of a chapter in play, and on no other', () {
      expect(ThirtySixStepKind.values, isNotEmpty);
      expect(
        {
          for (final kind in ThirtySixStepKind.values)
            if (thirtySixOffersLeave(kind)) kind,
        },
        {
          ThirtySixStepKind.invitationSent,
          ThirtySixStepKind.introduction,
          ThirtySixStepKind.question,
          ThirtySixStepKind.waiting,
          ThirtySixStepKind.reveal,
        },
      );
    });

    testWidgets('the router puts it around the introduction, and End '
        'journey ends it once and goes back', (tester) async {
      calls.snapshots['s1'] = thirtySixSnapshot();
      when(
        () => repository.abandonJourney(journeyId: any(named: 'journeyId')),
      ).thenAnswer((_) async {});
      await pumpOpener(tester);
      await openThirtySixChapter(tester);
      expect(find.byType(ThirtySixChapterIntroductionScreen), findsOneWidget);

      final scope = tester.widget<GameLeaveScope>(find.byType(GameLeaveScope));
      // Two asks in one frame: one question.
      scope.onLeave();
      scope.onLeave();
      await tester.pumpAndSettle();
      expect(find.text('End this journey?'), findsOneWidget);
      expect(
        find.text(
          'The journey ends for you and Ama, and the chapter in play with '
          'it. A new journey starts again from Chapter 1.',
        ),
        findsOneWidget,
      );
      expect(find.text('Keep going'), findsOneWidget);

      await tester.tap(find.text('End journey'));
      await tester.pumpAndSettle();
      verify(() => repository.abandonJourney(journeyId: 'j1')).called(1);
      expect(find.text('open the chapter'), findsOneWidget);
    });
  });

  test('each step is drawn by its screen, with the chapter\'s values', () {
    void back() {}
    final chapter = thirtySixSnapshot(chapter: 2, mine: 3, revealed: 2);
    final waiting = chapter.rounds[2];
    final revealed = chapter.rounds[1];
    final open = chapter.rounds[3];
    expect(chapter.rounds, hasLength(12));

    Widget screen(ThirtySixStepKind kind, [ThirtySixRoundView? round]) =>
        thirtySixStepScreen(ThirtySixStep(kind, round), chapter, onBack: back, l: en);

    final drawn = {
      for (final kind in ThirtySixStepKind.values)
        kind: switch (kind) {
          ThirtySixStepKind.question => screen(kind, open),
          ThirtySixStepKind.waiting => screen(kind, waiting),
          ThirtySixStepKind.reveal => screen(kind, revealed),
          _ => screen(kind),
        },
    };
    expect(drawn, isNotEmpty);

    final invitation =
        drawn[ThirtySixStepKind.invitation]!
            as ThirtySixChapterInvitationScreen;
    expect(
      (invitation.sessionId, invitation.chapter, invitation.isInitiator),
      ('s1', 2, false),
    );
    final sent =
        drawn[ThirtySixStepKind.invitationSent]!
            as ThirtySixChapterInvitationScreen;
    expect((sent.sessionId, sent.chapter, sent.isInitiator), ('s1', 2, true));
    final introduction =
        drawn[ThirtySixStepKind.introduction]!
            as ThirtySixChapterIntroductionScreen;
    expect((introduction.sessionId, introduction.chapter), ('s1', 2));
    final question =
        drawn[ThirtySixStepKind.question]! as ThirtySixQuestionScreen;
    expect((question.sessionId, question.chapter), ('s1', 2));
    expect(question.key, const ValueKey('thirty-six-question-r4-Question 4?'));
    final wait = drawn[ThirtySixStepKind.waiting]! as ThirtySixWaitingScreen;
    expect(
      (
        wait.sessionId,
        wait.roundId,
        wait.roundNumber,
        wait.totalRounds,
        wait.chapter,
        wait.questionText,
        wait.answerText,
      ),
      ('s1', 'r3', 3, 12, 2, 'Question 3?', 'My answer 3'),
    );
    expect(wait.key, const ValueKey('thirty-six-waiting-r3'));
    final reveal = drawn[ThirtySixStepKind.reveal]! as ThirtySixRevealScreen;
    expect(
      (
        reveal.sessionId,
        reveal.roundId,
        reveal.roundNumber,
        reveal.totalRounds,
        reveal.chapter,
        reveal.questionText,
        reveal.userAnswer,
      ),
      ('s1', 'r2', 2, 12, 2, 'Question 2?', 'My answer 2'),
    );
    expect(reveal.key, const ValueKey('thirty-six-reveal-r2'));
    final completion =
        drawn[ThirtySixStepKind.completion]!
            as ThirtySixChapterCompletionScreen;
    expect((completion.sessionId, completion.chapter), ('s1', 2));
    // A round with no answer of the viewer's is waited on with ''.
    final removed = thirtySixSnapshot(
      rounds: [thirtySixRoundView(myAnswerRemoved: true)],
    );
    final emptyWait =
        thirtySixStepScreen(
              ThirtySixStep(ThirtySixStepKind.waiting, removed.rounds.single),
              removed,
              onBack: back,
              l: en,
            )
            as ThirtySixWaitingScreen;
    expect(emptyWait.answerText, '');
    expect(emptyWait.totalRounds, 1);

    expect(drawn[ThirtySixStepKind.notFound], isA<ThirtySixStatusScreen>());
    expect(
      (drawn[ThirtySixStepKind.notFound]! as ThirtySixStatusScreen).title,
      notFound,
    );
    expect(drawn[ThirtySixStepKind.ended], isA<ThirtySixStatusScreen>());
    expect(
      thirtySixStepScreen(
        const ThirtySixStep(ThirtySixStepKind.notFound),
        null,
        onBack: back,
        l: en,
      ),
      isA<ThirtySixStatusScreen>(),
    );
  });

  final lightApps = <String, ThemeData>{
    'ThemeData.light()': ThemeData.light(),
    'app light theme': AppTheme.lightTheme,
  };
  final screens = thirtySixRouterScreens();
  test('the screens below have something to check', () {
    expect(
      screens.keys,
      containsAll(['ended', 'expired', 'not_found', 'error', 'signed_out']),
    );
  });
  for (final (themeName, theme, name, screen) in [
    for (final themed in lightApps.entries)
      for (final screen in screens.entries)
        (themed.key, themed.value, screen.key, screen.value),
  ]) {
    testWidgets('$name: everything written on the router\'s own screens can '
        'be read, in a light app too (under $themeName)', (tester) async {
      await pumpThirtySixScreen(tester, screen, theme: theme);

      final ink = thirtySixInkWhereItSits(tester);
      expect(ink, isNotEmpty);
      // The control: the top of the body is on the purple, where the
      // ground's contrast would not hold.
      expect(
        thirtySixBackdropAt(0, phone.height).computeLuminance(),
        greaterThan(GameTheme.ground.computeLuminance() * 10),
      );
      expect(
        ink
            .where((piece) => piece.contrast < piece.needed)
            .map(
              (piece) => '${piece.text} (${piece.contrast.toStringAsFixed(2)})',
            ),
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    });
  }

  group('a screen opened by its older route', () {
    testWidgets('hands over to the session router after its first frame; '
        'under another name it stays', (tester) async {
      useSurface(tester, phone);
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, __) => const Text('home')),
          GoRoute(
            path: '/thirtySixQuestion',
            name: 'thirtySixQuestion',
            builder: (_, __) => const _LegacyProbe(),
          ),
          GoRoute(
            path: '/elsewhere',
            name: 'elsewhere',
            builder: (_, __) => const _LegacyProbe(),
          ),
          GoRoute(
            path: '/thirtySixSession',
            name: 'thirtySixSession',
            builder: (_, state) => Text('session ${state.extra}'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,routerConfig: router)),
      );
      await tester.pumpAndSettle();
      expect(thirtySixLegacyRouteNames, hasLength(6));
      expect(thirtySixLegacyRouteNames, contains('thirtySixQuestion'));

      _probeSaw.clear();
      unawaited(router.pushNamed('thirtySixQuestion'));
      await tester.pumpAndSettle();
      // It was drawn, and from its first frame knew it was about to go.
      expect(_probeSaw, isNotEmpty);
      expect(_probeSaw, everyElement(isTrue));
      expect(find.text('session s1'), findsOneWidget);
      expect(find.byType(_LegacyProbe), findsNothing);
      // In its place, not over it: back is home.
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);

      // The control: by another name it is not replaced.
      _probeSaw.clear();
      unawaited(router.pushNamed('elsewhere'));
      await tester.pumpAndSettle();
      expect(find.text('legacy false'), findsOneWidget);
      expect(_probeSaw, isNotEmpty);
      expect(_probeSaw, everyElement(isFalse));
      expect(find.textContaining('session'), findsNothing);
    });
  });

  test('the route exists under the /thirtySix prefix and builds the '
      'router', () {
    final notifier = RoutingNotifier();
    final router = createAppRouter(notifier);
    addTearDown(() {
      router.dispose();
      notifier.dispose();
    });
    expect(RouteNames.thirtySixSession, '/thirtySixSession');
    expect(router.namedLocation('thirtySixSession'), '/thirtySixSession');
    expect(RouteNames.thirtySixSession, startsWith('/thirtySix'));

    GoRoute? named(List<RouteBase> routes) {
      for (final route in routes) {
        if (route is GoRoute && route.name == 'thirtySixSession') return route;
        final inner = named(route.routes);
        if (inner != null) return inner;
      }
      return null;
    }

    final route = named(router.configuration.routes);
    expect(route, isNotNull);
    GoRouterState state(Object? extra) => GoRouterState(
      router.configuration,
      uri: Uri.parse('/thirtySixSession'),
      matchedLocation: '/thirtySixSession',
      name: 'thirtySixSession',
      path: '/thirtySixSession',
      fullPath: '/thirtySixSession',
      pathParameters: const {},
      extra: extra,
      pageKey: const ValueKey<String>('thirtySixSession'),
    );

    final built = route!.builder!(_FakeContext(), state('s9'));
    expect(built, isA<ThirtySixSessionRouterScreen>());
    expect((built as ThirtySixSessionRouterScreen).sessionId, 's9');

    final missing = route.builder!(_FakeContext(), state(null));
    expect(missing, isA<Scaffold>());
    final body = (missing as Scaffold).body! as Center;
    expect((body.child! as Text).data, 'Chapter unavailable.');
  });
}

class _FakeContext extends Fake implements BuildContext {}

/// What each build of [_LegacyProbe] knew.
final List<bool> _probeSaw = [];

/// A screen of the game with the legacy-route mixin, saying what it knows.
class _LegacyProbe extends ConsumerStatefulWidget {
  const _LegacyProbe();

  @override
  ConsumerState<_LegacyProbe> createState() => _LegacyProbeState();
}

class _LegacyProbeState extends ConsumerState<_LegacyProbe>
    with ThirtySixLegacyRoute<_LegacyProbe> {
  @override
  String get legacySessionId => 's1';

  @override
  Widget build(BuildContext context) {
    _probeSaw.add(openedByLegacyRoute);
    return Text('legacy $openedByLegacyRoute');
  }
}
