// Subscriptions phase 4 (design §6, §7, §8): the quiet in-app notes from
// my_subscription_state.notes — on the Plan screen, in the Plan row, on the
// Me home (cover ended / payer alone) — the trial reminder's push opening
// Plan, and the two premium views noting a free-month use.
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/core/notifications/config/notification_config.dart';
import 'package:attune/core/notifications/domain/entities/app_notification.dart';
import 'package:attune/features/subscriptions/data/subscription_state.dart';
import 'package:attune/features/subscriptions/presentation/manage_subscription.dart';
import 'package:attune/features/subscriptions/presentation/paywall_copy.dart';
import 'dart:ui' show Locale;
import 'package:attune/i10n/generated/app_localizations.dart';

import 'package:attune/features/subscriptions/presentation/plan_screen.dart';
import 'package:attune/features/subscriptions/presentation/widgets/plan_note_card.dart';
import 'package:attune/features/subscriptions/presentation/widgets/trial_use_noter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/subscription_harness.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));


const _d25 =
    'Your free month of Couples runs until Wednesday, January 20, 2027. '
    "You've been using 36 Questions.";
const _cover =
    'The Couples plan that covered you ended with the relationship. '
    "Everything you made stays. Solo is there if you'd like your own extras.";

class _Row extends ConsumerWidget {
  const _Row();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final row = planSetting(context, ref);
    return Scaffold(
      body: Text(row == null ? 'hidden' : 'row: ${row.subtitle}'),
    );
  }
}

Widget _slotHost() =>
    const Scaffold(body: SingleChildScrollView(child: PlanNotesSlot()));

