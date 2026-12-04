// Journal onboarding Spec 1: the empty couple chat's gentle "About us"
// card. Shown while the flag and About us are on and a core question
// (stage, living, children) is still unanswered by either partner; opens
// the flow with only those; "Not now" hides it for this account on this
// phone; answering them all hides it everywhere. Never a gate.
import 'package:attune/core/ui/motion/settle_in.dart';
import 'package:attune/core/flags/journal_onboarding_flag.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/couple_profile/data/about_us_chat_card_store.dart';
import 'package:attune/features/couple_profile/data/couple_profile_service.dart';
import 'package:attune/features/couple_profile/presentation/screens/about_us_question_flow.dart';
import 'package:attune/features/couple_profile/presentation/widgets/about_us_chat_card.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart'
    show coupleProfileEnabledProvider;
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart'
    show togetherChangeSignalProvider;
import 'package:attune/home/home_seams.dart';
import 'package:attune/features/auth/intro/widgets/intro_guide_widget.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_couple_profile.dart';
import '../../../helpers/flow_harness.dart';
import '../../../helpers/home_harness.dart';
import '../../../helpers/tap_in_reach.dart';

const _uid = 'u-card';
const _rel = 'rel-card';

List<Override> _overrides(
  FakeCoupleProfileServer server, {
  bool flag = true,
  bool aboutUs = true,
  String? coupleName = 'The Harolds',
  Future<String?> Function()? readName,
  FakeHomeAuth? auth,
  Stream<void>? signal,
}) => [
  journalOnboardingEnabledProvider.overrideWith((ref) => flag),
  coupleProfileEnabledProvider.overrideWithValue(aboutUs),
  coupleProfileRpcProvider.overrideWithValue(server.rpc),
  homeAuthProvider.overrideWithValue(auth ?? FakeHomeAuth(testUser(_uid))),
  togetherChangeSignalProvider.overrideWith(
    (ref, id) => signal ?? const Stream.empty(),
  ),
  coupleNameProvider.overrideWith(
    (ref, id) => readName != null ? readName() : Future.value(coupleName),
  ),
];

Future<(ProviderContainer, SharedPreferences)> _container(
  FakeCoupleProfileServer server, {
  bool flag = true,
  bool aboutUs = true,
  Map<String, Object> stored = const {},
  FakeHomeAuth? auth,
  Future<String?> Function()? readName,
  List<Override> extra = const [],
}) async {
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      ..._overrides(
        server,
        flag: flag,
        aboutUs: aboutUs,
        auth: auth,
        readName: readName,
      ),
      ...extra,
    ],
  );
  addTearDown(container.dispose);
  return (container, prefs);
}

/// The card's questions once About us has answered (null: not known yet).
Future<List<AboutUsQuestion>?> _questions(ProviderContainer c) async {
  final sub = c.listen(aboutUsChatCardQuestionsProvider(_rel), (_, __) {});
  addTearDown(sub.close);
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
  return c.read(aboutUsChatCardQuestionsProvider(_rel));
}

Widget _host() => Scaffold(
  body: Center(
    child: SizedBox(
      height: 190,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: const [AboutUsChatCard(relationshipId: _rel, size: 190)],
      ),
    ),
  ),
);

