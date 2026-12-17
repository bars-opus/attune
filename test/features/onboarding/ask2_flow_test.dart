import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/onboarding/presentation/screens/ask2_flow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Ask2Flow starts on the intelligence intro, not the quiz directly', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, __) => const Ask2Flow(relationshipId: 'test-rel-id'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('A closer look'), findsOneWidget);
    expect(find.textContaining('Three short questions'), findsOneWidget);
    expect(find.textContaining('quiz'), findsNothing);
  });

  // Owner 2026-12-16: Ask 2 is the three anchors; the attachment quiz is
  // Know yourself's, offered at the end.
  testWidgets('tapping Continue on the intro opens the anchors, no quiz', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, __) => const Ask2Flow(relationshipId: 'test-rel-id'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Relationship anchors'), findsOneWidget);
    expect(find.text('Relationship reflection quiz'), findsNothing);
  });
}
