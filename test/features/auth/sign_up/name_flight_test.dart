// Owner 2026-11-28: the name typed on A1 lifts out of its field and lands
// in A2's title, in green, before the rest of the question types.
import 'dart:async';

import 'package:attune/core/ui/motion/shared_axis_step.dart';
import 'package:attune/features/auth/sign_up/domain/birth_date_validator.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/birth_date_step.dart';
import 'package:attune/features/auth/log_in/domain/phone_country.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/code_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/name_step.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/phone_step.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_flight.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dob_fields_helper.dart';
import '../../../helpers/flow_harness.dart';

/// A1 then A2 on the app's choreographed host, as SignUpFlow has them.
class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  String? _name;

  @override
  Widget build(BuildContext context) => SharedAxisStep(
    stepKey: _name == null ? 'name' : 'birthDate',
    choreographed: true,
    child:
        _name == null
            ? NameStep(
              onBack: () {},
              onSubmit: (name) => setState(() => _name = name),
            )
            : BirthDateStep(
              name: _name,
              order: BirthDateOrder.dayMonthYear,
              todayUtc: DateTime.utc(2026, 10, 25),
              onSubmit: (_) {},
              onBack: () {},
            ),
  );
}

double _leadOpacity(WidgetTester tester) =>
    tester
        .widget<Opacity>(
          find
              .descendant(
                of: find.byType(FlowFlightTarget),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;

void main() {
  tearDown(FlowFlights.reset);

  testWidgets('the name flies from the field into the title, then the rest '
      'types', (tester) async {
    await pumpFlowScreen(tester, () => const _Host());
    await tester.enterText(find.byType(TextField), 'Ama');
    await tester.pump();
    final field = tester.getTopLeft(find.byType(EditableText));

    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(FlowFlights.isPending(flowNameFlightTag), isTrue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    // On its way: the title's own copy waits hidden.
    expect(_leadOpacity(tester), 0);
    expect(find.byType(FlowFlightTarget), findsOneWidget);
    final target = tester.getTopLeft(find.byType(FlowFlightTarget));

    // The flying copy starts at the field and ends at the title.
    final flying = find.descendant(
      of: find.byType(FittedBox),
      matching: find.text('Ama'),
    );
    expect(flying, findsOneWidget);
    expect(
      (tester.getTopLeft(flying) - field).distance,
      lessThan((tester.getTopLeft(flying) - target).distance),
    );

    await tester.pumpAndSettle();
    expect(FlowFlights.isPending(flowNameFlightTag), isFalse);
    expect(flying, findsNothing);
    expect(_leadOpacity(tester), 1);
    expect(
      find.bySemanticsLabel("Ama, what's your date of birth?"),
      findsOneWidget,
    );
  });

  testWidgets('reduce motion: nothing flies, the title is simply there', (
    tester,
  ) async {
    await pumpFlowScreen(tester, () => const _Host(), reduceMotion: true);
    await tester.enterText(find.byType(TextField), 'Ama');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(FlowFlights.isPending(flowNameFlightTag), isFalse);
    await tester.pumpAndSettle();
    expect(_leadOpacity(tester), 1);
  });

  testWidgets('A2 reached any other way: the name rises in as before', (
    tester,
  ) async {
    await pumpFlowScreen(
      tester,
      () => BirthDateStep(
        name: 'Ama',
        order: BirthDateOrder.dayMonthYear,
        todayUtc: DateTime.utc(2026, 10, 25),
        onSubmit: (_) {},
        onBack: () {},
      ),
    );
    expect(FlowFlights.isPending(flowNameFlightTag), isFalse);
    await tester.pumpAndSettle();
    expect(_leadOpacity(tester), 1);
  });

  testWidgets('A3 to A4: the number no longer flies (owner 2026-11-28); '
      'A4 simply shows it', (tester) async {
    final sent = Completer<void>();
    await pumpFlowScreen(tester, () => _PhoneHost(sent));
    await tester.enterText(phoneField(), '501234567');
    await tester.pump();
    await tester.tap(find.text('Text me a code'));
    await tester.pump();
    sent.complete();
    await tester.pumpAndSettle();
    expect(find.byType(FlowFlightTarget), findsNothing);
    expect(
      find.bySemanticsLabel('We sent a 6-digit code to +233 50 123 4567.'),
      findsOneWidget,
    );
  });

  testWidgets('back from A2 and straight on again: the name still flies in '
      '(review 4)', (tester) async {
    final step = ValueNotifier('name');
    addTearDown(step.dispose);
    await pumpFlowScreen(tester, () => _BackForthHost(step));
    await tester.enterText(find.byType(TextField), 'Ama');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    step.value = 'name';
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // A2 is still leaving when Continue is tapped again: the same A2 comes
    // back, and its name must fly, not wait hidden. (A1's Continue is the
    // arriving one, on top.)
    await tester.tap(find.text('Continue').last);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(
      find.descendant(of: find.byType(FittedBox), matching: find.text('Ama')),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(FlowFlights.isPending(flowNameFlightTag), isFalse);
    expect(_leadOpacity(tester), 1);
  });

  testWidgets('a target gone mid-flight never leaves its words hidden for '
      'the next one (review 3)', (tester) async {
    final step = ValueNotifier('name');
    addTearDown(step.dispose);
    await pumpFlowScreen(tester, () => _BackForthHost(step));
    await tester.enterText(find.byType(TextField), 'Ama');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump();
    expect(FlowFlights.isPending(flowNameFlightTag), isTrue);
    // The whole flow goes away mid-flight.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    expect(FlowFlights.isPending(flowNameFlightTag), isFalse);
  });
}

/// Back from A2 and straight on again, inside one transition.
class _BackForthHost extends StatefulWidget {
  const _BackForthHost(this.step);

  final ValueNotifier<String> step;

  @override
  State<_BackForthHost> createState() => _BackForthHostState();
}

class _BackForthHostState extends State<_BackForthHost> {
  String? _name;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
    valueListenable: widget.step,
    builder:
        (_, step, __) => SharedAxisStep(
          stepKey: step,
          forward: step == 'birthDate',
          choreographed: true,
          child:
              step == 'name'
                  ? NameStep(
                    initialName: _name,
                    onBack: () {},
                    onSubmit: (name) {
                      _name = name;
                      widget.step.value = 'birthDate';
                    },
                  )
                  : BirthDateStep(
                    name: _name,
                    order: BirthDateOrder.dayMonthYear,
                    todayUtc: DateTime.utc(2026, 10, 25),
                    onSubmit: (_) {},
                    onBack: () => widget.step.value = 'name',
                  ),
        ),
  );
}

/// A3 then A4 on the choreographed host; the code is sent when [sent]
/// completes.
class _PhoneHost extends StatefulWidget {
  const _PhoneHost(this.sent);

  final Completer<void> sent;

  @override
  State<_PhoneHost> createState() => _PhoneHostState();
}

class _PhoneHostState extends State<_PhoneHost> {
  String? _phone;

  @override
  Widget build(BuildContext context) => SharedAxisStep(
    stepKey: _phone == null ? 'phone' : 'code',
    choreographed: true,
    child:
        _phone == null
            ? PhoneStep(
              initialCountry: PhoneCountries.defaultCountry,
              onBack: () {},
              onSend: (e164, _) async {
                await widget.sent.future;
                if (mounted) setState(() => _phone = e164);
              },
            )
            : CodeStep(
              phoneE164: _phone!,
              lastSentAt: DateTime.now(),
              sendCount: 1,
              now: DateTime.now,
              onCode: (_) {},
              onResend: () {},
              onChangeNumber: () {},
            ),
  );
}
