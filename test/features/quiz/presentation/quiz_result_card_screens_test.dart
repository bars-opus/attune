// Owner 2026-12-16: all four quiz results open on "your card". Right after
// finishing, the card is revealed first and the rest follows; opened again
// later, everything is there at once.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/domain/models/communication_style_result.dart';
import 'package:attune/features/quiz/domain/models/conflict_style_result.dart';
import 'package:attune/features/quiz/domain/models/love_language_result.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/quiz/presentation/screens/communication_style_result_screen.dart';
import 'package:attune/features/quiz/presentation/screens/conflict_style_result_screen.dart';
import 'package:attune/features/quiz/presentation/screens/love_language_result_screen.dart';
import 'package:attune/features/quiz/presentation/screens/quiz_result_screen.dart';
import 'package:attune/core/widgets/glow_sheet_scroll.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_result_page.dart';
import 'package:attune/features/quiz/presentation/widgets/quiz_result_reveal.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

final _en = lookupAppLocalizations(const Locale('en'));

final _attachment = AttachmentResult(
  anxietyScore: 2,
  avoidanceScore: 2,
  resultType: 'secure',
  displayName: 'Secure',
  poeticDescription: 'Steady.',
  practiceBullets: ['Keep checking in.'],
  securePercentage: 70,
  anxiousPercentage: 10,
  avoidantPercentage: 10,
  fearfulPercentage: 10,
);

const _conflict = ConflictStyleResult(
  collaborating: 40,
  competing: 20,
  avoiding: 10,
  accommodating: 15,
  compromising: 15,
  primary: 'collaborating',
  secondary: 'competing',
  separation: 20,
);

const _communication = CommunicationStyleResult(
  assertive: 50,
  passive: 20,
  aggressive: 10,
  passiveAggressive: 20,
  primary: 'assertive',
  secondary: 'passive',
  separation: 30,
);

final _loving = LoveLanguageResult(
  ratings: const {
    LovingWay.words: LovingRating.aLot,
    LovingWay.time: LovingRating.aLittle,
    LovingWay.help: LovingRating.aLot,
    LovingWay.touch: LovingRating.notReally,
    LovingWay.gifts: LovingRating.notReally,
  },
  moments: const {},
  updatedAt: DateTime.utc(2026, 12, 16),
);

Widget _app(Widget home) => ProviderScope(
      overrides: [
        userRelationshipModeProvider.overrideWith((ref) async => 'single'),
        currentUserIdProvider.overrideWithValue(null),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home),
      ),
    );

