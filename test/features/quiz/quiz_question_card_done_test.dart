import 'package:attune/core/widgets/buttons/pill_text_button.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_question_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

void main() {
  testWidgets(
    "a question's Read more page closes with the round white Done pill",
    (t) async {
      await t.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder:
              (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, 
                home: Scaffold(
                  body: QuizQuestionCard(
                    questionNumber: 1,
                    prompt: 'I worry my partner will leave',
                    description:
                        'Think about the last few months, not one hard day.',
                    value: null,
                    onChanged: (_) {},
                  ),
                ),
              ),
        ),
      );
      await t.tap(find.text('Read more'));
      await t.pumpAndSettle();
      expect(find.widgetWithText(PillTextButton, 'Done'), findsOneWidget);
      await t.tap(find.widgetWithText(PillTextButton, 'Done'));
      await t.pumpAndSettle();
      expect(find.widgetWithText(PillTextButton, 'Done'), findsNothing);
    },
  );
}
