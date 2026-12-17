// Journal onboarding Spec 3, fix round 1 (review I-3): the attachment
// result screen leaves the quiz flow only (quiz entry, the quiz, its
// loading step, the result) and lands wherever the person came from: the
// journal, the relationship space, or Me (the first route, as today).
// Retake leaves the quiz flow and starts it again on top of the opener.
import 'package:attune/features/quiz/domain/attachment_copy.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/quiz/presentation/screens/quiz_result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _en = lookupAppLocalizations(const Locale('en'));

final _result = AttachmentResult(
  anxietyScore: 20,
  avoidanceScore: 20,
  resultType: 'secure',
  displayName: 'Secure',
  poeticDescription: 'Steady.',
  practiceBullets: const ['Keep checking in.'],
  securePercentage: 70,
  anxiousPercentage: 10,
  avoidantPercentage: 10,
  fearfulPercentage: 10,
);

Widget _page(String text, List<(String, VoidCallback)> buttons) => Scaffold(
  body: Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text),
        for (final (label, onTap) in buttons)
          TextButton(onPressed: onTap, child: Text(label)),
      ],
    ),
  ),
);

/// The app's quiz routes by their real names; the journal, the
/// relationship space and Me stand in as plain pages. '/' is Me (the
/// first route).
GoRouter _router() => GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder:
          (context, _) => _page('Me screen', [
            ('Open journal', () => context.pushNamed('reflectionJournal')),
            ('Open space', () => context.pushNamed('relationshipSpace')),
            (
              'Take quiz from Me',
              () => context.pushNamed('quizEntry', extra: 'attachment'),
            ),
          ]),
    ),
    GoRoute(
      path: '/reflectionJournal',
      name: 'reflectionJournal',
      builder:
          (context, _) => _page('Journal screen', [
            (
              'See more',
              () => context.pushNamed(
                'attachmentQuizResult',
                extra: (result: _result, quizType: 'attachment'),
              ),
            ),
            (
              'Take quiz from journal',
              () => context.pushNamed('quizEntry', extra: 'attachment'),
            ),
          ]),
    ),
    GoRoute(
      path: '/relationshipSpace',
      name: 'relationshipSpace',
      builder:
          (context, _) => _page('Space screen', [
            (
              'Take quiz from space',
              () => context.pushNamed('quizEntry', extra: 'attachment'),
            ),
          ]),
    ),
    GoRoute(
      path: '/quizEntry',
      name: 'quizEntry',
      builder:
          (context, s) => _page('Quiz entry screen: ${s.extra}', [
            (
              'Begin',
              () => context.pushNamed('attachmentQuiz', extra: 'attachment'),
            ),
          ]),
    ),
    GoRoute(
      path: '/attachmentQuiz',
      name: 'attachmentQuiz',
      builder:
          (context, _) => _page('Quiz questions', [
            ('Submit', () => context.pushNamed('attachmentQuizLoading')),
          ]),
    ),
    GoRoute(
      path: '/attachmentQuizLoading',
      name: 'attachmentQuizLoading',
      builder:
          (context, _) => _page('Working it out', [
            (
              'Done loading',
              () => context.pushReplacementNamed(
                'attachmentQuizResult',
                extra: (result: _result, quizType: 'attachment'),
              ),
            ),
          ]),
    ),
    GoRoute(
      path: '/attachmentQuizResult',
      name: 'attachmentQuizResult',
      builder: (_, s) {
        final args = s.extra! as ({AttachmentResult result, String quizType});
        return QuizResultScreen(result: args.result, quizType: args.quizType);
      },
    ),
  ],
);

Future<GoRouter> _pump(WidgetTester t) async {
  t.view.physicalSize = const Size(1170, 6000);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  SharedPreferences.setMockInitialValues({});
  final router = _router();
  addTearDown(router.dispose);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        userRelationshipModeProvider.overrideWith((ref) async => 'personal'),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp.router(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router),
      ),
    ),
  );
  await t.pumpAndSettle();
  return router;
}

Future<void> _close(WidgetTester t) async {
  await t.tap(find.byTooltip('Close'));
  await t.pumpAndSettle();
}

Future<void> _tap(WidgetTester t, String text) async {
  await t.tap(find.text(text));
  await t.pumpAndSettle();
}

/// Through the quiz to its result (the reveal takes about 2.6 s).
Future<void> _finishQuiz(WidgetTester t) async {
  await _tap(t, 'Begin');
  await _tap(t, 'Submit');
  await _tap(t, 'Done loading');
  await _revealed(t);
}

Future<void> _revealed(WidgetTester t) async {
  await t.pump(const Duration(seconds: 3));
  await t.pumpAndSettle();
  expect(find.text(attachmentPoeticDescription(_en, 'secure')), findsOneWidget);
}

void main() {
  testWidgets('journal → See more → close: back on the journal', (t) async {
    await _pump(t);
    await _tap(t, 'Open journal');
    await _tap(t, 'See more');
    await _revealed(t);
    expect(find.text('Back to profile'), findsNothing);
    // Owner 2026-12-17: no Done button; the close icon leaves.
    expect(find.widgetWithText(AppButton, 'Done'), findsNothing);
    await _close(t);
    expect(find.text('Journal screen'), findsOneWidget);
  });

  testWidgets('journal → quiz → close: back on the journal', (t) async {
    await _pump(t);
    await _tap(t, 'Open journal');
    await _tap(t, 'Take quiz from journal');
    await _finishQuiz(t);
    await _close(t);
    expect(find.text('Journal screen'), findsOneWidget);
  });

  testWidgets('relationship space → quiz → close: back on the space', (t) async {
    await _pump(t);
    await _tap(t, 'Open space');
    await _tap(t, 'Take quiz from space');
    await _finishQuiz(t);
    await _close(t);
    expect(find.text('Space screen'), findsOneWidget);
  });

  testWidgets('Me → quiz → close: back on Me, as today', (t) async {
    await _pump(t);
    await _tap(t, 'Take quiz from Me');
    await _finishQuiz(t);
    await _close(t);
    expect(find.text('Me screen'), findsOneWidget);
  });

  testWidgets('Retake starts the quiz again on top of the journal', (t) async {
    final router = await _pump(t);
    await _tap(t, 'Open journal');
    await _tap(t, 'See more');
    await _revealed(t);
    await _tap(t, 'Retake quiz');
    // Asks first (owner 2026-12-17).
    expect(find.text('Quiz entry screen: attachment'), findsNothing);
    await _tap(t, 'Retake');
    expect(find.text('Quiz entry screen: attachment'), findsOneWidget);
    router.pop();
    await t.pumpAndSettle();
    expect(find.text('Journal screen'), findsOneWidget);
  });
}
