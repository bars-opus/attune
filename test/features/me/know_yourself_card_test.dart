// Owner 2026-12-17: Me's "Know yourself" card. The attachment quiz is its
// first row; "Understand how you love" opens the Know yourself sheet
// without attachment, which is already just above it.
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/profile/widgets/know_yourself_section.dart';
import 'package:attune/features/me/presentation/widgets/know_yourself_card.dart';
import 'package:attune/features/me/presentation/widgets/your_space_section.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(WidgetTester t, {required bool signedOff}) async {
  t.view.physicalSize = const Size(1170, 4000);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        userQuizzesStatusProvider.overrideWith((ref) async => {}),
        quizClinicalSignoffProvider.overrideWith((ref) async => signedOff),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder:
            (_, __) => const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(body: KnowYourselfCard()),
            ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('the card: its title, attachment first, then how you love', (
    t,
  ) async {
    await _pump(t, signedOff: true);
    expect(find.text('Know yourself'), findsOneWidget);
    final attachment = find.byKey(const ValueKey('first-quiz-row'));
    final love = find.byKey(const ValueKey('know-yourself-love-row'));
    expect(attachment, findsOneWidget);
    expect(
      find.descendant(of: love, matching: find.text('Understand how you love')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: love,
        matching: find.text(
          'What feels loving, communication style and conflict style',
        ),
      ),
      findsOneWidget,
    );
    expect(t.getTopLeft(attachment).dy, lessThan(t.getTopLeft(love).dy));
  });

  testWidgets('before clinical sign-off, the line says the two are coming', (
    t,
  ) async {
    await _pump(t, signedOff: false);
    expect(
      find.text(
        'What feels loving, with communication and conflict style coming soon',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the sheet it opens has no attachment row', (t) async {
    await _pump(t, signedOff: true);
    await t.tap(find.text('Understand how you love'));
    await t.pumpAndSettle();
    // Room above its title (owner 2026-12-17).
    final section = find.byType(KnowYourselfSection);
    final title = find.descendant(
      of: section,
      matching: find.text('Know yourself'),
    );
    expect(
      t.getTopLeft(title).dy - t.getTopLeft(section).dy,
      greaterThanOrEqualTo(Spacing.md),
    );
    expect(find.text('What feels loving'), findsOneWidget);
    expect(find.text('Attachment style'), findsNothing);
  });

  // Owner 2026-12-17: without the attachment row the sheet is one row (86)
  // shorter, so no empty space under the last quiz.
  test('the sheet is one quiz shorter without attachment', () {
    expect(quizzesSheetMaxHeight(showAttachment: true), 536);
    expect(quizzesSheetMaxHeight(showAttachment: false), 450);
  });
}
