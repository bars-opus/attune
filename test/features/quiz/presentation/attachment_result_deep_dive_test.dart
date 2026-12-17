// Owner 2026-12-17: the attachment result opens a deep dive into THAT
// result, in three tabs: Deep dive, Scenarios, FAQs. The approved text is
// docs/superpowers/specs/2026-12-17-attachment-result-deep-dive-copy.md;
// every factual line traces to
// docs/superpowers/research/2026-12-17-attachment-education/sources.md.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/features/quiz/domain/services/attachment_scoring_service.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/quiz/presentation/screens/quiz_result_screen.dart';
import 'package:attune/features/quiz/presentation/widgets/attachment_result_deep_dive.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/widgets/glow_sheet_scroll.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

final _en = lookupAppLocalizations(const Locale('en'));

const _types = [
  'secure',
  'anxious',
  'avoidant',
  'fearful',
  'anxious_secure',
  'secure_avoidant',
  'anxious_avoidant',
  'avoidant_anxious',
  'fearful_secure',
];

Widget _app(String type, {ThemeData? theme}) {
  final result = AttachmentScoringService.fromSaved(
    type: type,
    anxietyScore: 30,
    avoidanceScore: 50,
  );
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder:
            (_, __) => QuizResultScreen(result: result, quizType: 'attachment'),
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
        theme: theme, routerConfig: router),
    ),
  );
}

/// The result page, scrolled down to the deep dive under the buttons.
Future<void> _openSection(WidgetTester t, String type) async {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(_app(type));
  await t.pump(const Duration(milliseconds: 2000));
  await t.pump(const Duration(milliseconds: 1100));
  await t.pumpAndSettle();
  await _scrollTo(t, find.text('Deep dive'));
}

final _page =
    find
        .descendant(
          of: find.byKey(const ValueKey('quiz-result-scroll')),
          matching: find.byType(Scrollable),
        )
        .first;

Future<void> _scrollTo(WidgetTester t, Finder f) async {
  await t.scrollUntilVisible(f, 200, scrollable: _page);
  await t.pumpAndSettle();
}

Future<void> _tab(WidgetTester t, String label) async {
  await _scrollTo(t, find.text(label));
  // Off the very top, clear of the bar.
  await t.drag(_page, const Offset(0, 300));
  await t.pumpAndSettle();
  await t.tap(find.text(label));
  await t.pumpAndSettle();
}

