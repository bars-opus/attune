// Journal onboarding Spec 2: the couples journal setup on PlanningHomeScreen.
// With the flag on, get_planning_setup is asked BEFORE the first home read
// (which seeds the starters); needs_setup shows the setup in place of the
// journal: About us's missing core questions, one question by profile, then
// "What's on your minds right now?". Finish -> complete_planning_setup ->
// the journal (now seeded) with a calm line; Skip setup -> skip; the
// partner getting there first -> "<Name> set up your journal", once.
import 'dart:async';

import 'package:attune/core/flags/journal_onboarding_flag.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/petal_bloom.dart';
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/features/couple_profile/data/couple_profile_service.dart';
import 'package:attune/features/onboarding/presentation/providers/flow_flags.dart'
    show coupleProfileEnabledProvider;
import 'package:attune/features/planning/presentation/screens/planning_home_screen.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:attune/home/home_seams.dart';
import 'package:attune/features/planning/presentation/widgets/planning_skeletons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../helpers/fake_couple_profile.dart';
import '../../helpers/home_harness.dart';
import 'support/fake_planning_gateway.dart';
import 'support/planning_test_app.dart';

const _rel = 'r1';

Map<String, dynamic> _status({
  bool needs = false,
  String? state,
  String? byName,
  bool byMe = false,
  bool? already,
}) => {
  'needs_setup': needs,
  'state': state,
  'by_name': byName,
  'by_me': byMe,
  if (already != null) 'already': already,
  if (already != null) 'entry_ids': <String>[],
};

FakePlanningGateway _gateway({
  Map<String, dynamic>? setup,
  Object? setupError,
  Map<String, dynamic> Function()? setupRead,
  Map<String, dynamic> Function(Map<String, dynamic> params)? complete,
  Object? Function(Map<String, dynamic> params)? skip,
}) => FakePlanningGateway({
  'get_planning_setup': (_) {
    if (setupRead != null) return setupRead();
    if (setupError != null) throw setupError;
    return setup ?? _status(needs: true);
  },
  'complete_planning_setup':
      complete ??
      (_) => _status(
        state: 'completed',
        byName: 'Kofi',
        byMe: true,
        already: false,
      ),
  'skip_planning_setup':
      skip ?? (_) => _status(state: 'skipped', byName: 'Kofi', byMe: true),
  'get_planning_home':
      (_) => {
        'categories': [
          fakeCategoryJson(
            id: 'c1',
            seedKey: 'goals',
            name: 'Goals',
            icon: 'flag',
            color: 'rose',
          ),
        ],
      },
  'list_planning_recent': (_) => {'entries': <Object>[], 'next_cursor': null},
  'list_planning_todos':
      (_) => {'members': <Object>[], 'todos': <Object>[], 'truncated': false},
  'set_planning_timezone': (_) => null,
});

late SharedPreferences _prefs;

Future<FakeCoupleProfileServer> _pump(
  WidgetTester tester,
  FakePlanningGateway g, {
  bool flag = true,
  bool aboutUsOn = true,
  Map<String, dynamic>? profile,
  FakeCoupleProfileServer? server,
  bool launched = false,
  Future<bool> Function()? flagReader,
  FakeHaptics? haptics,
  bool? quiet,
}) async {
  server ??= FakeCoupleProfileServer(
    profiles: {if (profile != null) _rel: profile},
  );
  // A phone, so the date wheel's sheet fits as it does in the app.
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  // A fresh journal each time (a new visit), not the last one rebuilt.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    planningTestApp(
      g,
      launched
          ? const _Launcher()
          : const PlanningHomeScreen(relationshipId: _rel),
      // A reader given: the real flag provider reads through it.
      journalOnboarding: flagReader == null ? flag : null,
      overrides: [
        if (flagReader != null)
          journalOnboardingFlagReaderProvider.overrideWithValue(flagReader),
        coupleProfileEnabledProvider.overrideWithValue(aboutUsOn),
        coupleProfileRpcProvider.overrideWithValue(server.rpc),
        homeAuthProvider.overrideWithValue(FakeHomeAuth(testUser('u-a'))),
        sharedPreferencesProvider.overrideWithValue(_prefs),
        if (haptics != null) hapticsProvider.overrideWithValue(haptics),
        if (quiet != null) isQuietProvider.overrideWithValue(quiet),
      ],
    ),
  );
  await tester.pumpAndSettle();
  if (launched) await _tap(tester, 'Open the journal');
  return server;
}

/// Where the person came from: a page that opens the journal, as the
/// app's tabs do.
class _Launcher extends StatelessWidget {
  const _Launcher();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed:
            () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PlanningHomeScreen(relationshipId: _rel),
              ),
            ),
        child: const Text('Open the journal'),
      ),
    ),
  );
}

