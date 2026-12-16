// i18n wave 6 (Opus check): a partner's shared conflict result names each
// bar by its conflict style ("Collaborating"), never the raw key.
import 'package:attune/features/quiz/domain/models/conflict_style_result.dart';
import 'package:attune/features/quiz/domain/models/shared_quiz_result.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/quiz/presentation/screens/partner_quiz_result_screen.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets("a partner's conflict bars carry the style names", (t) async {
    t.view.physicalSize = const Size(1170, 6000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    const result = ConflictStyleResult(
      collaborating: 80,
      competing: 60,
      avoiding: 40,
      accommodating: 30,
      compromising: 20,
      primary: 'collaborating',
      secondary: 'competing',
      separation: 20,
    );
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          quizClinicalSignoffProvider.overrideWith((ref) async => true),
          partnerQuizResultProvider.overrideWith(
            (ref, params) async => SharedQuizResult.conflict(result),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const PartnerQuizResultScreen(
              quizType: 'conflict',
              partnerId: 'p',
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    for (final name in ['Avoiding', 'Accommodating', 'Compromising']) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    for (final key in ['avoiding', 'accommodating', 'compromising']) {
      expect(find.text(key), findsNothing, reason: key);
    }
  });
}
