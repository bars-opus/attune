// Subscriptions phase 3, Task 6: Your weeks, the reader's own private Pulse
// (Emotional safety) week by week. Solo (or Couples) opens it; it never
// shows the partner's rows.
import 'package:attune/features/pulse/data/my_pulse_history_repository.dart';
import 'package:attune/features/pulse/presentation/screens/my_pulse_history_screen.dart';
import 'package:attune/features/subscriptions/presentation/paywall_copy.dart';
import 'dart:ui' show Locale;
import 'package:attune/i10n/generated/app_localizations.dart';

import 'package:attune/features/subscriptions/presentation/widgets/plus_mark.dart';
import 'package:attune/app/app.dart' show appLocalizationsDelegates;
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';

import '../chat/support/chat_test_harness.dart' show withScreenUtil;
import 'support/subscription_harness.dart';

final _l10n = lookupAppLocalizations(const Locale('en'));


Map<String, dynamic> _row(String week, int score, {String user = 'u-a'}) => {
  'user_id': user,
  'week_ending': week,
  'emotional_safety': score,
};

/// Answers [rows] and records who was asked for.
class _Reader {
  _Reader(this.rows);

  final List<Map<String, dynamic>> rows;
  final asked = <({String userId, int limit})>[];

  Future<List<Map<String, dynamic>>> call({
    required String userId,
    required int limit,
  }) async {
    asked.add((userId: userId, limit: limit));
    return rows;
  }
}

SubsHarness _solo() => SubsHarness(state: stateJson(tier: 'solo'));

void main() {
  test('shows_only_own_rows: asks for the signed-in user only, and drops '
      'any row that is not theirs', () async {
    final reader = _Reader([
      _row('2026-11-29', 70),
      _row('2026-11-22', 55, user: 'u-b'),
    ]);
    final weeks = await MyPulseHistoryRepository(reader.call).fetch('u-a');
    expect(reader.asked.single.userId, 'u-a');
    expect(reader.asked.single.limit, 26);
    expect(weeks.map((w) => w.emotionalSafety), [70]);
  });

  Future<void> pumpScreen(
    WidgetTester t,
    SubsHarness h,
    List<Map<String, dynamic>> rows,
  ) async {
    t.view.physicalSize = const Size(390 * 3, 844 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      h.app(
        const MyPulseHistoryScreen(),
        extra: [
          myPulseHistoryRepositoryProvider.overrideWithValue(
            MyPulseHistoryRepository(_Reader(rows).call),
          ),
        ],
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('newest_first: the latest week on top, dated', (t) async {
    await pumpScreen(t, _solo(), [
      _row('2026-11-15', 40),
      _row('2026-11-29', 70),
      _row('2026-11-22', 55),
    ]);
    expect(find.text('Your weeks'), findsOneWidget);
    final top = t.getTopLeft(find.text('Sunday, November 29, 2026 - 70')).dy;
    final mid = t.getTopLeft(find.text('Sunday, November 22, 2026 - 55')).dy;
    final low = t.getTopLeft(find.text('Sunday, November 15, 2026 - 40')).dy;
    expect(top, lessThan(mid));
    expect(mid, lessThan(low));
  });

  testWidgets('empty_state: a calm line before the first check-ins', (t) async {
    await pumpScreen(t, _solo(), const []);
    expect(
      find.text('Your weeks show here after your first check-ins.'),
      findsOneWidget,
    );
  });

  testWidgets('Couples opens it too', (t) async {
    await pumpScreen(t, SubsHarness(state: stateJson(tier: 'couples')), [
      _row('2026-11-29', 70),
    ]);
    expect(find.text('Sunday, November 29, 2026 - 70'), findsOneWidget);
  });

  testWidgets('without a plan the screen shows the Solo card, not the rows', (
    t,
  ) async {
    await pumpScreen(t, SubsHarness(), [_row('2026-11-29', 70)]);
    expect(find.text('Sunday, November 29, 2026 - 70'), findsNothing);
    expect(find.text('Your weeks are part of Solo.'), findsOneWidget);
  });

  group('the entry on Pulse', () {
    Future<void> pumpEntry(WidgetTester t, SubsHarness h) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(body: YourWeeksEntry()),
          ),
          GoRoute(
            path: RouteNames.myPulse,
            builder: (_, __) => const MyPulseHistoryScreen(),
          ),
        ],
      );
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            ...h.overrides(),
            myPulseHistoryRepositoryProvider.overrideWithValue(
              MyPulseHistoryRepository(_Reader(const []).call),
            ),
          ],
          child: withScreenUtil(
            MaterialApp.router(
              localizationsDelegates: appLocalizationsDelegates,
              routerConfig: router,
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('locked_opens_solo_paywall: marked; a tap opens the Solo '
        'paywall and not the screen', (t) async {
      await pumpEntry(t, SubsHarness());
      expect(find.byType(PlusChip), findsOneWidget);
      await t.tap(find.text('Your weeks'));
      await t.pumpAndSettle();
      expect(find.text(paywallSoloTitle(_l10n)), findsOneWidget);
      Navigator.of(t.element(find.text(paywallSoloTitle(_l10n)))).pop();
      await t.pumpAndSettle();
      expect(find.byType(MyPulseHistoryScreen), findsNothing);
    });

    testWidgets('with Solo: no mark; a tap opens the screen', (t) async {
      await pumpEntry(t, _solo());
      expect(find.byType(PlusChip), findsNothing);
      await t.tap(find.text('Your weeks'));
      await t.pumpAndSettle();
      expect(find.byType(MyPulseHistoryScreen), findsOneWidget);
    });

    testWidgets('flag_off_no_entry: with subscriptions off the entry is not '
        'there, so it is never a free feature later locked', (t) async {
      await pumpEntry(t, SubsHarness(state: stateJson(enabled: false)));
      expect(find.text('Your weeks'), findsNothing);
      expect(find.byType(PlusChip), findsNothing);
    });
  });

  testWidgets('large_text_no_overflow: 200% text on a small phone', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    t.view.physicalSize = const Size(320 * 3, 640 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      _solo().app(
        const MyPulseHistoryScreen(),
        extra: [
          myPulseHistoryRepositoryProvider.overrideWithValue(
            MyPulseHistoryRepository(
              _Reader([
                for (var i = 0; i < 12; i++)
                  _row(
                    DateTime(2026, 11, 29)
                        .subtract(Duration(days: 7 * i))
                        .toIso8601String()
                        .substring(0, 10),
                    50 + i,
                  ),
              ]).call,
            ),
          ),
        ],
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    final scale = MediaQuery.textScalerOf(
      t.element(find.text('Sunday, November 29, 2026 - 50')),
    ).scale(10);
    expect(scale, greaterThan(15), reason: 'large text really applied');
  });
}