void main() {
  // Owner 2026-12-17: more room between the button and the link.
  for (final (name, screen, button, link) in <(String, Widget, String, String)>[
    (
      'conflict',
      const ConflictStyleResultScreen(result: _conflict),
      'Retake quiz',
      'How your conflict result is used',
    ),
    (
      'communication',
      const CommunicationStyleResultScreen(result: _communication),
      'Retake quiz',
      'How your communication result is used',
    ),
    (
      'what feels loving',
      LoveLanguageResultScreen(result: _loving),
      'Change',
      _en.quiz_frameworkNote,
    ),
  ]) {
    testWidgets('$name: a clear gap between $button and what follows',
        (t) async {
      t.view.physicalSize = const Size(1170, 8000);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(_app(screen));
      await t.pump(const Duration(milliseconds: 900));
      await t.pumpAndSettle();
      final buttonBottom = t
          .getBottomLeft(
            find.ancestor(of: find.text(button), matching: find.byType(AppButton)),
          )
          .dy;
      expect(
        t.getTopLeft(find.text(link)).dy - buttonBottom,
        greaterThanOrEqualTo(Spacing.lg),
      );
    });
  }

  // Owner 2026-12-17: under Change, centred: the framework line, a link to
  // the framework, then how the answers are used.
  testWidgets('what feels loving: framework line, its link, then data use',
      (t) async {
    t.view.physicalSize = const Size(1170, 8000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final opened = <Uri>[];
    frameworkPageOpener = (u) async {
      opened.add(u);
      return true;
    };
    addTearDown(() => frameworkPageOpener = defaultFrameworkPageOpener);
    await t.pumpWidget(_app(LoveLanguageResultScreen(result: _loving)));
    await t.pump(const Duration(milliseconds: 900));
    await t.pumpAndSettle();
    final note = find.text(_en.quiz_frameworkNote);
    expect(note, findsOneWidget);
    expect(t.widget<Text>(note).textAlign, TextAlign.center);
    final y = [
      t.getBottomLeft(find.text('Change')).dy,
      t.getTopLeft(note).dy,
      t.getTopLeft(find.text('See the framework')).dy,
      t.getTopLeft(find.text('How your answers are used')).dy,
    ];
    for (var i = 1; i < y.length; i++) {
      expect(y[i], greaterThan(y[i - 1]), reason: 'item $i');
    }
    await t.tap(find.text('See the framework'));
    await t.pump();
    expect(opened, [loveLanguagesFrameworkUrl]);
  });

  // Owner 2026-12-17: as attachment, each result says how it is used, in a
  // link just under its button.
  for (final (name, screen, button, link, headings) in <(
    String,
    Widget,
    String,
    String,
    List<String>,
  )>[
    (
      'conflict',
      const ConflictStyleResultScreen(result: _conflict),
      'Retake quiz',
      'How your conflict result is used',
      const [
        'Private unless you share it',
        'Where it shows up',
        'When AI reads it',
        'What it is never used for',
        'Yours to change or remove',
      ],
    ),
    (
      'communication',
      const CommunicationStyleResultScreen(result: _communication),
      'Retake quiz',
      'How your communication result is used',
      const [
        'Private unless you share it',
        'Where it shows up',
        'When AI reads it',
        'What it is never used for',
        'Yours to change or remove',
      ],
    ),
    (
      'what feels loving',
      LoveLanguageResultScreen(result: _loving),
      'Change',
      'How your answers are used',
      const [
        'Private unless you share it',
        'Where it shows up',
        'Never sent to AI',
        'Yours to change or remove',
      ],
    ),
  ]) {
    testWidgets('$name: a link under $button opens how it is used',
        (t) async {
      t.view.physicalSize = const Size(1170, 8000);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(_app(screen));
      await t.pump(const Duration(milliseconds: 900));
      await t.pumpAndSettle();

      final linkFinder = find.text(link);
      expect(linkFinder, findsOneWidget);
      expect(
        t.getTopLeft(linkFinder).dy,
        greaterThan(t.getBottomLeft(find.text(button)).dy),
      );
      for (final h in headings) {
        expect(find.text(h), findsNothing);
      }
      await t.tap(linkFinder);
      await t.pumpAndSettle();
      for (final h in headings) {
        expect(find.text(h), findsOneWidget, reason: h);
      }
    });
  }

  // Owner 2026-12-17: Retake asks first, so a stray tap never starts over.
  for (final (name, screen) in <(String, Widget)>[
    (
      'attachment',
      QuizResultScreen(result: _attachment, quizType: 'attachment'),
    ),
    ('conflict', const ConflictStyleResultScreen(result: _conflict)),
    ('communication', const CommunicationStyleResultScreen(result: _communication)),
  ]) {
    testWidgets('$name: Retake asks first; Keep this result stays put',
        (t) async {
      t.view.physicalSize = const Size(1170, 6000);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(_app(screen));
      await t.pump(const Duration(milliseconds: 900));
      await t.pumpAndSettle();

      await t.tap(find.text('Retake quiz'));
      await t.pumpAndSettle();
      expect(find.text('Retake the quiz?'), findsOneWidget);
      expect(
        find.text(
          'Your new answers will replace this result. Until you finish, '
          'this result stays as it is.',
        ),
        findsOneWidget,
      );
      await t.tap(find.text('Keep this result'));
      await t.pumpAndSettle();
      expect(find.text('Retake the quiz?'), findsNothing);
      expect(find.text('Retake quiz'), findsOneWidget);
    });
  }

  // Owner 2026-12-17: as communication — outlined Retake, no Back to profile.
  testWidgets('conflict: no bar title, outlined Retake, no Back to profile',
      (t) async {
    t.view.physicalSize = const Size(1170, 6000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      _app(const ConflictStyleResultScreen(result: _conflict)),
    );
    await t.pump(const Duration(milliseconds: 900));

    expect(find.text('Your conflict snapshot'), findsNothing);
    final retake = t.widget<AppButton>(
      find.ancestor(of: find.text('Retake quiz'), matching: find.byType(AppButton)),
    );
    expect(retake.variant, ButtonVariant.outline);
    expect(find.text('Back to profile'), findsNothing);
  });

  // Owner 2026-12-17: no title in the bar, an outlined Retake, no Back to
  // profile (the close icon leaves).
  testWidgets('communication: no bar title, outlined Retake, no Back to profile',
      (t) async {
    t.view.physicalSize = const Size(1170, 6000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      _app(const CommunicationStyleResultScreen(result: _communication)),
    );
    await t.pump(const Duration(milliseconds: 900));

    expect(find.text('Your communication snapshot'), findsNothing);
    expect(t.widget<QuizResultPage>(find.byType(QuizResultPage)).title, isNull);
    final retake = t.widget<AppButton>(
      find.ancestor(of: find.text('Retake quiz'), matching: find.byType(AppButton)),
    );
    expect(retake.variant, ButtonVariant.outline);
    expect(find.text('Back to profile'), findsNothing);
  });

  final cases = <(String, Widget Function(bool), String)>[
    (
      'attachment',
      (r) => QuizResultScreen(
            result: _attachment,
            quizType: 'attachment',
            reveal: r,
          ),
      'Retake quiz',
    ),
    (
      'conflict',
      (r) => ConflictStyleResultScreen(result: _conflict, reveal: r),
      'Retake quiz',
    ),
    (
      'communication',
      (r) => CommunicationStyleResultScreen(result: _communication, reveal: r),
      'Retake quiz',
    ),
    (
      'what feels loving',
      (r) => LoveLanguageResultScreen(result: _loving, reveal: r),
      'Change',
    ),
  ];

  for (final (name, screen, action) in cases) {
    group(name, () {

      testWidgets('just finished: the card comes first, then the rest',
          (t) async {
        t.view.physicalSize = const Size(1170, 6000);
        t.view.devicePixelRatio = 3;
        addTearDown(t.view.reset);
        await t.pumpWidget(_app(screen(true)));
        await t.pump();

        final card = t.widget<QuizResultReveal>(find.byType(QuizResultReveal));
        expect(card.reveal, isTrue);
        expect(find.text(action), findsNothing);

        await t.pump(const Duration(milliseconds: 1300));
        await t.pump(const Duration(milliseconds: 900));
        expect(find.text(action), findsOneWidget);
        await t.pump(const Duration(seconds: 3));
      });

      testWidgets('opened again later: card face up and everything there',
          (t) async {
        t.view.physicalSize = const Size(1170, 6000);
        t.view.devicePixelRatio = 3;
        addTearDown(t.view.reset);
        await t.pumpWidget(_app(screen(false)));
        await t.pump();
        await t.pump(const Duration(milliseconds: 900));

        final card = t.widget<QuizResultReveal>(find.byType(QuizResultReveal));
        expect(card.reveal, isFalse);
        expect(find.byKey(const ValueKey('reveal-face')), findsOneWidget);
        expect(find.text(action), findsOneWidget);
      });

      testWidgets('the card and its strip on the dark, the rest on the sheet',
          (t) async {
        t.view.physicalSize = const Size(1170, 6000);
        t.view.devicePixelRatio = 3;
        addTearDown(t.view.reset);
        await t.pumpWidget(_app(screen(false)));
        await t.pump(const Duration(milliseconds: 900));

        expect(find.byType(GlowSheetScroll), findsOneWidget);
        final sheet = find.byType(GlowSheet);
        expect(
          find.descendant(of: sheet, matching: find.byType(QuizResultReveal)),
          findsNothing,
        );
        final chart = find.byType(QuizSpectrumStrip);
        expect(chart, findsOneWidget);
        expect(find.descendant(of: sheet, matching: chart), findsNothing);
        expect(
          find.descendant(of: sheet, matching: find.text(action)),
          findsOneWidget,
        );
      });
    });
  }

  // Finishing a quiz opens its result with the reveal; every other way in
  // (Me, the journal, Know yourself) opens it face up.
  test('finishing each quiz asks for the reveal; the router passes it', () {
    const finishers = {
      'attachment_quiz_screen.dart': 'attachmentQuizResult',
      'conflict_style_quiz_screen.dart': 'conflictStyleResult',
      'communication_style_quiz_screen.dart': 'communicationStyleResult',
      'love_language_quiz_screen.dart': 'loveLanguageResult',
    };
    for (final MapEntry(key: file, value: route) in finishers.entries) {
      final src = File('lib/features/quiz/presentation/screens/$file')
          .readAsStringSync();
      final at = src.indexOf("'$route'");
      expect(at, greaterThan(0), reason: file);
      expect(
        src.substring(at, at + 200).contains('quizRevealParams'),
        isTrue,
        reason: '$file opens $route without the reveal',
      );
    }
    final router = File('lib/app/routing/app_router.dart').readAsStringSync();
    expect('reveal: quizRevealOf(state)'.allMatches(router).length, 4);
    for (final elsewhere in [
      'lib/features/profile/widgets/know_yourself_section.dart',
      'lib/features/reflection_journal/presentation/widgets/journal_starting_point_card.dart',
    ]) {
      expect(File(elsewhere).readAsStringSync().contains('quizRevealParams'),
          isFalse);
    }
  });
}
