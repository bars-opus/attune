// Owner 2026-12-17: most people don't know what attachment styles are, so
// the attachment result links to a deep dive into attachment styles (the
// manual guide); the deep dive into the result sits under the buttons. Every factual line traces to
// docs/superpowers/research/2026-12-17-attachment-education/sources.md;
// the text is docs/superpowers/specs/2026-12-17-attachment-deep-dive-copy.md.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/app/theme/app_colors.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/domain/services/attachment_scoring_service.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/quiz/presentation/screens/quiz_result_screen.dart';
import 'package:attune/features/quiz/presentation/widgets/attachment_deep_dive.dart';
import 'package:attune/app/documentations/user_manual/data/attachment_styles_docs.dart';
import 'package:attune/app/documentations/user_manual/widgets/documentation_tab_view.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_result_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

final _en = lookupAppLocalizations(const Locale('en'));

final _result = AttachmentResult(
  anxietyScore: 20,
  avoidanceScore: 50,
  resultType: 'secure_avoidant',
  displayName: 'Secure, leaning avoidant',
  poeticDescription: 'Steady.',
  practiceBullets: ['Keep checking in.'],
  securePercentage: 60,
  anxiousPercentage: 10,
  avoidantPercentage: 20,
  fearfulPercentage: 10,
);

/// The result screen inside a router, so the safety link can open.
Widget _app() {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder:
            (_, __) =>
                QuizResultScreen(result: _result, quizType: 'attachment'),
      ),
      GoRoute(
        path: RouteNames.safetyResources,
        builder: (_, __) => const Scaffold(body: Text('safety resources')),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      userRelationshipModeProvider.overrideWith((ref) async => 'single'),
    ],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp.router(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router),
    ),
  );
}

Future<void> _open(WidgetTester t) async {
  // Taller than a phone: the test font runs the pinned header past 844.
  t.view.physicalSize = const Size(1170, 3600);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(_app());
  await t.pump(const Duration(milliseconds: 2000));
  await t.pump(const Duration(milliseconds: 1100));
}

void main() {
  testWidgets('a blue link under the bars opens the deep dive into attachment styles', (t) async {
    await _open(t);
    final link = find.text(_en.quiz_attachmentDeepDiveLink);
    expect(link, findsOneWidget);
    // Under the bars, on the dark: the info blue of the dark theme.
    expect(
      t.getTopLeft(link).dy,
      greaterThan(t.getBottomLeft(find.byType(QuizSpectrumStrip)).dy),
    );
    final style = t.widget<Text>(link).style!;
    expect(style.color, AppColors(true).info);
    expect(style.decoration, TextDecoration.underline);
    // A real link for a screen reader, at least 48 dp tall to tap.
    expect(
      t.getSemantics(link),
      matchesSemantics(
        label: _en.quiz_attachmentDeepDiveLink,
        isLink: true,
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      t.getSize(find.byKey(const ValueKey('attachment-deep-dive-link'))).height,
      greaterThanOrEqualTo(48),
    );

    await t.tap(link);
    await t.pumpAndSettle();
    // The manual guide, with its FAQs (owner 2026-12-17).
    final view = t.widget<DocumentationTabView>(
      find.byType(DocumentationTabView),
    );
    expect(view.module.id, attachmentStylesDocsId);
    // The app's own theme, not the page's dark top (owner 2026-12-17).
    expect(
      Theme.of(t.element(find.byType(DocumentationTabView))).brightness,
      Brightness.light,
    );
    expect(find.textContaining('What attachment is'), findsWidgets);
  });

  test('two result lines are softened to what the research supports', () {
    final fearful = AttachmentScoringService.getPracticeBulletsFromType(
      'fearful',
    );
    expect(fearful.join(' '), isNot(contains('most meaningful shifts')));
    final mixed = AttachmentScoringService.getPracticeBulletsFromType(
      'anxious_avoidant',
    );
    expect(mixed.join(' '), isNot(contains('deep roots')));
  });
}
