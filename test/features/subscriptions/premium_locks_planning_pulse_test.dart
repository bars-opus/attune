// Subscriptions phase 3, Task 5: Pulse history, Planning templates and
// Bills v2 need Couples. This week's score, the check-in, a blank plan and
// the bills already made stay open.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/providers/couple_name_provider.dart';
import 'package:attune/features/planning/data/planning_error.dart';
import 'package:attune/features/planning/data/planning_models.dart';
import 'package:attune/features/subscriptions/data/premium_errors.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'package:attune/features/planning/presentation/planning_workspace_flag.dart';
import 'package:attune/features/planning/presentation/screens/planning_category_screen.dart';
import 'package:attune/features/pulse/data/models/pulse_score.dart';
import 'package:attune/features/pulse/data/models/your_week.dart';
import 'package:attune/features/pulse/presentation/screens/pulse_screen.dart';
import 'package:attune/features/pulse/presentation/widgets/checkin_banner.dart';
import 'package:attune/features/pulse/presentation/widgets/trend_chart.dart';
import 'package:attune/features/pulse/providers/pulse_providers.dart'
    show
        currentPulseScoreProvider,
        currentRelationshipIdProvider,
        currentRelationshipStatusProvider,
        pulseHistoryProvider,
        yourWeekProvider;
import 'package:attune/features/subscriptions/presentation/subscription_providers.dart';
import 'package:attune/features/subscriptions/presentation/widgets/plus_mark.dart';
import 'package:attune/features/subscriptions/presentation/widgets/premium_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../chat/support/chat_test_harness.dart' show withScreenUtil;
import '../planning/support/fake_planning_gateway.dart';
import '../planning/support/planning_test_app.dart';
import 'support/subscription_harness.dart';

const _paywallTitle = 'Go deeper together';

PulseScore _score() => PulseScore(
  id: 'pulse-1',
  relationshipId: 'r1',
  weekEnding: DateTime(2026, 1, 4),
  computedAt: DateTime(2026, 1, 4),
  overallScore: 72,
  communication: 70,
  connection: 70,
  conflictHealth: 70,
  alignment: 70,
  emotionalSafety: 70,
  dataConfidence: 'medium',
);

SubsHarness _locked() => SubsHarness();
SubsHarness _couples() => SubsHarness(state: stateJson(tier: 'couples'));
SubsHarness _off() => SubsHarness(state: stateJson(enabled: false));

