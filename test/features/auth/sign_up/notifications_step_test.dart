// Owner 2026-11-28 (amending Spec 1 §2.4): after A2, a new account's phone
// that can still be asked sees why Attune would like to send notifications
// and what kinds, for the path chosen on Welcome; Continue shows the system
// dialog, "Not now" moves on without it; either way A3 follows.

import 'dart:async';

import 'package:attune/core/notifications/services/onesignal_service.dart';
import 'package:attune/core/notifications/services/push_permission_policy.dart';
import 'package:attune/core/platform/sim_country.dart';
import 'package:attune/features/auth/sign_up/data/account_service.dart';
import 'package:attune/features/auth/sign_up/data/sign_up_gateways.dart';
import 'package:attune/features/auth/sign_up/data/sms_code_listener.dart';
import 'package:attune/features/auth/sign_up/domain/sign_up_draft.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/sign_up_flow.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/name_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/notifications_step.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

import '../../../helpers/fake_account_gateway.dart';
import '../../../helpers/fake_sign_up.dart';
import '../../../helpers/flow_harness.dart';
import 'dob_fields_helper.dart';

class _Ask implements SignUpPushAsk {
  _Ask({this.can = true, this.answer});

  final bool can;

  /// When set, the phone answers only once this completes (a slow SDK).
  final Completer<bool>? answer;
  int asked = 0;

  @override
  Future<bool> canAskBeforeSignIn() async => answer?.future ?? can;

  @override
  Future<PushAskOutcome> askBeforeSignIn() async {
    asked++;
    return PushAskOutcome.granted;
  }
}

final _now = DateTime.utc(2026, 10, 25, 12);

List<Override> _deps(_Ask ask) => [
  codeSenderProvider.overrideWithValue(FakeCodeSender()),
  signUpAuthProvider.overrideWithValue(FakeSignUpAuth()),
  accountServiceProvider.overrideWithValue(
    AccountService(
      FakeAccountGateway(
        homeState: FakeAccountGateway.account(hasAccount: false),
      ),
    ),
  ),
  signUpClockProvider.overrideWithValue(() => _now),
  deviceCountryProvider.overrideWith((ref) async => (sim: 'GH', region: null)),
  smsCodeListenerProvider.overrideWithValue(FakeSmsCodeListener()),
  signUpPushAskProvider.overrideWithValue(ask),
];

Future<void> _toA2Done(WidgetTester tester, _Ask ask, {AppPath? path}) async {
  await pumpFlowScreen(
    tester,
    () => SignUpFlow(entry: SignUpEntry.newAccount, path: path),
    overrides: _deps(ask),
  );
  await tester.enterText(find.widgetWithText(TextField, 'Your name'), 'Ama');
  await tester.pump();
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  await useDobFields(tester);
  await tester.enterText(dobField('Day'), '27');
  await tester.enterText(dobField('Month'), '3');
  await tester.enterText(dobField('Year'), '1996');
  await tester.pump();
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
}

