// Owner 2026-11-30: after "Welcome back", an account whose phone has
// notifications off, and can still be asked, sees A2b's screen on its own,
// then home. Never a held account, never a phone that can't be asked, and
// an account that still owes the gate is asked there instead.

import 'package:attune/core/notifications/services/onesignal_service.dart';
import 'package:attune/core/notifications/services/push_permission_policy.dart';
import 'package:attune/core/platform/sim_country.dart';
import 'package:attune/features/auth/sign_up/data/account_service.dart';
import 'package:attune/features/auth/sign_up/data/sign_up_gateways.dart';
import 'package:attune/features/auth/sign_up/data/sms_code_listener.dart';
import 'package:attune/features/auth/sign_up/domain/sign_up_draft.dart';
import 'package:attune/features/auth/sign_up/presentation/returning_push_ask.dart';
import 'package:attune/features/auth/sign_up/presentation/screens/sign_up_flow.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/notifications_step.dart';
import 'package:attune/core/ui/motion/motion_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_account_gateway.dart';
import '../../../helpers/fake_sign_up.dart';
import '../../../helpers/flow_harness.dart';
import 'dob_fields_helper.dart';

class _Ask implements SignUpPushAsk {
  _Ask({this.can = true});

  bool can;
  int asked = 0;

  @override
  Future<bool> canAskBeforeSignIn() async => can;

  @override
  Future<PushAskOutcome> askBeforeSignIn() async {
    asked++;
    return PushAskOutcome.declined;
  }
}

Future<FlowHarness> _signIn(
  WidgetTester tester,
  _Ask ask, {
  String? path = 'relationship',
  List<String> needs = const [],
  bool hold = false,
  Future<void> Function(ProviderContainer container)? beforeCode,
}) async {
  final h = await pumpFlowScreen(
    tester,
    () => const SignUpFlow(entry: SignUpEntry.returning),
    overrides: [
      codeSenderProvider.overrideWithValue(FakeCodeSender()),
      signUpAuthProvider.overrideWithValue(FakeSignUpAuth()),
      accountServiceProvider.overrideWithValue(
        AccountService(
          FakeAccountGateway(
            homeState: {
              ...FakeAccountGateway.account(needs: needs),
              'path': path,
              'hold': hold,
            },
            name: 'Kofi',
          ),
        ),
      ),
      signUpClockProvider.overrideWithValue(
        () => DateTime.utc(2026, 10, 25, 12),
      ),
      deviceCountryProvider.overrideWith(
        (ref) async => (sim: 'GH', region: null),
      ),
      smsCodeListenerProvider.overrideWithValue(FakeSmsCodeListener()),
      signUpPushAskProvider.overrideWithValue(ask),
    ],
  );
  await tester.enterText(phoneField(), '244123456');
  await tester.pump();
  await tester.tap(find.text('Text me a code'));
  await tester.pumpAndSettle();
  await beforeCode?.call(
    ProviderScope.containerOf(tester.element(find.byType(SignUpFlow))),
  );
  await tester.enterText(find.byType(TextField), '123456');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(kCodeAcceptedAnimation);
  await tester.pump();
  return h;
}

/// No in-between "Welcome back" screen (owner 2026-12-02): straight on.
Future<void> _afterWelcome(WidgetTester tester) async {
  await tester.pumpAndSettle();
}

/// Home, with "Welcome back" as the app's success snackbar.
void _welcomedHome(FlowHarness h) {
  expect(h.landedAt, '/home');
  expect(find.text('Welcome back, Kofi.'), findsOneWidget);
}

void main() {
  testWidgets('Continue asks once, then home (a no too)', (tester) async {
    final ask = _Ask();
    final h = await _signIn(tester, ask);
    await _afterWelcome(tester);
    expect(find.byType(NotificationsStep), findsOneWidget);
    // The account's own path, and no way back into sign-in.
    expect(find.text('Messages from your partner'), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsStep), findsOneWidget);
    await expectFlowGuidelines(tester);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(ask.asked, 1);
    _welcomedHome(h);
  });

  testWidgets('Not now: home, no system dialog', (tester) async {
    final ask = _Ask();
    final h = await _signIn(tester, ask, path: 'dating');
    await _afterWelcome(tester);
    expect(find.text('New introductions'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(ask.asked, 0);
    _welcomedHome(h);
  });

  testWidgets('on already, or refused for good: straight home', (tester) async {
    final h = await _signIn(tester, _Ask(can: false));
    await _afterWelcome(tester);
    _welcomedHome(h);
  });

  testWidgets('turned on since the run began: read afresh, straight home', (
    tester,
  ) async {
    final ask = _Ask();
    final h = await _signIn(
      tester,
      ask,
      beforeCode: (container) async {
        // Welcome read it as needed; it is on by the time the code is in.
        expect(await container.read(signUpPushAskNeededProvider.future), true);
        ask.can = false;
      },
    );
    await _afterWelcome(tester);
    expect(h.landedAt, '/home');
  });

  for (final (name, needs, hold, owed) in [
    ('a held account: never asked', const <String>[], true, null),
    ('a date of birth still owed: the gate asks', ['birth_date'], false, 'u1'),
  ]) {
    testWidgets(name, (tester) async {
      final ask = _Ask();
      final h = await _signIn(tester, ask, needs: needs, hold: hold);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(SignUpFlow)),
      );
      await _afterWelcome(tester);
      expect(h.landedAt, '/home');
      expect(container.read(returningPushAskProvider), owed);
      expect(ask.asked, 0);
    });
  }
}