void main() {
  group('Pulse', () {
    Future<void> pump(WidgetTester t, SubsHarness h) async {
      t.view.physicalSize = const Size(1600, 7500);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            ...h.overrides(),
            currentPulseScoreProvider.overrideWith((ref) async => _score()),
            pulseHistoryProvider.overrideWith((ref) async => [_score()]),
            currentRelationshipIdProvider.overrideWith((ref) async => 'r1'),
            coupleNameProvider.overrideWith((ref, id) async => null),
            currentRelationshipStatusProvider.overrideWith(
              (ref) async => (id: 'r1', status: 'active'),
            ),
            yourWeekProvider.overrideWith((ref) async => const YourWeek()),
          ],
          child: withScreenUtil(
            MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
              home: Scaffold(
                body: NestedScrollView(
                  headerSliverBuilder:
                      (context, _) => [
                        SliverOverlapAbsorber(
                          handle:
                              NestedScrollView.sliverOverlapAbsorberHandleFor(
                                context,
                              ),
                          sliver: const SliverToBoxAdapter(
                            child: SizedBox.shrink(),
                          ),
                        ),
                      ],
                  body: const PulseScreen(),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('pulse_history_locked_card: the history is the Plus card; '
        'See plans opens the paywall', (t) async {
      await pump(t, _locked());
      expect(find.byType(TrendChart, skipOffstage: false), findsNothing);
      expect(
        find.text('Pulse history is part of Plus.', skipOffstage: false),
        findsOneWidget,
      );
      await t.dragUntilVisible(
        find.text('See plans'),
        find.byType(NestedScrollView),
        const Offset(0, -300),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('See plans'));
      await t.pumpAndSettle();
      expect(find.text(_paywallTitle), findsOneWidget);
    });

    testWidgets('pulse_checkin_open: this week and the check-in stay', (
      t,
    ) async {
      await pump(t, _locked());
      expect(find.text('72'), findsWidgets);
      expect(find.byType(CheckinBanner, skipOffstage: false), findsOneWidget);
    });

    testWidgets('pulse_history_trial_noted: the free month notes Pulse history once', (
      t,
    ) async {
      final h = SubsHarness(state: stateJson(tier: 'couples', source: 'trial'));
      await pump(t, h);
      await t.pump();
      expect(find.byType(TrendChart, skipOffstage: false), findsOneWidget);
      expect(h.trialUses, ['pulse_history']);
    });

    testWidgets('pulse_history_paid_not_noted', (t) async {
      final h = _couples();
      await pump(t, h);
      await t.pump();
      expect(h.trialUses, isEmpty);
    });

    testWidgets('with Couples the history shows', (t) async {
      await pump(t, _couples());
      expect(find.byType(TrendChart, skipOffstage: false), findsOneWidget);
      expect(find.byType(PremiumNotice, skipOffstage: false), findsNothing);
    });

    testWidgets('flag_off_no_marks: the history shows, no Plus card', (
      t,
    ) async {
      await pump(t, _off());
      expect(find.byType(TrendChart, skipOffstage: false), findsOneWidget);
      expect(find.byType(PremiumNotice, skipOffstage: false), findsNothing);
    });
  });

  group('Planning new plan', () {
    FakePlanningGateway gateway() => FakePlanningGateway({
      'mark_planning_category_seen': (_) => {'seen_at': '2026-10-12T09:00:00Z'},
      'list_planning_entries': (_) => {'entries': [], 'next_cursor': null},
      'get_planning_entry': (p) => fakeEntryDetailJson(id: p['p_id'] as String),
      'create_planning_entry':
          (p) => fakeEntryDetailJson(id: p['p_id'] as String),
    });

    final trips = PlanningCategory.fromJson(
      fakeCategoryJson(id: 'c1', seedKey: 'trips', name: 'Trips'),
    );

    Future<void> openSheet(
      WidgetTester t,
      FakePlanningGateway g,
      SubsHarness h,
    ) async {
      await t.pumpWidget(
        planningTestApp(
          g,
          PlanningCategoryScreen(relationshipId: 'r1', category: trips),
          overrides: h.overrides(),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('New plan'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Weekend');
      await t.pump();
    }

    testWidgets('template_locked: starts on blank, Use template is marked '
        'and opens the paywall; closed, it stays blank', (t) async {
      final g = gateway();
      await openSheet(t, g, _locked());
      expect(find.byType(PlusChip), findsOneWidget);
      // On blank already: one page, Create.
      expect(find.text('Create'), findsOneWidget);

      await t.tap(find.text('Use template'));
      await t.pumpAndSettle();
      expect(find.text(_paywallTitle), findsOneWidget);
      Navigator.of(t.element(find.text(_paywallTitle))).pop();
      await t.pumpAndSettle();

      await t.tap(find.text('Create'));
      await t.pumpAndSettle();
      expect(
        g.callsTo('create_planning_entry').single['p_use_template'],
        isFalse,
      );
    });

    testWidgets('blank_plan_open: a blank plan is made without the paywall', (
      t,
    ) async {
      final g = gateway();
      await openSheet(t, g, _locked());
      await t.tap(find.text('Start blank'));
      await t.pump();
      await t.tap(find.text('Create'));
      await t.pumpAndSettle();
      expect(find.text(_paywallTitle), findsNothing);
      expect(g.callsTo('create_planning_entry'), hasLength(1));
    });

    testWidgets('with Couples it starts on the template, unmarked', (t) async {
      await openSheet(t, gateway(), _couples());
      expect(find.byType(PlusChip), findsNothing);
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('flag_off_no_marks: the template, no mark', (t) async {
      await openSheet(t, gateway(), _off());
      expect(find.byType(PlusChip), findsNothing);
      expect(find.text('Next'), findsOneWidget);
    });
  });

  group('bills_v2_locked_falls_back_v1', () {
    Future<bool> billsV2On(SubsHarness h, {bool flag = true}) async {
      final c = ProviderContainer(
        overrides: [
          ...h.overrides(),
          planningBillsV2Provider.overrideWith((ref) async => flag),
        ],
      );
      addTearDown(c.dispose);
      final sub = c.listen(planningBillsV2OnProvider, (_, __) {});
      addTearDown(sub.close);
      await c.read(planningBillsV2Provider.future);
      await c.read(subscriptionStateProvider.future);
      return c.read(planningBillsV2OnProvider);
    }

    test('without Couples, the v1 view', () async {
      expect(await billsV2On(_locked()), isFalse);
    });

    test('with Couples, v2', () async {
      expect(await billsV2On(_couples()), isTrue);
    });

    test('flag_off_no_marks: the subscriptions flag off keeps v2', () async {
      expect(await billsV2On(_off()), isTrue);
    });

    test('the bills v2 flag off is v1 whatever the plan', () async {
      expect(await billsV2On(_couples(), flag: false), isFalse);
    });
  });

  test('a Planning refusal maps to PlanningPremiumRequired with its need', () {
    final e = mapPlanningError(
      const PostgrestException(
        message: 'subscriptions:premium_required:couples',
        code: 'P0001',
      ),
    );
    expect(e, isA<PlanningPremiumRequired>());
    expect((e as PlanningPremiumRequired).need, PremiumNeed.couples);
    expect(planningErrorMessage(e), 'This is part of Plus.');
  });
}
