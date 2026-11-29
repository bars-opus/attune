// A2 on the app's Cupertino date wheel (owner 2026-11-28, amending Spec 1
// §3.3): still no defaults — the wheel opens on today or G1's year, and
// only a date the person scrolls to counts; the three fields stay one tap
// away and come first for screen readers.

import 'dart:ui' show AccessibilityFeatures;

import 'package:attune/features/auth/sign_up/domain/birth_date_validator.dart';
import 'package:attune/features/auth/sign_up/presentation/steps/birth_date_step.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_buttons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/flow_harness.dart';

final _now = DateTime.utc(2026, 10, 25, 12);

class _ScreenReader implements AccessibilityFeatures {
  const _ScreenReader();
  @override
  bool get accessibleNavigation => true;
  @override
  dynamic noSuchMethod(Invocation invocation) => false;
}

void main() {
  BirthDateStep step({
    DateTime? initialDate,
    int? initialYear,
    void Function(DateTime)? onSubmit,
  }) => BirthDateStep(
    order: BirthDateOrder.dayMonthYear,
    todayUtc: _now,
    initialDate: initialDate,
    initialYear: initialYear,
    onSubmit: onSubmit ?? (_) {},
    onBack: () {},
  );

  bool continueOn(WidgetTester tester) =>
      tester
          .widget<FlowPrimaryButton>(find.byType(FlowPrimaryButton))
          .onPressed !=
      null;

  Future<CupertinoDatePicker> openWheel(WidgetTester tester) async {
    await tester.tap(find.text('Choose your date'));
    await tester.pumpAndSettle();
    return tester.widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker));
  }

  testWidgets('opens on the wheel with nothing chosen, and Continue off', (
    tester,
  ) async {
    await pumpFlowScreen(tester, () => step());
    expect(find.text('Choose your date'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.textContaining('that makes you'), findsNothing);
    expect(continueOn(tester), isFalse);
  });

  testWidgets('the wheel starts on today, between 120 years ago and today; '
      'closing it unscrolled chooses nothing', (tester) async {
    await pumpFlowScreen(tester, () => step());
    final wheel = await openWheel(tester);
    expect(wheel.mode, CupertinoDatePickerMode.date);
    expect(wheel.initialDateTime, DateTime(2026, 10, 25));
    expect(wheel.maximumDate, DateTime(2026, 10, 25));
    expect(wheel.minimumDate, DateTime(1906, 10, 25));

    Navigator.of(tester.element(find.byType(CupertinoDatePicker))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Choose your date'), findsOneWidget);
    expect(continueOn(tester), isFalse);
  });

  testWidgets("G1's year: the wheel starts in it, but nothing is chosen", (
    tester,
  ) async {
    await pumpFlowScreen(tester, () => step(initialYear: 1992));
    expect(continueOn(tester), isFalse);
    final wheel = await openWheel(tester);
    expect(wheel.initialDateTime, DateTime(1992, 10, 25));
  });

  testWidgets('a scrolled-to date shows with the age and is what Continue '
      'sends', (tester) async {
    DateTime? sent;
    await pumpFlowScreen(tester, () => step(onSubmit: (d) => sent = d));
    final wheel = await openWheel(tester);
    wheel.onDateTimeChanged(DateTime(1990, 5, 5));
    await tester.pump();
    Navigator.of(tester.element(find.byType(CupertinoDatePicker))).pop();
    await tester.pumpAndSettle();

    // The date once, under its label; no age in the field (owner
    // 2026-11-28: it is in the title).
    expect(find.text('Date of birth'), findsOneWidget);
    expect(find.text('Saturday, May 5, 1990'), findsOneWidget);
    expect(find.textContaining('yrs'), findsNothing);
    expect(find.textContaining('that makes you'), findsNothing);
    expect(continueOn(tester), isTrue);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(sent, DateTime.utc(1990, 5, 5));
  });

  testWidgets('a date already given reopens the wheel on it', (tester) async {
    await pumpFlowScreen(
      tester,
      () => step(initialDate: DateTime.utc(1991, 11, 8)),
    );
    expect(continueOn(tester), isTrue);
    await tester.tap(find.text('Friday, November 8, 1991'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
          .initialDateTime,
      DateTime(1991, 11, 8),
    );
  });

  testWidgets('Type it instead carries the date to the fields, and back', (
    tester,
  ) async {
    await pumpFlowScreen(
      tester,
      () => step(initialDate: DateTime.utc(1991, 11, 8)),
    );
    await tester.tap(find.text('Type it instead'));
    await tester.pump();
    expect(find.widgetWithText(TextField, '8'), findsOneWidget);
    expect(find.widgetWithText(TextField, '11'), findsOneWidget);
    expect(find.widgetWithText(TextField, '1991'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, '1991'), '1993');
    await tester.pump();
    await tester.tap(find.text('Choose it on a wheel'));
    await tester.pump();
    expect(find.text('Monday, November 8, 1993'), findsOneWidget);
  });

  testWidgets('a screen reader gets the three fields first', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const _ScreenReader();
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpFlowScreen(tester, () => step());
    expect(find.byType(TextField), findsNWidgets(3));
    expect(find.text('Choose it on a wheel'), findsOneWidget);
  });

  testWidgets('Type it instead puts the cursor in Day; the wheel puts the '
      'keyboard away (owner 2026-11-28)', (tester) async {
    await pumpFlowScreen(tester, () => step());
    await tester.tap(find.text('Type it instead'));
    await tester.pumpAndSettle();
    final fields = tester.widgetList<EditableText>(find.byType(EditableText));
    expect(fields.first.focusNode.hasFocus, isTrue, reason: 'Day comes first');
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.text('Choose it on a wheel'));
    await tester.pumpAndSettle();
    expect(find.byType(EditableText), findsNothing);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('the typed fields sit with equal space above and below on the '
      'card', (tester) async {
    await pumpFlowScreen(tester, () => step());
    await tester.tap(find.text('Type it instead'));
    await tester.pumpAndSettle();
    final card = tester.getRect(find.byKey(const ValueKey('dob-fields')));
    final top = tester.getTopLeft(find.text('Day')).dy - card.top;
    final bottom =
        card.bottom - tester.getBottomLeft(find.byType(TextField).first).dy;
    expect(top, moreOrLessEquals(bottom, epsilon: 1));
  });

  testWidgets('a date in turns the question into the answer: "Harold, 36 '
      'yrs" (owner 2026-11-28)', (tester) async {
    await pumpFlowScreen(
      tester,
      () => BirthDateStep(
        order: BirthDateOrder.dayMonthYear,
        todayUtc: _now,
        name: 'Harold',
        onSubmit: (_) {},
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel("Harold, what's your date of birth?"),
      findsOneWidget,
    );
    final wheel = await openWheel(tester);
    wheel.onDateTimeChanged(DateTime(1990, 5, 5));
    await tester.pump();
    Navigator.of(tester.element(find.byType(CupertinoDatePicker))).pop();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Harold, 36 yrs'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('date of birth')), findsNothing);
  });
}
