// Subscriptions phase 3, Task 4: Together's AI help (ideas for a free
// window, Fill in on an event) asks for Couples; a server refusal opens the
// paywall, never the error snackbar.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/features/planning/presentation/planning_providers.dart'
    show planningChangeSignalProvider;
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart'
    as quiz;
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart'
    as timeline;
import 'package:attune/features/together/data/together_ai_repository.dart';
import 'package:attune/features/together/data/together_repository.dart';
import 'package:attune/features/together/domain/together_ai.dart';
import 'package:attune/features/together/domain/together_overlay.dart';
import 'package:attune/features/together/presentation/together_providers.dart';
import 'package:attune/features/together/presentation/widgets/couple_event_sheet.dart';
import 'package:attune/features/together/presentation/widgets/free_window_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import '../together/together_ai_test.dart' show FakeAiGateway;
import '../together/together_repository_test.dart' show FakeTogetherGateway;
import 'support/subscription_harness.dart';

const _paywallTitle = 'Go deeper together';

final _w = FreeWindow(
  start: DateTime(2026, 11, 5, 19),
  end: DateTime(2026, 11, 5, 22),
  partnerFrom: '19:00',
  partnerTo: '22:00',
  partnerDiffers: false,
);

const _ideas = {
  'ideas': [
    {'title': 'Cook a new recipe', 'blurb': 'Pick one.'},
    {'title': 'Night walk', 'blurb': 'Phones away.'},
    {'title': 'Board games', 'blurb': 'Best of three.'},
  ],
};

Future<void> _pump(
  WidgetTester t,
  SubsHarness h,
  FakeAiGateway ai,
  void Function(BuildContext) open,
) async {
  t.view.physicalSize = const Size(1170, 4200);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  final g = FakeTogetherGateway({
    'propose_couple_event': (_) => 'p1',
    'list_together_items': (_) => const [],
  });
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        ...h.overrides(),
        togetherRepositoryProvider.overrideWithValue(TogetherRepository(g)),
        togetherAiRepositoryProvider.overrideWithValue(
          TogetherAiRepository(ai),
        ),
        togetherAiAvailableProvider.overrideWith((ref, id) async => true),
        togetherMeProvider.overrideWithValue('ama'),
        togetherPartnerIdProvider.overrideWith((ref) async => 'kofi'),
        togetherDeviceTimezoneProvider.overrideWith((ref) async => 'UTC'),
        quiz.partnerNameProvider.overrideWith((ref) async => 'Kofi'),
        coupleNameProvider.overrideWith((ref, id) async => 'The Harolds'),
        timeline.togetherChangeSignalProvider.overrideWith(
          (ref, id) => const Stream.empty(),
        ),
        planningChangeSignalProvider.overrideWith(
          (ref, id) => const Stream.empty(),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder:
            (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
              home: Scaffold(
                body: Builder(
                  builder:
                      (c) => TextButton(
                        onPressed: () => open(c),
                        child: const Text('open'),
                      ),
                ),
              ),
            ),
      ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

void _openWindow(BuildContext c) => showFreeWindowSheet(
  c,
  relationshipId: 'r1',
  window: _w,
  partnerName: 'Kofi',
);

void _openEvent(BuildContext c) =>
    showCoupleEventSheet(c, relationshipId: 'r1');

Future<void> _fillIn(WidgetTester t) async {
  await t.enterText(
    find.widgetWithText(TextField, 'e.g. dinner with Kofi Sat 7pm'),
    'dinner Sat 7pm',
  );
  await t.tap(find.text('Fill in'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('together_ideas_locked: marked; the paywall, no AI call', (
    t,
  ) async {
    final ai = FakeAiGateway(response: _ideas);
    await _pump(t, SubsHarness(), ai, _openWindow);
    expect(find.text('Plus'), findsOneWidget);
    await t.tap(find.text('Get 3 ideas'));
    await t.pumpAndSettle();
    expect(find.text(_paywallTitle), findsOneWidget);
    expect(ai.bodies, isEmpty);
  });

  testWidgets('together ideas with Couples: no mark, the ideas', (t) async {
    final ai = FakeAiGateway(response: _ideas);
    await _pump(
      t,
      SubsHarness(state: stateJson(tier: 'couples')),
      ai,
      _openWindow,
    );
    expect(find.text('Plus'), findsNothing);
    await t.tap(find.text('Get 3 ideas'));
    await t.pumpAndSettle();
    expect(find.text('Night walk'), findsOneWidget);
  });

  testWidgets('together ideas refused by the server: the paywall, no error', (
    t,
  ) async {
    final ai = FakeAiGateway(
      error: const TogetherAiException('PREMIUM_REQUIRED'),
    );
    // The app thinks the plan allows it (stale); the server says no.
    await _pump(
      t,
      SubsHarness(state: stateJson(tier: 'couples')),
      ai,
      _openWindow,
    );
    await t.tap(find.text('Get 3 ideas'));
    await t.pumpAndSettle();
    expect(find.text(_paywallTitle), findsOneWidget);
    expect(find.text("Couldn't get ideas just now. Try again."), findsNothing);
  });

  testWidgets('fill in locked: the paywall, no AI call', (t) async {
    final ai = FakeAiGateway(response: const {});
    await _pump(t, SubsHarness(), ai, _openEvent);
    expect(find.text('Plus'), findsOneWidget);
    await _fillIn(t);
    expect(find.text(_paywallTitle), findsOneWidget);
    expect(ai.bodies, isEmpty);
  });

  testWidgets('fill in refused by the server: the paywall, no error', (
    t,
  ) async {
    final ai = FakeAiGateway(
      error: const TogetherAiException('PREMIUM_REQUIRED'),
    );
    await _pump(
      t,
      SubsHarness(state: stateJson(tier: 'couples')),
      ai,
      _openEvent,
    );
    await _fillIn(t);
    expect(find.text(_paywallTitle), findsOneWidget);
    expect(find.textContaining("Couldn't read that"), findsNothing);
  });

  testWidgets('flag off: no marks', (t) async {
    final ai = FakeAiGateway(response: _ideas);
    await _pump(
      t,
      SubsHarness(state: stateJson(enabled: false)),
      ai,
      _openWindow,
    );
    expect(find.text('Plus'), findsNothing);
  });
}
