// Owner 2026-12-16: the "Know yourself" sheet: a shorter sheet, the title
// above (out of the card) with a divider under it, no card, and each quiz
// as the Healing "What happened?" pill: centred words with its line small
// under them, its icon at the start and a forward arrow at the end.
import 'package:attune/core/widgets/app_choice_card.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/core/widgets/circular_documentation_container.dart';
import 'package:attune/features/me/presentation/widgets/your_space_section.dart';
import 'package:attune/features/profile/widgets/know_yourself_section.dart';
import 'package:attune/features/quiz/presentation/providers/quiz_providers.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget home, {bool signedOff = false}) => ProviderScope(
  overrides: [
    quizClinicalSignoffProvider.overrideWith((ref) async => signedOff),
    userQuizzesStatusProvider.overrideWith(
      (ref) async => <String, QuizCompletionStatus>{},
    ),
  ],
  child: ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: home),
    ),
  ),
);

void main() {
  testWidgets('the sheet look: title, divider, four pills', (t) async {
    await t.pumpWidget(
      _app(const SingleChildScrollView(child: KnowYourselfSection(inSheet: true))),
    );
    await t.pump();
    await t.pump();
    final cards = find.byType(AppChoiceCard);
    expect(cards, findsNWidgets(4));
    for (final card in t.widgetList<AppChoiceCard>(cards)) {
      expect(card.pill, isTrue);
      expect(card.centered, isTrue);
      expect(card.indicator, isFalse);
      expect(card.leading, isNotNull);
      expect(card.trailing, isNotNull);
    }
    // The title above the divider, the divider above the first pill.
    final title = t.getBottomLeft(find.text('Know yourself')).dy;
    final divider = t.getCenter(find.byType(AppDivider).first).dy;
    final first = t.getTopLeft(cards.first).dy;
    expect(title, lessThan(divider));
    expect(divider, lessThan(first));
    // No card around them: nothing with a border holds the pills.
    expect(
      find.ancestor(
        of: cards.first,
        matching: find.byWidgetPredicate(
          (w) => w is Container && w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).border != null,
        ),
      ),
      findsNothing,
    );
    // The line small under the words.
    expect(find.text('Start quiz'), findsOneWidget);
    expect(find.text('Add yours'), findsOneWidget);
    expect(find.text('Coming soon'), findsNWidgets(2));
    // The platform's own forward arrow (owner 2026-12-16).
    expect(find.byIcon(Icons.adaptive.arrow_forward), findsNWidgets(4));
    // The leading icons in the arrow's colour, not primary.
    final scheme = Theme.of(t.element(cards.first)).colorScheme;
    for (final card in t.widgetList<AppChoiceCard>(cards)) {
      final lead = card.leading! as Icon;
      final arrow = card.trailing! as Icon;
      expect(lead.color, arrow.color);
      expect(lead.color, isNot(scheme.primary));
    }
    // No inset of their own: the sheet's side padding only (owner
    // 2026-12-16, after trying one).
    final sectionLeft = t.getTopLeft(find.byType(KnowYourselfSection)).dx;
    expect(t.getTopLeft(cards.first).dx, sectionLeft);
    // A smaller gap from the title to the first option.
    expect(first - title, lessThanOrEqualTo(20));
    final start = t.widget<Text>(find.text('Start quiz'));
    expect(start.style?.fontSize, lessThanOrEqualTo(12));
  });

  testWidgets('the sheet is shorter than the full height', (t) async {
    await t.pumpWidget(
      _app(
        Builder(
          builder:
              (context) => TextButton(
                onPressed: () => openQuizzes(context),
                child: const Text('open'),
              ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    final sheet = t.getSize(find.byType(CircularDocumentationContainer));
    // A 16 side padding, not the sheet's default 24 (owner 2026-12-16).
    final sheetLeft =
        t.getTopLeft(find.byType(CircularDocumentationContainer)).dx;
    expect(t.getTopLeft(find.text('Know yourself')).dx - sheetLeft, 16);
    // Was 90% of the screen (about 540 of 600 in the test window).
    expect(sheet.height, 536); // 520 + the gap over its title (owner 2026-12-17)
    expect(t.takeException(), isNull);
  });
}
