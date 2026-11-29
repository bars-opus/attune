// Spec 1 W2a (§5.4): createAppRouter wires appRedirect and the five v2
// sign-in routes; main.dart's boot values and invite link (sign_in_boot.dart)
// land where the spec says. The rule table itself is sign_in_redirect_test.
import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:attune/app/routing/app_router.dart';
import 'package:attune/app/routing/routing_notifier.dart';
import 'package:attune/app/routing/sign_in_boot.dart';
import 'package:attune/app/routing/sign_in_redirect.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/config/env.dart';
import 'package:attune/core/flags/public_app_config.dart';
import 'package:attune/core/metrics/metric_counter.dart';
import 'package:attune/core/platform/sim_country.dart';
import 'package:attune/core/providers/routing_providers.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/services/shared_preferences_service.dart';
import 'package:attune/core/utils/screen_util_config.dart';
import 'package:attune/features/auth/sign_up/data/account_service.dart';
import 'package:attune/features/auth/sign_up/data/age_gate_store.dart';
import 'package:attune/features/auth/sign_up/data/sign_up_gateways.dart';
import 'package:attune/features/auth/sign_up/data/sms_code_listener.dart';
import 'package:attune/features/auth/sign_up/domain/sign_up_draft.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/sign_up_flow.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/under_age_stop_screen.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/welcome_screen.dart';
import 'package:attune/features/onboarding/data/onboarding_store.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_account_gateway.dart';
import '../../helpers/fake_sign_up.dart';
import '../../features/auth/sign_up/dob_fields_helper.dart';
import '../../helpers/flow_harness.dart';

