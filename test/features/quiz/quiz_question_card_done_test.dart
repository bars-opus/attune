// Owner 2026-12-16: the enlarged Read more card is the neutral colour and
// closes with the circle close button (was a white Done pill). The question
// and its scenario read larger, on the card and in the enlarged view.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/widgets/buttons/pill_text_button.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_question_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _prompt = 'I worry my partner will leave';
const _story = 'Think about the last few months, not one hard day.';

Future<void> _pump(WidgetTester t) async {
  await t.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      builder:
          (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        
            home: Scaffold(
              body: QuizQuestionCard(
                questionNumber: 1,
                prompt: _prompt,
                description: _story,
                value: null,
                onChanged: (_) {},
              ),
            ),
          ),
    ),
  );
}

double? _size(WidgetTester t, String text) =>
    t.widget<Text>(find.text(text).last).style?.fontSize;

void main() {
  testWidgets('Read more closes with the circle close button', (t) async {
    await _pump(t);
    await t.tap(find.text('Read more'));
    await t.pumpAndSettle();
    expect(find.byType(PillTextButton), findsNothing);
    expect(find.text('Done'), findsNothing);
    expect(find.byType(CircleCloseButton), findsOneWidget);
    await t.tap(find.byType(CircleCloseButton));
    await t.pumpAndSettle();
    expect(find.byType(CircleCloseButton), findsNothing);
  });

  testWidgets('the enlarged card is the neutral colour', (t) async {
    await _pump(t);
    final context = t.element(find.byType(QuizQuestionCard));
    await t.tap(find.text('Read more'));
    await t.pumpAndSettle();
    final card = t.widget<CardInkWell>(find.byType(CardInkWell).last);
    expect(card.color, Theme.of(context).colorScheme.neutral);
  });

  testWidgets('the question and scenario read larger', (t) async {
    await _pump(t);
    final theme = Theme.of(t.element(find.byType(QuizQuestionCard)));
    // On the card.
    expect(_size(t, _prompt), theme.textTheme.headlineSmall!.fontSize);
    expect(_size(t, _story), theme.textTheme.bodyMedium!.fontSize);
    // Enlarged.
    await t.tap(find.text('Read more'));
    await t.pumpAndSettle();
    expect(_size(t, _prompt), theme.textTheme.headlineSmall!.fontSize);
    expect(_size(t, _story), theme.textTheme.bodyLarge!.fontSize);
  });

  // Owner 2026-12-16: the enlarged card grows from 96% as it fades in, so it
  // feels lifted out of the deck rather than appearing.
  testWidgets('the enlarged card grows in from 96%', (t) async {
    await _pump(t);
    await t.tap(find.text('Read more'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 80));
    double scaleNow() => t
        .widget<ScaleTransition>(
          find.ancestor(
            of: find.byType(CardInkWell).last,
            matching: find.byKey(const ValueKey('read-more-grow')),
          ),
        )
        .scale
        .value;
    expect(scaleNow(), inInclusiveRange(0.96, 0.999));
    await t.pumpAndSettle();
    expect(scaleNow(), 1);
  });
}

