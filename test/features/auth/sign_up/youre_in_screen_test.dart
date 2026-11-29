// Owner 2026-11-28: "You're in" once, after a new account agrees to the
// terms: a green bloom, the path's three tools, one button on to where the
// person was going.

import 'package:attune/features/auth/sign_up/presentation/screens/youre_in_screen.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_arriving_cards.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_typed_text.dart';
import 'package:attune/features/onboarding/domain/home_state.dart';
import 'package:attune/app/documentations/user_manual/widgets/documentation_tab_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:attune/i10n/generated/app_localizations.dart';

import '../../../helpers/flow_harness.dart';

void main() {
  for (final (path, tool, button, next) in [
    (
      AppPath.relationship,
      'Your private chat',
      'Invite your partner',
      '/invite-partner',
    ),
    (AppPath.dating, 'A few introductions a day', "Let's begin", '/home'),
    (AppPath.justMe, 'A private journal', "Let's begin", '/home'),
  ]) {
    testWidgets('${path.wire}: the name, its tools, "$button"', (tester) async {
      await pumpFlowScreen(
        tester,
        () => YoureInScreen(next: next, path: path, name: 'Ama'),
      );
      expect(find.bySemanticsLabel('Welcome, Ama.'), findsOneWidget);
      expect(find.text(tool), findsOneWidget);
      expect(find.text(button), findsOneWidget);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });
  }

  testWidgets('the bloom plays once, then nothing is painted over the screen', (
    tester,
  ) async {
    await pumpFlowScreen(
      tester,
      () => const YoureInScreen(next: '/home', path: AppPath.justMe),
    );
    // Settled: the bloom's painter is gone.
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is CustomPaint &&
            w.painter.runtimeType.toString() == '_BloomPainter',
      ),
      findsNothing,
    );
    expect(find.bySemanticsLabel('Welcome to Attune.'), findsOneWidget);
  });

  testWidgets('the button goes on to where the person was going', (
    tester,
  ) async {
    final h = await pumpFlowScreen(
      tester,
      () => const YoureInScreen(next: '/home', path: AppPath.dating),
    );
    await tester.tap(find.text("Let's begin"));
    await tester.pumpAndSettle();
    expect(h.location, '/home');
  });

  test('its location carries where it leads and the path, not the name', () {
    final uri = Uri.parse(
      YoureInScreen.location(
        next: '/invite-partner',
        path: AppPath.relationship,
      ),
    );
    expect(uri.path, '/youre-in');
    expect(uri.queryParameters, {
      'next': '/invite-partner',
      'path': 'relationship',
    });
  });

  testWidgets('the tools as a bento: one large across, two side by side', (
    tester,
  ) async {
    await pumpFlowScreen(
      tester,
      () => const YoureInScreen(next: '/home', path: AppPath.justMe),
    );
    final big = tester.getRect(find.text('A private journal'));
    final left = tester.getTopLeft(find.text('Quizzes'));
    final right = tester.getTopLeft(find.text('Healing'));
    expect(left.dy, greaterThan(big.bottom));
    expect(right.dy, moreOrLessEquals(left.dy, epsilon: 1));
    expect(right.dx, greaterThan(left.dx));
    // A list, not notification rows: no shared drop-in cards here.
    expect(find.byType(FlowArrivingCards), findsNothing);
  });

  testWidgets('the subtitle speaks to the entry', (tester) async {
    await pumpFlowScreen(
      tester,
      () => const YoureInScreen(next: '/home', path: AppPath.relationship),
    );
    expect(
      find.textContaining('a stronger bond with your partner'),
      findsOneWidget,
    );
  });

  testWidgets('Skip for now goes home when the button leads elsewhere', (
    tester,
  ) async {
    final h = await pumpFlowScreen(
      tester,
      () => const YoureInScreen(
        next: '/invite-partner',
        path: AppPath.relationship,
      ),
    );
    expect(
      tester.getTopLeft(find.text('Skip for now')).dy,
      greaterThan(tester.getTopLeft(find.text('Invite your partner')).dy),
    );
    await tester.tap(find.text('Skip for now'));
    await tester.pumpAndSettle();
    expect(h.location, '/home');
  });

  testWidgets('no Skip when the button already goes home', (tester) async {
    await pumpFlowScreen(
      tester,
      () => const YoureInScreen(next: '/home', path: AppPath.dating),
    );
    expect(find.text('Skip for now'), findsNothing);
  });

  testWidgets('the title is centred; the summary starts at the start', (
    tester,
  ) async {
    await pumpFlowScreen(
      tester,
      () => const YoureInScreen(next: '/home', path: AppPath.justMe),
    );
    final hint = tester.widget<Text>(
      find.textContaining('officially welcome you'),
    );
    expect(hint.textAlign, isNot(TextAlign.center));
    final title = tester.widget<FlowTypedText>(find.byType(FlowTypedText));
    expect(title.textAlign, TextAlign.center);
  });

  for (final (path, tool, guide) in [
    (AppPath.relationship, 'Your private chat', 'ChatDocs'),
    (AppPath.relationship, 'Together', 'TogetherDocs'),
    (AppPath.relationship, 'Check-ins and games', 'GamesDocs'),
    (AppPath.dating, 'A few introductions a day', 'DatingModeDocs'),
    (AppPath.dating, 'Safety built in', 'SafetyDocs'),
    (AppPath.justMe, 'A private journal', 'ReflectionJournalDocs'),
    (AppPath.justMe, 'Quizzes', 'LoveLanguageQuizDocs'),
    (AppPath.justMe, 'Healing', 'HealingDocs'),
  ]) {
    testWidgets('${path.wire}: "$tool" opens its guide ($guide)', (
      tester,
    ) async {
      await pumpFlowScreen(
        tester,
        () => YoureInScreen(next: '/home', path: path),
      );
      await tester.tap(find.text(tool));
      await tester.pumpAndSettle();
      final view = tester.widget<DocumentationTabView>(
        find.byType(DocumentationTabView),
      );
      expect(view.module.runtimeType.toString(), guide);
    });
  }

  testWidgets('a tile is a button to a screen reader', (tester) async {
    await pumpFlowScreen(
      tester,
      () => const YoureInScreen(next: '/home', path: AppPath.justMe),
    );
    expect(
      tester.getSemantics(find.text('Quizzes')),
      containsSemantics(isButton: true, hasTapAction: true),
    );
  });

  testWidgets('the tiles come in as Welcome\'s cards do: 120 ms apart', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder:
              (_, __) =>
                  const YoureInScreen(next: '/home', path: AppPath.justMe),
        ),
      ),
    );
    double shown(String text) =>
        tester
            .widget<Opacity>(
              find
                  .ancestor(of: find.text(text), matching: find.byType(Opacity))
                  .first,
            )
            .opacity;
    // 0.6 s of 0.9 s: each a step behind the one before.
    await tester.pump(const Duration(milliseconds: 600));
    final first = shown('A private journal');
    final second = shown('Quizzes');
    final third = shown('Healing');
    expect(first, greaterThan(second));
    expect(second, greaterThan(third));
    expect(third, greaterThan(0));
    await tester.pumpAndSettle();
    expect(shown('Healing'), 1);
  });

  group('a crafted link (checklist 2.1, 1.11)', () {
    test('only a finished sign-up\'s destinations; anything else is home', () {
      for (final ok in [
        '/home',
        '/invite-partner',
        '/join-invite',
        '/onboarding',
      ]) {
        expect(YoureInScreen.safeNext(ok), ok);
      }
      for (final bad in [
        null,
        '',
        'https://evil.example',
        '/settings/delete-account',
        '//evil.example/home',
        '/home?x=1',
      ]) {
        expect(YoureInScreen.safeNext(bad), '/home');
      }
    });

    test('the name never goes in the location', () {
      final location = YoureInScreen.location(
        next: '/home',
        path: AppPath.justMe,
      );
      expect(location, isNot(contains('name')));
      expect(
        YoureInScreen.location(next: 'https://evil.example'),
        '/youre-in?next=%2Fhome',
      );
    });

    test('a name comes only as a short string from the app itself', () {
      expect(YoureInScreen.safeName(' Ama '), 'Ama');
      expect(YoureInScreen.safeName(null), isNull);
      expect(YoureInScreen.safeName(42), isNull);
      expect(YoureInScreen.safeName('   '), isNull);
      expect(YoureInScreen.safeName('x' * 41), isNull);
    });
  });
}
