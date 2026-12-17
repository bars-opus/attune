// Owner 2026-12-17: the communication quiz said "Could not save your
// result" with no reason. Its save wrote to tables the app may only read;
// it now saves through save_communication_quiz_result, as the other
// quizzes do, and a failed save shows the technical detail too.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:io';

import 'package:attune/features/quiz/domain/models/communication_style_result.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/quiz/presentation/screens/communication_style_loading_screen.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_save_failed_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  test('the detail names the error and its code', () {
    expect(
      quizSaveErrorDetail(
        _en,
        const PostgrestException(
          message: 'permission denied for table quiz_responses',
          code: '42501',
        ),
      ),
      'permission denied for table quiz_responses (42501)',
    );
    expect(
      quizSaveErrorDetail(_en, const SocketException('Failed host lookup')),
      contains('Failed host lookup'),
    );
    expect(quizSaveErrorDetail(_en, Exception('x' * 500)).length, lessThan(260));
  });

  test('the communication save goes through the server function, never '
      'straight into the tables', () {
    final src =
        File(
          'lib/features/quiz/presentation/providers/quiz_providers.dart',
        ).readAsStringSync();
    final at = src.indexOf('final saveCommunicationQuizResultProvider');
    final body = src.substring(at, src.indexOf('\n});\n', at));
    expect(body, contains("'save_communication_quiz_result'"));
    expect(body, isNot(contains(".from('quiz_responses')")));
    expect(body, isNot(contains(".from('psych_profiles')")));
    expect(body, isNot(contains(".from('psych_profile_history')")));
  });

  testWidgets('a failed communication save shows the technical detail', (
    t,
  ) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          saveCommunicationQuizResultProvider.overrideWith(
            (ref, arg) async =>
                throw const PostgrestException(
                  message: 'permission denied for table quiz_responses',
                  code: '42501',
                ),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder:
              (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        
                home: CommunicationStyleLoadingScreen(
                  result: CommunicationStyleResult.fromJson(const {}),
                  answers: const {},
                  onComplete: (_) {},
                ),
              ),
        ),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Could not save your result'), findsOneWidget);
    expect(
      find.textContaining('permission denied for table quiz_responses (42501)'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
  });
}
