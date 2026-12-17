// Spec 5 (research 06 §3 F9 (3)): the attachment result is about you. It
// carries the instrument caveat, it is never shared, and a partner cannot
// open one.
import 'package:attune/i10n/generated/app_localizations.dart';
import 'dart:io';

import 'package:attune/features/profile/widgets/know_yourself_section.dart';
import 'package:attune/features/quiz/domain/models/attachment_result.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/features/quiz/presentation/screens/partner_quiz_result_screen.dart';
import 'package:attune/features/quiz/presentation/screens/quiz_result_screen.dart';
import 'package:attune/features/quiz/presentation/widgets/share_quiz_button.dart';
import 'package:attune/app/theme/app_colors.dart';
import 'package:attune/core/widgets/buttons/app_button.dart';
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

final _en = lookupAppLocalizations(const Locale('en'));

const _caveat =
    "Written for a general population; if you're autistic or ADHD some "
    'items may not fit.';

final _result = AttachmentResult(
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

Widget _appRouter(GoRouter router, List<Override> overrides) =>
    ProviderScope(
      overrides: overrides,
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp.router(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router),
      ),
    );

Widget _app(Widget home, List<Override> overrides) => ProviderScope(
  overrides: overrides,
  child: ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => MaterialApp(localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home),
  ),
);

