// Subscriptions phase 3: one access question for the app (premiumAccess),
// one guard before a premium start (ensurePremium), the Plus mark, the
// server-refusal mapping, and a re-read of the plan on resume.
import 'dart:async';

import 'package:attune/app/feature_flag_refresher.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';
import 'package:attune/features/subscriptions/presentation/subscription_providers.dart';
import 'package:attune/features/subscriptions/presentation/widgets/plus_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/subscription_harness.dart';

/// Reads the access once the state has loaded.
Future<PremiumAccess> _access(WidgetTester tester, SubsHarness h) async {
  late WidgetRef captured;
  await tester.pumpWidget(
    h.app(
      Consumer(
        builder: (_, ref, __) {
          captured = ref;
          ref.watch(premiumAccessProvider);
          return const SizedBox();
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return captured.read(premiumAccessProvider);
}

Widget _guardHost(PremiumNeed need, void Function(bool) onResult) => Scaffold(
  body: Consumer(
    builder:
        (context, ref, _) => Center(
          child: TextButton(
            onPressed:
                () async => onResult(await ensurePremium(context, ref, need)),
            child: const Text('Start'),
          ),
        ),
  ),
);

void main() {
  testWidgets('flag_off_all_allowed', (tester) async {
    final a = await _access(
      tester,
      SubsHarness(state: stateJson(enabled: false)),
    );
    expect(a.allows(PremiumNeed.couples), isTrue);
    expect(a.allows(PremiumNeed.solo), isTrue);
    expect(a.showMarks, isFalse);
  });

  testWidgets('solo_allows_solo_only', (tester) async {
    final a = await _access(
      tester,
      SubsHarness(state: stateJson(tier: 'solo')),
    );
    expect(a.allows(PremiumNeed.solo), isTrue);
    expect(a.allows(PremiumNeed.couples), isFalse);
    expect(a.showMarks, isTrue);
  });

  testWidgets('couples_allows_both', (tester) async {
    final a = await _access(
      tester,
      SubsHarness(state: stateJson(tier: 'couples')),
    );
    expect(a.allows(PremiumNeed.solo), isTrue);
    expect(a.allows(PremiumNeed.couples), isTrue);
  });

  testWidgets('none_allows_nothing', (tester) async {
    final a = await _access(tester, SubsHarness(state: stateJson()));
    expect(a.allows(PremiumNeed.solo), isFalse);
    expect(a.allows(PremiumNeed.couples), isFalse);
  });

  testWidgets('loading_allows', (tester) async {
    final h = SubsHarness();
    final never = Completer<Map<String, dynamic>>();
    late WidgetRef captured;
    await tester.pumpWidget(
      h.app(
        Consumer(
          builder: (_, ref, __) {
            captured = ref;
            ref.watch(premiumAccessProvider);
            return const SizedBox();
          },
        ),
        extra: [
          subscriptionStateProvider.overrideWith((ref) async {
            final raw = await never.future;
            throw StateError('unreachable $raw');
          }),
        ],
      ),
    );
    await tester.pump();
    final a = captured.read(premiumAccessProvider);
    expect(a.allows(PremiumNeed.couples), isTrue);
    expect(a.showMarks, isFalse);
  });

  testWidgets('error_allows', (tester) async {
    late WidgetRef captured;
    await tester.pumpWidget(
      SubsHarness().app(
        Consumer(
          builder: (_, ref, __) {
            captured = ref;
            ref.watch(premiumAccessProvider);
            return const SizedBox();
          },
        ),
        extra: [
          subscriptionStateProvider.overrideWith(
            (ref) async => throw StateError('offline'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    final a = captured.read(premiumAccessProvider);
    expect(a.allows(PremiumNeed.couples), isTrue);
    expect(a.showMarks, isFalse);
  });

  testWidgets('ensure_allowed_opens_nothing', (tester) async {
    bool? result;
    final h = SubsHarness(state: stateJson(tier: 'couples'));
    await tester.pumpWidget(
      h.app(_guardHost(PremiumNeed.couples, (r) => result = r)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(find.text('Go deeper together'), findsNothing);
  });

  testWidgets('ensure_opens_paywall_when_locked', (tester) async {
    bool? result;
    final h = SubsHarness();
    await tester.pumpWidget(
      h.app(_guardHost(PremiumNeed.couples, (r) => result = r)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Go deeper together'), findsOneWidget);
    // Closed without buying.
    Navigator.of(tester.element(find.text('Go deeper together'))).pop();
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('ensure_true_after_purchase', (tester) async {
    bool? result;
    final h = SubsHarness();
    h.stateAfterRefresh = stateJson(
      tier: 'couples',
      source: 'own',
      mine: mineJson(),
    );
    await tester.pumpWidget(
      h.app(_guardHost(PremiumNeed.couples, (r) => result = r)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    final annual = find.text(r'$69.99 / year');
    await tester.ensureVisible(annual);
    await tester.pumpAndSettle();
    await tester.tap(annual);
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('plus_mark_hidden_when_allowed', (tester) async {
    await tester.pumpWidget(
      SubsHarness(state: stateJson(tier: 'couples')).app(
        const Scaffold(
          body: PlusMark(feature: '36 Questions', need: PremiumNeed.couples),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Plus'), findsNothing);

    await tester.pumpWidget(
      SubsHarness(state: stateJson(enabled: false)).app(
        const Scaffold(
          body: PlusMark(feature: '36 Questions', need: PremiumNeed.couples),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Plus'), findsNothing);
  });

  testWidgets('plus_mark_semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      SubsHarness(state: stateJson(tier: 'solo')).app(
        const Scaffold(
          body: PlusMark(feature: '36 Questions', need: PremiumNeed.couples),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Plus'), findsOneWidget);
    expect(find.bySemanticsLabel('36 Questions, Plus feature'), findsOneWidget);
    semantics.dispose();
  });

  test('error_mapping_402_and_sql', () {
    expect(
      premiumNeedOf(
        const FunctionException(
          status: 402,
          details: {'error': true, 'code': 'PREMIUM_REQUIRED', 'need': 'solo'},
        ),
      ),
      PremiumNeed.solo,
    );
    expect(
      premiumNeedOf(
        const FunctionException(
          status: 402,
          details: {
            'error': true,
            'code': 'PREMIUM_REQUIRED',
            'need': 'couples',
          },
        ),
      ),
      PremiumNeed.couples,
    );
    expect(
      premiumNeedOf(
        const PostgrestException(
          message: 'subscriptions:premium_required:couples',
          code: 'P0001',
        ),
      ),
      PremiumNeed.couples,
    );
    expect(
      premiumNeedOf(
        const PostgrestException(
          message: 'subscriptions:premium_required:solo',
        ),
      ),
      PremiumNeed.solo,
    );
    // Not a premium refusal.
    expect(
      premiumNeedOf(
        const FunctionException(status: 402, details: {'code': 'OTHER'}),
      ),
      isNull,
    );
    expect(
      premiumNeedOf(
        const FunctionException(
          status: 429,
          details: {'code': 'PREMIUM_REQUIRED'},
        ),
      ),
      isNull,
    );
    expect(
      premiumNeedOf(const PostgrestException(message: 'planning:not_found')),
      isNull,
    );
    expect(premiumNeedOf(StateError('x')), isNull);
  });

  testWidgets('resume_rereads_state', (tester) async {
    final h = SubsHarness();
    await tester.pumpWidget(
      h.app(
        FeatureFlagRefresher(
          child: Consumer(
            builder: (_, ref, __) {
              ref.watch(subscriptionStateProvider);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(h.fetches, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(h.fetches, 2);
  });
}