void main() {
  group('the text for each result', () {
    test('every result has a deep dive, scenarios and FAQs', () {
      for (final t in _types) {
        final c = attachmentResultDeepDive(_en, t);
        expect(c.deepDive, isNotEmpty, reason: t);
        expect(c.everyday, isNotEmpty, reason: t);
        expect(c.faqs, isNotEmpty, reason: t);
        // The last FAQ is always the one about control (approved text).
        expect(
          c.faqs.last.question,
          "Can attachment explain a partner's controlling behaviour?",
          reason: t,
        );
      }
    });

    test('a lean result: its nearest style, plus "Your lean" and one FAQ', () {
      final lean = attachmentResultDeepDive(_en, 'secure_avoidant');
      final secure = attachmentResultDeepDive(_en, 'secure');
      expect(lean.deepDive.first.heading, 'What your result means');
      expect(lean.deepDive[1].heading, 'Your lean');
      expect(
        lean.deepDive[1].text,
        startsWith(
          "You're closest to secure, with a little more need for "
          'space',
        ),
      );
      expect(
        lean.pairings.map((p) => p.heading),
        secure.pairings.map((p) => p.heading),
      );
      expect(
        lean.faqs.map((f) => f.question),
        contains('What does "leaning avoidant" add?'),
      );
      expect(lean.faqs.length, secure.faqs.length + 1);
      // A pure style has no lean.
      expect(
        secure.deepDive.map((b) => b.heading),
        isNot(contains('Your lean')),
      );
    });

    test('which style each result builds on, with its own true scale line', () {
      List<String> rest(String t, int skip) => [
        for (final b in attachmentResultDeepDive(_en, t).deepDive.skip(skip)) b.text,
      ];
      // After its own meaning line and its lean, a lean result reads as its
      // nearest style after that style's meaning line.
      expect(rest('anxious_secure', 2), rest('secure', 1));
      expect(rest('secure_avoidant', 2), rest('secure', 1));
      expect(rest('anxious_avoidant', 2), rest('anxious', 1));
      expect(rest('avoidant_anxious', 2), rest('avoidant', 1));
      // The meaning line matches the scores (never "low on both" for a lean).
      String meaning(String t) =>
          attachmentResultDeepDive(_en, t).deepDive.first.text;
      expect(
        meaning('secure_avoidant'),
        'You scored low on worry about closeness and near the middle on '
        'discomfort with it.',
      );
      expect(meaning('anxious_secure'), contains('near the middle on worry'));
      expect(meaning('fearful_secure'), contains('near the middle'));
    });

    test('pairings: four for each style, fearful ones say they are a likely '
        'pattern', () {
      for (final t in const ['secure', 'anxious', 'avoidant', 'fearful']) {
        expect(attachmentResultDeepDive(_en, t).pairings, hasLength(4), reason: t);
      }
      for (final p in attachmentResultDeepDive(_en, 'fearful').pairings.skip(1)) {
        expect(p.text, contains('rather than a finding'), reason: p.heading);
      }
    });

    test('it never says what the research does not support', () {
      for (final t in _types) {
        final all = attachmentResultDeepDiveText(_en, t).toLowerCase();
        for (final s in const [
          'secure-avoidant',
          'anxious-secure',
          'cautiously secure',
          '80%',
          'women demand',
          'fixed for life',
          'your partner withdraws',
        ]) {
          expect(all, isNot(contains(s)), reason: '$t: $s');
        }
      }
    });
  });

  group('on the result page', () {
    testWidgets('light mode: the top stays dark with its green glow '
        '(owner 2026-12-17)', (t) async {
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(_app('secure'));
      await t.pump(const Duration(milliseconds: 2000));
      await t.pump(const Duration(milliseconds: 1100));
      await t.pumpAndSettle();
      final scaffold = t.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, GlowPalette.darkPalette.ink);
      expect(
        Theme.of(t.element(find.text('Your attachment style'))).brightness,
        Brightness.dark,
      );
    });


    testWidgets('dark mode: the rounded sheet and the deep dive follow the '
        'theme (owner 2026-12-17)', (t) async {
      final dark = AppTheme.darkTheme;
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(_app('secure', theme: dark));
      await t.pump(const Duration(milliseconds: 2000));
      await t.pump(const Duration(milliseconds: 1100));
      await t.pumpAndSettle();
      // The list builds the sheet once it's near the screen.
      await _scrollTo(t, find.text(_en.quiz_deepDiveTitle));
      final sheet = t.widget<Container>(
        find
            .descendant(
              of: find.byType(GlowSheet),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(
        (sheet.decoration! as BoxDecoration).color,
        dark.colorScheme.surface,
      );
      expect(
        Theme.of(t.element(find.text(_en.quiz_deepDiveTitle))).brightness,
        Brightness.dark,
      );
    });


    testWidgets('three tabs under the buttons, in place of What this means '
        'in practice', (t) async {
      await _openSection(t, 'secure_avoidant');
      expect(find.byType(AttachmentResultDeepDiveSection), findsOneWidget);
      expect(find.text(_en.quiz_deepDiveTitle), findsOneWidget);
      // Centred (owner 2026-12-17).
      expect(
        t.widget<Text>(find.text(_en.quiz_deepDiveTitle)).textAlign,
        TextAlign.center,
      );
      for (final tab in const ['Deep dive', 'Scenarios', 'FAQs']) {
        expect(find.text(tab), findsOneWidget, reason: tab);
      }
      expect(find.text('What this means in practice'), findsNothing);
      // Under the buttons.
      expect(
        t.getTopLeft(find.text('Deep dive')).dy,
        greaterThan(t.getBottomLeft(find.text('Retake quiz')).dy),
      );
      await _scrollTo(t, find.text('Your lean'));
      expect(find.text('Your lean'), findsOneWidget);
      // The guide is the link under the bars, not repeated here.
      expect(find.text('Learn about all four styles'), findsNothing);
    });

    testWidgets('Scenarios lists everyday moments and the pairings', (t) async {
      await _openSection(t, 'anxious');
      await _tab(t, 'Scenarios');
      await _scrollTo(t, find.text('In everyday moments'));
      await _scrollTo(t, find.text('With a partner who leans avoidant'));
      expect(find.text('With a partner who leans avoidant'), findsOneWidget);
    });

    testWidgets('FAQs: "help is here" opens the safety resources', (t) async {
      await _openSection(t, 'avoidant');
      await _tab(t, 'FAQs');
      await _scrollTo(t, find.text("Does avoidant mean I don't care?"));
      await _scrollTo(
        t,
        find.textContaining('help is here', findRichText: true),
      );
      await t.tapOnText(find.textRange.ofSubstring('help is here'));
      await t.pumpAndSettle();
      expect(find.text('safety resources'), findsOneWidget);
    });
  });
}