void main() {
  setUp(AboutUsChatCardMemory.clear);

  group('when the card shows', () {
    test(
      'flag on, About us on, nothing answered: the three core questions',
      () async {
        final (c, _) = await _container(FakeCoupleProfileServer());
        expect(await _questions(c), [
          AboutUsQuestion.stage,
          AboutUsQuestion.living,
          AboutUsQuestion.children,
        ]);
      },
    );

    test('flag off: never, and About us is not even read', () async {
      final server = FakeCoupleProfileServer();
      final (c, _) = await _container(server, flag: false);
      expect(await _questions(c), isEmpty);
      expect(server.calls, isEmpty);
    });

    test('About us off: never, nothing read', () async {
      final server = FakeCoupleProfileServer();
      final (c, _) = await _container(server, aboutUs: false);
      expect(await _questions(c), isEmpty);
      expect(server.calls, isEmpty);
    });

    test('signed out: never', () async {
      final server = FakeCoupleProfileServer();
      final (c, _) = await _container(server, auth: FakeHomeAuth(null));
      expect(await _questions(c), isEmpty);
    });

    test('the partner answered some: only the rest', () async {
      final server = FakeCoupleProfileServer(
        profiles: {
          _rel: aboutUsJson(
            stage: 'dating',
            changes: {
              'stage': {
                'changed_by_me': false,
                'changed_by_first_name': 'Yaw',
                'changed_at': '2026-12-01T10:00:00Z',
              },
            },
          ),
        },
      );
      final (c, _) = await _container(server);
      expect(await _questions(c), [
        AboutUsQuestion.living,
        AboutUsQuestion.children,
      ]);
    });

    test('all core answered (by either partner): never', () async {
      final server = FakeCoupleProfileServer(
        profiles: {
          _rel: aboutUsJson(
            stage: 'engaged',
            living: 'long_distance',
            children: 'prefer_not_to_say',
          ),
        },
      );
      final (c, _) = await _container(server);
      expect(await _questions(c), isEmpty);
    });

    test('a read-only About us (paused, ending): never', () async {
      final server = FakeCoupleProfileServer(
        profiles: {_rel: aboutUsJson(readOnly: true)},
      );
      final (c, _) = await _container(server);
      expect(await _questions(c), isEmpty);
    });

    test('About us can\'t be read: not shown (no guess)', () async {
      final server = FakeCoupleProfileServer()..failAlways = Exception('x');
      final (c, _) = await _container(server);
      expect(await _questions(c), isEmpty);
    });

    test('"Not now" on this phone for this account: hidden; another account '
        'or another relationship still sees it', () async {
      final (c, _) = await _container(
        FakeCoupleProfileServer(),
        stored: {AboutUsChatCardStore.keyFor(_uid): _rel},
      );
      expect(await _questions(c), isEmpty);

      final (c2, _) = await _container(
        FakeCoupleProfileServer(),
        stored: {AboutUsChatCardStore.keyFor('someone-else'): _rel},
      );
      expect(await _questions(c2), hasLength(3));

      final (c3, _) = await _container(
        FakeCoupleProfileServer(),
        stored: {AboutUsChatCardStore.keyFor(_uid): 'an-earlier-couple'},
      );
      expect(await _questions(c3), hasLength(3));
    });
  });

  group('not known yet (the chat holds its cards meanwhile)', () {
    test('About us still loading: null, then the answer', () async {
      final server = FakeCoupleProfileServer()..hold = Completer<void>();
      final (c, _) = await _container(server);
      expect(await _questions(c), isNull);
      server.hold!.complete();
      expect(await _questions(c), hasLength(3));
    });

    test('the couple name still loading: null (no subtitle swap)', () async {
      final name = Completer<String?>();
      final (c, _) = await _container(
        FakeCoupleProfileServer(),
        readName: () => name.future,
      );
      expect(await _questions(c), isNull);
      name.complete('The Harolds');
      expect(await _questions(c), hasLength(3));
    });

    test('the couple name can\'t be read: known, unnamed', () async {
      final (c, _) = await _container(
        FakeCoupleProfileServer(),
        readName: () async => throw Exception('offline'),
      );
      expect(await _questions(c), hasLength(3));
    });

    test('the flag read for the first time: null; read off: empty', () async {
      final never = Completer<bool>();
      final (c, _) = await _container(
        FakeCoupleProfileServer(),
        extra: [
          journalOnboardingEnabledProvider.overrideWith((ref) => never.future),
        ],
      );
      expect(await _questions(c), isNull);
      never.complete(false);
      expect(await _questions(c), isEmpty);
    });

    test(
      'nothing to ask: known at once, without waiting for the name',
      () async {
        final server = FakeCoupleProfileServer(
          profiles: {
            _rel: aboutUsJson(
              stage: 'dating',
              living: 'together',
              children: 'none',
            ),
          },
        );
        final (c, _) = await _container(
          server,
          readName: () => Completer<String?>().future,
        );
        expect(await _questions(c), isEmpty);
      },
    );

    test('"Not now" is known at once, without reading About us', () async {
      final server = FakeCoupleProfileServer();
      final (c, _) = await _container(
        server,
        stored: {AboutUsChatCardStore.keyFor(_uid): _rel},
      );
      expect(await _questions(c), isEmpty);
      expect(server.calls, isEmpty);
    });

    test('a later open answers at once from the last answer (this run), '
        'then follows the fresh read', () async {
      final (c, _) = await _container(FakeCoupleProfileServer());
      expect(await _questions(c), hasLength(3));
      final server = FakeCoupleProfileServer(
        profiles: {_rel: aboutUsJson(stage: 'dating')},
      )..hold = Completer<void>();
      final (c2, _) = await _container(server);
      expect(await _questions(c2), hasLength(3), reason: 'remembered');
      server.hold!.complete();
      expect(await _questions(c2), [
        AboutUsQuestion.living,
        AboutUsQuestion.children,
      ]);
    });
  });

  group('the card', () {
    testWidgets('says About us and why, with the couple\'s chosen name', (
      tester,
    ) async {
      await pumpFlowScreen(
        tester,
        _host,
        overrides: _overrides(FakeCoupleProfileServer()),
      );
      expect(find.text('About us'), findsOneWidget);
      expect(
        find.text(
          'A few quick answers so plans, reminders and ideas fit The Harolds.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('you both'), findsNothing);
      expect(find.textContaining('both of you'), findsNothing);
      expect(find.textContaining('AI'), findsNothing);
    });

    testWidgets('no chosen name yet: "your relationship", never "Couples"', (
      tester,
    ) async {
      await pumpFlowScreen(
        tester,
        _host,
        overrides: _overrides(FakeCoupleProfileServer(), coupleName: null),
      );
      expect(
        find.text(
          'A few quick answers so plans, reminders and ideas fit your '
          'relationship.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Couples'), findsNothing);
    });

    testWidgets('hidden while flag is off (nothing drawn)', (tester) async {
      await pumpFlowScreen(
        tester,
        _host,
        overrides: _overrides(FakeCoupleProfileServer(), flag: false),
      );
      expect(find.text('About us'), findsNothing);
    });

    testWidgets('opens the flow with only the missing questions; answering '
        'them all hides the card', (tester) async {
      final server = FakeCoupleProfileServer(
        profiles: {_rel: aboutUsJson(stage: 'dating')},
      );
      await pumpFlowScreen(tester, _host, overrides: _overrides(server));
      await tester.tap(find.text('About us'));
      await tester.pumpAndSettle();
      expect(find.byType(AboutUsQuestionFlow), findsOneWidget);
      expect(find.text('How do you two live?'), findsOneWidget);
      expect(find.text('1 of 2'), findsOneWidget);
      await tapInReach(tester, find.text('Together'));
      await tester.pumpAndSettle();
      await tapInReach(tester, find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('2 of 2'), findsOneWidget);
      await tapInReach(tester, find.text('No'));
      await tester.pumpAndSettle();
      await tapInReach(tester, find.text('Done'));
      await tester.pumpAndSettle();
      // Back where it was opened; nothing left to ask, so no card.
      expect(find.byType(AboutUsQuestionFlow), findsNothing);
      expect(find.text('About us'), findsNothing);
    });

    testWidgets('a question skipped keeps the card, asking only that one '
        'next time', (tester) async {
      final server = FakeCoupleProfileServer(
        profiles: {_rel: aboutUsJson(stage: 'dating', living: 'together')},
      );
      await pumpFlowScreen(tester, _host, overrides: _overrides(server));
      await tester.tap(find.text('About us'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 1'), findsOneWidget);
      await tapInReach(tester, find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.byType(AboutUsQuestionFlow), findsNothing);
      expect(find.text('About us'), findsOneWidget);
    });

    testWidgets('"Not now" hides it for this account on this phone', (
      tester,
    ) async {
      final harness = await pumpFlowScreen(
        tester,
        _host,
        overrides: _overrides(FakeCoupleProfileServer()),
      );
      await tester.tap(find.byTooltip('Not now'));
      await tester.pumpAndSettle();
      expect(find.text('About us'), findsNothing);
      expect(harness.prefs.getString(AboutUsChatCardStore.keyFor(_uid)), _rel);
    });

    // Owner 2026-12-04: it settles in, and "Not now" eases it shut.
    testWidgets('arrives with a settle', (tester) async {
      await pumpFlowScreen(
        tester,
        _host,
        overrides: _overrides(FakeCoupleProfileServer()),
      );
      expect(
        find.ancestor(
          of: find.text('About us'),
          matching: find.byType(SettleIn),
        ),
        findsOneWidget,
      );
    });

    testWidgets('"Not now" eases the card shut, then hides it', (tester) async {
      final harness = await pumpFlowScreen(
        tester,
        _host,
        overrides: _overrides(FakeCoupleProfileServer()),
      );
      final full = tester.getSize(find.byType(GuideCard)).width;
      await tester.tap(find.byTooltip('Not now'));
      await tester.pump(); // the closing starts
      await tester.pump(aboutUsChatCardLeaveDuration ~/ 2);
      // Still there, and narrower: closing, not gone at a stroke.
      expect(find.text('About us'), findsOneWidget);
      final clip = tester.getSize(
        find.ancestor(
          of: find.byType(GuideCard),
          matching: find.byType(SizeTransition),
        ),
      );
      expect(clip.width, lessThan(full));
      expect(clip.width, greaterThan(0));
      await tester.pumpAndSettle();
      expect(find.text('About us'), findsNothing);
      expect(harness.prefs.getString(AboutUsChatCardStore.keyFor(_uid)), _rel);
    });

    testWidgets('"Not now" with reduce motion: it simply goes', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpFlowScreen(
        tester,
        _host,
        overrides: _overrides(FakeCoupleProfileServer()),
      );
      await tester.tap(find.byTooltip('Not now'));
      await tester.pump();
      await tester.pump();
      expect(find.text('About us'), findsNothing);
    });

    testWidgets('fits 200% text with no overflow, and meets the guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpFlowScreen(
        tester,
        _host,
        overrides: _overrides(FakeCoupleProfileServer()),
        textScale: 2.0,
        rootTextScaleCap: 2.0,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('About us'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('About us')), findsWidgets);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });

  group('M-6', () {
    testWidgets(
      'answered offline (kept on this phone): the card goes at once',
      (tester) async {
        final server =
            FakeCoupleProfileServer()
              ..failUpdates = TimeoutException('offline');
        await pumpFlowScreen(tester, _host, overrides: _overrides(server));
        await tester.tap(find.text('About us'));
        await tester.pumpAndSettle();
        await tapInReach(tester, find.text('Dating'));
        await tester.pumpAndSettle();
        await tapInReach(tester, find.text('Continue'));
        await tester.pumpAndSettle();
        await tapInReach(tester, find.text('Together'));
        await tester.pumpAndSettle();
        await tapInReach(tester, find.text('Continue'));
        await tester.pumpAndSettle();
        await tapInReach(tester, find.text('No'));
        await tester.pumpAndSettle();
        await tapInReach(tester, find.text('Done'));
        await tester.pumpAndSettle();
        expect(find.byType(AboutUsQuestionFlow), findsNothing);
        expect(find.text('About us'), findsNothing);
      },
    );

    testWidgets('the partner answers while the card shows: it shortens, '
        'then goes', (tester) async {
      final signal = StreamController<void>.broadcast();
      addTearDown(signal.close);
      final server = FakeCoupleProfileServer();
      await pumpFlowScreen(
        tester,
        _host,
        overrides: _overrides(server, signal: signal.stream),
      );
      signal.add(null); // the subscription itself
      await tester.pumpAndSettle();
      expect(find.text('About us'), findsOneWidget);

      server.profiles[_rel] = aboutUsJson(stage: 'engaged');
      signal.add(null);
      await tester.pumpAndSettle();
      await tester.tap(find.text('About us'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 2'), findsOneWidget);
      expect(find.text('How do you two live?'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      server.profiles[_rel] = aboutUsJson(
        stage: 'engaged',
        living: 'together',
        children: 'none',
      );
      signal.add(null);
      await tester.pumpAndSettle();
      expect(find.text('About us'), findsNothing);
    });
  });

  group('GuideCard', () {
    Widget column() => Scaffold(
      body: Semantics(
        container: true,
        child: Column(
          children: [
            const Text('Something else on the page'),
            GuideCard(
              icon: Icons.favorite_border_rounded,
              title: 'Title',
              subtitle: 'Subtitle',
              size: 190,
              onTap: () {},
              onDismiss: () {},
              dismissLabel: 'Not now',
            ),
          ],
        ),
      ),
    );

    testWidgets('its own node, even outside a list (M-2)', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpFlowScreen(tester, column);
      final node = tester.getSemantics(
        find
            .descendant(
              of: find.byType(GuideCard),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(node.label, 'Title\nSubtitle');
      handle.dispose();
    });

    testWidgets('the close button sits on its own surface (M-3)', (
      tester,
    ) async {
      await pumpFlowScreen(tester, column);
      final button = tester.widget<IconButton>(
        find.descendant(
          of: find.byType(GuideCard),
          matching: find.byType(IconButton),
        ),
      );
      expect(button.style?.backgroundColor?.resolve(const {}), isNotNull);
    });
  });
}