void main() {
  test('parses_notes_drops_unknown', () {
    final s = SubscriptionState.parse(
      stateJson(
        notes: [
          noteJson(kind: 'trial_d25', body: _d25),
          noteJson(kind: 'mystery'),
          noteJson(kind: 'cover_ended', action: 'teleport'),
          {'kind': 'plan_ended', 'body': 'no key', 'action': 'plans'},
          noteJson(kind: 'payer_alone', action: 'manage'),
        ],
      ),
    );
    expect(s.notes.map((n) => n.kind), [
      PlanNoteKind.trialD25,
      PlanNoteKind.payerAlone,
    ]);
    expect(s.notes.first.body, _d25);
    expect(s.notes.first.action, PlanNoteAction.plans);
    expect(s.notes.last.action, PlanNoteAction.manage);
    // Phase 2 state without notes still parses.
    expect(
      SubscriptionState.parse({...stateJson()}..remove('notes')).notes,
      isEmpty,
    );
  });

  testWidgets('plan_screen_shows_note_and_dismisses', (t) async {
    final h = SubsHarness(
      state: stateJson(
        tier: 'couples',
        source: 'trial',
        trialEndsAt: '2027-01-20T10:30:00Z',
        notes: [
          noteJson(kind: 'trial_d25', key: 'trial:rel-1:d25', body: _d25),
        ],
      ),
    );
    await t.pumpWidget(h.app(const PlanScreen()));
    await t.pumpAndSettle();
    expect(find.text(_d25), findsOneWidget);
    await t.tap(find.byTooltip('Dismiss'));
    await t.pumpAndSettle();
    expect(h.dismissed, ['trial:rel-1:d25']);
    expect(find.text(_d25), findsNothing);
  });

  testWidgets('trial_note_hides_trial_line: one end date on the screen', (
    t,
  ) async {
    final h = SubsHarness(
      state: stateJson(
        tier: 'couples',
        source: 'trial',
        trialEndsAt: '2027-01-20T10:30:00Z',
        notes: [noteJson(kind: 'trial_last', body: _d25)],
      ),
    );
    await t.pumpWidget(h.app(const PlanScreen()));
    await t.pumpAndSettle();
    expect(find.text(_d25), findsOneWidget);
    expect(find.textContaining('Your free month runs until'), findsNothing);
    // See plans is still offered once (the note's own button).
    expect(find.text('See plans'), findsOneWidget);
  });

  testWidgets('note_action_opens_paywall', (t) async {
    final h = SubsHarness(
      state: stateJson(
        notes: [noteJson(kind: 'trial_ended', body: 'Your free month ended.')],
      ),
    );
    await t.pumpWidget(h.app(const PlanScreen()));
    await t.pumpAndSettle();
    await t.tap(
      find.descendant(
        of: find.byType(PlanNoteCard),
        matching: find.text('See plans'),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text(paywallCouplesTitle(_l10n)), findsOneWidget);
  });

  testWidgets('plan_row_subtitle_uses_note', (t) async {
    // A trial stage keeps the trial subtitle (it already says the date).
    await t.pumpWidget(
      SubsHarness(
        state: stateJson(
          tier: 'couples',
          source: 'trial',
          trialEndsAt: '2027-01-20T10:30:00Z',
          notes: [noteJson(kind: 'trial_d25', body: _d25)],
        ),
      ).app(const _Row()),
    );
    await t.pumpAndSettle();
    expect(
      find.textContaining('row: Couples — free month until'),
      findsOneWidget,
    );
    // Other notes: their first sentence.
    await t.pumpWidget(
      SubsHarness(
        state: stateJson(
          notes: [
            noteJson(
              kind: 'plan_ended',
              body:
                  'Your Solo plan ended on Monday, January 4, 2027. Everything you made stays.',
            ),
          ],
        ),
      ).app(const _Row()),
    );
    await t.pumpAndSettle();
    expect(
      find.text('row: Your Solo plan ended on Monday, January 4, 2027.'),
      findsOneWidget,
    );
  });

  testWidgets('me_home_shows_cover_ended_only', (t) async {
    final opened = <Uri>[];
    final h = SubsHarness(
      state: stateJson(
        relationshipId: null,
        tier: 'solo',
        source: 'own',
        mine: mineJson(),
        notes: [
          noteJson(kind: 'plan_ended', body: 'Plan ended.'),
          noteJson(kind: 'cover_ended', body: _cover, action: 'solo'),
          noteJson(
            kind: 'payer_alone',
            body: 'Your Couples plan is for two.',
            action: 'manage',
          ),
        ],
      ),
    );
    await t.pumpWidget(
      h.app(
        _slotHost(),
        extra: [
          manageSubscriptionOpenerProvider.overrideWithValue((u) async {
            opened.add(u);
            return true;
          }),
        ],
      ),
    );
    await t.pumpAndSettle();
    expect(find.text(_cover), findsOneWidget);
    expect(find.text('Your Couples plan is for two.'), findsOneWidget);
    expect(find.text('Plan ended.'), findsNothing);
    await t.tap(find.text('Manage in the App Store'));
    await t.pumpAndSettle();
    expect(opened, hasLength(1));
    await t.tap(find.text('See Solo'));
    await t.pumpAndSettle();
    expect(find.text(paywallSoloTitle(_l10n)), findsOneWidget);
  });

  testWidgets('flag_off_no_notes', (t) async {
    final h = SubsHarness(
      state: stateJson(
        enabled: false,
        tier: 'couples',
        notes: [noteJson(kind: 'cover_ended', body: _cover, action: 'solo')],
      ),
    );
    await t.pumpWidget(h.app(_slotHost()));
    await t.pumpAndSettle();
    expect(find.byType(PlanNoteCard), findsNothing);
  });

  testWidgets('trial_reminder_push_opens_plan', (t) async {
    late BuildContext tapContext;
    final router = GoRouter(
      initialLocation: '/somewhere',
      routes: [
        GoRoute(
          path: '/somewhere',
          builder:
              (context, _) => Builder(
                builder: (c) {
                  tapContext = c;
                  return const Text('ELSEWHERE');
                },
              ),
        ),
        GoRoute(
          path: RouteNames.planSettings,
          builder: (_, __) => const Text('PLAN'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(MaterialApp.router(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, routerConfig: router));
    await t.pumpAndSettle();
    buildNanoEmbryoNotificationConfig().onNotificationTap!(
      AppNotification(
        id: 'n1',
        title: 'Your free month',
        body: _d25,
        data: const {'type': 'trial_reminder'},
        createdAt: DateTime.utc(2027, 1, 14, 9),
      ),
      tapContext,
    );
    await t.pumpAndSettle();
    expect(find.text('PLAN'), findsOneWidget);
  });

  group('pulse_history_notes_use_in_trial', () {
    Future<SubsHarness> pump(WidgetTester t, Map<String, dynamic> state) async {
      final h = SubsHarness(state: state);
      await t.pumpWidget(
        h.app(
          const Scaffold(
            body: TrialUseNoter(
              feature: TrialFeature.pulseHistory,
              child: Text('CHART'),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      return h;
    }

    testWidgets('in trial: once', (t) async {
      final h = await pump(t, stateJson(tier: 'couples', source: 'trial'));
      expect(find.text('CHART'), findsOneWidget);
      await t.pump();
      expect(h.trialUses, ['pulse_history']);
    });

    testWidgets('own plan: never', (t) async {
      final h = await pump(
        t,
        stateJson(tier: 'couples', source: 'own', mine: mineJson()),
      );
      expect(h.trialUses, isEmpty);
    });

    testWidgets('flag off: never', (t) async {
      final h = await pump(t, stateJson(enabled: false, tier: 'couples'));
      expect(h.trialUses, isEmpty);
    });
  });

  testWidgets('large_text_note_card', (t) async {
    final h = SubsHarness(
      state: stateJson(
        relationshipId: null,
        notes: [noteJson(kind: 'cover_ended', body: _cover, action: 'solo')],
      ),
    );
    t.view.physicalSize = const Size(360 * 3, 800 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
        child: h.app(_slotHost()),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text(_cover), findsOneWidget);
    final dismiss = t.getSize(find.byTooltip('Dismiss'));
    expect(dismiss.width, greaterThanOrEqualTo(48));
    expect(dismiss.height, greaterThanOrEqualTo(48));
  });
}