Future<(GoRouter, SharedPreferences)> _pumpAppRouter(
  WidgetTester tester,
  RoutingNotifier notifier, {
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final router = createAppRouter(notifier);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        routingNotifierProvider.overrideWith((ref) => notifier),
        publicAppConfigGatewayProvider.overrideWithValue(
          FakePublicConfigGateway(),
        ),
        ...overrides,
      ],
      child: ScreenUtilConfig.builder(
        builder:
            (_) => MaterialApp.router(
              theme: AppTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  return (router, prefs);
}

String _location(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.toString();

/// Every path the app router registers: a child's path joined to its
/// parent's, each `:param` filled in, as `state.matchedLocation` reads.
List<String> _registeredPaths(List<RouteBase> routes, [String parent = '']) => [
  for (final route in routes)
    if (route is GoRoute) ...[
      _join(parent, route.path),
      ..._registeredPaths(route.routes, _join(parent, route.path)),
    ] else
      ..._registeredPaths(route.routes, parent),
];

String _join(String parent, String path) {
  final joined =
      path.startsWith('/')
          ? path
          : parent.endsWith('/')
          ? '$parent$path'
          : '$parent/$path';
  return joined.replaceAll(RegExp(r':\w+'), 'x');
}

/// The 122 paths the router registered before Spec 1 W2 (HEAD 360db8d1),
/// frozen: none of them may ever become a v2-only route.
const _todayPaths = <String>[
  '/_invisible',
  '/intro',
  '/home',
  '/login',
  '/onboarding',
  '/profile',
  '/anonymousProfile',
  '/commentThread',
  '/editOpinion',
  '/quoteCompose',
  '/opinionEngagement',
  '/tagBrowse',
  '/healingJourney',
  '/reflectionJournal',
  '/journalEntry',
  '/pulse',
  '/timeline',
  '/together',
  '/planning',
  '/planning/entry',
  '/opinionLoader',
  '/couples-calendar/add',
  '/couples-calendar/family',
  '/chatInsights',
  '/chatImport',
  '/weeklyCheckin',
  '/checkinComplete',
  '/logMomentType',
  '/quizEntry',
  '/attachmentQuiz',
  '/attachmentQuizLoading',
  '/attachmentQuizResult',
  '/conflictStyleQuiz',
  '/conflictStyleLoading',
  '/conflictStyleResult',
  '/loveLanguageQuiz',
  '/loveLanguageResult',
  '/communicationStyleQuiz',
  '/communicationStyleLoading',
  '/communicationStyleResult',
  '/partnerQuizResult',
  '/healingStage',
  // Spec 2 W3a (§3.14) removed the seven v1 Dating paths.
  '/logMomentDetails',
  '/thirtySixChapterInvitation',
  '/thirtySixChapterIntroduction',
  '/thirtySixQuestion',
  '/thirtySixChapterCompletion',
  '/thirtySixWaiting',
  '/thirtySixReveal',
  '/thirtySixJourneyCompletion',
  '/thirtySixChapterHistory',
  '/truthOrDareGame',
  '/truthOrDareToneSelector',
  '/truthOrDareSessionRouter',
  '/customTruthOrDareList',
  '/customTruthOrDareCreate',
  '/truthOrDareHistory',
  '/truthReveal',
  '/dareReveal',
  '/thirtySixQuestions',
  '/thirtySixJourneyOverview',
  '/communityFeed',
  '/thisOrThatGamesHub',
  '/thisOrThatToneSelector',
  '/thisOrThatSessionRouter',
  '/mirrorGame',
  '/slidingScaleGame',
  '/scenarioGame',
  '/loveMap',
  '/customQuestionList',
  '/customQuestionCreate',
  '/thisOrThatSessionHistory',
  '/thisOrThatSessionDetail',
  '/thisOrThatCustomList',
  '/thisOrThatCustomCreate',
  '/neutralScreen',
  '/notificationInbox',
  '/chatScreen',
  '/chat-channel',
  '/previous-relationships',
  '/starred-messages',
  '/chat-media',
  '/chat-message-search',
  '/image-caption',
  '/video-trim',
  '/ephemeral-camera',
  '/streak-camera',
  '/image-viewer',
  '/video-viewer',
  '/ephemeral-video-viewer',
  '/settings',
  '/language',
  '/theme',
  '/licenses',
  '/safety-resources',
  '/settings/safety-pin',
  '/settings/signed-in-devices',
  '/settings/download-my-data',
  '/support/outside-perspective',
  '/settings/quiet',
  '/settings/hidden-periods',
  '/appreciation-jar',
  '/allLegalDocumentation',
  '/appInfoScreen',
  '/blockedAccountsScreen',
  '/mutedAuthorsScreen',
  '/games/paint-ball/lobby/x',
  '/games/paint-ball/battle/x',
  '/games/paint-ball/history/x',
  '/games/paint-ball/knockout/x',
  '/games/snakes/x',
  '/games/constellation/prototype',
  '/games/dots-and-boxes/prototype',
  '/games/word-hunt/x',
  '/ask2/x',
];

void main() {
  test('the five v2 sign-in routes are registered', () {
    final notifier = RoutingNotifier();
    final router = createAppRouter(notifier);
    addTearDown(() {
      router.dispose();
      notifier.dispose();
    });
    for (final location in [
      RouteNames.welcome,
      RouteNames.signUp,
      RouteNames.guestAge,
      RouteNames.invite,
      RouteNames.ageStop,
    ]) {
      final match = router.configuration.findMatch(location);
      expect(match.error, isNull, reason: location);
      expect(
        (match.matches.last.route as GoRoute).path,
        location,
        reason: location,
      );
    }
  });

  group('flag off: every route the router registers is today\'s (M-7)', () {
    late List<String> registered;

    setUp(() {
      final notifier = RoutingNotifier();
      final router = createAppRouter(notifier);
      registered = _registeredPaths(router.configuration.routes);
      router.dispose();
      notifier.dispose();
    });

    test('no route that exists today is v2-only', () {
      expect(_todayPaths.toSet().intersection(flowV2OnlyRoutes), isEmpty);
      expect(registered.toSet().containsAll(flowV2OnlyRoutes), isTrue);
      expect(registered, containsAll(_todayPaths));
    });

  });

  group(
    'boot values (I-2: main.dart reads them through bootRoutingNotifier)',
    () {
      setUp(() {
        SharedPreferences.setMockInitialValues({});
        FlutterSecureStorage.setMockInitialValues({});
      });

      test(
        'a fresh install: first launch, the build default, no gate, no block',
        () async {
          final r = bootRoutingNotifier(await SharedPreferences.getInstance());
          expect(r.isFirstLaunch, isTrue);
          expect(r.flowV2, Environment.flowV2Default);
          expect(r.guestAgeOk, isFalse);
          expect(r.underAgeBlocked, isFalse);
        },
      );

      test(
        'reads the cached flag, the passed gate and a block in force',
        () async {
          final prefs = await SharedPreferences.getInstance();
          await PreferencesService(prefs).setFirstLaunchCompleted();
          await PublicAppConfigCache(prefs).write(
            PublicAppConfig.fromJson({
              'flags': {'flow_signin_v2': true},
            }),
          );
          await prefs.setBool(AgeGateStore.guestOkKey, true);
          await prefs.setString(
            AgeGateStore.blockUntilKey,
            DateTime.now()
                .toUtc()
                .add(const Duration(days: 3))
                .toIso8601String(),
          );

          final r = bootRoutingNotifier(prefs);
          expect(r.isFirstLaunch, isFalse);
          expect(
            r.flowV2,
            isTrue,
            reason: 'the cached config, not the default',
          );
          expect(r.guestAgeOk, isTrue);
          expect(r.underAgeBlocked, isTrue);

          final later = bootRoutingNotifier(
            prefs,
            now: () => DateTime.now().add(const Duration(days: 4)),
          );
          expect(later.underAgeBlocked, isFalse, reason: 'the block has ended');
        },
      );

      test(
        'a block set after G1: the next launch sends guest /home to G1, then '
        'X1 (ruling N-1)',
        () async {
          final prefs = await SharedPreferences.getInstance();
          await PreferencesService(prefs).setFirstLaunchCompleted();
          await PublicAppConfigCache(prefs).write(
            PublicAppConfig.fromJson({
              'flags': {'flow_signin_v2': true},
            }),
          );
          final store = AgeGateStore(prefs);
          await store.passGuestGate(1990);
          await store.block();

          // Signed out: Supabase isn't initialised in this test.
          final r = bootRoutingNotifier(prefs);
          expect(r.guestAgeOk, isFalse);
          expect(appRedirect(r, RouteNames.home), RouteNames.guestAge);
          expect(appRedirect(r, RouteNames.guestAge), RouteNames.ageStop);
        },
      );
    },
  );

  testWidgets('flag on, first launch: the app router opens the intro, and '
      'Get started opens Welcome on top', (tester) async {
    final notifier = RoutingNotifier(
      isFirstLaunch: true,
      flowV2: true,
      currentUserId: () => null,
    );
    final (router, _) = await _pumpAppRouter(tester, notifier);
    expect(_location(router), RouteNames.start);
    expect(find.text('Get started'), findsOneWidget);
    router.push(RouteNames.welcome);
    await tester.pumpAndSettle();
    // A push leaves the reported location alone; Welcome is on screen,
    // asking the path (owner 2026-11-26).
    expect(find.text('How would you like to use Attune?'), findsOneWidget);
    // Fix round I-2: /welcome?back= reaches WelcomeScreen.
    expect(
      tester.widget<WelcomeScreen>(find.byType(WelcomeScreen)).backTo,
      isNull,
    );
    // Its back pops to the intro under it.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('How would you like to use Attune?'), findsNothing);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('Get started flies into Welcome\'s Continue (owner '
      '2026-11-27)', (tester) async {
    final notifier = RoutingNotifier(
      isFirstLaunch: true,
      flowV2: true,
      currentUserId: () => null,
    );
    await _pumpAppRouter(tester, notifier);
    // The intro waits for its image (it decodes off the fake clock), then
    // Get started rises into place.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.tap(find.text('Get started'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    // Mid-flight: the shuttle holds both buttons, fading one into the other.
    final shuttle = find.byWidgetPredicate(
      (w) =>
          w is Stack &&
          w.fit == StackFit.expand &&
          w.children.length == 2 &&
          w.children.every((c) => c is Opacity),
    );
    expect(shuttle, findsOneWidget);
    expect(
      find.descendant(of: shuttle, matching: find.text('Get started')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: shuttle, matching: find.text('Continue')),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(shuttle, findsNothing);
    expect(find.text('Continue'), findsOneWidget);
    // And back: it flies home again.
    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(shuttle, findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('Welcome\'s Continue flies into A1\'s (owner 2026-11-28)', (
    tester,
  ) async {
    final notifier = RoutingNotifier(
      isFirstLaunch: true,
      flowV2: true,
      currentUserId: () => null,
    );
    final (router, _) = await _pumpAppRouter(tester, notifier);
    router.push(RouteNames.welcome);
    await tester.pumpAndSettle();
    await tester.tap(find.text('With my partner'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final shuttle = find.byWidgetPredicate(
      (w) =>
          w is Stack &&
          w.fit == StackFit.expand &&
          w.children.length == 2 &&
          w.children.every((c) => c is Opacity),
    );
    // Continue and, since 2026-11-28, the back button: both fly on.
    expect(shuttle, findsNWidgets(2), reason: 'the buttons are in flight');
    expect(
      find.descendant(of: shuttle, matching: find.text('Continue')),
      findsWidgets,
    );
    expect(
      find.descendant(of: shuttle, matching: find.byTooltip('Back')),
      findsWidgets,
    );
    await tester.pumpAndSettle();
    // With my partner: A1's title follows the path (owner 2026-11-28).
    expect(find.text("Glad you'll use Attune with your partner."), findsOneWidget);
    // The intro under it still has its image wait running.
    await tester.pump(const Duration(seconds: 2));
  });

  // Entry gates fix 4 (2026-11-27): whatever flow_signin_v2 says, as the
  // new sign-in is the only one (the flag-off /onboarding visit took the
  // code before consent and the date of birth).
  for (final flowV2 in [true, false]) {
  testWidgets('cold start: an invite link (flag ${flowV2 ? 'on' : 'off'}) '
      'opens RI-1 and still clears first launch (I-2)', (tester) async {
    final notifier = RoutingNotifier(
      isFirstLaunch: true,
      flowV2: flowV2,
      currentUserId: () => null,
    );
    final (router, prefs) = await _pumpAppRouter(tester, notifier);
    expect(PreferencesService(prefs).isFirstLaunch, isTrue);

    // What main.dart's link handler stores for a signed-out phone: the
    // anonymous slot, never an account's.
    await OnboardingStore.storeInviteFromLink(prefs, 'K7P2QM');
    expect(prefs.getKeys().where((k) => k.contains('pending_invite')), [
      'attune.onboarding.anonymous.pending_invite',
    ]);

    await openInviteLanding(appNavigatorKey.currentContext!);
    await tester.pumpAndSettle();
    expect(_location(router), RouteNames.invite);
    expect(find.text("You've been invited to Attune"), findsOneWidget);
    expect(PreferencesService(prefs).isFirstLaunch, isFalse);
    expect(notifier.isFirstLaunch, isFalse);
  });
  }

  for (final (name, flowV2, userId) in [
    ('flag off, signed in', false, 'user-1'),
    ('flag on, signed in', true, 'user-1'),
  ]) {
    testWidgets('an invite link, $name: today\'s /onboarding, first launch '
        'cleared (I-2)', (tester) async {
      final h = await pumpFlowScreen(
        tester,
        () => const Text('start'),
        routing: RoutingNotifier(
          isFirstLaunch: true,
          flowV2: flowV2,
          currentUserId: () => userId,
        ),
      );
      await openInviteLanding(tester.element(find.text('start')));
      await tester.pumpAndSettle();
      expect(h.location, RouteNames.onboarding);
      expect(PreferencesService(h.prefs).isFirstLaunch, isFalse);
      expect(h.routing.isFirstLaunch, isFalse);
    });
  }

  testWidgets('a warm link while RI-2 asks for a code shows RI-1 (M-6)', (
    tester,
  ) async {
    final notifier = RoutingNotifier(
      isFirstLaunch: true,
      flowV2: true,
      currentUserId: () => null,
    );
    final (router, prefs) = await _pumpAppRouter(tester, notifier);
    router.go(RouteNames.invite);
    await tester.pumpAndSettle();
    expect(find.text('Enter your invite code'), findsOneWidget);

    await OnboardingStore.storeInviteFromLink(prefs, 'K7P2QM');
    await openInviteLanding(appNavigatorKey.currentContext!);
    await tester.pumpAndSettle();
    expect(_location(router), RouteNames.invite);
    expect(find.text("You've been invited to Attune"), findsOneWidget);
    expect(find.text('Enter your invite code'), findsNothing);
  });

  testWidgets('W2b: /signup builds SignUpFlow from its entry and back '
      'parameters', (tester) async {
    final notifier = RoutingNotifier(
      flowV2: true,
      guestAgeOk: true,
      currentUserId: () => null,
    );
    final (router, _) = await _pumpAppRouter(
      tester,
      notifier,
      overrides: [
        codeSenderProvider.overrideWithValue(FakeCodeSender()),
        signUpAuthProvider.overrideWithValue(FakeSignUpAuth()),
        accountServiceProvider.overrideWithValue(
          AccountService(FakeAccountGateway()),
        ),
        metricCounterProvider.overrideWithValue(MetricCounter((key) async {})),
        deviceCountryProvider.overrideWith(
          (ref) async => (sim: 'GH', region: null),
        ),
      ],
    );
    router.go('${RouteNames.signUp}?entry=returning&back=%2Fhome');
    await tester.pumpAndSettle();
    final flow = tester.widget<SignUpFlow>(find.byType(SignUpFlow));
    expect(flow.entry, SignUpEntry.returning);
    expect(flow.backTo, RouteNames.home);
    expect(find.text("What's your phone number?"), findsOneWidget);

    // A fresh visit with no entry: a new account, from A1.
    router.go(RouteNames.welcome);
    await tester.pumpAndSettle();
    router.go(RouteNames.signUp);
    await tester.pumpAndSettle();
    expect(
      tester.widget<SignUpFlow>(find.byType(SignUpFlow)).entry,
      SignUpEntry.newAccount,
    );
    expect(find.text("What would you like to be called?"), findsOneWidget);
    expect(tester.widget<SignUpFlow>(find.byType(SignUpFlow)).path, isNull);

    router.go('${RouteNames.welcome}?back=%2Fhome%3Ftab%3Dchat');
    await tester.pumpAndSettle();
    expect(
      tester.widget<WelcomeScreen>(find.byType(WelcomeScreen)).backTo,
      '/home?tab=chat',
    );

    // Owner 2026-11-26: Welcome's path, for a new account only.
    for (final (location, path) in [
      ('${RouteNames.signUp}?entry=new&path=relationship', AppPath.relationship),
      ('${RouteNames.signUp}?entry=new&path=dating', AppPath.dating),
      ('${RouteNames.signUp}?entry=new&path=justMe', AppPath.justMe),
      ('${RouteNames.signUp}?entry=new&path=nonsense', null),
      ('${RouteNames.signUp}?entry=returning&path=justMe', null),
      ('${RouteNames.signUp}?entry=invite&path=justMe', null),
    ]) {
      router.go(RouteNames.welcome);
      await tester.pumpAndSettle();
      router.go(location);
      await tester.pumpAndSettle();
      expect(
        tester.widget<SignUpFlow>(find.byType(SignUpFlow)).path,
        path,
        reason: location,
      );
    }
  });

  testWidgets('/age-stop?from=server opens X1 refused by the server, at once', (
    tester,
  ) async {
    final notifier = RoutingNotifier(
      isFirstLaunch: true,
      flowV2: true,
      currentUserId: () => null,
    );
    final (router, _) = await _pumpAppRouter(tester, notifier);
    router.go('${RouteNames.ageStop}?from=server');
    // Never animated (§2.2): one frame and the stop is the only screen (an
    // animated page is still offstage on its first frame).
    await tester.pump();
    expect(find.byType(UnderAgeStopScreen), findsOneWidget);
    expect(
      tester.widget<UnderAgeStopScreen>(find.byType(UnderAgeStopScreen)),
      isA<UnderAgeStopScreen>().having(
        (s) => s.serverRefused,
        'serverRefused',
        isTrue,
      ),
    );
    expect(find.textContaining("We couldn't create your account."), findsOne);
    expect(find.text('Love, dating and you, in one calm place.'), findsNothing);
  });

  // Final review M-1 (re-graded Important): the under-18 block closes
  // creating an account, not signing in to one, so on a shared phone an
  // adult isn't locked out of her own account for 30 days.
  group('M-1: a blocked device', () {
    Future<(GoRouter, FakeSignUpAuth)> blockedApp(
      WidgetTester tester, {
      required bool hasAccount,
    }) async {
      final auth = FakeSignUpAuth();
      final notifier = RoutingNotifier(
        flowV2: true,
        underAgeBlocked: true,
        currentUserId: () => auth.userId,
      );
      final (router, prefs) = await _pumpAppRouter(
        tester,
        notifier,
        overrides: [
          codeSenderProvider.overrideWithValue(FakeCodeSender()),
          signUpAuthProvider.overrideWithValue(auth),
          accountServiceProvider.overrideWithValue(
            AccountService(
              FakeAccountGateway(
                homeState: FakeAccountGateway.account(hasAccount: hasAccount),
                name: 'Kofi',
              ),
            ),
          ),
          metricCounterProvider.overrideWithValue(
            MetricCounter((key) async {}),
          ),
          deviceCountryProvider.overrideWith(
            (ref) async => (sim: 'GH', region: null),
          ),
          smsCodeListenerProvider.overrideWithValue(FakeSmsCodeListener()),
        ],
      );
      await AgeGateStore(prefs).block();
      await tester.pumpAndSettle();
      expect(_location(router), RouteNames.ageStop);
      // X1's Close, to the intro (2026-11-26: Welcome's paths all lead
      // back to X1).
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(_location(router), RouteNames.start);
      return (router, auth);
    }

    // Owner 2026-11-26: Welcome's path cards start sign-up.
    testWidgets('a path card then Continue opens X1', (tester) async {
      final (router, _) = await blockedApp(tester, hasAccount: false);
      router.push(RouteNames.welcome);
      await tester.pumpAndSettle();
      // Owner 2026-11-27: a card selects; Continue goes on.
      await tester.tap(find.text('Just for me'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(_location(router), RouteNames.ageStop);
    });

    testWidgets('"I already have an account" reaches A3 and A4, and an '
        'existing account says Welcome back, then home', (tester) async {
      final (router, auth) = await blockedApp(tester, hasAccount: true);
      // Owner 2026-11-26: the way lives on the intro, where X1's Close goes.
      await tester.tap(find.text('I already have an account'));
      await tester.pumpAndSettle();
      // Fix round M-4: its back is the intro.
      expect(
        _location(router),
        '${RouteNames.signUp}?entry=returning&back=%2Fstart',
      );
      expect(find.text("What's your phone number?"), findsOneWidget);

      await tester.enterText(
        phoneField(),
        '244123456',
      );
      await tester.pump();
      await tester.tap(find.text('Text me a code'));
      await tester.pumpAndSettle();
      expect(find.text('Enter the code'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      // The boxes become the check (owner 2026-11-28), then Welcome back.
      await tester.pump(kCodeAcceptedAnimation);
      await tester.pump();
      expect(find.text('Welcome back, Kofi.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(_location(router), RouteNames.home);
      expect(auth.userId, 'u1');
    });
  });
}