const _failedLine =
    "Your journal couldn't be set up just now. Check your connection and try again.";

/// The RPC names sent so far, in order.
List<String> _names(FakePlanningGateway g) => [for (final c in g.calls) c.$1];

/// Every core question answered, so screen 1 is skipped.
Map<String, dynamic> _answered(
  String stage,
  String living, {
  String children = 'none',
}) => aboutUsJson(stage: stage, living: living, children: children);

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

List<String> _cardOrder(WidgetTester tester) {
  final cards =
      find
          .byType(AppChoiceCard)
          .evaluate()
          .map((e) => e.widget as AppChoiceCard)
          .toList();
  final tops = {
    for (final c in cards) c.label: tester.getTopLeft(find.byWidget(c)).dy,
  };
  return tops.keys.toList()..sort((a, b) => tops[a]!.compareTo(tops[b]!));
}

Map<String, dynamic> _completed(FakePlanningGateway g) =>
    g.callsTo('complete_planning_setup').single;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  group('routing matrix (before the first home read)', () {
    testWidgets('flag off: today\'s journal; the setup is never asked', (
      tester,
    ) async {
      final g = _gateway();
      await _pump(tester, g, flag: false);
      expect(g.callsTo('get_planning_setup'), isEmpty);
      expect(g.callsTo('get_planning_home'), hasLength(1));
      expect(find.text('Goals'), findsOneWidget);
    });

    testWidgets('needs_setup false: asked first, then the journal opens', (
      tester,
    ) async {
      final g = _gateway(setup: _status());
      await _pump(tester, g);
      final names = [for (final c in g.calls) c.$1];
      expect(
        names.indexOf('get_planning_setup'),
        lessThan(names.indexOf('get_planning_home')),
      );
      expect(find.text('Goals'), findsOneWidget);
      expect(find.text("What's on your minds right now?"), findsNothing);
      expect(find.byKey(const ValueKey('planning-setup-note')), findsNothing);
    });

    testWidgets(
      'needs_setup true: the setup, and the home is never read (nothing seeded)',
      (tester) async {
        final g = _gateway();
        await _pump(tester, g, profile: _answered('other', 'apart_nearby'));
        expect(find.text("What's on your minds right now?"), findsOneWidget);
        expect(g.callsTo('get_planning_home'), isEmpty);
        expect(g.callsTo('list_planning_recent'), isEmpty);
      },
    );

    testWidgets(
      'the setup read fails offline: a calm Retry, never the home (nothing seeded)',
      (tester) async {
        var fail = true;
        final g = _gateway(
          setupRead: () {
            if (fail) throw Exception('SocketException: offline');
            return _status(needs: true);
          },
        );
        await _pump(tester, g, profile: _answered('other', 'apart_nearby'));
        expect(
          find.text(
            'Could not reach Attune. Check your connection and try again.',
          ),
          findsOneWidget,
        );
        expect(find.text('Goals'), findsNothing);
        expect(g.callsTo('get_planning_home'), isEmpty);
        fail = false;
        await _tap(tester, 'Retry');
        // Retry asks the setup again, and only the setup.
        expect(_names(g), ['get_planning_setup', 'get_planning_setup']);
        expect(find.text("What's on your minds right now?"), findsOneWidget);
      },
    );

    testWidgets(
      'Retry after a failed setup read: the setup answers before any home read',
      (tester) async {
        var fail = true;
        final g = _gateway(
          setupRead: () {
            if (fail) throw Exception('SocketException: offline');
            return _status();
          },
        );
        await _pump(tester, g);
        fail = false;
        await _tap(tester, 'Retry');
        final names = _names(g);
        expect(names.take(2), ['get_planning_setup', 'get_planning_setup']);
        expect(names.where((n) => n == 'get_planning_home'), hasLength(1));
        expect(
          names.indexOf('get_planning_home'),
          greaterThan(names.lastIndexOf('get_planning_setup')),
        );
        expect(find.text('Goals'), findsOneWidget);
      },
    );

    testWidgets(
      'the flag\'s first read fails (offline, nothing known): Retry, never the home; online, the setup first',
      (tester) async {
        var online = false;
        final g = _gateway();
        await _pump(
          tester,
          g,
          profile: _answered('other', 'apart_nearby'),
          flagReader: () async {
            if (!online) throw Exception('SocketException: offline');
            return true;
          },
        );
        expect(find.text('Retry'), findsOneWidget);
        expect(find.text('Goals'), findsNothing);
        expect(g.calls, isEmpty, reason: 'neither the setup nor the home');
        online = true;
        await _tap(tester, 'Retry');
        expect(_names(g), ['get_planning_setup']);
        expect(find.text("What's on your minds right now?"), findsOneWidget);
        expect(_prefs.getBool(kJournalOnboardingFlagCacheKey), isTrue);
      },
    );

    testWidgets(
      'the flag\'s first read fails, then answers off: today\'s journal',
      (tester) async {
        var online = false;
        final g = _gateway();
        await _pump(
          tester,
          g,
          flagReader: () async {
            if (!online) throw Exception('SocketException: offline');
            return false;
          },
        );
        expect(g.calls, isEmpty);
        online = true;
        await _tap(tester, 'Retry');
        expect(g.callsTo('get_planning_setup'), isEmpty);
        expect(g.callsTo('get_planning_home'), hasLength(1));
        expect(find.text('Goals'), findsOneWidget);
      },
    );

    testWidgets('a known off (cached) needs no read: today\'s journal', (
      tester,
    ) async {
      await _prefs.setBool(kJournalOnboardingFlagCacheKey, false);
      final g = _gateway();
      await _pump(
        tester,
        g,
        flagReader: () async => throw Exception('SocketException: offline'),
      );
      expect(g.callsTo('get_planning_setup'), isEmpty);
      expect(find.text('Goals'), findsOneWidget);
    });

    testWidgets('an older server without get_planning_setup: today\'s journal', (
      tester,
    ) async {
      final g = _gateway(
        setupError: const PostgrestException(
          message:
              'Could not find the function public.get_planning_setup(p_relationship_id) in the schema cache',
          code: 'PGRST202',
        ),
      );
      await _pump(tester, g);
      expect(g.callsTo('get_planning_home'), hasLength(1));
      expect(find.text('Goals'), findsOneWidget);
    });

    testWidgets(
      'while the setup read is on its way: the journal\'s skeleton, no home read',
      (tester) async {
        final g = FakePlanningGateway({
          'get_planning_setup':
              (_) => Future<Object>.delayed(
                const Duration(seconds: 5),
                () => _status(),
              ),
          'get_planning_home': (_) => {'categories': <Object>[]},
          'list_planning_recent':
              (_) => {'entries': <Object>[], 'next_cursor': null},
          'list_planning_todos':
              (_) => {
                'members': <Object>[],
                'todos': <Object>[],
                'truncated': false,
              },
          'set_planning_timezone': (_) => null,
        });
        await tester.pumpWidget(
          planningTestApp(
            g,
            const PlanningHomeScreen(relationshipId: _rel),
            journalOnboarding: true,
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.bySemanticsLabel('Loading categories'), findsOneWidget);
        expect(g.callsTo('get_planning_home'), isEmpty);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(g.callsTo('get_planning_home'), hasLength(1));
      },
    );
  });

  group('screen 2: one question by profile', () {
    testWidgets(
      'engaged: the wedding date; Not sure yet still makes the plan',
      (tester) async {
        final g = _gateway();
        await _pump(tester, g, profile: _answered('engaged', 'together'));
        expect(find.text("When's the wedding?"), findsOneWidget);
        expect(find.text('Skip setup'), findsOneWidget);
        await _tap(tester, 'Not sure yet');
        expect(find.text("What's on your minds right now?"), findsOneWidget);
        await _tap(tester, 'Finish');
        expect(_completed(g)['p_answer'], {'wedding_date': null});
      },
    );

    testWidgets('engaged: a date chosen on the wheel is sent as a civil date', (
      tester,
    ) async {
      final g = _gateway();
      await _pump(tester, g, profile: _answered('engaged', 'apart_nearby'));
      await tester.tap(find.byKey(const ValueKey('planning-setup-date')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      final now = DateTime.now();
      String two(int n) => n.toString().padLeft(2, '0');
      await _tap(tester, 'Continue');
      await _tap(tester, 'Finish');
      expect(_completed(g)['p_answer'], {
        'wedding_date': '${now.year}-${two(now.month)}-${two(now.day)}',
      });
    });

    testWidgets('long distance (not engaged): the next visit', (tester) async {
      final g = _gateway();
      await _pump(tester, g, profile: _answered('dating', 'long_distance'));
      expect(find.text("When's your next visit?"), findsOneWidget);
      await _tap(tester, 'Not sure yet');
      await _tap(tester, 'Finish');
      expect(_completed(g)['p_answer'], {'next_visit': null});
    });

    testWidgets('living together: the bills, sent in their own order', (
      tester,
    ) async {
      final g = _gateway();
      await _pump(tester, g, profile: _answered('married', 'together'));
      expect(find.text('Which bills do you share?'), findsOneWidget);
      expect(_cardOrder(tester), [
        'Rent',
        'Electricity',
        'Water',
        'Internet',
        'TV',
        'Something else',
      ]);
      await _tap(tester, 'TV');
      await _tap(tester, 'Rent');
      await _tap(tester, 'Continue');
      await _tap(tester, 'Finish');
      expect(_completed(g)['p_answer'], {
        'bills': ['rent', 'tv'],
      });
    });

    testWidgets(
      'married, not living together: About us\'s anniversary question',
      (tester) async {
        final g = _gateway();
        await _pump(tester, g, profile: _answered('married', 'apart_nearby'));
        expect(
          find.text('Should we remind you of your anniversary?'),
          findsOneWidget,
        );
        expect(find.text('Skip setup'), findsOneWidget);
        await _tap(tester, 'Skip');
        expect(find.text("What's on your minds right now?"), findsOneWidget);
        await _tap(tester, 'Finish');
        expect(_completed(g)['p_answer'], isEmpty);
      },
    );

    testWidgets('dating, apart: date ideas; none chosen sends no answer', (
      tester,
    ) async {
      final g = _gateway();
      await _pump(tester, g, profile: _answered('dating', 'apart_nearby'));
      expect(find.text('What do you like doing on a date?'), findsOneWidget);
      expect(_cardOrder(tester), [
        'Dinner out',
        'Movies',
        'Cooking together',
        'Walks',
        'Live music',
        'Games night',
        'Trying new food',
      ]);
      await _tap(tester, 'Continue');
      await _tap(tester, 'Finish');
      expect(_completed(g)['p_answer'], isEmpty);
    });

    testWidgets('dating: chosen ideas go in the list\'s order', (tester) async {
      final g = _gateway();
      await _pump(tester, g, profile: _answered('dating', 'apart_nearby'));
      await _tap(tester, 'Walks');
      await _tap(tester, 'Dinner out');
      await _tap(tester, 'Continue');
      await _tap(tester, 'Finish');
      expect(_completed(g)['p_answer'], {
        'date_ideas': ['dinner_out', 'walks'],
      });
    });

    testWidgets('nothing that fits: straight to screen 3', (tester) async {
      final g = _gateway();
      await _pump(tester, g, profile: _answered('other', 'apart_nearby'));
      expect(find.text("What's on your minds right now?"), findsOneWidget);
    });

    testWidgets('About us off: no screen 1 or 2', (tester) async {
      final g = _gateway();
      final server = await _pump(tester, g, aboutUsOn: false);
      expect(find.text("What's on your minds right now?"), findsOneWidget);
      expect(server.calls, isEmpty, reason: 'About us is not read while off');
    });
  });

  group('screen 1: About us, missing core questions only', () {
    testWidgets(
      'asks only what neither partner answered, then screen 2 follows the answer',
      (tester) async {
        final g = _gateway();
        final server = await _pump(
          tester,
          g,
          profile: aboutUsJson(stage: 'dating', children: 'none'),
        );
        expect(find.text('How do you two live?'), findsOneWidget);
        expect(find.text('1 of 1'), findsNothing);
        expect(find.text('Skip setup'), findsOneWidget);
        await _tap(tester, 'Together');
        await _tap(tester, 'Done');
        expect(
          server.calls.where((c) => c.$1 == 'update_couple_profile'),
          hasLength(1),
        );
        // Living together now: the bills.
        expect(find.text('Which bills do you share?'), findsOneWidget);
        // Back returns to About us.
        await tester.tap(find.byTooltip('Back').last);
        await tester.pumpAndSettle();
        expect(find.text('How do you two live?'), findsOneWidget);
      },
    );

    testWidgets('no "n of n" counter on About us\'s steps inside the setup', (
      tester,
    ) async {
      await _pump(tester, _gateway(), profile: aboutUsJson());
      expect(
        find.text('What best describes you two right now?'),
        findsOneWidget,
      );
      expect(find.textContaining(RegExp(r'^\d+ of \d+$')), findsNothing);
      expect(
        find.bySemanticsLabel(RegExp(r'Question \d+ of \d+')),
        findsNothing,
      );
    });

    testWidgets('Skip setup from About us skips the setup', (tester) async {
      final g = _gateway();
      await _pump(tester, g, profile: aboutUsJson());
      expect(
        find.text('What best describes you two right now?'),
        findsOneWidget,
      );
      await _tap(tester, 'Skip setup');
      expect(g.callsTo('skip_planning_setup'), hasLength(1));
      expect(find.text('Goals'), findsOneWidget);
    });
  });

  group('screen 3: picks', () {
    testWidgets(
      'ordered by fit; the wedding made on screen 2 is left out; picks sent in screen order',
      (tester) async {
        final g = _gateway();
        await _pump(
          tester,
          g,
          profile: _answered('engaged', 'together', children: 'expecting'),
        );
        await _tap(tester, 'Not sure yet');
        expect(_cardOrder(tester), [
          'A baby on the way',
          'A trip',
          'Saving for something',
          'Moving house',
          'Everyday to-dos',
        ]);
        expect(find.text('Our wedding'), findsNothing);
        await _tap(tester, 'Everyday to-dos');
        await _tap(tester, 'A baby on the way');
        await _tap(tester, 'A trip');
        await _tap(tester, 'A trip'); // and changed their mind
        await _tap(tester, 'Finish');
        expect(_completed(g)['p_picks'], ['baby', 'todos']);
        expect(_completed(g)['p_relationship_id'], _rel);
        expect(_completed(g)['p_currency'], matches(RegExp(r'^[A-Z]{3}$')));
      },
    );

    testWidgets(
      'long distance, not engaged: the trip first, the wedding offered',
      (tester) async {
        final g = _gateway();
        await _pump(tester, g, profile: _answered('dating', 'long_distance'));
        await _tap(tester, 'Not sure yet');
        expect(_cardOrder(tester), [
          'A trip',
          'Saving for something',
          'Moving house',
          'Our wedding',
          'A baby on the way',
          'Everyday to-dos',
        ]);
      },
    );
  });

  group('finishing', () {
    // Owner 2026-12-04: finishing it oneself is a moment.
    Future<void> finish(WidgetTester tester) async {
      await tester.ensureVisible(find.text('Finish').last);
      await tester.tap(find.text('Finish').last);
      await tester.pump(); // the complete call answers
      await tester.pump(); // the journal opens
    }

    testWidgets('Finish: a firm tap and the petals', (tester) async {
      final haptics = FakeHaptics();
      await _pump(
        tester,
        _gateway(),
        profile: _answered('other', 'apart_nearby'),
        haptics: haptics,
        quiet: false,
      );
      final before = haptics.mediumCount;
      await finish(tester);
      expect(haptics.mediumCount, before + 1);
      expect(find.byType(PetalBloom), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(PetalBloom), findsNothing, reason: 'gone once faded');
    });

    testWidgets('Finish while Quiet for a while: the tap, no petals', (
      tester,
    ) async {
      final haptics = FakeHaptics();
      await _pump(
        tester,
        _gateway(),
        profile: _answered('other', 'apart_nearby'),
        haptics: haptics,
        quiet: true,
      );
      final before = haptics.mediumCount;
      await finish(tester);
      expect(haptics.mediumCount, before + 1);
      expect(find.byType(PetalBloom), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('Finish with reduce motion: no petals', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _pump(
        tester,
        _gateway(),
        profile: _answered('other', 'apart_nearby'),
        haptics: FakeHaptics(),
        quiet: false,
      );
      await finish(tester);
      expect(find.byType(PetalBloom), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('Skip setup, or the partner first: no tap, no petals', (
      tester,
    ) async {
      final haptics = FakeHaptics();
      await _pump(
        tester,
        _gateway(),
        profile: _answered('other', 'apart_nearby'),
        haptics: haptics,
        quiet: false,
      );
      final before = haptics.mediumCount;
      await tester.tap(find.text('Skip setup').last);
      await tester.pump();
      await tester.pump();
      expect(haptics.mediumCount, before);
      expect(find.byType(PetalBloom), findsNothing);
      await tester.pumpAndSettle();

      final h2 = FakeHaptics();
      await _pump(
        tester,
        _gateway(
          complete:
              (_) => _status(state: 'completed', byName: 'Ama', already: true),
        ),
        profile: _answered('other', 'apart_nearby'),
        haptics: h2,
        quiet: false,
      );
      final before2 = h2.mediumCount;
      await finish(tester);
      expect(h2.mediumCount, before2);
      expect(find.byType(PetalBloom), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets(
      'Finish: complete, then the journal (read now) with a calm line',
      (tester) async {
        final g = _gateway();
        await _pump(tester, g, profile: _answered('other', 'apart_nearby'));
        await _tap(tester, 'A trip');
        await _tap(tester, 'Finish');
        expect(_completed(g)['p_picks'], ['trip']);
        final names = [for (final c in g.calls) c.$1];
        expect(
          names.indexOf('complete_planning_setup'),
          lessThan(names.indexOf('get_planning_home')),
        );
        expect(find.text('Your journal is ready.'), findsOneWidget);
        expect(find.text('Goals'), findsOneWidget);
      },
    );

    testWidgets('Finish with nothing picked is fine', (tester) async {
      final g = _gateway();
      await _pump(tester, g, profile: _answered('other', 'apart_nearby'));
      await _tap(tester, 'Finish');
      expect(_completed(g)['p_picks'], isEmpty);
    });

    testWidgets('Skip setup: skip, then the journal, no line', (tester) async {
      final g = _gateway();
      await _pump(tester, g, profile: _answered('engaged', 'together'));
      await _tap(tester, 'Skip setup');
      expect(g.callsTo('skip_planning_setup').single, {
        'p_relationship_id': _rel,
      });
      expect(g.callsTo('complete_planning_setup'), isEmpty);
      expect(find.text('Goals'), findsOneWidget);
      expect(find.byKey(const ValueKey('planning-setup-note')), findsNothing);
    });

    testWidgets(
      'already: the partner got there first -> "<Name> set up your journal"',
      (tester) async {
        final g = _gateway(
          complete:
              (_) => _status(state: 'completed', byName: 'Ama', already: true),
        );
        await _pump(tester, g, profile: _answered('other', 'apart_nearby'));
        await _tap(tester, 'Finish');
        expect(find.text('Ama set up your journal.'), findsOneWidget);
        expect(find.text('Your journal is ready.'), findsNothing);
        // Counted as told: the next visit says nothing.
        await _pump(
          tester,
          _gateway(setup: _status(state: 'completed', byName: 'Ama')),
        );
        expect(find.text('Ama set up your journal.'), findsNothing);
      },
    );

    testWidgets('already, skipped by the partner: the journal, no line', (
      tester,
    ) async {
      final g = _gateway(
        complete:
            (_) => _status(state: 'skipped', byName: 'Ama', already: true),
      );
      await _pump(tester, g, profile: _answered('other', 'apart_nearby'));
      await _tap(tester, 'Finish');
      expect(find.text('Goals'), findsOneWidget);
      expect(find.byKey(const ValueKey('planning-setup-note')), findsNothing);
    });

    testWidgets(
      'offline: a calm line and Try again; the journal is not read (nothing seeded)',
      (tester) async {
        var fail = true;
        final g = _gateway(
          complete: (_) {
            if (fail) throw Exception('SocketException: offline');
            return _status(
              state: 'completed',
              byName: 'Kofi',
              byMe: true,
              already: false,
            );
          },
        );
        await _pump(tester, g, profile: _answered('other', 'apart_nearby'));
        await _tap(tester, 'Finish');
        expect(
          find.text(
            "Your journal couldn't be set up just now. Check your connection and try again.",
          ),
          findsOneWidget,
        );
        expect(find.text('Try again'), findsOneWidget);
        expect(g.callsTo('get_planning_home'), isEmpty);
        fail = false;
        await _tap(tester, 'Try again');
        expect(g.callsTo('complete_planning_setup'), hasLength(2));
        expect(find.text('Your journal is ready.'), findsOneWidget);
      },
    );
  });

  group('the partner who did not set it up', () {
    testWidgets(
      'sees "<Name> set up your journal" once (per account, this phone)',
      (tester) async {
        final g = _gateway(setup: _status(state: 'completed', byName: 'Ama'));
        await _pump(tester, g);
        expect(find.text('Ama set up your journal.'), findsOneWidget);
        await _pump(
          tester,
          _gateway(setup: _status(state: 'completed', byName: 'Ama')),
        );
        expect(find.text('Ama set up your journal.'), findsNothing);
      },
    );

    testWidgets('no name known: a plain line', (tester) async {
      await _pump(tester, _gateway(setup: _status(state: 'completed')));
      expect(find.text('Your journal is already set up.'), findsOneWidget);
    });

    testWidgets('the one who set it up, or a skip, says nothing', (
      tester,
    ) async {
      await _pump(
        tester,
        _gateway(
          setup: _status(state: 'completed', byName: 'Kofi', byMe: true),
        ),
      );
      expect(find.byKey(const ValueKey('planning-setup-note')), findsNothing);
      await _pump(
        tester,
        _gateway(setup: _status(state: 'skipped', byName: 'Ama')),
      );
      expect(find.byKey(const ValueKey('planning-setup-note')), findsNothing);
    });
  });

  group('leaving without choosing (Not now)', () {
    void expectNothingSent(FakePlanningGateway g) {
      expect(g.callsTo('skip_planning_setup'), isEmpty);
      expect(g.callsTo('complete_planning_setup'), isEmpty);
      expect(g.callsTo('get_planning_home'), isEmpty);
    }

    testWidgets(
      'Not now on the first screen goes back to where they were; the setup shows again next time',
      (tester) async {
        final g = _gateway();
        await _pump(
          tester,
          g,
          profile: _answered('other', 'apart_nearby'),
          launched: true,
        );
        expect(find.text("What's on your minds right now?"), findsOneWidget);
        expect(find.text('Not now'), findsOneWidget);
        await _tap(tester, 'Not now');
        expect(find.text('Open the journal'), findsOneWidget);
        expectNothingSent(g);
        await _tap(tester, 'Open the journal');
        expect(find.text("What's on your minds right now?"), findsOneWidget);
        expect(g.callsTo('get_planning_setup'), hasLength(2));
        expectNothingSent(g);
      },
    );

    testWidgets('the first screen\'s back button does the same as Not now', (
      tester,
    ) async {
      final g = _gateway();
      await _pump(
        tester,
        g,
        profile: _answered('dating', 'apart_nearby'),
        launched: true,
      );
      expect(find.text('What do you like doing on a date?'), findsOneWidget);
      await tester.tap(find.byTooltip('Back').last);
      await tester.pumpAndSettle();
      expect(find.text('Open the journal'), findsOneWidget);
      expectNothingSent(g);
    });

    testWidgets('a later screen: Not now still leaves; its back steps back', (
      tester,
    ) async {
      final g = _gateway();
      await _pump(
        tester,
        g,
        profile: _answered('married', 'together'),
        launched: true,
      );
      await _tap(tester, 'Continue');
      expect(find.text("What's on your minds right now?"), findsOneWidget);
      await tester.tap(find.byTooltip('Back').last);
      await tester.pumpAndSettle();
      expect(find.text('Which bills do you share?'), findsOneWidget);
      await _tap(tester, 'Continue');
      await _tap(tester, 'Not now');
      expect(find.text('Open the journal'), findsOneWidget);
      expectNothingSent(g);
    });

    testWidgets('the system back on a later screen steps back, not out', (
      tester,
    ) async {
      final g = _gateway();
      await _pump(
        tester,
        g,
        profile: _answered('married', 'together'),
        launched: true,
      );
      await _tap(tester, 'Continue');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Which bills do you share?'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Open the journal'), findsOneWidget);
      expectNothingSent(g);
    });

    testWidgets(
      'About us first: back on its first question leaves, never forward',
      (tester) async {
        final g = _gateway();
        await _pump(
          tester,
          g,
          profile: aboutUsJson(stage: 'dating', children: 'none'),
          launched: true,
        );
        expect(find.text('How do you two live?'), findsOneWidget);
        expect(find.text('Not now'), findsOneWidget);
        await tester.tap(find.byTooltip('Back').last);
        await tester.pumpAndSettle();
        expect(find.text('Which bills do you share?'), findsNothing);
        expect(find.text('Open the journal'), findsOneWidget);
        expectNothingSent(g);
      },
    );

    testWidgets(
      'About us: back on a later question goes to the one before; Not now leaves',
      (tester) async {
        final g = _gateway();
        await _pump(tester, g, profile: aboutUsJson(), launched: true);
        expect(
          find.text('What best describes you two right now?'),
          findsOneWidget,
        );
        await _tap(tester, 'Skip');
        expect(
          find.text('What best describes you two right now?'),
          findsNothing,
        );
        await tester.tap(find.byTooltip('Back').last);
        await tester.pumpAndSettle();
        expect(
          find.text('What best describes you two right now?'),
          findsOneWidget,
        );
        await _tap(tester, 'Not now');
        expect(find.text('Open the journal'), findsOneWidget);
        expectNothingSent(g);
      },
    );

    testWidgets(
      'the anniversary question first: back leaves, never forward to the picks',
      (tester) async {
        final g = _gateway();
        await _pump(
          tester,
          g,
          profile: _answered('married', 'apart_nearby'),
          launched: true,
        );
        expect(
          find.text('Should we remind you of your anniversary?'),
          findsOneWidget,
        );
        await tester.tap(find.byTooltip('Back').last);
        await tester.pumpAndSettle();
        expect(find.text("What's on your minds right now?"), findsNothing);
        expect(find.text('Open the journal'), findsOneWidget);
        expectNothingSent(g);
      },
    );
  });

  testWidgets('while setup is being read, the bar and tabs are already '
      'there; only the content waits', (tester) async {
    final hold = Completer<Map<String, dynamic>>();
    final g = FakePlanningGateway({'get_planning_setup': (_) => hold.future});
    await _pump(tester, g);
    // Static from the first frame: the tabs and the search circle.
    expect(find.text('Planning'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.byTooltip('Search plans'), findsOneWidget);
    // Only what's under the tabs is the skeleton.
    expect(find.byType(PlanningEntriesSkeleton), findsWidgets);
    expect(find.text('Goals'), findsNothing);
    hold.complete(_status(state: 'skipped', byName: 'Kofi', byMe: true));
    await tester.pumpAndSettle();
  });

  group('Skip setup that fails is said', () {
    testWidgets('on About us\'s screen: busy, then the calm line', (
      tester,
    ) async {
      final hold = Completer<Object?>();
      final g = _gateway(skip: (_) => hold.future);
      await _pump(tester, g, profile: aboutUsJson());
      await tester.tap(find.text('Skip setup'));
      await tester.pump();
      // The button's ring shows past its 400 ms wait (FlowPrimaryButton).
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // Taken: a second tap sends nothing more.
      await tester.tap(find.text('Skip setup'));
      await tester.pump();
      expect(g.callsTo('skip_planning_setup'), hasLength(1));
      hold.completeError(Exception('SocketException: offline'));
      await tester.pumpAndSettle();
      expect(find.text(_failedLine), findsOneWidget);
      expect(
        find.text('What best describes you two right now?'),
        findsOneWidget,
      );
      expect(find.text('Goals'), findsNothing);
    });

    testWidgets('on the anniversary screen: the calm line', (tester) async {
      final g = _gateway(
        skip: (_) => throw Exception('SocketException: offline'),
      );
      await _pump(tester, g, profile: _answered('married', 'apart_nearby'));
      await _tap(tester, 'Skip setup');
      expect(find.text(_failedLine), findsOneWidget);
      expect(
        find.text('Should we remind you of your anniversary?'),
        findsOneWidget,
      );
    });
  });

  group('About us answers still on this phone', () {
    testWidgets('are sent before Finish; while still owed, nothing is set up', (
      tester,
    ) async {
      final server = FakeCoupleProfileServer(
        profiles: {_rel: aboutUsJson(stage: 'dating', children: 'none')},
      );
      var updatesWhenCompleted = -1;
      final g = _gateway(
        complete: (_) {
          updatesWhenCompleted = server.count('update_couple_profile');
          return _status(
            state: 'completed',
            byName: 'Kofi',
            byMe: true,
            already: false,
          );
        },
      );
      // Offline: the answer is kept on this phone and the setup goes on
      // from it (living together: the bills).
      server.failUpdates = TimeoutException('offline');
      await _pump(tester, g, server: server);
      await _tap(tester, 'Together');
      await _tap(tester, 'Done');
      expect(find.text('Which bills do you share?'), findsOneWidget);
      await _tap(tester, 'Continue');
      await _tap(tester, 'Finish');
      expect(find.text(_failedLine), findsOneWidget);
      expect(g.callsTo('complete_planning_setup'), isEmpty);
      expect(g.callsTo('get_planning_home'), isEmpty);
      // Back online: the answer goes first, then the setup.
      server.failUpdates = null;
      await _tap(tester, 'Try again');
      expect(g.callsTo('complete_planning_setup'), hasLength(1));
      expect(updatesWhenCompleted, server.count('update_couple_profile'));
      expect(
        server.calls.lastWhere((c) => c.$1 == 'update_couple_profile').$2,
        containsPair('p_patch', containsPair('living', 'together')),
      );
      expect(find.text('Your journal is ready.'), findsOneWidget);
    });
  });

  group('access', () {
    testWidgets('200% text: every setup screen fits', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final g = _gateway();
      await _pump(tester, g, profile: _answered('married', 'together'));
      expect(find.text('Which bills do you share?'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _tap(tester, 'Continue');
      expect(find.text("What's on your minds right now?"), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _pump(
        tester,
        _gateway(),
        profile: _answered('engaged', 'together'),
      );
      expect(find.text("When's the wedding?"), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'screen reader: labelled tap targets, the question is a heading',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await _pump(
          tester,
          _gateway(),
          profile: _answered('other', 'apart_nearby'),
        );
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        expect(
          tester.getSemantics(find.text("What's on your minds right now?")),
          matchesSemantics(
            isHeader: true,
            label: "What's on your minds right now?",
          ),
        );
        semantics.dispose();
      },
    );

    testWidgets(
      'reduce motion: a step changes with a short fade, nothing slides',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await _pump(
          tester,
          _gateway(),
          profile: _answered('married', 'together'),
        );
        await tester.tap(find.text('Continue'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Which bills do you share?'), findsNothing);
        expect(find.text("What's on your minds right now?"), findsOneWidget);
      },
    );
  });
}
