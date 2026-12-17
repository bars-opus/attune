// Owner 2026-12-16: Start quiz on the attachment intro crashed with a
// LateInitializationError: the progress store was read in the first frame
// while it was still being fetched. It comes from the app's preferences
// now, there from the start.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:convert';

import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/quiz/presentation/screens/attachment_quiz_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _open(WidgetTester t, Map<String, Object> stored) async {
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  await t.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder:
            (_, __) => const MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        
              home: AttachmentQuizScreen(quizType: 'attachment'),
            ),
      ),
    ),
  );
  await t.pump();
  await t.pump();
}

void main() {
  testWidgets('opens with no saved progress, no crash', (t) async {
    await _open(t, {});
    expect(t.takeException(), isNull);
    expect(find.text('Continue where you left off?'), findsNothing);
  });

  testWidgets('opens with saved progress: the resume question, no crash', (
    t,
  ) async {
    await _open(t, {
      'quiz_progress_attachment': jsonEncode({
        'quizType': 'attachment',
        'currentScreen': 1,
        'answers': {'0': 3, '1': 4},
        'lastUpdated': DateTime.utc(2026, 12, 16).toIso8601String(),
      }),
    });
    expect(t.takeException(), isNull);
    expect(find.text('Continue where you left off?'), findsOneWidget);
  });
}