void main() {
  for (final (path, title, kind) in [
    (
      AppPath.relationship,
      'Know when your partner reaches out.',
      'Messages from your partner',
    ),
    (AppPath.dating, "Don't miss someone new.", 'New introductions'),
    (
      AppPath.justMe,
      'A gentle nudge, only when you want one.',
      'Reminders you set',
    ),
  ]) {
    testWidgets('${path.wire}: its own title and kinds, no switches', (
      tester,
    ) async {
      await pumpFlowScreen(
        tester,
        () => NotificationsStep(path: path, onAsk: () {}, onNotNow: () {}),
      );
      expect(find.bySemanticsLabel(title), findsOneWidget);
      expect(find.text(kind), findsOneWidget);
      // A list, not switches: none exist on the server yet.
      expect(find.byType(Switch), findsNothing);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });
  }

  testWidgets('after A2: Continue asks once, then A3; it shows 4/7', (
    tester,
  ) async {
    final ask = _Ask();
    await _toA2Done(tester, ask, path: AppPath.relationship);
    expect(find.byType(NotificationsStep), findsOneWidget);
    expect(
      find.bySemanticsLabel('Step 4 of 7'),
      findsOneWidget,
      reason: 'one more screen in a new account\'s count',
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(ask.asked, 1);
    expect(find.text("What's your phone number?"), findsWidgets);

    // Back from A3 goes to A2: the screen isn't shown twice.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsStep), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r', \d+ yrs$')), findsOneWidget);
  });

  testWidgets('Not now: on to A3 with no system dialog', (tester) async {
    final ask = _Ask();
    await _toA2Done(tester, ask);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(ask.asked, 0);
    expect(find.byType(NotificationsStep), findsNothing);
    expect(find.text("What's your phone number?"), findsWidgets);
  });

  testWidgets('Back from it returns to A2', (tester) async {
    await _toA2Done(tester, _Ask());
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsStep), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r', \d+ yrs$')), findsOneWidget);
  });

  testWidgets('a phone that cannot be asked goes straight from A2 to A3', (
    tester,
  ) async {
    final ask = _Ask(can: false);
    await _toA2Done(tester, ask);
    expect(find.byType(NotificationsStep), findsNothing);
    expect(find.text("What's your phone number?"), findsWidgets);
    expect(find.bySemanticsLabel('Step 4 of 6'), findsOneWidget);
  });

  testWidgets('the partner\'s messages arrive first; the others drop in '
      'above, one after another (owner 2026-11-28)', (tester) async {
    await pumpFlowScreen(
      tester,
      () => NotificationsStep(
        path: AppPath.relationship,
        onAsk: () {},
        onNotNow: () {},
      ),
    );
    // Settled: newest on top, the first arrival at the bottom.
    double y(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(y('Check-ins and moments'), lessThan(y('Plans and reminders')));
    expect(y('Plans and reminders'), lessThan(y('Messages from your partner')));
  });

  testWidgets('mid-way only the first has arrived', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder:
              (_, __) => NotificationsStep(
                path: AppPath.relationship,
                onAsk: () {},
                onNotNow: () {},
              ),
        ),
      ),
    );
    double shown(String text) =>
        tester
            .widget<Opacity>(
              find
                  .ancestor(of: find.text(text), matching: find.byType(Opacity))
                  .first,
            )
            .opacity;
    await tester.pump(const Duration(milliseconds: 1000));
    expect(shown('Messages from your partner'), 1);
    expect(shown('Plans and reminders'), 0);
    expect(shown('Check-ins and moments'), 0);
    await tester.pump(const Duration(milliseconds: 800));
    expect(shown('Plans and reminders'), 1);
    expect(shown('Check-ins and moments'), lessThan(1));
    await tester.pumpAndSettle();
    expect(shown('Check-ins and moments'), 1);
  });

  testWidgets('while the system dialog is up: no ring, and a second tap '
      'asks nothing more', (tester) async {
    final answer = Completer<void>();
    var asks = 0;
    await pumpFlowScreen(
      tester,
      () => NotificationsStep(
        onAsk: () {
          asks++;
          return answer.future;
        },
        onNotNow: () {},
      ),
    );
    await tester.tap(find.text('Continue'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(asks, 1);
    answer.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('Back while the phone is still being asked stays on A1 '
      '(review B2)', (tester) async {
    final answer = Completer<bool>();
    await pumpFlowScreen(
      tester,
      () => const SignUpFlow(entry: SignUpEntry.newAccount),
      overrides: [
        ..._deps(_Ask()),
        // Still unanswered when A2 is submitted (a slow SDK).
        signUpPushAskNeededProvider.overrideWith((ref) => answer.future),
      ],
    );
    await tester.enterText(find.widgetWithText(TextField, 'Your name'), 'Ama');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await useDobFields(tester);
    await tester.enterText(dobField('Day'), '27');
    await tester.enterText(dobField('Month'), '3');
    await tester.enterText(dobField('Year'), '1996');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    // A2 is saved; the phone is still being asked about notifications.
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(NotificationsStep), findsNothing);
    // The person goes back meanwhile, by the system's back (the step's
    // own button waits for its Continue).
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    answer.complete(true);
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsStep), findsNothing);
    expect(find.byType(NameStep), findsOneWidget);
  });
}