void main() {
  testWidgets('the result carries the caveat and no share, even in couples mode', (t) async {
    t.view.physicalSize = const Size(1170, 4000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      _app(QuizResultScreen(result: _result, quizType: 'attachment'), [
        userRelationshipModeProvider.overrideWith((ref) async => 'couples'),
      ]),
    );
    await t.pump(const Duration(milliseconds: 2000));
    await t.pump(const Duration(milliseconds: 1100));
    expect(find.text(_caveat), findsOneWidget);
    expect(find.byType(ShareQuizButton), findsNothing);
    expect(find.text('Retake quiz'), findsOneWidget);
  });

  testWidgets("a partner's attachment result never opens", (t) async {
    var read = false;
    await t.pumpWidget(
      _app(const PartnerQuizResultScreen(quizType: 'attachment', partnerId: 'p'), [
        partnerQuizResultProvider.overrideWith((ref, params) async {
          read = true;
          return null;
        }),
      ]),
    );
    await t.pump();
    expect(find.text('Attachment results stay with the person who took them.'), findsOneWidget);
    expect(read, isFalse);
  });

  test('sharing an attachment result is refused before anything is sent', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await expectLater(
      c.read(shareQuizResultProvider((quizType: 'attachment')).future),
      throwsA(isA<UnsupportedError>()),
    );
  });

  testWidgets('Know yourself opens the attachment result page (owner 2026-12-17)', (t) async {
    final opened = <({String name, Object? extra})>[];
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(
            body: SingleChildScrollView(child: KnowYourselfSection()),
          ),
        ),
        GoRoute(
          path: '/result',
          name: 'attachmentQuizResult',
          builder: (_, state) {
            final args =
                state.extra! as ({AttachmentResult result, String quizType});
            opened.add((name: 'attachmentQuizResult', extra: args.result));
            return const Scaffold(body: Text('result page'));
          },
        ),
      ],
    );
    await t.pumpWidget(
      _appRouter(router, [
        quizClinicalSignoffProvider.overrideWith((ref) async => false),
        userQuizzesStatusProvider.overrideWith((ref) async => {
          'attachment': QuizCompletionStatus(completed: true, displayName: 'Secure', result: _result),
        }),
      ]),
    );
    await t.pump();
    await t.pump();
    await t.tap(find.text('Attachment style'));
    await t.pumpAndSettle();
    // The full result page, not a small sheet (owner 2026-12-17); the page
    // carries the caveat (tested above).
    expect(opened, [(name: 'attachmentQuizResult', extra: _result)]);
    expect(find.byType(BottomSheet), findsNothing);
    expect(_en.quiz_attachmentCaveat, _caveat);
  });

  testWidgets('the Quizzes sheet centres its Know yourself title (owner 2026-12-17)', (t) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(
            body: SingleChildScrollView(child: KnowYourselfSection(inSheet: true)),
          ),
        ),
      ],
    );
    await t.pumpWidget(
      _appRouter(router, [
        quizClinicalSignoffProvider.overrideWith((ref) async => false),
        userQuizzesStatusProvider.overrideWith((ref) async => {}),
      ]),
    );
    await t.pump();
    final title = t.widget<Text>(find.text('Know yourself'));
    expect(title.textAlign, TextAlign.center);
    final box = t.getRect(find.text('Know yourself'));
    final screen = t.getRect(find.byType(Scaffold));
    expect((box.center.dx - screen.center.dx).abs(), lessThan(1));
  });

  test('no code path builds a partner-facing attachment result (final review M-2)', () {
    final src = File('lib/features/quiz/presentation/providers/quiz_providers.dart').readAsStringSync();
    final at = src.indexOf('final partnerQuizResultProvider');
    final body = src.substring(at, src.indexOf('\n});\n', at));
    expect(body, isNot(contains("case 'attachment':")));
    expect(body, isNot(contains('SharedQuizResult.attachment(')));
  });

  test('a shared communication result is read from the shared response (final review, declined #1)', () {
    final src = File('lib/features/quiz/presentation/providers/quiz_providers.dart').readAsStringSync();
    final at = src.indexOf("    case 'communication':", src.indexOf('final partnerQuizResultProvider'));
    final body = src.substring(at, src.indexOf("    case 'conflict':", at));
    expect(body, contains(".from('quiz_responses')"));
    expect(body, isNot(contains(".from('psych_profiles')")));
    // The save goes through save_communication_quiz_result (owner
    // 2026-12-17), which writes result_data; that is pinned in
    // supabase/tests/communication_quiz_save_contracts.sql.
    final save = src.substring(src.indexOf('final saveCommunicationQuizResultProvider'));
    expect(save.substring(0, save.indexOf('\n});\n')), contains("'save_communication_quiz_result'"));
  });

  testWidgets('the result sheet: outlined Retake, an info note, centred caveat',
      (t) async {
    t.view.physicalSize = const Size(1170, 6000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      _app(QuizResultScreen(result: _result, quizType: 'attachment'), [
        userRelationshipModeProvider.overrideWith((ref) async => 'single'),
      ]),
    );
    await t.pump(const Duration(milliseconds: 2000));
    await t.pump(const Duration(milliseconds: 1100));

    final retake = t.widget<AppButton>(
      find.ancestor(of: find.text('Retake quiz'), matching: find.byType(AppButton)),
    );
    expect(retake.variant, ButtonVariant.outline);
    // Owner 2026-12-17: no Done button; the close icon leaves.
    expect(find.widgetWithText(AppButton, 'Done'), findsNothing);

    final note = t.widget<SemanticContainerWidget>(
      find.ancestor(
        of: find.textContaining('This is a snapshot, not a label.'),
        matching: find.byType(SemanticContainerWidget),
      ),
    );
    final info = AppColors(false).info;
    expect(note.iconColor, info);
    expect(note.icon, Icons.info_outline);

    expect(t.widget<Text>(find.text(_caveat)).textAlign, TextAlign.center);

    // The deep dive into the result replaces "What this means in
    // practice", after the buttons (owner 2026-12-17).
    expect(find.text('What this means in practice'), findsNothing);
    expect(
      t.getTopLeft(find.text('A deep dive into your result')).dy,
      greaterThan(t.getBottomLeft(find.text('Retake quiz')).dy),
    );
  });

  testWidgets('the note links to a sheet that lists how the result is used',
      (t) async {
    t.view.physicalSize = const Size(1170, 8000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      _app(QuizResultScreen(result: _result, quizType: 'attachment'), [
        userRelationshipModeProvider.overrideWith((ref) async => 'single'),
      ]),
    );
    await t.pump(const Duration(milliseconds: 2000));
    await t.pump(const Duration(milliseconds: 1100));

    const titles = [
      'Only you can see it',
      'Where it shows up',
      'When AI reads it',
      'What it is never used for',
      'Yours to change or remove',
    ];
    // Not on the page itself: one link, inside the snapshot note.
    for (final title in titles) {
      expect(find.text(title), findsNothing);
    }
    final link = find.textContaining(
      'How your attachment result is used',
      findRichText: true,
    );
    expect(
      find.ancestor(of: link, matching: find.byType(SemanticContainerWidget)),
      findsOneWidget,
    );

    // The link takes the note's info colour (owner 2026-12-17).
    final rich = t.widget<RichText>(link.first);
    TextSpan? linkSpan;
    rich.text.visitChildren((span) {
      if (span is TextSpan &&
          span.text == 'How your attachment result is used') {
        linkSpan = span;
      }
      return true;
    });
    expect(linkSpan?.style?.color, AppColors(false).info);
    expect(linkSpan?.style?.decorationColor, AppColors(false).info);

    await t.tapOnText(find.textRange.ofSubstring(
      'How your attachment result is used',
    ));
    await t.pumpAndSettle();
    // A plain list, easy to read: no note boxes in the sheet.
    for (final title in titles) {
      expect(find.text(title), findsOneWidget, reason: title);
      expect(
        find.ancestor(
          of: find.text(title),
          matching: find.byType(SemanticContainerWidget),
        ),
        findsNothing,
        reason: title,
      );
    }
    // The heading starts below the close, not on its line (owner
    // 2026-12-17).
    final heading = find.text('How your attachment result is used');
    expect(heading, findsOneWidget);
    expect(
      t.getTopLeft(heading).dy,
      greaterThan(t.getBottomLeft(find.byTooltip('Close').last).dy),
    );
  });
}
