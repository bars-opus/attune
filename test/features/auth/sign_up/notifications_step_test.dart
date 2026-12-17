// Owner 2026-11-28 (amending Spec 1 §2.4): a new account's phone that can
// still be asked sees why Attune would like to send notifications and what
// kinds, for the path chosen on Welcome; Continue shows the system dialog,
// "Not now" moves on without it. Owner 2026-12-16: it comes after the terms
// (the account made), no longer before the number; either way "You're in"
// follows.

import 'dart:async';

import 'package:attune/core/notifications/services/onesignal_service.dart';
import 'package:attune/core/notifications/services/push_permission_policy.dart';
import 'package:attune/core/platform/sim_country.dart';
import 'package:attune/features/auth/sign_up/data/account_service.dart';
import 'package:attune/features/auth/sign_up/data/sign_up_gateways.dart';
import 'package:attune/features/auth/sign_up/data/sms_code_listener.dart';
import 'package:attune/features/auth/sign_up/domain/sign_up_draft.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/sign_up_flow.dart';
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

/// Name, date of birth, number, code: the terms.
Future<FlowHarness> _toTerms(
  WidgetTester tester,
  _Ask ask, {
  AppPath? path,
}) async {
  final h = await pumpFlowScreen(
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
  await tester.enterText(phoneField(), '0244123456');
  await tester.pump();
  await tester.ensureVisible(find.text('Text me a code').last);
  await tester.tap(find.text('Text me a code').last);
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), '123456');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
  expect(find.text('Before you start'), findsOneWidget);
  return h;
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

  testWidgets('after A2 the number comes next, never this screen', (
    tester,
  ) async {
    final ask = _Ask();
    await _toA2Done(tester, ask, path: AppPath.relationship);
    expect(find.byType(NotificationsStep), findsNothing);
    expect(find.text("What's your phone number?"), findsWidgets);
    // Still counted in a new account's seven, at the end now.
    expect(find.bySemanticsLabel('Step 4 of 7'), findsOneWidget);
  });

  testWidgets('after the terms: Continue asks once, then You\'re in; 7/7', (
    tester,
  ) async {
    final ask = _Ask();
    final h = await _toTerms(tester, ask, path: AppPath.relationship);
    expect(find.bySemanticsLabel('Step 6 of 7'), findsOneWidget);
    await tester.tap(find.text('Agree and continue'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsStep), findsOneWidget);
    expect(find.bySemanticsLabel('Step 7 of 7'), findsOneWidget);
    // Signed in by now: no way back to the terms.
    expect(find.byTooltip('Back'), findsNothing);
    expect(ask.asked, 0);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(ask.asked, 1);
    expect(h.location, startsWith('/youre-in'));
  });

  testWidgets('Not now: on to You\'re in with no system dialog', (
    tester,
  ) async {
    final ask = _Ask();
    final h = await _toTerms(tester, ask);
    await tester.tap(find.text('Agree and continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(ask.asked, 0);
    expect(h.location, startsWith('/youre-in'));
  });

  testWidgets('a phone that cannot be asked goes from the terms to You\'re '
      'in', (tester) async {
    final ask = _Ask(can: false);
    final h = await _toTerms(tester, ask);
    expect(find.bySemanticsLabel('Step 6 of 6'), findsOneWidget);
    await tester.tap(find.text('Agree and continue'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsStep), findsNothing);
    expect(h.location, startsWith('/youre-in'));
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

}
