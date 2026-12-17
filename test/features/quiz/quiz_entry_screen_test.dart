// Owner 2026-12-16: a quiz opens on the same first page as a feature's
// intro (the big icon, the title as large and bold as "Welcome To …",
// its line, its words), the Start quiz button at the bottom; no Docs or
// FAQs pages.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/intro/presentation/widgets/intro_brief_layout.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/features/quiz/presentation/screens/quiz_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, String type) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        
        home: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => QuizEntryScreen(quizType: type),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 800));
}

void main() {
  testWidgets('attachment: the intro first page, then Start quiz', (
    tester,
  ) async {
    await _pump(tester, 'attachment');
    final layout = find.byType(IntroBriefLayout);
    expect(layout, findsOneWidget);
    final title = tester.widget<Text>(find.text('Attachment style'));
    expect(title.style?.fontSize, 34);
    expect(title.style?.fontWeight, FontWeight.bold);
    expect(title.textAlign, TextAlign.center);
    expect(find.text('25 questions · about 5 minutes'), findsOneWidget);
    // The words under the title, centred (owner 2026-12-16).
    expect(
      tester
          .widget<Text>(find.textContaining('This quiz helps you'))
          .textAlign,
      TextAlign.center,
    );
    expect(
      find.descendant(of: layout, matching: find.byType(Icon)),
      findsWidgets,
    );
    // No intro pages to go through.
    expect(find.text('Continue'), findsNothing);
    expect(find.text('Docs'), findsNothing);
    expect(find.text('FAQs'), findsNothing);
    // The button sits under the page, at the bottom.
    // No arrow on the button (owner 2026-12-16).
    final button = find.widgetWithText(AppButton, 'Start quiz');
    expect(button, findsOneWidget);
    expect(find.textContaining('→'), findsNothing);
    expect(
      tester.getTopLeft(button).dy,
      greaterThan(tester.getBottomLeft(find.text('Attachment style')).dy),
    );
    expect(tester.getBottomLeft(button).dy, greaterThan(700));
  });

  for (final (type, title) in [
    ('love_language', 'What feels loving'),
    ('communication', 'Communication style'),
    ('conflict', 'Conflict style'),
  ]) {
    testWidgets('$type: the same page', (tester) async {
      await _pump(tester, type);
      expect(find.byType(IntroBriefLayout), findsOneWidget);
      expect(find.text(title), findsOneWidget);
    });
  }
}
